"""Shared configuration, GitHub CLI helpers, and state parsers for BeeCount triage."""

from __future__ import annotations

import json
import os
import re
import subprocess
import time
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, Iterable, List, Optional, Sequence, Set, Tuple


@dataclass(frozen=True)
class RepoConfig:
    """Repository metadata for the BeeCount family."""

    key: str
    github: str
    local_path: Path
    orca_repo: str
    short: str
    has_cla: bool
    has_l10n: bool

    def __getitem__(self, item: str) -> Any:
        return getattr(self, item)

    def to_dict(self) -> Dict[str, Any]:
        data = asdict(self)
        data["local_path"] = str(self.local_path)
        return data


REPO_ROOT: Path = Path(__file__).resolve().parents[2]

REPOS: Dict[str, RepoConfig] = {
    "app": RepoConfig(
        key="app",
        github="TNT-Likely/BeeCount",
        local_path=Path(
            os.environ.get("BEECOUNT_APP_REPO", "/Users/sunxiao/code/mine/BeeCount")
        ),
        orca_repo="BeeCount",
        short="App",
        has_cla=True,
        has_l10n=True,
    ),
    "cloud": RepoConfig(
        key="cloud",
        github="TNT-Likely/BeeCount-Cloud",
        local_path=Path(
            os.environ.get(
                "BEECOUNT_CLOUD_REPO", "/Users/sunxiao/code/mine/BeeCount-Cloud"
            )
        ),
        orca_repo="BeeCount-Cloud",
        short="Cloud",
        has_cla=True,
        has_l10n=False,
    ),
    "web": RepoConfig(
        key="web",
        github="TNT-Likely/BeeCount-Website",
        local_path=Path(
            os.environ.get(
                "BEECOUNT_WEB_REPO", "/Users/sunxiao/code/mine/BeeCount-Website"
            )
        ),
        orca_repo="BeeCount-Website",
        short="Web",
        has_cla=False,
        has_l10n=False,
    ),
}

STATE_DIR: Path = Path(
    os.environ.get("BEECOUNT_TRIAGE_STATE_DIR", str(Path.home() / ".orca/bots/bot"))
)
PRIVATE_DECISIONS_PATH: Path = STATE_DIR / "memory/private-decisions.md"
LEGACY_DECISIONS_PATH: Path = STATE_DIR / "memory/decisions.md"
AUDIT_LOG_PATH: Path = STATE_DIR / "memory/triage-audit.jsonl"
PUBLIC_GUARDS_PATH: Path = (
    REPO_ROOT / ".agents/skills/beecount-issue-triage/references/design-guards.md"
)

# Unified 3-repo label taxonomy: {name: (color_hex_without_hash, description)}
LABEL_SPEC: Dict[str, Tuple[str, str]] = {
    # Types
    "bug": ("d73a4a", "功能异常或缺陷"),
    "enhancement": ("a2eeef", "新功能或体验改进"),
    "question": ("d876e3", "使用咨询、排查支持或说明澄清"),
    "documentation": ("0075ca", "文档、注释或说明补充与修正"),
    "donation": ("db61a2", "捐赠登记 / Donation registration"),
    # Priorities
    "P0": ("b60205", "致命/阻断：崩溃、数据丢失、算错或高危安全隐私问题"),
    "P1": ("d93f0b", "高优：核心功能不可用、明显回归或高频主链路痛点"),
    "P2": ("fbca04", "中优：局部瑕疵或合理体验增强"),
    "P3": ("c5def5", "低优：边缘场景或长尾诉求"),
    # Execution tracks
    "S1": ("0e8a16", "单点微修：单仓≤3文件≤80行、语义唯一，不碰DB/同步/大UI"),
    "S2": ("1d76db", "单仓常规：单仓4-15文件、不改DB与跨端同步契约，语义清晰"),
    "S3": ("5319e7", "自动规划：涉及页面/布局或产品语义，按推荐范围进入待办"),
    "S4": ("b60205", "跨端/核心底座：自动生成契约与兼容边界，安全或不可逆风险才升级"),
    # Status / Workflow
    "accepted": ("0e8a16", "需求评估合理，已纳入待办"),
    "reproduced": ("0e8a16", "Bug 已复现或代码实锤"),
    "needs-repro": ("ededed", "暂未复现，需补充环境或复现步骤"),
    "needs-info": ("ededed", "信息不足或规范缺项，需补充"),
    "needs-discussion": ("d4c5f9", "需要补充设计背景；只有硬闸门命中才等待维护者"),
    "needs-design": ("c2e0c6", "涉及实质 UI 改动，已记录设计边界并按推荐范围推进"),
    "cross-repo": ("0052cc", "涉及 App / Cloud / Web 跨仓联动"),
    "community-signal-high": (
        "ff9f1c",
        "社区反馈热度高：用于同一优先级内排序，不阻塞自动处理",
    ),
    "duplicate": ("cfd3d7", "与已有 Issue 或 PR 重复"),
    "wontfix": ("ffffff", "经评估暂不采纳或维持现有设计"),
    "invalid": ("e4e669", "信息无效、非本仓库范围或前提不成立"),
    "good first issue": ("7057ff", "适合社区新手首次参与的任务"),
    "help wanted": ("008672", "欢迎社区贡献者协助实现"),
}

