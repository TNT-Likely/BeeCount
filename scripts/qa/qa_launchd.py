#!/usr/bin/env python3
"""Manage the user-level macOS launchd job for BeeCount QA reconcile."""
from __future__ import annotations

import os
from pathlib import Path
import plistlib
import subprocess
import sys

LABEL = 'com.tntlikely.beecount.qa-reconcile'
DEFAULT_AGENTS_DIR = Path.home() / 'Library/LaunchAgents'
DEFAULT_INTERVAL_SECONDS = 900
DEFAULT_PATH = '/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin'


def _is_linked_worktree(repo: Path) -> bool:
    git_dir = Path(subprocess.check_output(
        ['git', '-C', str(repo), 'rev-parse', '--path-format=absolute', '--git-dir'],
        text=True,
    ).strip()).resolve()
    common_dir = Path(subprocess.check_output(
        ['git', '-C', str(repo), 'rev-parse', '--path-format=absolute', '--git-common-dir'],
        text=True,
    ).strip()).resolve()
    return git_dir != common_dir


def plist_path(agents_dir: Path = DEFAULT_AGENTS_DIR) -> Path:
    return Path(agents_dir).expanduser() / f'{LABEL}.plist'


def build_plist_payload(
    repo: Path,
    *,
    mode: str = 'dry-run',
    interval: int = DEFAULT_INTERVAL_SECONDS,
    python_executable: str | None = None,
) -> dict:
    if mode not in ('dry-run', 'apply'):
        raise ValueError(f'Unsupported launchd mode: {mode}')
    if interval < 60:
        raise ValueError('StartInterval must be at least 60 seconds')
    repo = Path(repo).expanduser().resolve()
    script = repo / 'scripts/qa/pr_lifecycle.py'
    if not script.is_file():
        raise ValueError(f'Missing pr_lifecycle.py in target repository: {script}')
    common_dir = Path(subprocess.check_output(
        ['git', '-C', str(repo), 'rev-parse', '--path-format=absolute', '--git-common-dir'],
        text=True,
    ).strip()).resolve()
    logs_dir = common_dir / 'beecount-qa' / 'logs'
    logs_dir.mkdir(mode=0o700, parents=True, exist_ok=True)
    log_file = logs_dir / 'reconcile-agent.log'

    args = [
        python_executable or sys.executable,
        str(script),
        '--repo', str(repo),
        'reconcile',
        '--auto',
    ]
    if mode == 'apply':
        args.append('--apply')

    return {
        'Label': LABEL,
        'ProgramArguments': args,
        'StartInterval': int(interval),
        'RunAtLoad': True,
        'WorkingDirectory': str(repo),
        'StandardOutPath': str(log_file),
        'StandardErrorPath': str(log_file),
        'EnvironmentVariables': {
            'PATH': DEFAULT_PATH,
            'PYTHONDONTWRITEBYTECODE': '1',
        },
        'ProcessType': 'Background',
        'LowPriorityIO': True,
    }


def _launchctl_domain() -> str:
    return f'gui/{os.getuid()}'


def _launchctl_status() -> dict:
    probe = subprocess.run(
        ['launchctl', 'print', f'{_launchctl_domain()}/{LABEL}'],
        capture_output=True, text=True, check=False,
    )
    return {
        'loaded': probe.returncode == 0,
        'detail': probe.stdout.splitlines()[:12] if probe.returncode == 0 else probe.stderr.strip(),
    }


def manage_launchd(
    subaction: str,
    *,
    repo: Path,
    mode: str = 'dry-run',
    interval: int = DEFAULT_INTERVAL_SECONDS,
    allow_worktree: bool = False,
    agents_dir: Path = DEFAULT_AGENTS_DIR,
    run_launchctl: bool = True,
) -> dict:
    target = plist_path(agents_dir)
    repo = Path(repo).expanduser().resolve()

    if subaction == 'status':
        installed = target.is_file()
        payload = plistlib.loads(target.read_bytes()) if installed else None
        return {
            'label': LABEL,
            'plist': str(target),
            'installed': installed,
            'program_arguments': (payload or {}).get('ProgramArguments'),
            'start_interval': (payload or {}).get('StartInterval'),
            'mode': 'apply' if payload and '--apply' in (payload.get('ProgramArguments') or []) else ('dry-run' if installed else None),
            'launchctl': _launchctl_status() if run_launchctl else None,
        }

    if subaction == 'install':
        if not allow_worktree and _is_linked_worktree(repo):
            raise ValueError(
                'Refusing to point launchd at a temporary git worktree; '
                'run against the main BeeCount checkout (or pass --allow-worktree for testing)'
            )
        payload = build_plist_payload(repo, mode=mode, interval=interval)
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(plistlib.dumps(payload))
        if run_launchctl:
            domain = _launchctl_domain()
            subprocess.run(['launchctl', 'bootout', f'{domain}/{LABEL}'],
                           capture_output=True, text=True, check=False)
            subprocess.run(['launchctl', 'bootstrap', domain, str(target)],
                           check=True, capture_output=True, text=True)
        return {
            'label': LABEL,
            'action': 'installed',
            'plist': str(target),
            'mode': mode,
            'interval': interval,
            'program_arguments': payload['ProgramArguments'],
        }

    if subaction == 'uninstall':
        if run_launchctl:
            subprocess.run(['launchctl', 'bootout', f'{_launchctl_domain()}/{LABEL}'],
                           capture_output=True, text=True, check=False)
        existed = target.exists()
        target.unlink(missing_ok=True)
        return {'label': LABEL, 'action': 'uninstalled', 'plist': str(target), 'removed': existed}

    if subaction == 'disable':
        if run_launchctl:
            subprocess.run(['launchctl', 'disable', f'{_launchctl_domain()}/{LABEL}'],
                           capture_output=True, text=True, check=False)
            subprocess.run(['launchctl', 'bootout', f'{_launchctl_domain()}/{LABEL}'],
                           capture_output=True, text=True, check=False)
        return {'label': LABEL, 'action': 'disabled', 'plist': str(target)}

    if subaction == 'enable':
        if not target.is_file():
            raise ValueError(f'LaunchAgent plist does not exist yet: {target}')
        if run_launchctl:
            domain = _launchctl_domain()
            subprocess.run(['launchctl', 'enable', f'{domain}/{LABEL}'],
                           capture_output=True, text=True, check=False)
            subprocess.run(['launchctl', 'bootstrap', domain, str(target)],
                           capture_output=True, text=True, check=False)
        return {'label': LABEL, 'action': 'enabled', 'plist': str(target)}

    raise ValueError(f'Unsupported launchd subaction: {subaction}')
