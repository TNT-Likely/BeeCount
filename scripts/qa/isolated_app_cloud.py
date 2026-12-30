#!/usr/bin/env python3
"""Isolated iOS + live Cloud acceptance. Only owned QA resources may be mutated."""
import argparse
from contextlib import closing, nullcontext
import hashlib
import io
import json
import os
from pathlib import Path
import plistlib
import secrets
import shutil
import signal
import socket
import sqlite3
import subprocess
import sys
import tarfile
import tempfile
import time
import urllib.parse
import urllib.request

from pr_lifecycle import (
    add_round_arguments,
    checked_id,
    default_registry_repo,
    file_lock,
    find_round_for_run,
    read_record,
    register_prepared_run,
    registry,
    run_lock,
    sync_run_metadata,
    write_json,
)
from qa_resources import (
    build_normal_record,
    find_workspace_derived_data,
    ios_flutter_payload_info,
    merge_external_build_dirs,
    prune_run_build_artifacts,
    resolve_qa_temp_dir,
    sha256_file,
)
from qa_scheduler import acquire_step_lease, record_metric

APP_ID = 'com.tntlikely.beecount.qa'
GROUP_ID = 'group.com.tntlikely.beecount.qa'
PROJECT = Path(__file__).resolve().parents[2]
OVERLAY_FILES = {
    'ios/Flutter/Debug.xcconfig',
    'ios/Flutter/Release.xcconfig',
    'ios/Runner.xcodeproj/project.pbxproj',
    'ios/Runner/Runner.entitlements',
    'ios/BeeCountWidgetExtension.entitlements',
    'ios/Runner/Info.plist',
    'lib/main.dart',
}
SCENARIOS = {
    'transaction-receipt': 'integration_test/transaction_receipt_live_test.dart',
    'account-balance-trust': 'integration_test/account_balance_trust_live_test.dart',
    'unified-accounts-overhaul': 'integration_test/unified_accounts_overhaul_live_test.dart',
    'transaction-copy': 'integration_test/transaction_copy_live_test.dart',
    'transaction-move': 'integration_test/transaction_ledger_move_live_test.dart',
    'category-parent': 'integration_test/category_parent_live_test.dart',
    'parent-category-recording': 'integration_test/parent_category_recording_live_test.dart',
    'category-delete': 'integration_test/category_delete_live_test.dart',
    'web-transaction-images': 'integration_test/web_transaction_images_live_test.dart',
    'mcp-receipt-attachments': 'integration_test/mcp_receipt_attachments_live_test.dart',
    'recurring-consolidation': 'integration_test/recurring_consolidation_live_test.dart',
    'recurring-cloud': 'integration_test/recurring_cloud_live_test.dart',
    'cloud-version-compatibility': 'integration_test/cloud_version_compatibility_live_test.dart',
    'asset-composition-donut': 'integration_test/asset_composition_donut_live_test.dart',
    'ai-hub-unified': 'integration_test/ai_hub_unified_live_test.dart',
}


def command(args, **kwargs):
    return subprocess.check_output([str(a) for a in args], **kwargs).decode().strip()


def inside(root, path):
    root, path = Path(root).resolve(), Path(path)
    if path.is_symlink() or root not in path.resolve().parents:
        raise ValueError('QA path is not owned by this run')
    for parent in path.parents:
        if parent.resolve() == root:
            break
        if parent.is_symlink():
            raise ValueError('QA path has a symlinked parent')
    return path.resolve()


def load_run(path):
    root = Path(path)
    if root.is_symlink():
        raise ValueError('QA root must not be a symlink')
    root = root.resolve()
    manifest = json.loads((root / 'manifest.json').read_text())
    if Path(manifest['root']).resolve() != root or (root / '.qa-owner').read_text() != manifest['run_id']:
        raise ValueError('QA ownership marker does not match manifest')
    for name in ('cloud-data', 'cloud-runtime', 'cloud-source', 'evidence', 'raw-logs'):
        inside(root, root / name)
    if manifest['app_id'] != APP_ID:
        raise ValueError('Expected independent QA app ID')
    return root, manifest


def device(manifest):
    udid = manifest['udid']
    if udid in manifest['protected_udids']:
        raise ValueError('Refusing to mutate an existing simulator')
    devices = json.loads(command(['xcrun', 'simctl', 'list', 'devices', '-j']))['devices']
    matches = [d for ds in devices.values() for d in ds if d['udid'] == udid]
    if len(matches) != 1 or matches[0]['name'] != manifest['device_name']:
        raise ValueError('QA simulator identity no longer matches')
    return matches[0]


def export_commit(repo, sha, target):
    target.mkdir(parents=True, exist_ok=True)
    archive = subprocess.check_output(['git', '-C', str(repo), 'archive', sha])
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for entry in tar.getmembers():
            inside(target, target / entry.name)
            if entry.issym() or entry.islnk():
                raise ValueError('Source archive contains a link; review before exporting')
        tar.extractall(target, filter='data')


def _resolve_registry_dir(args=None, manifest=None):
    explicit = getattr(args, 'registry_repo', None) if args is not None else None
    if not explicit and manifest:
        explicit = manifest.get('registry_repo')
    try:
        return registry(default_registry_repo(explicit))
    except (OSError, subprocess.SubprocessError):
        return None


def _resolve_round_id(directory, root, args=None, manifest=None):
    round_id = getattr(args, 'round', None) if args is not None else None
    if not round_id and manifest:
        round_id = manifest.get('round_id')
    if not round_id and directory is not None:
        round_id = find_round_for_run(directory, root)
    return round_id


def _persist_manifest(root, manifest, *, directory=None, round_id=None):
    write_json(root / 'manifest.json', manifest)
    if directory is not None:
        try:
            sync_run_metadata(directory, round_id or manifest.get('round_id'), root, manifest)
        except (OSError, ValueError):
            pass


def _step_lease(directory, step_kind, *, round_id=None, run_id=None, label=None, disk_path=None):
    if directory is None:
        return nullcontext(None)
    return acquire_step_lease(
        directory,
        step_kind,
        round_id=round_id,
        run_id=run_id,
        label=label,
        disk_path=disk_path,
    )


def _advisory_skill_check(app_repo):
    """Warn if the target worktree's project skills drift from the main checkout; never mutate."""
    script_dir = PROJECT / 'scripts/agents'
    if not (script_dir / 'project_skills.py').is_file():
        return
    try:
        if str(script_dir) not in sys.path:
            sys.path.insert(0, str(script_dir))
        import project_skills
        check = project_skills.check_freshness(Path(app_repo), PROJECT)
        if not check['ok']:
            stale = ', '.join(check.get('stale_skills', [])) or 'skill mismatch'
            print(
                f'QA 提示：目标工作区的项目 skill 与主 checkout 不一致 ({stale})；'
                f'请继续使用主 checkout 的脚本并传 --app-repo，不自动覆盖目标目录。',
                flush=True,
            )
    except Exception:
        pass


def _maybe_trigger_overdue_reconcile(directory):
    """Best-effort, throttled reconcile check before prepare; never blocks or fails prepare."""
    if directory is None:
        return
    try:
        from qa_cleanup import trigger_overdue_reconcile
        trigger_overdue_reconcile(directory)
    except Exception:
        pass


def read_skill_identity(args):
    """新环境默认绑定项目 skill；保留旧命令的来源定位能力。"""
    if args.skill_dir:
        source = Path(args.skill_dir).expanduser().resolve()
    elif args.skill_repo:
        repo = Path(args.skill_repo).expanduser().resolve()
        source = repo / '.agents/skills/isolated-app-cloud-qa'
        if not source.is_dir():
            source = repo / 'plugins/app-cloud-qa/skills/isolated-app-cloud-qa'
    else:
        source = PROJECT / '.agents/skills/isolated-app-cloud-qa'
    if not (source / 'SKILL.md').is_file():
        raise ValueError('QA skill missing: use the project .agents/skills directory or --skill-dir')
    digest = hashlib.sha256()
    for path in sorted(source.rglob('*')):
        if path.is_symlink():
            raise ValueError('QA skill resources must be regular files inside the skill directory')
        if path.is_file():
            digest.update(str(path.relative_to(source)).encode() + b'\0' + path.read_bytes())
    version = None
    for line in (source / 'SKILL.md').read_text().splitlines():
        if line.startswith('  version:'):
            version = line.split(':', 1)[1].strip().strip('"\'')
            break
    return source, dict(
        skill_sha=command(['git', '-C', source, 'rev-parse', 'HEAD']),
        skill_source_hash=digest.hexdigest(), skill_version=version)


def _cloud_process_alive(manifest):
    pid = manifest.get('cloud_pid')
    if not pid:
        return False
    probe = subprocess.run(['ps', '-p', str(pid), '-o', 'lstart='], capture_output=True, text=True)
    if probe.returncode != 0 or probe.stdout.strip() != manifest.get('cloud_process_start'):
        return False
    args_probe = subprocess.run(['ps', '-p', str(pid), '-o', 'args='], capture_output=True, text=True)
    return args_probe.returncode == 0 and 'uvicorn qa_server:app' in args_probe.stdout


def _stop_cloud_if_running(manifest):
    pid = manifest.get('cloud_pid')
    if not pid or not _cloud_process_alive(manifest):
        return
    os.kill(pid, signal.SIGTERM)
    for _ in range(40):
        if not _cloud_process_alive(manifest):
            return
        time.sleep(0.25)
    raise RuntimeError('Owned QA Cloud stop timed out')


def _start_cloud_process(root, manifest, env, python, port):
    runtime = inside(root, root / 'cloud-runtime')
    with (root / f'raw-logs/cloud-{time.time_ns()}.log').open('w') as log:
        proc = subprocess.Popen(
            [str(python), '-m', 'uvicorn', 'qa_server:app', '--host',
             '127.0.0.1', '--port', str(port)],
            cwd=runtime, env=env, stdout=log, stderr=log, start_new_session=True,
        )
    manifest['cloud_pid'] = proc.pid
    manifest['cloud_process_start'] = command(['ps', '-p', str(proc.pid), '-o', 'lstart='])
    manifest['stopped'] = False
    write_json(root / 'manifest.json', manifest)
    for _ in range(120):
        if proc.poll() is not None:
            raise RuntimeError(f'QA Cloud failed; inspect private log in {root}')
        try:
            with urllib.request.urlopen(manifest['cloud_origin'] + '/__qa__/identity', timeout=1) as r:
                identity = json.load(r)
            if identity['run_id'] != manifest['run_id'] or not identity['database_is_isolated']:
                raise ValueError('Cloud ownership probe failed')
            return
        except (OSError, ValueError):
            time.sleep(0.5)
    raise RuntimeError(f'QA Cloud startup timed out; resources preserved in {root}')