PRIORITY_LABELS: Tuple[str, ...] = ("P0", "P1", "P2", "P3")
TRACK_LABELS: Tuple[str, ...] = ("S1", "S2", "S3", "S4")
GRADING_STATUS_LABELS: Tuple[str, ...] = (
    "accepted",
    "reproduced",
    "needs-repro",
    "needs-info",
    "needs-discussion",
    "needs-design",
    "cross-repo",
    "wontfix",
)

MAINTAINER_LOGINS: Set[str] = {"TNT-Likely"}
BOT_LOGINS: Set[str] = {
    "orca-bots",
    "orca-bots[bot]",
    "github-actions",
    "github-actions[bot]",
    "dependabot",
    "dependabot[bot]",
    "chatgpt-codex-connector",
    "copilot-pull-request-reviewer",
}
MAINTAINER_ASSOCIATIONS: Set[str] = {"OWNER", "MEMBER", "COLLABORATOR"}

_MAINTAINER_LOGINS_LOWER: Set[str] = {x.lower() for x in MAINTAINER_LOGINS}
_BOT_LOGINS_LOWER: Set[str] = {x.lower() for x in BOT_LOGINS}

PR_LINT_MARKER: str = "<!-- beecount-pr-lint-bot -->"
AI_REVIEW_SIGNATURE: str = "🤖 AI 辅助评审"
AUTO_COMMENT_SIGNATURE: str = "🤖 自动分析，未人工复核"

_TAKEOVER_HEADING_RE = re.compile(
    r"^\s*#{1,6}\s*.*(维护者亲自接手|主人亲自处理|值守不再跟进|不再跟进的对象)",
    re.IGNORECASE,
)
_ANY_HEADING_RE = re.compile(r"^\s*#{1,6}\s+")
_ITEM_REF_RE = re.compile(r"\b(App|Cloud|Web)\s+(PR|Issue)\s+#(\d+)\b", re.IGNORECASE)
_TABLE_SEP_RE = re.compile(r"^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)+\|?\s*$")

_TRANSIENT_GH_PATTERNS = (
    "timed out",
    "timeout",
    "connection reset",
    "connection refused",
    "temporary failure",
    "eof",
    "tls handshake",
    "http 500",
    "http 502",
    "http 503",
    "http 504",
    "secondary rate limit",
    "bad gateway",
    "service unavailable",
)


class GhCommandError(RuntimeError):
    """Raised when a `gh` CLI invocation fails."""

    def __init__(
        self,
        args: Sequence[str],
        returncode: int,
        stderr: str = "",
        stdout: str = "",
    ) -> None:
        self.args_list = list(args)
        self.returncode = returncode
        self.stderr = stderr
        self.stdout = stdout
        cmd_preview = " ".join(["gh", *self.args_list])
        detail = (stderr or stdout).strip()
        msg = f"Command failed (exit {returncode}): {cmd_preview}"
        if detail:
            msg = f"{msg}\n{detail}"
        super().__init__(msg)


def normalize_repo_key(raw: str) -> str:
    """Normalize a repo alias or full name to canonical key: app, cloud, or web."""
    value = raw.strip().lower()
    if value in REPOS:
        return value
    for key, cfg in REPOS.items():
        if value in {
            cfg.github.lower(),
            cfg.orca_repo.lower(),
            cfg.short.lower(),
        }:
            return key
    raise ValueError(f"Unknown BeeCount repo: {raw!r} (expected: app, cloud, web)")


