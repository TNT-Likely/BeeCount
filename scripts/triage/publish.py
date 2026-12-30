#!/usr/bin/env python3
"""Guarded GitHub publisher for BeeCount triage comments, PR reviews, labels, and closures."""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Set, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage import pr_lint_gate, verify_draft
    from triage.common import (
        LABEL_SPEC,
        PR_LINT_MARKER,
        PRIORITY_LABELS,
        TRACK_LABELS,
        GhCommandError,
        append_audit_log,
        get_repo,
        normalize_repo_key,
        print_json,
        resolve_repo_path,
        run_gh,
    )
else:
    from . import pr_lint_gate, verify_draft
    from .common import (
        LABEL_SPEC,
        PR_LINT_MARKER,
        PRIORITY_LABELS,
        TRACK_LABELS,
        GhCommandError,
        append_audit_log,
        get_repo,
        normalize_repo_key,
        print_json,
        resolve_repo_path,
        run_gh,
    )

_CLOSE_REASON_TO_GH = {
    "duplicate": "duplicate",
    "completed": "completed",
    "wontfix": "not planned",
    "invalid": "not planned",
}


def _split_csv(raw: Optional[str]) -> List[str]:
    if not raw:
        return []
    out: List[str] = []
    for part in raw.split(","):
        token = part.strip()
        if token and token not in out:
            out.append(token)
    return out


def compute_label_plan(
    add: Sequence[str] = (),
    remove: Sequence[str] = (),
    set_grade: Sequence[str] = (),
    *,
    allow_unknown_labels: bool = False,
) -> Tuple[List[str], List[str]]:
    """Compute final sorted (add_labels, remove_labels) applying P*/S* mutual exclusion."""
    add_set: Set[str] = {x.strip() for x in add if x.strip()}
    remove_set: Set[str] = {x.strip() for x in remove if x.strip()}

    if not allow_unknown_labels:
        unknown = sorted(lb for lb in add_set if lb not in LABEL_SPEC)
        if unknown:
            raise ValueError(
                f"Unknown label(s) not in unified LABEL_SPEC: {', '.join(unknown)} "
                "(pass --allow-unknown-labels to override)"
            )

    for grade in set_grade:
        token = grade.strip().upper()
        if token in PRIORITY_LABELS:
            add_set.add(token)
            for other in PRIORITY_LABELS:
                if other != token:
                    remove_set.add(other)
        elif token in TRACK_LABELS:
            add_set.add(token)
            for other in TRACK_LABELS:
                if other != token:
                    remove_set.add(other)
        else:
            raise ValueError(
                f"Invalid grade token {grade!r} (expected one of {PRIORITY_LABELS + TRACK_LABELS})"
            )

    remove_set -= add_set
    return sorted(add_set), sorted(remove_set)


def _read_and_verify_body(
    body_file: Path,
    *,
    mode: str,
    repo_key: str,
    ref: Optional[str] = None,
    repo_path: Optional[Path] = None,
    as_owner: bool = False,
    allow_english: bool = False,
) -> Tuple[str, Dict[str, Any]]:
    text = body_file.read_text(encoding="utf-8")
    resolved_repo_path = repo_path or resolve_repo_path(repo_key)
    verification = verify_draft.verify_draft_text(
        text,
        mode,
        repo_path=resolved_repo_path,
        ref=ref,
        as_owner=as_owner,
        allow_english=allow_english,
    )
    return text, verification


def _find_marker_comments(github_repo: str, number: int, marker: str) -> List[Dict[str, Any]]:
    comments = run_gh(
        ["api", "--paginate", f"repos/{github_repo}/issues/{number}/comments"],
        parse_json=True,
    ) or []
    return [c for c in comments if marker in str(c.get("body") or "")]


def _delete_marker_comments(github_repo: str, number: int, marker: str) -> List[int]:
    deleted: List[int] = []
    for comment in _find_marker_comments(github_repo, number, marker):
        cid = int(comment["id"])
        run_gh(
            ["api", "-X", "DELETE", f"repos/{github_repo}/issues/comments/{cid}"],
            parse_json=False,
        )
        deleted.append(cid)
    return deleted


