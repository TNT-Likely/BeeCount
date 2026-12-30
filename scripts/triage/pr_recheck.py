#!/usr/bin/env python3
"""Durable quiet-period queue for Orca PR events. Never publishes to GitHub."""

from __future__ import annotations

import argparse
import secrets
import sqlite3
import sys
import time
from contextlib import closing
from pathlib import Path

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage import common, precheck
else:
    from . import common, precheck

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
    db.execute("""
        CREATE TABLE IF NOT EXISTS jobs (
            repo TEXT NOT NULL, number INTEGER NOT NULL, event TEXT NOT NULL,
            mode TEXT NOT NULL, due REAL NOT NULL, token TEXT UNIQUE,
            expires REAL NOT NULL DEFAULT 0, head TEXT, outcome TEXT,
            PRIMARY KEY (repo, number)
        )
    """)
    return db


def enqueue(repo, number, event, *, mode="normal"):
    """New activity supersedes a lease. Backfill must never overwrite a live event."""
    repo = common.normalize_repo_key(repo)
    if number <= 0:
        raise ValueError("PR number must be positive")
    due = time.time() + (precheck.PR_QUIET_SECONDS if mode == "normal" else 0)
    with closing(connect()) as db, db:
        cur = db.execute(
            """
            INSERT INTO jobs(repo, number, event, mode, due) VALUES(?,?,?,?,?)
            ON CONFLICT(repo, number) DO UPDATE SET
                event=excluded.event, due=excluded.due,
                token=NULL, expires=0, head=NULL, outcome=NULL
            WHERE excluded.mode='normal'
        """,
            (repo, number, event, mode, due),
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


def next_job(db, now):
    return db.execute(
        """
        SELECT * FROM jobs WHERE outcome IS NULL AND due<=? AND expires<=?
          AND (SELECT count(*) FROM jobs WHERE expires>?) < ?
        ORDER BY mode != 'normal', due, repo, number LIMIT 1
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


def release(token, outcome, delay=None):
    """A superseded or crashed run cannot acknowledge the replacement job."""
    now = time.time()
    if outcome == "retry":
        delay = RETRY
    with closing(connect()) as db, db:
        cur = db.execute(
            """
            UPDATE jobs SET token=NULL, expires=0, outcome=?, due=?
             WHERE token=? AND expires>?
        """,
            (outcome if delay is None else None, now + (delay or 0), token, now),
        )
        if not cur.rowcount:
            raise ValueError("Stale or expired claim")


def evaluate(job):
    repo, number = job["repo"], job["number"]
    payload = precheck.fetch_item_payload(repo, "pr", number)
    result = precheck.evaluate_precheck(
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
    elif payload["draft"]:
        # A ready-for-review event isn't available on every connector.
        release(token, "draft", 1800)
        verdict.update(action="defer", reason="draft", wait_seconds=1800)
    elif verdict["action"] == "defer":
        release(token, "defer", verdict["wait_seconds"])
    elif verdict["action"] == "proceed" and job["event"] != "comment" and reviewed(payload):
        release(token, "already_reviewed")
        verdict.update(action="skip", reason="already_reviewed")
    else:
        with closing(connect()) as db, db:
            cur = db.execute(
                "UPDATE jobs SET head=? WHERE token=? AND expires>?", (head, token, time.time())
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
    for name in ("ready", "claim", "status"):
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
        if not DB.exists():
            return 1
        with closing(connect()) as db:
            return 0 if next_job(db, time.time()) else 1
    if args.command == "status":
        with closing(connect()) as db:
            common.print_json(
                [
                    dict(row)
                    for row in db.execute(
                        "SELECT repo,number,event,mode,due,expires,head,outcome FROM jobs ORDER BY due"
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
