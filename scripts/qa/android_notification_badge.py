#!/usr/bin/env python3
"""App-only Android notification QA and isolated foldable normal-entry builds."""
import argparse
from contextlib import nullcontext
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import socket
import subprocess
import tarfile
import tempfile
import time

import isolated_app_cloud as qa
from pr_lifecycle import (
    add_round_arguments,
    checked_id,
    default_registry_repo,
    digest,
    file_lock,
    find_round_for_run,
    read_record,
    register_prepared_run,
    registry,
    run_lock,
    sync_run_metadata,
)
from qa_resources import prune_run_build_artifacts, resolve_qa_temp_dir
from qa_scheduler import acquire_step_lease, record_metric

APP_ID = 'com.tntlikely.beecount.qa.dev.debug'
TEST_ID = APP_ID + '.test'
SDK = Path.home() / 'Library/Android/sdk'
ADB = SDK / 'platform-tools/adb'
EMULATOR = SDK / 'emulator/emulator'
JAVA = Path('/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home')
DEFAULT_PROFILE = 'pixel_10'
FOLDABLE_PROFILE = 'foldable'
AVD_PROFILES = {DEFAULT_PROFILE: 'pixel_10', FOLDABLE_PROFILE: '7.6in Foldable'}
SYSTEM_IMAGE = 'system-images;android-37.2;google_apis_playstore_ps16k;arm64-v8a'
APP_APK = 'app-source/build/app/outputs/flutter-apk/app-dev-debug.apk'


def load(path):
    root = Path(path)
    if root.is_symlink():
        raise ValueError('Refusing linked QA root')
    root = root.resolve()
    if (root.stat().st_uid != os.getuid() or root.stat().st_mode & 0o077
            or (root / 'manifest.json').is_symlink() or (root / '.qa-owner').is_symlink()):
        raise ValueError('Expected an owned private Android QA directory')
    m = json.loads((root / 'manifest.json').read_text())
    if m['root'] != str(root) or (root / '.qa-owner').read_text() != m['run_id'] or m['android_app_id'] != APP_ID:
        raise ValueError('Android QA ownership or application identity mismatch')
    for name in ('app-source', 'device.avd', 'avd-registry', 'evidence', 'raw-logs', 'private-backups', 'android-user'):
        qa.inside(root, root / name)
    return root, m


def device(m):
    serial = m.get('serial')
    if not isinstance(serial, str) or not re.fullmatch(r'emulator-\d+', serial) or serial in m['protected_serials']:
        raise ValueError('Refusing an existing or physical device')
    if m['avd_name'] in m.get('protected_avds', ()):
        raise ValueError('Refusing a protected Android AVD')
    try:
        names = qa.command([ADB, '-s', serial, 'emu', 'avd', 'name'], timeout=10).splitlines()
    except (OSError, subprocess.SubprocessError) as err:
        raise ValueError(f'Owned Android AVD {serial} is stopped or unready; resume the registered device') from err
    if not names:
        raise ValueError(f'Owned Android AVD {serial} did not report its name; wait for it to finish booting')
    if names[0] != m['avd_name']:
        raise ValueError('Android AVD identity no longer matches')


def adb(m, *args, **kwargs):
    device(m)
    kwargs.setdefault('check', True)
    return subprocess.run([str(ADB), '-s', m['serial'], *args], **kwargs)


def environment(root):
    return dict(os.environ, JAVA_HOME=str(JAVA), ANDROID_SDK_ROOT=str(SDK),
                ANDROID_USER_HOME=str(root / 'android-user'),
                ANDROID_EMULATOR_HOME=str(root / 'android-user'),
                ANDROID_AVD_HOME=str(root / 'avd-registry'))


def _patch_android_gradle(source):
    build = source / 'android/app/build.gradle'
    if not build.is_file():
        return
    build.write_text(
        build.read_text()
        .replace('applicationId = "com.tntlikely.beecount"', 'applicationId = "com.tntlikely.beecount.qa"')
        .replace('"@string/app_name_test"', '"BeeCount QA"')
    )


def _resolve_registry(args=None, m=None):
    explicit = getattr(args, 'registry_repo', None) if args is not None else None
    if not explicit and m:
        explicit = m.get('registry_repo')
    try:
        return registry(default_registry_repo(explicit))
    except (OSError, subprocess.SubprocessError):
        return None