def _add_common_exec_flags(sub: argparse.ArgumentParser) -> None:
    mode_group = sub.add_mutually_exclusive_group()
    mode_group.add_argument(
        "--dry-run",
        action="store_true",
        default=False,
        help="Preview planned GitHub actions without mutating anything (default).",
    )
    mode_group.add_argument(
        "--apply",
        action="store_true",
        default=False,
        help="Execute the planned GitHub mutations and append to triage-audit.jsonl.",
    )
    sub.add_argument("--json", action="store_true", help="Output JSON.")


def _handle_comment(args: argparse.Namespace) -> int:
    repo_key = normalize_repo_key(args.repo)
    cfg = get_repo(repo_key)
    apply_changes = bool(args.apply)
    marker = args.marker or (PR_LINT_MARKER if args.delete_marker else None)

    if not args.body_file and not args.delete_marker:
        print("Error: comment requires --body-file F (or --delete-marker).", file=sys.stderr)
        return 2

    body_text: Optional[str] = None
    verification: Optional[Dict[str, Any]] = None
    if args.body_file:
        body_path = Path(args.body_file)
        try:
            body_text, verification = _read_and_verify_body(
                body_path,
                mode="public_comment",
                repo_key=repo_key,
                ref=args.ref,
                as_owner=bool(args.as_owner),
                allow_english=bool(args.allow_english),
            )
        except OSError as exc:
            print(f"Error reading --body-file: {exc}", file=sys.stderr)
            return 2

        if not verification["passed"]:
            _emit_verification_failure(verification, as_json=args.json)
            return 1

        if marker and not args.delete_marker and marker not in body_text:
            body_text = f"{marker}\n\n{body_text}"

    planned_actions: List[str] = []
    if args.delete_marker and marker:
        planned_actions.append(
            f"delete existing comments on {cfg.github}#{args.number} matching marker {marker!r}"
        )
    if body_text is not None:
        if marker and not args.delete_marker:
            planned_actions.append(
                f"upsert comment on {cfg.github}#{args.number} with marker {marker!r} ({len(body_text)} chars)"
            )
        else:
            planned_actions.append(
                f"create comment on {cfg.github}#{args.number} ({len(body_text)} chars)"
            )

    result: Dict[str, Any] = {
        "command": "comment",
        "mode": "apply" if apply_changes else "dry-run",
        "repo": repo_key,
        "github": cfg.github,
        "number": args.number,
        "marker": marker,
        "delete_marker": bool(args.delete_marker),
        "as_owner": bool(args.as_owner),
        "verification": verification,
        "planned_actions": planned_actions,
    }

    if apply_changes:
        deleted_ids: List[int] = []
        comment_id: Optional[int] = None
        comment_url: Optional[str] = None
        action_taken = "none"

        if args.delete_marker and marker:
            deleted_ids = _delete_marker_comments(cfg.github, args.number, marker)
            action_taken = "deleted_marker"

        if body_text is not None:
            existing_marker_comments = (
                _find_marker_comments(cfg.github, args.number, marker)
                if (marker and not args.delete_marker)
                else []
            )
            if existing_marker_comments:
                target_id = int(existing_marker_comments[-1]["id"])
                resp = run_gh(
                    [
                        "api",
                        "-X",
                        "PATCH",
                        f"repos/{cfg.github}/issues/comments/{target_id}",
                        "-f",
                        f"body={body_text}",
                    ],
                    parse_json=True,
                )
                comment_id = int(resp.get("id", target_id))
                comment_url = resp.get("html_url")
                action_taken = "updated_comment"
            else:
                resp = run_gh(
                    [
                        "api",
                        "-X",
                        "POST",
                        f"repos/{cfg.github}/issues/{args.number}/comments",
                        "-f",
                        f"body={body_text}",
                    ],
                    parse_json=True,
                )
                comment_id = int(resp.get("id", 0))
                comment_url = resp.get("html_url")
                action_taken = "created_comment"

        result["applied"] = {
            "action": action_taken,
            "comment_id": comment_id,
            "comment_url": comment_url,
            "deleted_marker_comment_ids": deleted_ids,
        }
        append_audit_log(
            {
                "command": "comment",
                "repo": cfg.github,
                "number": args.number,
                "as_owner": bool(args.as_owner),
                "applied": result["applied"],
            }
        )

    _emit_result(result, as_json=args.json)
    return 0


