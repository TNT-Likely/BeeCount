#!/usr/bin/env python3
"""Collect structured GitHub, precedent, and media context for a BeeCount Issue or PR."""

from __future__ import annotations

import argparse
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Dict, Iterable, List, Mapping, Optional, Sequence, Set, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage import pr_lint
    from triage.common import (
        GRADING_STATUS_LABELS,
        LEGACY_DECISIONS_PATH,
        PRIORITY_LABELS,
        PRIVATE_DECISIONS_PATH,
        PUBLIC_GUARDS_PATH,
        REPOS,
        TRACK_LABELS,
        GhCommandError,
        get_repo,
        is_maintainer_or_bot,
        normalize_repo_key,
        print_json,
        run_gh,
    )
else:
    from . import pr_lint
    from .common import (
        GRADING_STATUS_LABELS,
        LEGACY_DECISIONS_PATH,
        PRIORITY_LABELS,
        PRIVATE_DECISIONS_PATH,
        PUBLIC_GUARDS_PATH,
        REPOS,
        TRACK_LABELS,
        GhCommandError,
        get_repo,
        is_maintainer_or_bot,
        normalize_repo_key,
        print_json,
        run_gh,
    )

_HTML_COMMENT_RE = re.compile(r"<!--.*?-->", re.DOTALL)
_URL_RE = re.compile(r"https?://[^\s)\"'<>]+", re.IGNORECASE)
_MARKDOWN_IMG_RE = re.compile(r"!\[[^\]]*\]\((https?://[^)\s]+)\)", re.IGNORECASE)
_HTML_MEDIA_SRC_RE = re.compile(
    r"<(?:img|video|source)\b[^>]*?\bsrc=[\"'](https?://[^\"']+)[\"']",
    re.IGNORECASE,
)

_MEDIA_OR_GIST_URL_RE = re.compile(
    r"(?:\.(?:png|jpe?g|webp|gif|mp4|mov|webm)(?:\?|$)|"
    r"github\.com/user-attachments/assets/|"
    r"user-attachments\.githubusercontent\.com/|"
    r"gist\.github\.com/|"
    r"gist\.githubusercontent\.com/)",
    re.IGNORECASE,
)

_CROSS_REPO_HINTS: Dict[str, Tuple[str, ...]] = {
    "app": ("app", "flutter", "android", "ios", "小组件", "记账页", "移动端", "客户端"),
    "cloud": ("cloud", "同步", "自建云", "服务端", "后端", "docker", "mcp", "web控制台", "网页端", "sync"),
    "web": ("website", "官网", "文档", "privacy", "隐私政策", "docs", "beejz.com"),
}

_STOP_WORDS = {
    "bug",
    "feature",
    "feat",
    "fix",
    "docs",
    "chore",
    "refactor",
    "issue",
    "issues",
    "discussions",
    "response",
    "maintainer",
    "closes",
    "fixes",
    "resolves",
    "pr",
    "pull",
    "request",
    "beecount",
    "github",
    "template",
    "baseline",
    "candidate",
    "contributor",
    "license",
    "terms",
    "the",
    "and",
    "for",
    "with",
    "from",
    "this",
    "that",
    "when",
    "have",
    "not",
    "are",
    "was",
    "after",
    "before",
    "what",
    "why",
    "问题",
    "希望",
    "希望在",
    "紧急",
    "建议",
    "支持",
    "增加",
    "新增",
    "添加",
    "修改",
    "修复",
    "功能",
    "页面",
    "版本",
    "使用",
    "目前",
    "现在",
    "可以",
    "无法",
    "不能",
    "没有",
    "出现",
    "导致",
    "如果",
    "需要",
    "一个",
    "一下",
    "描述",
    "复现",
    "步骤",
    "环境",
    "变更说明",
    "自测情况",
    "关联",
    "问题描述",
    "期望方案",
    "前置检查",
    "其他补充",
    "非必填",
    "有用但不紧急",
    "遇到的问题",
    "使用场景",
    "期望的解决方案",
    "替代方案",
    "参考示例",
    "贡献意愿",
    "本地",
}