def _persist(root, m, *, directory=None, round_id=None):
    qa.write_json(root / 'manifest.json', m)
    if directory is not None:
        try:
            sync_run_metadata(directory, round_id or m.get('round_id'), root, m)
        except (OSError, ValueError):
            pass


def _step_lease(directory, step_kind, *, round_id=None, run_id=None, label=None, disk_path=None):
    if directory is None:
        return nullcontext(None)
    return acquire_step_lease(
        directory, step_kind, round_id=round_id, run_id=run_id, label=label, disk_path=disk_path,
    )


def prepare(args):
    app_repo = Path(args.app_repo).expanduser().resolve() if getattr(args, 'app_repo', None) else qa.PROJECT
    profile = getattr(args, 'device_profile', None) or DEFAULT_PROFILE
    qa._advisory_skill_check(app_repo)
    directory = _resolve_registry(args)
    qa._maybe_trigger_overdue_reconcile(directory)

    if getattr(args, 'round', None) and directory is not None:
        round_id = checked_id(args.round)
        directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        with file_lock(directory / (round_id + '.prepare.lock')):
            path = directory / (round_id + '.json')
            existing_runs = []
            if path.exists():
                record, _ = read_record(path)
                existing_runs = list(record.get('runs', []))
            if existing_runs and getattr(args, 'new_run', False) and not getattr(args, 'reason', None):
                raise ValueError(
                    'Provide --reason when creating an additional Android QA AVD/run in an existing round'
                )
            if existing_runs and not getattr(args, 'new_run', False):
                incompatible = False
                for item in reversed(existing_runs):
                    root = Path(item['root'])
                    if not root.is_dir():
                        continue
                    with run_lock(root):
                        try:
                            _, m = load(root)
                        except (OSError, ValueError, KeyError):
                            if item.get('android_app_id') == APP_ID:
                                raise
                            continue
                        if m.get('avd_profile', DEFAULT_PROFILE) != profile:
                            incompatible = True
                            continue
                        if not m.get('serial'):
                            raise ValueError(
                                'Existing Android run has no assigned emulator; use --new-run --reason "..." to replace it'
                            )
                        if m.get('review_pending'):
                            resume = ('open the App with device controls' if profile == FOLDABLE_PROFILE
                                      else 'use review to resume')
                            raise ValueError(
                                f'Existing Android run {m["run_id"]} is awaiting human review; '
                                f'{resume} or pass --new-run --reason "..."'
                            )
                        device(m)
                        m['app_repo'] = str(app_repo)
                        m['round_id'] = round_id
                        _persist(root, m, directory=directory, round_id=round_id)
                        print(f'Reusing QA round: {round_id}; run: {root}', flush=True)
                        return
                if incompatible:
                    raise ValueError('Existing Android run has a different profile; use --new-run --reason "..."')
            prepare_new(args, app_repo=app_repo)
            return
    prepare_new(args, app_repo=app_repo)


def prepare_new(args, *, app_repo=None):
    app_repo = Path(app_repo or getattr(args, 'app_repo', None) or qa.PROJECT).expanduser().resolve()
    reason = getattr(args, 'reason', None)
    profile = getattr(args, 'device_profile', None) or DEFAULT_PROFILE
    registry_repo = default_registry_repo(getattr(args, 'registry_repo', None))
    root = Path(tempfile.mkdtemp(prefix='beecount-android-qa-', dir=resolve_qa_temp_dir())).resolve()
    root.chmod(0o700)
    (root / '.qa-owner').write_text(root.name)
    with run_lock(root):
        seed = dict(
            root=str(root), run_id=root.name, app_id=qa.APP_ID,
            android_app_id=APP_ID, app_repo=str(app_repo),
            avd_profile=profile, android_system_image=SYSTEM_IMAGE,
            registry_repo=str(registry_repo),
        )
        if reason:
            seed['new_run_reason'] = reason
        qa.write_json(root / 'manifest.json', seed)
        directory, round_id = register_prepared_run(args, root, reason=reason)
        prepare_avd(
            root, app_repo=app_repo, directory=directory, round_id=round_id,
            reason=reason, profile=profile, registry_repo=registry_repo,
        )


