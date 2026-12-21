"""Reclaim only local resources registered and proved to belong to a QA round."""
from __future__ import annotations

import datetime
import json
import os
from pathlib import Path
import plistlib
import shutil
import signal
import subprocess
import time
from zipfile import BadZipFile

from pr_lifecycle import (
    PR_URL,
    checked_id,
    check_zip,
    digest,
    edit_round,
    evidence_archive_root,
    file_lock,
    find,
    pr_key,
    read_record,
    run_lock,
    write_json,
)
from qa_resources import (
    DEFAULT_DERIVED_DATA_ROOT,
    prune_run_build_artifacts,
    remove_external_build_dirs,
    verify_external_build_dir,
)
from qa_scheduler import has_active_round_lease, record_metric

QA_APP_IDS = {
    'com.tntlikely.beecount.qa',
    'com.tntlikely.beecount.officialqa',
    'com.tntlikely.beecount.officialreleaseqa',
    'com.tntlikely.beecount.skinpreview',
}
ADB = Path.home() / 'Library/Android/sdk/platform-tools/adb'
RECONCILE_DEFAULT_INTERVAL_SECONDS = 900
PR_QUERY_TIMEOUT_SECONDS = 15
PR_QUERY_RETRIES = 2
BLOCKING_CATEGORIES = {
    'blocked_identity',
    'blocked_evidence',
    'blocked_query',
    'corrupt_record',
    'pending',
}


def command(*args, timeout=30):
    return subprocess.check_output(args, text=True, timeout=timeout).strip()


def _parse_iso_timestamp(value):
    if not isinstance(value, str) or not value:
        return None
    try:
        dt = datetime.datetime.fromisoformat(value.replace('Z', '+00:00'))
        return dt.timestamp()
    except ValueError:
        return None


def query_pr_states(urls, *, timeout=PR_QUERY_TIMEOUT_SECONDS, retries=PR_QUERY_RETRIES):
    """Query GitHub PR state once per canonical URL with timeout and backoff."""
    unique = {}
    for url in urls:
        key = pr_key(url)
        unique.setdefault(key, url)
    results = {}
    for key, url in unique.items():
        last_error = None
        for attempt in range(retries + 1):
            try:
                raw = command(
                    'gh', 'pr', 'view', url, '--json', 'state,mergeCommit,mergedAt',
                    timeout=timeout,
                )
                payload = json.loads(raw)
                results[key] = {'ok': True, 'data': payload, 'url': url}
                last_error = None
                break
            except (OSError, ValueError, subprocess.SubprocessError) as error:
                last_error = str(error)
                if attempt < retries:
                    time.sleep(min(2.0, 0.5 * (2 ** attempt)))
        if last_error is not None:
            results[key] = {'ok': False, 'error': last_error, 'url': url}
    return results


def confirm_merges(record, *, pr_states=None, return_metadata=False):
    if record.get('pending_pr_repos') or not record['pr_urls']:
        raise ValueError('Waiting for PR association')
    merge_commits = {}
    merged_at = {}
    for url in record['pr_urls']:
        key = pr_key(url)
        if pr_states is not None and key in pr_states:
            entry = pr_states[key]
            if not entry.get('ok'):
                raise RuntimeError(f'PR query failed: {url} ({entry.get("error")})')
            result = entry['data']
        else:
            result = json.loads(command('gh', 'pr', 'view', url, '--json', 'state,mergeCommit'))
        if result.get('state') != 'MERGED' or not (result.get('mergeCommit') or {}).get('oid'):
            raise ValueError(f'Waiting for merge: {url}')
        merge_commits[url] = result['mergeCommit']['oid']
        ts = _parse_iso_timestamp(result.get('mergedAt'))
        if ts is not None:
            merged_at[url] = ts
    if return_metadata:
        return merge_commits, merged_at
    return merge_commits