_CJK_SPLIT_RE = re.compile(
    r"(?:希望在?|建议|支持|增加|新增|添加|修改|修复|优化|实现|无法|不能|没有|导致|出现|时候|的时候|的时候|"
    r"[的在中有里上下与和或及把被给对为了着过时前后能会要都也就还是])+"
)
_PRECHECK_SECTION_RE = re.compile(
    r"###\s*前置检查[\s\S]*?(?=\n###\s|\Z)", re.IGNORECASE
)
_CHECKBOX_LINE_RE = re.compile(r"^\s*[-*]\s*\[[ xX✓]\].*$", re.MULTILINE)
_MD_LINK_RE = re.compile(r"\[([^\]]+)\]\(https?://[^)]+\)")
_TEMPLATE_HEADING_RE = re.compile(r"^\s*#{1,6}\s+.*$", re.MULTILINE)


def _strip_form_boilerplate(body: str) -> str:
    """Remove GitHub Issue/PR form boilerplate before keyword or repo detection."""
    text = _HTML_COMMENT_RE.sub(" ", body or "")
    text = _PRECHECK_SECTION_RE.sub(" ", text)
    text = _CHECKBOX_LINE_RE.sub(" ", text)
    text = _MD_LINK_RE.sub(r"\1", text)
    text = _URL_RE.sub(" ", text)
    text = _TEMPLATE_HEADING_RE.sub(" ", text)
    text = re.sub(r"_?No response_?", " ", text, flags=re.IGNORECASE)
    return text


def _extract_cjk_terms(text: str) -> List[str]:
    terms: List[str] = []
    for run in re.findall(r"[\u4e00-\u9fff]{2,}", text or ""):
        parts = [p for p in _CJK_SPLIT_RE.split(run) if len(p) >= 2]
        if not parts and len(run) >= 2:
            parts = [run]
        for part in parts:
            if part in _STOP_WORDS:
                continue
            if len(part) <= 6:
                if part not in terms:
                    terms.append(part)
            else:
                # Split long compound CJK clauses into head/tail 4-char domain phrases
                for chunk in (part[:4], part[-4:]):
                    if len(chunk) >= 2 and chunk not in _STOP_WORDS and chunk not in terms:
                        terms.append(chunk)
    return terms


def _extract_ascii_terms(text: str) -> List[str]:
    terms: List[str] = []
    seen = set()
    for token in re.findall(r"[A-Za-z][A-Za-z0-9_.-]{2,}", text or ""):
        cleaned = token.strip("._-")
        low = cleaned.lower()
        if len(low) < 3 or low in _STOP_WORDS or low in seen:
            continue
        seen.add(low)
        terms.append(cleaned)
    return terms


def extract_keywords(title: str, body: str, max_terms: int = 6) -> List[str]:
    """Extract deduplicated search keywords, prioritizing title phrases over cleaned body."""
    cleaned_title = re.sub(
        r"^(?:\[[^\]]+\]\s*|(?:feat|fix|docs|chore|refactor|style|perf|test|ci|build)(?:\([^)]+\))?:\s*)",
        "",
        title or "",
        flags=re.IGNORECASE,
    )
    cleaned_body = _strip_form_boilerplate(body)

    candidates: List[str] = []
    seen_low = set()

    def _add_all(items: Sequence[str]) -> None:
        for item in items:
            low = item.lower()
            if low in seen_low:
                continue
            seen_low.add(low)
            candidates.append(item)
            if len(candidates) >= max_terms:
                return

    # Priority 1: Chinese domain phrases & technical terms from the title
    _add_all(_extract_cjk_terms(cleaned_title))
    if len(candidates) < max_terms:
        _add_all(_extract_ascii_terms(cleaned_title))
    # Priority 2: Chinese domain phrases & technical terms from cleaned body
    if len(candidates) < max_terms:
        _add_all(_extract_cjk_terms(cleaned_body[:600]))
    if len(candidates) < max_terms:
        _add_all(_extract_ascii_terms(cleaned_body[:600]))

    return candidates[:max_terms]


_GRADING_LABEL_SET = set(PRIORITY_LABELS) | set(TRACK_LABELS) | set(GRADING_STATUS_LABELS)


def detect_target_repos(repo_key: str, text: str) -> List[str]:
    """Determine target repo plus sibling repos when cross-repo keywords appear."""
    repos = [repo_key]
    low = _strip_form_boilerplate(text).lower()
    for other_key, hints in _CROSS_REPO_HINTS.items():
        if other_key == repo_key:
            continue
        if any(h in low for h in hints):
            repos.append(other_key)
    return repos


