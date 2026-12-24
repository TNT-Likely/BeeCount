#!/usr/bin/env python3
"""Draft verification guard: leak words, file:line grounding, pure Chinese, and signatures."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Sequence, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage.common import (
        AI_REVIEW_SIGNATURE,
        AUTO_COMMENT_SIGNATURE,
        normalize_repo_key,
        print_json,
        resolve_repo_path,
    )
else:
    from .common import (
        AI_REVIEW_SIGNATURE,
        AUTO_COMMENT_SIGNATURE,
        normalize_repo_key,
        print_json,
        resolve_repo_path,
    )

FORBIDDEN_TERMS: Tuple[str, ...] = (
    "条目",
    "Needs you",
    "值守",
    "手册",
    "主人",
    "本轮",
    "小跟班",
    "worker-start",
    "worker-release",
    "NO_REPLY",
    "private-decisions",
    "orca bot",
    "handoff",
)

_ASCII_ONLY_RE = re.compile(r"^[\x00-\x7f]+$")
_CHINESE_CHAR_RE = re.compile(r"[\u4e00-\u9fff]")
_HTML_COMMENT_RE = re.compile(r"<!--.*?-->", re.DOTALL)
_CODE_FENCE_RE = re.compile(r"```.*?```", re.DOTALL)

_BILINGUAL_DIVIDER_RE = re.compile(
    r"(?:^\s*#{1,6}\s*(?:[^\n]*\/\s*)?(?:what\s*&\s*why|english\s+version|english\s+summary|"
    r"self-tested|related\s+issue)\b|^\s*(?:---\s*)?english\s+version(?:\s*---)?\s*$)",
    re.IGNORECASE | re.MULTILINE,
)

_FILE_LINE_REF_RE = re.compile(
    r"(?<![A-Za-z0-9_./:-])"
    r"((?:lib|packages|test|tests|integration_test|android|ios|src|frontend|alembic|"
    r"scripts|docs|i18n|static|data|planning|tool|\.github|\.agents|assets)"
    r"/[A-Za-z0-9_./-]+?)"
    r":L?(\d+)(?:-L?(\d+))?"
    r"(?![A-Za-z0-9_])"
)


def _compile_forbidden_patterns() -> List[Tuple[str, re.Pattern[str]]]:
    patterns: List[Tuple[str, re.Pattern[str]]] = []
    for term in FORBIDDEN_TERMS:
        escaped = re.escape(term)
        if _ASCII_ONLY_RE.match(term):
            # Use ASCII alphanumeric/underscore boundary so Chinese neighbors still match.
            pat = re.compile(rf"(?<![A-Za-z0-9_]){escaped}(?![A-Za-z0-9_])", re.IGNORECASE)
        else:
            pat = re.compile(escaped)
        patterns.append((term, pat))
    return patterns


_FORBIDDEN_PATTERNS = _compile_forbidden_patterns()


def find_forbidden_leaks(text: str) -> List[Dict[str, Any]]:
    """Find forbidden internal terms with 1-based line numbers."""
    matches: List[Dict[str, Any]] = []
    for line_no, line in enumerate((text or "").splitlines(), start=1):
        for term, pat in _FORBIDDEN_PATTERNS:
            found = pat.search(line)
            if found:
                matches.append(
                    {
                        "term": term,
                        "matched": found.group(0),
                        "line": line_no,
                        "snippet": line.strip()[:120],
                    }
                )
    return matches


def extract_file_line_refs(text: str) -> List[Dict[str, Any]]:
    """Extract `path:line` or `path:start-end` code references from draft text."""
    refs: List[Dict[str, Any]] = []
    seen = set()
    for line_no, line in enumerate((text or "").splitlines(), start=1):
        for match in _FILE_LINE_REF_RE.finditer(line):
            rel_path = match.group(1)
            start_line = int(match.group(2))
            end_line = int(match.group(3)) if match.group(3) else start_line
            key = (rel_path, start_line, end_line)
            if key in seen:
                continue
            seen.add(key)
            refs.append(
                {
                    "path": rel_path,
                    "start_line": start_line,
                    "end_line": end_line,
                    "draft_line": line_no,
                    "raw": match.group(0),
                }
            )
    return refs


def _resolve_default_ref(repo_path: Path) -> Optional[str]:
    """Resolve a sensible default git ref (origin/main, else HEAD) for grounding checks."""
    for candidate in ("origin/main", "HEAD"):
        proc = subprocess.run(
            ["git", "-C", str(repo_path), "rev-parse", "--verify", candidate],
            capture_output=True,
            text=True,
            timeout=10,
            check=False,
        )
        if proc.returncode == 0:
            return candidate
    return None


def _git_file_line_count(repo_path: Path, ref: str, rel_path: str) -> Optional[int]:
    """Return line count of `ref:rel_path` in git repo, or None if missing."""
    proc = subprocess.run(
        ["git", "-C", str(repo_path), "show", f"{ref}:{rel_path}"],
        capture_output=True,
        text=True,
        timeout=15,
        check=False,
    )
    if proc.returncode != 0:
        return None
    return len(proc.stdout.splitlines())


def verify_draft_text(
    text: str,
    mode: str,
    *,
    repo_path: Optional[Path] = None,
    ref: Optional[str] = None,
    as_owner: bool = False,
    allow_english: bool = False,
) -> Dict[str, Any]:
    """Verify a public comment or PR review draft before publishing."""
    norm_mode = mode.strip().lower()
    if norm_mode not in {"public_comment", "pr_review"}:
        raise ValueError(f"Unsupported mode: {mode!r} (expected public_comment or pr_review)")

    content = text or ""
    errors: List[Dict[str, Any]] = []
    warnings: List[Dict[str, Any]] = []

    if not content.strip():
        errors.append({"check": "empty", "message": "草稿内容为空，禁止发布"})

    # 1. Forbidden internal leak terms
    leak_matches = find_forbidden_leaks(content)
    for leak in leak_matches:
        errors.append(
            {
                "check": "internal_leak",
                "term": leak["term"],
                "line": leak["line"],
                "message": (
                    f"第 {leak['line']} 行包含禁止外泄的内部词「{leak['term']}」"
                    f"（片段：{leak['snippet']}）"
                ),
            }
        )

    # 2. File:line grounding check (when repo_path is given without ref, default to origin/main / HEAD)
    file_line_refs = extract_file_line_refs(content)
    grounded_refs: List[Dict[str, Any]] = []
    effective_ref = ref
    if repo_path is not None and not effective_ref:
        repo_dir_check = Path(repo_path)
        if repo_dir_check.exists():
            effective_ref = _resolve_default_ref(repo_dir_check)
    if repo_path is not None and effective_ref:
        cache: Dict[str, Optional[int]] = {}
        repo_dir = Path(repo_path)
        if not repo_dir.exists():
            errors.append(
                {
                    "check": "file_line_grounding",
                    "message": f"本地仓库路径不存在，无法校验 `{effective_ref}` 文件行号：{repo_dir}",
                }
            )
        else:
            for item in file_line_refs:
                rel_path = item["path"]
                if rel_path not in cache:
                    cache[rel_path] = _git_file_line_count(repo_dir, effective_ref, rel_path)
                line_count = cache[rel_path]
                checked = dict(item)
                checked["line_count"] = line_count

                if line_count is None:
                    checked["valid"] = False
                    errors.append(
                        {
                            "check": "file_line_grounding",
                            "path": rel_path,
                            "draft_line": item["draft_line"],
                            "message": (
                                f"第 {item['draft_line']} 行引用的文件在 `{effective_ref}` 中不存在：`{item['raw']}`"
                            ),
                        }
                    )
                elif (
                    item["start_line"] < 1
                    or item["end_line"] < item["start_line"]
                    or item["end_line"] > line_count
                ):
                    checked["valid"] = False
                    errors.append(
                        {
                            "check": "file_line_grounding",
                            "path": rel_path,
                            "draft_line": item["draft_line"],
                            "line_count": line_count,
                            "message": (
                                f"第 {item['draft_line']} 行引用的行号越界：`{item['raw']}`"
                                f"（`{effective_ref}:{rel_path}` 共 {line_count} 行）"
                            ),
                        }
                    )
                else:
                    checked["valid"] = True
                grounded_refs.append(checked)
    else:
        for item in file_line_refs:
            checked = dict(item)
            checked["valid"] = None
            grounded_refs.append(checked)

    # Visible prose outside HTML comments and fenced code blocks
    visible_prose = _CODE_FENCE_RE.sub("", _HTML_COMMENT_RE.sub("", content))

    # 3. Pure-Chinese check (exclude auto/AI footers when checking body language)
    if not allow_english:
        prose_without_sig = (
            visible_prose.replace(AUTO_COMMENT_SIGNATURE, "")
            .replace(AI_REVIEW_SIGNATURE, "")
            .strip()
        )
        if prose_without_sig and not _CHINESE_CHAR_RE.search(prose_without_sig):
            errors.append(
                {
                    "check": "language",
                    "message": "草稿正文中未检测到中文内容（如需发布英文回复请显式传入 --allow-english）",
                }
            )
        bilingual = _BILINGUAL_DIVIDER_RE.search(visible_prose)
        if bilingual:
            errors.append(
                {
                    "check": "language",
                    "matched": bilingual.group(0).strip(),
                    "message": (
                        f"草稿包含中英双语分隔标题「{bilingual.group(0).strip()}」，公开回复须保持纯中文"
                    ),
                }
            )

    # 4. Signature check (must appear in visible prose, not hidden inside comments/code blocks)
    if norm_mode == "pr_review":
        if AI_REVIEW_SIGNATURE not in visible_prose:
            errors.append(
                {
                    "check": "signature",
                    "message": f"PR 评审草稿必须在可见正文中包含固定落款「{AI_REVIEW_SIGNATURE}」",
                }
            )
    else:
        if as_owner:
            if AUTO_COMMENT_SIGNATURE in content:
                errors.append(
                    {
                        "check": "signature",
                        "message": (
                            f"以维护者身份发布（--as-owner）时不得包含自动落款「{AUTO_COMMENT_SIGNATURE}」"
                        ),
                    }
                )
        else:
            if AUTO_COMMENT_SIGNATURE not in visible_prose:
                errors.append(
                    {
                        "check": "signature",
                        "message": f"自动公开评论必须在可见正文中包含固定落款「{AUTO_COMMENT_SIGNATURE}」",
                    }
                )

    return {
        "passed": len(errors) == 0,
        "mode": norm_mode,
        "as_owner": as_owner,
        "allow_english": allow_english,
        "ref": effective_ref,
        "repo_path": str(repo_path) if repo_path is not None else None,
        "errors": errors,
        "warnings": warnings,
        "leak_matches": leak_matches,
        "file_line_refs": grounded_refs,
    }


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Verify BeeCount public comment / PR review drafts before publishing."
    )
    parser.add_argument("--draft", required=True, help="Path to draft markdown file.")
    parser.add_argument(
        "--mode",
        required=True,
        choices=("public_comment", "pr_review"),
        help="Draft publishing mode.",
    )
    parser.add_argument(
        "--repo",
        help="Repository key (app|cloud|web) for file:line git grounding.",
    )
    parser.add_argument(
        "--repo-path",
        help="Explicit local git repository path override for file:line grounding.",
    )
    parser.add_argument(
        "--ref",
        help="Git ref (branch/tag/SHA, e.g. HEAD) to verify file:line references against.",
    )
    parser.add_argument(
        "--as-owner",
        action="store_true",
        help="Verify draft as maintainer-authored (forbids auto-analysis footer).",
    )
    parser.add_argument(
        "--allow-english",
        action="store_true",
        help="Allow English drafts (skip pure-Chinese check).",
    )
    parser.add_argument("--json", action="store_true", help="Output JSON.")
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    draft_path = Path(args.draft)
    try:
        text = draft_path.read_text(encoding="utf-8")
    except OSError as exc:
        print(f"Error reading draft file {draft_path}: {exc}", file=sys.stderr)
        return 2

    repo_path: Optional[Path] = None
    if args.repo_path:
        repo_path = Path(args.repo_path)
    elif args.repo:
        try:
            repo_path = resolve_repo_path(normalize_repo_key(args.repo))
        except ValueError as exc:
            print(f"Error: {exc}", file=sys.stderr)
            return 2

    result = verify_draft_text(
        text,
        args.mode,
        repo_path=repo_path,
        ref=args.ref,
        as_owner=bool(args.as_owner),
        allow_english=bool(args.allow_english),
    )

    if args.json:
        print_json(result)
    else:
        status = "PASS" if result["passed"] else "FAIL"
        print(
            f"[{status}] mode={result['mode']} errors={len(result['errors'])} "
            f"refs={len(result['file_line_refs'])}"
        )
        for err in result["errors"]:
            print(f"  ERROR [{err['check']}]: {err['message']}")

    return 0 if result["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
