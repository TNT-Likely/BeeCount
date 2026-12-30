"""Workflow identity, reruns on the same head, and fork pull requests."""

import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from triage import pr_lint_gate as gate


class LintGateTest(unittest.TestCase):
    def setUp(self):
        self.pr = {
            "number": 845,
            "head": {"sha": "a" * 40, "ref": "fix/example", "repo": {"id": 53}},
            "created_at": "2026-12-30T02:57:41Z",
        }
        self.run = {
            "id": 12,
            "head_sha": self.pr["head"]["sha"],
            "head_branch": "fix/example",
            "head_repository": {"id": 53},
            "path": ".github/workflows/pr-lint.yml",
            "event": "pull_request_target",
            "created_at": "2026-12-30T03:30:14Z",
            "pull_requests": [],
            "status": "completed",
            "conclusion": "success",
        }
        self.job = {
            "run_id": 12,
            "name": "lint",
            "head_sha": self.pr["head"]["sha"],
            "status": "completed",
            "conclusion": "success",
        }

    def check(self, runs, jobs=None, total=None):
        jobs = [self.job] if jobs is None else jobs
        responses = [
            {"workflow_runs": runs},
            {"jobs": jobs, "total_count": len(jobs) if total is None else total},
        ]
        with patch.object(gate.common, "run_gh", side_effect=responses) as read:
            result = gate.check("app", self.pr)
            self.assertIn(
                "repos/TNT-Likely/BeeCount/actions/workflows/pr-lint.yml/runs?",
                read.call_args_list[0].args[0][1],
            )
            self.assertIn("head_sha=" + self.pr["head"]["sha"], read.call_args_list[0].args[0][1])
        return result

    def test_fork_no_pr_links_and_out_of_order_updates(self):
        self.assertEqual(
            self.check([dict(self.run, id=11, conclusion="skipped"), self.run]), "success"
        )
        self.assertEqual(self.check([dict(self.run, pull_requests=[{"number": 845}])]), "success")

    def test_other_workflows_forks_branches_and_old_commits_cannot_authorize(self):
        for change in [
            {"path": ".github/workflows/other.yml"},
            {"event": "pull_request"},
            {"head_sha": "b" * 40},
            {"head_branch": "fix/other"},
            {"head_repository": {"id": 54}},
            {"pull_requests": [{"number": 843}]},
            {"created_at": "2026-12-30T02:57:40Z"},
        ]:
            with self.subTest(change=change):
                self.assertEqual(self.check([dict(self.run, **change)]), "missing")
        self.assertEqual(self.check([]), "missing")

    def test_new_edit_same_head_supersedes_old_green_even_while_queued(self):
        for status in ("queued", "in_progress", "waiting"):
            latest = dict(self.run, id=13, status=status, conclusion=None)
            self.assertEqual(self.check([self.run, latest]), "pending")
        for conclusion in ("failure", "cancelled", "skipped", "neutral", "timed_out"):
            latest = dict(self.run, id=13, conclusion=conclusion)
            self.assertEqual(self.check([latest, self.run]), conclusion)

    def test_false_green_run_with_skipped_missing_or_failed_job_is_blocked(self):
        for jobs in (
            [],
            [dict(self.job, name="offline")],
            [dict(self.job, conclusion="skipped")],
            [dict(self.job, status="queued")],
            [dict(self.job, run_id=10)],
            [dict(self.job, head_sha="e" * 40)],
            [self.job, dict(self.job, name="other", conclusion="failure")],
        ):
            with self.subTest(jobs=jobs):
                self.assertEqual(self.check([self.run], jobs), "job_not_passed")
        self.assertEqual(self.check([self.run], [self.job], 2), "job_not_passed")

    def test_draft_and_missing_fork_cannot_start(self):
        with patch.object(gate.common, "run_gh") as read:
            self.assertEqual(gate.check("app", dict(self.pr, draft=True)), "draft")
            self.pr["head"]["repo"] = None
            self.assertEqual(gate.check("app", self.pr), "missing")
            read.assert_not_called()