def extract_media_urls(texts: Iterable[str]) -> List[str]:
    """Extract deduplicated media and Gist URLs from markdown/HTML texts."""
    urls: List[str] = []
    seen = set()

    def _add(url: str) -> None:
        cleaned = url.rstrip(".,;:!?]>")
        if cleaned and cleaned not in seen:
            seen.add(cleaned)
            urls.append(cleaned)

    for raw in texts:
        text = _HTML_COMMENT_RE.sub("", raw or "")
        for m in _MARKDOWN_IMG_RE.finditer(text):
            _add(m.group(1))
        for m in _HTML_MEDIA_SRC_RE.finditer(text):
            _add(m.group(1))
        for m in _URL_RE.finditer(text):
            candidate = m.group(0).rstrip(".,;:!?]>")
            if _MEDIA_OR_GIST_URL_RE.search(candidate):
                _add(candidate)
    return urls


def probe_url(url: str, timeout: float = 5.0) -> Dict[str, Any]:
    """Probe HTTP status and Content-Type for a media/gist URL."""
    headers = {"User-Agent": "BeeCount-Triage-Toolkit/1.0"}
    for method in ("HEAD", "GET"):
        req = urllib.request.Request(url, headers=headers, method=method)
        if method == "GET":
            req.add_header("Range", "bytes=0-0")
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return {
                    "url": url,
                    "ok": 200 <= resp.status < 400,
                    "status": resp.status,
                    "content_type": resp.headers.get("Content-Type", ""),
                    "method": method,
                }
        except urllib.error.HTTPError as exc:
            if method == "HEAD" and exc.code in (403, 405, 501):
                continue
            return {
                "url": url,
                "ok": False,
                "status": exc.code,
                "content_type": exc.headers.get("Content-Type", "") if exc.headers else "",
                "method": method,
                "error": str(exc.reason),
            }
        except Exception as exc:  # noqa: BLE001
            return {
                "url": url,
                "ok": False,
                "status": None,
                "content_type": "",
                "method": method,
                "error": str(exc),
            }
    return {"url": url, "ok": False, "status": None, "content_type": "", "error": "unreachable"}


_DOMAIN_ANCHORS = (
    "同步",
    "分类",
    "标签",
    "小组件",
    "预算",
    "账户",
    "币种",
    "小数",
    "快捷指令",
    "隐私",
    "权限",
    "备份",
    "导入",
    "导出",
    "信用卡",
    "共享账本",
    "邀请码",
    "皮肤",
    "WebDAV",
)


def scan_markdown_precedents(
    path: Path,
    keywords: Sequence[str],
    *,
    max_matches: int = 8,
) -> List[Dict[str, Any]]:
    """Scan a markdown guard/decision doc for sections or table rows matching keywords."""
    if not path.exists() or not keywords:
        return []
    try:
        text = path.read_text(encoding="utf-8")
    except OSError:
        return []

    expanded: List[str] = []
    seen_kw = set()
    joined_kw = " ".join(keywords)
    for k in keywords:
        kl = k.strip().lower()
        if len(kl) >= 2 and kl not in seen_kw:
            seen_kw.add(kl)
            expanded.append(kl)
    for anchor in _DOMAIN_ANCHORS:
        al = anchor.lower()
        if al in joined_kw.lower() and al not in seen_kw:
            seen_kw.add(al)
            expanded.append(al)
    lower_keywords = expanded
    if not lower_keywords:
        return []

    matches: List[Dict[str, Any]] = []
    current_heading = ""
    for line_no, raw_line in enumerate(text.splitlines(), start=1):
        stripped = raw_line.strip()
        if not stripped:
            continue
        if re.match(r"^#{1,6}\s+", stripped):
            current_heading = stripped.lstrip("#").strip()
            continue
        if re.match(r"^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?$", stripped):
            continue

        low_line = stripped.lower()
        hits = [kw for kw in lower_keywords if kw in low_line]
        if not hits:
            continue
        matches.append(
            {
                "source": str(path),
                "line": line_no,
                "section": current_heading,
                "matched_keywords": hits,
                "score": len(hits),
                "excerpt": stripped[:280],
            }
        )

    matches.sort(key=lambda m: (-m["score"], m["line"]))
    return matches[:max_matches]


