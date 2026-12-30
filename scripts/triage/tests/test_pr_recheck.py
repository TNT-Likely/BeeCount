"""Exercise event delivery, restart recovery and the publisher without GitHub writes."""

from __future__ import annotations

import contextlib
import io
import json
import os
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
from triage import common, precheck, publish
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
        self.assertEqual(queue.main(["ready"]), 1)
        self.now += 239
        self.assertEqual(queue.claim(), {"action": "idle"})
        self.now += 1
        self.assertEqual(queue.main(["ready"]), 0)
        self.assertEqual(queue.claim()["action"], "proceed")
        self.assertEqual(queue.main(["ready"]), 1)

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
        self.assertEqual(run("pr_recheck.py", "ready").returncode, 0)

    def test_last_push_delays_one_job_and_stale_worker_cannot_ack(self):
        queue.enqueue("app", 819, "opened")
        self.now += 221
        queue.enqueue("app", 819, "pushed")
        self.now += 239
        self.assertEqual(queue.main(["ready"]), 1)
        self.now += 1
        old = queue.claim()
        self.assertEqual(old["event"], "pushed")
        queue.enqueue("app", 819, "comment")
        with self.assertRaises(ValueError):
            queue.release(old["claim"], "clean")
        with self.assertRaises(ValueError):
            queue.check_publication("app", 819, old["claim"], "review", old["head_sha"])
        self.now += 240
        self.assertEqual(queue.claim()["event"], "comment")
        self.assertIsNone(queue.reserve())

    def test_concurrent_consumers_limit_and_crash_recovery(self):
        for repo in ("app", "web", "cloud"):
            queue.enqueue(repo, 819, "opened")
        self.now += 240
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

    def test_remote_changes_and_draft_delay_until_stable(self):
        queue.enqueue("app", 819, "opened")
        self.now += 240
        self.payload["updated_at"] = datetime.fromtimestamp(self.now - 20, timezone.utc).isoformat()
        self.assertEqual(queue.claim()["wait_seconds"], 220)
        self.now += 220
        self.payload["draft"] = True
        self.assertEqual(queue.claim()["reason"], "draft")
        self.assertEqual(queue.main(["ready"]), 1)
        self.payload["draft"] = False
        self.now += 1800
        self.assertEqual(queue.claim()["action"], "proceed")

    def test_closed_takeover_and_owner_do_not_reach_review(self):
        for payload, ignored, reason in [
            ({"state": "closed"}, set(), "pr_closed_or_merged"),
            ({"merged": True}, set(), "pr_closed_or_merged"),
            ({"author_association": "OWNER"}, set(), "maintainer_or_bot"),
            ({}, {("app", "pr", 819)}, "maintainer_takeover"),
        ]:
            with self.subTest(reason=reason):
                queue.enqueue("app", 819, "opened")
                self.now += 240
                self.ignored.return_value = ignored
                self.fetch.return_value = dict(self.payload, **payload)
                self.assertEqual(queue.claim()["reason"], reason)
                self.assertEqual(queue.main(["ready"]), 1)

    def test_transient_failure_keeps_job(self):
        queue.enqueue("app", 819, "opened")
        self.now += 240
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
        self.now += 240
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
        self.assertEqual(queue.main(["ready"]), 1)
        self.now += 240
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
