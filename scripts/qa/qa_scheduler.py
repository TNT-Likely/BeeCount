#!/usr/bin/env python3
"""Cross-session dynamic concurrency scheduler and metrics for BeeCount QA."""
from __future__ import annotations

from contextlib import contextmanager
from dataclasses import asdict, dataclass
import fcntl
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import threading
import time
import uuid

from pr_lifecycle import file_lock, write_json

STEP_KINDS = (
    'native_full_build',
    'incremental_build',
    'device_automation',
    'full_regression',
)
BUILD_STEP_KINDS = {'native_full_build', 'incremental_build'}

DEFAULT_NORMAL_CAP = 2
DEFAULT_LOW_CAP = 3
DEFAULT_NATIVE_FULL_BUILD_CAP = 2
DEFAULT_DISK_WARN_GIB = 30.0
DEFAULT_DISK_BLOCK_GIB = 20.0
DEFAULT_WARMUP_SECONDS = 8.0
DEFAULT_LOW_SAMPLE_INTERVAL = 3.0
DEFAULT_POLL_INTERVAL = 2.0
DEFAULT_WAIT_TIMEOUT = 1800.0
DEFAULT_HEARTBEAT_INTERVAL = 5.0
DEFAULT_SWAP_WARN_DELTA_MB = 256.0
DEFAULT_SWAP_CRITICAL_DELTA_MB = 1024.0
DEFAULT_STARVATION_SECONDS = 120.0
# macOS XNU kern.memorystatus_vm_pressure_level (DISPATCH_MEMORYPRESSURE_*)
VM_PRESSURE_NORMAL = 1
VM_PRESSURE_WARN = 2
VM_PRESSURE_CRITICAL = 4


@dataclass
class SystemPressure:
    timestamp: float
    vm_pressure_level: int | None
    memory_free_pct: int | None
    swap_used_mb: float | None
    swap_delta_mb: float | None
    load_1m: float | None
    cpu_count: int
    load_ratio: float | None
    booted_simulators: int | None
    disk_free_gib: float | None
    signals_complete: bool
    pressure_tier: str
    disk_warning: bool
    disk_blocked: bool
    recommended_parallelism: int
    notes: list[str]

    def to_dict(self) -> dict:
        return asdict(self)


@dataclass
class StepLease:
    lease_id: str
    step_kind: str
    round_id: str | None
    run_id: str | None
    label: str | None
    wait_seconds: float
    recommended_parallelism: int
    pressure: SystemPressure


def scheduler_root(registry_dir: Path) -> Path:
    root = Path(registry_dir).parent / 'scheduler'
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    return root


def metrics_path(registry_dir: Path) -> Path:
    parent = Path(registry_dir).parent
    parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    return parent / 'metrics.jsonl'


