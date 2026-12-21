#!/usr/bin/env python3
"""Read-only audit for QA rounds, Xcode DerivedData, Git worktrees, and evidence."""
from __future__ import annotations

import os
from pathlib import Path
import plistlib
import subprocess

from pr_lifecycle import digest, evidence_archive_root, read_record
from qa_cleanup import reconcile
from qa_resources import DEFAULT_DERIVED_DATA_ROOT, canonical_path_str, dir_size_bytes

FAMILY_REPO_NAMES = (
    'BeeCount',
    'BeeCount-Cloud',
    'BeeCount-Commercial',
    'BeeCount-Website',
    'BeeCount-Skins',
)
LARGE_IGNORED_THRESHOLD_BYTES = 200 * 1024 * 1024  # 200 MiB


def _git_out(repo: Path, *args: str) -> str | None:
    try:
        return subprocess.check_output(
            ['git', '-C', str(repo), *args],
            text=True, stderr=subprocess.DEVNULL, timeout=15,
        ).strip()
    except (OSError, subprocess.SubprocessError):
        return None


def _mib(num_bytes: int) -> float:
    return round(num_bytes / (1024 * 1024), 2)


def _load_all_records(directory: Path) -> tuple[list[dict], list[dict]]:
    records = []
    corrupt = []
    if not directory.is_dir():
        return records, corrupt
    for path in sorted(directory.glob('*.json')):
        try:
            record, _ = read_record(path)
            records.append(record)
        except (OSError, ValueError, KeyError) as error:
            corrupt.append({'file': str(path), 'reason': str(error)})
    return records, corrupt


def audit_derived_data(
    records: list[dict],
    *,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
) -> dict:
    """Classify Xcode DerivedData entries without modifying anything."""
    dd_root = Path(derived_data_root)
    if not dd_root.is_dir():
        return {'derived_data_root': str(dd_root), 'entries': [], 'totals_bytes': {}}

    # Map known run roots and registered external_build_dirs back to rounds.
    run_root_to_round: dict[str, dict] = {}
    registered_paths: dict[str, dict] = {}
    for record in records:
        round_info = {
            'round': record['id'],
            'cleaned': bool(record.get('cleanup_receipt')),
            'retained': bool(record.get('keep_after_merge')),
            'pr_urls': record.get('pr_urls', []),
        }
        for run in record.get('runs', []):
            rroot = run.get('root')
            if rroot:
                run_root_to_round[canonical_path_str(rroot)] = round_info
            for ext in run.get('external_build_dirs') or []:
                if isinstance(ext, dict) and ext.get('path'):
                    registered_paths[canonical_path_str(ext['path'])] = round_info

    entries = []
    totals: dict[str, int] = {}
    for child in sorted(dd_root.iterdir()):
        if not child.is_dir():
            continue
        size = dir_size_bytes(child)
        resolved = str(child.resolve()) if not child.is_symlink() else str(child)
        if child.name.startswith('ModuleCache'):
            category = 'protected_shared_cache'
            entry = {
                'path': resolved,
                'name': child.name,
                'category': category,
                'size_bytes': size,
                'size_mib': _mib(size),
                'reason': 'Xcode 共享模块缓存，禁止清理',
            }
            entries.append(entry)
            totals[category] = totals.get(category, 0) + size
            continue

        ws_path = None
        info_plist = child / 'info.plist'
        if info_plist.is_file() and not info_plist.is_symlink():
            try:
                ws_path = plistlib.loads(info_plist.read_bytes()).get('WorkspacePath')
            except (OSError, ValueError, plistlib.InvalidFileException):
                ws_path = None

        matched_round = registered_paths.get(canonical_path_str(resolved))
        is_registered = matched_round is not None
        if matched_round is None and isinstance(ws_path, str):
            norm_ws = canonical_path_str(ws_path)
            for run_root, info in run_root_to_round.items():
                if norm_ws == run_root or norm_ws.startswith(run_root + os.sep):
                    matched_round = info
                    break

        if is_registered:
            category = 'registered_reclaimable' if (matched_round['cleaned'] and not matched_round['retained']) else 'registered_active'
            reason = f'已登记归属轮次 {matched_round["round"]}'
        elif matched_round is not None:
            category = 'historical_candidate' if (matched_round['cleaned'] and not matched_round['retained']) else 'historical_active_round'
            reason = f'WorkspacePath 精确指向轮次 {matched_round["round"]}（历史未登记，仅作候选，禁止按前缀批量删）'
        else:
            category = 'unmatched_or_external'
            reason = '无登记轮次对应，属于常驻项目或其他构建，不自动处理'

        entries.append({
            'path': resolved,
            'name': child.name,
            'category': category,
            'workspace_path': ws_path,
            'workspace_exists': bool(ws_path and Path(ws_path).exists()),
            'round': matched_round['round'] if matched_round else None,
            'round_cleaned': matched_round['cleaned'] if matched_round else None,
            'pr_urls': matched_round['pr_urls'] if matched_round else [],
            'size_bytes': size,
            'size_mib': _mib(size),
            'reason': reason,
        })
        totals[category] = totals.get(category, 0) + size

    return {
        'derived_data_root': str(dd_root),
        'totals_bytes': totals,
        'totals_mib': {k: _mib(v) for k, v in totals.items()},
        'entries': entries,
    }


