#!/usr/bin/env python3
"""Deterministic PR compliance linter and Stage-0 risk signal extractor for BeeCount."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Mapping, Optional, Sequence, Tuple

if __package__ in (None, ""):
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    from triage.common import (
        AUTO_COMMENT_SIGNATURE,
        MAINTAINER_ASSOCIATIONS,
        PR_LINT_MARKER,
        GhCommandError,
        get_repo,
        normalize_repo_key,
        print_json,
        run_gh,
    )
else:
    from .common import (
        AUTO_COMMENT_SIGNATURE,
        MAINTAINER_ASSOCIATIONS,
        PR_LINT_MARKER,
        GhCommandError,
        get_repo,
        normalize_repo_key,
        print_json,
        run_gh,
    )

CONVENTIONAL_TITLE_RE = re.compile(
    r"^(feat|fix|refactor|style|perf|test|docs|chore|ci|revert|build)"
    r"(\([a-z0-9._/-]+\))?: (.+)$"
)
CHINESE_CHAR_RE = re.compile(r"[\u4e00-\u9fff]")
TRAILING_PUNCT_RE = re.compile(r"[。.!！?？]$")
HTML_COMMENT_RE = re.compile(r"<!--.*?-->", re.DOTALL)

TIER_B_PREFIXES: Tuple[str, ...] = (
    "lib/pages/",
    "lib/widgets/",
    "packages/beecount_business_ui/",
    "lib/styles/",
    "assets/header_skins/",
    "android/app/src/main/res/",
    "ios/Runner/",
    "frontend/apps/web/src/",
    "src/pages/",
    "src/components/",
)

WEB_SQLITE_INDEX_RE = re.compile(r"(^|/)data/docs-index.*\.sqlite$", re.IGNORECASE)

CLA_CHECKED_RE = re.compile(
    r"^\s*[-*]\s*\[[xX]\]\s*.*(贡献者许可条款|Contributor License Terms)",
    re.IGNORECASE,
)
CLA_UNCHECKED_RE = re.compile(
    r"^\s*[-*]\s*\[\s\]\s*.*(贡献者许可条款|Contributor License Terms)",
    re.IGNORECASE,
)

WHAT_WHY_HEADING_RE = re.compile(
    r"^\s*#{1,6}\s*.*(变更说明|what\s*&?\s*why|改动说明|修改说明|背景与目标|变更内容)",
    re.IGNORECASE | re.MULTILINE,
)
SELF_TEST_HEADING_RE = re.compile(
    r"^\s*#{1,6}\s*.*(自测情况|self[- ]?tested?|测试情况|验证情况)",
    re.IGNORECASE | re.MULTILINE,
)

CHECKBOX_CHECKED_RE = re.compile(r"^\s*[-*]\s*\[[xX]\]\s*(.+)$")
META_NA_CHECKBOX_RE = re.compile(
    r"^\s*[-*]\s*\[[xX]\]\s*(不适用或未执行|N/?A\s+or\s+not\s+run)",
    re.IGNORECASE,
)
POSITIVE_VERIFY_ITEM_RE = re.compile(
    r"(flutter\s+analyze|flutter\s+test|真机|real\s+device|模拟器|simulator|emulator|"
    r"控件测试|widget\s+test|后端测试|pytest|前端构建|pnpm\s+build|pnpm\s+test|"
    r"本地运行|running\s+locally|ui\s*或可见行为变更|ui\s+or\s+visible\s+behavior|"
    r"涉及文案变更|copy\s+changes|gen-l10n|单元测试|集成测试)",
    re.IGNORECASE,
)
CONTRADICTION_CLAIM_RE = re.compile(
    r"(未执行|未运行|无法执行|无法构建|无法获取|暂未执行|没有执行|未测试|"
    r"not\s+run|cannot\s+run|unable\s+to\s+(?:run|build|test))",
    re.IGNORECASE,
)

# Empty unmodified hints from App & Cloud PULL_REQUEST_TEMPLATE.md
EMPTY_TEMPLATE_HINT_RES = (
    re.compile(r"（\s*不适用\s*/\s*未执行\s*[：:]\s*）"),
    re.compile(r"\(\s*不适用\s*/\s*未执行\s*[：:]\s*\)"),
    re.compile(r"，\s*不适用\s*/\s*未执行\s*[：:]\s*(?=[）)])"),
    re.compile(r"（\s*不适用\s*[：:]\s*）"),
    re.compile(r"\(\s*N/?A\s*/\s*not\s+run\s*:\s*\)", re.IGNORECASE),
    re.compile(r",\s*N/?A\s*/\s*not\s+run\s*:\s*(?=\))", re.IGNORECASE),
    re.compile(r"\(\s*N/?A\s*:\s*\)", re.IGNORECASE),
)

MEDIA_EVIDENCE_RE = re.compile(
    r"(!\[[^\]]*\]\([^)]+\)|<img\b|<video\b|"
    r"https?://[^\s)\"'>]+\.(?:png|jpe?g|webp|gif|mp4|mov|webm)(?:\?[^\s)\"'>]*)?|"
    r"https?://(?:github\.com/user-attachments/assets/|user-attachments\.githubusercontent\.com/|"
    r"gist\.githubusercontent\.com/|raw\.githubusercontent\.com/[^\s)\"'>]+\.(?:png|jpe?g|webp|gif|mp4|mov)))",
    re.IGNORECASE,
)
UI_CHECKBOX_CHECKED_RE = re.compile(
    r"^\s*[-*]\s*\[[xX]\]\s*.*(UI\s*或可见行为变更|UI\s+or\s+visible\s+behavior)",
    re.IGNORECASE | re.MULTILINE,
)
UI_CHECKBOX_LINE_RE = re.compile(
    r"^\s*[-*]\s*\[[ xX]\]\s*.*(UI\s*或可见行为变更|UI\s+or\s+visible\s+behavior).*$",
    re.IGNORECASE | re.MULTILINE,
)
UI_EXPLICIT_REASON_RE = re.compile(
    r"(纯新增|纯重构|无视觉变化|无\s*UI\s*变化|不涉及\s*UI|无法运行|无真机|无模拟器|"
    r"暂无法提供截图|无法截图|仅代码整理|仅内部重构)",
    re.IGNORECASE,
)
UI_NA_LINE_REASON_RE = re.compile(
    r"(?:不适用|N/?A)\s*[：:]\s*[^\s）)/]{2,}",
    re.IGNORECASE,
)

ISSUE_CLOSING_RE = re.compile(
    r"\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?)\s+"
    r"(?:(?:[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)?#(\d+))",
    re.IGNORECASE,
)
CROSS_REPO_ISSUE_RE = re.compile(
    r"\b([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)#(\d+)\b"
)
LOCAL_ISSUE_RE = re.compile(r"(?<![A-Za-z0-9_./-])#(\d+)\b")

DB_OR_SYNC_RE = re.compile(
    r"(database|db_migration|schema|migrations/|alembic/|sync_engine|"
    r"lib/cloud/sync/|/sync/|snapshot_mutator|sync_service|tables\.dart|\.sql$)",
    re.IGNORECASE,
)
SKIN_ASSETS_RE = re.compile(
    r"(assets/header_skins/|header_skins|header-skins|lib/styles/header_skin|\.frag$)",
    re.IGNORECASE,
)
SECURITY_PRIVACY_RE = re.compile(
    r"(privacy|auth|security|token|credential|keychain|keystore|crypto|"
    r"AndroidManifest\.xml|Info\.plist|PrivacyInfo\.xcprivacy|"
    r"permissions|invite|rate_limit|cors|webview)",
    re.IGNORECASE,
)
TEST_FILE_RE = re.compile(
    r"((?:^|/)tests?/|integration_test/|androidTest/|_test\.dart$|"
    r"\.(?:test|spec)\.(?:ts|tsx|js|jsx)$|(?:^|/)test_[^/]+\.py$)",
    re.IGNORECASE,
)


def _norm_path(path: str) -> str:
    cleaned = path.replace("\\", "/").strip()
    while cleaned.startswith("./"):
        cleaned = cleaned[2:]
    return cleaned


def _normalize_files(files: Any) -> List[Dict[str, Any]]:
    """Accept list of filenames, list of GitHub file objects, or {'files': [...]}."""
    if isinstance(files, Mapping) and "files" in files:
        raw_items = files["files"]
    elif isinstance(files, Sequence) and not isinstance(files, (str, bytes)):
        raw_items = files
    else:
        raw_items = []

    normalized: List[Dict[str, Any]] = []
    for item in raw_items:
        if isinstance(item, str):
            normalized.append(
                {
                    "filename": _norm_path(item),
                    "additions": 0,
                    "deletions": 0,
                    "status": "modified",
                }
            )
        elif isinstance(item, Mapping):
            fname = str(item.get("filename") or item.get("path") or "").strip()
            if not fname:
                continue
            normalized.append(
                {
                    "filename": _norm_path(fname),
                    "additions": int(item.get("additions") or 0),
                    "deletions": int(item.get("deletions") or 0),
                    "status": str(item.get("status") or "modified").lower(),
                }
            )
    return normalized


def _is_tier_s_file(path: str) -> bool:
    low = path.lower()
    base = Path(path).name.upper()
    if low.endswith(".md"):
        return True
    if low.startswith(("docs/", "i18n/", ".github/")):
        return True
    if low.startswith("lib/l10n/") and low.endswith(".arb"):
        return True
    if base.startswith("LICENSE") or base.startswith("NOTICE") or base == "THIRD-PARTY-NOTICES.MD":
        return True
    return False


def classify_diff_tier(repo_key: str, file_paths: Sequence[str]) -> str:
    """Classify changed files into Tier S (docs/l10n/config), Tier B (UI), or Tier A (logic)."""
    _ = repo_key
    norm_paths = [_norm_path(p) for p in file_paths if str(p).strip()]
    if not norm_paths:
        return "Tier A"
    if all(_is_tier_s_file(p) for p in norm_paths):
        return "Tier S"
    for p in norm_paths:
        if any(p.startswith(prefix) for prefix in TIER_B_PREFIXES):
            return "Tier B"
    return "Tier A"


def suggest_title(title: str, file_paths: Sequence[str], repo_key: str) -> str:
    """Suggest a Chinese Conventional Commit PR title."""
    raw = (title or "").strip()
    loose_match = re.match(
        r"^(feat|fix|refactor|style|perf|test|docs|chore|ci|revert|build)"
        r"(?:\(([^)]+)\))?\s*[:：]\s*(.+)$",
        raw,
        re.IGNORECASE,
    )
    if loose_match:
        commit_type = loose_match.group(1).lower()
        raw_scope = (loose_match.group(2) or "").strip().lower()
        clean_scope = re.sub(r"[^a-z0-9._/-]+", "-", raw_scope).strip("-")
        scope = f"({clean_scope})" if clean_scope else ""
        subject = loose_match.group(3).strip()
    else:
        scope = ""
        # Strip loose leading prefix like "[Bug] foo"
        stripped = re.sub(r"^\[[^\]]+\]\s*", "", raw).strip()
        subject = stripped or raw
        low = raw.lower()
        tier = classify_diff_tier(repo_key, file_paths)
        if tier == "Tier S":
            commit_type = "docs"
        elif file_paths and all(TEST_FILE_RE.search(p) for p in file_paths):
            commit_type = "test"
        elif any(k in low for k in ("feat", "add ", "新增", "支持", "实现")):
            commit_type = "feat"
        elif any(k in low for k in ("refactor", "重构")):
            commit_type = "refactor"
        elif any(k in low for k in ("perf", "优化", "性能")):
            commit_type = "perf"
        else:
            commit_type = "fix"

    # Strip trailing Chinese/ASCII sentence punctuation
    subject = re.sub(r"[。.!！?？]+$", "", subject).strip()
    if not subject:
        subject = "补充中文变更概述"

    if not CHINESE_CHAR_RE.search(subject):
        short_en = subject[:32].rstrip()
        subject = f"请用中文简述改动（原题：{short_en}）"

    if len(subject) > 65:
        subject = subject[:62].rstrip() + "..."

    return f"{commit_type}{scope}: {subject}"


def _strip_empty_template_hints(line: str) -> str:
    cleaned = line
    for regex in EMPTY_TEMPLATE_HINT_RES:
        cleaned = regex.sub("", cleaned)
    return cleaned


def _extract_meaningful_description(body: str) -> str:
    """Strip HTML comments, template headings, checkboxes, and boilerplate from PR body."""
    no_comments = HTML_COMMENT_RE.sub("", body or "")
    kept_lines: List[str] = []
    in_ignored_section = False

    for raw_line in no_comments.splitlines():
        line = raw_line.strip()
        if not line:
            continue
        if re.match(r"^#{1,6}\s+", line):
            if re.search(
                r"(关联\s*Issue|Related\s+Issue|自测情况|Self[- ]?test|贡献者许可条款|Contributor\s+License)",
                line,
                re.IGNORECASE,
            ):
                in_ignored_section = True
            else:
                in_ignored_section = False
            continue
        if in_ignored_section:
            continue
        if re.match(r"^[-*]\s*\[[ xX]\]", line):
            continue
        if re.match(r"^[-*_]{3,}$", line):
            continue
        if re.match(r"^[-*]?\s*\*\*实测基线与候选提交", line):
            continue
        if re.match(r"^[-*]?\s*验证类型（", line):
            continue
        # Remove closing issue keywords when measuring description substance
        cleaned = ISSUE_CLOSING_RE.sub("", line)
        cleaned = re.sub(r"\b(?:close[sd]?|fix(?:e[sd])?|resolve[sd]?)\s*$", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"[`*_>#\[\]()\-]+", " ", cleaned).strip()
        if cleaned:
            kept_lines.append(cleaned)

    return " ".join(kept_lines).strip()


def _extract_issue_links(body: str) -> Tuple[List[int], List[int], List[str]]:
    """Extract local issue numbers, closing issue numbers, and cross-repo refs (ignoring comments)."""
    no_comments = HTML_COMMENT_RE.sub("", body or "")
    cross_refs: List[str] = []
    cross_spans: List[Tuple[int, int]] = []
    for match in CROSS_REPO_ISSUE_RE.finditer(no_comments):
        ref = f"{match.group(1)}#{match.group(2)}"
        if ref not in cross_refs:
            cross_refs.append(ref)
        cross_spans.append(match.span())

    def _inside_cross(pos: int) -> bool:
        return any(start <= pos < end for start, end in cross_spans)

    closing: List[int] = []
    for match in ISSUE_CLOSING_RE.finditer(no_comments):
        num = int(match.group(1))
        if num not in closing:
            closing.append(num)

    linked: List[int] = list(closing)
    for match in LOCAL_ISSUE_RE.finditer(no_comments):
        if _inside_cross(match.start()):
            continue
        num = int(match.group(1))
        if num not in linked:
            linked.append(num)

    return sorted(linked), sorted(closing), cross_refs


def _compute_signals(
    repo_key: str,
    title: str,
    body: str,
    norm_files: Sequence[Mapping[str, Any]],
    tier: str,
) -> Dict[str, Any]:
    file_paths = [str(f["filename"]) for f in norm_files]
    additions = sum(int(f.get("additions") or 0) for f in norm_files)
    deletions = sum(int(f.get("deletions") or 0) for f in norm_files)
    new_files = sum(1 for f in norm_files if str(f.get("status") or "").lower() == "added")
    linked_issues, closing_issues, cross_repo_refs = _extract_issue_links(body)

    title_is_feat = bool(re.match(r"^feat(\([^)]+\))?:", (title or "").strip(), re.IGNORECASE))
    large_unlinked_feature = (
        additions >= 150
        and not linked_issues
        and not cross_repo_refs
        and (title_is_feat or new_files >= 3)
    )

    return {
        "repo": repo_key,
        "tier": tier,
        "file_count": len(file_paths),
        "new_file_count": new_files,
        "additions": additions,
        "deletions": deletions,
        "linked_issues": linked_issues,
        "closing_issues": closing_issues,
        "cross_repo_refs": cross_repo_refs,
        "large_unlinked_feature": large_unlinked_feature,
        "touches_db_or_sync": any(DB_OR_SYNC_RE.search(p) for p in file_paths),
        "touches_skin_assets": any(SKIN_ASSETS_RE.search(p) for p in file_paths),
        "touches_security_or_privacy": any(SECURITY_PRIVACY_RE.search(p) for p in file_paths),
        "has_test_files": any(TEST_FILE_RE.search(p) for p in file_paths),
    }


def lint_pr(
    repo_key: str,
    title: str,
    body: str,
    files: Any,
    author_association: str = "NONE",
) -> Dict[str, Any]:
    """Run all deterministic PR compliance checks and compute Stage-0 risk signals."""
    norm_repo = normalize_repo_key(repo_key)
    cfg = get_repo(norm_repo)
    norm_files = _normalize_files(files)
    file_paths = [str(f["filename"]) for f in norm_files]
    tier = classify_diff_tier(norm_repo, file_paths)
    signals = _compute_signals(norm_repo, title or "", body or "", norm_files, tier)

    assoc_upper = (author_association or "NONE").strip().upper()
    if assoc_upper in MAINTAINER_ASSOCIATIONS:
        return {
            "repo": norm_repo,
            "skipped": True,
            "skip_reason": f"author_association={assoc_upper}",
            "passed": True,
            "tier": tier,
            "suggested_title": None,
            "errors": [],
            "warnings": [],
            "checks": {},
            "signals": signals,
        }

    errors: List[Dict[str, Any]] = []
    warnings: List[Dict[str, Any]] = []
    checks: Dict[str, Dict[str, Any]] = {}

    def _add_error(check: str, message: str, **extra: Any) -> None:
        item = {"check": check, "severity": "error", "message": message}
        item.update(extra)
        errors.append(item)

    def _add_warning(check: str, message: str, **extra: Any) -> None:
        item = {"check": check, "severity": "warning", "message": message}
        item.update(extra)
        warnings.append(item)

    body_text = body or ""
    body_no_comments = HTML_COMMENT_RE.sub("", body_text)

    # 1. Title check
    raw_title = (title or "").strip()
    title_issues: List[str] = []
    m_title = CONVENTIONAL_TITLE_RE.match(raw_title)
    if not m_title:
        title_issues.append(
            "不符合 Conventional Commits 格式（需为 `类型(可选范围): 中文说明`，如 `fix(sync): 修复同步异常`）"
        )
    else:
        subject = m_title.group(3).strip()
        if not CHINESE_CHAR_RE.search(subject):
            title_issues.append("标题说明部分须使用中文")
        if TRAILING_PUNCT_RE.search(subject):
            title_issues.append("标题末尾不应带句号、感叹号或问号")
        if len(subject) > 65:
            title_issues.append(f"标题说明部分长度 {len(subject)} 超过 65 字符上限")

    suggested = suggest_title(raw_title, file_paths, norm_repo) if title_issues else None
    if title_issues:
        _add_error(
            "title",
            "PR 标题不规范：" + "；".join(title_issues),
            suggested_title=suggested,
        )
        checks["title"] = {"passed": False, "issues": title_issues, "suggested_title": suggested}
    else:
        checks["title"] = {"passed": True}

    # 2. CLA check (app & cloud only)
    if not cfg.has_cla:
        checks["cla"] = {"passed": True, "status": "exempt"}
    else:
        has_checked_cla = any(
            CLA_CHECKED_RE.match(ln) for ln in body_no_comments.splitlines()
        )
        if has_checked_cla:
            checks["cla"] = {"passed": True}
        else:
            has_unchecked_cla = any(
                CLA_UNCHECKED_RE.match(ln) for ln in body_no_comments.splitlines()
            )
            msg = (
                "尚未勾选「贡献者许可条款 / Contributor License Terms」同意项，请将 `- [ ]` 改为 `- [x]`"
                if has_unchecked_cla
                else "缺少「贡献者许可条款 / Contributor License Terms」确认项，请按 PR 模板补齐并勾选 `- [x]`"
            )
            _add_error("cla", msg)
            checks["cla"] = {"passed": False}

    # 3. Description check
    meaningful_desc = _extract_meaningful_description(body_text)
    meaningful_len = len(re.sub(r"\s+", "", meaningful_desc))
    has_what_why = bool(WHAT_WHY_HEADING_RE.search(body_no_comments))
    if meaningful_len < 15:
        _add_error(
            "description",
            "PR 变更说明过短或仅保留了模板占位内容，请在「变更说明 / What & Why」中写明本次改动内容与原因（至少 15 个有效字符）",
            length=meaningful_len,
        )
        checks["description"] = {
            "passed": False,
            "length": meaningful_len,
            "has_section_heading": has_what_why,
        }
    else:
        if norm_repo in {"app", "cloud"} and not has_what_why:
            _add_warning(
                "description",
                "建议保留模板中的「## 变更说明 / What & Why」小节标题，方便快速核对改动背景与影响",
            )
        checks["description"] = {
            "passed": True,
            "length": meaningful_len,
            "has_section_heading": has_what_why,
        }

    # 4. Self-test section (Tier A & Tier B on app/cloud; exempted for Tier S & web)
    if norm_repo not in {"app", "cloud"} or tier == "Tier S":
        checks["self_test_section"] = {"passed": True, "status": "exempt"}
    else:
        has_self_test = bool(SELF_TEST_HEADING_RE.search(body_no_comments))
        if not has_self_test:
            _add_error(
                "self_test_section",
                f"当前变更为 {tier}，缺少「## 自测情况 / Self-tested」小节，请按 PR 模板补充验证结果或注明未执行原因",
            )
            checks["self_test_section"] = {"passed": False}
        else:
            checks["self_test_section"] = {"passed": True}

    # 5. Checkbox contradiction check (PR #740 pattern)
    contradictions: List[str] = []
    for raw_line in body_no_comments.splitlines():
        if not CHECKBOX_CHECKED_RE.match(raw_line):
            continue
        # Meta-checkbox "- [x] 不适用或未执行（说明原因）" is explicitly valid!
        if META_NA_CHECKBOX_RE.match(raw_line):
            continue
        if not POSITIVE_VERIFY_ITEM_RE.search(raw_line):
            continue
        cleaned_line = _strip_empty_template_hints(raw_line)
        if CONTRADICTION_CLAIM_RE.search(cleaned_line):
            contradictions.append(raw_line.strip())

    if contradictions:
        for quoted in contradictions:
            _add_error(
                "checkbox_contradiction",
                f"自测勾选与文字说明矛盾：`{quoted}`。模板中 `[x]` 表示已实际执行并通过；未执行或无法执行请保持 `[ ]` 并在同行或「不适用或未执行」项写明原因",
                line=quoted,
            )
        checks["checkbox_contradiction"] = {"passed": False, "lines": contradictions}
    else:
        checks["checkbox_contradiction"] = {"passed": True}

    # 6. App l10n sync check
    if not cfg.has_l10n:
        checks["l10n_sync"] = {"passed": True, "status": "exempt"}
    else:
        file_set = set(file_paths)
        l10n_ok = True
        if "lib/l10n/app_zh.arb" in file_set and "lib/l10n/app_zh_TW.arb" not in file_set:
            l10n_ok = False
            _add_error(
                "l10n_sync",
                "修改简体中文文案（`lib/l10n/app_zh.arb`）时须同步更新繁体中文文案（`lib/l10n/app_zh_TW.arb`）",
            )
        extra_locales = [
            f for f in ("lib/l10n/app_ko.arb", "lib/l10n/app_ru.arb") if f in file_set
        ]
        if extra_locales:
            _add_warning(
                "l10n_sync",
                f"检测到改动可选语言文案（{', '.join(f'`{x}`' for x in extra_locales)}），通常无需主动翻译韩/俄语，请确认改动准确无误",
            )
        checks["l10n_sync"] = {"passed": l10n_ok}

    # 7. UI evidence check (Tier B on app/cloud only)
    if norm_repo not in {"app", "cloud"} or tier != "Tier B":
        checks["ui_evidence"] = {"passed": True, "status": "exempt"}
    else:
        has_media = bool(MEDIA_EVIDENCE_RE.search(body_no_comments))
        ui_checked = bool(UI_CHECKBOX_CHECKED_RE.search(body_no_comments))
        cleaned_for_reason = "\n".join(
            _strip_empty_template_hints(ln) for ln in body_no_comments.splitlines()
        )
        ui_lines_cleaned = "\n".join(
            _strip_empty_template_hints(m.group(0))
            for m in UI_CHECKBOX_LINE_RE.finditer(body_no_comments)
        )
        has_reason = bool(
            UI_EXPLICIT_REASON_RE.search(ui_lines_cleaned)
            or UI_NA_LINE_REASON_RE.search(ui_lines_cleaned)
            or UI_EXPLICIT_REASON_RE.search(cleaned_for_reason)
        )

        if has_media:
            checks["ui_evidence"] = {"passed": True, "has_media": True}
        elif ui_checked:
            _add_error(
                "ui_evidence",
                "已勾选「UI 或可见行为变更：已附对照截图/录屏」，但正文未检测到图片、GIF 或录屏链接；请补充同条件前后对照证据，或取消勾选并说明原因",
            )
            checks["ui_evidence"] = {"passed": False, "has_media": False, "ui_checked": True}
        elif has_reason:
            checks["ui_evidence"] = {
                "passed": True,
                "has_media": False,
                "reason_provided": True,
            }
        else:
            _add_warning(
                "ui_evidence",
                "本次变更涉及 UI / 可见行为路径（Tier B），建议补充同条件前后对照截图或短录屏；若无视觉变化或暂无法运行，请在自测项说明原因",
            )
            checks["ui_evidence"] = {
                "passed": True,
                "has_media": False,
                "reason_provided": False,
            }

    # 8. Web repo rules
    if norm_repo != "web":
        checks["web_rules"] = {"passed": True, "status": "exempt"}
    else:
        sqlite_files = [p for p in file_paths if WEB_SQLITE_INDEX_RE.search(p)]
        web_ok = True
        if sqlite_files:
            web_ok = False
            _add_error(
                "web_rules",
                f"禁止提交本地生成的搜索索引数据库文件（{', '.join(f'`{x}`' for x in sqlite_files)}），请从本次 PR 中移除",
                files=sqlite_files,
            )
        touches_zh_docs = any(p.startswith("docs/") for p in file_paths)
        touches_en_docs = any(p.startswith("i18n/en/") for p in file_paths)
        if touches_zh_docs and not touches_en_docs:
            _add_warning(
                "web_rules",
                "修改了中文文档（`docs/`）但未同步更新英文文档（`i18n/en/`），请确认是否需要补齐英文对应页面",
            )
        checks["web_rules"] = {"passed": web_ok}

    return {
        "repo": norm_repo,
        "skipped": False,
        "passed": len(errors) == 0,
        "tier": tier,
        "suggested_title": suggested,
        "errors": errors,
        "warnings": warnings,
        "checks": checks,
        "signals": signals,
    }


def render_markdown(result: Mapping[str, Any]) -> str:
    """Render a polite, concise pure-Chinese PR checklist comment."""
    tier = str(result.get("tier") or "Tier A")
    tier_desc = {
        "Tier S": "Tier S（文档 / 本地化 / 配置）",
        "Tier A": "Tier A（核心逻辑 / 数据 / 测试）",
        "Tier B": "Tier B（UI / 可见行为变更）",
    }.get(tier, tier)

    lines: List[str] = [PR_LINT_MARKER, ""]
    errors = list(result.get("errors") or [])
    warnings = list(result.get("warnings") or [])

    if result.get("skipped"):
        lines.append(f"维护者/协作者 PR，已跳过规范初检（{tier_desc}）。")
        lines.extend(["", AUTO_COMMENT_SIGNATURE])
        return "\n".join(lines)

    if not errors:
        lines.append(f"感谢提交 PR！规范初检已通过（变更分级：**{tier_desc}**）。")
        if warnings:
            lines.extend(["", "### 建议确认项"])
            for w in warnings:
                lines.append(f"- {w['message']}")
        lines.extend(["", AUTO_COMMENT_SIGNATURE])
        return "\n".join(lines)

    lines.append(
        f"感谢提交 PR！在进入代码评审前，有 **{len(errors)}** 项基础规范需要麻烦先补齐（变更分级：**{tier_desc}**）："
    )
    lines.extend(["", "### 待补齐项"])
    for idx, err in enumerate(errors, start=1):
        lines.append(f"{idx}. {err['message']}")
        if err.get("check") == "title" and err.get("suggested_title"):
            lines.append(f"   - 参考标题：`{err['suggested_title']}`")

    if warnings:
        lines.extend(["", "### 建议确认项"])
        for w in warnings:
            lines.append(f"- {w['message']}")

    lines.extend(
        [
            "",
            "更新 PR 标题或正文后，我们会在后续评审阶段继续跟进。",
            "",
            AUTO_COMMENT_SIGNATURE,
        ]
    )
    return "\n".join(lines)


def fetch_pr_for_lint(repo_key: str, number: int) -> Tuple[str, str, List[Dict[str, Any]], str]:
    """Fetch PR title, body, files, and author_association via `gh api`."""
    cfg = get_repo(repo_key)
    pr_data = run_gh(
        ["api", f"repos/{cfg.github}/pulls/{number}"],
        parse_json=True,
    )
    files_data = run_gh(
        ["api", "--paginate", f"repos/{cfg.github}/pulls/{number}/files"],
        parse_json=True,
    ) or []
    return (
        str(pr_data.get("title") or ""),
        str(pr_data.get("body") or ""),
        list(files_data),
        str(pr_data.get("author_association") or "NONE"),
    )


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Deterministic PR compliance linter for BeeCount App/Cloud/Web."
    )
    parser.add_argument(
        "--repo", required=True, help="Repository key: app, cloud, or web."
    )
    # Live mode
    parser.add_argument("--number", type=int, help="PR number for live `gh` mode.")
    # Offline/CI mode
    parser.add_argument("--title", help="PR title for offline mode.")
    parser.add_argument("--body-file", help="Path to PR body markdown file for offline mode.")
    parser.add_argument("--body", help="Inline PR body string for offline mode.")
    parser.add_argument(
        "--files-json",
        help="Path to JSON file containing filenames list or GitHub pulls.listFiles objects.",
    )
    parser.add_argument(
        "--author-association",
        default="NONE",
        help="GitHub author_association for offline mode (default: NONE).",
    )
    parser.add_argument("--json", action="store_true", help="Output JSON.")
    parser.add_argument("--markdown", action="store_true", help="Output Markdown comment.")
    parser.add_argument(
        "--fail-on-error",
        action="store_true",
        help="Exit with code 1 when blocking lint errors exist.",
    )
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> int:
    args = parse_args(argv)
    try:
        repo_key = normalize_repo_key(args.repo)
    except ValueError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2

    if args.number is not None:
        try:
            title, body, files, author_assoc = fetch_pr_for_lint(repo_key, args.number)
        except GhCommandError as exc:
            print(f"Error fetching PR #{args.number}: {exc}", file=sys.stderr)
            return 1
    else:
        if args.title is None:
            print(
                "Error: provide --number N (live mode) or --title with --body-file/--files-json (offline mode).",
                file=sys.stderr,
            )
            return 2
        title = args.title
        if args.body_file:
            try:
                body = Path(args.body_file).read_text(encoding="utf-8")
            except OSError as exc:
                print(f"Error reading --body-file: {exc}", file=sys.stderr)
                return 2
        else:
            body = args.body or ""

        if args.files_json:
            try:
                files = json.loads(Path(args.files_json).read_text(encoding="utf-8"))
            except (OSError, json.JSONDecodeError) as exc:
                print(f"Error reading --files-json: {exc}", file=sys.stderr)
                return 2
        else:
            files = []
        author_assoc = args.author_association

    result = lint_pr(
        repo_key=repo_key,
        title=title,
        body=body,
        files=files,
        author_association=author_assoc,
    )

    if args.markdown and not args.json:
        print(render_markdown(result))
    elif args.json:
        if args.markdown:
            result = dict(result)
            result["markdown"] = render_markdown(result)
        print_json(result)
    else:
        status = "SKIPPED" if result["skipped"] else ("PASS" if result["passed"] else "FAIL")
        print(
            f"[{status}] repo={result['repo']} tier={result['tier']} "
            f"errors={len(result['errors'])} warnings={len(result['warnings'])}"
        )
        for err in result["errors"]:
            print(f"  ERROR [{err['check']}]: {err['message']}")
        for warn in result["warnings"]:
            print(f"  WARN  [{warn['check']}]: {warn['message']}")

    if args.fail_on_error and not result["passed"]:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