def _extract_grading_labels(labels: Sequence[str]) -> Dict[str, Any]:
    priorities = [lb for lb in labels if lb in PRIORITY_LABELS]
    tracks = [lb for lb in labels if lb in TRACK_LABELS]
    statuses = [lb for lb in labels if lb in GRADING_STATUS_LABELS]
    return {
        "priority": priorities[0] if priorities else None,
        "track": tracks[0] if tracks else None,
        "statuses": statuses,
        "all_grading": [lb for lb in labels if lb in _GRADING_LABEL_SET],
    }


def _fetch_linked_issues(
    repo_key: str,
    local_numbers: Sequence[int],
    cross_refs: Sequence[str],
) -> List[Dict[str, Any]]:
    cfg = get_repo(repo_key)
    targets: List[Tuple[str, int]] = [(cfg.github, n) for n in local_numbers]
    for ref in cross_refs:
        if "#" in ref:
            gh_repo, num_str = ref.rsplit("#", 1)
            if num_str.isdigit():
                targets.append((gh_repo, int(num_str)))

    results: List[Dict[str, Any]] = []
    seen = set()
    for gh_repo, num in targets:
        key = (gh_repo.lower(), num)
        if key in seen:
            continue
        seen.add(key)
        try:
            data = run_gh(["api", f"repos/{gh_repo}/issues/{num}"], parse_json=True)
        except GhCommandError as exc:
            results.append({"repo": gh_repo, "number": num, "error": str(exc)})
            continue
        label_names = [str(lb.get("name", "")) for lb in (data.get("labels") or []) if lb.get("name")]
        results.append(
            {
                "repo": gh_repo,
                "number": num,
                "title": data.get("title", ""),
                "state": data.get("state", ""),
                "url": data.get("html_url", ""),
                "is_pr": "pull_request" in data,
                "labels": label_names,
                "grading": _extract_grading_labels(label_names),
            }
        )
    return results


def _search_candidates(
    repo_key: str,
    current_number: int,
    keywords: Sequence[str],
    search_repos: Sequence[str],
    *,
    max_candidates: int = 12,
) -> List[Dict[str, Any]]:
    if not keywords:
        return []

    queries: List[str] = []
    if len(keywords) >= 2:
        queries.append(f"{keywords[0]} {keywords[1]}")
    queries.append(keywords[0])
    if len(keywords) >= 2 and keywords[1] != keywords[0]:
        queries.append(keywords[1])

    candidates: List[Dict[str, Any]] = []
    seen = set()
    current_gh = get_repo(repo_key).github.lower()

    for rk in search_repos:
        gh_repo = get_repo(rk).github
        repo_hits = 0
        # NOTE: Never pass `--state all` to `gh search issues`; omitting --state returns open + closed.
        for query in queries:
            if repo_hits >= 6 and query != queries[0]:
                break
            for subcmd, extra_args, kind in (
                ("issues", [], "issue"),
                ("prs", ["--state", "open"], "pr"),
            ):
                try:
                    rows = run_gh(
                        [
                            "search",
                            subcmd,
                            "--repo",
                            gh_repo,
                            *extra_args,
                            "--limit",
                            "8",
                            "--json",
                            "number,title,state,url,labels,updatedAt",
                            query,
                        ],
                        parse_json=True,
                    ) or []
                except GhCommandError:
                    continue

                for row in rows:
                    num = int(row.get("number") or 0)
                    if not num:
                        continue
                    if gh_repo.lower() == current_gh and num == current_number:
                        continue
                    dedup_key = (gh_repo.lower(), num)
                    if dedup_key in seen:
                        continue
                    seen.add(dedup_key)
                    raw_labels = row.get("labels") or []
                    label_names = [
                        str(lb.get("name", "")) if isinstance(lb, Mapping) else str(lb)
                        for lb in raw_labels
                    ]
                    candidates.append(
                        {
                            "repo": rk,
                            "github": gh_repo,
                            "type": kind,
                            "number": num,
                            "title": row.get("title", ""),
                            "state": str(row.get("state", "")).lower(),
                            "url": row.get("url", ""),
                            "labels": label_names,
                            "updated_at": row.get("updatedAt", ""),
                        }
                    )
                    repo_hits += 1
                    if len(candidates) >= max_candidates:
                        return candidates

    return candidates[:max_candidates]


_TITLE_TAG_RE = re.compile(r"^\s*(?:\[[^\]]*\]\s*)+")
_NON_WORD_RE = re.compile(r"[\W_]+")