def _classify_worktree_manager(path: Path) -> tuple[str, str]:
    text = str(path)
    if '/.t3/worktrees/' in text:
        return 't3', '由 T3 Code 归档或清理对应线程工作树'
    if '/.codex/worktrees/' in text:
        return 'codex', '由 Codex 归档或确认无活跃会话后清理'
    if '/orca/workspaces/' in text:
        return 'orca', '通过 orca CLI 核对并归档工作树'
    if '/.claude/worktrees/' in text:
        return 'claude', '核对无活跃 Claude 会话后用 git worktree remove 清理'
    if '/.worktrees/' in text:
        return 'local-worktree', '确认提交已保存且无活跃会话后用 git worktree remove 清理'
    return 'custom', '人工核对归属后再决定是否移除'


def _list_repo_worktrees(repo: Path) -> list[dict]:
    out = _git_out(repo, 'worktree', 'list', '--porcelain')
    if not out:
        return []
    items = []
    current: dict = {}
    for line in out.splitlines() + ['']:
        if not line.strip():
            if current.get('path'):
                items.append(current)
            current = {}
            continue
        if line.startswith('worktree '):
            current['path'] = line[len('worktree '):].strip()
        elif line.startswith('HEAD '):
            current['head'] = line[len('HEAD '):].strip()
        elif line.startswith('branch '):
            current['branch'] = line[len('branch '):].strip().removeprefix('refs/heads/')
        elif line == 'detached':
            current['detached'] = True
    return items


def _find_large_ignored_dirs(wt_path: Path) -> list[dict]:
    """Identify large ignored top-level/dot dirs (like local model caches) to avoid accidental loss."""
    out = _git_out(wt_path, 'status', '--ignored', '--short', '-uall')
    if not out:
        return []
    top_ignored = set()
    for line in out.splitlines():
        if line.startswith('!! '):
            rel = line[3:].strip().rstrip('/')
            first = rel.split('/', 1)[0]
            if first:
                top_ignored.add(first)
    large = []
    for name in sorted(top_ignored):
        target = wt_path / name
        if not target.exists() or target.is_symlink():
            continue
        size = dir_size_bytes(target)
        if size >= LARGE_IGNORED_THRESHOLD_BYTES:
            large.append({'path': str(target), 'name': name, 'size_mib': _mib(size)})
    return large


def audit_worktrees(
    repo: Path,
    records: list[dict],
    *,
    include_family_repos: bool = False,
) -> dict:
    """List additional Git worktrees as archive candidates with safety checks; never deletes."""
    repo = Path(repo).resolve()
    parent = repo.parent
    repos = [repo]
    if include_family_repos:
        seen = {repo}
        for name in FAMILY_REPO_NAMES:
            candidate = (parent / name).resolve()
            if candidate not in seen and (candidate / '.git').exists():
                repos.append(candidate)
                seen.add(candidate)

    # Collect all registered evidence file paths to detect worktrees still holding unarchived reports.
    evidence_refs: list[tuple[str, Path]] = []
    for record in records:
        reports = record.get('reports') or ([record['report']] if record.get('report') else [])
        for rpt in reports:
            for key in ('zip', 'html'):
                raw = rpt.get(key)
                if raw:
                    evidence_refs.append((record['id'], Path(os.path.normpath(raw))))

    results = []
    for target_repo in repos:
        worktrees = _list_repo_worktrees(target_repo)
        if not worktrees:
            continue
        main_path = Path(worktrees[0]['path']).resolve()
        for wt in worktrees[1:]:
            wt_path = Path(wt['path'])
            manager, guidance = _classify_worktree_manager(wt_path)
            exists = wt_path.is_dir()
            if not exists:
                results.append({
                    'repo': target_repo.name,
                    'path': str(wt_path),
                    'manager': manager,
                    'branch': wt.get('branch'),
                    'exists': False,
                    'candidate_state': 'prunable_missing_dir',
                    'guidance': '目录已不存在，可核对后执行 git worktree prune',
                })
                continue

            status_out = _git_out(wt_path, 'status', '--porcelain')
            dirty = bool(status_out)
            head = wt.get('head')
            merged_into_main = False
            if head:
                merged_into_main = subprocess.run(
                    ['git', '-C', str(target_repo), 'merge-base', '--is-ancestor', head, 'origin/main'],
                    capture_output=True, check=False,
                ).returncode == 0

            unpushed = 0
            if wt.get('branch') and not merged_into_main:
                ahead = _git_out(wt_path, 'rev-list', '--count', f'origin/main..HEAD')
                if ahead and ahead.isdigit():
                    unpushed = int(ahead)

            wt_resolved = wt_path.resolve()
            embedded_evidence = sorted({
                rid for rid, epath in evidence_refs
                if str(epath).startswith(str(wt_resolved) + os.sep)
            })
            large_ignored = _find_large_ignored_dirs(wt_path)
            size = dir_size_bytes(wt_path)

            blockers = []
            if dirty:
                blockers.append('存在未提交改动')
            if not merged_into_main:
                blockers.append(f'HEAD 尚未合入 origin/main (领先 {unpushed} 提交)')
            if embedded_evidence:
                blockers.append(f'包含已登记 QA 报告，须先 archive-evidence: {", ".join(embedded_evidence)}')
            if large_ignored:
                blockers.append('包含大体积忽略目录/本地数据: ' + ', '.join(d['name'] for d in large_ignored))

            state = 'archive_candidate' if not blockers else 'hold_review_required'
            results.append({
                'repo': target_repo.name,
                'main_checkout': str(main_path),
                'path': str(wt_resolved),
                'manager': manager,
                'branch': wt.get('branch'),
                'detached': bool(wt.get('detached')),
                'head': head,
                'merged_into_main': merged_into_main,
                'dirty': dirty,
                'unpushed_commits': unpushed,
                'embedded_evidence_rounds': embedded_evidence,
                'large_ignored_dirs': large_ignored,
                'size_bytes': size,
                'size_mib': _mib(size),
                'candidate_state': state,
                'blockers': blockers,
                'guidance': guidance,
            })

    return {
        'scanned_repos': [r.name for r in repos],
        'total_additional_worktrees': len(results),
        'archive_candidates': sum(1 for item in results if item['candidate_state'] == 'archive_candidate'),
        'hold_review_required': sum(1 for item in results if item['candidate_state'] == 'hold_review_required'),
        'total_size_mib': _mib(sum(item.get('size_bytes', 0) for item in results)),
        'worktrees': results,
    }


