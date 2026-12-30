#!/usr/bin/env python3
"""Shared helpers for QA build payload records, external DerivedData, and build pruning."""
from __future__ import annotations

import hashlib
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import time

DEFAULT_DERIVED_DATA_ROOT = Path.home() / 'Library/Developer/Xcode/DerivedData'
DEVSSD_ROOT = Path('/Volumes/DevSSD')
DEVSSD_ANCHOR_NAME = '.devssd-anchor'
FRAMEWORK_RELPATH = Path('Frameworks/App.framework')
KERNEL_BLOB_RELPATH = FRAMEWORK_RELPATH / 'flutter_assets/kernel_blob.bin'
APP_BINARY_RELPATH = FRAMEWORK_RELPATH / 'App'


def resolve_qa_temp_dir(
    zone: str = 'agent-workspaces',
    *,
    devssd_root: Path = DEVSSD_ROOT,
) -> str | None:
    """Route heavy QA sandboxes to DevSSD/temp when online, falling back to OS temp."""
    explicit = os.environ.get('BEECOUNT_QA_TMPDIR', '').strip()
    if explicit:
        target = Path(explicit).expanduser()
        target.mkdir(parents=True, exist_ok=True)
        return str(target.resolve())
    root = Path(devssd_root)
    if (root / DEVSSD_ANCHOR_NAME).is_file():
        target = root / 'temp' / zone
        target.mkdir(parents=True, exist_ok=True)
        return str(target.resolve())
    return None


def sha256_file(path: Path) -> str:
    with Path(path).open('rb') as handle:
        return hashlib.file_digest(handle, 'sha256').hexdigest()


def dir_size_bytes(path: Path) -> int:
    path = Path(path)
    if not path.exists():
        return 0
    if path.is_symlink():
        try:
            return path.lstat().st_size
        except OSError:
            return 0
    if path.is_file():
        try:
            return path.stat().st_size
        except OSError:
            return 0
    total = 0
    for root, _, files in os.walk(path, followlinks=False):
        for name in files:
            item = Path(root) / name
            try:
                total += item.lstat().st_size
            except OSError:
                continue
    return total


def ios_flutter_payload_info(app_bundle: Path) -> tuple[str, str]:
    """Return (relative_payload_path, sha256) for an iOS Runner.app bundle."""
    bundle = Path(app_bundle)
    kernel = bundle / KERNEL_BLOB_RELPATH
    if kernel.is_file():
        return str(KERNEL_BLOB_RELPATH), sha256_file(kernel)
    binary = bundle / APP_BINARY_RELPATH
    if binary.is_file():
        return str(APP_BINARY_RELPATH), sha256_file(binary)
    raise ValueError(f'Missing Flutter payload inside iOS bundle: {bundle}')


def build_normal_record(app_bundle: Path, manifest: dict) -> dict:
    """Capture immutable normal-entry binary & Flutter payload digests before pruning."""
    bundle = Path(app_bundle)
    runner = bundle / 'Runner'
    if not runner.is_file():
        raise ValueError(f'Missing Runner executable in {bundle}')
    payload_relpath, payload_sha = ios_flutter_payload_info(bundle)
    return {
        'app_id': manifest.get('app_id'),
        'app_sha': manifest.get('app_sha'),
        'source_hash': manifest.get('source_hash'),
        'verified_bundles': list(manifest.get('verified_bundles') or []),
        'runner_sha256': sha256_file(runner),
        'payload_relpath': payload_relpath,
        'payload_sha256': payload_sha,
        'recorded_at': time.time(),
    }


def _read_workspace_path(derived_dir: Path) -> Path | None:
    info_path = derived_dir / 'info.plist'
    if info_path.is_symlink() or not info_path.is_file():
        return None
    try:
        info = plistlib.loads(info_path.read_bytes())
    except (OSError, plistlib.InvalidFileException, ValueError):
        return None
    raw = info.get('WorkspacePath')
    if not isinstance(raw, str) or not raw:
        return None
    return Path(raw)


def canonical_path_str(path: str | Path) -> str:
    """Normalize path strings including macOS /var -> /private/var and /tmp -> /private/tmp."""
    norm = os.path.normpath(str(path))
    if norm == '/var' or norm.startswith('/var/'):
        return '/private' + norm
    if norm == '/tmp' or norm.startswith('/tmp/'):
        return '/private' + norm
    return norm


def _macos_path_variants(path: str | Path) -> list[str]:
    canon = canonical_path_str(path)
    variants = [canon]
    if canon.startswith('/private/var/') or canon.startswith('/private/tmp/'):
        variants.append(canon.removeprefix('/private'))
    return variants