def _normalize_title(text: Any) -> str:
    """Lowercase a title and drop whitespace/punctuation; a bare ``[Bug]``-style tag yields ``""``.

    Tag-only titles still exist (``[Bug]``, ``[Question]``). Left in, the bare ``bug`` /
    ``question`` would be "contained" in every same-type title and match all of them.
    """
    raw = str(text or "")
    if not _NON_WORD_RE.sub("", _TITLE_TAG_RE.sub("", raw, count=1)):
        return ""
    return _NON_WORD_RE.sub("", raw).lower()


def _extract_issue_refs(body: str) -> Tuple[Set[int], Set[str]]:
    """Return (same-repo issue numbers, lowercased ``owner/repo#N`` refs) written in a body.

    Reference syntax is shared with the PR lint's linked-issue detection. HTML comments are
    skipped so the PR template's hidden ``Closes #123`` hint never counts.
    """
    text = pr_lint.HTML_COMMENT_RE.sub("", body or "")
    cross_refs = {
        f"{match.group(1).lower()}#{int(match.group(2))}"
        for match in pr_lint.CROSS_REPO_ISSUE_RE.finditer(text)
    }
    local_numbers = {int(match.group(1)) for match in pr_lint.LOCAL_ISSUE_RE.finditer(text)}
    return local_numbers, cross_refs


def _body_references_issue(
    body: Any, *, body_repo: str, target_repo: str, target_number: int
) -> bool:
    """Check whether ``body`` (written in ``body_repo``) references ``target_repo#target_number``.

    ``body_repo`` / ``target_repo`` are lowercased ``owner/repo`` names: a bare ``#N`` only
    refers to the repo the text lives in; other repos need the ``owner/repo#N`` form.
    """
    if not isinstance(body, str) or not target_repo:
        return False
    local_numbers, cross_refs = _extract_issue_refs(body)
    if f"{target_repo}#{target_number}" in cross_refs:
        return True
    return body_repo == target_repo and target_number in local_numbers


def _is_related_open_issue(
    candidate: Mapping[str, Any], item_meta: Mapping[str, Any]
) -> bool:
    """Decide whether a recalled candidate is an open Issue truly related to the current item.

    Keyword recall alone is no evidence of a duplicate (``记账`` matches almost every Issue),
    so a candidate counts only when it carries the ``duplicate`` label, shares a normalized
    title, or cross-references the item in a body available in the context.
    """
    if str(candidate.get("type") or "").lower() != "issue":
        return False
    if str(candidate.get("state") or "").lower() != "open":
        return False

    if "duplicate" in {str(lb).strip().lower() for lb in (candidate.get("labels") or ())}:
        return True

    candidate_title = _normalize_title(candidate.get("title"))
    item_title = _normalize_title(item_meta.get("title"))
    if (
        candidate_title
        and item_title
        and (candidate_title in item_title or item_title in candidate_title)
    ):
        return True

    try:
        candidate_number = int(candidate.get("number"))
        item_number = int(item_meta.get("number"))
    except (TypeError, ValueError):
        return False
    candidate_repo = str(candidate.get("github") or "").strip().lower()
    item_repo = str(item_meta.get("github") or "").strip().lower()
    if _body_references_issue(
        item_meta.get("body"),
        body_repo=item_repo,
        target_repo=candidate_repo,
        target_number=candidate_number,
    ):
        return True
    # Recall rows carry no body today; a back-reference counts only when a body is available.
    return _body_references_issue(
        candidate.get("body"),
        body_repo=candidate_repo,
        target_repo=item_repo,
        target_number=item_number,
    )