def audit_evidence(records: list[dict], directory: Path) -> dict:
    """Audit all registered report ZIPs/HTMLs across every round without mutating hashes."""
    archive_root = evidence_archive_root(directory)
    worktree_markers = ('/.t3/worktrees/', '/.codex/worktrees/', '/orca/workspaces/',
                        '/.claude/worktrees/', '/.worktrees/')
    items = []
    counts: dict[str, int] = {}
    for record in records:
        round_id = record['id']
        reports = record.get('reports') or ([record['report']] if record.get('report') else [])
        for rpt in reports:
            zip_raw = rpt.get('zip')
            html_raw = rpt.get('html')
            recorded_sha = rpt.get('zip_sha256')
            zip_path = Path(zip_raw) if zip_raw else None
            html_path = Path(html_raw) if html_raw else None
            inside_worktree = any(
                marker in (zip_raw or '') or marker in (html_raw or '')
                for marker in worktree_markers
            )
            in_durable_archive = bool(
                zip_path and str(zip_path).startswith(str(archive_root.resolve()) + os.sep)
            )
            if not recorded_sha:
                state = 'missing_hash'
            elif not zip_path or not zip_path.is_file() or not html_path or not html_path.is_file():
                state = 'missing_file'
            else:
                actual_sha = digest(zip_path)
                state = 'valid' if actual_sha == recorded_sha else 'hash_mismatch'
            counts[state] = counts.get(state, 0) + 1
            if state != 'valid' or inside_worktree:
                items.append({
                    'round': round_id,
                    'state': state,
                    'zip': zip_raw,
                    'html': html_raw,
                    'recorded_sha256': recorded_sha,
                    'inside_worktree': inside_worktree,
                    'in_durable_archive': in_durable_archive,
                })
    return {
        'archive_root': str(archive_root),
        'counts': counts,
        'attention_items': items,
    }


def run_audit(
    repo: Path,
    directory: Path,
    *,
    include_family_repos: bool = False,
    query_github: bool = True,
    derived_data_root: Path = DEFAULT_DERIVED_DATA_ROOT,
) -> dict:
    records, corrupt = _load_all_records(directory)
    reconcile_summary, _ = reconcile(
        directory, apply=False, query_github=query_github, derived_data_root=derived_data_root,
    )
    return {
        'rounds': {
            'total': reconcile_summary.get('total_rounds', 0),
            'counts': reconcile_summary.get('counts', {}),
            'corrupt_records': corrupt,
            'non_cleaned': [
                item for item in reconcile_summary.get('rounds', [])
                if item.get('category') != 'already_cleaned'
            ],
        },
        'derived_data': audit_derived_data(records, derived_data_root=derived_data_root),
        'worktrees': audit_worktrees(repo, records, include_family_repos=include_family_repos),
        'evidence': audit_evidence(records, directory),
    }