def _handle_review(args: argparse.Namespace) -> int:
    repo_key = normalize_repo_key(args.repo)
    cfg = get_repo(repo_key)
    apply_changes = bool(args.apply)
    body_path = Path(args.body_file)

    if apply_changes:
        pr = pr_lint_gate.read(repo_key, f"pulls/{args.number}")
        head = (pr.get("head") or {}).get("sha")
        if not head or pr.get("state") != "open" or pr.get("draft"):
            raise ValueError("PR is not open for review")
        if args.ref and args.ref != head:
            # A local branch, HEAD or short SHA must resolve to this same commit.
            try:
                resolved = subprocess.run(
                    [
                        "git", "-C", str(resolve_repo_path(repo_key)), "rev-parse",
                        "--verify", "--end-of-options", f"{args.ref}^{{commit}}",
                    ],
                    capture_output=True, text=True, timeout=10, check=False,
                )
            except (OSError, subprocess.TimeoutExpired) as exc:
                raise ValueError("Unable to resolve the reviewed commit") from exc
            if resolved.returncode or resolved.stdout.strip() != head:
                raise ValueError("The reviewed commit is no longer the current PR head")
        args.ref = head

    try:
        body_text, verification = _read_and_verify_body(
            body_path,
            mode="pr_review",
            repo_key=repo_key,
            ref=args.ref,
            as_owner=False,
            allow_english=bool(args.allow_english),
        )
    except OSError as exc:
        print(f"Error reading --body-file: {exc}", file=sys.stderr)
        return 2

    if not verification["passed"]:
        _emit_verification_failure(verification, as_json=args.json)
        return 1

    planned_actions = [
        f"submit PR review ({args.event}) on {cfg.github}#{args.number} ({len(body_text)} chars)"
    ]
    if args.delete_lint_markers:
        planned_actions.append(
            f"delete existing lint marker comments ({PR_LINT_MARKER!r}) on {cfg.github}#{args.number}"
        )

    result: Dict[str, Any] = {
        "command": "review",
        "mode": "apply" if apply_changes else "dry-run",
        "repo": repo_key,
        "github": cfg.github,
        "number": args.number,
        "event": args.event,
        "ref": args.ref,
        "delete_lint_markers": bool(args.delete_lint_markers),
        "verification": verification,
        "planned_actions": planned_actions,
    }

    if apply_changes:
        if pr_lint_gate.check(repo_key, pr) != "success":
            raise ValueError("The current PR Lint has not passed")
        # Bind the verified text to its exact commit. A timed-out POST may have succeeded.
        review = {
            "commit_id": args.ref,
            "body": body_text,
            "event": args.event.upper().replace("-", "_"),
        }
        run_gh(
            ["api", "-X", "POST", f"repos/{cfg.github}/pulls/{args.number}/reviews", "--input", "-"],
            input_text=json.dumps(review),
            retries=0,
        )
        deleted_ids: List[int] = []
        if args.delete_lint_markers:
            deleted_ids = _delete_marker_comments(cfg.github, args.number, PR_LINT_MARKER)
        result["applied"] = {
            "event": args.event,
            "deleted_lint_marker_comment_ids": deleted_ids,
        }
        append_audit_log(
            {
                "command": "review",
                "repo": cfg.github,
                "number": args.number,
                "event": args.event,
                "ref": args.ref,
                "applied": result["applied"],
            }
        )

    _emit_result(result, as_json=args.json)
    return 0


def _handle_labels(args: argparse.Namespace) -> int:
    repo_key = normalize_repo_key(args.repo)
    cfg = get_repo(repo_key)
    apply_changes = bool(args.apply)

    try:
        add_labels, remove_labels = compute_label_plan(
            add=_split_csv(args.add),
            remove=_split_csv(args.remove),
            set_grade=_split_csv(args.set_grade),
            allow_unknown_labels=bool(args.allow_unknown_labels),
        )
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    if not add_labels and not remove_labels:
        print(
            "Error: specify at least one of --add, --remove, or --set-grade.",
            file=sys.stderr,
        )
        return 2

    planned_actions: List[str] = []
    if add_labels:
        planned_actions.append(f"add labels on {cfg.github}#{args.number}: {', '.join(add_labels)}")
    if remove_labels:
        planned_actions.append(
            f"remove labels on {cfg.github}#{args.number} (if present): {', '.join(remove_labels)}"
        )

    result: Dict[str, Any] = {
        "command": "labels",
        "mode": "apply" if apply_changes else "dry-run",
        "repo": repo_key,
        "github": cfg.github,
        "number": args.number,
        "add": add_labels,
        "remove": remove_labels,
        "planned_actions": planned_actions,
    }

    if apply_changes:
        issue_data = run_gh(
            ["api", f"repos/{cfg.github}/issues/{args.number}"],
            parse_json=True,
        )
        current_labels = {
            str(lb.get("name", ""))
            for lb in (issue_data.get("labels") or [])
            if lb.get("name")
        }
        actual_add = [lb for lb in add_labels if lb not in current_labels]
        actual_remove = [lb for lb in remove_labels if lb in current_labels]

        if actual_add or actual_remove:
            cmd = ["issue", "edit", str(args.number), "-R", cfg.github]
            for lb in actual_add:
                cmd.extend(["--add-label", lb])
            for lb in actual_remove:
                cmd.extend(["--remove-label", lb])
            run_gh(cmd, parse_json=False)

        result["applied"] = {"added": actual_add, "removed": actual_remove}
        append_audit_log(
            {
                "command": "labels",
                "repo": cfg.github,
                "number": args.number,
                "applied": result["applied"],
            }
        )

    _emit_result(result, as_json=args.json)
    return 0