def _resolve_verified_report_paths(report, archive_root=None, round_id=None):
    """Locate verified (html, archive) paths, falling back to durable archive of identical hash."""
    html = Path(report['html']).resolve()
    archive = Path(report['zip']).resolve()
    expected_sha = report.get('zip_sha256')
    if html.is_file() and archive.is_file():
        return html, archive

    # Fallback 1: explicit archived_* fields on the report
    archived_html = Path(report['archived_html']).resolve() if report.get('archived_html') else None
    archived_zip = Path(report['archived_zip']).resolve() if report.get('archived_zip') else None
    if archived_html and archived_zip and archived_html.is_file() and archived_zip.is_file():
        return archived_html, archived_zip

    # Fallback 2: durable archive keyed by round_id & expected_sha
    if archive_root and round_id and expected_sha:
        version_dir = Path(archive_root) / round_id / expected_sha
        if version_dir.is_dir():
            zips = sorted(version_dir.glob('*.zip'))
            htmls = sorted(version_dir.glob('*.html'))
            if zips and htmls:
                return htmls[0].resolve(), zips[0].resolve()

    return html, archive


def verify_reports(record, *, archive_root=None):
    reports = record.get('reports') or ([record['report']] if record.get('report') else [])
    round_id = record.get('id')
    for report in reports:
        html, archive = _resolve_verified_report_paths(
            report, archive_root=archive_root, round_id=round_id,
        )
        for item in record.get('runs', []):
            run = Path(item['root']).resolve()
            if html.is_relative_to(run) or archive.is_relative_to(run):
                raise ValueError('Report is inside an owned run')
        expected_sha = report.get('zip_sha256')
        if not expected_sha:
            raise ValueError('Recorded report is missing zip_sha256')
        if not html.is_file() or not archive.is_file() or digest(archive) != expected_sha:
            raise ValueError('The independent report or its recorded ZIP has changed')
        check_zip(archive)


def load_identity(item):
    root = Path(item['root'])
    manifest = root / 'manifest.json'
    marker = root / '.qa-owner'
    if (root.resolve() != root or not root.is_dir() or root.stat().st_uid != os.getuid() or
            root.stat().st_mode & 0o077 or manifest.is_symlink() or marker.is_symlink() or
            str(manifest) != item['manifest']):
        raise ValueError('Run ownership or canonical paths differ')
    identity = json.loads(manifest.read_text())
    run_id = item.get('id', item.get('run_id'))
    if (marker.read_text().strip() != run_id or identity['run_id'] != run_id or
            identity['root'] != str(root) or identity['app_id'] not in QA_APP_IDS):
        raise ValueError('Run ownership marker or QA app identity differs')
    return root, identity


def wait_until(predicate, label):
    for _ in range(40):
        if predicate():
            return
        time.sleep(0.25)
    raise RuntimeError(f'{label} is still present')


def process_start(pid):
    probe = subprocess.run(['ps', '-p', str(pid), '-o', 'lstart='],
                           text=True, capture_output=True, timeout=10)
    return probe.stdout.strip() if probe.returncode == 0 else None


def process_paths(pid, *, cwd_only=False):
    args = ['lsof', '-nP', '-a', '-p', str(pid), '-Fn']
    if cwd_only:
        args += ['-d', 'cwd']
    probe = subprocess.run(args, text=True, capture_output=True, timeout=10)
    return {line[1:] for line in probe.stdout.splitlines() if line.startswith('n/')}


def stop_cloud(root, identity, apply):
    pid = identity.get('cloud_pid')
    start = process_start(pid) if pid else None
    if not start:
        return
    if (start != identity.get('cloud_process_start') or
            'uvicorn qa_server:app' not in command('ps', '-p', str(pid), '-o', 'args=') or
            str(root / 'cloud-runtime') not in process_paths(pid, cwd_only=True)):
        raise ValueError('Cloud PID, command or working directory differs')
    if apply:
        os.kill(pid, signal.SIGTERM)
        wait_until(lambda: process_start(pid) != start, 'Owned Cloud service')


def ios_devices():
    groups = json.loads(command('xcrun', 'simctl', 'list', 'devices', '-j'))['devices']
    return [(runtime, device) for runtime, group in groups.items() for device in group]