def get_repo(repo_key: str) -> RepoConfig:
    """Return RepoConfig for a repo alias."""
    return REPOS[normalize_repo_key(repo_key)]


def resolve_repo_path(repo_key: str) -> Path:
    """Return existing local checkout path for a repo, falling back to REPO_ROOT for app."""
    cfg = get_repo(repo_key)
    if cfg.local_path.exists():
        return cfg.local_path
    if cfg.key == "app" and REPO_ROOT.exists():
        return REPO_ROOT
    return cfg.local_path


def utc_now() -> datetime:
    """Return current UTC timestamp (Python 3.9+ compatible)."""
    return datetime.now(timezone.utc)


def parse_iso8601(ts: Optional[str]) -> Optional[datetime]:
    """Parse an ISO-8601 timestamp string into an aware UTC datetime."""
    if not ts or not isinstance(ts, str):
        return None
    cleaned = ts.strip()
    if not cleaned:
        return None
    if cleaned.endswith("Z"):
        cleaned = cleaned[:-1] + "+00:00"
    try:
        dt = datetime.fromisoformat(cleaned)
    except ValueError:
        return None
    if dt.tzinfo is None:
        return dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def is_maintainer_or_bot(
    login: Optional[str],
    author_association: Optional[str] = None,
    user_type: Optional[str] = None,
) -> bool:
    """Check whether an actor is a maintainer, collaborator, or automated bot."""
    if author_association and author_association.upper() in MAINTAINER_ASSOCIATIONS:
        return True
    if user_type and user_type.lower() == "bot":
        return True
    if login:
        low = login.strip().lower()
        if low in _MAINTAINER_LOGINS_LOWER or low in _BOT_LOGINS_LOWER:
            return True
        if low.endswith("[bot]"):
            return True
    return False


def _is_transient_gh_error(stderr: str) -> bool:
    low = stderr.lower()
    return any(pat in low for pat in _TRANSIENT_GH_PATTERNS)


def run_gh(
    args: Sequence[str],
    *,
    retries: int = 2,
    parse_json: bool = False,
    input_text: Optional[str] = None,
    timeout: int = 30,
) -> Any:
    """Invoke `gh` CLI with retry on transient failures and optional JSON parsing."""
    cmd = ["gh", *list(args)]
    last_error: Optional[Exception] = None
    attempts = max(1, retries + 1)

    for attempt in range(attempts):
        try:
            proc = subprocess.run(
                cmd,
                input=input_text,
                capture_output=True,
                text=True,
                timeout=timeout,
                check=False,
            )
        except FileNotFoundError as exc:
            raise GhCommandError(
                args, returncode=127, stderr="gh CLI not found in PATH"
            ) from exc
        except subprocess.TimeoutExpired as exc:
            last_error = GhCommandError(
                args, returncode=124, stderr=f"Command timed out after {timeout}s"
            )
            if attempt + 1 < attempts:
                time.sleep(0.5 * (attempt + 1))
                continue
            raise last_error from exc

        if proc.returncode == 0:
            if not parse_json:
                return proc.stdout
            text = proc.stdout.strip()
            if not text:
                return None
            try:
                return json.loads(text)
            except json.JSONDecodeError as exc:
                # Handle concatenated JSON arrays returned by `gh api --paginate`
                merged = _try_parse_paginated_json(text)
                if merged is not None:
                    return merged
                raise GhCommandError(
                    args,
                    returncode=proc.returncode,
                    stderr=f"Invalid JSON from gh: {exc}",
                    stdout=text[:500],
                ) from exc

        last_error = GhCommandError(
            args, returncode=proc.returncode, stderr=proc.stderr, stdout=proc.stdout
        )
        if attempt + 1 < attempts and _is_transient_gh_error(proc.stderr):
            time.sleep(0.5 * (attempt + 1))
            continue
        raise last_error

    assert last_error is not None
    raise last_error


