#!/usr/bin/env python3
"""Local handoff for BeeCount design, QA, resource scheduling, PR delivery and cleanup."""
import argparse
from contextlib import contextmanager
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time
from zipfile import BadZipFile, ZipFile

PROJECT = Path(__file__).resolve().parents[2]
RECORD_ID = re.compile(r'[A-Za-z0-9][A-Za-z0-9_.-]{0,95}')
REPO = re.compile(r'[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+')
PR_URL = re.compile(r'https://github\.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)/pull/([1-9][0-9]*)')
EXTERNAL_IDENTITY_FIELDS = (
    'mode',
    'scenario',
    'app_id',
    'android_app_id',
    'app_sha',
    'cloud_sha',
    'runtime',
    'udid',
    'device_name',
    'serial',
    'avd_name',
    'cloud_pid',
    'cloud_process_start',
    'emulator_pid',
    'emulator_process_start',
    'external_build_dirs',
    'normal_build_record',
    'new_run_reason',
    'review_pending',
    'build_pruned',
    'superseded_by',
)


def default_registry_repo(explicit=None):
    if explicit:
        return Path(explicit).expanduser().resolve()
    env_repo = os.environ.get('BEECOUNT_QA_REGISTRY_REPO')
    if env_repo:
        return Path(env_repo).expanduser().resolve()
    return PROJECT


def registry(repo):
    common_dir = subprocess.check_output(
        ['git', '-C', str(repo), 'rev-parse', '--path-format=absolute', '--git-common-dir'],
        text=True,
    ).strip()
    return Path(common_dir) / 'beecount-qa' / 'pr-runs'


def evidence_archive_root(directory):
    root = Path(directory).parent / 'evidence'
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    return root


def checked_id(value):
    if not isinstance(value, str) or not RECORD_ID.fullmatch(value):
        raise ValueError('Expected a stable QA round or run ID')
    return value


def pr_key(url):
    if not isinstance(url, str) or not PR_URL.fullmatch(url):
        raise ValueError('Expected a canonical GitHub pull request URL')
    return url.lower()


def read_record(path):
    record = json.loads(path.read_text(encoding='utf-8'))
    if not isinstance(record, dict):
        raise ValueError('Expected a QA handoff record object')
    checked_id(record.get('id'))
    urls = record.get('pr_urls')
    if not isinstance(urls, list):
        raise ValueError('Expected pr_urls to be a list')
    return record, {pr_key(url) for url in urls}


def write_json(destination, data):
    staged_path = None
    try:
        with tempfile.NamedTemporaryFile(
            mode='w', encoding='utf-8', dir=destination.parent, delete=False,
        ) as staged:
            staged_path = Path(staged.name)
            json.dump(data, staged, ensure_ascii=False, indent=2)
            staged.write('\n')
            staged.flush()
            os.fsync(staged.fileno())
        staged_path.replace(destination)
    finally:
        if staged_path is not None:
            staged_path.unlink(missing_ok=True)


@contextmanager
def file_lock(path, *, wait=True):
    fd = os.open(path, os.O_CREAT | os.O_NOFOLLOW | os.O_RDWR, 0o600)
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | (0 if wait else fcntl.LOCK_NB))
        yield
    finally:
        os.close(fd)


def run_lock(root):
    return file_lock(Path(root) / '.qa-lock', wait=False)


def extract_external_identity(manifest):
    """Extract minimal, non-secret ownership and build metadata for the external registry."""
    if not isinstance(manifest, dict):
        return {}
    return {
        key: manifest[key]
        for key in EXTERNAL_IDENTITY_FIELDS
        if key in manifest and manifest[key] is not None
    }


