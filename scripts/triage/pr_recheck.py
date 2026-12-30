#!/usr/bin/env python3
"""Durable PR Lint review queue for Orca PR events. Never publishes to GitHub."""

from __future__ import annotations

import argparse
import json
import secrets
import sqlite3
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage import common, pr_lint_gate, precheck
else:
    from . import common, pr_lint_gate, precheck

DB = common.STATE_DIR / "pr-rechecks.sqlite3"
MAX_ACTIVE = 2
LEASE = 60 * 60
RETRY = 5 * 60
OUTCOMES = ("reviewed", "clean", "needs-info", "handoff", "closed", "retry", "findings")


def connect():
    DB.parent.mkdir(parents=True, exist_ok=True)
    if not DB.exists():
        DB.touch(mode=0o600, exist_ok=True)
    db = sqlite3.connect(DB, timeout=10)
    db.row_factory = sqlite3.Row
    db.execute("BEGIN IMMEDIATE")
    db.execute("""
        CREATE TABLE IF NOT EXISTS jobs (
            repo TEXT NOT NULL, number INTEGER NOT NULL, event TEXT NOT NULL,
            mode TEXT NOT NULL, due REAL NOT NULL, token TEXT UNIQUE,
            expires REAL NOT NULL DEFAULT 0, head TEXT, outcome TEXT,
            PRIMARY KEY (repo, number)
        )
    """)
    if "lint" not in {row["name"] for row in db.execute("PRAGMA table_info(jobs)")}:
        db.execute("ALTER TABLE jobs ADD COLUMN lint TEXT")
    db.execute("CREATE TABLE IF NOT EXISTS watched (repo TEXT PRIMARY KEY, heads TEXT NOT NULL)")
    db.commit()
    return db


def enqueue(repo, number, event, *, mode="normal"):
    """New activity supersedes a lease. Backfill must never overwrite a live event."""
    repo = common.normalize_repo_key(repo)
    if number <= 0:
        raise ValueError("PR number must be positive")
    with closing(connect()) as db, db:
        return save_job(db, repo, number, event, mode)


def save_job(db, repo, number, event, mode):
    cur = db.execute(
        """
        INSERT INTO jobs(repo, number, event, mode, due) VALUES(?,?,?,?,?)
        ON CONFLICT(repo, number) DO UPDATE SET
            event=excluded.event, due=excluded.due,
            token=NULL, expires=0, head=NULL, outcome=NULL, lint=NULL
        WHERE excluded.mode='normal'
        """,
        (repo, number, event, mode, time.time()),
    )
    saved = db.execute(
        "SELECT due,mode FROM jobs WHERE repo=? AND number=?", (repo, number)
    ).fetchone()
    return {
        "repo": repo,
        "number": number,
        "action": "queued" if cur.rowcount else "exists",
        "due": saved["due"],
        "mode": saved["mode"],
    }


def sync_repo(repo):
    """Track new heads without waking Claude on every opened/pushed webhook."""
    pulls = {pr["number"]: pr for pr in pr_lint_gate.open_pulls(repo)}
    heads = {
        str(n): pr["head"]["sha"]
        for n, pr in pulls.items()
        if not pr["draft"] and not common.is_maintainer_or_bot(*precheck._extract_actor(pr))
    }
    with closing(connect()) as db, db:
        db.execute("BEGIN IMMEDIATE")
        row = db.execute("SELECT heads FROM watched WHERE repo=?", (repo,)).fetchone()
        # The first snapshot is a baseline, never permission to backfill old PRs.
        previous = json.loads(row["heads"]) if row else heads
        for key, sha in heads.items():
            if previous.get(key) != sha:
                save_job(db, repo, int(key), "pushed" if key in previous else "opened", "normal")
        if not row or previous != heads:
            db.execute("INSERT OR REPLACE INTO watched VALUES(?,?)", (repo, json.dumps(heads)))
    return pulls


def probe(job, snapshots, ignored):
    """Perform only cheap, read-only checks before scheduling a model run."""
    repo, number = job["repo"], job["number"]
    try:
        pr = snapshots.get(repo, {}).get(number) or pr_lint_gate.read(repo, f"pulls/{number}")
        verdict = precheck.evaluate_precheck(
            dict(pr, repo=repo, comments=[], reviews=[]),
            item_type="pr",
            event=job["event"],
            ignored_items=ignored,
        )
        if verdict["action"] == "skip":
            return None, verdict["reason"]
        return pr_lint_gate.check(repo, pr), None
    except common.GhCommandError as exc:
        print(f"{repo}#{number} PR Lint lookup failed ({exc.returncode})", file=sys.stderr)
        return "unavailable", None


