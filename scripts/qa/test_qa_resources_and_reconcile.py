"""Regression tests for in-place rebuild, DerivedData, build pruning, evidence archive, reconcile, launchd, and audit."""
import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

import android_notification_badge as android_qa
import isolated_app_cloud as qa
import pr_lifecycle as lifecycle
import qa_audit
import qa_cleanup
import qa_delivery_checks as checks
import qa_launchd
import qa_resources

APP_PR = 'https://github.com/TNT-Likely/BeeCount/pull/777'
CLOUD_PR = 'https://github.com/TNT-Likely/BeeCount-Cloud/pull/188'
APP_SHA = 'a' * 40
CLOUD_SHA_1 = 'c' * 40
CLOUD_SHA_2 = 'd' * 40


def make_fake_git_repo(path: Path) -> str:
    path.mkdir(parents=True, exist_ok=True)
    subprocess.run(['git', 'init', '-b', 'main', str(path)], check=True, capture_output=True)
    subprocess.run(['git', '-C', str(path), 'config', 'user.email', 'qa@example.com'], check=True)
    subprocess.run(['git', '-C', str(path), 'config', 'user.name', 'QA'], check=True)
    (path / 'pubspec.lock').write_text('lock-v1\n')
    (path / 'lib').mkdir(parents=True, exist_ok=True)
    (path / 'lib/main.dart').write_text('const group = "group.com.tntlikely.beecount"; // v1\n')
    (path / 'lib/extra.dart').write_text('const extra = 1;\n')
    (path / 'ios/Flutter').mkdir(parents=True, exist_ok=True)
    (path / 'ios/Runner.xcodeproj').mkdir(parents=True, exist_ok=True)
    (path / 'ios/Runner').mkdir(parents=True, exist_ok=True)
    (path / 'ios/BeeCountWidget').mkdir(parents=True, exist_ok=True)
    (path / 'ios/Flutter/Debug.xcconfig').write_text('PRODUCT_BUNDLE_IDENTIFIER=com.tntlikely.beecount.dev\n')
    (path / 'ios/Flutter/Release.xcconfig').write_text('PRODUCT_BUNDLE_IDENTIFIER=com.tntlikely.beecount.dev\n')
    (path / 'ios/Runner.xcodeproj/project.pbxproj').write_text('PRODUCT_BUNDLE_IDENTIFIER=com.tntlikely.beecount\n')
    (path / 'ios/Runner/Runner.entitlements').write_bytes(plistlib.dumps({
        'com.apple.security.application-groups': ['group.com.tntlikely.beecount'],
        'com.apple.developer.icloud-container-identifiers': ['iCloud.com.tntlikely.beecount'],
    }))
    (path / 'ios/BeeCountWidgetExtension.entitlements').write_bytes(plistlib.dumps({
        'com.apple.security.application-groups': ['group.com.tntlikely.beecount'],
    }))
    (path / 'ios/Runner/Info.plist').write_bytes(plistlib.dumps({
        'CFBundleDisplayName': 'BeeCount',
        'NSUbiquitousContainers': {'iCloud.com.tntlikely.beecount': {}},
    }))
    (path / 'ios/BeeCountWidget/Widget.swift').write_text('let g = "group.com.tntlikely.beecount"\n')
    (path / 'android/app').mkdir(parents=True, exist_ok=True)
    (path / 'android/app/build.gradle').write_text('applicationId = "com.tntlikely.beecount"\n')
    subprocess.run(['git', '-C', str(path), 'add', '.'], check=True)
    subprocess.run(['git', '-C', str(path), 'commit', '-m', 'init'], check=True, capture_output=True)
    return subprocess.check_output(['git', '-C', str(path), 'rev-parse', 'HEAD'], text=True).strip()