def summarize_community_signal(
    *,
    item_meta: Mapping[str, Any],
    comments: Sequence[Mapping[str, Any]],
    reactions: Mapping[str, Any],
    similar_candidates: Sequence[Mapping[str, Any]],
) -> Dict[str, Any]:
    """Summarize community demand without turning it into a blocking gate."""
    author = str(item_meta.get("author") or "").strip().lower()
    external_commenters = set()
    external_comment_count = 0
    for comment in comments:
        login = str(comment.get("author") or "").strip()
        if not login or login.lower() == author:
            continue
        if is_maintainer_or_bot(
            login,
            str(comment.get("author_association") or ""),
            str(comment.get("user_type") or ""),
        ):
            continue
        external_commenters.add(login.lower())
        external_comment_count += 1

    # Only open Issues verifiably related to this item count as duplicates; mere keyword
    # recall does not. The recall list itself is left untouched for duplicate checking.
    related_open_issue_refs = [
        candidate.get("number")
        for candidate in similar_candidates
        if _is_related_open_issue(candidate, item_meta)
    ]
    related_open_issues = len(related_open_issue_refs)
    if isinstance(reactions.get("total_count"), (int, float)):
        reaction_total = int(reactions["total_count"])
    else:
        reaction_total = sum(
            int(value or 0)
            for key, value in reactions.items()
            if key != "url" and isinstance(value, (int, float))
        )

    if (
        len(external_commenters) >= 3
        or external_comment_count >= 5
        or related_open_issues >= 2
    ):
        level = "high"
    elif (
        len(external_commenters) >= 1
        or external_comment_count >= 2
        or related_open_issues >= 1
        or reaction_total >= 1
    ):
        level = "medium"
    else:
        level = "low"

    return {
        "level": level,
        "external_commenters": len(external_commenters),
        "external_comment_count": external_comment_count,
        "related_open_issues": related_open_issues,
        "related_open_issue_refs": related_open_issue_refs,
        "reaction_total": reaction_total,
    }