def ready(*, sync=False):
    """Check a bounded batch. A red check must never block another PR."""
    snapshots = {}
    with ThreadPoolExecutor(max_workers=3) as pool:
        if sync:
            pending = {key: pool.submit(sync_repo, key) for key in common.REPOS}
            for repo, future in pending.items():
                try:
                    snapshots[repo] = future.result()
                except common.GhCommandError as exc:
                    print(f"{repo} PR sync failed ({exc.returncode})", file=sys.stderr)
        with closing(connect()) as db:
            now = time.time()
            jobs = db.execute(
                """
                SELECT * FROM jobs WHERE outcome IS NULL AND due<=? AND expires<=?
                  AND (SELECT count(*) FROM jobs WHERE expires>?) < ?
                ORDER BY CASE WHEN lint IS NULL THEN 0 WHEN lint='success' THEN 1 ELSE 2 END,
                         CASE WHEN lint IS NULL THEN mode!='normal' END, due, repo, number
                LIMIT 3
                """,
                (now, now, now, MAX_ACTIVE),
            ).fetchall()
        ignored = common.parse_private_ignored() if jobs else set()
        results = list(pool.map(lambda job: probe(job, snapshots, ignored), jobs))
    found = False
    with closing(connect()) as db, db:
        for job, (lint, outcome) in zip(jobs, results):
            # Do not invalidate a new event or lease arriving during the API request.
            cur = db.execute(
                """
                UPDATE jobs SET lint=?, outcome=?, due=?, expires=0, token=NULL
                WHERE repo=? AND number=? AND due=? AND expires<=? AND outcome IS NULL
                """,
                (lint, outcome, time.time(), job["repo"], job["number"], job["due"], now),
            )
            if cur.rowcount and lint == "success":
                found = True
    return found


def next_job(db, now):
    return db.execute(
        """
        SELECT * FROM jobs WHERE outcome IS NULL AND due<=? AND expires<=?
          AND (SELECT count(*) FROM jobs WHERE expires>?) < ?
        ORDER BY CASE WHEN lint='success' THEN 0 WHEN lint IS NULL THEN 1 ELSE 2 END,
                 mode != 'normal', due, repo, number LIMIT 1
    """,
        (now, now, now, MAX_ACTIVE),
    ).fetchone()


def reserve():
    # Serialize only the local claim. Network requests must not hold a write lock.
    with closing(connect()) as db, db:
        db.execute("BEGIN IMMEDIATE")
        now = time.time()
        job = next_job(db, now)
        if not job:
            return None
        token = secrets.token_hex(16)
        db.execute(
            "UPDATE jobs SET token=?, expires=? WHERE repo=? AND number=?",
            (token, now + LEASE, job["repo"], job["number"]),
        )
        return dict(job, token=token)


def release(token, outcome, delay=None, *, lint=None):
    """A superseded or crashed run cannot acknowledge the replacement job."""
    now = time.time()
    if outcome == "retry":
        delay = RETRY
    with closing(connect()) as db, db:
        cur = db.execute(
            """
            UPDATE jobs SET token=NULL, expires=0, outcome=?, due=?, lint=COALESCE(?,lint)
             WHERE token=? AND expires>?
        """,
            (outcome if delay is None else None, now + (delay or 0), lint, token, now),
        )
        if not cur.rowcount:
            raise ValueError("Stale or expired claim")


def evaluate(job):
    repo, number = job["repo"], job["number"]
    payload = precheck.fetch_item_payload(repo, "pr", number)
    result = precheck.live_precheck(
        payload,
        item_type="pr",
        event=job["event"],
        ignored_items=common.parse_private_ignored(),
    )
    return payload, result


def reviewed(payload):
    # Recover safely if the publisher succeeded but the run died before finish.
    return any(
        r.get("commit_id") == payload["head_sha"]
        and (r.get("user") or {}).get("login") in common.MAINTAINER_LOGINS
        and r.get("state") in {"APPROVED", "CHANGES_REQUESTED", "COMMENTED"}
        for r in payload.get("reviews", [])
    )