def _write_cloud_wrapper(root, run_id, sha, data, paths):
    wrapper = f'''from pathlib import Path
from src.config import get_settings
s=get_settings()
root=Path({str(data)!r}).resolve()
assert s.database_url == {paths['DATABASE_URL']!r}
for key in ('attachment_storage_dir','backup_storage_dir','backup_staging_dir',
            'restore_dir','rclone_config_path','rag_index_cache_dir','web_static_dir'):
    p=Path(getattr(s,key))
    assert not p.is_symlink() and root in p.resolve().parents, key
assert not s.backup_scheduler_enabled and s.rag_index_refresh_interval_seconds == 0
from src.main import app
from fastapi import Request
from fastapi.responses import JSONResponse
fault = {{'offline': False, 'drop_move_receipt': False}}
@app.middleware('http')
async def qa_fault(request: Request, call_next):
    if fault['offline'] and request.url.path.startswith('/api/'):
        return JSONResponse({{'detail': 'QA simulated Cloud outage'}}, status_code=503)
    response = await call_next(request)
    if (fault['drop_move_receipt'] and request.method == 'POST'
        and request.url.path.endswith('/transactions/batch/move') and response.status_code == 200):
        return JSONResponse({{'detail': 'QA move response lost after commit'}}, status_code=503)
    return response
@app.post('/__qa__/fault')
async def qa_set_fault(request: Request):
    body=await request.json()
    assert body.get('run_id') == {run_id!r}
    fault['offline']=bool(body['offline'])
    fault['drop_move_receipt']=bool(body.get('drop_move_receipt', False))
    return {{'offline': fault['offline']}}
@app.post('/__qa__/version-policy')
async def qa_set_version_policy(request: Request):
    body=await request.json()
    assert body.get('run_id') == {run_id!r}
    import src.version as _v
    if 'version' in body and body['version'] is not None:
        _v.__version__ = str(body['version']).strip()
    if 'min_app_version' in body and body['min_app_version'] is not None:
        _v.MIN_APP_VERSION = str(body['min_app_version']).strip()
    if 'recommended_app_version' in body and body['recommended_app_version'] is not None:
        _v.RECOMMENDED_APP_VERSION = str(body['recommended_app_version']).strip()
    return {{'version': _v.__version__, 'min_app_version': _v.MIN_APP_VERSION, 'recommended_app_version': _v.RECOMMENDED_APP_VERSION}}
@app.get('/__qa__/identity')
def qa_identity():
    return {{'run_id': {run_id!r}, 'cloud_sha': {sha!r}, 'database_is_isolated': True}}
app.router.routes.sort(key=lambda route: 0 if getattr(route, 'path', '').startswith('/__qa__/') else 1)
'''
    (root / 'cloud-runtime/qa_server.py').write_text(wrapper)


def _refresh_cloud_in_place(args, root, manifest, cloud, sha):
    """Refresh cloud-source & fresh DB on an existing unhanded-off Cloud run, reusing its simulator."""
    if manifest.get('review_pending'):
        raise ValueError(
            'Existing Cloud run is awaiting human review; use review to resume or pass '
            '--new-run --reason "..." to isolate a separate run'
        )
    _stop_cloud_if_running(manifest)
    cloud_source = inside(root, root / 'cloud-source')
    if cloud_source.exists():
        shutil.rmtree(cloud_source)
    export_commit(cloud, sha, cloud_source)

    data = inside(root, root / 'cloud-data')
    if data.exists():
        shutil.rmtree(data)
    data.mkdir(mode=0o700)
    (data / 'static').mkdir(mode=0o700)

    env = json.loads(inside(root, root / 'cloud-env.json').read_text())
    python = Path(args.cloud_python).absolute() if args.cloud_python else Path(
        manifest.get('cloud_python') or (cloud / '.venv/bin/python')
    )
    paths = {
        key: env[key]
        for key in (
            'DATA_DIR', 'DATABASE_URL', 'ATTACHMENT_STORAGE_DIR', 'BACKUP_STORAGE_DIR',
            'BACKUP_STAGING_DIR', 'RESTORE_DIR', 'RCLONE_CONFIG_PATH',
            'RAG_INDEX_CACHE_DIR', 'WEB_STATIC_DIR',
        )
    }
    migration = (
        'from alembic.config import Config; from alembic import command; '
        f'c=Config({str(root / "cloud-source/alembic.ini")!r}); '
        f'c.set_main_option("script_location", {str(root / "cloud-source/alembic")!r}); '
        'command.upgrade(c, "head")'
    )
    with (root / f'raw-logs/migrations-{time.time_ns()}.log').open('w') as log:
        subprocess.run([str(python), '-c', migration], cwd=root / 'cloud-runtime',
                       env=env, stdout=log, stderr=log, check=True)
    _write_cloud_wrapper(root, manifest['run_id'], sha, data, paths)
    manifest['cloud_sha'] = sha
    manifest['cloud_python'] = str(python)
    manifest.pop('web_build_cloud_sha', None)
    manifest.pop('web_artifact_hash', None)
    origin = urllib.parse.urlparse(manifest['cloud_origin'])
    _start_cloud_process(root, manifest, env, python, origin.port)


def _retire_superseded_runs(directory, round_id, new_run_id):
    """Stop obsolete unhanded-off runs in the same round without deleting their evidence."""
    path = directory / (checked_id(round_id) + '.json')
    if not path.is_file():
        return
    record, _ = read_record(path)
    for item in record.get('runs', []):
        run_id = item.get('id', item.get('run_id'))
        if run_id == new_run_id:
            continue
        root = Path(item['root'])
        if not root.is_dir():
            continue
        try:
            with run_lock(root):
                _, manifest = load_run(root)
                if manifest.get('review_pending') or manifest.get('stopped'):
                    continue
                stop(root, manifest)
                manifest['superseded_by'] = new_run_id
                try:
                    prune_run_build_artifacts(root, manifest, apply=True)
                except (OSError, ValueError, RuntimeError):
                    pass
                _persist_manifest(root, manifest, directory=directory, round_id=round_id)
                print(f'Retired superseded unhanded-off QA run: {run_id}', flush=True)
        except (BlockingIOError, OSError, ValueError, RuntimeError, subprocess.SubprocessError):
            continue


def prepare(args):
    app_repo = Path(args.app_repo).expanduser().resolve() if getattr(args, 'app_repo', None) else PROJECT
    _advisory_skill_check(app_repo)
    directory = _resolve_registry_dir(args)
    _maybe_trigger_overdue_reconcile(directory)

    if args.round and directory is not None:
        round_id = checked_id(args.round)
        directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        with file_lock(directory / (round_id + '.prepare.lock')):
            path = directory / (round_id + '.json')
            existing_runs = []
            if path.exists():
                record, _ = read_record(path)
                existing_runs = list(record.get('runs', []))
            if existing_runs and args.new_run and not getattr(args, 'reason', None):
                raise ValueError(
                    'Provide --reason when creating an additional QA device/run in an existing round'
                )
            if existing_runs and not args.new_run:
                for item in reversed(existing_runs):
                    root = Path(item['root'])
                    if not root.is_dir():
                        continue
                    try:
                        with run_lock(root):
                            _, manifest = load_run(root)
                            if args.app_only:
                                profile = getattr(args, 'device_profile', 'iphone') or 'iphone'
                                if (manifest.get('mode') == 'app-only'
                                        and manifest.get('runtime') == args.runtime
                                        and manifest.get('scenario') == args.scenario
                                        and (manifest.get('device_profile') or 'iphone') == profile
                                        and manifest.get('udid')):
                                    device(manifest)
                                    manifest['app_repo'] = str(app_repo)
                                    manifest['round_id'] = round_id
                                    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
                                    print(f'Reusing QA round: {round_id}; run: {root}', flush=True)
                                    return
                            else:
                                scenario = args.scenario or 'transaction-copy'
                                if (manifest.get('mode') != 'app-only'
                                        and manifest.get('runtime') == args.runtime
                                        and manifest.get('scenario') == scenario
                                        and manifest.get('udid')):
                                    device(manifest)
                                    if manifest.get('review_pending'):
                                        raise ValueError(
                                            f'Existing Cloud run {manifest["run_id"]} is awaiting human review; '
                                            'use review to resume or pass --new-run --reason "..."'
                                        )
                                    cloud = Path(args.cloud_repo).resolve()
                                    sha = command(['git', '-C', cloud, 'rev-parse', args.cloud_ref])
                                    if manifest.get('cloud_sha') == sha:
                                        if not _cloud_process_alive(manifest):
                                            env = json.loads(inside(root, root / 'cloud-env.json').read_text())
                                            python = Path(args.cloud_python).absolute() if args.cloud_python else Path(
                                                manifest.get('cloud_python') or (cloud / '.venv/bin/python')
                                            )
                                            origin = urllib.parse.urlparse(manifest['cloud_origin'])
                                            _start_cloud_process(root, manifest, env, python, origin.port)
                                        else:
                                            cloud_identity(manifest)
                                        manifest['app_repo'] = str(app_repo)
                                        manifest['round_id'] = round_id
                                        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
                                        print(f'Reusing QA round: {round_id}; run: {root}', flush=True)
                                        return
                                    _refresh_cloud_in_place(args, root, manifest, cloud, sha)
                                    manifest['app_repo'] = str(app_repo)
                                    manifest['round_id'] = round_id
                                    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
                                    print(f'Reusing QA round (Cloud refreshed): {round_id}; run: {root}', flush=True)
                                    return
                    except ValueError as err:
                        if 'awaiting human review' in str(err):
                            raise
                        continue
            new_root = prepare_new(args, app_repo=app_repo)
            if args.new_run and existing_runs:
                _retire_superseded_runs(directory, round_id, new_root.name)
            return
    prepare_new(args, app_repo=app_repo)


def prepare_new(args, *, app_repo=None):
    app_repo = Path(app_repo or getattr(args, 'app_repo', None) or PROJECT).expanduser().resolve()
    skill_source, skill_identity = read_skill_identity(args)
    root = Path(tempfile.mkdtemp(prefix='beecount-qa-', dir=resolve_qa_temp_dir())).resolve()
    root.chmod(0o700)
    run_id = root.name
    (root / '.qa-owner').write_text(run_id)
    reason = getattr(args, 'reason', None)
    with run_lock(root):
        seed = dict(
            root=str(root), run_id=run_id, app_id=APP_ID,
            app_repo=str(app_repo),
            registry_repo=str(default_registry_repo(getattr(args, 'registry_repo', None))),
        )
        if reason:
            seed['new_run_reason'] = reason
        write_json(root / 'manifest.json', seed)
        directory, round_id = register_prepared_run(args, root, reason=reason)
        seed['round_id'] = round_id
        if args.app_only:
            devices = json.loads(command(['xcrun', 'simctl', 'list', 'devices', '-j']))['devices']
            profile = getattr(args, 'device_profile', 'iphone') or 'iphone'
            seed.update(
                mode='app-only', runtime=args.runtime, device_name=f'BeeCount-QA-{run_id}',
                device_profile=profile,
                device_type=resolve_device_type(profile),
                protected_udids=[d['udid'] for group in devices.values() for d in group],
                app_sha=command(['git', '-C', app_repo, 'rev-parse', 'HEAD']),
                **skill_identity,
            )
            if getattr(args, 'scenario', None):
                seed['scenario'] = args.scenario
            if getattr(args, 'flutter', None):
                try:
                    seed['tool_versions'] = dict(
                        flutter=json.loads(command([args.flutter, '--version', '--machine']))['frameworkVersion'],
                        xcode=command(['xcodebuild', '-version']),
                        host_python=sys.version.split()[0],
                    )
                except (OSError, ValueError, KeyError, subprocess.SubprocessError):
                    pass
            for name in ('evidence', 'raw-logs', 'private-backups'):
                (root / name).mkdir(mode=0o700)
            _persist_manifest(root, seed, directory=directory, round_id=round_id)
            create_simulator(root, seed, directory=directory, round_id=round_id)
        else:
            prepare_cloud(args, root, run_id, skill_source, skill_identity,
                          app_repo=app_repo, directory=directory, round_id=round_id, reason=reason)
    try:
        record_metric(directory, {
            'action': 'prepare',
            'round_id': round_id,
            'run_id': run_id,
            'mode': 'app-only' if args.app_only else 'cloud',
            'new_run': bool(getattr(args, 'new_run', False)),
        })
    except OSError:
        pass
    return root