def prepare_avd(
    root, *, app_repo=None, directory=None, round_id=None, reason=None, profile=DEFAULT_PROFILE, registry_repo=None,
):
    app_repo = Path(app_repo or qa.PROJECT).expanduser().resolve()
    for name in ('evidence', 'raw-logs', 'private-backups', 'android-user', 'avd-registry'):
        (root / name).mkdir(mode=0o700)
    _, identity = qa.read_skill_identity(argparse.Namespace(skill_dir=None, skill_repo=None))
    m = dict(
        root=str(root), run_id=root.name, mode='app-only', app_id=qa.APP_ID,
        android_app_id=APP_ID, avd_name='BeeCount-QA-' + root.name,
        avd_profile=profile, android_system_image=SYSTEM_IMAGE,
        app_repo=str(app_repo), round_id=round_id,
        registry_repo=str(default_registry_repo(registry_repo)),
        protected_serials=[line.split()[0] for line in qa.command([ADB, 'devices']).splitlines()[1:] if line.strip()],
        protected_avds=qa.command([EMULATOR, '-list-avds']).splitlines(),
        cloud='not-applicable', pull_requests=[], **identity,
    )
    if reason:
        m['new_run_reason'] = reason
    for port in range(5554, 5586, 2):
        try:
            with socket.socket() as a, socket.socket() as b:
                a.bind(('127.0.0.1', port)); b.bind(('127.0.0.1', port + 1))
            if f'emulator-{port}' not in m['protected_serials']:
                break
        except OSError:
            continue
    else:
        raise ValueError('No free owned emulator port')
    m.update(serial=f'emulator-{port}', port=port)
    _persist(root, m, directory=directory, round_id=round_id)
    source = qa.snapshot(root, m, app_repo=app_repo)
    _patch_android_gradle(source)
    env = environment(root)
    avd_env = dict(env, JAVA_HOME='/Applications/Android Studio.app/Contents/jbr/Contents/Home')
    with (root / 'raw-logs/avd-create.log').open('w') as log:
        subprocess.run([str(SDK / 'cmdline-tools/22.0/bin/avdmanager'), 'create', 'avd',
                        '-n', m['avd_name'], '-p', str(root / 'device.avd'), '-d', AVD_PROFILES[profile],
                        '-k', SYSTEM_IMAGE],
                       input='no\n', text=True, env=avd_env, stdout=log, stderr=log, check=True)
    with (root / 'raw-logs/emulator.log').open('w') as log:
        proc = subprocess.Popen([str(EMULATOR), '-avd', m['avd_name'], '-port', str(port),
                                 '-no-snapshot', '-no-boot-anim', '-no-audio'], env=env,
                                stdout=log, stderr=log, start_new_session=True)
    m.update(emulator_pid=proc.pid, emulator_process_start=qa.command(['ps', '-p', str(proc.pid), '-o', 'lstart=']))
    _persist(root, m, directory=directory, round_id=round_id)
    print(root, flush=True)
    print(f'New owned Android device: {m["serial"]}; Cloud: not applicable', flush=True)


