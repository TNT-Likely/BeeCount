#!/usr/bin/env python3
"""Deterministic precheck gate and inbox scanner for BeeCount Issues and PRs."""

from __future__ import annotations

import argparse
import math
import re
import sys
from datetime import datetime
from pathlib import Path
from typing import Any, Dict, List, Mapping, Optional, Sequence, Set, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage import pr_lint_gate
    from triage.common import (
        AI_REVIEW_SIGNATURE,
        GhCommandError,
        get_repo,
        is_maintainer_or_bot,
        normalize_repo_key,
        parse_iso8601,
        parse_private_ignored,
        print_json,
        run_gh,
        utc_now,
    )
else:
    from . import pr_lint_gate
    from .common import (
        AI_REVIEW_SIGNATURE,
        GhCommandError,
        get_repo,
        is_maintainer_or_bot,
        normalize_repo_key,
        parse_iso8601,
        parse_private_ignored,
        print_json,
        run_gh,
        utc_now,
    )

EXIT_PROCEED = 0
EXIT_SKIP = 10
EXIT_DEFER = 11

HUMAN_REQUEST_RE = re.compile(
    r"真人|人工看一下|人工看看|跟\s*ai\s*对接太累|不要\s*ai|别用\s*ai",
    re.IGNORECASE,
)

TRIAGED_ISSUE_LABELS = frozenset(
    {
        "reproduced",
        "accepted",
        "needs-discussion",
        "needs-design",
        "needs-repro",
        "p0",
        "p1",
        "p2",
        "p3",
        "s1",
        "s2",
        "s3",
        "s4",
        "wontfix",
        "duplicate",
        "invalid",
        "donation",
    }
)

ISSUE_VAGUE_TITLE_PATTERNS = (
    re.compile(r"^(?:\[[^\]]*\]\s*)+$"),
    re.compile(
        r"^\[[^\]]*\]\s*(?:bug|help|docs|问题|求助|疑问|issue|hi|hello)\s*\.?\??\s*$",
        re.IGNORECASE,
    ),
    re.compile(
        r"^(?:bug|help|docs|问题|求助|疑问|求帮忙|有问题|hi|hello)\s*\.?\??\s*$",
        re.IGNORECASE,
    ),
    re.compile(r"^\?+$"),
    re.compile(r"^!+$"),
)


def evaluate_issue_lint(
    title: str,
    body: Optional[str] = None,
    labels: Sequence[str] = (),
) -> List[Dict[str, str]]:
    """Deterministic issue quality gate matching GitHub Actions Issue Lint."""
    labels_lower = {str(lb).strip().lower() for lb in labels}
    clean_title = (title or "").strip()
    if "donation" in labels_lower or re.match(r"^\[donation\]", clean_title, re.IGNORECASE):
        return []

    problems: List[Dict[str, str]] = []
    if len(clean_title) < 14:
        problems.append(
            {
                "code": "title_too_short",
                "message": "标题太短（至少 14 个字符，含 [Bug]/[Feature] 前缀），请写清楚具体问题。",
            }
        )
    if any(pat.search(clean_title) for pat in ISSUE_VAGUE_TITLE_PATTERNS):
        problems.append(
            {
                "code": "title_vague",
                "message": "标题仅有模板前缀或空词（如 [Bug] / 问题 / 求助），请补充一句话具体描述。",
            }
        )

    if body is not None:
        stripped = body
        stripped = re.sub(r"<!--[\s\S]*?-->", "", stripped)
        stripped = re.sub(r"```[a-z0-9_-]*\s*```", "", stripped, flags=re.IGNORECASE)
        stripped = re.sub(r"_No response_", "", stripped, flags=re.IGNORECASE)
        stripped = re.sub(r"^\s*#{1,6}\s+.*$", "", stripped, flags=re.MULTILINE)
        stripped = re.sub(r"^\s*[-*+]\s*\[[ xX]\][^\n]*$", "", stripped, flags=re.MULTILINE)
        stripped = re.sub(r"^\s*[0-9]+\.\s*$", "", stripped, flags=re.MULTILINE)
        stripped = re.sub(r"^\s*[-*+]\s*$", "", stripped, flags=re.MULTILINE)
        stripped = re.sub(r"\s+", "", stripped).strip()
        if len(stripped) < 40:
            problems.append(
                {
                    "code": "body_too_short",
                    "message": "正文有效内容过少（去除模板占位后不足 40 字），请按模板补充复现步骤与预期/实际行为。",
                }
            )

    return problems