def cleanup_ios(identity, apply):
    udid = identity.get('udid')
    if not udid:
        if identity.get('device_name') and any(
                device['name'] == identity['device_name'] and runtime == identity.get('runtime')
                for runtime, device in ios_devices()):
            raise ValueError('Device allocation needs an exact UDID before cleanup')
        return
    if udid in identity['protected_udids'] or identity.get('reused_existing_qa_device'):
        raise ValueError('The simulator is protected or belongs to another run')
    devices = [(runtime, device) for runtime, device in ios_devices() if device['udid'] == udid]
    if not devices:
        if (Path.home() / 'Library/Developer/CoreSimulator/Devices' / udid).exists():
            raise ValueError('Simulator data still exists outside the device inventory')
        return
    runtime, device = devices[0]
    if (len(devices) != 1 or runtime != identity['runtime'] or
            device['name'] != identity['device_name']):
        raise ValueError('Simulator name or runtime changed')
    storage = Path(device['dataPath']).parent if device.get('dataPath') else (
        Path.home() / 'Library/Developer/CoreSimulator/Devices' / udid)
    for info in (storage / 'data/Containers/Bundle/Application').glob('*/*.app/Info.plist'):
        app_id = plistlib.loads(info.read_bytes()).get('CFBundleIdentifier', '')
        if not any(app_id == allowed or app_id.startswith(allowed + '.') for allowed in QA_APP_IDS):
            raise ValueError('Simulator contains an application outside the verified BeeCount QA IDs')
    if apply:
        if device['state'] != 'Shutdown':
            command('xcrun', 'simctl', 'shutdown', udid)
        command('xcrun', 'simctl', 'delete', udid)
        wait_until(lambda: not storage.exists() and
                   all(current['udid'] != udid for _, current in ios_devices()),
                   'Owned simulator')


def current_android_serials():
    return {line.split()[0] for line in command(ADB, 'devices').splitlines()[1:] if line.strip()}


def cleanup_android(root, identity, apply):
    if 'serial' not in identity and not (root / 'device.avd').exists():
        return
    serial, avd = identity['serial'], identity['avd_name']
    if (not serial.startswith('emulator-') or serial in identity['protected_serials'] or
            avd in identity['protected_avds'] or
            identity['android_app_id'] != 'com.tntlikely.beecount.qa.dev.debug'):
        raise ValueError('Expected a disposable Android QA AVD')
    pid = identity.get('emulator_pid')
    start = process_start(pid) if pid else None
    actual = None
    if serial in current_android_serials():
        actual = command(ADB, '-s', serial, 'emu', 'avd', 'name').splitlines()[0]
    if actual == avd or start:
        own_avd = str(root / 'device.avd') + '/'
        if (actual != avd or not start or start != identity.get('emulator_process_start') or
                not any(path.startswith(own_avd) for path in process_paths(pid))):
            raise ValueError('Android emulator identity or AVD location differs')
        if apply:
            command(ADB, '-s', serial, 'emu', 'kill')
            wait_until(lambda: process_start(pid) != start, 'Owned Android emulator')


def _merged_external_dirs(item, identity=None):
    seen = {}
    for source in (item.get('external_build_dirs') or [], (identity or {}).get('external_build_dirs') or []):
        for entry in source:
            if isinstance(entry, dict) and entry.get('path'):
                seen[entry['path']] = entry
    return [seen[key] for key in sorted(seen)]


def process_run(item, apply, *, derived_data_root=DEFAULT_DERIVED_DATA_ROOT):
    root, identity = load_identity(item)
    external_dirs = _merged_external_dirs(item, identity)
    with run_lock(root):
        root, identity = load_identity(item)
        external_dirs = _merged_external_dirs(item, identity)
        # Check all identities before stopping or deleting any resource.
        stop_cloud(root, identity, False)
        device = cleanup_android if identity.get('android_app_id') else None
        if device:
            device(root, identity, False)
        else:
            cleanup_ios(identity, False)
        external_results = remove_external_build_dirs(
            external_dirs, root, apply=False, derived_data_root=derived_data_root,
        )
        if apply:
            stop_cloud(root, identity, True)
            if device:
                device(root, identity, True)
            else:
                cleanup_ios(identity, True)
            external_results = remove_external_build_dirs(
                external_dirs, root, apply=True, derived_data_root=derived_data_root,
            )
            shutil.rmtree(root)
            if root.exists():
                raise RuntimeError('Run directory is still present')
    return {
        'run_id': identity['run_id'],
        'root': str(root),
        'udid': identity.get('udid'),
        'serial': identity.get('serial'),
        'cloud_pid': identity.get('cloud_pid'),
        'cloud_process_start': identity.get('cloud_process_start'),
        'emulator_pid': identity.get('emulator_pid'),
        'emulator_process_start': identity.get('emulator_process_start'),
        'external_build_dirs': external_dirs,
        'external_cleanup': external_results,
        'state': 'removed' if apply else 'ready',
    }


