"""Exercise event delivery, restart recovery and the publisher without GitHub writes."""

from __future__ import annotations

import contextlib
import io
import json
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path
from unittest.mock import patch

SCRIPTS = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(SCRIPTS))
from triage import common, pr_lint_gate, precheck, publish
from triage import pr_recheck as queue


class RecheckTest(unittest.TestCase):
    def setUp(self):
        stack = contextlib.ExitStack()
        self.addCleanup(stack.close)
        self.root = Path(stack.enter_context(tempfile.TemporaryDirectory()))
        self.now = 1800000000
        self.payload = {
            "repo": "app",
            "number": 819,
            "user": {"login": "contributor"},
            "state": "open",
            "draft": False,
            "head_sha": "c" * 40,
            "head": {"sha": "c" * 40},
            "reviews": [],
        }
        stack.enter_context(patch.object(queue, "DB", self.root / "pr-rechecks.sqlite3"))
        stack.enter_context(patch.object(queue.time, "time", side_effect=lambda: self.now))
        stack.enter_context(
            patch.object(
                precheck,
                "utc_now",
                side_effect=lambda: datetime.fromtimestamp(self.now, timezone.utc),
            )
        )
        self.ignored = stack.enter_context(
            patch.object(common, "parse_private_ignored", return_value=set())
        )
        self.fetch = stack.enter_context(
            patch.object(precheck, "fetch_item_payload", return_value=self.payload)
        )
        self.lint = stack.enter_context(patch.object(pr_lint_gate, "check", return_value="success"))
        self.read = stack.enter_context(
            patch.object(pr_lint_gate, "read", return_value=self.payload)
        )
        self.pulls = stack.enter_context(patch.object(pr_lint_gate, "open_pulls", return_value=[]))
        self.github = stack.enter_context(patch.object(publish, "run_gh"))
        self.audit = stack.enter_context(patch.object(publish, "append_audit_log"))

    def cli(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = precheck.main(["--repo", "app", "--number", "819", "--json", "--queue-pr", *args])
        return rc, json.loads(out.getvalue())

    def test_cli_persists_pr_before_network_but_issues_stay_immediate(self):
        rc, data = self.cli("--type", "pr")
        self.assertEqual((rc, data["action"]), (11, "queued"))
        self.fetch.assert_not_called()
        self.assertEqual(self.cli("--type", "issue")[0], 0)
        self.fetch.assert_called_once_with("app", "issue", 819)
        # No minimum delay, even when the PR was just opened.
        self.payload["updated_at"] = datetime.fromtimestamp(self.now, timezone.utc).isoformat()
        self.assertEqual(queue.main(["ready"]), 0)
        self.assertEqual(queue.claim()["action"], "proceed")
        self.assertEqual(queue.main(["ready"]), 1)

    def test_upgrade_preserves_running_claim_and_backfill_scope(self):
        with contextlib.closing(sqlite3.connect(queue.DB)) as db, db:
            db.execute("""
                CREATE TABLE jobs (repo TEXT, number INTEGER, event TEXT, mode TEXT,
                    due REAL, token TEXT UNIQUE, expires REAL DEFAULT 0, head TEXT,
                    outcome TEXT, PRIMARY KEY (repo, number))
            """)
            db.execute(
                "INSERT INTO jobs VALUES('app',819,'opened','review-only',?,'old',?,?,NULL)",
                (self.now, self.now + 60, self.payload["head_sha"]),
            )
        self.pulls.side_effect = lambda repo: [self.payload] if repo == "app" else []
        self.assertFalse(queue.ready(sync=True))
        self.assertEqual(
            queue.check_publication("app", 819, "old", "review", self.payload["head_sha"]),
            "review-only",
        )
        queue.release("old", "clean")
        self.assertFalse(queue.ready(sync=True))
        self.assertEqual(queue.claim(), {"action": "idle"})

    def test_fresh_process_reads_the_same_queue(self):
        # Fake clock is used only in this process. Check the real command paths.
        env = dict(os.environ, BEECOUNT_TRIAGE_STATE_DIR=str(self.root))

        def run(file, *args):
            return subprocess.run(
                [sys.executable, "-B", str(SCRIPTS / "triage" / file), *args],
                check=False,
                env=env,
                capture_output=True,
                text=True,
            )

        self.assertEqual(run("pr_recheck.py", "ready").returncode, 1)
        entry = run("precheck.py", "--repo", "web", "--number", "33", "--type", "pr", "--queue-pr")
        self.assertEqual(entry.returncode, 11, entry.stderr)
        self.assertEqual(json.loads(run("pr_recheck.py", "status").stdout)[0]["repo"], "web")
        self.assertEqual(
            run(
                "pr_recheck.py", "backfill", "--repo", "cloud", "--mode", "internal", "33"
            ).returncode,
            0,
        )
        self.assertEqual(len(json.loads(run("pr_recheck.py", "status").stdout)), 2)

    def test_last_push_replaces_one_job_and_stale_worker_cannot_ack(self):
        queue.enqueue("app", 819, "opened")
        queue.enqueue("app", 819, "pushed")
        self.assertTrue(queue.ready())
        old = queue.claim()
        self.assertEqual(old["event"], "pushed")
        queue.enqueue("app", 819, "comment")
        with self.assertRaises(ValueError):
            queue.release(old["claim"], "clean")
        with self.assertRaises(ValueError):
            queue.check_publication("app", 819, old["claim"], "review", old["head_sha"])
        self.assertEqual(queue.claim()["event"], "comment")
        self.assertIsNone(queue.reserve())

    def test_concurrent_consumers_limit_and_crash_recovery(self):
        for repo in ("app", "web", "cloud"):
            queue.enqueue(repo, 819, "opened")
        with ThreadPoolExecutor(max_workers=6) as pool:
            jobs = [x for x in pool.map(lambda _: queue.reserve(), range(6)) if x]
        self.assertEqual(len(jobs), 2)
        self.assertEqual(len({x["repo"] for x in jobs}), 2)
        self.assertEqual(queue.main(["ready"]), 1)
        self.now += queue.LEASE
        self.assertEqual(queue.main(["ready"]), 0)
        with self.assertRaises(ValueError):
            queue.release(jobs[0]["token"], "clean")
        self.assertNotEqual(queue.reserve()["token"], jobs[0]["token"])

    def test_same_head_edit_from_red_to_green_needs_no_push_or_delay(self):
        queue.enqueue("app", 819, "opened")
        for state in ("draft", "missing", "pending", "failure", "cancelled", "skipped"):
            self.lint.return_value = state
            self.assertFalse(queue.ready())
            self.assertEqual(queue.claim()["reason"], "pr_lint_" + state)
        self.lint.return_value = "success"
        self.assertTrue(queue.ready())
        self.assertEqual(queue.claim()["action"], "proceed")

    def test_red_or_inaccessible_pr_does_not_block_other_ready_prs(self):
        for number in (819, 820, 821):
            queue.enqueue("app", number, "opened")
        self.read.side_effect = lambda repo, path: dict(
            self.payload, number=int(path.split("/")[1])
        )

        def gate(repo, pr):
            if pr["number"] == 819:
                raise common.GhCommandError([], 1)
            return "failure" if pr["number"] == 820 else "success"

        self.lint.side_effect = gate
        self.fetch.return_value = dict(self.payload, number=821)
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertTrue(queue.ready())
            self.assertEqual(queue.claim()["number"], 821)
            self.assertFalse(queue.ready())
        self.lint.side_effect = None
        self.assertTrue(queue.ready())

    def test_recheck_when_claiming_and_publishing_even_on_same_sha(self):
        queue.enqueue("app", 819, "opened")
        self.assertTrue(queue.ready())
        self.lint.return_value = "pending"
        self.assertEqual(queue.claim()["action"], "defer")
        self.lint.return_value = "success"
        job = queue.claim()
        self.lint.return_value = "failure"
        with self.assertRaisesRegex(ValueError, "no longer eligible"):
            queue.check_publication("app", 819, job["claim"], "review", job["head_sha"])

    def test_sync_has_safe_baseline_and_detects_new_pr_ready_and_new_head(self):
        prs = [dict(self.payload, number=815), dict(self.payload, draft=True)]
        self.pulls.side_effect = lambda repo: prs if repo == "app" else []
        self.assertFalse(queue.ready(sync=True))
        self.assertEqual(queue.claim()["action"], "idle")
        prs[1]["draft"] = False
        self.assertTrue(queue.ready(sync=True))
        job = queue.claim()
        self.assertEqual(job["number"], 819)
        self.assertFalse(queue.ready(sync=True))
        queue.release(job["claim"], "clean")
        self.assertFalse(queue.ready(sync=True))
        prs[1]["head"] = {"sha": "d" * 40}
        self.assertTrue(queue.ready(sync=True))
        self.assertEqual(queue.reserve()["event"], "pushed")
        prs.extend(
            [
                dict(self.payload, number=820, author_association="OWNER"),
                dict(self.payload, number=821),
            ]
        )
        self.assertTrue(queue.ready(sync=True))
        self.assertEqual(queue.reserve()["number"], 821)

    def test_sync_recovers_after_api_error_without_replaying_old_heads(self):
        self.pulls.return_value = [self.payload]
        queue.sync_repo("app")
        self.pulls.side_effect = common.GhCommandError([], 1)
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertFalse(queue.ready(sync=True))
        self.pulls.side_effect = None
        queue.sync_repo("app")
        self.assertEqual(queue.claim()["action"], "idle")

    def test_new_event_during_probe_cannot_be_overwritten(self):
        queue.enqueue("app", 819, "opened")

        def push(*args):
            self.now += 1
            queue.enqueue("app", 819, "pushed")
            return "success"

        self.lint.side_effect = push
        self.assertFalse(queue.ready())
        self.lint.side_effect = None
        self.assertTrue(queue.ready())
        self.assertEqual(queue.claim()["event"], "pushed")

    def test_single_pr_and_inbox_check_lint_but_issues_do_not(self):
        self.lint.return_value = "failure"
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(
                precheck.main(["--repo", "app", "--number", "819", "--type", "pr"]), 11
            )
        with patch.object(precheck, "run_gh", return_value=[dict(self.payload, pull_request={})]):
            self.assertEqual(precheck.scan_inbox("app")["counts"]["defer"], 1)
        self.assertEqual(self.cli("--type", "issue")[0], 0)
        self.assertEqual(self.lint.call_count, 2)

    def test_closed_takeover_and_owner_do_not_reach_review(self):
        for payload, ignored, reason in [
            ({"state": "closed"}, set(), "pr_closed_or_merged"),
            ({"merged": True}, set(), "pr_closed_or_merged"),
            ({"author_association": "OWNER"}, set(), "maintainer_or_bot"),
            ({}, {("app", "pr", 819)}, "maintainer_takeover"),
        ]:
            with self.subTest(reason=reason):
                queue.enqueue("app", 819, "opened")
                self.ignored.return_value = ignored
                self.fetch.return_value = dict(self.payload, **payload)
                self.assertEqual(queue.claim()["reason"], reason)
                self.assertEqual(queue.main(["ready"]), 1)

    def test_transient_failure_keeps_job(self):
        queue.enqueue("app", 819, "opened")
        self.fetch.side_effect = TimeoutError
        with self.assertRaises(TimeoutError):
            queue.claim()
        self.assertEqual(queue.main(["ready"]), 1)
        self.now += queue.RETRY
        self.fetch.side_effect = None
        self.assertEqual(queue.claim()["action"], "proceed")

    def take(self, mode="review-only"):
        queue.enqueue("app", 819, "opened", mode=mode)
        return queue.claim()

    def test_backfill_cannot_duplicate_claim_or_publish_in_internal_mode(self):
        job = self.take("internal")
        self.assertEqual(
            queue.enqueue("app", 819, "opened", mode="review-only")["action"], "exists"
        )
        for token in (None, job["claim"]):
            with self.assertRaises(ValueError):
                queue.check_publication("app", 819, token, "review", job["head_sha"])
        queue.release(job["claim"], "clean")
        self.assertEqual(self.take(), {"action": "idle"})

    def test_handoff_blocks_auto_review(self):
        self.payload["reviews"] = [{"body": common.AI_REVIEW_SIGNATURE}] * 2
        job = self.take()
        self.assertEqual(job["action"], "escalate_human")
        with self.assertRaises(ValueError):
            queue.check_publication("app", 819, job["claim"], "review", job["head_sha"])

    def test_new_activity_preserves_backfill_scope_and_prioritizes_new_pr(self):
        queue.enqueue("app", 819, "opened", mode="review-only")
        result = queue.enqueue("app", 819, "pushed")
        self.assertEqual(result["mode"], "review-only")
        self.now += 1
        queue.enqueue("web", 31, "opened")
        self.assertEqual(queue.reserve()["repo"], "web")
        self.assertEqual(queue.reserve()["mode"], "review-only")

    def test_takeover_and_push_during_final_check_stop_publication(self):
        job = self.take()
        self.ignored.return_value = {("app", "pr", 819)}
        with self.assertRaises(ValueError):
            queue.check_publication("app", 819, job["claim"], "review", job["head_sha"])
        self.ignored.return_value = set()

        def race(*args):
            queue.enqueue("app", 819, "pushed")
            return self.payload

        self.fetch.side_effect = race
        with self.assertRaisesRegex(ValueError, "updated during"):
            queue.check_publication("app", 819, job["claim"], "review", job["head_sha"])
        self.assertEqual(queue.main(["ready"]), 0)

    def test_unrelated_issue_does_not_need_a_claim(self):
        self.take()
        self.assertIsNone(queue.check_publication("cloud", 819, None, "comment", None))
        self.assertIsNone(queue.check_publication("app", 820, None, "labels", None))
        self.fetch.assert_called_once()

    def test_backfill_cannot_close_or_post_on_changed_head(self):
        job = self.take()
        for action in ("close", "labels", "comment"):
            with self.assertRaises(ValueError):
                queue.check_publication("app", 819, job["claim"], action, job["head_sha"])
        self.payload["head_sha"] = "b" * 40
        for sha in (job["head_sha"], self.payload["head_sha"], None):
            with self.assertRaises(ValueError):
                queue.check_publication("app", 819, job["claim"], "review", sha)

    def test_review_payload_pins_commit_and_old_claim_cannot_repeat(self):
        job = self.take()
        draft = self.root / "body.md"
        draft.write_text(
            "这里会漏掉跨日记录，请补一个回归用例。\n\n" + common.AI_REVIEW_SIGNATURE,
            encoding="utf-8",
        )
        args = [
            "review",
            "--event",
            "request-changes",
            "--delete-lint-markers",
            "--repo",
            "app",
            "--number",
            "819",
            "--ref",
            job["head_sha"],
            "--apply",
            "--body-file",
            str(draft),
        ]
        with contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(publish.main(args), 2)
        self.github.assert_not_called()
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(publish.main(args + ["--claim", job["claim"]]), 0)
        self.github.assert_called_once()
        call = self.github.call_args
        self.assertEqual(call.kwargs["retries"], 0)
        self.assertEqual(
            json.loads(call.kwargs["input_text"]),
            {"event": "REQUEST_CHANGES", "body": draft.read_text(), "commit_id": job["head_sha"]},
        )
        self.payload["reviews"] = [
            {
                "commit_id": job["head_sha"],
                "user": {"login": "TNT-Likely"},
                "state": "CHANGES_REQUESTED",
                "body": common.AI_REVIEW_SIGNATURE,
            }
        ]
        self.now += queue.LEASE
        self.assertEqual(queue.claim()["reason"], "already_reviewed")
        self.assertEqual(queue.main(["ready"]), 1)
        self.github.assert_called_once()