def _extract_actor(obj: Optional[Mapping[str, Any]]) -> Tuple[Optional[str], Optional[str], Optional[str]]:
    """Return (login, author_association, user_type) from a GitHub issue/PR/comment object."""
    if not obj:
        return None, None, None
    user = obj.get("user") or obj.get("author") or {}
    if isinstance(user, str):
        login = user
        user_type = None
    else:
        login = user.get("login")
        user_type = user.get("type")
    assoc = obj.get("author_association")
    return login, assoc, user_type


def _extract_label_names(raw_labels: Sequence[Any]) -> List[str]:
    names: List[str] = []
    for item in raw_labels or ():
        if isinstance(item, str):
            names.append(item)
        elif isinstance(item, Mapping) and item.get("name"):
            names.append(str(item["name"]))
    return names


def _count_ai_reviews(reviews: Sequence[Mapping[str, Any]]) -> int:
    count = 0
    for rev in reviews or ():
        body = str(rev.get("body") or "")
        if AI_REVIEW_SIGNATURE in body:
            count += 1
    return count


def _author_requested_human(
    author_login: Optional[str],
    comments: Sequence[Mapping[str, Any]],
    reviews: Sequence[Mapping[str, Any]],
) -> Optional[str]:
    """Return matching snippet if PR author requested human review."""
    author_low = (author_login or "").strip().lower()
    for entry in list(comments or ()) + list(reviews or ()):
        login, assoc, user_type = _extract_actor(entry)
        if is_maintainer_or_bot(login, assoc, user_type):
            continue
        if author_low and login and login.strip().lower() != author_low:
            continue
        body = str(entry.get("body") or "")
        match = HUMAN_REQUEST_RE.search(body)
        if match:
            return match.group(0)
    return None


def _latest_activity_time(payload: Mapping[str, Any]) -> Optional[datetime]:
    candidates: List[datetime] = []
    for key in ("updated_at", "pr_updated_at", "latest_commit_at", "created_at"):
        dt = parse_iso8601(payload.get(key))
        if dt is not None:
            candidates.append(dt)
    for comment in payload.get("comments") or ():
        for key in ("updated_at", "created_at"):
            dt = parse_iso8601(comment.get(key))
            if dt is not None:
                candidates.append(dt)
    if not candidates:
        return None
    return max(candidates)