def verify_disappeared(intent, *, apply=False, derived_data_root=DEFAULT_DERIVED_DATA_ROOT):
    """Verify a vanished run's external resources are truly absent (or safely reclaim registered DerivedData)."""
    udid = intent.get('udid')
    if udid and (any(device['udid'] == udid for _, device in ios_devices()) or
                 (Path.home() / 'Library/Developer/CoreSimulator/Devices' / udid).exists()):
        raise ValueError('Simulator is still present after interrupted cleanup')

    for pid_key, start_key in (
        ('cloud_pid', 'cloud_process_start'),
        ('emulator_pid', 'emulator_process_start'),
    ):
        pid = intent.get(pid_key)
        if pid:
            current_start = process_start(pid)
            if current_start:
                expected_start = intent.get(start_key)
                if not expected_start or current_start == expected_start:
                    raise ValueError('A recorded process still needs ownership verification')

    external_dirs = intent.get('external_build_dirs') or []
    external_results = []
    if external_dirs:
        root = Path(intent['root'])
        for entry in external_dirs:
            resolved, status = verify_external_build_dir(
                entry, root, derived_data_root=derived_data_root,
            )
            if status == 'present' and resolved is not None:
                if apply:
                    external_results.extend(remove_external_build_dirs(
                        [entry], root, apply=True, derived_data_root=derived_data_root,
                    ))
                else:
                    raise ValueError(f'Registered external build dir still exists: {resolved}')
            else:
                external_results.append({'path': entry.get('path'), 'state': 'absent', 'bytes': 0})

    result = dict(intent, state='verified_absent' if not apply else 'removed', verified_absent=True)
    if external_results:
        result['external_cleanup'] = external_results
    return result


def _has_verifiable_external_identity(item):
    """True when the registry holds enough minimal identity to verify a vanished run."""
    if not item.get('id', item.get('run_id')) or not item.get('root'):
        return False
    # At least one concrete identity marker captured during creation (not just a bare path!).
    return any(
        item.get(key) is not None
        for key in ('udid', 'serial', 'cloud_pid', 'emulator_pid', 'mode')
    )


