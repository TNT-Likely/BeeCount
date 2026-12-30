"""Workflow identity, reruns on the same head, and fork pull requests."""

import contextlib
import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from triage import common, precheck, publish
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


class ReviewPolicyTest(unittest.TestCase):
    def setUp(self):
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        self.root = Path(stack.enter_context(tempfile.TemporaryDirectory()))
        self.head = "d" * 40
        self.pr = {
            "number": 34,
            "state": "open",
            "head": {"sha": self.head},
            "repo": "app",
            "user": {"login": "contributor"},
        }
        self.lint = stack.enter_context(patch.object(gate, "check", return_value="success"))
        self.fetch = stack.enter_context(patch.object(gate, "read", return_value=self.pr))
        self.send = stack.enter_context(patch.object(publish, "run_gh"))
        self.audit = stack.enter_context(patch.object(publish, "append_audit_log"))
        self.body = self.root / "review.md"
        self.body.write_text(
            "回退时会丢失尚未保存的修改。\n\n" + common.AI_REVIEW_SIGNATURE, encoding="utf-8"
        )
        self.args = [
            "review",
            "--repo",
            "app",
            "--number",
            "34",
            "--event",
            "request-changes",
            "--body-file",
            str(self.body),
            "--apply",
        ]
        stack.enter_context(contextlib.redirect_stdout(io.StringIO()))
        stack.enter_context(contextlib.redirect_stderr(io.StringIO()))

    def test_pr_and_inbox_use_latest_lint_but_issues_stay_immediate(self):
        self.lint.return_value = "failure"
        with (
            patch.object(precheck, "fetch_item_payload", return_value=self.pr),
            patch.object(precheck, "parse_private_ignored", return_value=set()),
        ):
            args = ["--repo", "app", "--number", "34", "--type"]
            self.assertEqual(precheck.main(args + ["pr"]), 11)
            with patch.object(precheck, "run_gh", return_value=[dict(self.pr, pull_request={})]):
                self.assertEqual(precheck.scan_inbox("app")["counts"]["defer"], 1)
            self.assertEqual(precheck.main(args + ["issue"]), 0)
            self.assertEqual(self.lint.call_count, 2)
            self.lint.return_value = "success"
            self.assertEqual(precheck.main(args + ["pr"]), 0)

    def test_review_pins_verified_content_and_current_commit(self):
        self.assertEqual(publish.main(self.args + ["--ref", self.head]), 0)
        self.lint.assert_called_once_with("app", self.pr)
        self.send.assert_called_once()
        call = self.send.call_args
        self.assertEqual(call.kwargs["retries"], 0)
        self.assertEqual(
            json.loads(call.kwargs["input_text"]),
            {
                "commit_id": self.head,
                "event": "REQUEST_CHANGES",
                "body": self.body.read_text(encoding="utf-8"),
            },
        )
        self.audit.assert_called_once()

    def test_review_cannot_apply_after_update_or_revoked_lint(self):
        self.assertEqual(publish.main(self.args + ["--ref", "e" * 40]), 2)
        for state in ("skipped", "pending", "failure", "missing"):
            self.lint.return_value = state
            self.assertEqual(publish.main(self.args + ["--ref", self.head]), 2)
        self.lint.return_value = "success"
        for key, value in (("draft", True), ("state", "closed")):
            self.fetch.return_value = dict(self.pr, **{key: value})
            self.assertEqual(publish.main(self.args + ["--ref", self.head]), 2)
        self.send.assert_not_called()
        self.audit.assert_not_called()

    def test_review_requires_explicit_immutable_sha_before_network(self):
        for ref in ([], ["--ref", "HEAD"], ["--ref", self.head[:8]], ["--ref", "z" * 40]):
            with self.subTest(ref=ref):
                self.assertEqual(publish.main(self.args + ref), 2)
        self.fetch.assert_not_called()
        self.send.assert_not_called()
        self.audit.assert_not_called()

    def test_review_rechecks_after_lint_before_post(self):
        for change in ({"head": {"sha": "b" * 40}}, {"draft": True},
                       {"state": "closed"}, {"updated_at": "later"}):
            with self.subTest(change=change):
                self.fetch.side_effect = [self.pr, dict(self.pr, **change)]
                self.assertEqual(publish.main(self.args + ["--ref", self.head]), 2)
        self.assertEqual(self.lint.call_count, 4)
        self.send.assert_not_called()
        self.audit.assert_not_called()

    def test_explicit_local_settings_and_clean_home(self):
        scripts = Path(__file__).resolve().parents[2]
        env = {"PATH": os.environ["PATH"], "HOME": str(self.root), "PYTHONPATH": str(scripts)}
        cmd = [
            sys.executable,
            "-B",
            "-c",
            "from triage import common,precheck,publish; print(common.STATE_DIR); print(common.get_repo('BeeCount').local_path)",
        ]

        def probe(**overrides):
            return subprocess.check_output(
                cmd, cwd=self.root, env=dict(env, **overrides), text=True
            ).splitlines()

        self.assertEqual(
            probe(), [str(self.root / ".local/state/beecount/triage"), str(scripts.parent)]
        )
        self.assertEqual(list(self.root.iterdir()), [self.body])
        self.assertEqual(
            probe(BEECOUNT_TRIAGE_STATE_DIR="/custom/state", BEECOUNT_APP_REPO="/custom/app"),
            ["/custom/state", "/custom/app"],
        )
        self.assertEqual(common.normalize_repo_key("BeeCount-Website"), "web")
        self.assertEqual(common.normalize_repo_key("BeeCount-Cloud"), "cloud")