def evaluate_precheck(
    payload: Mapping[str, Any],
    *,
    item_type: str,
    event: str = "opened",
    debounce_seconds: int = 0,
    ignored_items: Optional[Set[Tuple[str, str, int]]] = None,
    now: Optional[datetime] = None,
) -> Dict[str, Any]:
    """Pure, unit-testable precheck evaluator for an Issue or PR payload."""
    repo_key = normalize_repo_key(str(payload.get("repo", "app")))
    norm_type = item_type.strip().lower()
    if norm_type not in {"issue", "pr"}:
        raise ValueError(f"Unsupported item_type: {item_type!r}")
    number = int(payload.get("number", 0))
    state = str(payload.get("state", "open")).strip().lower()
    merged = bool(payload.get("merged", False))
    labels = _extract_label_names(payload.get("labels") or ())
    labels_lower = {lb.lower() for lb in labels}
    comments = list(payload.get("comments") or ())
    reviews = list(payload.get("reviews") or ())
    ai_review_rounds = _count_ai_reviews(reviews) if norm_type == "pr" else 0

    base_result: Dict[str, Any] = {
        "repo": repo_key,
        "type": norm_type,
        "number": number,
        "event": event,
        "state": state,
        "labels": labels,
        "ai_review_rounds": ai_review_rounds,
    }

    def _res(action: str, reason: str, exit_code: int, **extra: Any) -> Dict[str, Any]:
        out = dict(base_result)
        out.update({"action": action, "reason": reason, "exit_code": exit_code})
        out.update(extra)
        return out

    # 1. Maintainer or bot authored item
    author_login, author_assoc, author_type = _extract_actor(payload)
    if is_maintainer_or_bot(author_login, author_assoc, author_type):
        return _res("skip", "maintainer_or_bot", EXIT_SKIP, author=author_login)

    # 2. On comment event, skip maintainer/collaborator/bot comments
    latest_comment = payload.get("latest_comment")
    if latest_comment is None and comments:
        latest_comment = comments[-1]
    if event == "comment" and latest_comment is not None:
        c_login, c_assoc, c_type = _extract_actor(latest_comment)
        if is_maintainer_or_bot(c_login, c_assoc, c_type):
            return _res(
                "skip",
                "maintainer_or_bot_comment",
                EXIT_SKIP,
                comment_author=c_login,
            )

    # 3. Maintainer takeover in private-decisions.md / decisions.md Section 四
    ignored = ignored_items if ignored_items is not None else set()
    if (repo_key, norm_type, number) in ignored:
        return _res("skip", "maintainer_takeover", EXIT_SKIP)

    # 4. Closed / merged checks
    if norm_type == "pr":
        if state != "open" or merged:
            return _res("skip", "pr_closed_or_merged", EXIT_SKIP)
    else:
        if state != "open":
            # Allow comment on a closed duplicate issue from non-maintainer/non-bot
            # so objections to duplicate closure can be reviewed.
            allow_duplicate_objection = (
                event == "comment"
                and "duplicate" in labels_lower
                and latest_comment is not None
                and not is_maintainer_or_bot(*_extract_actor(latest_comment))
            )
            if not allow_duplicate_objection:
                return _res("skip", "issue_closed", EXIT_SKIP)

    # 5. Issue waiting on needs-info & deterministic issue lint gate
    if norm_type == "issue":
        if "needs-info" in labels_lower:
            if event == "opened":
                return _res("skip", "waiting_needs_info", EXIT_SKIP)
            if latest_comment is None or is_maintainer_or_bot(*_extract_actor(latest_comment)):
                return _res("skip", "waiting_needs_info", EXIT_SKIP)

        if state == "open" and "title" in payload and not (labels_lower & TRIAGED_ISSUE_LABELS):
            lint_problems = evaluate_issue_lint(
                str(payload.get("title") or ""),
                str(payload.get("body") or "") if "body" in payload else None,
                labels,
            )
            if lint_problems:
                return _res(
                    "needs_info",
                    "issue_lint_failed",
                    EXIT_PROCEED,
                    issue_lint_problems=lint_problems,
                )
            if "needs-info" in labels_lower:
                return _res("proceed", "needs_info_resolved", EXIT_PROCEED)

    # 6. PR-specific escalations and debounce
    if norm_type == "pr":
        human_match = _author_requested_human(author_login, comments, reviews)
        if human_match is not None:
            return _res(
                "escalate_human",
                "author_requested_human",
                EXIT_PROCEED,
                matched_phrase=human_match,
            )

        if ai_review_rounds >= 2:
            return _res(
                "escalate_human",
                "max_ai_review_rounds_reached",
                EXIT_PROCEED,
            )

        if debounce_seconds > 0:
            current_time = now or utc_now()
            latest_ts = _latest_activity_time(payload)
            if latest_ts is not None:
                elapsed = (current_time - latest_ts).total_seconds()
                if elapsed < debounce_seconds:
                    wait_seconds = max(1, int(math.ceil(debounce_seconds - elapsed)))
                    return _res(
                        "defer",
                        "debounce_active",
                        EXIT_DEFER,
                        wait_seconds=wait_seconds,
                        elapsed_seconds=max(0, int(elapsed)),
                        latest_activity_at=latest_ts.isoformat().replace("+00:00", "Z"),
                    )

    # 7. Proceed
    return _res("proceed", "ok", EXIT_PROCEED)