@contextmanager
def edit_round(directory, round_id, *, create=False, persist=True):
    round_id = checked_id(round_id)
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    destination = directory / (round_id + '.json')
    with file_lock(directory / (round_id + '.lock')):
        if destination.exists():
            record, _ = read_record(destination)
            if record['id'] != round_id:
                raise ValueError('Round ID differs from its registry file')
        elif create:
            record = {'schema_version': 2, 'id': round_id, 'pr_urls': [], 'runs': []}
        else:
            raise ValueError(f'QA round does not exist: {round_id}')
        yield record
        if persist:
            write_json(destination, record)


def save(directory, source):
    incoming, _ = read_record(source)
    with edit_round(directory, incoming['id'], create=True) as record:
        # Legacy imports can fill absent fields; use scoped commands for updates.
        for key, value in incoming.items():
            current = record.get(key)
            if current is not None and current != value and current not in ({}, []):
                raise ValueError(f'Existing round field differs: {key}')
            record[key] = value
    return directory / (incoming['id'] + '.json')


def find(directory, url):
    target = pr_key(url)
    matches = []
    if not directory.is_dir():
        return matches
    for path in sorted(directory.glob('*.json')):
        try:
            _, urls = read_record(path)
        except (OSError, ValueError):
            continue
        if target in urls:
            matches.append(str(path))
    return matches


def find_round_for_run(directory, root):
    """Return the round ID owning run root, or None if not registered."""
    if not directory.is_dir():
        return None
    target = str(Path(root).resolve())
    for path in sorted(directory.glob('*.json')):
        try:
            record, _ = read_record(path)
        except (OSError, ValueError):
            continue
        for run in record.get('runs', []):
            if run.get('root') == target:
                return record['id']
    return None


def register_run(directory, round_id, root, *, reason=None):
    root = Path(root).absolute()
    if root.is_symlink() or root.resolve() != root or root.stat().st_mode & 0o077:
        raise ValueError('Expected a canonical private run directory')
    manifest_path = root / 'manifest.json'
    marker = root / '.qa-owner'
    if manifest_path.is_symlink() or marker.is_symlink():
        raise ValueError('Expected regular QA identity files')
    manifest = json.loads(manifest_path.read_text(encoding='utf-8'))
    run_id = checked_id(manifest['run_id'])
    if manifest['root'] != str(root) or marker.read_text(encoding='utf-8').strip() != run_id:
        raise ValueError('QA owner does not match the registered run')
    item = {'id': run_id, 'root': str(root), 'manifest': str(manifest_path)}
    item.update(extract_external_identity(manifest))
    if reason:
        item['new_run_reason'] = reason
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    with file_lock(directory / '.registration.lock'):
        for path in directory.glob('*.json'):
            if path.stem == round_id:
                continue
            try:
                other, _ = read_record(path)
            except (OSError, ValueError):
                continue
            if any(run.get('root') == str(root) for run in other.get('runs', [])):
                raise ValueError('This run is already owned by another round')
        with edit_round(directory, round_id, create=True) as record:
            runs = record.setdefault('runs', [])
            for previous in runs:
                if previous.get('id', previous.get('run_id')) == run_id:
                    if previous.get('root') != item['root']:
                        raise ValueError('Existing run ID belongs to another directory')
                    previous.update(extract_external_identity(manifest))
                    if reason:
                        previous['new_run_reason'] = reason
                    return
            if record.get('cleanup_receipt'):
                raise ValueError('Start a new QA round after cleanup')
            runs.append(item)


def sync_run_metadata(directory, round_id, root, manifest):
    """Sync minimal external ownership, DerivedData, and build record into the round JSON."""
    if not round_id:
        round_id = find_round_for_run(directory, root)
    if not round_id:
        return False
    target = str(Path(root).resolve())
    destination = Path(directory) / (checked_id(round_id) + '.json')
    if not destination.is_file():
        return False
    updates = extract_external_identity(manifest)
    with edit_round(Path(directory), round_id) as record:
        for run in record.get('runs', []):
            if run.get('root') == target or run.get('id', run.get('run_id')) == manifest.get('run_id'):
                run.update(updates)
                return True
    return False


