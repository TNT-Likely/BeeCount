"""Host guard tests; never access a simulator or a Cloud database."""
import argparse
from contextlib import closing
import io
import json
import plistlib
import sqlite3
import subprocess
import sys
from pathlib import Path
import tempfile
import unittest
from unittest.mock import MagicMock, patch

import isolated_app_cloud as qa


class IsolationTests(unittest.TestCase):
    def test_native_smoke_cannot_use_a_production_identity(self):
        with tempfile.TemporaryDirectory() as directory:
            native = Path(directory)
            runner = native / 'build/Build/Products/Debug-iphonesimulator/QASmoke-Runner.app'
            runner.mkdir(parents=True)
            (runner / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier': qa.APP_ID}))
            with self.assertRaises(ValueError):
                qa.verify_smoke_bundles(native)

    def test_path_escape_and_symlink_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            self.assertEqual(qa.inside(root, root / 'new.db'), (root / 'new.db').resolve())
            with self.assertRaises(ValueError):
                qa.inside(root, root / '../live.db')
            (root / 'link').symlink_to('/tmp')
            with self.assertRaises(ValueError):
                qa.inside(root, root / 'link')

    def test_protected_device_is_rejected_before_any_command(self):
        with patch.object(qa, 'command') as command:
            with self.assertRaises(ValueError):
                qa.device(dict(udid='existing', protected_udids=['existing']))
            command.assert_not_called()

    def test_linked_parent_is_rejected_even_inside_run(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            (root / 'owned').mkdir()
            (root / 'alias').symlink_to(root / 'owned', target_is_directory=True)
            with self.assertRaises(ValueError):
                qa.inside(root, root / 'alias/new.db')

    def test_renamed_or_missing_device_is_rejected(self):
        manifest = dict(udid='qa-only', protected_udids=['existing'], device_name='BeeCount-QA-run')
        with patch.object(qa, 'command', return_value=json.dumps({'devices': {'ios': [
            {'udid': 'qa-only', 'name': 'someone-elses-device'}
        ]}})):
            with self.assertRaises(ValueError):
                qa.device(manifest)

    def test_run_ownership_and_production_bundle_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / '.qa-owner').write_text('other-run')
            qa.write_json(root / 'manifest.json', dict(root=str(root), run_id='my-run', app_id=qa.APP_ID))
            with self.assertRaises(ValueError):
                qa.load_run(root)
            (root / '.qa-owner').write_text('my-run')
            qa.write_json(root / 'manifest.json', dict(root=str(root), run_id='my-run',
                                                     app_id='com.tntlikely.beecount'))
            with self.assertRaises(ValueError):
                qa.load_run(root)

    def test_production_artifact_is_rejected_before_codesign(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            app = root / 'app-source/build/ios/iphonesimulator/Runner.app'
            app.mkdir(parents=True)
            (app / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier': 'com.tntlikely.beecount'}))
            with patch.object(qa.subprocess, 'run') as run:
                with self.assertRaises(ValueError):
                    qa.verify_artifact(root, {})
                run.assert_not_called()

    def test_production_container_entitlements_are_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            app = root / 'app-source/build/ios/iphonesimulator/Runner.app'
            app.mkdir(parents=True)
            (app / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier': qa.APP_ID}))
            for entitlements in [
                {'com.apple.security.application-groups': ['group.com.tntlikely.beecount']},
                {'com.apple.security.application-groups': [qa.GROUP_ID],
                 'com.apple.developer.icloud-container-identifiers': ['iCloud.com.tntlikely.beecount']},
            ]:
                signed = subprocess.CompletedProcess([], 0, stdout=plistlib.dumps(entitlements))
                with patch.object(qa.subprocess, 'run', return_value=signed):
                    with self.assertRaises(ValueError):
                        qa.verify_artifact(root, {})

    def test_app_only_prepare_records_scenario_and_preserves_plain_app_only(self):
        self.assertEqual(
            qa.SCENARIOS['asset-composition-donut'],
            'integration_test/asset_composition_donut_live_test.dart',
        )
        with tempfile.TemporaryDirectory() as directory:
            base = Path(directory).resolve()
            fake_skill = base / 'skill'
            fake_skill.mkdir()
            skill_identity = {
                'skill_sha': 'a' * 40,
                'skill_source_hash': 'b' * 64,
                'skill_version': '1.0.0',
            }

            def fake_cmd(cmd, **kwargs):
                if cmd[:3] == ['xcrun', 'simctl', 'list']:
                    return json.dumps({'devices': {'ios': [{'udid': 'PROTECTED-SIM'}]}})
                if cmd[:2] == ['git', '-C']:
                    return 'c' * 40
                if '--version' in cmd and '--machine' in cmd:
                    return json.dumps({'frameworkVersion': '3.29.0'})
                if cmd[:1] == ['xcodebuild']:
                    return 'Xcode 16.3'
                raise AssertionError(f'Unexpected command: {cmd}')

            for scenario in ('asset-composition-donut', None):
                run_dir = base / f'beecount-qa-{scenario or "plain"}'
                run_dir.mkdir(mode=0o700)
                args = argparse.Namespace(
                    app_only=True,
                    scenario=scenario,
                    runtime='com.apple.CoreSimulator.SimRuntime.iOS-26-5',
                    round='donut-round',
                    app_repo=str(base),
                    registry_repo=None,
                    reason=None,
                    new_run=False,
                    skill_dir=None,
                    skill_repo=None,
                    flutter='flutter',
                )
                with patch.object(qa.tempfile, 'mkdtemp', return_value=str(run_dir)), \
                        patch.object(qa, 'read_skill_identity', return_value=(fake_skill, skill_identity)), \
                        patch.object(qa, 'register_prepared_run', return_value=(None, 'donut-round')), \
                        patch.object(qa, 'command', side_effect=fake_cmd), \
                        patch.object(qa, 'create_simulator') as create_sim, \
                        patch.object(qa, 'record_metric'):
                    result_root = qa.prepare_new(args, app_repo=base)
                    create_sim.assert_called_once()
                    manifest = json.loads((result_root / 'manifest.json').read_text())
                    self.assertEqual(manifest['mode'], 'app-only')
                    if scenario is not None:
                        self.assertEqual(manifest['scenario'], scenario)
                    else:
                        self.assertNotIn('scenario', manifest)

    def test_app_only_scenario_build_uses_target_without_defines_json(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            (root / 'raw-logs').mkdir()
            source = root / 'app-source'
            (source / 'build/ios/iphonesimulator/Runner.app/PlugIns').mkdir(parents=True)
            (source / 'pubspec.lock').write_text('lock-content')
            (source / 'ios/Runner').mkdir(parents=True)
            (source / 'ios/Runner/Runner.entitlements').write_text('<plist/>')

            # Scenario app-only build: passes --target and QA_RUN_ID/QA_APP_ID, never defines.json
            manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'app_id': qa.APP_ID,
                'last_snapshot_incremental': False,
            }
            captured_cmds = []

            def fake_run(cmd, **kwargs):
                captured_cmds.append(list(cmd))
                return subprocess.CompletedProcess(cmd, 0)

            with patch.object(qa, 'snapshot', return_value=source), \
                    patch.object(qa, '_register_xcode_derived_data'), \
                    patch.object(qa, 'verify_artifact'), \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa.subprocess, 'run', side_effect=fake_run):
                qa.build(root, manifest, 'flutter')

            flutter_build = next(c for c in captured_cmds if c[:3] == ['flutter', 'build', 'ios'])
            self.assertIn('--target', flutter_build)
            target_idx = flutter_build.index('--target')
            self.assertEqual(
                flutter_build[target_idx + 1],
                'integration_test/asset_composition_donut_live_test.dart',
            )
            self.assertIn('--dart-define=QA_RUN_ID=beecount-qa-donut', flutter_build)
            self.assertIn(f'--dart-define=QA_APP_ID={qa.APP_ID}', flutter_build)
            self.assertFalse(any('--dart-define-from-file' in a or 'defines.json' in a for a in flutter_build))

            # Plain app-only build (no scenario): preserves existing behavior (no --target, no defines.json)
            captured_cmds.clear()
            plain_manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-plain',
                'mode': 'app-only',
                'app_id': qa.APP_ID,
                'last_snapshot_incremental': False,
            }
            with patch.object(qa, 'snapshot', return_value=source), \
                    patch.object(qa, '_register_xcode_derived_data'), \
                    patch.object(qa, 'verify_artifact'), \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa.subprocess, 'run', side_effect=fake_run):
                qa.build(root, plain_manifest, 'flutter')

            plain_build = next(c for c in captured_cmds if c[:3] == ['flutter', 'build', 'ios'])
            self.assertNotIn('--target', plain_build)
            self.assertFalse(any('--dart-define-from-file' in a or 'defines.json' in a for a in plain_build))

    def test_app_only_run_skips_cloud_projection_and_writes_environment(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            (root / 'raw-logs').mkdir()
            (root / 'evidence').mkdir()
            (root / 'app-source').mkdir()
            fake_app = root / 'app-source/build/ios/iphonesimulator/Runner.app'
            fake_app.mkdir(parents=True)
            manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'app_id': qa.APP_ID,
                'app_sha': 'a' * 40,
                'runtime': 'com.apple.CoreSimulator.SimRuntime.iOS-26-5',
                'udid': 'QA-UDID-1',
                'source_hash': '1' * 64,
                'artifact_hash': '2' * 64,
                'verified_bundles': [qa.APP_ID, qa.APP_ID + '.BeeCountWidgetExtension'],
                'tool_versions': {'flutter': '3.29.0', 'xcode': 'Xcode 16.3', 'host_python': '3.13.0'},
                'skill_sha': '3' * 40,
                'resolved_lock_sha256': '4' * 64,
                'skill_source_hash': '5' * 64,
                'skill_version': '2.0.0',
            }
            drive_calls = []

            def fake_run(cmd, **kwargs):
                if cmd[:2] == ['flutter', 'drive']:
                    drive_calls.append((list(cmd), dict(kwargs.get('env') or {})))
                return subprocess.CompletedProcess(cmd, 0)

            perm_proc = MagicMock()
            perm_proc.wait.return_value = 0
            perm_log = io.StringIO()

            with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                    patch.object(qa, 'verify_artifact', return_value=fake_app), \
                    patch.object(qa, 'backup_app'), \
                    patch.object(qa, 'integration_permissions', return_value=(perm_proc, perm_log)), \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa.subprocess, 'run', side_effect=fake_run):
                qa.run(root, manifest, 'flutter')

            self.assertEqual(len(drive_calls), 1)
            drive_cmd, drive_env = drive_calls[0]
            self.assertEqual(drive_env['QA_EVIDENCE_DIR'], str(root / 'evidence'))
            self.assertIn('integration_test/asset_composition_donut_live_test.dart', drive_cmd)
            self.assertFalse((root / 'evidence/cloud-projection.json').exists())

            env_json = json.loads((root / 'evidence/environment.json').read_text())
            self.assertEqual(env_json['mode'], 'app-only')
            self.assertEqual(env_json['scenario'], 'asset-composition-donut')
            self.assertEqual(env_json['app_id'], qa.APP_ID)
            self.assertEqual(env_json['app_sha'], 'a' * 40)
            self.assertIsNone(env_json['cloud_sha'])
            self.assertIsNone(env_json['cloud_origin'])
            self.assertEqual(env_json['drive_exit_code'], 0)
            self.assertEqual(env_json['skill_version'], '2.0.0')

    def test_app_only_restart_check_verifies_local_accounts_without_cloud(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            (root / 'raw-logs').mkdir()
            (root / 'evidence').mkdir()
            source = root / 'app-source'
            app = source / 'build/ios/iphonesimulator/Runner.app'
            (app / 'PlugIns').mkdir(parents=True)
            (app / 'Runner').write_bytes(b'normal-runner')
            (source / 'pubspec.lock').write_text('lock-content')
            (source / 'ios/Runner').mkdir(parents=True)
            (source / 'ios/Runner/Runner.entitlements').write_text('<plist/>')

            sim_data = root / 'sim-container'
            (sim_data / 'Documents').mkdir(parents=True)
            app_db = sim_data / 'Documents/beecount.sqlite'
            expected_accounts = [
                {
                    'sync_id': 'acc-vehicle',
                    'name': '代步小车',
                    'type': 'vehicle',
                    'currency': 'CNY',
                    'initial_balance': 135000.0,
                    'exclude_from_total': 0,
                },
                {
                    'sync_id': 'acc-deposit',
                    'name': '三年大额存单',
                    'type': 'deposit',
                    'currency': 'CNY',
                    'initial_balance': 100000.0,
                    'exclude_from_total': 1,
                },
            ]
            with closing(sqlite3.connect(app_db)) as conn:
                conn.execute('CREATE TABLE transactions (sync_id TEXT, note TEXT, amount REAL)')
                conn.execute(
                    'CREATE TABLE accounts (sync_id TEXT, name TEXT, type TEXT, '
                    'currency TEXT, initial_balance REAL, exclude_from_total INTEGER)'
                )
                for acc in expected_accounts:
                    conn.execute(
                        'INSERT INTO accounts VALUES (?, ?, ?, ?, ?, ?)',
                        (
                            acc['sync_id'], acc['name'], acc['type'],
                            acc['currency'], acc['initial_balance'], acc['exclude_from_total'],
                        ),
                    )
                conn.commit()

            qa.write_json(root / 'evidence/acceptance.json', {
                'run_id': 'beecount-qa-donut',
                'scenario': 'asset-composition-donut',
                'cases': [{'id': 'D01', 'status': 'PASS', 'detail': 'ok'}],
                'normal_ui_markers': ['QA 个人账本'],
                'final_accounts': expected_accounts,
            })
            qa.write_json(root / 'evidence/environment.json', {
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'cloud_sha': None,
                'cloud_origin': None,
            })

            manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'app_id': qa.APP_ID,
                'udid': 'QA-UDID-1',
            }

            def fake_cmd(cmd, **kwargs):
                if cmd[:3] == ['xcrun', 'simctl', 'launch']:
                    return f'{qa.APP_ID}: 42424'
                if cmd[:1] == ['ps']:
                    return '/path/to/Runner.app/Runner'
                if cmd[:3] == ['xcrun', 'simctl', 'get_app_container']:
                    return str(sim_data)
                raise AssertionError(f'Unexpected command: {cmd}')

            def fake_normal_ui(r, m, **kwargs):
                m['native_smoke_exit_code'] = 0

            normal_rec = {
                'runner_sha256': '9' * 64,
                'payload_relpath': 'Frameworks/App.framework/flutter_assets/kernel_blob.bin',
                'payload_sha256': '8' * 64,
            }

            with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                    patch.object(qa, '_register_xcode_derived_data'), \
                    patch.object(qa, 'verify_artifact', return_value=app), \
                    patch.object(qa, 'build_normal_record', return_value=normal_rec), \
                    patch.object(qa, 'backup_app'), \
                    patch.object(qa, 'normal_ui_check', side_effect=fake_normal_ui), \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa, 'command', side_effect=fake_cmd), \
                    patch.object(qa.time, 'sleep'), \
                    patch.object(qa.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0)):
                qa.restart_check(root, manifest, 'flutter')

            persisted = json.loads((root / 'evidence/restart-persistence.json').read_text())
            self.assertEqual(len(persisted['accounts']), 2)
            acceptance = json.loads((root / 'evidence/acceptance.json').read_text())
            self.assertEqual(acceptance['cases'][-1]['id'], 'normal-restart')
            self.assertEqual(acceptance['cases'][-1]['status'], 'PASS')
            env_after = json.loads((root / 'evidence/environment.json').read_text())
            self.assertTrue(env_after['normal_ui_passed'])
            self.assertTrue(env_after['normal_launch_alive'])

            # Corrupted persisted account field must fail restart_check
            with closing(sqlite3.connect(app_db)) as conn:
                conn.execute("UPDATE accounts SET exclude_from_total = 0 WHERE sync_id = 'acc-deposit'")
                conn.commit()
            with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                    patch.object(qa, '_register_xcode_derived_data'), \
                    patch.object(qa, 'verify_artifact', return_value=app), \
                    patch.object(qa, 'build_normal_record', return_value=normal_rec), \
                    patch.object(qa, 'backup_app'), \
                    patch.object(qa, 'normal_ui_check', side_effect=fake_normal_ui), \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa, 'command', side_effect=fake_cmd), \
                    patch.object(qa.time, 'sleep'), \
                    patch.object(qa.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0)):
                with self.assertRaises(ValueError):
                    qa.restart_check(root, manifest, 'flutter')

    def test_app_only_review_and_stop_never_touch_cloud(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'app_id': qa.APP_ID,
                'udid': 'QA-UDID-1',
                'device_name': 'BeeCount-QA-donut',
                'normal_artifact_hash': '9' * 64,
                'cloud_pid': 999999,
            }

            def fake_cmd(cmd, **kwargs):
                if cmd[:3] == ['xcrun', 'simctl', 'get_app_container']:
                    return str(root / 'installed/Runner.app')
                if cmd[:3] == ['xcrun', 'simctl', 'launch']:
                    return f'{qa.APP_ID}: 51515'
                if cmd[:1] == ['ps']:
                    return '/path/to/Runner.app/Runner'
                raise AssertionError(f'Unexpected command: {cmd}')

            with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                    patch.object(qa, '_verify_installed_ios_normal_bundle') as verify_bundle, \
                    patch.object(qa, 'review_web') as review_web, \
                    patch.object(qa, 'cloud_identity') as cloud_id, \
                    patch.object(qa, '_persist_manifest'), \
                    patch.object(qa, 'command', side_effect=fake_cmd), \
                    patch.object(qa.time, 'sleep'), \
                    patch.object(qa.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0)) as sub_run:
                qa.review(root, manifest)
                verify_bundle.assert_called_once()
                review_web.assert_not_called()
                cloud_id.assert_not_called()
                self.assertTrue(manifest['review_pending'])
                self.assertFalse(manifest['stopped'])
                self.assertEqual(manifest['normal_launch_pid'], 51515)
                self.assertTrue(any(c.args[0][:3] == ['open', '-a', 'Simulator'] for c in sub_run.call_args_list))

            with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                    patch.object(qa.os, 'kill') as kill, \
                    patch.object(qa.subprocess, 'run', return_value=subprocess.CompletedProcess([], 0)) as sub_run:
                qa.stop(root, manifest)
                kill.assert_not_called()
                self.assertTrue(manifest['stopped'])
                self.assertFalse(manifest['review_pending'])
                self.assertTrue(any(c.args[0][:3] == ['xcrun', 'simctl', 'shutdown'] for c in sub_run.call_args_list))

    def test_main_dispatches_app_only_scenario_to_run_restart_review_and_plain_to_open_app_only(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            (root / '.qa-owner').write_text('beecount-qa-donut')
            scenario_manifest = {
                'root': str(root),
                'run_id': 'beecount-qa-donut',
                'mode': 'app-only',
                'scenario': 'asset-composition-donut',
                'app_id': qa.APP_ID,
                'udid': 'QA-UDID-1',
            }
            qa.write_json(root / 'manifest.json', scenario_manifest)

            for action, target_fn in (('run', 'run'), ('restart-check', 'restart_check'), ('review', 'review')):
                with patch.object(sys, 'argv', ['isolated_app_cloud.py', action, '--run', str(root), '--flutter', 'flutter']), \
                        patch.object(qa, '_resolve_registry_dir', return_value=None), \
                        patch.object(qa, 'open_app_only') as open_app_only, \
                        patch.object(qa, target_fn) as dispatched:
                    qa.main()
                    dispatched.assert_called_once()
                    open_app_only.assert_not_called()

            # Plain app-only without scenario keeps routing to open_app_only
            plain_manifest = dict(scenario_manifest)
            plain_manifest.pop('scenario')
            qa.write_json(root / 'manifest.json', plain_manifest)
            with patch.object(sys, 'argv', ['isolated_app_cloud.py', 'run', '--run', str(root), '--flutter', 'flutter']), \
                    patch.object(qa, '_resolve_registry_dir', return_value=None), \
                    patch.object(qa, 'open_app_only') as open_app_only, \
                    patch.object(qa, 'run') as run_fn:
                qa.main()
                open_app_only.assert_called_once()
                run_fn.assert_not_called()

    def test_resolve_device_type_supports_iphone_ipad_and_duo_profiles(self):
        self.assertEqual(
            qa.resolve_device_type('iphone'),
            'com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro',
        )
        fake_types = json.dumps({
            'devicetypes': [
                {'identifier': 'com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro'},
                {'identifier': 'com.apple.CoreSimulator.SimDeviceType.iPhone-Duo'},
                {'identifier': 'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-11-inch-M5-16GB'},
                {'identifier': 'com.apple.CoreSimulator.SimDeviceType.iPad-Air-13-inch-M4'},
            ]
        })
        with patch.object(qa, 'command', return_value=fake_types):
            self.assertEqual(
                qa.resolve_device_type('ipad'),
                'com.apple.CoreSimulator.SimDeviceType.iPad-Pro-11-inch-M5-16GB',
            )
            self.assertEqual(
                qa.resolve_device_type('iphone-duo'),
                'com.apple.CoreSimulator.SimDeviceType.iPhone-Duo',
            )
        with self.assertRaises(ValueError):
            qa.resolve_device_type('unknown-profile')

    def test_resolve_qa_temp_dir_prefers_devssd_and_falls_back_offline(self):
        import qa_resources

        with tempfile.TemporaryDirectory() as directory:
            fake_ssd = Path(directory) / 'DevSSD'
            fake_ssd.mkdir()
            with patch.dict(qa.os.environ, {'BEECOUNT_QA_TMPDIR': ''}, clear=False):
                # Offline when anchor is absent
                self.assertIsNone(qa_resources.resolve_qa_temp_dir(devssd_root=fake_ssd))
                # Online when anchor exists -> temp/agent-workspaces
                (fake_ssd / '.devssd-anchor').write_text('ok')
                resolved = qa_resources.resolve_qa_temp_dir(devssd_root=fake_ssd)
                self.assertEqual(resolved, str((fake_ssd / 'temp/agent-workspaces').resolve()))
                self.assertTrue(Path(resolved).is_dir())
            custom = Path(directory) / 'custom-tmp'
            with patch.dict(qa.os.environ, {'BEECOUNT_QA_TMPDIR': str(custom)}, clear=False):
                self.assertEqual(
                    qa_resources.resolve_qa_temp_dir(devssd_root=fake_ssd),
                    str(custom.resolve()),
                )


if __name__ == '__main__':
    unittest.main()