def claim():
    job = reserve()
    if not job:
        return {"action": "idle"}
    token = job["token"]
    try:
        payload, verdict = evaluate(job)
        head = payload.get("head_sha")
        if verdict["action"] != "skip" and not head:
            raise ValueError("Missing PR head")
    except Exception:
        release(token, "retry")
        raise

    if verdict["action"] == "skip":
        release(token, verdict["reason"])
    elif payload["draft"] or verdict["action"] == "defer":
        lint = "draft" if payload["draft"] else verdict["pr_lint"]
        release(token, "defer", 0, lint=lint)
        verdict.update(action="defer", reason=f"pr_lint_{lint}")
    elif verdict["action"] == "proceed" and job["event"] != "comment" and reviewed(payload):
        release(token, "already_reviewed")
        verdict.update(action="skip", reason="already_reviewed")
    else:
        with closing(connect()) as db, db:
            cur = db.execute(
                "UPDATE jobs SET head=?, lint=? WHERE token=? AND expires>?",
                (head, verdict.get("pr_lint"), token, time.time()),
            )
            if not cur.rowcount:
                return {"action": "skip", "reason": "superseded"}
        verdict.update(claim=token, head_sha=head, mode=job["mode"])
    verdict.pop("exit_code", None)
    return verdict


def check_publication(repo, number, token, command, ref):
    """No bypass by dropping --claim from a pending PR's publish command."""
    if not token and not DB.exists():
        return
    with closing(connect()) as db:
        job = db.execute(
            "SELECT * FROM jobs WHERE repo=? AND number=? AND outcome IS NULL", (repo, number)
        ).fetchone()
        if not job and not token:
            return
        if not token or not job or job["token"] != token or job["expires"] <= time.time():
            raise ValueError("Missing or stale PR claim")
        if job["mode"] == "internal" or (job["mode"] == "review-only" and command != "review"):
            raise ValueError("Backfill policy forbids this action")
        if not job["head"] or ref != job["head"]:
            raise ValueError("Use --ref with the full claimed head SHA")
        payload, verdict = evaluate(job)
        if (
            payload["head_sha"] != ref
            or payload["draft"]
            or verdict["action"] != "proceed"
            or (command == "review" and reviewed(payload))
        ):
            raise ValueError("PR changed or no longer eligible. Requeue before publishing")
        if not db.execute(
            "SELECT 1 FROM jobs WHERE token=? AND expires>?", (token, time.time())
        ).fetchone():
            raise ValueError("PR updated during publication check")
        return job["mode"]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    subs = parser.add_subparsers(dest="command", required=True)
    poll = subs.add_parser("ready")
    poll.add_argument(
        "--sync", action="store_true", help="Discover new external PR heads in all repos"
    )
    for name in ("claim", "status"):
        subs.add_parser(name)
    backfill = subs.add_parser("backfill", help="Queue explicitly selected PR numbers once")
    backfill.add_argument("--repo", required=True, choices=common.REPOS)
    backfill.add_argument("--mode", required=True, choices=("internal", "review-only"))
    backfill.add_argument("numbers", type=int, nargs="+")
    finish = subs.add_parser("finish")
    finish.add_argument("--claim", required=True)
    finish.add_argument("--outcome", choices=OUTCOMES, required=True)
    args = parser.parse_args(argv)
    if args.command == "ready":
        if not args.sync and not DB.exists():
            return 1
        return 0 if ready(sync=args.sync) else 1
    if args.command == "status":
        with closing(connect()) as db:
            common.print_json(
                [
                    dict(row)
                    for row in db.execute(
                        "SELECT repo,number,event,mode,due,expires,head,lint,outcome FROM jobs ORDER BY due"
                    )
                ]
            )
    elif args.command == "backfill":
        common.print_json([enqueue(args.repo, n, "opened", mode=args.mode) for n in args.numbers])
    elif args.command == "claim":
        common.print_json(claim())
    else:
        release(args.claim, args.outcome)
        common.print_json({"outcome": args.outcome})
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, common.GhCommandError, sqlite3.Error) as exc:
        print(f"PR queue error: {exc}", file=sys.stderr)
        sys.exit(2)