def xcode_derived_data_name(path_str: str) -> str:
    """Compute Xcode's deterministic <Stem>-<28-char base26 MD5> DerivedData folder name."""
    stem = path_str.rsplit('/', 1)[-1].split('.', 1)[0]
    digest = hashlib.md5(path_str.encode('utf-8')).digest()
    first = int.from_bytes(digest[:8], 'big')
    second = int.from_bytes(digest[8:], 'big')
    chars = [''] * 28
    for idx in range(13, -1, -1):
        chars[idx] = chr(ord('a') + (first % 26))
        first //= 26
    for idx in range(27, 13, -1):
        chars[idx] = chr(ord('a') + (second % 26))
        second //= 26
    return f"{stem}-{''.join(chars)}"


def find_workspace_derived_data(
    workspace_path: Path,
    *,
    extra_project_paths: list[Path] | None = None,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
) -> list[dict]:
    """Locate exclusive Xcode DerivedData directories for an owned workspace/project.

    Matches workspaces via exact info.plist WorkspacePath and also captures empty/stub
    Xcode DerivedData folders (without info.plist, e.g. from -showBuildSettings on
    Runner.xcodeproj / Pods.xcodeproj) only when their folder name matches Xcode's exact
    deterministic 128-bit MD5 path hash.
    """
    dd_root = Path(derived_data_root)
    if not dd_root.is_dir():
        return []
    expected_ws = canonical_path_str(Path(workspace_path).resolve())
    deterministic_map: dict[str, str] = {}
    for target in [workspace_path, *(extra_project_paths or [])]:
        canon_target = canonical_path_str(Path(target).resolve() if Path(target).exists() else target)
        for variant in _macos_path_variants(canon_target):
            deterministic_map[xcode_derived_data_name(variant)] = canon_target

    matches: list[dict] = []
    for child in sorted(dd_root.iterdir()):
        if child.is_symlink() or not child.is_dir():
            continue
        if child.name.startswith('ModuleCache'):
            continue
        ws = _read_workspace_path(child)
        if ws is not None:
            ws_canon = canonical_path_str(ws.resolve() if ws.exists() else ws)
            if ws_canon != expected_ws:
                continue
            stat = child.lstat()
            matches.append({
                'kind': 'xcode_derived_data',
                'match_mode': 'workspace_plist',
                'path': str(child.resolve()),
                'workspace_path': expected_ws,
                'dev': stat.st_dev,
                'ino': stat.st_ino,
                'registered_at': time.time(),
            })
        elif child.name in deterministic_map:
            stat = child.lstat()
            matches.append({
                'kind': 'xcode_derived_data',
                'match_mode': 'deterministic_path_hash',
                'path': str(child.resolve()),
                'workspace_path': deterministic_map[child.name],
                'dev': stat.st_dev,
                'ino': stat.st_ino,
                'registered_at': time.time(),
            })
    return matches


def merge_external_build_dirs(existing: list[dict] | None, discovered: list[dict]) -> list[dict]:
    by_path = {entry['path']: dict(entry) for entry in (existing or []) if isinstance(entry, dict) and entry.get('path')}
    for entry in discovered:
        path = entry['path']
        if path in by_path:
            # Preserve original dev/ino/registered_at while refreshing metadata if same dir.
            prev = by_path[path]
            prev.setdefault('dev', entry.get('dev'))
            prev.setdefault('ino', entry.get('ino'))
            prev['workspace_path'] = entry['workspace_path']
        else:
            by_path[path] = dict(entry)
    return [by_path[key] for key in sorted(by_path)]