def _try_parse_paginated_json(text: str) -> Optional[Any]:
    """Parse concatenated JSON documents (e.g. `gh api --paginate` output)."""
    decoder = json.JSONDecoder()
    idx = 0
    length = len(text)
    chunks: List[Any] = []
    while idx < length:
        while idx < length and text[idx].isspace():
            idx += 1
        if idx >= length:
            break
        try:
            obj, end = decoder.raw_decode(text, idx)
        except json.JSONDecodeError:
            return None
        chunks.append(obj)
        idx = end

    if not chunks:
        return None
    if all(isinstance(c, list) for c in chunks):
        merged: List[Any] = []
        for c in chunks:
            merged.extend(c)
        return merged
    return chunks


def _extract_items_from_table_lines(lines: Iterable[str]) -> Set[Tuple[str, str, int]]:
    """Extract (repo_key, item_type, number) from markdown table rows."""
    found: Set[Tuple[str, str, int]] = set()
    for raw_line in lines:
        line = raw_line.strip()
        if not line.startswith("|"):
            continue
        if _TABLE_SEP_RE.match(line):
            continue
        cells = [cell.strip() for cell in line.strip("|").split("|")]
        if not cells:
            continue

        # Primary object is usually in the first cell before parenthetical notes
        # (e.g. "Cloud PR #149（jibwf，...，配套 App PR #653）" -> only Cloud PR #149).
        first_cell = cells[0]
        head_part = re.split(r"[（(]", first_cell, maxsplit=1)[0]
        matches = list(_ITEM_REF_RE.finditer(head_part))
        if not matches:
            matches = list(_ITEM_REF_RE.finditer(first_cell))
        if not matches:
            # Fallback if first column is date/index and object is in another column
            for cell in cells[1:]:
                cell_head = re.split(r"[（(]", cell, maxsplit=1)[0]
                matches = list(_ITEM_REF_RE.finditer(cell_head))
                if matches:
                    break

        for match in matches:
            repo_key = match.group(1).lower()
            item_type = match.group(2).lower()
            number = int(match.group(3))
            found.add((repo_key, item_type, number))
    return found


def parse_private_ignored(path: Optional[Path] = None) -> Set[Tuple[str, str, int]]:
    """Parse maintainer-takeover items that automated triage must stop following.

    Reads `private-decisions.md` by default (falling back to legacy `decisions.md`
    Section 四 when `private-decisions.md` does not exist yet).
    """
    target: Optional[Path]
    if path is not None:
        target = Path(path)
    elif PRIVATE_DECISIONS_PATH.exists():
        target = PRIVATE_DECISIONS_PATH
    elif LEGACY_DECISIONS_PATH.exists():
        target = LEGACY_DECISIONS_PATH
    else:
        return set()

    if not target.exists():
        return set()

    try:
        text = target.read_text(encoding="utf-8")
    except OSError:
        return set()

    lines = text.splitlines()
    in_takeover_section = False
    takeover_lines: List[str] = []
    saw_takeover_heading = False

    for line in lines:
        if _TAKEOVER_HEADING_RE.match(line):
            in_takeover_section = True
            saw_takeover_heading = True
            continue
        if in_takeover_section and _ANY_HEADING_RE.match(line):
            in_takeover_section = False
            continue
        if in_takeover_section:
            takeover_lines.append(line)

    if saw_takeover_heading:
        return _extract_items_from_table_lines(takeover_lines)

    # If the file has no dedicated takeover heading (e.g. a compact private-decisions.md),
    # fall back to scanning markdown tables in the file unless it looks like a multi-section
    # legacy decisions.md lacking Section 四.
    if target.name == "decisions.md" and any(
        "已拍板" in ln or "核心产品前提" in ln for ln in lines[:30]
    ):
        return set()

    return _extract_items_from_table_lines(lines)


def append_audit_log(
    entry: Dict[str, Any], path: Optional[Path] = None
) -> Path:
    """Append a structured JSONL audit record for applied mutations."""
    log_path = Path(path) if path is not None else AUDIT_LOG_PATH
    log_path.parent.mkdir(parents=True, exist_ok=True)
    record = {
        "timestamp": utc_now().isoformat().replace("+00:00", "Z"),
        **entry,
    }
    with log_path.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(record, ensure_ascii=False) + "\n")
    return log_path


def print_json(data: Any) -> None:
    """Pretty-print UTF-8 JSON to stdout."""
    print(json.dumps(data, ensure_ascii=False, indent=2))
