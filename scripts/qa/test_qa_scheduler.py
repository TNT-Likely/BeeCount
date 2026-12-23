"""Tests for dynamic cross-session QA concurrency scheduling and pressure classification."""
import json
import os
from pathlib import Path
import tempfile
import threading
import time
import unittest
from unittest.mock import patch

import qa_scheduler as sched


def make_signals(
    *,
    timestamp=1000.0,
    vm_pressure_level=sched.VM_PRESSURE_NORMAL,
    memory_free_pct=50,
    swap_used_mb=1024.0,
    load_1m=2.0,
    cpu_count=12,
    booted_simulators=1,
    disk_free_gib=120.0,
):
    return {
        'timestamp': timestamp,
        'vm_pressure_level': vm_pressure_level,
        'memory_free_pct': memory_free_pct,
        'swap_used_mb': swap_used_mb,
        'load_1m': load_1m,
        'cpu_count': cpu_count,
        'booted_simulators': booted_simulators,
        'disk_free_gib': disk_free_gib,
    }


class SchedulerTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name).resolve()
        self.registry = self.base / 'pr-runs'
        self.registry.mkdir(parents=True)

    def test_normal_allows_two_full_builds_and_low_allows_third_device_after_warmup(self):
        now = 2000.0
        low_pressure = sched.classify_pressure(make_signals(timestamp=now))
        self.assertEqual(low_pressure.pressure_tier, 'low')
        self.assertTrue(low_pressure.signals_complete)

        # Two full builds just started (not warmed up yet) -> third device automation blocked.
        fresh_leases = [
            {'lease_id': 'a', 'step_kind': 'native_full_build', 'started_at': now - 2.0},
            {'lease_id': 'b', 'step_kind': 'native_full_build', 'started_at': now - 1.0},
        ]
        queue = [{'ticket_id': 'c', 'step_kind': 'device_automation', 'enqueued_at': now}]
        allowed, reason, cap = sched.evaluate_admission(
            'device_automation', fresh_leases, queue, 'c', low_pressure,
            low_pressure_streak=0, warmup_seconds=8.0,
        )
        self.assertFalse(allowed)
        self.assertEqual(cap, 2)
        self.assertIn('连续低负荷采样', reason)

        # Two full builds warmed up, streak=1 -> still wait for 2nd consecutive sample.
        warmed_leases = [
            {'lease_id': 'a', 'step_kind': 'native_full_build', 'started_at': now - 15.0},
            {'lease_id': 'b', 'step_kind': 'native_full_build', 'started_at': now - 12.0},
        ]
        allowed, _, cap = sched.evaluate_admission(
            'device_automation', warmed_leases, queue, 'c', low_pressure,
            low_pressure_streak=1, warmup_seconds=8.0,
        )
        self.assertFalse(allowed)
        self.assertEqual(cap, 2)

        # Warmed up + 2 consecutive low samples -> 3rd device_automation admitted!
        allowed, _, cap = sched.evaluate_admission(
            'device_automation', warmed_leases, queue, 'c', low_pressure,
            low_pressure_streak=2, warmup_seconds=8.0,
        )
        self.assertTrue(allowed)
        self.assertEqual(cap, 3)

        # Even at low pressure with streak=2, a 3rd native_full_build is STILL capped at 2!
        full_queue = [{'ticket_id': 'd', 'step_kind': 'native_full_build', 'enqueued_at': now}]
        allowed, reason, cap = sched.evaluate_admission(
            'native_full_build', warmed_leases, full_queue, 'd', low_pressure,
            low_pressure_streak=2, warmup_seconds=8.0,
        )
        self.assertFalse(allowed)
        self.assertIn('原生完整编译已达上限', reason)

        # Shorter eligible step bypasses a blocked native_full_build ahead in the queue.
        mixed_queue = [
            {'ticket_id': 'd', 'step_kind': 'native_full_build', 'enqueued_at': now - 5.0},
            {'ticket_id': 'c', 'step_kind': 'device_automation', 'enqueued_at': now},
        ]
        allowed, _, _ = sched.evaluate_admission(
            'device_automation', warmed_leases, mixed_queue, 'c', low_pressure,
            low_pressure_streak=2, warmup_seconds=8.0,
        )
        self.assertTrue(allowed)

    def test_missing_signals_never_auto_scale_to_three(self):
        now = 3000.0
        partial = sched.classify_pressure(make_signals(timestamp=now, memory_free_pct=None))
        self.assertFalse(partial.signals_complete)
        self.assertEqual(partial.pressure_tier, 'normal')
        warmed = [
            {'lease_id': 'a', 'step_kind': 'native_full_build', 'started_at': now - 20.0},
            {'lease_id': 'b', 'step_kind': 'incremental_build', 'started_at': now - 20.0},
        ]
        queue = [{'ticket_id': 'c', 'step_kind': 'device_automation', 'enqueued_at': now}]
        allowed, _, cap = sched.evaluate_admission(
            'device_automation', warmed, queue, 'c', partial, low_pressure_streak=5,
        )
        self.assertFalse(allowed)
        self.assertEqual(cap, 2)

    def test_elevated_critical_and_disk_thresholds(self):
        now = 4000.0
        elevated = sched.classify_pressure(make_signals(timestamp=now, vm_pressure_level=sched.VM_PRESSURE_WARN))
        self.assertEqual(elevated.pressure_tier, 'elevated')
        low = sched.classify_pressure(make_signals(timestamp=now))
        self.assertLess(elevated.recommended_parallelism, low.recommended_parallelism)

        # Elevated reduces cap to 1.
        one_active = [{'lease_id': 'a', 'step_kind': 'incremental_build', 'started_at': now - 5.0}]
        queue = [{'ticket_id': 'b', 'step_kind': 'device_automation', 'enqueued_at': now}]
        allowed, _, cap = sched.evaluate_admission('device_automation', one_active, queue, 'b', elevated)
        self.assertFalse(allowed)
        self.assertEqual(cap, 1)

        # Critical blocks all new steps without touching existing ones.
        critical = sched.classify_pressure(make_signals(timestamp=now, vm_pressure_level=sched.VM_PRESSURE_CRITICAL))
        self.assertEqual(critical.pressure_tier, 'critical')
        allowed, _, cap = sched.evaluate_admission('device_automation', [], queue, 'b', critical)
        self.assertFalse(allowed)
        self.assertEqual(cap, 0)

        # Disk < 30 GiB warns but allows builds; < 20 GiB blocks builds but still allows non-build checks.
        warn_disk = sched.classify_pressure(make_signals(timestamp=now, disk_free_gib=25.0))
        self.assertTrue(warn_disk.disk_warning)
        self.assertFalse(warn_disk.disk_blocked)
        allowed, _, _ = sched.evaluate_admission('native_full_build', [], queue, 'b', warn_disk)
        self.assertTrue(allowed)

        low_disk = sched.classify_pressure(make_signals(timestamp=now, disk_free_gib=18.5))
        self.assertTrue(low_disk.disk_blocked)
        allowed_build, reason, _ = sched.evaluate_admission('native_full_build', [], queue, 'b', low_disk)
        self.assertFalse(allowed_build)
        self.assertIn('磁盘剩余', reason)
        allowed_dev, _, _ = sched.evaluate_admission('device_automation', [], queue, 'b', low_disk)
        self.assertTrue(allowed_dev)

    def test_crashed_lease_checks_children_before_reclaiming(self):
        root = sched.scheduler_root(self.registry)
        leases = root / 'leases'
        leases.mkdir(parents=True, exist_ok=True)
        lease_file = leases / 'stale-1.json'
        lock_file = leases / 'stale-1.lock'
        lock_file.write_text('')
        lease_file.write_text(json.dumps({
            'lease_id': 'stale-1',
            'pid': 999999,
            'pgid': 999999,
            'process_start': 'Sun Dec 20 22:00:00 2026',
            'step_kind': 'native_full_build',
            'round_id': 'r1',
            'started_at': 100.0,
        }))

        # Child process still alive -> MUST NOT preempt or delete lease!
        with patch.object(sched, '_process_start', return_value=None), \
                patch.object(sched, '_child_pids', return_value=[888888]), \
                patch.object(sched, '_process_group_alive', return_value=[]):
            active, orphans = sched.inspect_leases(root, clean_stale=True)
            self.assertEqual(len(active), 1)
            self.assertEqual(len(orphans), 1)
            self.assertTrue(lease_file.exists())

        # Once children exit -> stale lease is safely cleaned!
        with patch.object(sched, '_process_start', return_value=None), \
                patch.object(sched, '_child_pids', return_value=[]), \
                patch.object(sched, '_process_group_alive', return_value=[]):
            active, orphans = sched.inspect_leases(root, clean_stale=True)
            self.assertEqual(active, [])
            self.assertEqual(orphans, [])
            self.assertFalse(lease_file.exists())

    def test_acquire_step_lease_waits_for_pressure_recovery_and_records_metrics(self):
        # First sample critical, second sample normal -> auto-resumes!
        samples = iter([
            make_signals(timestamp=5000.0, vm_pressure_level=sched.VM_PRESSURE_CRITICAL),
            make_signals(timestamp=5002.0, vm_pressure_level=sched.VM_PRESSURE_NORMAL),
        ])
        mono = iter([0.0, 0.5, 2.0, 2.0, 3.5])
        with sched.acquire_step_lease(
            self.registry, 'incremental_build',
            round_id='bug-a', run_id='run-1', label='test-build',
            timeout=10.0, poll_interval=0.01,
            sampler=lambda _p: next(samples),
            clock=lambda: next(mono),
            sleeper=lambda _s: None,
        ) as lease:
            self.assertEqual(lease.step_kind, 'incremental_build')
            self.assertGreater(lease.wait_seconds, 0.0)
            self.assertEqual(lease.pressure.pressure_tier, 'low')
            status = sched.scheduler_status(self.registry, sampler=lambda _p: make_signals(timestamp=5003.0))
            self.assertEqual(len(status['active_leases']), 1)

        # Lease released on exit and metrics written.
        status_after = sched.scheduler_status(self.registry, sampler=lambda _p: make_signals(timestamp=5004.0))
        self.assertEqual(status_after['active_leases'], [])
        metrics = sched.summarize_metrics(self.registry)
        self.assertEqual(metrics['count'], 1)
        self.assertEqual(metrics['by_action']['incremental_build']['count'], 1)

    def test_two_parallel_full_builds_block_third_until_timeout_or_release(self):
        # Hold 2 real flock leases in threads, verify a 3rd native_full_build times out with clear blocker.
        barrier = threading.Barrier(3)
        release_event = threading.Event()
        errors = []

        def hold(name):
            try:
                with sched.acquire_step_lease(
                    self.registry, 'native_full_build',
                    round_id=name, run_id=name,
                    poll_interval=0.02,
                    sampler=lambda _p: make_signals(timestamp=time.time()),
                ):
                    barrier.wait(timeout=5.0)
                    release_event.wait(timeout=5.0)
            except BaseException as exc:
                errors.append(exc)

        t1 = threading.Thread(target=hold, args=('bug-1',))
        t2 = threading.Thread(target=hold, args=('bug-2',))
        t1.start()
        t2.start()
        try:
            barrier.wait(timeout=5.0)
            with self.assertRaisesRegex(TimeoutError, '原生完整编译已达上限'):
                with sched.acquire_step_lease(
                    self.registry, 'native_full_build',
                    round_id='bug-3', run_id='bug-3',
                    timeout=0.08, poll_interval=0.02,
                    sampler=lambda _p: make_signals(timestamp=time.time()),
                ):
                    pass
        finally:
            release_event.set()
            t1.join(timeout=5.0)
            t2.join(timeout=5.0)
        self.assertEqual(errors, [])


if __name__ == '__main__':
    unittest.main()
