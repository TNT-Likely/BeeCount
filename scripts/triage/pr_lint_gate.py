"""Read the base repository's PR Lint workflow for the current PR head."""

from __future__ import annotations

from . import common

WORKFLOW = ".github/workflows/pr-lint.yml"


def read(repo, path, *, paginate=False):
    args = ["api"]
    if paginate:
        args.append("--paginate")
    args.append(f"repos/{common.get_repo(repo).github}/{path}")
    return common.run_gh(args, parse_json=True, timeout=8, retries=0)


def open_pulls(repo):
    return read(repo, "pulls?state=open&per_page=100", paginate=True)


def matches(run, pr):
    head = pr["head"]
    if (
        run.get("event") != "pull_request_target"
        or run.get("path") != WORKFLOW
        or run.get("head_sha") != head["sha"]
        or run.get("head_branch") != head["ref"]
        or not (head.get("repo") or {}).get("id")
        or (run.get("head_repository") or {}).get("id") != head["repo"]["id"]
        or run.get("created_at", "") < pr["created_at"]
    ):
        return False
    # GitHub returns an empty pull_requests list for forks. Still require the
    # exact fork ID, branch, SHA and a run created since this PR was opened.
    linked = run.get("pull_requests") or []
    return not linked or any(p.get("number") == pr["number"] for p in linked)


def check(repo, pr):
    """Only a successful latest run AND its lint job can authorize a review."""
    if pr.get("draft"):
        return "draft"
    head = pr.get("head") or {}
    if not head.get("sha") or not head.get("repo"):
        return "missing"
    runs = read(
        repo,
        "actions/workflows/pr-lint.yml/runs?event=pull_request_target"
        f"&head_sha={head['sha']}&per_page=100",
    )["workflow_runs"]
    latest = max((r for r in runs if matches(r, pr)), key=lambda r: r["id"], default=None)
    if not latest:
        return "missing"
    if latest["status"] != "completed":
        return "pending"
    if latest.get("conclusion") != "success":
        return latest.get("conclusion") or "pending"
    jobs = read(repo, f"actions/runs/{latest['id']}/jobs?filter=latest&per_page=100")
    checks = jobs["jobs"]
    if (
        not checks
        or len(checks) != jobs["total_count"]
        or not any(job["name"] == "lint" for job in checks)
        or not all(
            job["run_id"] == latest["id"]
            and job["head_sha"] == head["sha"]
            and job["status"] == "completed"
            and job["conclusion"] == "success"
            for job in checks
        )
    ):
        return "job_not_passed"
    return "success"