def prepare_cloud(args, root, run_id, skill_source, skill_identity, *,
                  app_repo=None, directory=None, round_id=None, reason=None):
    app_repo = Path(app_repo or PROJECT).resolve()
    for name in ('cloud-data', 'cloud-runtime', 'evidence', 'raw-logs', 'private-backups'):
        (root / name).mkdir(mode=0o700)
    shutil.copytree(skill_source, root / 'skill-source')
    cloud = Path(args.cloud_repo).resolve()
    python = Path(args.cloud_python).absolute() if args.cloud_python else cloud / '.venv/bin/python'
    sha = command(['git', '-C', cloud, 'rev-parse', args.cloud_ref])
    export_commit(cloud, sha, root / 'cloud-source')
    with socket.socket() as sock:
        sock.bind(('127.0.0.1', 0))
        port = sock.getsockname()[1]
    devices = json.loads(command(['xcrun', 'simctl', 'list', 'devices', '-j']))['devices']
    manifest = dict(
        root=str(root), run_id=run_id, app_id=APP_ID,
        round_id=round_id, app_repo=str(app_repo),
        registry_repo=str(default_registry_repo(getattr(args, 'registry_repo', None))),
        cloud_sha=sha, cloud_origin=f'http://127.0.0.1:{port}',
        runtime=args.runtime, device_name=f'BeeCount-QA-{run_id}',
        protected_udids=[d['udid'] for ds in devices.values() for d in ds],
        app_sha=command(['git', '-C', app_repo, 'rev-parse', 'HEAD']),
    )
    if reason:
        manifest['new_run_reason'] = reason
    manifest['scenario'] = args.scenario or 'transaction-copy'
    manifest['tool_versions'] = dict(
        flutter=json.loads(command([args.flutter, '--version', '--machine']))['frameworkVersion'],
        xcode=command(['xcodebuild', '-version']),
        host_python=sys.version.split()[0],
        cloud_python=command([python, '-c', 'import sys; print(sys.version.split()[0])']))
    manifest.update(skill_identity)
    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    credentials = dict(email=f'{run_id}@qa.example.com', password=secrets.token_urlsafe(24),
                       jwt_secret=secrets.token_hex(32), admin_password=secrets.token_urlsafe(24))
    write_json(root / 'credentials.json', credentials)
    data = root / 'cloud-data'
    (data / 'static').mkdir(mode=0o700)
    paths = dict(DATA_DIR=str(data), DATABASE_URL=f'sqlite:///{data}/beecount.db',
                 ATTACHMENT_STORAGE_DIR=str(data / 'attachments'),
                 BACKUP_STORAGE_DIR=str(data / 'backups'),
                 BACKUP_STAGING_DIR=str(data / 'backup-staging'),
                 RESTORE_DIR=str(data / 'restore'), RCLONE_CONFIG_PATH=str(data / 'rclone.conf'),
                 RAG_INDEX_CACHE_DIR=str(data / 'rag-index'), WEB_STATIC_DIR=str(data / 'static'))
    env = dict(PATH=os.environ['PATH'], PYTHONPATH=str(root / 'cloud-source'),
               PYTHONDONTWRITEBYTECODE='1', APP_ENV='test', TZ='Asia/Shanghai',
               JWT_SECRET=credentials['jwt_secret'], BOOTSTRAP_ADMIN_EMAIL=f'admin-{run_id}@qa.example.com',
               BOOTSTRAP_ADMIN_PASSWORD=credentials['admin_password'],
               REGISTRATION_ENABLED='true', ALLOW_APP_RW_SCOPES='true',
               BACKUP_SCHEDULER_ENABLED='false', RAG_INDEX_REFRESH_INTERVAL_SECONDS='0',
               EXCHANGE_RATE_PROXY_ENABLED='false', EMBEDDING_API_KEY='',
               **({'APP_VERSION': '1.13.0'} if manifest.get('scenario') == 'cloud-version-compatibility' else {}),
               **paths)
    write_json(root / 'cloud-env.json', env)
    manifest['cloud_python'] = str(python)
    migration = (
        'from alembic.config import Config; from alembic import command; '
        f'c=Config({str(root / "cloud-source/alembic.ini")!r}); '
        f'c.set_main_option("script_location", {str(root / "cloud-source/alembic")!r}); '
        'command.upgrade(c, "head")'
    )
    if (data / 'beecount.db').exists():
        raise ValueError('QA database must be new before migrations')
    with (root / 'raw-logs/migrations.log').open('w') as log:
        subprocess.run([str(python), '-c', migration], cwd=root / 'cloud-runtime',
                       env=env, stdout=log, stderr=log, check=True)
    _write_cloud_wrapper(root, run_id, sha, data, paths)
    _start_cloud_process(root, manifest, env, python, port)
    create_simulator(root, manifest, directory=directory, round_id=round_id)
    defines = dict(QA_RUN_ID=run_id, QA_ORIGIN=manifest['cloud_origin'], QA_EMAIL=credentials['email'],
                   QA_PASSWORD=credentials['password'], QA_APP_ID=APP_ID)
    write_json(root / 'defines.json', defines)
    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    print(f'QA environment ready: {root}', flush=True)
    print(f'New simulator: {manifest["udid"]}; local Cloud: {manifest["cloud_origin"]}', flush=True)


def resolve_device_type(profile='iphone'):
    if profile == 'iphone':
        return 'com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro'
    if profile == 'iphone-duo':
        raw = json.loads(command(['xcrun', 'simctl', 'list', 'devicetypes', '-j']))
        types = raw.get('devicetypes', [])
        available = {item.get('identifier') for item in types}
        duo = 'com.apple.CoreSimulator.SimDeviceType.iPhone-Duo'
        if duo in available:
            return duo
        for item in types:
            ident = item.get('identifier', '')
            if 'SimDeviceType.iPhone' in ident and 'Duo' in ident:
                return ident
        raise ValueError('No iPhone Duo simulator device type available on this host')
    if profile == 'ipad':
        raw = json.loads(command(['xcrun', 'simctl', 'list', 'devicetypes', '-j']))
        types = raw.get('devicetypes', [])
        preferred = (
            'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-11-inch-M5-16GB',
            'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-11-inch-M4-16GB',
            'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-13-inch-M5-16GB',
            'com.apple.CoreSimulator.SimDeviceType.iPad-Air-13-inch-M4',
        )
        available = {item.get('identifier') for item in types}
        for candidate in preferred:
            if candidate in available:
                return candidate
        for item in types:
            ident = item.get('identifier', '')
            if 'SimDeviceType.iPad' in ident:
                return ident
        raise ValueError('No iPad simulator device type available on this host')
    raise ValueError(f'Unsupported iOS device profile: {profile}')


def create_simulator(root, manifest, *, directory=None, round_id=None):
    device_type = manifest.get('device_type') or resolve_device_type(
        manifest.get('device_profile', 'iphone')
    )
    manifest['device_type'] = device_type
    manifest['udid'] = command(['xcrun', 'simctl', 'create', manifest['device_name'],
                                device_type,
                                manifest['runtime']])
    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    device(manifest)


def _apply_ios_overlay(target):
    """Apply QA bundle ID, App Group, and iCloud-stripping overlays inside the disposable copy."""
    for name in ('ios/Flutter/Debug.xcconfig', 'ios/Flutter/Release.xcconfig', 'ios/Runner.xcodeproj/project.pbxproj'):
        p = target / name
        if not p.is_file():
            continue
        value = p.read_text().replace('com.tntlikely.beecount.dev', APP_ID)
        value = value.replace('com.tntlikely.beecount.BeeCountWidgetExtension', APP_ID + '.BeeCountWidgetExtension')
        value = value.replace('com.example.beecount.RunnerTests', APP_ID + '.RunnerTests')
        value = value.replace('PRODUCT_BUNDLE_IDENTIFIER=com.tntlikely.beecount\n', f'PRODUCT_BUNDLE_IDENTIFIER={APP_ID}\n')
        p.write_text(value)
    for name in ('ios/Runner/Runner.entitlements', 'ios/BeeCountWidgetExtension.entitlements'):
        p = target / name
        if not p.is_file():
            continue
        data = plistlib.loads(p.read_bytes())
        data = {k: v for k, v in data.items() if 'icloud' not in k.lower() and 'ubiquity' not in k.lower()}
        data['com.apple.security.application-groups'] = [GROUP_ID]
        p.write_bytes(plistlib.dumps(data))
    p = target / 'ios/Runner/Info.plist'
    if p.is_file():
        data = plistlib.loads(p.read_bytes())
        data.pop('NSUbiquitousContainers', None)
        data['CFBundleDisplayName'] = 'BeeCount QA'
        data['CFBundleURLTypes'] = []
        p.write_bytes(plistlib.dumps(data))
    for p in list((target / 'ios/BeeCountWidget').glob('*.swift')) + [target / 'lib/main.dart']:
        if p.is_file():
            p.write_text(p.read_text().replace('group.com.tntlikely.beecount', GROUP_ID))