def make_fake_ios_runner_bundle(bundle: Path, runner_bytes=b'runner-v1', payload_bytes=b'dart-v1'):
    payload = bundle / 'Frameworks/App.framework/flutter_assets/kernel_blob.bin'
    payload.parent.mkdir(parents=True, exist_ok=True)
    (bundle / 'Runner').write_bytes(runner_bytes)
    payload.write_bytes(payload_bytes)
    (bundle / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleIdentifier': qa.APP_ID}))
    ext = bundle / 'PlugIns/BeeCountWidgetExtension.appex'
    ext.mkdir(parents=True, exist_ok=True)
    (ext / 'Info.plist').write_bytes(plistlib.dumps({
        'CFBundleIdentifier': qa.APP_ID + '.BeeCountWidgetExtension',
    }))


class ResourceAndReconcileTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name).resolve()
        self.registry = self.base / 'beecount-qa' / 'pr-runs'
        self.registry.mkdir(parents=True)
        self.derived_root = self.base / 'DerivedData'
        self.derived_root.mkdir(parents=True)

    def _create_run(self, name='beecount-qa-r1', *, mode='app-only', udid='UDID-1', round_id='round-1'):
        root = self.base / name
        root.mkdir(mode=0o700, parents=True)
        (root / '.qa-owner').write_text(name)
        for sub in ('evidence', 'raw-logs', 'private-backups', 'cloud-data', 'cloud-runtime', 'cloud-source'):
            (root / sub).mkdir(mode=0o700, exist_ok=True)
        manifest = {
            'root': str(root),
            'run_id': name,
            'round_id': round_id,
            'mode': mode,
            'app_id': qa.APP_ID,
            'app_sha': APP_SHA,
            'runtime': 'com.apple.CoreSimulator.SimRuntime.iOS-26-5',
            'udid': udid,
            'device_name': f'BeeCount-QA-{name}',
            'protected_udids': ['PROTECTED-USER-SIM'],
        }
        lifecycle.write_json(root / 'manifest.json', manifest)
        lifecycle.register_run(self.registry, round_id, root)
        return root, manifest

    def test_in_place_snapshot_rebuilds_three_times_preserving_build_cache_and_cleaning_deleted_files(self):
        repo = self.base / 'fake-app'
        make_fake_git_repo(repo)
        root, manifest = self._create_run('beecount-qa-rebuild', round_id='rebuild-round')

        # Build 1: initial full snapshot
        target = qa.snapshot(root, manifest, app_repo=repo)
        self.assertFalse(manifest['last_snapshot_incremental'])
        self.assertIn(qa.GROUP_ID, (target / 'lib/main.dart').read_text())
        self.assertTrue((target / 'lib/extra.dart').is_file())

        # Simulate existing build artifacts and Pods created by first build
        (target / 'build/ios/iphonesimulator').mkdir(parents=True)
        (target / 'build/ios/iphonesimulator/marker.txt').write_text('cached-build')
        (target / 'ios/Pods').mkdir(parents=True)
        (target / 'ios/Pods/pod.txt').write_text('cached-pod')

        # Build 2: modify Dart file & remove extra.dart -> incremental, cache preserved!
        (repo / 'lib/main.dart').write_text('const group = "group.com.tntlikely.beecount"; // v2\n')
        (repo / 'lib/extra.dart').unlink()
        subprocess.run(['git', '-C', str(repo), 'add', '-A'], check=True)
        subprocess.run(['git', '-C', str(repo), 'commit', '-m', 'v2'], check=True, capture_output=True)

        target2 = qa.snapshot(root, manifest, app_repo=repo)
        self.assertEqual(target2, target)
        self.assertTrue(manifest['last_snapshot_incremental'])
        self.assertIn('// v2', (target2 / 'lib/main.dart').read_text())
        self.assertIn(qa.GROUP_ID, (target2 / 'lib/main.dart').read_text())
        self.assertFalse((target2 / 'lib/extra.dart').exists())
        self.assertTrue((target2 / 'build/ios/iphonesimulator/marker.txt').is_file())
        self.assertTrue((target2 / 'ios/Pods/pod.txt').is_file())

        # Build 3: change pubspec.lock -> degrades cleanly to non-incremental while still reusing same run!
        (repo / 'pubspec.lock').write_text('lock-v2\n')
        subprocess.run(['git', '-C', str(repo), 'add', 'pubspec.lock'], check=True)
        subprocess.run(['git', '-C', str(repo), 'commit', '-m', 'lock'], check=True, capture_output=True)

        target3 = qa.snapshot(root, manifest, app_repo=repo)
        self.assertEqual(target3, target)
        self.assertFalse(manifest['last_snapshot_incremental'])
        self.assertEqual(manifest['snapshot_count'], 3)

    def test_prepare_reuses_cloud_and_android_runs_and_requires_reason_for_new_run(self):
        root, manifest = self._create_run('beecount-qa-cloud1', mode='cloud', udid='UDID-CLOUD', round_id='cloud-r')
        manifest['scenario'] = 'transaction-copy'
        manifest['cloud_sha'] = CLOUD_SHA_1
        manifest['cloud_origin'] = 'http://127.0.0.1:49001'
        lifecycle.write_json(root / 'manifest.json', manifest)

        args = argparse.Namespace(
            round='cloud-r', registry_repo=None, app_repo=str(self.base),
            app_only=False, new_run=False, reason=None,
            cloud_repo=str(self.base), cloud_ref='origin/main', cloud_python=None,
            scenario='transaction-copy', runtime='com.apple.CoreSimulator.SimRuntime.iOS-26-5',
            skill_dir=None, skill_repo=None, flutter='flutter',
        )
        # Same cloud_sha -> reuses without calling prepare_new!
        with patch.object(qa, '_resolve_registry_dir', return_value=self.registry), \
                patch.object(qa, '_advisory_skill_check'), \
                patch.object(qa, '_maybe_trigger_overdue_reconcile'), \
                patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                patch.object(qa, 'command', return_value=CLOUD_SHA_1), \
                patch.object(qa, '_cloud_process_alive', return_value=True), \
                patch.object(qa, 'cloud_identity'), \
                patch.object(qa, 'prepare_new') as prepare_new:
            qa.prepare(args)
            prepare_new.assert_not_called()

        # Changed cloud_sha -> refreshes in place on the SAME simulator!
        with patch.object(qa, '_resolve_registry_dir', return_value=self.registry), \
                patch.object(qa, '_advisory_skill_check'), \
                patch.object(qa, '_maybe_trigger_overdue_reconcile'), \
                patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                patch.object(qa, 'command', return_value=CLOUD_SHA_2), \
                patch.object(qa, '_refresh_cloud_in_place') as refresh, \
                patch.object(qa, 'prepare_new') as prepare_new:
            qa.prepare(args)
            refresh.assert_called_once()
            prepare_new.assert_not_called()

        # --new-run without --reason is rejected when round already has a run!
        args.new_run = True
        with patch.object(qa, '_resolve_registry_dir', return_value=self.registry), \
                patch.object(qa, '_advisory_skill_check'), \
                patch.object(qa, '_maybe_trigger_overdue_reconcile'):
            with self.assertRaisesRegex(ValueError, '--reason'):
                qa.prepare(args)

        # Android prepare also reuses existing healthy AVD in same round!
        aroot = self.base / 'beecount-android-qa-1'
        aroot.mkdir(mode=0o700)
        (aroot / '.qa-owner').write_text(aroot.name)
        for sub in ('app-source', 'device.avd', 'avd-registry', 'evidence', 'raw-logs', 'private-backups', 'android-user'):
            (aroot / sub).mkdir(mode=0o700)
        amanifest = {
            'root': str(aroot), 'run_id': aroot.name, 'app_id': qa.APP_ID,
            'android_app_id': android_qa.APP_ID, 'serial': 'emulator-5560',
            'avd_name': 'BeeCount-QA-a1', 'protected_serials': [],
        }
        lifecycle.write_json(aroot / 'manifest.json', amanifest)
        lifecycle.register_run(self.registry, 'android-r', aroot)
        a_args = argparse.Namespace(
            round='android-r', registry_repo=None, app_repo=str(self.base),
            new_run=False, reason=None, flutter='flutter',
        )
        with patch.object(android_qa, '_resolve_registry', return_value=self.registry), \
                patch.object(qa, '_advisory_skill_check'), \
                patch.object(qa, '_maybe_trigger_overdue_reconcile'), \
                patch.object(android_qa, 'device'), \
                patch.object(android_qa, 'prepare_new') as a_prepare_new:
            android_qa.prepare(a_args)
            a_prepare_new.assert_not_called()

    def test_external_derived_data_verification_rejects_unsafe_entries_and_removes_exact_match(self):
        root, _ = self._create_run('beecount-qa-dd', round_id='dd-round')
        ws = root / 'app-source/ios/Runner.xcworkspace'
        ws.mkdir(parents=True)

        # Create exact DerivedData match + shared ModuleCache + unrelated Runner-* dir.
        owned_dd = self.derived_root / 'Runner-owned123'
        owned_dd.mkdir()
        (owned_dd / 'info.plist').write_bytes(plistlib.dumps({'WorkspacePath': str(ws)}))
        (owned_dd / 'artifact.o').write_bytes(b'x' * 4096)

        module_cache = self.derived_root / 'ModuleCache.noindex'
        module_cache.mkdir()
        (module_cache / 'cache.pcm').write_bytes(b'shared')

        other_dd = self.derived_root / 'Runner-other999'
        other_dd.mkdir()
        (other_dd / 'info.plist').write_bytes(plistlib.dumps({
            'WorkspacePath': str(self.base / 'other-project/ios/Runner.xcworkspace'),
        }))

        found = qa_resources.find_workspace_derived_data(ws, derived_data_root=self.derived_root)
        self.assertEqual(len(found), 1)
        self.assertEqual(found[0]['path'], str(owned_dd.resolve()))

        # Shared ModuleCache is always rejected even if someone tried to register it.
        with self.assertRaisesRegex(ValueError, 'ModuleCache'):
            qa_resources.verify_external_build_dir(
                {'kind': 'xcode_derived_data', 'path': str(module_cache), 'workspace_path': str(ws)},
                root, derived_data_root=self.derived_root, check_in_use=False,
            )

        # WorkspacePath mismatch is rejected.
        with self.assertRaisesRegex(ValueError, 'WorkspacePath differs'):
            qa_resources.verify_external_build_dir(
                {'kind': 'xcode_derived_data', 'path': str(other_dd), 'workspace_path': str(ws)},
                root, derived_data_root=self.derived_root, check_in_use=False,
            )

        # Exact registered entry removes ONLY owned_dd, leaving ModuleCache and other_dd untouched.
        with patch.object(qa_resources, '_path_open_by_process', return_value=False):
            results = qa_resources.remove_external_build_dirs(
                found, root, apply=True, derived_data_root=self.derived_root,
            )
        self.assertEqual(results[0]['state'], 'removed')
        self.assertGreater(results[0]['bytes'], 0)
        self.assertFalse(owned_dd.exists())
        self.assertTrue(module_cache.exists())
        self.assertTrue(other_dd.exists())

    def test_prune_build_preserves_handoff_verification_and_still_catches_dart_payload_drift(self):
        root, manifest = self._create_run('beecount-qa-prune', mode='cloud', round_id='prune-r')
        built = root / 'app-source/build/ios/iphonesimulator/Runner.app'
        installed = self.base / 'installed/Runner.app'
        make_fake_ios_runner_bundle(built, b'runner-bin', b'dart-kernel-v1')
        make_fake_ios_runner_bundle(installed, b'runner-bin', b'dart-kernel-v1')

        # Add regenerable build intermediates, external DerivedData, and delivered static web UI.
        (root / 'app-source/ios/Pods').mkdir(parents=True)
        (root / 'app-source/ios/Pods/big.a').write_bytes(b'p' * 2048)
        (root / 'native-smoke/build').mkdir(parents=True)
        (root / 'native-smoke/build/x.o').write_bytes(b'n' * 1024)
        (root / 'cloud-data/static').mkdir(parents=True, exist_ok=True)
        (root / 'cloud-data/static/index.html').write_text('<html>web</html>')
        (root / 'cloud-data/beecount.db').write_text('sqlite-data')
        (root / 'cloud-source/frontend/node_modules').mkdir(parents=True)
        (root / 'cloud-source/frontend/node_modules/pkg.js').write_bytes(b'w' * 2048)
        (root / 'cloud-source/src').mkdir(parents=True)
        (root / 'cloud-source/src/main.py').write_text('app = None\n')
        (root / 'evidence/report.json').write_text('{}')

        ws = root / 'app-source/ios/Runner.xcworkspace'
        ws.mkdir(parents=True)
        owned_dd = self.derived_root / 'Runner-prune123'
        owned_dd.mkdir()
        (owned_dd / 'info.plist').write_bytes(plistlib.dumps({'WorkspacePath': str(ws)}))
        (owned_dd / 'derived.o').write_bytes(b'd' * 4096)

        normal_rec = qa_resources.build_normal_record(built, manifest)
        manifest['normal_artifact_hash'] = normal_rec['runner_sha256']
        manifest['normal_flutter_payload_relpath'] = normal_rec['payload_relpath']
        manifest['normal_flutter_payload_hash'] = normal_rec['payload_sha256']
        manifest['normal_build_record'] = normal_rec
        manifest['web_build_cloud_sha'] = CLOUD_SHA_1
        manifest['external_build_dirs'] = qa_resources.find_workspace_derived_data(
            ws, derived_data_root=self.derived_root,
        )
        lifecycle.write_json(root / 'manifest.json', manifest)
        lifecycle.sync_run_metadata(self.registry, 'prune-r', root, manifest)

        with patch.object(qa_resources, '_path_open_by_process', return_value=False):
            result, ok = qa_cleanup.prune_round_builds(
                self.registry, 'prune-r', apply=True, derived_data_root=self.derived_root,
            )
        self.assertTrue(ok)
        self.assertGreater(result['reclaimed_bytes'], 8000)
        # Regenerable build files & external DerivedData are gone:
        self.assertFalse((root / 'app-source/build').exists())
        self.assertFalse((root / 'app-source/ios/Pods').exists())
        self.assertFalse((root / 'native-smoke/build').exists())
        self.assertFalse((root / 'cloud-source/frontend/node_modules').exists())
        self.assertFalse(owned_dd.exists())
        # Live review assets are ALL preserved:
        self.assertTrue((root / 'cloud-data/beecount.db').is_file())
        self.assertTrue((root / 'cloud-data/static/index.html').is_file())
        self.assertTrue((root / 'cloud-source/src/main.py').is_file())
        self.assertTrue((root / 'evidence/report.json').is_file())

        # Post-prune check_app STILL passes with identical Runner & Dart payload!
        reloaded = json.loads((root / 'manifest.json').read_text())
        with patch('isolated_app_cloud.device', return_value={'state': 'Booted'}), \
                patch.object(checks, 'command', side_effect=[str(installed), str(installed / 'Runner')]):
            checks.check_app(reloaded)

        # Tamper ONLY with Dart kernel_blob.bin while keeping Runner identical -> STILL REJECTED!
        (installed / 'Frameworks/App.framework/flutter_assets/kernel_blob.bin').write_bytes(b'dart-stale')
        with patch('isolated_app_cloud.device', return_value={'state': 'Booted'}), \
                patch.object(checks, 'command', return_value=str(installed)):
            with self.assertRaisesRegex(ValueError, 'differs from the built Flutter payload'):
                checks.check_app(reloaded)

    def test_versioned_evidence_archive_survives_worktree_removal_and_repair_rejects_hash_mismatch(self):
        wt_dir = self.base / 'temp-worktree'
        wt_dir.mkdir()
        html = wt_dir / 'index.html'
        html.write_text('<h1>v1</h1>')
        archive = wt_dir / 'report.zip'
        with ZipFile(archive, 'w') as zf:
            zf.write(html, 'index.html')
        v1_sha = lifecycle.digest(archive)

        archive_root = lifecycle.evidence_archive_root(self.registry)
        with lifecycle.edit_round(self.registry, 'ev-round', create=True) as record:
            r1 = lifecycle.record_report(record, html, archive, [f'TNT-Likely/BeeCount={APP_SHA}'], archive_root=archive_root)
            # Re-archiving identical content reuses the same versioned path!
            r1_again = lifecycle.record_report(record, html, archive, [f'TNT-Likely/BeeCount={APP_SHA}'], archive_root=archive_root)
            self.assertEqual(r1['zip'], r1_again['zip'])
            self.assertEqual(len(record['reports']), 1)

            # Mutating ZIP creates a new version directory while keeping v1 intact!
            html.write_text('<h1>v2</h1>')
            with ZipFile(archive, 'w') as zf:
                zf.write(html, 'index.html')
            r2 = lifecycle.record_report(record, html, archive, [f'TNT-Likely/BeeCount={APP_SHA}'], archive_root=archive_root)
            self.assertNotEqual(r1['zip_sha256'], r2['zip_sha256'])
            self.assertEqual(len(record['reports']), 2)

        # Delete the entire temporary worktree -> archived reports still verify cleanly!
        shutil.rmtree(wt_dir)
        record, _ = lifecycle.read_record(self.registry / 'ev-round.json')
        qa_cleanup.verify_reports(record, archive_root=archive_root)

        # Repair rejects a mismatched ZIP and never rewrites historical zip_sha256!
        bad_zip = self.base / 'wrong.zip'
        with ZipFile(bad_zip, 'w') as zf:
            zf.writestr('index.html', '<h1>forged</h1>')
        with self.assertRaisesRegex(ValueError, 'never rewritten'):
            lifecycle.repair_report_evidence(self.registry, 'ev-round', archive_path=bad_zip)
        # Verify v1_sha is still unchanged in history
        record_after, _ = lifecycle.read_record(self.registry / 'ev-round.json')
        self.assertIn(v1_sha, {item['zip_sha256'] for item in record_after['reports']})

    def test_reconcile_classifies_all_rounds_dedups_prs_returns_proper_exit_codes_and_never_false_deletes(self):
        # 1. Unbound PR round (waiting_pr) - must be listed, never deleted!
        r_unbound, _ = self._create_run('beecount-qa-unbound', udid='U-UNBOUND', round_id='r-unbound')

        # 2. Retained round without PR (keep_after_merge=True) - protected!
        r_retained, _ = self._create_run('beecount-qa-retained', udid='U-RETAINED', round_id='r-retained')
        with lifecycle.edit_round(self.registry, 'r-retained') as rec:
            rec['keep_after_merge'] = True

        # 3. Cross-repo round (APP_PR merged, CLOUD_PR still OPEN -> waiting_merge, then both merged -> removed!)
        r_cross, _ = self._create_run('beecount-qa-cross', udid='U-CROSS', round_id='r-cross')
        with lifecycle.edit_round(self.registry, 'r-cross') as rec:
            lifecycle.bind(rec, APP_PR)
            lifecycle.bind(rec, CLOUD_PR)

        # 4. Closed unmerged PR -> waiting_merge, never deleted!
        closed_pr = 'https://github.com/TNT-Likely/BeeCount/pull/888'
        r_closed, _ = self._create_run('beecount-qa-closed', udid='U-CLOSED', round_id='r-closed')
        with lifecycle.edit_round(self.registry, 'r-closed') as rec:
            lifecycle.bind(rec, closed_pr)

        # 5. Merged PR with missing directory and NO external identity/intent -> blocked_identity, exit_code=1!
        merged_blocked_pr = 'https://github.com/TNT-Likely/BeeCount/pull/889'
        r_missing, _ = self._create_run('beecount-qa-missing', udid='U-MISSING', round_id='r-missing')
        with lifecycle.edit_round(self.registry, 'r-missing') as rec:
            lifecycle.bind(rec, merged_blocked_pr)
            # Strip external identity to simulate legacy record lacking identity
            rec['runs'] = [{'id': r_missing.name, 'root': str(r_missing), 'manifest': str(r_missing / 'manifest.json')}]
        shutil.rmtree(r_missing)

        # 6. Corrupt JSON record -> isolated as corrupt_record, does NOT abort other rounds!
        (self.registry / 'r-corrupt.json').write_text('{not valid json')

        def fake_gh(*args, **kwargs):
            url = args[3]
            if url == APP_PR or url == merged_blocked_pr:
                return json.dumps({'state': 'MERGED', 'mergeCommit': {'oid': 'f' * 40}, 'mergedAt': '2026-12-20T12:00:00Z'})
            if url == CLOUD_PR:
                return json.dumps({'state': 'OPEN', 'mergeCommit': None})
            if url == closed_pr:
                return json.dumps({'state': 'CLOSED', 'mergeCommit': None})
            raise AssertionError(f'Unexpected gh call: {args}')

        with patch.object(qa_cleanup, 'command', side_effect=fake_gh) as gh_mock, \
                patch.object(qa_cleanup, 'ios_devices', return_value=[]):
            summary, exit_code = qa_cleanup.reconcile(
                self.registry, apply=True, derived_data_root=self.derived_root,
            )

        self.assertEqual(exit_code, 1)  # blocked_identity + corrupt_record present
        by_round = {item['round']: item['category'] for item in summary['rounds']}
        self.assertEqual(by_round['r-unbound'], 'waiting_pr')
        self.assertEqual(by_round['r-retained'], 'retained')
        self.assertEqual(by_round['r-cross'], 'waiting_merge')
        self.assertEqual(by_round['r-closed'], 'waiting_merge')
        self.assertEqual(by_round['r-missing'], 'blocked_identity')
        self.assertEqual(by_round['r-corrupt'], 'corrupt_record')
        # Zero false deletions!
        self.assertTrue(r_unbound.is_dir())
        self.assertTrue(r_retained.is_dir())
        self.assertTrue(r_cross.is_dir())
        self.assertTrue(r_closed.is_dir())
        # Deduplicated PR queries: only 4 unique PR URLs queried!
        self.assertEqual(summary['queried_unique_prs'], 4)
        self.assertEqual(gh_mock.call_count, 4)

        # Now remove corrupt & missing blocker rounds, and merge CLOUD_PR -> next reconcile removes r-cross & exits 0!
        (self.registry / 'r-corrupt.json').unlink()
        (self.registry / 'r-missing.json').unlink()

        def fake_gh_merged(*args, **kwargs):
            url = args[3]
            if url in (APP_PR, CLOUD_PR):
                return json.dumps({'state': 'MERGED', 'mergeCommit': {'oid': 'e' * 40}, 'mergedAt': '2026-12-20T12:05:00Z'})
            if url == closed_pr:
                return json.dumps({'state': 'CLOSED', 'mergeCommit': None})
            raise AssertionError(f'Unexpected gh call: {args}')

        with patch.object(qa_cleanup, 'command', side_effect=fake_gh_merged), \
                patch.object(qa_cleanup, 'ios_devices', return_value=[]):
            summary2, exit_code2 = qa_cleanup.reconcile(
                self.registry, apply=True, derived_data_root=self.derived_root,
            )
        self.assertEqual(exit_code2, 0)
        by_round2 = {item['round']: item['category'] for item in summary2['rounds']}
        self.assertEqual(by_round2['r-cross'], 'removed')
        self.assertFalse(r_cross.exists())
        # Protected/unbound/closed still untouched!
        self.assertTrue(r_unbound.is_dir())
        self.assertTrue(r_retained.is_dir())
        self.assertTrue(r_closed.is_dir())

        # Offline / query failure -> blocked_query, exit_code=1, zero deletion!
        r_net, _ = self._create_run('beecount-qa-net', udid='U-NET', round_id='r-net')
        with lifecycle.edit_round(self.registry, 'r-net') as rec:
            lifecycle.bind(rec, 'https://github.com/TNT-Likely/BeeCount/pull/999')
        with patch.object(qa_cleanup, 'command', side_effect=subprocess.TimeoutExpired('gh', 15)), \
                patch.object(qa_cleanup.time, 'sleep'):
            summary3, exit_code3 = qa_cleanup.reconcile(
                self.registry, apply=True, derived_data_root=self.derived_root,
            )
        self.assertEqual(exit_code3, 1)
        by_round3 = {item['round']: item['category'] for item in summary3['rounds']}
        self.assertEqual(by_round3['r-net'], 'blocked_query')
        self.assertTrue(r_net.is_dir())

        # Kill switch disables auto reconcile cleanly.
        qa_cleanup.configure_auto_reconcile(self.registry, enable=False, reason='maintenance')
        skipped, code_skip = qa_cleanup.reconcile(self.registry, apply=True, auto=True)
        self.assertTrue(skipped['skipped'])
        self.assertEqual(code_skip, 0)
        qa_cleanup.configure_auto_reconcile(self.registry, enable=True)

    def test_launchd_plist_rejects_worktree_by_default_and_builds_valid_plist(self):
        repo = self.base / 'main-repo'
        make_fake_git_repo(repo)
        (repo / 'scripts/qa').mkdir(parents=True)
        (repo / 'scripts/qa/pr_lifecycle.py').write_text('# stub\n')
        agents_dir = self.base / 'LaunchAgents'

        # Linked worktree rejected by default
        with patch.object(qa_launchd, '_is_linked_worktree', return_value=True):
            with self.assertRaisesRegex(ValueError, 'temporary git worktree'):
                qa_launchd.manage_launchd('install', repo=repo, agents_dir=agents_dir, run_launchctl=False)

        # Main checkout installs dry-run plist cleanly without --apply
        res = qa_launchd.manage_launchd(
            'install', repo=repo, mode='dry-run', interval=900, agents_dir=agents_dir, run_launchctl=False,
        )
        plist_file = Path(res['plist'])
        self.assertTrue(plist_file.is_file())
        data = plistlib.loads(plist_file.read_bytes())
        self.assertEqual(data['Label'], qa_launchd.LABEL)
        self.assertEqual(data['StartInterval'], 900)
        self.assertTrue(data['RunAtLoad'])
        self.assertIn('--auto', data['ProgramArguments'])
        self.assertNotIn('--apply', data['ProgramArguments'])

        # Apply mode includes --apply
        qa_launchd.manage_launchd(
            'install', repo=repo, mode='apply', interval=900, agents_dir=agents_dir, run_launchctl=False,
        )
        data_apply = plistlib.loads(plist_file.read_bytes())
        self.assertIn('--apply', data_apply['ProgramArguments'])

    def test_audit_classifies_historical_derived_data_without_deleting_anything(self):
        root, _ = self._create_run('beecount-qa-hist', round_id='hist-r')
        with lifecycle.edit_round(self.registry, 'hist-r') as rec:
            rec['cleanup_receipt'] = {'state': 'removed', 'runs': []}
        shutil.rmtree(root)

        hist_dd = self.derived_root / 'Runner-hist123'
        hist_dd.mkdir()
        (hist_dd / 'info.plist').write_bytes(plistlib.dumps({
            'WorkspacePath': str(root / 'app-source/ios/Runner.xcworkspace'),
        }))
        mod_cache = self.derived_root / 'ModuleCache.noindex'
        mod_cache.mkdir()

        records, _ = qa_audit._load_all_records(self.registry)
        dd_audit = qa_audit.audit_derived_data(records, derived_data_root=self.derived_root)
        by_name = {entry['name']: entry['category'] for entry in dd_audit['entries']}
        self.assertEqual(by_name['Runner-hist123'], 'historical_candidate')
        self.assertEqual(by_name['ModuleCache.noindex'], 'protected_shared_cache')
        # Read-only guarantee
        self.assertTrue(hist_dd.is_dir())
        self.assertTrue(mod_cache.is_dir())

    def test_macos_var_private_var_workspace_normalization_matches_derived_data(self):
        # Xcode often writes /var/folders/... while Path.resolve() returns /private/var/folders/...
        self.assertEqual(
            qa_resources.canonical_path_str('/var/folders/yd/abc/T/beecount-qa-1/app-source/ios/Runner.xcworkspace'),
            qa_resources.canonical_path_str('/private/var/folders/yd/abc/T/beecount-qa-1/app-source/ios/Runner.xcworkspace'),
        )
        # Deterministic 128-bit MD5 folder name catches xcodebuild -showBuildSettings stubs lacking info.plist.
        root, _ = self._create_run('beecount-qa-stub', round_id='stub-r')
        ws = root / 'app-source/ios/Runner.xcworkspace'
        proj = root / 'app-source/ios/Runner.xcodeproj'
        ws.mkdir(parents=True)
        proj.mkdir(parents=True)
        stub_name = qa_resources.xcode_derived_data_name(str(proj.resolve()))
        stub_dir = self.derived_root / stub_name
        stub_dir.mkdir()
        (stub_dir / 'Logs').mkdir()
        found = qa_resources.find_workspace_derived_data(
            ws, extra_project_paths=[proj], derived_data_root=self.derived_root,
        )
        self.assertEqual(len(found), 1)
        self.assertEqual(found[0]['match_mode'], 'deterministic_path_hash')
        with patch.object(qa_resources, '_path_open_by_process', return_value=False):
            res = qa_resources.remove_external_build_dirs(
                found, root, apply=True, derived_data_root=self.derived_root,
            )
        self.assertEqual(res[0]['state'], 'removed')
        self.assertFalse(stub_dir.exists())

    def test_android_review_succeeds_after_build_pruned(self):
        aroot = self.base / 'beecount-android-qa-pruned'
        aroot.mkdir(mode=0o700)
        (aroot / '.qa-owner').write_text(aroot.name)
        for sub in ('app-source', 'device.avd', 'avd-registry', 'evidence', 'raw-logs', 'private-backups', 'android-user'):
            (aroot / sub).mkdir(mode=0o700)
        apk_bytes = b'fake-verified-apk-binary'
        apk_sha = hashlib.sha256(apk_bytes).hexdigest()
        manifest = {
            'root': str(aroot), 'run_id': aroot.name, 'app_id': qa.APP_ID,
            'android_app_id': android_qa.APP_ID, 'serial': 'emulator-5562',
            'avd_name': 'BeeCount-QA-pruned', 'protected_serials': [],
            'apk_sha256': apk_sha, 'build_pruned': True,
        }
        lifecycle.write_json(aroot / 'manifest.json', manifest)

        def fake_adb(m, *args, **kwargs):
            if 'cat' in args and 'stdout' in kwargs:
                kwargs['stdout'].write(apk_bytes)
            elif 'screencap' in args and 'stdout' in kwargs:
                kwargs['stdout'].write(b'\x89PNG')
            return subprocess.CompletedProcess(args, 0)

        with patch.object(android_qa, 'device'), \
                patch.object(qa, 'command', side_effect=['package:/data/app/base.apk', '12345']), \
                patch.object(android_qa, 'adb', side_effect=fake_adb), \
                patch.object(android_qa.time, 'sleep'):
            android_qa.review(aroot, manifest)
        self.assertTrue(manifest['review_pending'])
        self.assertTrue(manifest['normal_entry_running'])

    def test_native_smoke_can_rerun_multiple_times_in_same_run(self):
        root, manifest = self._create_run('beecount-qa-smoke-retry', mode='cloud', round_id='smoke-r')
        (root / 'app-source/scripts/qa').mkdir(parents=True)
        (root / 'app-source/scripts/qa/normal_app_smoke.swift').write_text(
            'let expectedMarkers = ["QA Cloud 修改后", "55.5"]\n'
        )
        (root / 'app-source/scripts/qa/create_smoke_project.rb').write_text('# stub\n')
        lifecycle.write_json(root / 'evidence/acceptance.json', {'normal_ui_markers': ['MarkerA', '10.0']})

        def fake_run(args, **kwargs):
            if args[0] == 'ruby':
                (Path(args[2]) / 'QASmoke.xcodeproj').mkdir(exist_ok=True)
            return subprocess.CompletedProcess(args, 0)

        with patch.object(qa, 'device', return_value={'state': 'Booted'}), \
                patch.object(qa, 'verify_smoke_bundles'), \
                patch.object(qa.subprocess, 'run', side_effect=fake_run) as run_mock:
            qa.normal_ui_check(root, manifest, attempt='attempt-1', jobs=4)
            qa.normal_ui_check(root, manifest, attempt='attempt-2', jobs=2)

        self.assertEqual(len(manifest['attempts']), 2)
        # Ruby create_smoke_project.rb ran only once because QASmoke.xcodeproj was reused!
        ruby_calls = [c for c in run_mock.call_args_list if c.args[0][0] == 'ruby']
        self.assertEqual(len(ruby_calls), 1)
        # Passed -jobs flag to xcodebuild!
        xcode_cmds = [c.args[0] for c in run_mock.call_args_list if c.args[0][0] == 'xcodebuild']
        self.assertTrue(any('-jobs' in cmd and '2' in cmd for cmd in xcode_cmds))


if __name__ == '__main__':
    unittest.main()