def _handle_close(args: argparse.Namespace) -> int:
    repo_key = normalize_repo_key(args.repo)
    cfg = get_repo(repo_key)
    apply_changes = bool(args.apply)

    body_text: Optional[str] = None
    verification: Optional[Dict[str, Any]] = None
    if args.body_file:
        body_path = Path(args.body_file)
        try:
            body_text, verification = _read_and_verify_body(
                body_path,
                mode="public_comment",
                repo_key=repo_key,
                ref=args.ref,
                as_owner=bool(args.as_owner),
                allow_english=bool(args.allow_english),
            )
        except OSError as exc:
            print(f"Error reading --body-file: {exc}", file=sys.stderr)
            return 2

        if not verification["passed"]:
            _emit_verification_failure(verification, as_json=args.json)
            return 1

    gh_reason = _CLOSE_REASON_TO_GH[args.reason]
    planned_actions: List[str] = []
    if body_text is not None:
        planned_actions.append(
            f"post closing comment on {cfg.github}#{args.number} ({len(body_text)} chars)"
        )
    if args.item_type == "issue":
        extra_dup = f" --duplicate-of {args.duplicate_of}" if args.duplicate_of else ""
        planned_actions.append(
            f"close issue {cfg.github}#{args.number} with reason {gh_reason!r}{extra_dup}"
        )
    else:
        planned_actions.append(f"close PR {cfg.github}#{args.number}")

    result: Dict[str, Any] = {
        "command": "close",
        "mode": "apply" if apply_changes else "dry-run",
        "repo": repo_key,
        "github": cfg.github,
        "type": args.item_type,
        "number": args.number,
        "reason": args.reason,
        "gh_reason": gh_reason,
        "duplicate_of": args.duplicate_of,
        "as_owner": bool(args.as_owner),
        "verification": verification,
        "planned_actions": planned_actions,
    }

    if apply_changes:
        if args.item_type == "issue":
            cmd = [
                "issue",
                "close",
                str(args.number),
                "-R",
                cfg.github,
                "--reason",
                gh_reason,
            ]
            if args.duplicate_of:
                cmd.extend(["--duplicate-of", str(args.duplicate_of)])
            if body_text is not None:
                cmd.extend(["--comment", body_text])
            run_gh(cmd, parse_json=False)
        else:
            cmd = ["pr", "close", str(args.number), "-R", cfg.github]
            if body_text is not None:
                cmd.extend(["--comment", body_text])
            run_gh(cmd, parse_json=False)

        result["applied"] = {
            "closed": True,
            "type": args.item_type,
            "gh_reason": gh_reason if args.item_type == "issue" else None,
            "with_comment": body_text is not None,
        }
        append_audit_log(
            {
                "command": "close",
                "repo": cfg.github,
                "type": args.item_type,
                "number": args.number,
                "reason": args.reason,
                "applied": result["applied"],
            }
        )

    _emit_result(result, as_json=args.json)
    return 0


def _emit_verification_failure(verification: Dict[str, Any], *, as_json: bool) -> None:
    if as_json:
        print_json({"blocked": True, "verification": verification})
    else:
        print("Draft verification FAILED — publish blocked:", file=sys.stderr)
        for err in verification.get("errors", []):
            print(f"  - [{err['check']}] {err['message']}", file=sys.stderr)