def _path_open_by_process(directory: Path) -> bool:
    """Best-effort check whether an active Xcode/compiler process has open files in directory."""
    try:
        probe = subprocess.run(
            ['lsof', '+D', str(directory)],
            capture_output=True, text=True, timeout=10, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return False
    lines = [line for line in probe.stdout.splitlines()[1:] if line.strip()]
    return bool(lines)


def verify_external_build_dir(
    entry: dict,
    run_root: Path,
    *,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
    check_in_use: bool = True,
) -> tuple[Path | None, str]:
    """Validate an explicitly registered external DerivedData directory before removal.

    Returns (resolved_path_or_None, status) where status is 'present' or 'absent'.
    Raises ValueError on any ownership, path, symlink, or occupancy violation.
    """
    if not isinstance(entry, dict) or entry.get('kind') != 'xcode_derived_data':
        raise ValueError('Unsupported external build directory registration')
    raw_path = entry.get('path')
    workspace = entry.get('workspace_path')
    if not raw_path or not workspace:
        raise ValueError('External build directory registration is missing path or workspace_path')

    dd_root = Path(derived_data_root).resolve()
    target = Path(raw_path)
    if target.is_symlink():
        raise ValueError(f'Refusing symlinked external build directory: {target}')
    if target.name.startswith('ModuleCache'):
        raise ValueError('Refusing to remove shared Xcode ModuleCache')
    if target.parent.resolve() != dd_root:
        raise ValueError(f'External build directory escapes DerivedData root: {target}')

    ws_canon = canonical_path_str(workspace)
    run_root_canon = canonical_path_str(Path(run_root).resolve() if Path(run_root).exists() else run_root)
    # WorkspacePath must belong inside the registered run root (even if run_root is already removed).
    if ws_canon != run_root_canon and not ws_canon.startswith(run_root_canon + os.sep):
        raise ValueError('Registered DerivedData workspace_path is outside the owned run root')

    if not target.exists():
        return None, 'absent'
    if not target.is_dir():
        raise ValueError(f'Expected external build directory to be a directory: {target}')

    resolved = target.resolve()
    if resolved.parent != dd_root:
        raise ValueError(f'Resolved external build directory escapes DerivedData root: {resolved}')

    actual_ws = _read_workspace_path(resolved)
    if actual_ws is not None:
        actual_ws_canon = canonical_path_str(actual_ws.resolve() if actual_ws.exists() else actual_ws)
        if actual_ws_canon != ws_canon:
            raise ValueError(
                f'External DerivedData WorkspacePath differs ({actual_ws_canon} != {ws_canon})'
            )
    elif entry.get('match_mode') == 'deterministic_path_hash':
        expected_names = {xcode_derived_data_name(variant) for variant in _macos_path_variants(ws_canon)}
        if resolved.name not in expected_names:
            raise ValueError(
                f'External DerivedData folder name does not match deterministic hash for {ws_canon}: {resolved.name}'
            )
    else:
        raise ValueError(f'External DerivedData directory is missing a valid info.plist WorkspacePath: {resolved}')

    stat = resolved.lstat()
    if entry.get('dev') is not None and stat.st_dev != entry['dev']:
        raise ValueError('External DerivedData device ID changed since registration')
    if entry.get('ino') is not None and stat.st_ino != entry['ino']:
        raise ValueError('External DerivedData inode changed since registration')

    if check_in_use and _path_open_by_process(resolved):
        raise ValueError(f'External DerivedData directory is currently in use: {resolved}')

    return resolved, 'present'


def remove_external_build_dirs(
    entries: list[dict] | None,
    run_root: Path,
    *,
    apply: bool = False,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
    check_in_use: bool = True,
) -> list[dict]:
    """Validate and optionally remove explicitly registered external DerivedData directories."""
    results: list[dict] = []
    for entry in (entries or []):
        resolved, status = verify_external_build_dir(
            entry,
            run_root,
            derived_data_root=derived_data_root,
            check_in_use=check_in_use,
        )
        if status == 'absent' or resolved is None:
            results.append({'path': entry.get('path'), 'state': 'absent', 'bytes': 0})
            continue
        size = dir_size_bytes(resolved)
        if apply:
            shutil.rmtree(resolved)
            if resolved.exists():
                raise RuntimeError(f'External DerivedData directory is still present: {resolved}')
            results.append({'path': str(resolved), 'state': 'removed', 'bytes': size})
        else:
            results.append({'path': str(resolved), 'state': 'ready', 'bytes': size})
    return results


def _safe_child(root: Path, relative: str | Path) -> Path:
    root_resolved = Path(root).resolve()
    candidate = root_resolved / relative
    if candidate.is_symlink():
        raise ValueError(f'Refusing symlinked QA build path: {candidate}')
    resolved = candidate.resolve()
    if root_resolved not in resolved.parents:
        raise ValueError(f'QA build path escapes run root: {candidate}')
    for parent in candidate.parents:
        if parent.resolve() == root_resolved:
            break
        if parent.is_symlink():
            raise ValueError(f'QA build path has symlinked parent: {candidate}')
    return resolved


def collect_prunable_internal_paths(root: Path, manifest: dict) -> list[Path]:
    """Return regenerable build intermediate paths inside a run root.

    Preserves installed device/AVD data, cloud-data (DB/attachments/static),
    cloud-runtime, cloud-source Python code, evidence, private-backups, raw-logs,
    credentials, defines, manifest, and .qa-owner.
    """
    candidates: list[Path] = []
    fixed_relatives = [
        'app-source/build',
        'app-source/ios/Pods',
        'app-source/.dart_tool',
        'app-source/android/.gradle',
        'native-smoke/build',
        'native-smoke/result.xcresult',
        'native-integration-permissions/build',
        'native-integration-permissions/result.xcresult',
    ]
    for rel in fixed_relatives:
        path = Path(root) / rel
        if path.exists() or path.is_symlink():
            candidates.append(_safe_child(root, rel))

    # Any per-attempt native smoke xcresults or badge build caches.
    for parent_name in ('native-smoke', 'native-integration-permissions'):
        parent = Path(root) / parent_name
        if parent.is_dir() and not parent.is_symlink():
            for child in sorted(parent.glob('result-*.xcresult')):
                candidates.append(_safe_child(root, child.relative_to(root)))

    for badge_dir in sorted(Path(root).glob('native-notification-badge-*')):
        if badge_dir.is_dir() and not badge_dir.is_symlink():
            for sub in ('build', 'result.xcresult'):
                target = badge_dir / sub
                if target.exists() or target.is_symlink():
                    candidates.append(_safe_child(root, target.relative_to(root)))

    # Cloud frontend build intermediates: ONLY safe after static web bundle is built & verified!
    static_index = Path(root) / 'cloud-data/static/index.html'
    if manifest.get('web_build_cloud_sha') and static_index.is_file():
        for rel in (
            'cloud-source/frontend/node_modules',
            'cloud-source/frontend/apps/web/dist',
            'cloud-source/frontend/.pnpm-store',
        ):
            target = Path(root) / rel
            if target.exists() or target.is_symlink():
                candidates.append(_safe_child(root, rel))

    # Deduplicate preserving order
    seen: set[Path] = set()
    unique: list[Path] = []
    for item in candidates:
        if item not in seen:
            seen.add(item)
            unique.append(item)
    return unique


def ensure_normal_payload_recorded(root: Path, manifest: dict) -> bool:
    """Ensure iOS normal-entry Flutter payload digest is persisted before pruning build dir.

    Returns True if manifest was updated.
    """
    if manifest.get('android_app_id'):
        if (manifest.get('review_pending') or manifest.get('normal_entry_running')) and not manifest.get('apk_sha256'):
            raise ValueError('Cannot prune Android build before verifying and recording apk_sha256')
        return False

    if not manifest.get('normal_artifact_hash'):
        # Not yet handed off as normal entry (e.g. superseded failed attempt); pruning is allowed.
        return False

    if manifest.get('normal_flutter_payload_hash') and manifest.get('normal_flutter_payload_relpath'):
        return False

    built = Path(root) / 'app-source/build/ios/iphonesimulator/Runner.app'
    if not built.is_dir():
        raise ValueError(
            'Cannot prune iOS build: normal_flutter_payload_hash is missing and Runner.app is absent'
        )
    runner_sha = sha256_file(built / 'Runner')
    if runner_sha != manifest['normal_artifact_hash']:
        raise ValueError(
            'Cannot prune iOS build: built Runner.app differs from normal_artifact_hash'
        )
    record = build_normal_record(built, manifest)
    manifest['normal_flutter_payload_relpath'] = record['payload_relpath']
    manifest['normal_flutter_payload_hash'] = record['payload_sha256']
    manifest['normal_build_record'] = record
    return True


def prune_run_build_artifacts(
    root: Path,
    manifest: dict,
    *,
    apply: bool = False,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
) -> dict:
    """Preview or remove regenerable build artifacts & registered external DerivedData."""
    root = Path(root).resolve()
    manifest_updated = ensure_normal_payload_recorded(root, manifest)
    internal_paths = collect_prunable_internal_paths(root, manifest)
    internal_items = []
    total_bytes = 0
    for path in internal_paths:
        size = dir_size_bytes(path)
        total_bytes += size
        if apply:
            if path.is_dir():
                shutil.rmtree(path)
            else:
                path.unlink(missing_ok=True)
            if path.exists():
                raise RuntimeError(f'Pruned build path still exists: {path}')
            internal_items.append({'path': str(path), 'state': 'removed', 'bytes': size})
        else:
            internal_items.append({'path': str(path), 'state': 'ready', 'bytes': size})

    external_items = remove_external_build_dirs(
        manifest.get('external_build_dirs'),
        root,
        apply=apply,
        derived_data_root=derived_data_root,
        check_in_use=True,
    )
    total_bytes += sum(item['bytes'] for item in external_items)

    if apply:
        manifest['build_pruned'] = True
        manifest['build_pruned_at'] = time.time()
        manifest['last_pruned_bytes'] = total_bytes
        manifest_updated = True

    return {
        'run_id': manifest.get('run_id'),
        'root': str(root),
        'state': 'pruned' if apply else 'ready',
        'reclaimed_bytes': total_bytes,
        'internal': internal_items,
        'external': external_items,
        'manifest_updated': manifest_updated,
        'normal_build_record': manifest.get('normal_build_record'),
    }