def snapshot(root, manifest, *, app_repo=None, clean_build=False):
    """Create or incrementally refresh app-source while preserving owned device & build caches."""
    source_repo = Path(app_repo or manifest.get('app_repo') or PROJECT).expanduser().resolve()
    target = inside(root, root / 'app-source')
    index_path = root / '.snapshot-index.json'
    previous_index = {}
    if index_path.is_file() and not clean_build:
        try:
            previous_index = json.loads(index_path.read_text(encoding='utf-8'))
        except (OSError, ValueError):
            previous_index = {}

    if clean_build and target.exists():
        shutil.rmtree(target)
    existed = target.exists()
    target.mkdir(parents=True, exist_ok=True)

    files = command(['git', '-C', source_repo, 'ls-files', '-z']).split('\0')
    for directory_name in ('scripts/qa', 'integration_test', 'test_driver'):
        base_dir = source_repo / directory_name
        if base_dir.is_dir():
            files += [
                str(p.relative_to(source_repo))
                for p in base_dir.rglob('*')
                if p.is_file() and '__pycache__' not in p.parts
            ]

    previous_files = previous_index.get('files', {})
    new_files = {}
    skipped_symlinks = []
    digest = hashlib.sha256()

    for name in sorted(set(files)):
        if not name or name == 'AGENTS.md' or name.startswith('.claude/skills/'):
            continue
        if (source_repo / name).is_symlink():
            skipped_symlinks.append(name)
            continue
        source = inside(source_repo, source_repo / name)
        if not source.is_file():
            continue
        raw = source.read_bytes()
        file_sha = hashlib.sha256(raw).hexdigest()
        new_files[name] = file_sha
        digest.update(name.encode() + b'\0' + raw)

        dest = inside(target, target / name)
        is_overlay = (
            name in OVERLAY_FILES
            or (name.startswith('ios/BeeCountWidget/') and name.endswith('.swift'))
            or name == 'android/app/build.gradle'
        )
        if is_overlay or not dest.is_file() or previous_files.get(name) != file_sha:
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, dest)

    # Remove previously snapshotted tracked files that no longer exist in source_repo.
    for old_name in sorted(set(previous_files) - set(new_files)):
        try:
            stale = inside(target, target / old_name)
        except ValueError:
            continue
        if stale.is_file():
            stale.unlink(missing_ok=True)

    _apply_ios_overlay(target)

    pubspec_lock_sha = new_files.get('pubspec.lock')
    podfile_lock_sha = new_files.get('ios/Podfile.lock')
    deps_unchanged = (
        existed
        and not clean_build
        and not manifest.get('build_pruned')
        and previous_index.get('pubspec_lock_sha') == pubspec_lock_sha
        and previous_index.get('podfile_lock_sha') == podfile_lock_sha
        and (target / 'build').is_dir()
    )

    write_json(index_path, {
        'app_repo': str(source_repo),
        'pubspec_lock_sha': pubspec_lock_sha,
        'podfile_lock_sha': podfile_lock_sha,
        'files': new_files,
    })

    manifest['app_repo'] = str(source_repo)
    manifest['source_hash'] = digest.hexdigest()
    manifest['app_sha'] = command(['git', '-C', source_repo, 'rev-parse', 'HEAD'])
    manifest['skipped_symlinks'] = skipped_symlinks
    manifest['last_snapshot_incremental'] = bool(deps_unchanged)
    manifest['snapshot_count'] = int(manifest.get('snapshot_count') or 0) + 1
    write_json(root / 'manifest.json', manifest)
    return target


def verify_artifact(root, manifest):
    app = inside(root, root / 'app-source/build/ios/iphonesimulator/Runner.app')
    bundles = [app] + list((app / 'PlugIns').glob('*.appex'))
    expected = [APP_ID, APP_ID + '.BeeCountWidgetExtension']
    found = []
    for bundle in bundles:
        info = plistlib.loads((bundle / 'Info.plist').read_bytes())
        found.append(info['CFBundleIdentifier'])
        if info['CFBundleIdentifier'] not in expected or 'NSUbiquitousContainers' in info:
            raise ValueError('Unsafe bundle identity or iCloud container in built artifact')
        ent = subprocess.run(['codesign', '-d', '--entitlements', '-', '--xml', str(bundle)],
                             capture_output=True, check=True).stdout
        entitlements = plistlib.loads(ent)
        if any('icloud' in k.lower() or 'ubiquity' in k.lower() for k in entitlements):
            raise ValueError('QA artifact retains iCloud entitlements')
        if entitlements.get('com.apple.security.application-groups') != [GROUP_ID]:
            raise ValueError('QA artifact must use its own App Group')
    if sorted(found) != sorted(expected):
        raise ValueError('Unexpected embedded extension set')
    manifest['verified_bundles'] = found
    manifest['artifact_hash'] = sha256_file(app / 'Runner')
    if (app / 'Frameworks/App.framework/flutter_assets/kernel_blob.bin').is_file() or (
        app / 'Frameworks/App.framework/App'
    ).is_file():
        payload_relpath, payload_sha = ios_flutter_payload_info(app)
        manifest['flutter_payload_relpath'] = payload_relpath
        manifest['flutter_payload_hash'] = payload_sha
    write_json(root / 'manifest.json', manifest)
    return app


def _register_xcode_derived_data(root, manifest, source, *, directory=None, round_id=None):
    workspace = source / 'ios/Runner.xcworkspace'
    extra_projects = [
        source / 'ios/Runner.xcodeproj',
        source / 'ios/Pods/Pods.xcodeproj',
    ]
    discovered = find_workspace_derived_data(workspace, extra_project_paths=extra_projects)
    if discovered:
        manifest['external_build_dirs'] = merge_external_build_dirs(
            manifest.get('external_build_dirs'), discovered,
        )
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)


def build(root, manifest, flutter, *, app_repo=None, clean_build=False,
          directory=None, round_id=None):
    source = snapshot(root, manifest, app_repo=app_repo, clean_build=clean_build)
    incremental = bool(
        manifest.get('last_snapshot_incremental')
        and (source / 'build/ios/iphonesimulator/Runner.app').is_dir()
        and (source / '.dart_tool/package_config.json').is_file()
    )
    step_kind = 'incremental_build' if incremental else 'native_full_build'
    build_args = [flutter, 'build', 'ios', '--debug', '--simulator']
    if manifest.get('scenario') == 'cloud-version-compatibility':
        build_args += ['--build-name=4.3.0', '--build-number=430']
    if manifest.get('mode') != 'app-only':
        build_args += ['--target', SCENARIOS[manifest.get('scenario') or 'transaction-copy'],
                       f'--dart-define-from-file={root / "defines.json"}']
    elif manifest.get('scenario') in SCENARIOS:
        build_args += ['--target', SCENARIOS[manifest['scenario']],
                       f'--dart-define=QA_RUN_ID={manifest["run_id"]}',
                       f'--dart-define=QA_APP_ID={APP_ID}']
    commands = [build_args] if incremental else [[flutter, 'pub', 'get'], build_args]

    with _step_lease(
        directory, step_kind,
        round_id=round_id, run_id=manifest['run_id'], label='ios-build', disk_path=root,
    ):
        _register_xcode_derived_data(root, manifest, source, directory=directory, round_id=round_id)
        attempt = str(time.time_ns())
        for index, args in enumerate(commands):
            print(f'QA build stage {index + 1} ({step_kind}); logs stay in private run directory', flush=True)
            with (root / f'raw-logs/build-{attempt}-{index}.log').open('w') as log:
                subprocess.run(args, cwd=source, stdout=log, stderr=log, check=True)
        _register_xcode_derived_data(root, manifest, source, directory=directory, round_id=round_id)
        manifest['resolved_lock_sha256'] = sha256_file(source / 'pubspec.lock')
        manifest['build_pruned'] = False
        app = source / 'build/ios/iphonesimulator/Runner.app'
        for bundle, entitlements in [(p, source / 'ios/BeeCountWidgetExtension.entitlements')
                                     for p in (app / 'PlugIns').glob('*.appex')] + [
                                         (app, source / 'ios/Runner/Runner.entitlements')]:
            subprocess.run(['codesign', '--force', '--sign', '-', '--entitlements', str(entitlements), str(bundle)],
                           capture_output=True, check=True)
        verify_artifact(root, manifest)
        manifest['build_count'] = int(manifest.get('build_count') or 0) + 1
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    print('QA artifact identities and signed entitlements verified', flush=True)


def backup_app(root, manifest):
    device(manifest)
    subprocess.run(['xcrun', 'simctl', 'terminate', manifest['udid'], APP_ID], capture_output=True)
    containers = [('data', 'data'), ('groups', GROUP_ID)]
    had_data = False
    for kind, container in containers:
        result = subprocess.run(['xcrun', 'simctl', 'get_app_container', manifest['udid'], APP_ID, container],
                                capture_output=True, text=True)
        if result.returncode:
            if kind == 'data':
                raw = subprocess.check_output(['xcrun', 'simctl', 'listapps', manifest['udid']])
                converted = subprocess.run(['plutil', '-convert', 'json', '-o', '-', '-'],
                                           input=raw, capture_output=True, check=True)
                apps = json.loads(converted.stdout)
                if APP_ID in apps:
                    raise ValueError('Cannot back up existing QA application')
            elif had_data:
                raise ValueError('Cannot back up the installed QA App Group')
            continue
        if kind == 'data':
            had_data = True
        source = Path(result.stdout.strip())
        dest = root / 'private-backups' / f'{kind}-{time.time_ns()}'
        shutil.copytree(source, dest)