def _emit_result(result: Dict[str, Any], *, as_json: bool) -> None:
    if as_json:
        print_json(result)
        return
    mode_tag = result["mode"].upper()
    print(f"[{mode_tag}] {result['command']} {result['github']}#{result['number']}")
    for step in result.get("planned_actions", []):
        print(f"  - {step}")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Guarded publisher for BeeCount triage actions (defaults to --dry-run)."
    )
    subparsers = parser.add_subparsers(dest="subcommand", required=True)

    # comment
    p_comment = subparsers.add_parser("comment", help="Post, update, or delete a comment.")
    p_comment.add_argument("--repo", required=True, help="app|cloud|web")
    p_comment.add_argument("--number", required=True, type=int, help="Issue or PR number.")
    p_comment.add_argument("--body-file", help="Path to markdown comment body.")
    p_comment.add_argument(
        "--marker",
        help=f"HTML marker for comment upsert/deletion (e.g. {PR_LINT_MARKER}).",
    )
    p_comment.add_argument(
        "--as-owner",
        action="store_true",
        help="Publish as maintainer (requires no auto-analysis footer).",
    )
    p_comment.add_argument(
        "--delete-marker",
        action="store_true",
        help="Delete existing comments matching --marker.",
    )
    p_comment.add_argument("--ref", help="Optional git ref for file:line verification.")
    p_comment.add_argument("--allow-english", action="store_true", help="Allow English body.")
    _add_common_exec_flags(p_comment)
    p_comment.set_defaults(handler=_handle_comment)

    # review
    p_review = subparsers.add_parser("review", help="Submit a PR review.")
    p_review.add_argument("--repo", required=True, help="app|cloud|web")
    p_review.add_argument("--number", required=True, type=int, help="PR number.")
    p_review.add_argument(
        "--event",
        required=True,
        choices=("request-changes", "comment"),
        help="Review event type.",
    )
    p_review.add_argument("--body-file", required=True, help="Path to review markdown body.")
    p_review.add_argument("--ref", help="Git ref/SHA for file:line grounding verification.")
    p_review.add_argument(
        "--delete-lint-markers",
        action="store_true",
        help="Delete prior PR lint bot marker comments after review.",
    )
    p_review.add_argument("--allow-english", action="store_true", help="Allow English body.")
    _add_common_exec_flags(p_review)
    p_review.set_defaults(handler=_handle_review)

    # labels
    p_labels = subparsers.add_parser("labels", help="Add, remove, or set P*/S* grade labels.")
    p_labels.add_argument("--repo", required=True, help="app|cloud|web")
    p_labels.add_argument("--number", required=True, type=int, help="Issue or PR number.")
    p_labels.add_argument("--add", help="Comma-separated labels to add.")
    p_labels.add_argument("--remove", help="Comma-separated labels to remove.")
    p_labels.add_argument(
        "--set-grade",
        help="Comma-separated grade labels (e.g. P1,S2); mutually excludes sibling P*/S* labels.",
    )
    p_labels.add_argument(
        "--allow-unknown-labels",
        action="store_true",
        help="Allow adding label names outside common.LABEL_SPEC.",
    )
    _add_common_exec_flags(p_labels)
    p_labels.set_defaults(handler=_handle_labels)

    # close
    p_close = subparsers.add_parser("close", help="Close an Issue or PR with optional comment.")
    p_close.add_argument("--repo", required=True, help="app|cloud|web")
    p_close.add_argument(
        "--type",
        dest="item_type",
        required=True,
        choices=("issue", "pr"),
        help="issue or pr",
    )
    p_close.add_argument("--number", required=True, type=int, help="Issue or PR number.")
    p_close.add_argument(
        "--reason",
        required=True,
        choices=("duplicate", "completed", "wontfix", "invalid"),
        help="Closure reason.",
    )
    p_close.add_argument("--body-file", help="Optional closing comment markdown file.")
    p_close.add_argument("--duplicate-of", help="Duplicate issue number or URL (issues only).")
    p_close.add_argument("--as-owner", action="store_true", help="Closing comment as maintainer.")
    p_close.add_argument("--ref", help="Optional git ref for file:line verification.")
    p_close.add_argument("--allow-english", action="store_true", help="Allow English body.")
    _add_common_exec_flags(p_close)
    p_close.set_defaults(handler=_handle_close)

    return parser


def main(argv: Sequence[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return int(args.handler(args))
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2
    except GhCommandError as exc:
        print(f"GitHub API error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
