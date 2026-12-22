"""Tests for project skill freshness checks and non-overwrite guarantees."""
import subprocess
import sys
from pathlib import Path
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import project_skills


class ProjectSkillsTests(unittest.TestCase):
    def test_check_freshness_reports_stale_without_mutating_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp).resolve()
            source = base / 'BeeCount'
            target = base / 'BeeCount-Cloud'
            for repo, remote in (
                (source, 'https://github.com/TNT-Likely/BeeCount.git'),
                (target, 'https://github.com/TNT-Likely/BeeCount-Cloud.git'),
            ):
                repo.mkdir()
                subprocess.run(['git', 'init', '-b', 'main', str(repo)], check=True, capture_output=True)
                subprocess.run(['git', '-C', str(repo), 'remote', 'add', 'origin', remote], check=True)

            for name in project_skills.SKILLS:
                for root in ('.agents/skills', '.claude/skills'):
                    skill_dir = source / root / name
                    skill_dir.mkdir(parents=True, exist_ok=True)
                    (skill_dir / 'SKILL.md').write_text(f'---\nname: {name}\n---\nbody\n')

            # Before install: target reports stale and remains untouched.
            res = project_skills.check_freshness(target, source)
            self.assertFalse(res['ok'])
            self.assertEqual(len(res['stale_skills']), len(project_skills.SKILLS) * 2)
            self.assertFalse((target / '.agents/skills').exists())

            # After install: freshness is ok.
            project_skills.install(target, source, dry_run=False)
            res2 = project_skills.check_freshness(target, source)
            self.assertTrue(res2['ok'])
            self.assertEqual(res2['stale_skills'], [])


if __name__ == '__main__':
    unittest.main()