def build(root, m, flutter, *, app_repo=None, clean_build=False, directory=None, round_id=None):
    foldable = m.get('avd_profile') == FOLDABLE_PROFILE
    if foldable:
        if m.get('review_pending'):
            raise ValueError('Human review data is protected; prepare a new run to replace the reviewed App')
        # A failed build must not leave an earlier APK associated with the refreshed source snapshot.
        m.pop('apk_sha256', None)
        m.pop('signer_sha256', None)
        m['normal_entry_running'] = False
    source = qa.snapshot(root, m, app_repo=app_repo, clean_build=clean_build)
    _patch_android_gradle(source)
    incremental = bool(
        m.get('last_snapshot_incremental')
        and (root / APP_APK).is_file()
        and (source / '.dart_tool/package_config.json').is_file()
    )
    step_kind = 'incremental_build' if incremental else 'native_full_build'
    env = environment(root)
    attempt = str(time.time_ns())
    with _step_lease(
        directory, step_kind, round_id=round_id, run_id=m['run_id'], label='android-build', disk_path=root,
    ) as lease:
        workers = lease.recommended_parallelism if lease is not None else None
        gradle_cmd = ['./gradlew', ':app:assembleDevDebugAndroidTest']
        if workers:
            gradle_cmd.append(f'--max-workers={workers}')
        stages = [
            ('apk', [flutter, 'build', 'apk', '--debug', '--flavor', 'dev', '--target-platform', 'android-arm64'], source),
        ]
        if not foldable:
            stages.append(('native-tests', gradle_cmd, source / 'android'))
        if not incremental:
            stages.insert(0, ('pub', [flutter, 'pub', 'get'], source))
        for name, cmd, cwd in stages:
            print(f'Android QA build ({step_kind}): ' + name, flush=True)
            with (root / f'raw-logs/{name}-{attempt}.log').open('w') as log:
                subprocess.run(cmd, cwd=cwd, env=env, stdout=log, stderr=log, check=True)
        m['build_pruned'] = False
        verify(root, m, directory=directory, round_id=round_id)


def verify(root, m, *, directory=None, round_id=None):
    apk = qa.inside(root, root / APP_APK)
    test = None
    artifacts = [(apk, APP_ID)]
    if m.get('avd_profile') != FOLDABLE_PROFILE:
        test = qa.inside(root, root / 'app-source/build/app/outputs/apk/androidTest/dev/debug/app-dev-debug-androidTest.apk')
        artifacts.append((test, TEST_ID))
    certificates = []
    for artifact, expected in artifacts:
        data = qa.command([SDK / 'build-tools/36.0.0/aapt', 'dump', 'badging', artifact])
        if not re.search(r"package: name='" + re.escape(expected) + "'", data):
            raise ValueError('Unsafe Android artifact application ID')
        tree = qa.command([SDK / 'build-tools/36.0.0/aapt', 'dump', 'xmltree', artifact, 'AndroidManifest.xml'])
        if 'android:sharedUserId' in tree:
            raise ValueError('QA APK must not share a production user ID')
        if artifact == test:
            if not re.search(r'android:targetPackage[^\n]*"' + re.escape(APP_ID) + '"', tree):
                raise ValueError('Unsafe instrumentation target package')
        elif not re.search(r'android:authorities[^\n]*"' + re.escape(APP_ID + '.fileprovider') + '"', tree):
            raise ValueError('QA FileProvider authority must use its independent application ID')
        signature = qa.command([SDK / 'build-tools/36.0.0/apksigner', 'verify', '--print-certs', artifact], env=environment(root))
        certificates.append(re.search(r'certificate SHA-256 digest: (\w+)', signature).group(1))
        m['test_apk_sha256' if artifact == test else 'apk_sha256'] = digest(artifact)
    if len(set(certificates)) != 1:
        raise ValueError('QA App and instrumentation APK signatures must match before installation')
    m['signer_sha256'] = certificates[0]
    _persist(root, m, directory=directory, round_id=round_id)
    return apk, test


def backup(root, m):
    device(m)
    packages = qa.command([ADB, '-s', m['serial'], 'shell', 'pm', 'list', 'packages', APP_ID])
    present = ('package:' + APP_ID) in packages.splitlines()
    if present:
        adb(m, 'shell', 'am', 'force-stop', APP_ID)
        with (root / 'private-backups' / f'app-{time.time_ns()}.tar').open('wb') as file:
            adb(m, 'exec-out', 'run-as', APP_ID, 'tar', '-cf', '-', '.', stdout=file)
    m['previous_app_backed_up' if present else 'first_install_absence_confirmed'] = True
    qa.write_json(root / 'manifest.json', m)