def fetch_item_payload(
    repo_key: str, item_type: str, number: int
) -> Dict[str, Any]:
    """Fetch issue/PR metadata, comments, and PR reviews via `gh api`."""
    cfg = get_repo(repo_key)
    issue_data = run_gh(
        ["api", f"repos/{cfg.github}/issues/{number}"],
        parse_json=True,
    )
    if item_type == "issue" and "pull_request" in issue_data:
        raise ValueError(
            f"{cfg.github}#{number} is a Pull Request, not an Issue; re-run with --type pr"
        )
    comments = run_gh(
        ["api", "--paginate", f"repos/{cfg.github}/issues/{number}/comments"],
        parse_json=True,
    ) or []

    payload: Dict[str, Any] = {
        "repo": cfg.key,
        "number": number,
        "title": issue_data.get("title", ""),
        "body": issue_data.get("body") or "",
        "html_url": issue_data.get("html_url", ""),
        "state": issue_data.get("state", "open"),
        "user": issue_data.get("user") or {},
        "author_association": issue_data.get("author_association"),
        "labels": issue_data.get("labels") or [],
        "created_at": issue_data.get("created_at"),
        "updated_at": issue_data.get("updated_at"),
        "comments": comments,
        "reviews": [],
        "merged": False,
    }

    if item_type == "pr":
        pr_data = run_gh(
            ["api", f"repos/{cfg.github}/pulls/{number}"],
            parse_json=True,
        )
        reviews = run_gh(
            ["api", "--paginate", f"repos/{cfg.github}/pulls/{number}/reviews"],
            parse_json=True,
        ) or []
        commits = run_gh(
            ["api", f"repos/{cfg.github}/pulls/{number}/commits?per_page=100"],
            parse_json=True,
        ) or []

        latest_commit_at: Optional[str] = None
        if commits:
            last_commit = commits[-1].get("commit") or {}
            committer = last_commit.get("committer") or {}
            author_c = last_commit.get("author") or {}
            latest_commit_at = committer.get("date") or author_c.get("date")

        payload["merged"] = bool(pr_data.get("merged", False))
        payload["state"] = pr_data.get("state", payload["state"])
        payload["pr_updated_at"] = pr_data.get("updated_at")
        payload["latest_commit_at"] = latest_commit_at
        payload["reviews"] = reviews
        payload["head"] = pr_data.get("head") or {}
        payload["head_sha"] = payload["head"].get("sha")
        payload["draft"] = bool(pr_data.get("draft", False))

    return payload


def live_precheck(payload, *, item_type, **kwargs):
    """Keep the pure policy checks separate from the GitHub Actions lookup."""
    verdict = evaluate_precheck(payload, item_type=item_type, **kwargs)
    if item_type == "pr" and verdict["action"] == "proceed":
        lint = pr_lint_gate.check(payload["repo"], payload)
        verdict["pr_lint"] = lint
        if lint != "success":
            verdict.update(action="defer", reason=f"pr_lint_{lint}", exit_code=EXIT_DEFER)
    return verdict