def cleanup_round(
    directory,
    round_id,
    apply,
    end_review,
    *,
    pr_states=None,
    derived_data_root=DEFAULT_DERIVED_DATA_ROOT,
):
    archive_root = evidence_archive_root(directory)
    with edit_round(directory, round_id, persist=apply) as record:
        if record.get('cleanup_receipt'):
            return {'round': round_id, 'state': 'already cleaned'}
        if record.get('keep_after_merge') and not end_review:
            return {'round': round_id, 'state': 'retained by request'}
        active_leases = has_active_round_lease(
            directory, round_id,
            {item.get('id', item.get('run_id')) for item in record.get('runs', [])},
        )
        if active_leases:
            raise ValueError(
                f'Active QA scheduler step is running for round {round_id}: '
                + ', '.join(lease.get('step_kind', 'step') for lease in active_leases)
            )
        merged_at = {}
        if end_review:
            merges = {}
        else:
            merges, merged_at = confirm_merges(record, pr_states=pr_states, return_metadata=True)
        verify_reports(record, archive_root=archive_root)
        outcomes = []
        completed = record.setdefault('removed_runs', {})
        intents = record.setdefault('cleanup_intent', {})
        registry_file = directory / (round_id + '.json')
        for item in record.get('runs', []):
            path = item['root']
            try:
                if path in completed and not Path(path).exists():
                    outcomes.append(completed[path])
                    continue
                if path in intents and not Path(path).exists():
                    result = verify_disappeared(
                        intents[path], apply=apply, derived_data_root=derived_data_root,
                    )
                elif not Path(path).exists() and _has_verifiable_external_identity(item):
                    # Directory vanished without an intent, but external registry recorded minimal identity.
                    # Only report verified_absent if every recorded external resource is proved absent!
                    result = verify_disappeared(
                        item, apply=apply, derived_data_root=derived_data_root,
                    )
                    if not apply:
                        result['state'] = 'verified_absent'
                else:
                    result = process_run(item, False, derived_data_root=derived_data_root)
                    if apply:
                        intents[path] = result
                        write_json(registry_file, record)
                        result = process_run(item, True, derived_data_root=derived_data_root)
                if apply:
                    completed[path] = result
                    write_json(registry_file, record)
                outcomes.append(result)
            except (BadZipFile, OSError, KeyError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
                outcomes.append({'root': path, 'state': 'pending', 'reason': str(error)})
        pending = any(result['state'] == 'pending' for result in outcomes)
        all_verified_absent = bool(outcomes) and all(
            result['state'] == 'verified_absent' for result in outcomes
        )
        if pending:
            state = 'pending'
        elif apply:
            state = 'removed'
        elif all_verified_absent:
            state = 'verified_absent'
        else:
            state = 'ready'
        receipt = {
            'round': round_id,
            'state': state,
            'merge_commits': merges,
            'ended_review': end_review,
            'runs': outcomes,
            'recorded_at': time.time(),
        }
        if apply:
            record['removed_runs'] = completed
            record['last_cleanup'] = receipt
            if not pending:
                record['cleanup_receipt'] = receipt
                try:
                    latest_merge = max(merged_at.values()) if merged_at else None
                    record_metric(directory, {
                        'action': 'cleanup',
                        'round_id': round_id,
                        'run_count': len(outcomes),
                        'ended_review': end_review,
                        'merge_to_cleanup_seconds': (
                            round(max(0.0, time.time() - latest_merge), 2)
                            if latest_merge is not None else None
                        ),
                    })
                except OSError:
                    pass
        return receipt


def cleanup(directory, target, *, apply=False, end_review=False,
            derived_data_root=DEFAULT_DERIVED_DATA_ROOT):
    ids = [Path(path).stem for path in find(directory, target)] if PR_URL.fullmatch(target) else [
        checked_id(target)]
    if not ids:
        print('No local QA round is associated with this PR.')
        return True
    success = True
    for round_id in ids:
        try:
            result = cleanup_round(
                directory, round_id, apply, end_review,
                derived_data_root=derived_data_root,
            )
        except (BadZipFile, OSError, KeyError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
            result = {'round': round_id, 'state': 'pending', 'reason': str(error)}
        print(json.dumps(result, ensure_ascii=False))
        success = success and result['state'] != 'pending'
    return success


def prune_round_builds(directory, round_id, *, run_id=None, apply=False,
                       derived_data_root=DEFAULT_DERIVED_DATA_ROOT):
    """Preview or release regenerable build files for runs in a round, keeping devices/data intact."""
    round_id = checked_id(round_id)
    results = []
    ok = True
    with edit_round(directory, round_id, persist=apply) as record:
        if record.get('cleanup_receipt'):
            raise ValueError(f'Round {round_id} has already been cleaned up')
        runs = record.get('runs', [])
        if run_id:
            runs = [item for item in runs if item.get('id', item.get('run_id')) == run_id]
            if not runs:
                raise ValueError(f'Run {run_id} not found in round {round_id}')
        for item in runs:
            try:
                root, manifest = load_identity(item)
                with run_lock(root):
                    root, manifest = load_identity(item)
                    outcome = prune_run_build_artifacts(
                        root, manifest, apply=apply, derived_data_root=derived_data_root,
                    )
                    if outcome.get('manifest_updated'):
                        write_json(root / 'manifest.json', manifest)
                    if apply:
                        item['build_pruned'] = True
                        if manifest.get('normal_build_record'):
                            item['normal_build_record'] = manifest['normal_build_record']
                    results.append(outcome)
            except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
                ok = False
                results.append({'root': item.get('root'), 'state': 'pending', 'reason': str(error)})
    total_reclaimed = sum(entry.get('reclaimed_bytes', 0) for entry in results)
    if apply and ok:
        try:
            record_metric(directory, {
                'action': 'prune-build',
                'round_id': round_id,
                'reclaimed_bytes': total_reclaimed,
                'run_count': len(results),
            })
        except OSError:
            pass
    return {
        'round': round_id,
        'apply': apply,
        'reclaimed_bytes': total_reclaimed,
        'runs': results,
    }, ok


def _auto_disable_file(directory: Path) -> Path:
    return Path(directory).parent / 'auto-reconcile.disabled'


def _reconcile_state_file(directory: Path) -> Path:
    return Path(directory).parent / 'reconcile-state.json'


def _reconcile_lock_file(directory: Path) -> Path:
    return Path(directory).parent / 'reconcile.lock'


def configure_auto_reconcile(directory, *, enable=None, reason=None):
    Path(directory).parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    flag = _auto_disable_file(directory)
    if enable is True:
        flag.unlink(missing_ok=True)
    elif enable is False:
        write_json(flag, {
            'disabled': True,
            'reason': reason or 'disabled by user',
            'updated_at': time.time(),
        })
    env_disabled = os.environ.get('BEECOUNT_QA_AUTO_RECONCILE', '').strip().lower() in ('0', 'false', 'off', 'no')
    file_data = {}
    if flag.is_file():
        try:
            file_data = json.loads(flag.read_text(encoding='utf-8'))
        except (OSError, ValueError):
            file_data = {'disabled': True, 'reason': 'disable marker present'}
    state_data = {}
    state_file = _reconcile_state_file(directory)
    if state_file.is_file():
        try:
            state_data = json.loads(state_file.read_text(encoding='utf-8'))
        except (OSError, ValueError):
            state_data = {}
    return {
        'enabled': not env_disabled and not flag.is_file(),
        'env_disabled': env_disabled,
        'disable_file': str(flag),
        'disable_info': file_data or None,
        'last_state': state_data or None,
    }


def _check_retained_health(record):
    warnings = []
    for item in record.get('runs', []):
        root = Path(item['root'])
        if not root.exists():
            warnings.append(f'保留目录已不存在: {root}')
            continue
        try:
            load_identity(item)
        except (OSError, KeyError, ValueError) as error:
            warnings.append(f'保留环境身份异常 ({root.name}): {error}')
    return warnings


def _classify_run_blockers(record, directory, *, derived_data_root=DEFAULT_DERIVED_DATA_ROOT):
    """Return ('active'|'blocked_identity'|None, reasons) for a round's runs."""
    active_leases = has_active_round_lease(
        directory, record['id'],
        {item.get('id', item.get('run_id')) for item in record.get('runs', [])},
    )
    if active_leases:
        return 'active', [
            '活跃调度步骤: ' + ', '.join(lease.get('step_kind', 'step') for lease in active_leases)
        ]

    completed = record.get('removed_runs', {})
    intents = record.get('cleanup_intent', {})
    identity_errors = []
    active_errors = []
    for item in record.get('runs', []):
        path = item['root']
        if path in completed and not Path(path).exists():
            continue
        if not Path(path).exists():
            if path in intents:
                try:
                    verify_disappeared(intents[path], apply=False, derived_data_root=derived_data_root)
                except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
                    identity_errors.append(f'{path}: {error}')
            elif _has_verifiable_external_identity(item):
                try:
                    verify_disappeared(item, apply=False, derived_data_root=derived_data_root)
                except (OSError, KeyError, ValueError, subprocess.SubprocessError) as error:
                    identity_errors.append(f'{path}: {error}')
            else:
                identity_errors.append(f'{path}: 目录不存在且缺少删除意图或外部设备身份')
            continue
        try:
            root, _ = load_identity(item)
            with run_lock(root):
                pass
        except BlockingIOError:
            active_errors.append(f'{path}: 正被活跃 QA 进程持锁占用')
        except (OSError, KeyError, ValueError) as error:
            identity_errors.append(f'{path}: {error}')
    if active_errors:
        return 'active', active_errors
    if identity_errors:
        return 'blocked_identity', identity_errors
    return None, []


def reconcile(
    directory,
    *,
    apply=False,
    auto=False,
    force=False,
    query_github=True,
    min_interval_seconds=RECONCILE_DEFAULT_INTERVAL_SECONDS,
    derived_data_root=DEFAULT_DERIVED_DATA_ROOT,
):
    """Inspect all registered rounds and optionally reclaim those safely eligible after PR merge.

    Never passes --end-review. Returns (summary_dict, exit_code) where exit_code is 0 for normal
    waiting/success and 1 when any corrupt record, query failure, evidence error, or identity blocker exists.
    """
    directory = Path(directory)
    directory.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    lock_path = _reconcile_lock_file(directory)
    try:
        lock_ctx = file_lock(lock_path, wait=not auto)
        lock_ctx.__enter__()
    except BlockingIOError:
        return {
            'skipped': True,
            'reason': 'another reconcile process holds the shared mutex',
            'categories': {},
            'rounds': [],
        }, 0

    try:
        cfg = configure_auto_reconcile(directory)
        if auto and not cfg['enabled']:
            return {
                'skipped': True,
                'reason': 'auto-reconcile is disabled',
                'disable_info': cfg.get('disable_info'),
                'categories': {},
                'rounds': [],
            }, 0

        if auto and not force and cfg.get('last_state'):
            last_run = float(cfg['last_state'].get('last_run_at') or 0.0)
            if (time.time() - last_run) < min_interval_seconds:
                return {
                    'skipped': True,
                    'reason': f'throttled (last ran {time.time() - last_run:.0f}s ago)',
                    'categories': {},
                    'rounds': [],
                }, 0

        entries = []
        valid_records = []
        pr_urls_to_query = []
        archive_root = evidence_archive_root(directory)

        if directory.is_dir():
            for path in sorted(directory.glob('*.json')):
                try:
                    record, _ = read_record(path)
                except (OSError, ValueError, KeyError) as error:
                    entries.append({
                        'round': path.stem,
                        'file': str(path),
                        'category': 'corrupt_record',
                        'reason': str(error),
                    })
                    continue
                valid_records.append(record)
                # Only query PRs for rounds that actually have runs, no cleanup receipt,
                # are not retained, have bound PRs, and no pending PR repos.
                if (
                    query_github
                    and record.get('runs')
                    and not record.get('cleanup_receipt')
                    and not record.get('keep_after_merge')
                    and record.get('pr_urls')
                    and not record.get('pending_pr_repos')
                ):
                    pr_urls_to_query.extend(record['pr_urls'])

        pr_states = query_pr_states(pr_urls_to_query) if (query_github and pr_urls_to_query) else {}

        for record in valid_records:
            round_id = record['id']
            runs = record.get('runs', [])
            if not runs:
                entries.append({
                    'round': round_id,
                    'category': 'no_runs',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': 0,
                })
                continue

            if record.get('cleanup_receipt'):
                entries.append({
                    'round': round_id,
                    'category': 'already_cleaned',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                })
                continue

            if record.get('keep_after_merge'):
                warnings = _check_retained_health(record)
                entry = {
                    'round': round_id,
                    'category': 'retained',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                }
                if warnings:
                    entry['warnings'] = warnings
                entries.append(entry)
                continue

            if not record.get('pr_urls') or record.get('pending_pr_repos'):
                # Separate failed prepare without reports/PRs from normal waiting_pr.
                has_report = bool(record.get('report') or record.get('reports'))
                all_missing_device = all(
                    not item.get('udid') and not item.get('serial') and not Path(item['root']).exists()
                    for item in runs
                )
                category = 'failed_prepare' if (not record.get('pr_urls') and not has_report and all_missing_device) else 'waiting_pr'
                entries.append({
                    'round': round_id,
                    'category': category,
                    'pr_urls': record.get('pr_urls', []),
                    'pending_pr_repos': record.get('pending_pr_repos', []),
                    'run_count': len(runs),
                })
                continue

            if not query_github:
                blocker, reasons = _classify_run_blockers(
                    record, directory, derived_data_root=derived_data_root,
                )
                entry = {
                    'round': round_id,
                    'category': blocker or 'waiting_merge',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'note': 'offline mode: GitHub merge state not queried',
                }
                if reasons:
                    entry['reasons'] = reasons
                entries.append(entry)
                continue

            # Check GitHub PR states (deduplicated)
            query_errors = []
            unmerged = []
            for url in record['pr_urls']:
                info = pr_states.get(pr_key(url))
                if not info or not info.get('ok'):
                    query_errors.append(f'{url}: {(info or {}).get("error", "query missing")}')
                else:
                    data = info['data']
                    state = data.get('state')
                    oid = (data.get('mergeCommit') or {}).get('oid')
                    if state != 'MERGED' or not oid:
                        unmerged.append({'url': url, 'state': state or 'UNKNOWN'})

            if query_errors:
                entries.append({
                    'round': round_id,
                    'category': 'blocked_query',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'reasons': query_errors,
                })
                continue

            if unmerged:
                entries.append({
                    'round': round_id,
                    'category': 'waiting_merge',
                    'pr_urls': record.get('pr_urls', []),
                    'unmerged': unmerged,
                    'run_count': len(runs),
                })
                continue

            # All PRs are confirmed MERGED with mergeCommit OID!
            # Check active locks/leases, evidence, and ownership identities.
            blocker, reasons = _classify_run_blockers(
                record, directory, derived_data_root=derived_data_root,
            )
            if blocker == 'active':
                entries.append({
                    'round': round_id,
                    'category': 'active',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'reasons': reasons,
                })
                continue

            try:
                verify_reports(record, archive_root=archive_root)
            except (BadZipFile, OSError, KeyError, ValueError) as error:
                entries.append({
                    'round': round_id,
                    'category': 'blocked_evidence',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'reasons': [str(error)],
                })
                continue

            if blocker == 'blocked_identity':
                entries.append({
                    'round': round_id,
                    'category': 'blocked_identity',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'reasons': reasons,
                })
                continue

            # Safe to preview or apply cleanup (end_review is ALWAYS False in reconcile!).
            try:
                receipt = cleanup_round(
                    directory, round_id, apply=apply, end_review=False,
                    pr_states=pr_states, derived_data_root=derived_data_root,
                )
            except (BadZipFile, OSError, KeyError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
                entries.append({
                    'round': round_id,
                    'category': 'blocked_identity',
                    'pr_urls': record.get('pr_urls', []),
                    'run_count': len(runs),
                    'reasons': [str(error)],
                })
                continue

            state = receipt.get('state')
            if state == 'pending':
                category = 'blocked_identity'
            elif state in ('removed', 'ready', 'verified_absent'):
                category = state
            elif state == 'already cleaned':
                category = 'already_cleaned'
            elif state == 'retained by request':
                category = 'retained'
            else:
                category = 'pending'
            entry = {
                'round': round_id,
                'category': category,
                'pr_urls': record.get('pr_urls', []),
                'run_count': len(runs),
                'receipt': receipt,
            }
            entries.append(entry)

        counts = {}
        for item in entries:
            cat = item['category']
            counts[cat] = counts.get(cat, 0) + 1

        has_blockers = any(item['category'] in BLOCKING_CATEGORIES for item in entries)
        exit_code = 1 if has_blockers else 0
        summary = {
            'timestamp': time.time(),
            'apply': apply,
            'auto': auto,
            'query_github': query_github,
            'queried_unique_prs': len(pr_states),
            'total_rounds': len(entries),
            'counts': counts,
            'exit_code': exit_code,
            'rounds': entries,
        }

        prev_state = cfg.get('last_state') or {}
        state_record = {
            'last_run_at': summary['timestamp'],
            'last_success_at': summary['timestamp'] if exit_code == 0 else prev_state.get('last_success_at'),
            'last_apply': apply,
            'last_counts': counts,
            'last_exit_code': exit_code,
        }
        try:
            write_json(_reconcile_state_file(directory), state_record)
        except OSError:
            pass
        return summary, exit_code
    finally:
        lock_ctx.__exit__(None, None, None)


def trigger_overdue_reconcile(directory, *, min_interval_seconds=RECONCILE_DEFAULT_INTERVAL_SECONDS):
    """Best-effort throttled reconcile triggered before prepare; never blocks or raises."""
    cfg = configure_auto_reconcile(directory)
    if not cfg['enabled']:
        return None
    last_run = float((cfg.get('last_state') or {}).get('last_run_at') or 0.0)
    if (time.time() - last_run) < min_interval_seconds:
        return None
    summary, _ = reconcile(
        directory,
        apply=False,
        auto=True,
        force=False,
        query_github=True,
        min_interval_seconds=min_interval_seconds,
    )
    return summary