def register_prepared_run(args, root, *, reason=None):
    directory = registry(default_registry_repo(getattr(args, 'registry_repo', None)))
    round_id = getattr(args, 'round', None) or root.name
    register_run(directory, round_id, root, reason=reason)
    print(f'QA round: {round_id}; run: {root}', flush=True)
    return directory, round_id


def add_round_arguments(parser):
    parser.add_argument('--round', help='Reuse this lifecycle round for each QA attempt')
    parser.add_argument('--registry-repo', help='BeeCount checkout holding the shared local registry')


def bind(record, url):
    target = pr_key(url)
    if target not in {pr_key(x) for x in record['pr_urls']}:
        record['pr_urls'].append(url)
    owner_repo = PR_URL.fullmatch(target)[1]
    record['pending_pr_repos'] = [
        repo for repo in record.get('pending_pr_repos', []) if repo.lower() != owner_repo
    ]


def digest(path):
    with Path(path).open('rb') as file:
        return hashlib.file_digest(file, 'sha256').hexdigest()


def check_zip(path):
    with ZipFile(path) as archive:
        if archive.testzip() is not None:
            raise ValueError('Report ZIP integrity check failed')


def record_design(record, html, baseline):
    html = html.resolve()
    if not html.is_file() or not re.fullmatch('[0-9a-f]{40}', baseline):
        raise ValueError('Expected the HTML file and a full base commit SHA')
    current = {'html': str(html), 'sha256': digest(html), 'base_sha': baseline}
    previous = record.get('design') or {}
    if previous.get('approval') and all(previous.get(key) == current[key]
                                        for key in ('sha256', 'base_sha')):
        current['approval'] = previous['approval']
    record['design'] = current


def current_design(record):
    design = record.get('design')
    if not design:
        raise ValueError('Register the delivered design before checking its approval')
    if digest(design['html']) != design['sha256']:
        raise ValueError('Design HTML changed; register the new version and obtain approval')
    return design


def approve_design(record, sha256, confirmation):
    confirmation = confirmation.strip()
    if not confirmation:
        raise ValueError('Provide a reference to the user confirmation')
    if sha256 is None:
        record['design_waiver'] = confirmation
        return
    design = current_design(record)
    if sha256 != design['sha256']:
        raise ValueError('The reviewed HTML hash differs from the registered design')
    record.pop('design_waiver', None)
    design['approval'] = {'sha256': sha256, 'base_sha': design['base_sha'],
                          'confirmation': confirmation}


def check_design(record):
    if record.get('design_waiver'):
        return
    design = current_design(record)
    approval = design.get('approval') or {}
    if (not approval.get('confirmation') or approval.get('sha256') != design['sha256']
            or approval.get('base_sha') != design['base_sha']):
        raise ValueError('The current design and baseline are awaiting user approval')


def _copy_atomic(source, destination):
    staged_path = None
    try:
        with tempfile.NamedTemporaryFile(dir=destination.parent, delete=False) as staged:
            staged_path = Path(staged.name)
        shutil.copy2(source, staged_path)
        staged_path.replace(destination)
    finally:
        if staged_path is not None:
            staged_path.unlink(missing_ok=True)