def run(root, manifest, flutter, *, directory=None, round_id=None):
    is_app_only = manifest.get('mode') == 'app-only'
    if manifest.get('review_pending'):
        raise ValueError(
            'Human review data must not be overwritten by rerunning QA fixtures'
            if is_app_only else
            'Human review data must not be overwritten by rerunning Cloud fixtures'
        )
    owned_device = device(manifest)
    app = verify_artifact(root, manifest)
    attempt = str(time.time_ns())
    scenario = manifest.get('scenario') or 'transaction-copy'
    with _step_lease(
        directory, 'device_automation',
        round_id=round_id, run_id=manifest['run_id'], label='ios-drive', disk_path=root,
    ) as lease:
        jobs = lease.recommended_parallelism if lease is not None else None
        if owned_device['state'] != 'Booted':
            subprocess.run(['xcrun', 'simctl', 'boot', manifest['udid']], check=True)
        subprocess.run(['xcrun', 'simctl', 'bootstatus', manifest['udid'], '-b'], check=True)
        backup_app(root, manifest)
        permission_process, permission_log = integration_permissions(
            root, manifest, attempt=attempt, jobs=jobs,
        )
        env = dict(os.environ, QA_EVIDENCE_DIR=str(root / 'evidence'))
        args = [flutter, 'drive', '-d', manifest['udid'], '--use-application-binary', str(app),
                '--driver', 'test_driver/transaction_copy_live_test.dart',
                '--target', SCENARIOS[scenario], '--keep-app-running']
        print(
            'Running App-only UI acceptance on the owned QA simulator'
            if is_app_only else
            'Running UI and live Cloud acceptance on the owned QA simulator',
            flush=True,
        )
        with (root / f'raw-logs/drive-{attempt}.log').open('w') as log:
            result = subprocess.run(args, cwd=root / 'app-source', env=env, stdout=log, stderr=log)
        permission_exit = permission_process.wait(timeout=150)
        permission_log.close()
        manifest['integration_permissions_exit_code'] = permission_exit
        manifest['drive_exit_code'] = result.returncode
        manifest.setdefault('attempts', []).append({
            'attempt': attempt,
            'kind': 'drive',
            'app_sha': manifest.get('app_sha'),
            'source_hash': manifest.get('source_hash'),
            'drive_exit_code': result.returncode,
            'permission_exit_code': permission_exit,
            'status': 'PASS' if (result.returncode == 0 and permission_exit == 0) else 'FAIL',
        })
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
        backup_app(root, manifest)
        if result.returncode or permission_exit:
            raise RuntimeError(f'Acceptance failed; QA data and private logs preserved in {root}')
    if not is_app_only:
        db_path = inside(root, root / 'cloud-data/beecount.db')
        with sqlite3.connect(f'file:{db_path}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            rows = [dict(r) for r in db.execute('SELECT sync_id, tx_type, amount, note, category_sync_id, '
                                               'account_sync_id, from_account_sync_id, to_account_sync_id, '
                                               'exclude_from_stats, exclude_from_budget, currency_code, native_amount, '
                                               'created_by_user_id, tag_sync_ids_json, attachments_json '
                                               'FROM read_tx_projection ORDER BY sync_id')]
            migration = db.execute('SELECT version_num FROM alembic_version').fetchone()[0]
            accounts = [dict(r) for r in db.execute('SELECT sync_id, name, account_type, currency, initial_balance, credit_limit, billing_day, payment_due_day FROM user_account_projection ORDER BY sync_id')]
            categories = [dict(r) for r in db.execute('SELECT sync_id, name, kind, level, parent_name, parent_sync_id '
                                                    'FROM user_category_projection ORDER BY sync_id')]
        write_json(root / 'evidence/cloud-projection.json', dict(migration=migration, transactions=rows, categories=categories, accounts=accounts))
    public = {
        'run_id': manifest['run_id'],
        'mode': manifest.get('mode', 'cloud'),
        'scenario': scenario,
        'app_id': manifest['app_id'],
        'app_sha': manifest.get('app_sha'),
        'cloud_sha': None if is_app_only else manifest.get('cloud_sha'),
        'runtime': manifest.get('runtime'),
        'udid': manifest.get('udid'),
        'cloud_origin': None if is_app_only else manifest.get('cloud_origin'),
        'source_hash': manifest.get('source_hash'),
        'artifact_hash': manifest.get('artifact_hash'),
        'verified_bundles': manifest.get('verified_bundles'),
        'drive_exit_code': manifest.get('drive_exit_code'),
        'tool_versions': manifest.get('tool_versions'),
        'skill_sha': manifest.get('skill_sha'),
        'resolved_lock_sha256': manifest.get('resolved_lock_sha256'),
        'skill_source_hash': manifest.get('skill_source_hash'),
        'skill_version': manifest.get('skill_version'),
    }
    write_json(root / 'evidence/environment.json', public)
    print(f'Acceptance passed; evidence: {root / "evidence"}', flush=True)


def review_web(root, manifest):
    """Build the fixed Cloud frontend inside the run, without touching its data."""
    static = inside(root / 'cloud-data', root / 'cloud-data/static')
    if not (static / 'index.html').is_file():
        frontend = inside(root, root / 'cloud-source/frontend')
        if not shutil.which('pnpm'):
            raise ValueError('Human Cloud acceptance requires pnpm and Node.js')
        env = dict(PATH=os.environ['PATH'], LANG='en_US.UTF-8', VITE_API_BASE_URL='/api/v1')
        print('Preparing the isolated Cloud web UI; build logs remain private', flush=True)
        with (root / f'raw-logs/web-review-{time.time_ns()}.log').open('w') as log:
            for args in (['pnpm', 'install', '--frozen-lockfile'],
                         ['pnpm', '-C', 'apps/web', 'build']):
                subprocess.run(args, cwd=frontend, env=env, stdout=log, stderr=log, check=True)
        dist = inside(root, frontend / 'apps/web/dist')
        for path in dist.rglob('*'):
            inside(dist, path)
        shutil.copytree(dist, static, dirs_exist_ok=True)
    wrapper = inside(root, root / 'cloud-runtime/qa_server.py')
    wrapper_source = wrapper.read_text()
    requires_reload = False
    if 'app.router.routes.sort(' not in wrapper_source or 'getattr(route' not in wrapper_source:
        wrapper_source = '\n'.join(line for line in wrapper_source.splitlines()
                                   if not line.startswith('app.router.routes.sort('))
        wrapper_source += "\napp.router.routes.sort(key=lambda route: 0 if getattr(route, 'path', '').startswith('/__qa__/') else 1)\n"
        wrapper.write_text(wrapper_source)
        requires_reload = True
    digest = hashlib.sha256()
    for path in sorted(static.rglob('*')):
        inside(static, path)
        if path.is_file():
            digest.update(str(path.relative_to(static)).encode())
            digest.update(path.read_bytes())
    manifest.update(web_build_cloud_sha=manifest['cloud_sha'], web_artifact_hash=digest.hexdigest())
    write_json(root / 'manifest.json', manifest)
    return requires_reload


def cloud_identity(manifest):
    with urllib.request.urlopen(manifest['cloud_origin'] + '/__qa__/identity', timeout=2) as response:
        identity = json.load(response)
    if (identity.get('run_id') != manifest['run_id'] or
            identity.get('cloud_sha') != manifest['cloud_sha'] or
            identity.get('database_is_isolated') is not True):
        raise ValueError('Cloud ownership probe failed')


def _verify_installed_ios_normal_bundle(installed, manifest):
    info = plistlib.loads((installed / 'Info.plist').read_bytes())
    if (info.get('CFBundleIdentifier') != APP_ID or
            sha256_file(installed / 'Runner') != manifest['normal_artifact_hash']):
        raise ValueError('Installed QA App does not match the verified normal-entry artifact')
    if manifest.get('normal_flutter_payload_hash') and manifest.get('normal_flutter_payload_relpath'):
        payload_file = installed / manifest['normal_flutter_payload_relpath']
        if not payload_file.is_file() or sha256_file(payload_file) != manifest['normal_flutter_payload_hash']:
            raise ValueError('Installed QA App Flutter payload differs from the verified normal-entry build record')
    bundles = [installed] + list((installed / 'PlugIns').glob('*.appex'))
    bundle_ids = []
    for bundle in bundles:
        bundle_info = plistlib.loads((bundle / 'Info.plist').read_bytes())
        bundle_ids.append(bundle_info['CFBundleIdentifier'])
        if 'NSUbiquitousContainers' in bundle_info:
            raise ValueError('Installed QA bundle retains an iCloud container')
        ent = subprocess.run(['codesign', '-d', '--entitlements', '-', '--xml', str(bundle)],
                             capture_output=True, check=True).stdout
        rights = plistlib.loads(ent)
        if (rights.get('com.apple.security.application-groups') != [GROUP_ID] or
                any('icloud' in key.lower() or 'ubiquity' in key.lower() for key in rights)):
            raise ValueError('Installed QA application has unsafe shared-container rights')
    if sorted(bundle_ids) != sorted([APP_ID, APP_ID + '.BeeCountWidgetExtension']):
        raise ValueError('Installed QA extension identities no longer match')


