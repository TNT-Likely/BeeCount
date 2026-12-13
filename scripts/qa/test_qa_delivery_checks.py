"""Regression checks for the review handoff evidence and environment."""
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

import pr_lifecycle as lifecycle
import qa_delivery_checks as checks

APP_PR = 'https://github.com/TNT-Likely/BeeCount/pull/100'
CLOUD_PR = 'https://github.com/TNT-Likely/BeeCount-Cloud/pull/200'
ZIP_URL = 'https://gist.githubusercontent.com/example/raw/report.zip'
BEFORE_URL = 'https://gist.githubusercontent.com/example/raw/before.png'
AFTER_URL = 'https://gist.githubusercontent.com/example/raw/after.png'
APP_SHA = 'a' * 40
CLOUD_SHA = 'c' * 40


class DeliveryChecksTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name).resolve()
        html = self.root / 'report.html'
        html.write_text('<title>QA report</title>')
        self.archive = self.root / 'report.zip'
        with ZipFile(self.archive, 'w') as archive:
            archive.write(html, html.name)
            archive.writestr('screens/before.png', b'fixture before')
            archive.writestr('screens/after.png', b'fixture after')
        self.record = {'pr_urls': [APP_PR], 'comparison_repos': [checks.APP_REPO]}
        lifecycle.record_report(self.record, html, self.archive,
                                [f'{checks.APP_REPO}={APP_SHA}', f'{checks.CLOUD_REPO}={CLOUD_SHA}'])
        for name, url in (('report.zip', ZIP_URL), ('before.png', BEFORE_URL), ('after.png', AFTER_URL)):
            lifecycle.record_delivery(self.record, APP_PR, 'upload', name, url)
        lifecycle.record_delivery(self.record, APP_PR, 'published', None, None)
        lifecycle.record_delivery(self.record, APP_PR, 'verified', None, self.archive)
        self.pr = {'state': 'OPEN', 'headRefOid': APP_SHA, 'bodyHTML': (
            f'<a href="{ZIP_URL}">Report</a>'
            f'<img src="https://camo.githubusercontent.com/before" data-canonical-src="{BEFORE_URL}">'
            f'<img src="{AFTER_URL}">')}
        self.pairs = [(APP_PR, 'before.png', 'after.png')]

    def test_evidence_checks_the_live_head_inline_images_and_required_pairs(self):
        with patch.object(checks, 'read_pr', return_value=(self.pr, False)), \
                patch.object(checks, 'probe_image') as probe:
            with self.assertRaisesRegex(ValueError, 'Supply --compare'):
                checks.check_prs(self.record, [])
            checks.check_prs(self.record, self.pairs)
            self.assertEqual([call.args[0] for call in probe.call_args_list],
                             ['https://camo.githubusercontent.com/before', AFTER_URL])
            probe.side_effect = OSError('image unavailable')
            with self.assertRaisesRegex(ValueError, 'cannot load before.png'):
                checks.check_prs(self.record, self.pairs)
            probe.side_effect = None
            self.pr['headRefOid'] = 'b' * 40
            with self.assertRaisesRegex(ValueError, 'differs from the tested commit'):
                checks.check_prs(self.record, self.pairs)
            self.pr['headRefOid'] = APP_SHA
            self.pr['bodyHTML'] = f'<a href="{ZIP_URL}">Report</a><a href="{BEFORE_URL}">Before</a>'
            with self.assertRaisesRegex(ValueError, 'missing as an embedded image'):
                checks.check_prs(self.record, self.pairs)

    def test_cloud_reference_must_remain_in_the_current_body(self):
        self.record['pr_urls'].append(CLOUD_PR)
        lifecycle.record_delivery(self.record, CLOUD_PR, 'reference', None, APP_PR)
        cloud = {'state': 'OPEN', 'headRefOid': CLOUD_SHA, 'bodyHTML': '<p>Test passed</p>'}
        with patch.object(checks, 'read_pr', side_effect=[(self.pr, False), (cloud, False)]), \
                patch.object(checks, 'probe_image'):
            with self.assertRaisesRegex(ValueError, 'must link to its registered report PR'):
                checks.check_prs(self.record, self.pairs)

    def test_private_comparison_reads_zip_without_uploading_images(self):
        self.pr['bodyHTML'] = f'<p>Tested {APP_SHA}. Before and after in the local report.</p>'
        pairs = [(APP_PR, 'screens/before.png', 'screens/after.png')]
        with patch.object(checks, 'read_pr', return_value=(self.pr, True)), \
                patch.object(checks, 'probe_image') as probe:
            checks.check_prs(self.record, pairs)
            probe.assert_not_called()
            with self.assertRaisesRegex(ValueError, 'images from the private report ZIP'):
                checks.check_prs(self.record, [(APP_PR, 'screens/before.png', 'missing.png')])

    def test_handoff_checks_the_selected_run_and_its_versions(self):
        self.record['runs'] = [{'id': 'fixture'}]
        manifest = {'app_sha': APP_SHA, 'cloud_sha': CLOUD_SHA}
        with patch.object(checks, 'load_identity', return_value=(self.root, manifest)), \
                patch.object(checks, 'check_app') as app, patch.object(checks, 'check_cloud') as cloud:
            checks.check_run(self.record, 'fixture')
            app.assert_called_once_with(manifest)
            cloud.assert_called_once_with(manifest)
            manifest['app_sha'] = 'b' * 40
            with self.assertRaisesRegex(ValueError, 'App source differs'):
                checks.check_run(self.record, 'fixture')
            self.record['cleanup_receipt'] = {'state': 'removed'}
            with self.assertRaisesRegex(ValueError, 'already been cleaned up'):
                checks.check_run(self.record, 'fixture')

    def test_ios_handoff_rejects_a_stale_flutter_payload_with_the_same_runner(self):
        assembled = self.root / 'app-source/build/ios/iphonesimulator/Runner.app'
        installed = self.root / 'installed/Runner.app'
        payload = Path('Frameworks/App.framework/flutter_assets/kernel_blob.bin')
        for bundle in (assembled, installed):
            (bundle / payload).parent.mkdir(parents=True)
            (bundle / 'Runner').write_bytes(b'native runner')
            (bundle / payload).write_bytes(b'candidate application')
        manifest = {'root': str(self.root), 'udid': 'fixture', 'app_id': 'com.tntlikely.beecount.qa',
                    'normal_artifact_hash': lifecycle.digest(assembled / 'Runner')}
        with patch('isolated_app_cloud.device', return_value={'state': 'Booted'}), \
                patch.object(checks, 'command', return_value=str(installed)) as command:
            command.side_effect = [str(installed), str(installed / 'Runner')]
            checks.check_app(manifest)
            (installed / payload).write_bytes(b'stale application')
            command.side_effect = [str(installed)]
            with self.assertRaisesRegex(ValueError, 'differs from the built Flutter payload'):
                checks.check_app(manifest)