def run(root, m, *, directory=None, round_id=None):
    if m.get('avd_profile') == FOLDABLE_PROFILE:
        raise ValueError('Use install and open the foldable QA App with device controls')
    if m.get('review_pending'):
        raise ValueError('Human review data must not be overwritten by rerunning fixtures')
    device(m)
    attempt = str(time.time_ns())
    apk, test = verify(root, m, directory=directory, round_id=round_id)
    with _step_lease(
        directory, 'device_automation', round_id=round_id, run_id=m['run_id'], label='android-run', disk_path=root,
    ):
        adb(m, 'shell', 'settings', 'put', 'global', 'device_provisioned', '1')
        adb(m, 'shell', 'settings', 'put', 'secure', 'user_setup_complete', '1')
        backup(root, m)
        adb(m, 'install', '-r', str(apk), capture_output=True)
        adb(m, 'install', '-r', str(test), capture_output=True)
        adb(m, 'shell', 'pm', 'grant', APP_ID, 'android.permission.POST_NOTIFICATIONS')
        adb(m, 'shell', 'appops', 'set', APP_ID, 'SCHEDULE_EXACT_ALARM', 'allow')
        adb(m, 'shell', 'run-as', APP_ID, 'rm', '-rf', 'files/badge-qa')
        with (root / f'raw-logs/instrumentation-{attempt}.log').open('w') as log:
            result = adb(m, 'shell', 'am', 'instrument', '-w', '-r', '-e', 'class',
                'com.tntlikely.beecount.NotificationBadgeTest', TEST_ID + '/androidx.test.runner.AndroidJUnitRunner', stdout=log, stderr=log, check=False)
        output = (root / f'raw-logs/instrumentation-{attempt}.log').read_text()
        passed = result.returncode == 0 and 'OK (1 test)' in output and 'FAILURES' not in output
        qa.write_json(root / 'evidence/execution.json', dict(status='PASS' if passed else 'FAIL',
                      instrumentation_exit_code=result.returncode, assertions_passed=passed, cloud='not-applicable'))
        m['instrumentation_passed'] = passed
        m.setdefault('native_runs', []).append(dict(attempt=attempt, status='PASS' if passed else 'FAIL', exit_code=result.returncode))
        _persist(root, m, directory=directory, round_id=round_id)
        device(m)
        exported = adb(m, 'exec-out', 'run-as', APP_ID, 'tar', '-cf', '-', 'files/badge-qa', capture_output=True, check=False)
        attempt_dir = root / 'evidence' / ('attempt-' + attempt)
        attempt_dir.mkdir()
        if exported.returncode == 0:
            with tarfile.open(fileobj=io.BytesIO(exported.stdout)) as archive:
                for entry in archive.getmembers():
                    if entry.isfile():
                        data = archive.extractfile(entry).read()
                        (attempt_dir / Path(entry.name).name).write_bytes(data)
                        (root / 'evidence' / Path(entry.name).name).write_bytes(data)
        with (attempt_dir / 'last-screen.png').open('wb') as file:
            adb(m, 'exec-out', 'screencap', '-p', stdout=file)
        if not passed:
            raise RuntimeError('Android badge assertions failed; private evidence retained')
    review(root, m, directory=directory, round_id=round_id)
    print('Android App-only badge acceptance passed', flush=True)


def review(root, m, *, directory=None, round_id=None):
    if m.get('avd_profile') == FOLDABLE_PROFILE:
        raise ValueError('Open the foldable QA App with device controls and use check-installed')
    device(m)
    apk_path = root / APP_APK
    if apk_path.is_file():
        verify(root, m, directory=directory, round_id=round_id)
    elif not m.get('apk_sha256'):
        raise ValueError('Missing verified apk_sha256 and built APK is no longer present')
    installed = qa.command([ADB, '-s', m['serial'], 'shell', 'pm', 'path', APP_ID]).split(':', 1)[1].strip()
    with (root / 'installed.apk').open('wb') as file:
        adb(m, 'exec-out', 'cat', installed, stdout=file)
    if hashlib.sha256((root / 'installed.apk').read_bytes()).hexdigest() != m['apk_sha256']:
        raise ValueError('Installed App is not the verified normal-entry binary')
    adb(m, 'shell', 'am', 'start', '-W', '-n', APP_ID + '/com.tntlikely.beecount.MainActivity', capture_output=True)
    time.sleep(3)
    with (root / 'evidence/android-normal-entry.png').open('wb') as file:
        adb(m, 'exec-out', 'screencap', '-p', stdout=file)
    m['normal_entry_running'] = bool(qa.command([ADB, '-s', m['serial'], 'shell', 'pidof', APP_ID]))
    m['review_pending'] = True
    _persist(root, m, directory=directory, round_id=round_id)
    print(f'Normal Android QA App remains available on {m["serial"]}', flush=True)