def review(root, manifest, cloud_repo=None, *, directory=None, round_id=None):
    """Resume the existing QA service and normal App for human acceptance."""
    owned_device = device(manifest)
    if not manifest.get('normal_artifact_hash'):
        raise ValueError('Complete the normal-entry restart check before handing off')
    if manifest.get('mode') == 'app-only':
        if owned_device['state'] != 'Booted':
            subprocess.run(['xcrun', 'simctl', 'boot', manifest['udid']], check=True)
        subprocess.run(['xcrun', 'simctl', 'bootstatus', manifest['udid'], '-b'], check=True)
        installed = Path(command(['xcrun', 'simctl', 'get_app_container', manifest['udid'], APP_ID, 'app']))
        _verify_installed_ios_normal_bundle(installed, manifest)
        launched = command(['xcrun', 'simctl', 'launch', manifest['udid'], APP_ID])
        if not launched.startswith(APP_ID + ': '):
            raise ValueError('Unexpected QA App launch identity')
        app_pid = int(launched.rsplit(': ', 1)[1])
        time.sleep(2)
        if 'Runner.app/Runner' not in command(['ps', '-p', str(app_pid), '-o', 'comm=']):
            raise ValueError('Normal QA App is no longer running')
        manifest.update(normal_launch_pid=app_pid, stopped=False,
                        review_pending=True, review_started_at=time.time())
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
        subprocess.run(['open', '-a', 'Simulator', '--args', '-CurrentDeviceUDID', manifest['udid']], check=True)
        print(f'QA review ready: {manifest["device_name"]}', flush=True)
        print('QA App remains running for review (app-only). Clean up after all related PRs merge or the user ends review.',
              flush=True)
        return
    runtime = inside(root, root / 'cloud-runtime')
    env = json.loads(inside(root, root / 'cloud-env.json').read_text())
    data = inside(root, root / 'cloud-data')
    database = inside(data, data / 'beecount.db')
    if not database.is_file() or env.get('DATABASE_URL') != f'sqlite:///{database}':
        raise ValueError('Review must reuse the existing isolated QA database')
    if env.get('DATA_DIR') != str(data) or env.get('PYTHONPATH') != str(root / 'cloud-source'):
        raise ValueError('QA runtime paths no longer match this run')
    for key in ('ATTACHMENT_STORAGE_DIR', 'BACKUP_STORAGE_DIR', 'BACKUP_STAGING_DIR',
                'RESTORE_DIR', 'RCLONE_CONFIG_PATH', 'RAG_INDEX_CACHE_DIR', 'WEB_STATIC_DIR'):
        inside(data, env[key])
    if any((runtime / name).exists() for name in ('.env', '.env.local')):
        raise ValueError('QA runtime must not load local environment files')
    allowed = {'PATH', 'PYTHONPATH', 'PYTHONDONTWRITEBYTECODE', 'APP_ENV', 'APP_VERSION', 'TZ', 'JWT_SECRET',
               'BOOTSTRAP_ADMIN_EMAIL', 'BOOTSTRAP_ADMIN_PASSWORD', 'REGISTRATION_ENABLED',
               'ALLOW_APP_RW_SCOPES', 'BACKUP_SCHEDULER_ENABLED', 'RAG_INDEX_REFRESH_INTERVAL_SECONDS',
               'EXCHANGE_RATE_PROXY_ENABLED', 'EMBEDDING_API_KEY', 'DATA_DIR', 'DATABASE_URL',
               'ATTACHMENT_STORAGE_DIR', 'BACKUP_STORAGE_DIR', 'BACKUP_STAGING_DIR',
               'RESTORE_DIR', 'RCLONE_CONFIG_PATH', 'RAG_INDEX_CACHE_DIR', 'WEB_STATIC_DIR'}
    if set(env) - allowed or env.get('APP_ENV') != 'test':
        raise ValueError('Unexpected environment in QA runtime')
    if (env.get('BACKUP_SCHEDULER_ENABLED') != 'false' or
            env.get('RAG_INDEX_REFRESH_INTERVAL_SECONDS') != '0' or
            env.get('EXCHANGE_RATE_PROXY_ENABLED') != 'false' or env.get('EMBEDDING_API_KEY')):
        raise ValueError('QA background services or external credentials are enabled')
    requires_reload = review_web(root, manifest)
    origin = urllib.parse.urlparse(manifest['cloud_origin'])
    if origin.scheme != 'http' or origin.hostname != '127.0.0.1' or not origin.port:
        raise ValueError('Expected the original loopback QA origin')
    pid = manifest.get('cloud_pid')
    current = subprocess.run(['ps', '-p', str(pid), '-o', 'lstart='],
                             capture_output=True, text=True) if pid else None
    if current and current.returncode == 0:
        if (current.stdout.strip() != manifest['cloud_process_start'] or
                'uvicorn qa_server:app' not in command(['ps', '-p', str(pid), '-o', 'args='])):
            raise ValueError('QA Cloud process identity no longer matches')
        if not requires_reload:
            cloud_identity(manifest)
        try:
            with urllib.request.urlopen(manifest['cloud_origin'] + '/', timeout=2) as response:
                if 'text/html' not in response.headers.get('Content-Type', ''):
                    raise ValueError('QA Cloud frontend is not available at its own origin')
        except urllib.error.HTTPError as error:
            if error.code != 404:
                raise
            requires_reload = True
        if requires_reload:
            os.kill(pid, signal.SIGTERM)
            for _ in range(60):
                if subprocess.run(['ps', '-p', str(pid), '-o', 'lstart='],
                                  capture_output=True).returncode:
                    break
                time.sleep(0.25)
            else:
                raise RuntimeError('Owned QA Cloud reload did not finish')
            current = None
    if not current or current.returncode != 0:
        with socket.socket() as probe:
            probe.bind(('127.0.0.1', origin.port))
        python = manifest.get('cloud_python')
        if not python:
            if not cloud_repo:
                raise ValueError('Older runs require --cloud-repo to locate the existing Python runtime')
            python = str(Path(cloud_repo).resolve() / '.venv/bin/python')
        if not Path(python).is_file():
            raise ValueError('Existing Cloud Python runtime is unavailable')
        _start_cloud_process(root, manifest, env, python, origin.port)
    fault = urllib.request.Request(manifest['cloud_origin'] + '/__qa__/fault',
                                   data=json.dumps(dict(run_id=manifest['run_id'], offline=False)).encode(),
                                   headers={'Content-Type': 'application/json'}, method='POST')
    with urllib.request.urlopen(fault, timeout=2) as response:
        if json.load(response).get('offline') is not False:
            raise ValueError('QA Cloud must be online for human acceptance')
    if owned_device['state'] != 'Booted':
        subprocess.run(['xcrun', 'simctl', 'boot', manifest['udid']], check=True)
    subprocess.run(['xcrun', 'simctl', 'bootstatus', manifest['udid'], '-b'], check=True)
    installed = Path(command(['xcrun', 'simctl', 'get_app_container', manifest['udid'], APP_ID, 'app']))
    _verify_installed_ios_normal_bundle(installed, manifest)
    launched = command(['xcrun', 'simctl', 'launch', manifest['udid'], APP_ID])
    if not launched.startswith(APP_ID + ': '):
        raise ValueError('Unexpected QA App launch identity')
    app_pid = int(launched.rsplit(': ', 1)[1])
    time.sleep(2)
    if 'Runner.app/Runner' not in command(['ps', '-p', str(app_pid), '-o', 'comm=']):
        raise ValueError('Normal QA App is no longer running')
    manifest.update(normal_launch_pid=app_pid, stopped=False,
                    review_pending=True, review_started_at=time.time())
    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    subprocess.run(['open', '-a', 'Simulator', '--args', '-CurrentDeviceUDID', manifest['udid']], check=True)
    print(f'QA review ready: {manifest["device_name"]}', flush=True)
    print(f'Cloud remains available: {manifest["cloud_origin"]}', flush=True)
    print('QA App and Cloud remain running for review. Clean up after all related PRs merge or the user ends review.',
          flush=True)


def stop(root, manifest):
    if manifest.get('mode') != 'app-only':
        pid = manifest.get('cloud_pid')
        if pid:
            current = subprocess.run(['ps', '-p', str(pid), '-o', 'lstart='], capture_output=True, text=True)
            if current.returncode == 0:
                if current.stdout.strip() != manifest['cloud_process_start']:
                    raise ValueError('Cloud PID has been reused; refusing to signal')
                args = command(['ps', '-p', str(pid), '-o', 'args='])
                if 'uvicorn qa_server:app' not in args:
                    raise ValueError('Cloud process command no longer matches')
                os.kill(pid, signal.SIGTERM)
    if manifest.get('udid') and device(manifest)['state'] == 'Booted':
        subprocess.run(['xcrun', 'simctl', 'shutdown', manifest['udid']], check=True)
    manifest['stopped'] = True
    manifest['review_pending'] = False
    write_json(root / 'manifest.json', manifest)
    if manifest.get('mode') == 'app-only':
        print('Owned QA simulator stopped; data and evidence retained', flush=True)
    else:
        print('Owned QA Cloud and simulator stopped; data and evidence retained', flush=True)


def verify_smoke_bundles(native):
    runner = native / 'build/Build/Products/Debug-iphonesimulator/QASmoke-Runner.app'
    for bundle, expected in [(runner, APP_ID + '.smoke.xctrunner'),
                             (runner / 'PlugIns/QASmoke.xctest', APP_ID + '.smoke')]:
        if plistlib.loads((bundle / 'Info.plist').read_bytes())['CFBundleIdentifier'] != expected:
            raise ValueError('Native UI test bundle must have an independent QA identity')


def integration_permissions(root, manifest, *, attempt=None, jobs=None):
    """Watch only notification prompts on the owned QA simulator during Flutter UI tests."""
    device(manifest)
    attempt = attempt or str(time.time_ns())
    source = inside(root, root / 'app-source')
    native = inside(root, root / 'native-integration-permissions')
    native.mkdir(exist_ok=True)
    native_source = ('receipt_native_share.swift' if manifest.get('scenario') == 'transaction-receipt'
                     else 'integration_permissions.swift')
    shutil.copy2(source / 'scripts/qa' / native_source, native / 'QASmoke.swift')
    if not (native / 'QASmoke.xcodeproj').is_dir():
        subprocess.run(['ruby', str(source / 'scripts/qa/create_smoke_project.rb'), str(native)], check=True)
    args = ['xcodebuild', '-project', str(native / 'QASmoke.xcodeproj'), '-scheme', 'QASmoke',
            '-configuration', 'Debug', '-sdk', 'iphonesimulator',
            '-destination', f'id={manifest["udid"]}', '-derivedDataPath', str(native / 'build'),
            '-parallel-testing-enabled', 'NO', 'CODE_SIGNING_ALLOWED=NO']
    if jobs:
        args += ['-jobs', str(jobs)]
    with (root / f'raw-logs/integration-permissions-build-{attempt}.log').open('w') as log:
        subprocess.run([args[0], 'build-for-testing', *args[1:]], stdout=log, stderr=log, check=True)
    verify_smoke_bundles(native)
    device(manifest)
    result_bundle = native / f'result-{attempt}.xcresult'
    if result_bundle.exists():
        shutil.rmtree(result_bundle)
    log = (root / f'raw-logs/integration-permissions-test-{attempt}.log').open('w')
    proc = subprocess.Popen([args[0], 'test-without-building', *args[1:],
                             '-resultBundlePath', str(result_bundle)],
                            stdout=log, stderr=log)
    return proc, log


def normal_ui_check(root, manifest, *, attempt=None, jobs=None):
    """Handle first-launch OS permission dialogs and assert the real home UI."""
    device(manifest)
    attempt = attempt or str(time.time_ns())
    source = inside(root, root / 'app-source')
    native = inside(root, root / 'native-smoke')
    native.mkdir(exist_ok=True)  # Reuse native build cache across retries in the same run.
    report = json.loads((root / 'evidence/acceptance.json').read_text())
    markers = report.get('normal_ui_markers', ['QA Cloud 修改后', '55.5'])
    if not isinstance(markers, list) or not 1 <= len(markers) <= 5 or any(
            not isinstance(s, str) or not s or len(s) > 100 for s in markers):
        raise ValueError('Normal UI markers must be a short list of visible synthetic text')
    swift = (source / 'scripts/qa/normal_app_smoke.swift').read_text()
    swift = swift.replace('let expectedMarkers = ["QA Cloud 修改后", "55.5"]',
                          'let expectedMarkers = ' + json.dumps(markers, ensure_ascii=False))
    (native / 'QASmoke.swift').write_text(swift)
    if not (native / 'QASmoke.xcodeproj').is_dir():
        subprocess.run(['ruby', str(source / 'scripts/qa/create_smoke_project.rb'), str(native)], check=True)
    args = ['xcodebuild', '-project', str(native / 'QASmoke.xcodeproj'), '-scheme', 'QASmoke',
            '-configuration', 'Debug', '-sdk', 'iphonesimulator',
            '-destination', f'id={manifest["udid"]}', '-derivedDataPath', str(native / 'build'),
            '-parallel-testing-enabled', 'NO', 'CODE_SIGNING_ALLOWED=NO']
    if jobs:
        args += ['-jobs', str(jobs)]
    with (root / f'raw-logs/native-smoke-build-{attempt}.log').open('w') as log:
        subprocess.run([args[0], 'build-for-testing', *args[1:]], stdout=log, stderr=log, check=True)
    verify_smoke_bundles(native)  # Before xcodebuild is allowed to install its UI runner.
    device(manifest)
    result_bundle = native / f'result-{attempt}.xcresult'
    if result_bundle.exists():
        shutil.rmtree(result_bundle)
    with (root / f'raw-logs/native-smoke-test-{attempt}.log').open('w') as log:
        result = subprocess.run([args[0], 'test-without-building', *args[1:],
                                 '-resultBundlePath', str(result_bundle)],
                                stdout=log, stderr=log)
    manifest['native_smoke_exit_code'] = result.returncode
    manifest.setdefault('attempts', []).append({
        'attempt': attempt,
        'kind': 'native-smoke',
        'exit_code': result.returncode,
        'status': 'PASS' if result.returncode == 0 else 'FAIL',
    })
    write_json(root / 'manifest.json', manifest)
    if result.returncode:
        raise RuntimeError('Normal entry UI assertion failed; private native logs retained')


