"""Exercise the release workflow's version scripts without building or uploading."""
import os
from pathlib import Path
import re
import subprocess
import tempfile
import textwrap
import unittest

ROOT = Path(__file__).resolve().parents[2]
WORKFLOW = (ROOT / '.github/workflows/release.yml').read_text()


def workflow_step(name, workflow=WORKFLOW):
    tail = workflow.split(f'      - name: {name}\n', 1)[1]
    return re.split(r'\n(?= {6}- | {2}\w)', tail, maxsplit=1)[0]


class StableBuildNumberTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory(prefix='beecount-stable-version-')
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name)

    def run_step(self, step, **env):
        script = textwrap.dedent(step.split('        run: |\n', 1)[1])
        output = self.root / 'github-output'
        output.write_text('')
        result = subprocess.run(
            ['bash', '-c', script], cwd=self.root, text=True, capture_output=True,
            env={**os.environ, 'GITHUB_OUTPUT': str(output), **env},
        )
        return result, output.read_text()

    def allocate(self, run='236', attempt='1', android='', operator='', ios=''):
        return self.run_step(
            workflow_step('Select release build number'),
            GITHUB_RUN_NUMBER=run, GITHUB_RUN_ATTEMPT=attempt,
            ANDROID_VERSION_CODE_FLOOR=android, ANDROID_OPERATOR_FLOOR=operator,
            IOS_BUILD_NUMBER_FLOOR=ios,
        )

    def test_number_uses_run_and_fixed_offset(self):
        for run, attempt, number in [('236', '1', 336), ('236', '2', 336), ('237', '1', 337)]:
            with self.subTest(run=run, attempt=attempt):
                result, output = self.allocate(run, attempt, android='306', ios='306')
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(output, f'build_number={number}\n')

    def test_highest_codes_are_optional_and_check_both_platforms(self):
        result, output = self.allocate()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(output, 'build_number=336\n')
        for floors in [{'android': '336', 'operator': '306'}, {'operator': '337'}, {'ios': '000336'}]:
            with self.subTest(floors=floors):
                result, output = self.allocate(**floors)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn('必须高于已用编号', result.stdout)
                self.assertEqual(output, '')

    def test_invalid_floors_and_out_of_range_codes_are_rejected(self):
        for inputs in [{'android': 'bad'}, {'operator': '306.0'}, {'ios': '-1'},
                       {'run': '199'}, {'run': '2099999901'}]:
            with self.subTest(inputs=inputs):
                result, output = self.allocate(**inputs)
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(output, '')

    def test_platforms_write_the_shared_number_to_pubspec(self):
        self.assertIn('build_number: ${{ steps.build_number.outputs.build_number }}', WORKFLOW)
        pubspec = self.root / 'pubspec.yaml'
        for name in ['Update pubspec.yaml version', 'Update pubspec.yaml version (iOS)']:
            with self.subTest(name=name):
                step = workflow_step(name)
                self.assertIn('BUILD_NUMBER: ${{ needs.check-branch.outputs.build_number }}', step)
                pubspec.write_text('name: fixture\nversion: 0.0.1\n')
                result, _ = self.run_step(step, RELEASE_VERSION_NAME='v4.1.2', BUILD_NUMBER='336')
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertEqual(pubspec.read_text(), 'name: fixture\nversion: 4.1.2+336\n')

    def test_dispatch_allows_main_and_stable_tags(self):
        for ref, tag, allowed in [
            ('refs/heads/main', '4.1.2', True),
            ('refs/tags/v4.1.2', '', True),
            ('refs/heads/main', '', False),
            ('refs/heads/main', '3.9.0', False),
            ('refs/heads/main', '4.1.2-Beta.1', False),
            ('refs/tags/4.1.2-beta.1', '', False),
            ('refs/heads/feature/test', '4.1.2', False),
        ]:
            with self.subTest(ref=ref, tag=tag):
                result, _ = self.run_step(
                    workflow_step('Check branch'), GITHUB_EVENT_NAME='workflow_dispatch',
                    GITHUB_REF=ref, GITHUB_REF_NAME=ref.split('/', 2)[2], INPUT_TAG=tag,
                )
                self.assertEqual(result.returncode == 0, allowed, result.stdout + result.stderr)

    def test_tag_dispatch_can_skip_updating_the_github_release(self):
        release_job = WORKFLOW.split('\n  release:\n', 1)[1]
        step = workflow_step('Prepare release metadata', release_job)
        for event, create_release in [('push', 'true'), ('workflow_dispatch', 'false')]:
            with self.subTest(event=event):
                result, output = self.run_step(
                    step, GITHUB_EVENT_NAME=event, GITHUB_REF='refs/tags/v4.1.2',
                    INPUT_TAG='', INPUT_PRERELEASE='', INPUT_CREATE='false', INPUT_RELEASE_NAME='',
                )
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                self.assertIn('tag_name=v4.1.2\n', output)
                self.assertIn(f'create_release={create_release}\n', output)

    def test_official_skins_defaults_to_true_for_official_repo_and_dispatch(self):
        self.assertIn(
            '      official_skins:\n'
            '        description: "在 iOS App Store 包中接入官方付费皮肤"\n'
            '        type: boolean\n'
            '        default: true\n',
            WORKFLOW,
        )
        self.assertIn(
            "((github.repository == 'TNT-Likely/BeeCount' && (github.event_name != 'workflow_dispatch' || inputs.official_skins != false)) || inputs.official_skins == true) && '[\"app-store\", \"public\"]' || '[\"standard\"]'",
            WORKFLOW,
        )


if __name__ == '__main__':
    unittest.main()