def collect_context(
    repo_key: str,
    item_type: str,
    number: int,
    *,
    probe_media: bool = True,
) -> Dict[str, Any]:
    """Collect complete structured triage context for an Issue or PR."""
    norm_repo = normalize_repo_key(repo_key)
    norm_type = item_type.strip().lower()
    if norm_type not in {"issue", "pr"}:
        raise ValueError(f"Unsupported item_type: {item_type!r}")
    cfg = get_repo(norm_repo)

    issue_data = run_gh(
        ["api", f"repos/{cfg.github}/issues/{number}"],
        parse_json=True,
    )
    if norm_type == "issue" and "pull_request" in issue_data:
        raise ValueError(
            f"{cfg.github}#{number} is a Pull Request, not an Issue; re-run with --type pr"
        )
    comments_raw = run_gh(
        ["api", "--paginate", f"repos/{cfg.github}/issues/{number}/comments"],
        parse_json=True,
    ) or []

    label_names = [
        str(lb.get("name", ""))
        for lb in (issue_data.get("labels") or [])
        if lb.get("name")
    ]
    comments = [
        {
            "id": c.get("id"),
            "author": (c.get("user") or {}).get("login"),
            "user_type": (c.get("user") or {}).get("type"),
            "author_association": c.get("author_association"),
            "created_at": c.get("created_at"),
            "updated_at": c.get("updated_at"),
            "body": c.get("body") or "",
        }
        for c in comments_raw
    ]

    item_meta: Dict[str, Any] = {
        "repo": norm_repo,
        "github": cfg.github,
        "type": norm_type,
        "number": number,
        "title": issue_data.get("title") or "",
        "body": issue_data.get("body") or "",
        "state": issue_data.get("state") or "",
        "url": issue_data.get("html_url") or "",
        "author": (issue_data.get("user") or {}).get("login"),
        "author_association": issue_data.get("author_association"),
        "labels": label_names,
        "grading": _extract_grading_labels(label_names),
        "created_at": issue_data.get("created_at"),
        "updated_at": issue_data.get("updated_at"),
    }

    pr_details: Optional[Dict[str, Any]] = None
    lint_result: Optional[Dict[str, Any]] = None
    linked_issues: List[Dict[str, Any]] = []
    reviews: List[Dict[str, Any]] = []

    if norm_type == "pr":
        pr_raw = run_gh(
            ["api", f"repos/{cfg.github}/pulls/{number}"],
            parse_json=True,
        )
        reviews_raw = run_gh(
            ["api", "--paginate", f"repos/{cfg.github}/pulls/{number}/reviews"],
            parse_json=True,
        ) or []
        files_raw = run_gh(
            ["api", "--paginate", f"repos/{cfg.github}/pulls/{number}/files"],
            parse_json=True,
        ) or []

        reviews = [
            {
                "id": r.get("id"),
                "author": (r.get("user") or {}).get("login"),
                "author_association": r.get("author_association"),
                "state": r.get("state"),
                "submitted_at": r.get("submitted_at"),
                "commit_id": r.get("commit_id"),
                "body": r.get("body") or "",
            }
            for r in reviews_raw
        ]

        files_summary = [
            {
                "filename": f.get("filename"),
                "status": f.get("status"),
                "additions": f.get("additions", 0),
                "deletions": f.get("deletions", 0),
                "changes": f.get("changes", 0),
                "patch_preview": str(f.get("patch") or "")[:500],
            }
            for f in files_raw
        ]

        pr_details = {
            "draft": bool(pr_raw.get("draft", False)),
            "merged": bool(pr_raw.get("merged", False)),
            "mergeable": pr_raw.get("mergeable"),
            "mergeable_state": pr_raw.get("mergeable_state"),
            "base_ref": (pr_raw.get("base") or {}).get("ref"),
            "base_sha": (pr_raw.get("base") or {}).get("sha"),
            "head_ref": (pr_raw.get("head") or {}).get("ref"),
            "head_sha": (pr_raw.get("head") or {}).get("sha"),
            "additions": pr_raw.get("additions", 0),
            "deletions": pr_raw.get("deletions", 0),
            "changed_files": pr_raw.get("changed_files", len(files_summary)),
            "files": files_summary,
        }

        lint_result = pr_lint.lint_pr(
            repo_key=norm_repo,
            title=item_meta["title"],
            body=item_meta["body"],
            files=files_raw,
            author_association=str(item_meta.get("author_association") or "NONE"),
        )
        signals = lint_result.get("signals") or {}
        linked_issues = _fetch_linked_issues(
            norm_repo,
            signals.get("linked_issues") or [],
            signals.get("cross_repo_refs") or [],
        )

    keywords = extract_keywords(item_meta["title"], item_meta["body"])
    combined_text = "\n".join(
        [item_meta["title"], item_meta["body"]] + [c["body"] for c in comments]
    )
    search_repos = detect_target_repos(norm_repo, combined_text)
    similar_candidates = _search_candidates(
        norm_repo,
        number,
        keywords,
        search_repos,
        max_candidates=12,
    )

    community_signal = summarize_community_signal(
        item_meta=item_meta,
        comments=comments,
        reactions=issue_data.get("reactions") or {},
        similar_candidates=similar_candidates,
    )
    item_meta["community_signal"] = community_signal

    private_doc = (
        PRIVATE_DECISIONS_PATH
        if PRIVATE_DECISIONS_PATH.exists()
        else LEGACY_DECISIONS_PATH
    )
    precedents = {
        "public_guards": scan_markdown_precedents(PUBLIC_GUARDS_PATH, keywords),
        "private_decisions": scan_markdown_precedents(private_doc, keywords),
    }

    media_urls = extract_media_urls(
        [item_meta["body"]]
        + [c["body"] for c in comments]
        + [r["body"] for r in reviews]
    )
    media_checks = [
        probe_url(u) if probe_media else {"url": u, "probed": False}
        for u in media_urls
    ]

    return {
        "item": item_meta,
        "comments": comments,
        "reviews": reviews,
        "pr": pr_details,
        "pr_lint": lint_result,
        "linked_issues": linked_issues,
        "keywords": keywords,
        "searched_repos": search_repos,
        "similar_candidates": similar_candidates,
        "precedents": precedents,
        "media_urls": media_checks,
        "community_signal": community_signal,
    }


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Collect triage context for a BeeCount Issue or PR."
    )
    parser.add_argument(
        "--repo", required=True, help="Repository key: app, cloud, or web."
    )
    parser.add_argument(
        "--type",
        dest="item_type",
        required=True,
        choices=("issue", "pr"),
        help="Item type: issue or pr.",
    )
    parser.add_argument(
        "--number", required=True, type=int, help="Issue or PR number."
    )
    parser.add_argument(
        "--no-network-probe",
        action="store_true",
        help="Skip HTTP HEAD/GET probing of extracted media and Gist URLs.",
    )
    parser.add_argument(
        "--output",
        help="Write JSON output to file path instead of stdout.",
    )
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        repo_key = normalize_repo_key(args.repo)
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    try:
        context = collect_context(
            repo_key,
            args.item_type,
            args.number,
            probe_media=not args.no_network_probe,
        )
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2
    except GhCommandError as exc:
        print(f"Error collecting context: {exc}", file=sys.stderr)
        return 1

    if args.output:
        out_path = Path(args.output)
        out_path.parent.mkdir(parents=True, exist_ok=True)
        out_path.write_text(
            json.dumps(context, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
    else:
        print_json(context)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