def restart_check(root, manifest, flutter, *, directory=None, round_id=None):
    """Launch a normal app entry after integration and check actual sandbox persistence."""
    device(manifest)
    source = inside(root, root / 'app-source')
    attempt = str(time.time_ns())
    build_step = (
        'incremental_build'
        if (source / 'build/ios/iphonesimulator/Runner.app').is_dir()
        else 'native_full_build'
    )
    # Phase 1: Normal-entry build (release build slot before taking device slot).
    with _step_lease(
        directory, build_step,
        round_id=round_id, run_id=manifest['run_id'], label='ios-normal-build', disk_path=root,
    ):
        _register_xcode_derived_data(root, manifest, source, directory=directory, round_id=round_id)
        with (root / f'raw-logs/normal-build-{attempt}.log').open('w') as log:
            normal_args = [flutter, 'build', 'ios', '--debug', '--simulator', '--target', 'lib/main.dart']
            if manifest.get('scenario') == 'cloud-version-compatibility':
                normal_args += ['--build-name=4.3.0', '--build-number=430']
            subprocess.run(normal_args, cwd=source, stdout=log, stderr=log, check=True)
        _register_xcode_derived_data(root, manifest, source, directory=directory, round_id=round_id)
        manifest['resolved_lock_sha256'] = sha256_file(source / 'pubspec.lock')
        manifest['build_pruned'] = False
        app = source / 'build/ios/iphonesimulator/Runner.app'
        for bundle, entitlements in [(p, source / 'ios/BeeCountWidgetExtension.entitlements')
                                     for p in (app / 'PlugIns').glob('*.appex')] + [
                                         (app, source / 'ios/Runner/Runner.entitlements')]:
            subprocess.run(['codesign', '--force', '--sign', '-', '--entitlements', str(entitlements), str(bundle)],
                           capture_output=True, check=True)
        verify_artifact(root, manifest)
        normal_record = build_normal_record(app, manifest)
        manifest['normal_artifact_hash'] = normal_record['runner_sha256']
        manifest['normal_flutter_payload_relpath'] = normal_record['payload_relpath']
        manifest['normal_flutter_payload_hash'] = normal_record['payload_sha256']
        manifest['normal_build_record'] = normal_record
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)

    # Phase 2: Device install, launch, native UI check, and sandbox verification.
    with _step_lease(
        directory, 'device_automation',
        round_id=round_id, run_id=manifest['run_id'], label='ios-restart-check', disk_path=root,
    ) as lease:
        jobs = lease.recommended_parallelism if lease is not None else None
        backup_app(root, manifest)
        subprocess.run(['xcrun', 'simctl', 'install', manifest['udid'], str(app)], check=True)
        launched = command(['xcrun', 'simctl', 'launch', manifest['udid'], APP_ID])
        if not launched.startswith(APP_ID + ': '):
            raise ValueError('Unexpected QA App launch identity')
        pid = int(launched.rsplit(': ', 1)[1])
        time.sleep(15)
        process = command(['ps', '-p', str(pid), '-o', 'comm='])
        if 'Runner.app/Runner' not in process:
            raise ValueError('Normal QA application is no longer running')
        manifest['normal_launch_pid'] = pid
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
        normal_ui_check(root, manifest, attempt=attempt, jobs=jobs)
        subprocess.run(['xcrun', 'simctl', 'io', manifest['udid'], 'screenshot',
                        str(root / 'evidence/06-normal-app-restart.png')], check=True)
    container = Path(command(['xcrun', 'simctl', 'get_app_container', manifest['udid'], APP_ID, 'data']))
    app_db = container / 'Documents/beecount.sqlite'
    with closing(sqlite3.connect(f'file:{app_db}?mode=ro', uri=True)) as db:
        rows = [dict(sync_id=r[0], note=r[1], amount=r[2]) for r in db.execute(
            'SELECT sync_id, note, amount FROM transactions ORDER BY sync_id')]
    report = json.loads((root / 'evidence/acceptance.json').read_text())
    if manifest.get('scenario', 'transaction-copy') == 'transaction-copy':
        copy = next(r for r in rows if r['sync_id'] == report['copy_sync_id'])
        if copy['note'] != 'QA Cloud 修改后' or copy['amount'] != 55.5:
            raise ValueError('Normal App restart did not retain the synchronized copy')
    elif manifest.get('scenario') == 'transaction-move':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            moved = [dict(r) for r in db.execute(
                'SELECT t.id, t.sync_id, l.sync_id AS ledger_sync_id, t.note, t.amount FROM transactions t '
                'JOIN ledgers l ON l.id = t.ledger_id WHERE l.sync_id = ? ORDER BY t.id',
                (report['target_ledger_sync_id'],))]
            expected = report['final_transactions']
            if moved != expected or db.execute(
                'SELECT COUNT(*) FROM pending_transaction_moves'
            ).fetchone()[0]:
                raise ValueError('Normal App restart lost moved transaction identity or Cloud updates')
        rows = moved
    elif manifest.get('scenario') == 'transaction-receipt':
        tx = next(r for r in rows if r['sync_id'] == report['receipt_transaction_sync_id'])
        if tx['note'] != 'QA Cloud 小票更新' or tx['amount'] != 55.5 or len(rows) != 4:
            raise ValueError('Normal App restart lost the synchronized receipt transaction')
    elif manifest.get('scenario') == 'account-balance-trust':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            accounts = [dict(r) for r in db.execute('SELECT sync_id, name, type, currency, initial_balance FROM accounts ORDER BY sync_id')]
            for expected in report['final_accounts']:
                actual = next((a for a in accounts if a['sync_id'] == expected['sync_id']), None)
                if actual is None or any(actual[k] != expected[k] for k in ('name', 'type', 'currency', 'initial_balance')):
                    raise ValueError('Normal restart lost synchronized account identity or fields')
        rows = dict(transactions=rows, accounts=accounts)
    elif manifest.get('scenario') in ('unified-accounts-overhaul', 'asset-composition-donut'):
        with closing(sqlite3.connect(f'file:{app_db}?mode=ro', uri=True)) as db:
            db.row_factory = sqlite3.Row
            accounts = [dict(r) for r in db.execute(
                'SELECT sync_id, name, type, currency, initial_balance, exclude_from_total '
                'FROM accounts ORDER BY sync_id'
            )]
            for expected in report['final_accounts']:
                actual = next((a for a in accounts if a['sync_id'] == expected['sync_id']), None)
                if actual is None or any(
                    actual[k] != expected[k]
                    for k in ('name', 'type', 'currency', 'initial_balance', 'exclude_from_total')
                ):
                    raise ValueError(
                        f'Normal restart lost persisted account identity or fields: {expected}'
                    )
        rows = dict(transactions=rows, accounts=accounts)
    elif manifest.get('scenario') == 'ai-hub-unified':
        with closing(sqlite3.connect(f'file:{app_db}?mode=ro', uri=True)) as db:
            db.row_factory = sqlite3.Row
            expected_ledger_name = report['expected_ledger_name']
            ledger = db.execute(
                'SELECT id, sync_id, name FROM ledgers WHERE name = ?',
                (expected_ledger_name,),
            ).fetchone()
            if ledger is None:
                raise ValueError(
                    f'Normal App restart lost expected ledger: {expected_ledger_name}'
                )
            conversations = [dict(r) for r in db.execute(
                'SELECT id, ledger_id, title FROM conversations ORDER BY id'
            )]
            if len(conversations) < report['expected_conversation_count']:
                raise ValueError(
                    f'Normal App restart lost AI conversations: '
                    f'expected >= {report["expected_conversation_count"]}, got {len(conversations)}'
                )
            messages = [dict(r) for r in db.execute(
                'SELECT id, conversation_id, role, content, message_type '
                'FROM messages ORDER BY id'
            )]
            if len(messages) < report['expected_min_message_count']:
                raise ValueError(
                    f'Normal App restart lost AI messages: '
                    f'expected >= {report["expected_min_message_count"]}, got {len(messages)}'
                )
            has_user = any(m['role'] == 'user' for m in messages)
            reply_substring = report['expected_assistant_reply_substring']
            assistant_matches = [
                m for m in messages
                if m['role'] == 'assistant' and reply_substring in (m['content'] or '')
            ]
            if not has_user or not assistant_matches:
                raise ValueError(
                    'Normal App restart lost persisted user/assistant chat messages or expected reply'
                )
            agent_runs = [dict(r) for r in db.execute(
                'SELECT run_id, ledger_id, status FROM agent_runs ORDER BY started_at'
            )]
            stuck_running = [r for r in agent_runs if r['status'] == 'running']
            if stuck_running:
                raise ValueError(
                    f'Normal App restart left agent_runs stuck in running state: {stuck_running}'
                )
        rows = dict(
            transactions=rows,
            ledger=dict(ledger),
            conversations=conversations,
            messages=messages,
            agent_runs=agent_runs,
        )
    elif manifest.get('scenario') == 'category-delete':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            category_ids = {r[0] for r in db.execute('SELECT sync_id FROM categories WHERE sync_id IS NOT NULL')}
        if len(category_ids) != 53 or category_ids.intersection(report['deleted_category_sync_ids']):
            raise ValueError('Normal App restart restored a deleted category or changed the expected count')
        rows = dict(transactions=rows, category_count=len(category_ids))
    elif manifest.get('scenario') == 'category-parent':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            parent = db.execute('SELECT id, name FROM categories WHERE sync_id = ?',
                                (report['parent_sync_id'],)).fetchone()
            if parent is None or parent['name'] != report['parent_name']:
                raise ValueError('Normal App restart lost the synchronized parent category')
            for sid in report['child_sync_ids']:
                child = db.execute('SELECT parent_id, level FROM categories WHERE sync_id = ?', (sid,)).fetchone()
                if child is None or child['parent_id'] != parent['id'] or child['level'] != 2:
                    raise ValueError('Normal App restart lost a stable child category relationship')
        rows = dict(transactions=rows, parent_name=parent['name'], child_sync_ids=report['child_sync_ids'])
    elif manifest.get('scenario') == 'parent-category-recording':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            ledger_sync_id = report['ledger_sync_id']
            parent_sync_id = report['parent_sync_id']
            child_sync_id = report['child_sync_id']
            direct = dict(db.execute(
                'SELECT t.sync_id, t.amount FROM transactions t JOIN ledgers l ON l.id=t.ledger_id '
                'WHERE l.sync_id=? AND t.category_sync_id_override=? AND t.category_id IS NULL',
                (ledger_sync_id, parent_sync_id)))
            expected = {report['app_transaction_sync_id']: 20,
                        report['cloud_transaction_sync_id']: 25}
            if direct != expected:
                raise ValueError('Normal App restart changed the shared ledger direct transactions')
            child = db.execute(
                'SELECT level, parent_sync_id FROM shared_ledger_categories '
                'WHERE ledger_sync_id=? AND sync_id=?', (ledger_sync_id, child_sync_id)).fetchone()
            if child is None or child['level'] != 2 or child['parent_sync_id'] != parent_sync_id:
                raise ValueError('Normal App restart lost the shared ledger category hierarchy')
        rows = dict(direct_transactions=direct, parent_sync_id=parent_sync_id,
                    child_sync_id=child_sync_id)
    elif manifest.get('scenario') == 'cloud-version-compatibility':
        expected_ids = set(report['expected_tx_sync_ids'])
        actual_ids = {r['sync_id'] for r in rows}
        if not expected_ids.issubset(actual_ids):
            raise ValueError('Normal App restart lost version-compatibility synced transactions')
    elif manifest.get('scenario') == 'recurring-cloud':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            rows = [dict(row) for row in db.execute(
                'SELECT t.sync_id,t.amount,t.recurring_id FROM transactions t JOIN ledgers l ON l.id=t.ledger_id '
                'WHERE l.sync_id=?', (report['ledger_sync_id'],))]
        if rows != [dict(sync_id=report['tx_sync_id'], amount=report['amount'], recurring_id=None)]:
            raise ValueError('Normal launch duplicated or changed the Cloud occurrence')
    elif manifest.get('scenario') == 'recurring-consolidation':
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            tx_rows = [dict(r) for r in db.execute(
                'SELECT id, sync_id, note, amount, recurring_id FROM transactions ORDER BY id')]
            rule_rows = [dict(r) for r in db.execute(
                'SELECT id, note, amount, frequency, interval, day_of_month, start_date, last_generated_date, enabled '
                'FROM recurring_transactions ORDER BY id')]
            if len(tx_rows) != report['expected_tx_count']:
                raise ValueError(
                    f'Normal App restart duplicated or lost recurring transactions: '
                    f'expected {report["expected_tx_count"]}, got {len(tx_rows)}')
            updated_tx = next((t for t in tx_rows if t['sync_id'] == report['cloud_updated_tx_sync_id']), None)
            if (updated_tx is None or updated_tx['note'] != 'QA Cloud 周期核对后' or
                    updated_tx['amount'] != 96.0 or
                    updated_tx['recurring_id'] != report['cloud_updated_recurring_id']):
                raise ValueError('Normal App restart lost Cloud-updated recurring transaction or recurring_id')
            if len(rule_rows) != len(report['final_rules']):
                raise ValueError('Normal App restart lost recurring rules')
            for expected_rule in report['final_rules']:
                actual_rule = next((r for r in rule_rows if r['id'] == expected_rule['id']), None)
                if (actual_rule is None or actual_rule['note'] != expected_rule['note'] or
                        actual_rule['amount'] != expected_rule['amount'] or
                        bool(actual_rule['enabled']) != expected_rule['enabled'] or
                        (expected_rule['last_generated_date'] is not None and actual_rule['last_generated_date'] is None)):
                    raise ValueError('Normal App restart corrupted recurring rule cursor or fields')
        rows = dict(transactions=tx_rows, recurring_rules=rule_rows)
    else:
        with sqlite3.connect(f'file:{app_db}?mode=ro', uri=True) as db:
            db.row_factory = sqlite3.Row
            is_mcp = manifest.get('scenario') == 'mcp-receipt-attachments'
            sid = report['mcp_transaction_sync_id'] if is_mcp else report['web_transaction_sync_id']
            note, amount = ('QA MCP最终小票', 78.8) if is_mcp else ('QA Web最终图片', 45.6)
            tx = db.execute('SELECT id, note, amount FROM transactions WHERE sync_id = ?', (sid,)).fetchone()
            if tx is None or tx['note'] != note or tx['amount'] != amount:
                raise ValueError('Normal App restart lost the synchronized image transaction')
            attachments = [dict(r) for r in db.execute('SELECT file_name, cloud_file_id, cloud_sha256, sort_order FROM transaction_attachments WHERE transaction_id = ? ORDER BY sort_order', (tx['id'],))]
            expected = report['final_app_files']
            if len(attachments) != len(expected):
                raise ValueError('Normal App restart lost attachment metadata')
            for row, ref in zip(attachments, expected):
                file = container / 'Documents/attachments' / row['file_name']
                if row['cloud_file_id'] != ref['cloudFileId'] or row['cloud_sha256'] != ref['sha256'] or not file.is_file() or hashlib.sha256(file.read_bytes()).hexdigest() != ref['sha256']:
                    raise ValueError('Normal App restart attachment identity/bytes mismatch')
        rows = dict(transactions=rows, attachments=attachments)
    restart_detail = (
        'Normal lib/main.dart entry preserves local persisted data and native UI verifies the scenario markers'
        if manifest.get('mode') == 'app-only'
        else 'Normal lib/main.dart entry preserves synchronized data and native UI verifies the scenario markers'
    )
    report['cases'].append(dict(id='normal-restart', status='PASS', detail=restart_detail))
    write_json(root / 'evidence/acceptance.json', report)
    write_json(root / 'evidence/restart-persistence.json', rows)
    environment = json.loads((root / 'evidence/environment.json').read_text())
    environment.update(
        normal_artifact_hash=manifest['normal_artifact_hash'],
        normal_flutter_payload_hash=manifest.get('normal_flutter_payload_hash'),
        normal_launch_alive=True,
        normal_ui_passed=True,
        native_smoke_exit_code=manifest['native_smoke_exit_code'],
    )
    write_json(root / 'evidence/environment.json', environment)
    backup_app(root, manifest)
    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    print('Normal QA App launch and persistent sandbox data verified', flush=True)


