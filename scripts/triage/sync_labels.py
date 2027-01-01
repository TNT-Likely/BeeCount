#!/usr/bin/env python3
"""Synchronize the unified BeeCount triage label taxonomy across App, Cloud, and Web."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path
from typing import Any, Dict, List, Mapping, Sequence, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage.common import (
        LABEL_SPEC,
        GhCommandError,
        get_repo,
        normalize_repo_key,
        print_json,
        run_gh,
    )
else:
    from .common import (
        LABEL_SPEC,
        GhCommandError,
        get_repo,
        normalize_repo_key,
        print_json,
        run_gh,
    )


def plan_label_sync(
    existing_labels: Sequence[Mapping[str, Any]],
    spec: Mapping[str, Tuple[str, str]] = LABEL_SPEC,
) -> Dict[str, Any]:
    """Compute create / update / unchanged / unmanaged label plan without mutating GitHub."""
    existing_by_lower: Dict[str, Mapping[str, Any]] = {}
    for label in existing_labels:
        name = str(label.get("name", "")).strip()
        if name:
            existing_by_lower[name.lower()] = label

    spec_lower = {k.lower() for k in spec}

    to_create: List[Dict[str, Any]] = []
    to_update: List[Dict[str, Any]] = []
    unchanged: List[Dict[str, Any]] = []

    for name, (target_color, target_desc) in spec.items():
        norm_color = target_color.lstrip("#").lower()
        norm_desc = target_desc.strip()
        current = existing_by_lower.get(name.lower())

        if current is None:
            to_create.append(
                {
                    "name": name,
                    "color": norm_color,
                    "description": norm_desc,
                }
            )
            continue

        cur_name = str(current.get("name", name))
        cur_color = str(current.get("color", "")).lstrip("#").lower()
        cur_desc = str(current.get("description") or "").strip()

        if cur_color != norm_color or cur_desc != norm_desc or cur_name != name:
            to_update.append(
                {
                    "name": name,
                    "existing_name": cur_name,
                    "color": norm_color,
                    "existing_color": cur_color,
                    "description": norm_desc,
                    "existing_description": cur_desc,
                }
            )
        else:
            unchanged.append({"name": name, "color": norm_color, "description": norm_desc})

    unmanaged_kept = sorted(
        str(label.get("name", ""))
        for label in existing_labels
        if str(label.get("name", "")).strip().lower() not in spec_lower
    )

    return {
        "create": to_create,
        "update": to_update,
        "unchanged": unchanged,
        "unmanaged_kept": unmanaged_kept,
    }


def fetch_existing_labels(github_repo: str) -> List[Dict[str, Any]]:
    """List existing labels on a GitHub repository via `gh`."""
    data = run_gh(
        [
            "label",
            "list",
            "-R",
            github_repo,
            "--limit",
            "200",
            "--json",
            "name,color,description",
        ],
        parse_json=True,
    )
    return list(data or [])


def apply_label_plan(github_repo: str, plan: Mapping[str, Any]) -> List[Dict[str, Any]]:
    """Apply planned label creations and updates via `gh label create --force`."""
    applied: List[Dict[str, Any]] = []
    for action_kind in ("create", "update"):
        for item in plan.get(action_kind, []):
            run_gh(
                [
                    "label",
                    "create",
                    item["name"],
                    "--force",
                    "-R",
                    github_repo,
                    "--color",
                    item["color"],
                    "--description",
                    item["description"],
                ],
                parse_json=False,
            )
            applied.append({"action": action_kind, "name": item["name"]})
    return applied


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Sync BeeCount unified label taxonomy across app/cloud/web."
    )
    parser.add_argument(
        "--repos",
        default="app,cloud,web",
        help="Comma-separated repo keys (default: app,cloud,web)",
    )
    mode_group = parser.add_mutually_exclusive_group()
    mode_group.add_argument(
        "--dry-run",
        action="store_true",
        default=False,
        help="Preview planned label changes without modifying GitHub (default).",
    )
    mode_group.add_argument(
        "--apply",
        action="store_true",
        default=False,
        help="Apply label creations and updates to GitHub.",
    )
    parser.add_argument("--json", action="store_true", help="Output JSON.")
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    apply_changes = bool(args.apply)
    repo_keys: List[str] = []
    for raw in args.repos.split(","):
        token = raw.strip()
        if not token:
            continue
        try:
            key = normalize_repo_key(token)
        except ValueError as exc:
            print(f"Error: {exc}", file=sys.stderr)
            return 2
        if key not in repo_keys:
            repo_keys.append(key)

    if not repo_keys:
        print("Error: --repos must specify at least one repo.", file=sys.stderr)
        return 2

    results: Dict[str, Any] = {
        "mode": "apply" if apply_changes else "dry-run",
        "repos": {},
    }

    for key in repo_keys:
        cfg = get_repo(key)
        try:
            existing = fetch_existing_labels(cfg.github)
            plan = plan_label_sync(existing, LABEL_SPEC)
            applied: List[Dict[str, Any]] = []
            if apply_changes:
                applied = apply_label_plan(cfg.github, plan)
            results["repos"][key] = {
                "github": cfg.github,
                "plan": plan,
                "applied": applied,
            }
        except GhCommandError as exc:
            print(f"Error syncing labels for {cfg.github}: {exc}", file=sys.stderr)
            return 1

    if args.json:
        print_json(results)
    else:
        mode_label = "APPLY" if apply_changes else "DRY-RUN"
        for key, entry in results["repos"].items():
            plan = entry["plan"]
            print(
                f"[{mode_label}] {entry['github']} "
                f"(create={len(plan['create'])}, update={len(plan['update'])}, "
                f"unchanged={len(plan['unchanged'])}, unmanaged_kept={len(plan['unmanaged_kept'])})"
            )
            for item in plan["create"]:
                print(
                    f"  + create {item['name']!r} #{item['color']} — {item['description']}"
                )
            for item in plan["update"]:
                print(
                    f"  ~ update {item['name']!r}: "
                    f"#{item['existing_color']}->#{item['color']}, "
                    f"{item['existing_description']!r}->{item['description']!r}"
                )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