def archive_evidence(archive_root, round_id, html, archive, shas):
    """Archive immutable copies of verified HTML and ZIP keyed by round_id and zip_sha256.

    Reuses an existing archived version if the content hash matches; creates a new
    versioned directory when content changes.
    """
    round_id = checked_id(round_id)
    html, archive = Path(html).resolve(), Path(archive).resolve()
    if not html.is_file() or not archive.is_file():
        raise ValueError('Expected the standalone HTML report and ZIP')
    check_zip(archive)
    zip_sha = digest(archive)
    html_sha = digest(html)

    version_dir = Path(archive_root).resolve() / round_id / zip_sha
    version_dir.mkdir(mode=0o700, parents=True, exist_ok=True)

    archived_zip = version_dir / archive.name
    archived_html = version_dir / html.name
    if archived_zip.exists():
        if digest(archived_zip) != zip_sha:
            raise ValueError('Archived ZIP hash conflicts with the recorded content digest')
    else:
        _copy_atomic(archive, archived_zip)
        if digest(archived_zip) != zip_sha:
            raise ValueError('Archived ZIP failed post-copy verification')
    check_zip(archived_zip)

    if archived_html.exists():
        if digest(archived_html) != html_sha:
            # Same ZIP hash but distinct HTML file name/content: keep both deterministically.
            archived_html = version_dir / f'{html.stem}-{html_sha[:8]}{html.suffix or ".html"}'
            if not archived_html.exists():
                _copy_atomic(html, archived_html)
    else:
        _copy_atomic(html, archived_html)

    meta = {
        'round_id': round_id,
        'zip_sha256': zip_sha,
        'html_sha256': html_sha,
        'archived_zip': str(archived_zip),
        'archived_html': str(archived_html),
        'original_zip': str(archive),
        'original_html': str(html),
        'source_shas': shas,
        'archived_at': time.time(),
    }
    write_json(version_dir / 'archive-meta.json', meta)
    return meta


def record_report(record, html, archive, shas, *, archive_root=None):
    html, archive = Path(html).resolve(), Path(archive).resolve()
    if not html.is_file() or not archive.is_file():
        raise ValueError('Expected the standalone HTML report and ZIP')
    for run in record.get('runs', []):
        root = Path(run['root']).resolve()
        if html.is_relative_to(root) or archive.is_relative_to(root):
            raise ValueError('Keep evidence outside every run directory')
    if isinstance(shas, dict):
        parsed_shas = dict(shas)
    else:
        parsed_shas = dict(item.split('=', 1) for item in shas)
    if not parsed_shas or any(not REPO.fullmatch(repo) or not re.fullmatch('[0-9a-f]{40}', sha)
                              for repo, sha in parsed_shas.items()):
        raise ValueError('Provide at least one tested OWNER/REPO=SHA')
    check_zip(archive)
    zip_sha = digest(archive)
    html_sha = digest(html)

    report = {
        'html': str(html),
        'zip': str(archive),
        'zip_sha256': zip_sha,
        'html_sha256': html_sha,
        'source_shas': parsed_shas,
    }
    if archive_root is not None:
        archived = archive_evidence(
            archive_root, record.get('id', 'round'), html, archive, parsed_shas,
        )
        for run in record.get('runs', []):
            root = Path(run['root']).resolve()
            if (Path(archived['archived_html']).resolve().is_relative_to(root) or
                    Path(archived['archived_zip']).resolve().is_relative_to(root)):
                raise ValueError('Evidence archive must stay outside every run directory')
        report.update({
            'html': archived['archived_html'],
            'zip': archived['archived_zip'],
            'archived_html': archived['archived_html'],
            'archived_zip': archived['archived_zip'],
            'original_html': str(html),
            'original_zip': str(archive),
        })

    history = record.setdefault('reports', [])
    if record.get('report') and record['report'] not in history:
        history.append(record['report'])
    existing = next((entry for entry in history if entry.get('zip_sha256') == zip_sha), None)
    if existing is not None:
        existing.update(report)
        report = existing
    else:
        history.append(report)
    record['report'] = report
    return report