def scan_inbox(
    repo_key: str,
    *,
    limit: int = 20,
    debounce_seconds: int = 0,
    ignored_items: Optional[Set[Tuple[str, str, int]]] = None,
) -> Dict[str, Any]:
    """Scan open issues & PRs for a repo and evaluate precheck on each."""
    cfg = get_repo(repo_key)
    ignored = ignored_items if ignored_items is not None else parse_private_ignored()
    items = run_gh(
        [
            "api",
            f"repos/{cfg.github}/issues?state=open&sort=updated&direction=desc&per_page={limit}",
        ],
        parse_json=True,
    ) or []

    results: List[Dict[str, Any]] = []
    counts: Dict[str, int] = {
        "proceed": 0,
        "needs_info": 0,
        "escalate_human": 0,
        "defer": 0,
        "skip": 0,
    }

    for raw in items[:limit]:
        item_type = "pr" if "pull_request" in raw else "issue"
        number = int(raw["number"])

        # Fast-path check before extra API calls for maintainer/bot/takeover items
        prelim_payload: Dict[str, Any] = {
            "repo": cfg.key,
            "number": number,
            "title": raw.get("title", ""),
            "body": raw.get("body") or "",
            "state": raw.get("state", "open"),
            "user": raw.get("user") or {},
            "author_association": raw.get("author_association"),
            "labels": raw.get("labels") or [],
            "created_at": raw.get("created_at"),
            "updated_at": raw.get("updated_at"),
        }
        user_login, user_assoc, user_type = _extract_actor(prelim_payload)
        if is_maintainer_or_bot(user_login, user_assoc, user_type) or (
            cfg.key,
            item_type,
            number,
        ) in ignored:
            verdict = evaluate_precheck(
                prelim_payload,
                item_type=item_type,
                event="opened",
                debounce_seconds=debounce_seconds,
                ignored_items=ignored,
            )
        else:
            full_payload = fetch_item_payload(cfg.key, item_type, number)
            event = "comment" if full_payload.get("comments") else "opened"
            verdict = live_precheck(
                full_payload,
                item_type=item_type,
                event=event,
                debounce_seconds=debounce_seconds,
                ignored_items=ignored,
            )

        verdict["title"] = raw.get("title", "")
        verdict["url"] = raw.get("html_url", "")
        verdict["updated_at"] = raw.get("updated_at", "")
        results.append(verdict)
        counts[verdict["action"]] = counts.get(verdict["action"], 0) + 1

    return {
        "repo": cfg.key,
        "github": cfg.github,
        "scanned": len(results),
        "counts": counts,
        "items": results,
    }


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Deterministic precheck gate and inbox scanner for BeeCount."
    )
    parser.add_argument(
        "--repo", required=True, help="Repository key: app, cloud, or web."
    )
    parser.add_argument(
        "--scan-inbox",
        action="store_true",
        help="Scan open issues & PRs instead of checking a single item.",
    )
    parser.add_argument(
        "--type",
        dest="item_type",
        choices=("issue", "pr"),
        help="Item type for single-item mode.",
    )
    parser.add_argument(
        "--number", type=int, help="Issue or PR number for single-item mode."
    )
    parser.add_argument(
        "--event",
        choices=("opened", "pushed", "comment"),
        default="opened",
        help="Triggering event type (default: opened).",
    )
    parser.add_argument(
        "--debounce-seconds",
        type=int,
        default=0,
        help="Optional manual quiet period in seconds (default: off).",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=20,
        help="Maximum open items to inspect in --scan-inbox mode (default: 20).",
    )
    parser.add_argument("--json", action="store_true", help="Output JSON.")
    parser.add_argument(
        "--queue-pr", action="store_true",
        help="Orca events only: persist a PR until PR Lint passes. Issues still run immediately.",
    )
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        repo_key = normalize_repo_key(args.repo)
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    ignored = parse_private_ignored()

    if args.scan_inbox:
        try:
            report = scan_inbox(
                repo_key,
                limit=args.limit,
                debounce_seconds=args.debounce_seconds,
                ignored_items=ignored,
            )
        except GhCommandError as exc:
            print(f"Error scanning inbox: {exc}", file=sys.stderr)
            return 1
        if args.json:
            print_json(report)
        else:
            print(
                f"Inbox {report['github']}: scanned={report['scanned']} "
                f"counts={report['counts']}"
            )
            for item in report["items"]:
                print(
                    f"  [{item['action']:14s}] {item['type'].upper():5s} "
                    f"#{item['number']} ({item['reason']}) {item['title']}"
                )
        return 0

    if not args.item_type or args.number is None:
        print(
            "Error: single-item mode requires --type issue|pr and --number N "
            "(or pass --scan-inbox).",
            file=sys.stderr,
        )
        return 2

    if args.queue_pr and args.item_type == "pr":
        # Record delivery before any network access. The consumer always runs the
        # full precheck against fresh data, including the private takeover list.
        if __package__ in (None, ""):
            from triage.pr_recheck import enqueue
        else:
            from .pr_recheck import enqueue
        if args.number <= 0:
            print("Error: PR number must be positive.", file=sys.stderr)
            return 2
        print_json(enqueue(repo_key, args.number, args.event))
        return EXIT_DEFER

    try:
        payload = fetch_item_payload(repo_key, args.item_type, args.number)
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2
    except GhCommandError as exc:
        print(f"Error fetching item metadata: {exc}", file=sys.stderr)
        return 1

    try:
        result = live_precheck(
            payload,
            item_type=args.item_type,
            event=args.event,
            debounce_seconds=args.debounce_seconds,
            ignored_items=ignored,
        )
    except GhCommandError as exc:
        print(f"Error checking PR Lint: {exc}", file=sys.stderr)
        return 1

    if args.json:
        print_json(result)
    else:
        extra = ""
        if "wait_seconds" in result:
            extra = f" wait_seconds={result.get('wait_seconds')}"
        elif result["action"] == "escalate_human":
            extra = f" ai_review_rounds={result.get('ai_review_rounds')}"
        elif result["action"] == "needs_info":
            extra = f" problems={len(result.get('issue_lint_problems') or [])}"
        print(
            f"[{result['action']}] {result['repo']} {result['type']} "
            f"#{result['number']} reason={result['reason']}{extra}"
        )

    return int(result["exit_code"])


if __name__ == "__main__":
    raise SystemExit(main())