def install_foldable(root, m, *, directory=None, round_id=None):
    if m.get('avd_profile') != FOLDABLE_PROFILE or m.get('review_pending'):
        raise ValueError('Expected a foldable run that has not been handed off')
    apk = qa.inside(root, root / APP_APK)
    with _step_lease(
        directory, 'device_automation', round_id=round_id, run_id=m['run_id'],
        label='android-foldable-install', disk_path=root,
    ):
        if not m.get('apk_sha256') or not apk.is_file() or digest(apk) != m['apk_sha256']:
            raise ValueError('Run build and verify its unchanged APK before installation')
        backup(root, m)
        m['normal_entry_running'] = False
        _persist(root, m, directory=directory, round_id=round_id)
        adb(m, 'install', '-r', str(apk), capture_output=True)
    print(f'Verified QA APK installed on {m["serial"]}. Open {APP_ID} with device controls.', flush=True)


def check_installed_foldable(root, m, *, handoff=False, directory=None, round_id=None):
    if m.get('avd_profile') != FOLDABLE_PROFILE:
        raise ValueError('Expected an owned foldable QA run')
    from qa_delivery_checks import check_app
    check_app(m)
    m['normal_entry_running'] = True
    if handoff:
        m['review_pending'] = True
    _persist(root, m, directory=directory, round_id=round_id)
    print(f'Verified normal-entry APK is running on {m["serial"]}', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('prepare', 'build', 'run', 'review', 'install', 'check-installed', 'prune-build'))
    parser.add_argument('--run')
    parser.add_argument('--device-profile', choices=tuple(AVD_PROFILES), help='AVD profile for prepare (default: pixel_10)')
    parser.add_argument('--handoff', action='store_true', help='Protect run data after check-installed succeeds')
    parser.add_argument('--app-repo', help='Target BeeCount App checkout/worktree for source snapshots')
    parser.add_argument('--new-run', action='store_true', help='Create an additional Android AVD when required')
    parser.add_argument('--reason', help='Reason for creating an additional Android AVD in this round')
    parser.add_argument('--clean-build', action='store_true', help='Force a clean rebuild instead of incremental snapshot')
    parser.add_argument('--apply', action='store_true', help='Apply destructive build pruning (prune-build only)')
    parser.add_argument('--flutter', default=shutil.which('flutter'))
    add_round_arguments(parser)
    args = parser.parse_args()
    if args.device_profile and args.action != 'prepare':
        parser.error('--device-profile can be used only with prepare')
    if args.handoff and args.action != 'check-installed':
        parser.error('--handoff can be used only with check-installed')
    if args.action == 'prepare':
        prepare(args)
    else:
        if not args.run:
            parser.error('--run is required')
        root, _ = load(args.run)
        with run_lock(root):
            root, manifest = load(args.run)
            directory = _resolve_registry(args, manifest)
            round_id = args.round or manifest.get('round_id') or (
                find_round_for_run(directory, root) if directory is not None else None
            )
            if args.action == 'build':
                build(root, manifest, args.flutter, app_repo=args.app_repo,
                      clean_build=args.clean_build, directory=directory, round_id=round_id)
            elif args.action == 'run':
                run(root, manifest, directory=directory, round_id=round_id)
            elif args.action == 'install':
                install_foldable(root, manifest, directory=directory, round_id=round_id)
            elif args.action == 'check-installed':
                check_installed_foldable(root, manifest, handoff=args.handoff, directory=directory, round_id=round_id)
            elif args.action == 'prune-build':
                result = prune_run_build_artifacts(root, manifest, apply=args.apply)
                if result.get('manifest_updated'):
                    _persist(root, manifest, directory=directory, round_id=round_id)
                if args.apply and directory is not None:
                    try:
                        record_metric(directory, {
                            'action': 'prune-build', 'round_id': round_id,
                            'run_id': manifest['run_id'], 'reclaimed_bytes': result['reclaimed_bytes'],
                        })
                    except OSError:
                        pass
                print(json.dumps(result, ensure_ascii=False, indent=2))
            else:
                review(root, manifest, directory=directory, round_id=round_id)