def archive_existing_reports(directory, round_id, *, archive_root=None):
    """Archive all verifiable reports in a round into durable versioned storage."""
    archive_root = archive_root or evidence_archive_root(directory)
    archived = []
    with edit_round(directory, round_id) as record:
        reports = record.get('reports') or ([record['report']] if record.get('report') else [])
        if not reports:
            raise ValueError(f'No registered reports in round {round_id}')
        for entry in reports:
            archive = Path(entry['zip'])
            html = Path(entry['html'])
            expected_sha = entry.get('zip_sha256')
            if not archive.is_file() or not html.is_file():
                raise ValueError(f'Missing report file(s) for {entry.get("zip")}')
            if expected_sha and digest(archive) != expected_sha:
                raise ValueError(f'Report ZIP hash differs from recorded digest: {archive}')
            meta = archive_evidence(
                archive_root, round_id, html, archive, entry.get('source_shas', {}),
            )
            entry.setdefault('original_html', str(html.resolve()))
            entry.setdefault('original_zip', str(archive.resolve()))
            entry['archived_html'] = meta['archived_html']
            entry['archived_zip'] = meta['archived_zip']
            entry['html'] = meta['archived_html']
            entry['zip'] = meta['archived_zip']
            entry['html_sha256'] = meta['html_sha256']
            if not expected_sha:
                entry['zip_sha256'] = meta['zip_sha256']
            archived.append(meta)
        if record.get('report'):
            current_sha = record['report'].get('zip_sha256')
            for entry in reports:
                if entry.get('zip_sha256') == current_sha:
                    record['report'] = entry
                    break
    return archived


def repair_report_evidence(directory, round_id, *, archive_path, html_path=None,
                           target_sha256=None, archive_root=None):
    """Restore a missing/broken report path ONLY from a verified same-hash copy.

    Never rewrites historical zip_sha256 values.
    """
    archive_path = Path(archive_path).resolve()
    if not archive_path.is_file():
        raise ValueError(f'Replacement ZIP does not exist: {archive_path}')
    check_zip(archive_path)
    actual_sha = digest(archive_path)
    archive_root = archive_root or evidence_archive_root(directory)

    with edit_round(directory, round_id) as record:
        reports = record.get('reports') or ([record['report']] if record.get('report') else [])
        matches = [
            entry for entry in reports
            if entry.get('zip_sha256') == actual_sha
            and (target_sha256 is None or entry.get('zip_sha256') == target_sha256)
        ]
        if not matches:
            raise ValueError(
                'Provided ZIP SHA256 does not match any recorded report in this round; '
                'historical hashes are never rewritten'
            )
        entry = matches[0]
        resolved_html = Path(html_path).resolve() if html_path else Path(entry['html']).resolve()
        if not resolved_html.is_file():
            # Try extracting index.html from the verified ZIP into a temporary staging dir
            with tempfile.TemporaryDirectory() as tmp:
                with ZipFile(archive_path) as zf:
                    html_members = [m for m in zf.namelist() if m.endswith('index.html')]
                    if not html_members:
                        raise ValueError('Supply --html; index.html not found inside the verified ZIP')
                    extracted = Path(tmp) / 'index.html'
                    extracted.write_bytes(zf.read(html_members[0]))
                    meta = archive_evidence(
                        archive_root, round_id, extracted, archive_path, entry.get('source_shas', {}),
                    )
        else:
            meta = archive_evidence(
                archive_root, round_id, resolved_html, archive_path, entry.get('source_shas', {}),
            )
        entry.setdefault('original_zip', entry.get('zip'))
        entry.setdefault('original_html', entry.get('html'))
        entry['archived_zip'] = meta['archived_zip']
        entry['archived_html'] = meta['archived_html']
        entry['zip'] = meta['archived_zip']
        entry['html'] = meta['archived_html']
        entry['html_sha256'] = meta['html_sha256']
        if record.get('report') and record['report'].get('zip_sha256') == actual_sha:
            record['report'] = entry
        return meta