def _run_text(args: list[str], *, timeout: float = 5.0) -> str | None:
    try:
        completed = subprocess.run(
            args, capture_output=True, text=True, timeout=timeout, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    if completed.returncode != 0:
        return None
    return completed.stdout.strip()


def _parse_swap_used_mb(raw: str | None) -> float | None:
    if not raw:
        return None
    match = re.search(r'used\s*=\s*([0-9]+(?:\.[0-9]+)?)([KMGT])', raw, re.I)
    if not match:
        return None
    value = float(match.group(1))
    unit = match.group(2).upper()
    factor = {'K': 1 / 1024.0, 'M': 1.0, 'G': 1024.0, 'T': 1024.0 * 1024.0}[unit]
    return round(value * factor, 2)


def _parse_memory_free_pct(raw: str | None) -> int | None:
    if not raw:
        return None
    match = re.search(r'System-wide memory free percentage:\s*(\d+)%', raw)
    return int(match.group(1)) if match else None


def _count_booted_simulators() -> int | None:
    raw = _run_text(['xcrun', 'simctl', 'list', 'devices', 'booted', '-j'], timeout=8.0)
    if raw is None:
        return None
    try:
        payload = json.loads(raw)
        groups = payload.get('devices', {})
        return sum(
            1 for group in groups.values()
            for dev in group if dev.get('state') == 'Booted'
        )
    except (ValueError, TypeError):
        return None


def read_host_signals(disk_path: Path | None = None) -> dict:
    """Read raw host pressure signals; missing values stay None."""
    vm_raw = _run_text(['sysctl', '-n', 'kern.memorystatus_vm_pressure_level'])
    vm_level = int(vm_raw) if vm_raw and vm_raw.isdigit() else None
    mp_raw = _run_text(['memory_pressure', '-Q'])
    mem_free_pct = _parse_memory_free_pct(mp_raw)
    swap_raw = _run_text(['sysctl', 'vm.swapusage'])
    swap_used_mb = _parse_swap_used_mb(swap_raw)
    try:
        load_1m = os.getloadavg()[0]
    except OSError:
        load_1m = None
    cpu_count = max(1, os.cpu_count() or 1)
    booted = _count_booted_simulators()
    target_path = disk_path if disk_path and disk_path.exists() else Path.home()
    try:
        usage = shutil.disk_usage(target_path)
        disk_free_gib = round(usage.free / (1024 ** 3), 2)
    except OSError:
        disk_free_gib = None
    return {
        'timestamp': time.time(),
        'vm_pressure_level': vm_level,
        'memory_free_pct': mem_free_pct,
        'swap_used_mb': swap_used_mb,
        'load_1m': round(load_1m, 2) if load_1m is not None else None,
        'cpu_count': cpu_count,
        'booted_simulators': booted,
        'disk_free_gib': disk_free_gib,
    }


def classify_pressure(
    signals: dict,
    *,
    previous_swap_used_mb: float | None = None,
    disk_warn_gib: float = DEFAULT_DISK_WARN_GIB,
    disk_block_gib: float = DEFAULT_DISK_BLOCK_GIB,
) -> SystemPressure:
    vm_level = signals.get('vm_pressure_level')
    mem_free_pct = signals.get('memory_free_pct')
    swap_used_mb = signals.get('swap_used_mb')
    load_1m = signals.get('load_1m')
    cpu_count = max(1, int(signals.get('cpu_count') or 1))
    booted = signals.get('booted_simulators')
    disk_free_gib = signals.get('disk_free_gib')
    timestamp = float(signals.get('timestamp') or time.time())

    swap_delta_mb = None
    if swap_used_mb is not None and previous_swap_used_mb is not None:
        swap_delta_mb = round(max(0.0, swap_used_mb - previous_swap_used_mb), 2)

    load_ratio = round(load_1m / cpu_count, 3) if load_1m is not None else None
    signals_complete = all(
        value is not None
        for value in (vm_level, mem_free_pct, swap_used_mb, load_1m, disk_free_gib, booted)
    )

    notes: list[str] = []
    disk_warning = disk_free_gib is not None and disk_free_gib < disk_warn_gib
    disk_blocked = disk_free_gib is not None and disk_free_gib < disk_block_gib
    if disk_blocked:
        notes.append(f'磁盘剩余 {disk_free_gib:.1f} GiB (< {disk_block_gib:.0f} GiB)，暂缓大体积构建')
    elif disk_warning:
        notes.append(f'磁盘剩余 {disk_free_gib:.1f} GiB (< {disk_warn_gib:.0f} GiB)，建议及时清理')

    critical = False
    elevated = False
    if vm_level is not None and vm_level >= VM_PRESSURE_CRITICAL:
        critical = True
        notes.append(f'内存压力严重 (vm_pressure_level={vm_level})')
    elif vm_level is not None and vm_level >= VM_PRESSURE_WARN:
        elevated = True
        notes.append(f'内存压力升高 (vm_pressure_level={vm_level})')

    if mem_free_pct is not None:
        if mem_free_pct <= 12:
            critical = True
            notes.append(f'系统空闲内存过低 ({mem_free_pct}%)')
        elif mem_free_pct <= 25:
            elevated = True
            notes.append(f'系统空闲内存偏低 ({mem_free_pct}%)')

    if swap_delta_mb is not None:
        if swap_delta_mb >= DEFAULT_SWAP_CRITICAL_DELTA_MB:
            critical = True
            notes.append(f'近期交换写入激增 (+{swap_delta_mb:.0f} MiB)')
        elif swap_delta_mb >= DEFAULT_SWAP_WARN_DELTA_MB:
            elevated = True
            notes.append(f'近期交换写入升高 (+{swap_delta_mb:.0f} MiB)')

    if load_ratio is not None:
        if load_ratio >= 2.2:
            critical = True
            notes.append(f'CPU 负荷过高 (load1={load_1m:.2f}/{cpu_count})')
        elif load_ratio >= 1.25:
            elevated = True
            notes.append(f'CPU 负荷偏高 (load1={load_1m:.2f}/{cpu_count})')

    if booted is not None and booted >= 4:
        elevated = True
        notes.append(f'整机已开机 {booted} 台模拟器')

    if critical:
        tier = 'critical'
    elif elevated:
        tier = 'elevated'
    elif (
        signals_complete
        and vm_level is not None and vm_level <= VM_PRESSURE_NORMAL
        and mem_free_pct is not None and mem_free_pct >= 30
        and (swap_delta_mb is None or swap_delta_mb < 128.0)
        and load_ratio is not None and load_ratio < 0.75
        and not disk_warning
        and (booted is not None and booted <= 3)
    ):
        tier = 'low'
    else:
        tier = 'normal'
        if not signals_complete:
            notes.append('部分压力信号缺失，保持常规并发上限')

    if tier == 'critical':
        parallelism = max(1, min(2, cpu_count // 6 or 1))
    elif tier == 'elevated':
        parallelism = max(2, min(4, cpu_count // 3 or 2))
    elif tier == 'normal':
        parallelism = max(2, min(6, cpu_count // 2 or 2))
    else:
        parallelism = max(4, min(8, (cpu_count * 2) // 3 or 4))

    return SystemPressure(
        timestamp=timestamp,
        vm_pressure_level=vm_level,
        memory_free_pct=mem_free_pct,
        swap_used_mb=swap_used_mb,
        swap_delta_mb=swap_delta_mb,
        load_1m=load_1m,
        cpu_count=cpu_count,
        load_ratio=load_ratio,
        booted_simulators=booted,
        disk_free_gib=disk_free_gib,
        signals_complete=signals_complete,
        pressure_tier=tier,
        disk_warning=disk_warning,
        disk_blocked=disk_blocked,
        recommended_parallelism=parallelism,
        notes=notes,
    )


def _process_start(pid: int) -> str | None:
    return _run_text(['ps', '-p', str(pid), '-o', 'lstart='])


def _process_group_alive(pgid: int, *, exclude_pid: int | None = None) -> list[int]:
    """Return active PIDs belonging to pgid (used before reclaiming crashed leases)."""
    raw = _run_text(['ps', '-axo', 'pid=,pgid='])
    if raw is None:
        return []
    alive = []
    for line in raw.splitlines():
        parts = line.split()
        if len(parts) != 2:
            continue
        try:
            pid_val, pgid_val = int(parts[0]), int(parts[1])
        except ValueError:
            continue
        if pgid_val == pgid and pid_val != exclude_pid:
            alive.append(pid_val)
    return alive


def _child_pids(ppid: int) -> list[int]:
    raw = _run_text(['ps', '-axo', 'pid=,ppid='])
    if raw is None:
        return []
    children = []
    for line in raw.splitlines():
        parts = line.split()
        if len(parts) != 2:
            continue
        try:
            pid_val, parent_val = int(parts[0]), int(parts[1])
        except ValueError:
            continue
        if parent_val == ppid:
            children.append(pid_val)
    return children


def _lock_is_held(lock_path: Path) -> bool:
    if not lock_path.exists():
        return False
    fd = os.open(lock_path, os.O_CREAT | os.O_NOFOLLOW | os.O_RDWR, 0o600)
    try:
        try:
            fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return True
        fcntl.flock(fd, fcntl.LOCK_UN)
        return False
    finally:
        os.close(fd)


def inspect_leases(root: Path, *, clean_stale: bool = True) -> tuple[list[dict], list[dict]]:
    """Return (active_leases, lingering_orphans).

    A crashed lease whose OS file lock was released is only cleaned after confirming
    both the holder process and any child processes/process group have exited.
    """
    leases_dir = root / 'leases'
    leases_dir.mkdir(mode=0o700, parents=True, exist_ok=True)
    active: list[dict] = []
    orphans: list[dict] = []
    for path in sorted(leases_dir.glob('*.json')):
        lease_id = path.stem
        lock_path = leases_dir / f'{lease_id}.lock'
        try:
            data = json.loads(path.read_text(encoding='utf-8'))
        except (OSError, ValueError):
            if clean_stale and not _lock_is_held(lock_path):
                path.unlink(missing_ok=True)
                lock_path.unlink(missing_ok=True)
            continue

        if _lock_is_held(lock_path):
            active.append(data)
            continue

        # Lock is free -> holder process exited or crashed. Verify no child/pgid remains!
        pid = data.get('pid')
        expected_start = data.get('process_start')
        pgid = data.get('pgid')
        still_running = False
        reason = None
        if pid:
            current_start = _process_start(int(pid))
            if current_start and expected_start and current_start == expected_start:
                still_running = True
                reason = f'原进程 PID {pid} 仍在运行'
            else:
                children = _child_pids(int(pid))
                if children:
                    still_running = True
                    reason = f'原进程 PID {pid} 仍有子进程 {children}'
        if not still_running and pgid and pid and int(pgid) == int(pid):
            group_pids = _process_group_alive(int(pgid))
            if group_pids:
                still_running = True
                reason = f'原进程组 {pgid} 仍有活跃子进程 {group_pids}'

        if still_running:
            entry = dict(data, state='orphaned_children_active', orphan_reason=reason)
            orphans.append(entry)
            active.append(entry)
        elif clean_stale:
            path.unlink(missing_ok=True)
            lock_path.unlink(missing_ok=True)
    return active, orphans


def _inspect_queue(root: Path, *, clean_stale: bool = True) -> list[dict]:
    queue_dir = root / 'queue'
    queue_dir.mkdir(mode=0o700, parents=True, exist_ok=True)
    items: list[dict] = []
    for path in sorted(queue_dir.glob('*.json')):
        try:
            data = json.loads(path.read_text(encoding='utf-8'))
        except (OSError, ValueError):
            if clean_stale:
                path.unlink(missing_ok=True)
            continue
        pid = data.get('pid')
        expected_start = data.get('process_start')
        if pid:
            current_start = _process_start(int(pid))
            if not current_start or (expected_start and current_start != expected_start):
                if clean_stale:
                    path.unlink(missing_ok=True)
                continue
        items.append(data)
    items.sort(key=lambda item: (float(item.get('enqueued_at', 0.0)), item.get('ticket_id', '')))
    return items


def _load_sampler_state(root: Path) -> dict:
    path = root / 'sampler-state.json'
    if not path.is_file():
        return {}
    try:
        return json.loads(path.read_text(encoding='utf-8'))
    except (OSError, ValueError):
        return {}


def _update_sampler_state(
    root: Path,
    pressure: SystemPressure,
    active_leases: list[dict],
    *,
    warmup_seconds: float,
    low_sample_interval: float,
) -> tuple[dict, int]:
    """Track sustained low-pressure samples after >=2 active steps enter real load."""
    state = _load_sampler_state(root)
    now = pressure.timestamp
    two_warmed = (
        len(active_leases) >= DEFAULT_NORMAL_CAP
        and all(
            (now - float(lease.get('started_at', now))) >= warmup_seconds
            for lease in active_leases[:DEFAULT_NORMAL_CAP]
        )
    )
    streak = int(state.get('low_pressure_streak') or 0)
    last_low_at = float(state.get('last_low_sample_at') or 0.0)

    if pressure.pressure_tier == 'low' and pressure.signals_complete and two_warmed:
        if streak == 0:
            streak = 1
            last_low_at = now
        elif (now - last_low_at) >= low_sample_interval:
            streak += 1
            last_low_at = now
    else:
        streak = 0
        last_low_at = 0.0

    updated = {
        'last_sampled_at': now,
        'last_swap_used_mb': pressure.swap_used_mb,
        'last_pressure_tier': pressure.pressure_tier,
        'low_pressure_streak': streak,
        'last_low_sample_at': last_low_at,
    }
    write_json(root / 'sampler-state.json', updated)
    return updated, streak


def evaluate_admission(
    step_kind: str,
    active_leases: list[dict],
    queue_items: list[dict],
    ticket_id: str,
    pressure: SystemPressure,
    *,
    low_pressure_streak: int = 0,
    warmup_seconds: float = DEFAULT_WARMUP_SECONDS,
    starvation_seconds: float = DEFAULT_STARVATION_SECONDS,
) -> tuple[bool, str, int]:
    """Decide whether ticket_id can start step_kind now.

    Returns (allowed, reason, effective_total_cap).
    """
    if step_kind not in STEP_KINDS:
        raise ValueError(f'Unsupported QA step kind: {step_kind}')

    if pressure.disk_blocked and step_kind in BUILD_STEP_KINDS:
        return (
            False,
            f'磁盘剩余 {pressure.disk_free_gib:.1f} GiB (< {DEFAULT_DISK_BLOCK_GIB:.0f} GiB)，暂缓大体积构建',
            0,
        )

    if pressure.pressure_tier == 'critical':
        detail = '；'.join(pressure.notes) or '整机负荷严重'
        return False, f'系统高压暂缓新步骤：{detail}', 0

    now = pressure.timestamp
    active_count = len(active_leases)
    active_full_builds = sum(1 for item in active_leases if item.get('step_kind') == 'native_full_build')

    if pressure.pressure_tier == 'elevated':
        total_cap = 1
    elif pressure.pressure_tier == 'low' and pressure.signals_complete:
        two_warmed = (
            active_count >= DEFAULT_NORMAL_CAP
            and all(
                (now - float(item.get('started_at', now))) >= warmup_seconds
                for item in active_leases[:DEFAULT_NORMAL_CAP]
            )
        )
        if active_count < DEFAULT_NORMAL_CAP:
            total_cap = DEFAULT_NORMAL_CAP
        elif two_warmed and low_pressure_streak >= 2:
            total_cap = DEFAULT_LOW_CAP
        else:
            total_cap = DEFAULT_NORMAL_CAP
    else:
        total_cap = DEFAULT_NORMAL_CAP

    # Check step-specific caps first.
    if step_kind == 'native_full_build' and active_full_builds >= min(total_cap, DEFAULT_NATIVE_FULL_BUILD_CAP):
        return (
            False,
            f'原生完整编译已达上限 ({active_full_builds}/{min(total_cap, DEFAULT_NATIVE_FULL_BUILD_CAP)})',
            total_cap,
        )

    if active_count >= total_cap:
        if pressure.pressure_tier == 'low' and active_count == DEFAULT_NORMAL_CAP:
            return (
                False,
                f'当前 {active_count} 项高开销任务运行中，等待前两项进入实际负载并完成连续低负荷采样 ({low_pressure_streak}/2)',
                total_cap,
            )
        return (
            False,
            f'高开销任务并发已满 ({active_count}/{total_cap}，负荷等级 {pressure.pressure_tier})',
            total_cap,
        )

    # Queue ordering with anti-starvation and non-blocking bypass for eligible shorter steps.
    eligible_ahead = []
    starved_full_build_ahead = False
    for item in queue_items:
        if item.get('ticket_id') == ticket_id:
            break
        ahead_kind = item.get('step_kind')
        waited = now - float(item.get('enqueued_at', now))
        ahead_full_blocked = (
            ahead_kind == 'native_full_build'
            and active_full_builds >= min(total_cap, DEFAULT_NATIVE_FULL_BUILD_CAP)
        )
        ahead_disk_blocked = pressure.disk_blocked and ahead_kind in BUILD_STEP_KINDS
        if not ahead_full_blocked and not ahead_disk_blocked:
            eligible_ahead.append(item)
        elif ahead_kind == 'native_full_build' and waited >= starvation_seconds and step_kind == 'native_full_build':
            starved_full_build_ahead = True

    if eligible_ahead:
        front = eligible_ahead[0]
        return (
            False,
            f'排队等待更早提交的同级任务 ({front.get("step_kind")} / round={front.get("round_id") or "-"})',
            total_cap,
        )
    if starved_full_build_ahead:
        return False, '优先保障久等队列中的原生完整编译任务', total_cap

    return True, 'allowed', total_cap


def record_metric(registry_dir: Path, event: dict) -> None:
    """Append a sanitized timing/resource metric line under a file lock."""
    path = metrics_path(registry_dir)
    payload = dict(event)
    payload.setdefault('recorded_at', time.time())
    lock = path.with_suffix('.lock')
    with file_lock(lock):
        with path.open('a', encoding='utf-8') as handle:
            handle.write(json.dumps(payload, ensure_ascii=False) + '\n')
            handle.flush()


def summarize_metrics(registry_dir: Path, *, limit: int = 200) -> dict:
    path = metrics_path(registry_dir)
    if not path.is_file():
        return {'count': 0, 'by_action': {}, 'recent': []}
    entries = []
    for line in path.read_text(encoding='utf-8').splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            entries.append(json.loads(line))
        except ValueError:
            continue
    by_action: dict[str, dict] = {}
    for entry in entries:
        action = str(entry.get('action') or entry.get('step_kind') or 'unknown')
        bucket = by_action.setdefault(action, {
            'count': 0,
            'total_wait_seconds': 0.0,
            'max_wait_seconds': 0.0,
            'total_duration_seconds': 0.0,
            'max_duration_seconds': 0.0,
        })
        bucket['count'] += 1
        wait_s = float(entry.get('wait_seconds') or 0.0)
        dur_s = float(entry.get('duration_seconds') or 0.0)
        bucket['total_wait_seconds'] = round(bucket['total_wait_seconds'] + wait_s, 3)
        bucket['max_wait_seconds'] = round(max(bucket['max_wait_seconds'], wait_s), 3)
        bucket['total_duration_seconds'] = round(bucket['total_duration_seconds'] + dur_s, 3)
        bucket['max_duration_seconds'] = round(max(bucket['max_duration_seconds'], dur_s), 3)
    for bucket in by_action.values():
        count = max(1, bucket['count'])
        bucket['avg_wait_seconds'] = round(bucket['total_wait_seconds'] / count, 3)
        bucket['avg_duration_seconds'] = round(bucket['total_duration_seconds'] / count, 3)
    return {
        'count': len(entries),
        'by_action': by_action,
        'recent': entries[-min(limit, 20):],
    }


def has_active_round_lease(registry_dir: Path, round_id: str, run_roots: set[str] | None = None) -> list[dict]:
    """Return active/orphaned leases matching this round or any of its run roots."""
    root = scheduler_root(registry_dir)
    with file_lock(root / 'state.lock'):
        active, _ = inspect_leases(root, clean_stale=True)
    matches = []
    for lease in active:
        if lease.get('round_id') == round_id:
            matches.append(lease)
        elif run_roots and lease.get('run_id') in run_roots:
            matches.append(lease)
    return matches


def scheduler_status(
    registry_dir: Path,
    *,
    disk_path: Path | None = None,
    sampler=read_host_signals,
) -> dict:
    root = scheduler_root(registry_dir)
    with file_lock(root / 'state.lock'):
        active, orphans = inspect_leases(root, clean_stale=True)
        queue = _inspect_queue(root, clean_stale=True)
        prev = _load_sampler_state(root)
        signals = sampler(disk_path)
        pressure = classify_pressure(signals, previous_swap_used_mb=prev.get('last_swap_used_mb'))
    return {
        'scheduler_dir': str(root),
        'pressure': pressure.to_dict(),
        'active_leases': active,
        'orphaned_leases': orphans,
        'queue': queue,
    }


@contextmanager
def acquire_step_lease(
    registry_dir: Path,
    step_kind: str,
    *,
    round_id: str | None = None,
    run_id: str | None = None,
    label: str | None = None,
    disk_path: Path | None = None,
    timeout: float = DEFAULT_WAIT_TIMEOUT,
    poll_interval: float = DEFAULT_POLL_INTERVAL,
    warmup_seconds: float = DEFAULT_WARMUP_SECONDS,
    low_sample_interval: float = DEFAULT_LOW_SAMPLE_INTERVAL,
    heartbeat_interval: float = DEFAULT_HEARTBEAT_INTERVAL,
    sampler=read_host_signals,
    clock=time.monotonic,
    sleeper=time.sleep,
):
    """Acquire a dynamic concurrency lease for one heavy QA step, releasing on exit."""
    if step_kind not in STEP_KINDS:
        raise ValueError(f'Unsupported QA step kind: {step_kind}')
    root = scheduler_root(registry_dir)
    leases_dir = root / 'leases'
    queue_dir = root / 'queue'
    leases_dir.mkdir(mode=0o700, parents=True, exist_ok=True)
    queue_dir.mkdir(mode=0o700, parents=True, exist_ok=True)

    ticket_id = f'{int(time.time() * 1000)}-{os.getpid()}-{uuid.uuid4().hex[:8]}'
    queue_file = queue_dir / f'{ticket_id}.json'
    pid = os.getpid()
    proc_start = _process_start(pid)
    try:
        pgid = os.getpgid(pid)
    except OSError:
        pgid = pid

    enqueued_mono = clock()
    enqueued_wall = time.time()
    ticket = {
        'ticket_id': ticket_id,
        'pid': pid,
        'pgid': pgid,
        'process_start': proc_start,
        'step_kind': step_kind,
        'round_id': round_id,
        'run_id': run_id,
        'label': label,
        'enqueued_at': enqueued_wall,
    }

    with file_lock(root / 'state.lock'):
        write_json(queue_file, ticket)

    lease_id = ticket_id
    lease_lock_path = leases_dir / f'{lease_id}.lock'
    lease_file = leases_dir / f'{lease_id}.json'
    lease_fd: int | None = None
    last_announced: str | None = None
    last_reason = '未知阻塞'
    acquired_pressure: SystemPressure | None = None

    try:
        while True:
            with file_lock(root / 'state.lock'):
                active, _ = inspect_leases(root, clean_stale=True)
                queue = _inspect_queue(root, clean_stale=True)
                prev = _load_sampler_state(root)
                signals = sampler(disk_path)
                pressure = classify_pressure(
                    signals, previous_swap_used_mb=prev.get('last_swap_used_mb'),
                )
                _, streak = _update_sampler_state(
                    root, pressure, active,
                    warmup_seconds=warmup_seconds,
                    low_sample_interval=low_sample_interval,
                )
                allowed, reason, cap = evaluate_admission(
                    step_kind, active, queue, ticket_id, pressure,
                    low_pressure_streak=streak,
                    warmup_seconds=warmup_seconds,
                )
                if allowed:
                    lease_fd = os.open(lease_lock_path, os.O_CREAT | os.O_NOFOLLOW | os.O_RDWR, 0o600)
                    fcntl.flock(lease_fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
                    now_wall = time.time()
                    lease_data = {
                        'lease_id': lease_id,
                        'pid': pid,
                        'pgid': pgid,
                        'process_start': proc_start,
                        'step_kind': step_kind,
                        'round_id': round_id,
                        'run_id': run_id,
                        'label': label,
                        'started_at': now_wall,
                        'heartbeat_at': now_wall,
                        'recommended_parallelism': pressure.recommended_parallelism,
                    }
                    write_json(lease_file, lease_data)
                    queue_file.unlink(missing_ok=True)
                    acquired_pressure = pressure
                    break

                last_reason = reason
                waited = clock() - enqueued_mono
                if waited >= timeout:
                    active_summary = ', '.join(
                        f'{item.get("step_kind")}(round={item.get("round_id") or "-"}, pid={item.get("pid")})'
                        for item in active
                    ) or '无'
                    raise TimeoutError(
                        f'QA 调度等待超时 ({waited:.1f}s)：{reason}；当前活跃步骤：{active_summary}'
                    )
                stages = ', '.join(
                    f'{item.get("step_kind")}[{item.get("round_id") or item.get("run_id") or "-"}]'
                    for item in active
                ) or '无'
                notice = (
                    f'QA 调度排队中 ({step_kind}, 已等 {waited:.0f}s, 上限 {cap}): '
                    f'{reason} | 活跃: {stages}'
                )
                if notice != last_announced:
                    print(notice, flush=True)
                    last_announced = notice
            sleeper(poll_interval)
    except BaseException:
        queue_file.unlink(missing_ok=True)
        if lease_fd is not None:
            lease_file.unlink(missing_ok=True)
            os.close(lease_fd)
            lease_lock_path.unlink(missing_ok=True)
        raise

    assert acquired_pressure is not None
    if acquired_pressure.disk_warning:
        print(
            f'QA 资源提醒：磁盘剩余 {acquired_pressure.disk_free_gib:.1f} GiB '
            f'(< {DEFAULT_DISK_WARN_GIB:.0f} GiB)，建议交付后及时 prune-build 或清理已合并轮次',
            flush=True,
        )

    wait_seconds = round(clock() - enqueued_mono, 3)
    if wait_seconds >= 0.5:
        print(
            f'QA 调度已放行 ({step_kind}, 等待 {wait_seconds:.1f}s, '
            f'负荷 {acquired_pressure.pressure_tier}, 建议并发 {acquired_pressure.recommended_parallelism})',
            flush=True,
        )

    stop_heartbeat = threading.Event()

    def _heartbeat() -> None:
        while not stop_heartbeat.wait(heartbeat_interval):
            try:
                if not lease_file.exists():
                    break
                data = json.loads(lease_file.read_text(encoding='utf-8'))
                data['heartbeat_at'] = time.time()
                write_json(lease_file, data)
            except (OSError, ValueError):
                break

    hb_thread = threading.Thread(target=_heartbeat, daemon=True)
    hb_thread.start()
    step_started = clock()
    status = 'ok'
    try:
        yield StepLease(
            lease_id=lease_id,
            step_kind=step_kind,
            round_id=round_id,
            run_id=run_id,
            label=label,
            wait_seconds=wait_seconds,
            recommended_parallelism=acquired_pressure.recommended_parallelism,
            pressure=acquired_pressure,
        )
    except BaseException:
        status = 'error'
        raise
    finally:
        stop_heartbeat.set()
        hb_thread.join(timeout=1.0)
        duration_seconds = round(clock() - step_started, 3)
        with file_lock(root / 'state.lock'):
            lease_file.unlink(missing_ok=True)
            if lease_fd is not None:
                os.close(lease_fd)
            lease_lock_path.unlink(missing_ok=True)
        try:
            record_metric(registry_dir, {
                'action': step_kind,
                'round_id': round_id,
                'run_id': run_id,
                'label': label,
                'status': status,
                'wait_seconds': wait_seconds,
                'duration_seconds': duration_seconds,
                'pressure_tier': acquired_pressure.pressure_tier,
                'booted_simulators': acquired_pressure.booted_simulators,
                'disk_free_gib': acquired_pressure.disk_free_gib,
                'recommended_parallelism': acquired_pressure.recommended_parallelism,
            })
        except OSError:
            pass