def open_app_only(root, manifest, *, install, directory=None, round_id=None):
    current = device(manifest)
    udid = manifest['udid']
    # Manual review resume (install=False) is lightweight and never occupies a heavy execution slot.
    lease_ctx = (
        _step_lease(
            directory, 'device_automation',
            round_id=round_id, run_id=manifest['run_id'], label='ios-app-only', disk_path=root,
        )
        if install
        else nullcontext(None)
    )
    with lease_ctx:
        if current['state'] == 'Shutdown':
            command(['xcrun', 'simctl', 'boot', udid])
        command(['xcrun', 'simctl', 'bootstatus', udid, '-b'])
        if install:
            app = verify_artifact(root, manifest)
            normal_record = build_normal_record(app, manifest)
            backup_app(root, manifest)
            command(['xcrun', 'simctl', 'install', udid, app])
            manifest['normal_artifact_hash'] = normal_record['runner_sha256']
            manifest['normal_flutter_payload_relpath'] = normal_record['payload_relpath']
            manifest['normal_flutter_payload_hash'] = normal_record['payload_sha256']
            manifest['normal_build_record'] = normal_record
        else:
            if not manifest.get('normal_artifact_hash'):
                raise ValueError('Install the verified normal QA App first')
            installed = Path(command(['xcrun', 'simctl', 'get_app_container', udid, APP_ID, 'app']))
            _verify_installed_ios_normal_bundle(installed, manifest)
        command(['xcrun', 'simctl', 'launch', udid, APP_ID])
        manifest.update(review_pending=True, stopped=False)
        _persist_manifest(root, manifest, directory=directory, round_id=round_id)
    print(f'Normal QA App is running on {manifest["device_name"]} ({udid})', flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        'action',
        choices=('prepare', 'build', 'preflight', 'run', 'restart-check', 'review', 'stop', 'prune-build'),
    )
    parser.add_argument('--run')
    parser.add_argument('--app-repo', help='Target BeeCount App checkout/worktree for source snapshots')
    parser.add_argument('--cloud-repo')
    parser.add_argument('--app-only', action='store_true', help='Prepare a disposable iOS App-only simulator')
    parser.add_argument('--new-run', action='store_true', help='Create a separate owned QA simulator when required')
    parser.add_argument('--reason', help='Reason for creating an additional device/run in the same round')
    parser.add_argument('--clean-build', action='store_true', help='Force a clean rebuild instead of incremental snapshot')
    parser.add_argument('--apply', action='store_true', help='Apply destructive build pruning (prune-build only)')
    parser.add_argument('--cloud-python', help='Read-only Python runtime override; defaults to the Cloud checkout .venv')
    parser.add_argument('--cloud-ref', default='origin/main')
    parser.add_argument('--scenario', choices=tuple(SCENARIOS), default=None)
    parser.add_argument('--skill-dir', help='QA skill directory; defaults to the App project .agents/skills')
    parser.add_argument('--skill-repo', help='Legacy skill repository lookup; prefer the project default or --skill-dir')
    parser.add_argument('--runtime', default='com.apple.CoreSimulator.SimRuntime.iOS-26-5')
    parser.add_argument('--device-profile', choices=('iphone', 'ipad', 'iphone-duo'), default='iphone',
                        help='iOS simulator profile (iphone default; ipad or iphone-duo for large/foldable QA)')
    parser.add_argument('--flutter', default=shutil.which('flutter'))
    add_round_arguments(parser)
    args = parser.parse_args()
    if args.action == 'prepare':
        if not args.cloud_repo and not args.app_only:
            parser.error('prepare requires --app-only or --cloud-repo')
        if args.skill_dir and args.skill_repo:
            parser.error('choose --skill-dir or legacy --skill-repo, not both')
        prepare(args)
    else:
        if not args.run:
            parser.error('action requires --run')
        root, _ = load_run(args.run)
        with run_lock(root):
            root, manifest = load_run(args.run)
            directory = _resolve_registry_dir(args, manifest)
            round_id = _resolve_round_id(directory, root, args, manifest)
            if args.action == 'build':
                build(
                    root, manifest, args.flutter,
                    app_repo=args.app_repo, clean_build=args.clean_build,
                    directory=directory, round_id=round_id,
                )
            elif args.action == 'preflight':
                device(manifest)
                verify_artifact(root, manifest)
                print('QA preflight passed')
            elif args.action == 'prune-build':
                result = prune_run_build_artifacts(root, manifest, apply=args.apply)
                if result.get('manifest_updated'):
                    _persist_manifest(root, manifest, directory=directory, round_id=round_id)
                if args.apply and directory is not None:
                    try:
                        record_metric(directory, {
                            'action': 'prune-build',
                            'round_id': round_id,
                            'run_id': manifest['run_id'],
                            'reclaimed_bytes': result['reclaimed_bytes'],
                        })
                    except OSError:
                        pass
                print(json.dumps(result, ensure_ascii=False, indent=2))
            elif (manifest.get('mode') == 'app-only'
                  and manifest.get('scenario') not in SCENARIOS
                  and args.action in ('run', 'review', 'restart-check')):
                if args.action == 'restart-check':
                    command(['xcrun', 'simctl', 'terminate', manifest['udid'], APP_ID])
                install = args.action == 'run' and (
                    not manifest.get('normal_artifact_hash') or
                    manifest.get('artifact_hash') != manifest.get('normal_artifact_hash') or
                    manifest.get('flutter_payload_hash') != manifest.get('normal_flutter_payload_hash'))
                open_app_only(root, manifest, install=install, directory=directory, round_id=round_id)
            elif args.action == 'run':
                run(root, manifest, args.flutter, directory=directory, round_id=round_id)
            elif args.action == 'restart-check':
                restart_check(root, manifest, args.flutter, directory=directory, round_id=round_id)
            elif args.action == 'review':
                review(root, manifest, args.cloud_repo, directory=directory, round_id=round_id)
            else:
                stop(root, manifest)
                _persist_manifest(root, manifest, directory=directory, round_id=round_id)


if __name__ == '__main__':
    main()