def record_delivery(record, url, phase, name, value):
    target = pr_key(url)
    bound = {pr_key(pr_url) for pr_url in record['pr_urls']}
    if target not in bound or not record.get('report'):
        raise ValueError('Bind the PR and register the checked report first')
    key = record['report']['zip_sha256']
    receipts = record.setdefault('delivery', {})
    delivery = receipts.setdefault(target, {}).setdefault(key, {})
    if phase == 'upload':
        if not name or not value or not value.startswith('https://'):
            raise ValueError('Provide the filename and actual HTTPS attachment URL')
        delivery.setdefault('attachments', {})[name] = value
    elif phase == 'published':
        if not delivery.get('attachments'):
            raise ValueError('Record the uploaded attachment links first')
        delivery['published'] = True
    elif phase == 'verified':
        if not delivery.get('published') or not value or digest(value) != key:
            raise ValueError('Pass the downloaded ZIP after verifying the published PR body')
        check_zip(value)
        delivery['verified'] = True
        delivery.pop('reference_pr', None)
    elif phase == 'reference':
        source = pr_key(value)
        primary = receipts.get(source, {}).get(key, {})
        if (
            source == target or source not in bound
            or not primary.get('verified') or primary.get('reference_pr')
        ):
            raise ValueError('Reference another PR with a verified copy of this report')
        if any(
            entry.get(key, {}).get('reference_pr', '').lower() == target
            for entry in receipts.values()
        ):
            raise ValueError('This report PR is already referenced by another PR')
        delivery['reference_pr'] = value


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=None)
    actions = parser.add_subparsers(dest='action', required=True)
    actions.add_parser('save').add_argument('record', type=Path)
    actions.add_parser('find').add_argument('pr_url')
    actions.add_parser('status').add_argument('round')
    actions.add_parser('overview')
    actions.add_parser('scheduler')
    actions.add_parser('metrics')
    start = actions.add_parser('start')
    start.add_argument('round')
    start.add_argument('--expect-pr', action='append', default=[])
    start.add_argument('--require-design', action='store_true')
    start.add_argument('--compare-pr', action='append', default=[], metavar='OWNER/REPO')
    run = actions.add_parser('register-run')
    run.add_argument('round')
    run.add_argument('root', type=Path)
    run.add_argument('--reason')
    design = actions.add_parser('design')
    design.add_argument('round')
    design.add_argument('html', type=Path)
    design.add_argument('--baseline', required=True)
    approval = actions.add_parser('approve-design')
    approval.add_argument('round')
    approval_kind = approval.add_mutually_exclusive_group(required=True)
    approval_kind.add_argument('--sha256')
    approval_kind.add_argument('--waive', action='store_true', help='Record an explicit user waiver of design review')
    approval.add_argument('--confirmation', required=True, help='Reference to the user approval message')
    actions.add_parser('check-design').add_argument('round')
    link = actions.add_parser('bind')
    link.add_argument('round')
    link.add_argument('pr_url')
    report = actions.add_parser('report')
    report.add_argument('round')
    report.add_argument('--html', required=True, type=Path)
    report.add_argument('--zip', required=True, type=Path)
    report.add_argument('--tested', required=True, action='append')
    report.add_argument('--no-archive', action='store_true',
                        help='Skip copying into the durable archive (not recommended)')
    archive_cmd = actions.add_parser('archive-evidence')
    archive_cmd.add_argument('round')
    repair_cmd = actions.add_parser('repair-evidence')
    repair_cmd.add_argument('round')
    repair_cmd.add_argument('--zip', required=True, type=Path)
    repair_cmd.add_argument('--html', type=Path)
    repair_cmd.add_argument('--sha256')
    attach = actions.add_parser('delivery')
    attach.add_argument('round')
    attach.add_argument('pr_url')
    attach.add_argument('phase', choices=('upload', 'published', 'verified', 'reference'))
    attach.add_argument('--name')
    attach.add_argument('--value')
    for action in ('check-pr', 'check-handoff'):
        check = actions.add_parser(action)
        check.add_argument('round')
        check.add_argument('--compare', nargs=3, action='append', default=[],
                           metavar=('PR_URL', 'BEFORE_FILE', 'AFTER_FILE'))
        if action == 'check-handoff':
            check.add_argument('--run', required=True, metavar='RUN_ID')
    keep = actions.add_parser('keep')
    keep.add_argument('round')
    keep.add_argument('state', choices=('on', 'off'))
    prune = actions.add_parser('prune-build')
    prune.add_argument('round')
    prune.add_argument('--run', metavar='RUN_ID')
    prune.add_argument('--apply', action='store_true')
    clean = actions.add_parser('cleanup')
    clean.add_argument('target', help='QA round ID or canonical PR URL')
    clean.add_argument('--apply', action='store_true')
    clean.add_argument('--end-review', action='store_true', help='Use only after explicit authorization')
    reconcile_cmd = actions.add_parser('reconcile')
    reconcile_cmd.add_argument('--apply', action='store_true')
    reconcile_cmd.add_argument('--auto', action='store_true',
                               help='Honor the auto-reconcile kill switch and throttle state')
    reconcile_cmd.add_argument('--force', action='store_true',
                               help='Run immediately even if invoked within the throttle window')
    reconcile_cmd.add_argument('--offline', action='store_true',
                               help='Skip GitHub queries and inspect local state only')
    reconcile_cfg = actions.add_parser('reconcile-config')
    cfg_group = reconcile_cfg.add_mutually_exclusive_group()
    cfg_group.add_argument('--enable', action='store_true')
    cfg_group.add_argument('--disable', nargs='?', const='disabled by user', metavar='REASON')
    cfg_group.add_argument('--status', action='store_true')
    daemon = actions.add_parser('launchd')
    daemon.add_argument('subaction', choices=('status', 'install', 'uninstall', 'enable', 'disable'))
    daemon.add_argument('--mode', choices=('dry-run', 'apply'), default='dry-run')
    daemon.add_argument('--interval', type=int, default=900)
    daemon.add_argument('--allow-worktree', action='store_true')
    audit_cmd = actions.add_parser('audit')
    audit_cmd.add_argument('--family-repos', action='store_true',
                           help='Also inspect sibling BeeCount family repositories')
    audit_cmd.add_argument('--offline', action='store_true',
                           help='Skip GitHub queries during round audit')
    args = parser.parse_args()
    try:
        repo = default_registry_repo(args.repo)
        directory = registry(repo)
        if args.action == 'save':
            print(save(directory, args.record))
        elif args.action == 'find':
            print(json.dumps(find(directory, args.pr_url)))
        elif args.action == 'scheduler':
            from qa_scheduler import scheduler_status
            print(json.dumps(scheduler_status(directory), ensure_ascii=False, indent=2))
        elif args.action == 'metrics':
            from qa_scheduler import summarize_metrics
            print(json.dumps(summarize_metrics(directory), ensure_ascii=False, indent=2))
        elif args.action == 'overview':
            from qa_cleanup import reconcile
            from qa_scheduler import scheduler_status
            summary, _ = reconcile(directory, apply=False, query_github=False)
            payload = {
                'registry': str(directory),
                'scheduler': scheduler_status(directory),
                'rounds': summary,
            }
            print(json.dumps(payload, ensure_ascii=False, indent=2))
        elif args.action in ('status', 'check-design', 'check-pr', 'check-handoff'):
            record, _ = read_record(directory / (checked_id(args.round) + '.json'))
            if args.action == 'status':
                print(json.dumps(record, ensure_ascii=False, indent=2))
            elif args.action == 'check-design':
                check_design(record)
                print(f'{args.round}: design review requirement satisfied')
            else:
                from qa_delivery_checks import check_prs, check_run
                check_prs(record, args.compare)
                if args.action == 'check-handoff':
                    check_run(record, checked_id(args.run))
                print(f'{args.round}: {args.action} passed')
        elif args.action == 'register-run':
            register_run(directory, args.round, args.root, reason=args.reason)
        elif args.action == 'archive-evidence':
            print(json.dumps(archive_existing_reports(directory, args.round), ensure_ascii=False, indent=2))
        elif args.action == 'repair-evidence':
            print(json.dumps(
                repair_report_evidence(
                    directory, args.round,
                    archive_path=args.zip, html_path=args.html, target_sha256=args.sha256,
                ),
                ensure_ascii=False, indent=2,
            ))
        elif args.action == 'prune-build':
            from qa_cleanup import prune_round_builds
            result, ok = prune_round_builds(directory, args.round, run_id=args.run, apply=args.apply)
            print(json.dumps(result, ensure_ascii=False, indent=2))
            if not ok:
                parser.exit(1)
        elif args.action == 'cleanup':
            from qa_cleanup import cleanup
            if not cleanup(directory, args.target, apply=args.apply, end_review=args.end_review):
                parser.exit(1)
        elif args.action == 'reconcile':
            from qa_cleanup import reconcile
            summary, exit_code = reconcile(
                directory,
                apply=args.apply,
                auto=args.auto,
                force=args.force,
                query_github=not args.offline,
            )
            print(json.dumps(summary, ensure_ascii=False, indent=2))
            if exit_code:
                parser.exit(exit_code)
        elif args.action == 'reconcile-config':
            from qa_cleanup import configure_auto_reconcile
            state = configure_auto_reconcile(
                directory,
                enable=True if args.enable else False if args.disable is not None else None,
                reason=args.disable,
            )
            print(json.dumps(state, ensure_ascii=False, indent=2))
        elif args.action == 'launchd':
            from qa_launchd import manage_launchd
            result = manage_launchd(
                args.subaction,
                repo=repo,
                mode=args.mode,
                interval=args.interval,
                allow_worktree=args.allow_worktree,
            )
            print(json.dumps(result, ensure_ascii=False, indent=2))
        elif args.action == 'audit':
            from qa_audit import run_audit
            report_data = run_audit(
                repo,
                directory,
                include_family_repos=args.family_repos,
                query_github=not args.offline,
            )
            print(json.dumps(report_data, ensure_ascii=False, indent=2))
        else:
            with edit_round(directory, args.round, create=args.action == 'start') as record:
                if args.action == 'start':
                    expected = args.expect_pr + args.compare_pr
                    if any(not REPO.fullmatch(repo_name) for repo_name in expected):
                        raise ValueError('Expected OWNER/REPO')
                    bound = {PR_URL.fullmatch(pr_key(url))[1] for url in record['pr_urls']}
                    pending = set(record.get('pending_pr_repos', []))
                    pending.update(repo_name.lower() for repo_name in expected if repo_name.lower() not in bound)
                    record['pending_pr_repos'] = sorted(pending)
                    if args.require_design:
                        record['requires_design_review'] = True
                    if args.compare_pr:
                        repos = set(record.get('comparison_repos', []))
                        record['comparison_repos'] = sorted(repos | {repo_name.lower() for repo_name in args.compare_pr})
                elif args.action == 'design':
                    record_design(record, args.html, args.baseline)
                elif args.action == 'approve-design':
                    approve_design(record, args.sha256, args.confirmation)
                elif args.action == 'bind':
                    bind(record, args.pr_url)
                elif args.action == 'report':
                    archive_dir = None if args.no_archive else evidence_archive_root(directory)
                    record_report(record, args.html, args.zip, args.tested, archive_root=archive_dir)
                elif args.action == 'delivery':
                    record_delivery(record, args.pr_url, args.phase, args.name, args.value)
                elif args.action == 'keep':
                    record['keep_after_merge'] = args.state == 'on'
    except (BadZipFile, OSError, KeyError, ValueError, RuntimeError, TimeoutError, subprocess.SubprocessError) as error:
        parser.exit(1, f'QA lifecycle: {error}\n')


if __name__ == '__main__':
    main()
