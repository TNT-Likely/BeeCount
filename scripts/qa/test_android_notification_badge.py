"""Android host guards: never contact a real device or emulator."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import MagicMock, Mock, patch

import android_notification_badge as badge
import qa_delivery_checks


class AndroidBadgeGuards(unittest.TestCase):
    def test_absent_app_is_confirmed_without_attempting_a_backup(self):
        manifest = dict(serial='emulator-5554')
        with patch.object(badge, 'device'), patch.object(badge.qa, 'command', return_value=''), \
                patch.object(badge.qa, 'write_json'), patch.object(badge, 'adb') as adb:
            badge.backup(Path('/unused-owned-run'), manifest)
            adb.assert_not_called()
            self.assertTrue(manifest['first_install_absence_confirmed'])

    def test_existing_and_physical_devices_rejected_before_any_command(self):
        for serial, protected in [('emulator-5554', ['emulator-5554']), ('phone-serial', [])]:
            with self.subTest(serial=serial), patch.object(badge.qa, 'command') as command:
                with self.assertRaises(ValueError):
                    badge.device(dict(serial=serial, protected_serials=protected))
                command.assert_not_called()

    def test_reused_emulator_port_with_different_avd_is_rejected(self):
        with patch.object(badge.qa, 'command', return_value='Someone-elses-AVD\nOK'):
            with self.assertRaises(ValueError):
                badge.device(dict(serial='emulator-5554', protected_serials=[], avd_name='Owned-QA'))

    def test_protected_avd_name_is_rejected_before_any_command(self):
        manifest = dict(serial='emulator-5554', protected_serials=[], avd_name='Protected', protected_avds=['Protected'])
        with patch.object(badge.qa, 'command') as command:
            with self.assertRaisesRegex(ValueError, 'protected Android AVD'):
                badge.device(manifest)
            command.assert_not_called()

    def test_production_apk_is_rejected_before_installation(self):
        with patch.object(badge.qa, 'command', return_value="package: name='com.tntlikely.beecount'"):
            with self.assertRaises(ValueError):
                badge.verify(Path('/unused-owned-run'), {})

    def test_wrong_owner_or_linked_source_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            manifest = dict(root=str(root), run_id='owned', android_app_id=badge.APP_ID)
            (root / 'manifest.json').write_text(json.dumps(manifest))
            (root / '.qa-owner').write_text('other')
            with self.assertRaises(ValueError):
                badge.load(root)
            (root / '.qa-owner').write_text('owned')
            (root / 'app-source').symlink_to('/tmp')
            with self.assertRaises(ValueError):
                badge.load(root)


class AndroidFoldableGuards(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.apk = self.root / badge.APP_APK
        self.apk.parent.mkdir(parents=True)
        self.apk.write_bytes(b'APK fixture')
        (self.root / 'raw-logs').mkdir()
        self.manifest = dict(avd_profile=badge.FOLDABLE_PROFILE, run_id='owned', serial='emulator-5554')

    def test_preparation_uses_foldable_profile_and_private_avd_registry(self):
        run_root = self.root / 'new-run'
        run_root.mkdir(mode=0o700)
        registry_repo = self.root / 'repo'
        readings = ['List of devices attached\nemulator-5554 device', 'Existing-device', 'process-start']
        with patch.object(badge.qa, 'command', side_effect=readings), \
                patch.object(badge.qa, 'read_skill_identity', return_value=(None, {})), \
                patch.object(badge.qa, 'snapshot', return_value=run_root / 'app-source'), \
                patch.object(badge.socket, 'socket', return_value=MagicMock()), \
                patch.object(badge.subprocess, 'run') as create, patch.object(badge.subprocess, 'Popen') as boot:
            boot.return_value.pid = 42
            badge.prepare_avd(run_root, profile=badge.FOLDABLE_PROFILE, registry_repo=registry_repo)
        command = create.call_args.args[0]
        self.assertEqual(command[command.index('-d') + 1], '7.6in Foldable')
        self.assertEqual(command[command.index('-p') + 1], str(run_root / 'device.avd'))
        self.assertEqual(command[command.index('-k') + 1], badge.SYSTEM_IMAGE)
        self.assertEqual(boot.call_args.kwargs['env']['ANDROID_AVD_HOME'], str(run_root / 'avd-registry'))
        manifest = json.loads((run_root / 'manifest.json').read_text())
        self.assertEqual(manifest['avd_profile'], badge.FOLDABLE_PROFILE)
        self.assertEqual(manifest['registry_repo'], str(registry_repo))
        self.assertEqual(manifest['protected_avds'], ['Existing-device'])
        self.assertNotIn(manifest['serial'], manifest['protected_serials'])

    def test_prepare_forwards_explicit_registry_repository(self):
        run_root = self.root / 'owned'
        run_root.mkdir(mode=0o700)
        registry_repo = self.root / 'repo'
        registry = registry_repo / 'registry'
        args = argparse.Namespace(registry_repo=str(registry_repo), device_profile=badge.FOLDABLE_PROFILE)
        with patch.object(badge.tempfile, 'mkdtemp', return_value=str(run_root)), \
                patch.object(badge, 'register_prepared_run', return_value=(registry, 'fold-round')), \
                patch.object(badge, 'prepare_avd') as prepare_avd:
            badge.prepare_new(args, app_repo=self.root)
        prepare_avd.assert_called_once_with(
            run_root, app_repo=self.root, directory=registry, round_id='fold-round',
            reason=None, profile=badge.FOLDABLE_PROFILE, registry_repo=registry_repo,
        )

    def test_prepare_does_not_replace_stopped_or_unready_matching_avd(self):
        registry = self.root / 'records'
        registry.mkdir()
        item = dict(root=str(self.root), android_app_id=badge.APP_ID)
        (registry / 'fold-round.json').write_text(json.dumps({'id': 'fold-round', 'runs': [item], 'pr_urls': []}))
        self.manifest.update(
            root=str(self.root), android_app_id=badge.APP_ID, avd_name='Owned-AVD', protected_serials=[],
        )
        (self.root / '.qa-owner').write_text(self.manifest['run_id'])
        args = argparse.Namespace(round='fold-round', app_repo=str(self.root), device_profile=badge.FOLDABLE_PROFILE)
        cases = [
            (subprocess.CalledProcessError(1, 'adb'), False, 'stopped or unready'),
            (None, False, 'did not report its name'),
            (None, True, 'open the App with device controls'),
        ]
        for error, handoff, message in cases:
            self.manifest['review_pending'] = handoff
            (self.root / 'manifest.json').write_text(json.dumps(self.manifest))
            with self.subTest(message=message), \
                    patch.object(badge, '_resolve_registry', return_value=registry), \
                    patch.object(badge.qa, '_advisory_skill_check'), \
                    patch.object(badge.qa, '_maybe_trigger_overdue_reconcile'), \
                    patch.object(badge.qa, 'command', side_effect=error, return_value='') as adb, \
                    patch.object(badge, 'prepare_new') as prepare_new:
                with self.assertRaisesRegex(ValueError, message):
                    badge.prepare(args)
                prepare_new.assert_not_called()
                if handoff:
                    adb.assert_not_called()

    def test_build_skips_badge_instrumentation_and_invalidates_previous_digest(self):
        self.manifest['apk_sha256'] = 'old-apk'

        def snapshot(root, manifest, **kwargs):
            self.assertNotIn('apk_sha256', manifest)
            return self.root / 'app-source'

        with patch.object(badge.qa, 'snapshot', side_effect=snapshot), \
                patch.object(badge.subprocess, 'run') as run, patch.object(badge, 'verify') as verify:
            badge.build(self.root, self.manifest, 'flutter')
        programs = [call.args[0][:3] for call in run.call_args_list]
        self.assertEqual(programs, [['flutter', 'pub', 'get'], ['flutter', 'build', 'apk']])
        verify.assert_called_once_with(self.root, self.manifest, directory=None, round_id=None)

    def test_verification_checks_only_normal_apk_and_its_real_identity(self):
        commands = [
            f"package: name='{badge.APP_ID}'",
            f'A: android:authorities="{badge.APP_ID}.fileprovider"',
            'Signer #1 certificate SHA-256 digest: ABC',
        ]
        with patch.object(badge.qa, 'command', side_effect=commands) as command, \
                patch.object(badge, '_persist'):
            apk, test = badge.verify(self.root, self.manifest)
        self.assertEqual(apk, self.apk)
        self.assertIsNone(test)
        self.assertEqual(command.call_count, 3)
        self.assertEqual(self.manifest['apk_sha256'], badge.digest(self.apk))
        self.assertNotIn('test_apk_sha256', self.manifest)

    def test_install_refuses_changed_or_unverified_apk_and_handoff(self):
        with patch.object(badge, 'backup') as backup, patch.object(badge, 'adb') as adb:
            for bad in (None, 'wrong-digest'):
                with self.subTest(digest=bad), self.assertRaisesRegex(ValueError, 'unchanged APK'):
                    self.manifest['apk_sha256'] = bad
                    badge.install_foldable(self.root, self.manifest)
            self.manifest['review_pending'] = True
            self.manifest['apk_sha256'] = badge.digest(self.apk)
            with self.assertRaisesRegex(ValueError, 'handed off'):
                badge.install_foldable(self.root, self.manifest)
        backup.assert_not_called()
        adb.assert_not_called()

    def test_install_only_backs_up_and_installs_verified_normal_app(self):
        self.manifest['apk_sha256'] = badge.digest(self.apk)
        operations = Mock()
        with patch.object(badge, 'backup', operations.backup), patch.object(badge, 'adb', operations.adb), \
                patch.object(badge, '_persist'):
            badge.install_foldable(self.root, self.manifest)
        self.assertEqual([call[0] for call in operations.mock_calls], ['backup', 'adb'])
        operations.adb.assert_called_once_with(
            self.manifest, 'install', '-r', str(self.apk), capture_output=True,
        )
        self.assertFalse(self.manifest['normal_entry_running'])

    def test_foldable_rejects_badge_device_driving_and_marks_verified_handoff(self):
        with patch.object(badge, 'device') as device:
            for old_action in (badge.run, badge.review):
                with self.assertRaisesRegex(ValueError, 'device controls'):
                    old_action(self.root, self.manifest)
            device.assert_not_called()
        with patch.object(qa_delivery_checks, 'check_app') as check, patch.object(badge, '_persist'):
            badge.check_installed_foldable(self.root, self.manifest, handoff=True)
        check.assert_called_once_with(self.manifest)
        self.assertTrue(self.manifest['normal_entry_running'])
        self.assertTrue(self.manifest['review_pending'])


if __name__ == '__main__':
    unittest.main()
