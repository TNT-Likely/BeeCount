"""Comprehensive unit tests for BeeCount deterministic triage toolkit."""

from __future__ import annotations

import contextlib
import io
import json
import re
import subprocess
import sys
import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path

# Support both `unittest discover -s scripts/triage/tests` and module invocation.
SCRIPTS_DIR = Path(__file__).resolve().parents[2]
WORKTREE_ROOT = Path(__file__).resolve().parents[3]
if str(SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPTS_DIR))

from triage import (  # noqa: E402
    collect_context,
    common,
    pr_lint,
    precheck,
    publish,
    sync_labels,
    verify_draft,
)


VALID_APP_PR_BODY = """<!-- 模板注释 Closes #123 -->
## 变更说明 / What & Why

修复记账搜索页左滑删除时，列表更新后可能命中错误交易的问题，并为结果行补齐基于交易 ID 的 Key。

## 关联 Issue / Related Issue

Closes #764

## 自测情况 / Self-tested

- **实测基线与候选提交 / Baseline & Candidate**：main `9cfb8092` -> head `a766695`
- [x] `flutter analyze` 无新增告警（不适用 / 未执行：） / no new warnings (N/A / not run: )
- [x] `flutter test` 通过（不适用 / 未执行：） / tests pass (N/A / not run: )
- 验证类型：
  - [x] Android 模拟器 / Android Emulator（设备与系统版本：Pixel 7 API 34）
  - [ ] 不适用或未执行（说明原因）/ N/A or not run (reason: )
- [x] UI 或可见行为变更：已附同条件前后对照截图 ![before-after](https://github.com/user-attachments/assets/abc-123)

## 贡献者许可条款 / Contributor License Terms

- [x] 我已阅读并同意贡献者许可条款 / I have read and agree to the [Contributor License Terms](../CONTRIBUTING.md#贡献者许可条款contributor-license-terms)
"""


class CommonTests(unittest.TestCase):
    def test_repos_registry_and_labels(self) -> None:
        self.assertEqual(common.REPOS["app"].github, "TNT-Likely/BeeCount")
        self.assertTrue(common.REPOS["app"].has_cla)
        self.assertTrue(common.REPOS["app"].has_l10n)

        self.assertEqual(common.REPOS["cloud"].github, "TNT-Likely/BeeCount-Cloud")
        self.assertTrue(common.REPOS["cloud"].has_cla)
        self.assertFalse(common.REPOS["cloud"].has_l10n)

        self.assertEqual(common.REPOS["web"].github, "TNT-Likely/BeeCount-Website")
        self.assertFalse(common.REPOS["web"].has_cla)
        self.assertFalse(common.REPOS["web"].has_l10n)

        for required in (
            "bug",
            "enhancement",
            "question",
            "documentation",
            "donation",
            "P0",
            "P1",
            "P2",
            "P3",
            "S1",
            "S2",
            "S3",
            "S4",
            "accepted",
            "reproduced",
            "needs-repro",
            "needs-info",
            "needs-discussion",
            "needs-design",
            "cross-repo",
            "community-signal-high",
            "duplicate",
            "wontfix",
            "invalid",
            "good first issue",
            "help wanted",
        ):
            self.assertIn(required, common.LABEL_SPEC)

    def test_parse_private_ignored_section_and_parenthetical_precision(self) -> None:
        content = """# 决策表

## 二、已拍板不做
| Issue | 诉求 |
|---|---|
| App Issue #737 | 预设分类 |

## 四、维护者亲自接手、值守不再跟进
| 对象 | 日期 | 原因 | 材料 |
|---|---|---|---|
| App PR #746（mashirozx，HyperOS 小部件） | 2026-12-23 | 作者要求真人看 | 详见 App PR #763 |
| Cloud PR #149（jibwf，配套 App PR #653） | 2026-12-23 | 暂停跟进 | 无 |
| Web Issue #31（隐私说明） | 2026-12-24 | 维护者自行处理 | 无 |
"""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "private-decisions.md"
            p.write_text(content, encoding="utf-8")
            ignored = common.parse_private_ignored(p)

        self.assertEqual(
            ignored,
            {
                ("app", "pr", 746),
                ("cloud", "pr", 149),
                ("web", "issue", 31),
            },
        )
        # Ensure Section 二 and parenthetical references are NOT falsely ignored
        self.assertNotIn(("app", "issue", 737), ignored)
        self.assertNotIn(("app", "pr", 653), ignored)
        self.assertNotIn(("app", "pr", 763), ignored)


def _candidate(repo_key, number, title, *, item_type="issue", state="open", labels=(), body=None):
    """Build one `similar_candidates` row the way `_search_candidates` emits it."""
    candidate = {
        "repo": repo_key,
        "github": common.REPOS[repo_key].github,
        "type": item_type,
        "number": number,
        "title": title,
        "state": state,
        "labels": list(labels),
    }
    if body is not None:
        candidate["body"] = body
    return candidate


# App Issue #815 / #99 / #820 的线上上下文（2026-12-29 由 collect_context.py 采集），只保留
# summarize_community_signal 的输入：标题、作者、评论人与召回候选原样；正文只保留带 #编号 引用的行
# （其余行不参与判定）；现场 reactions 均为 0。recall 行为 (repo, number, type, state, title, labels)。
# "before" 是修复前口径（所有开放 Issue）会计入的数量，"expected" 是 (外部评论人数, level)。
_LIVE_REPLAYS = {
    815: {
        "before": 8,
        "expected": (0, "low"),
        "item": {
            "github": "TNT-Likely/BeeCount",
            "number": 815,
            "title": "[Feature] 建议优化AI记账交互体验",
            "author": "SoftBunny",
            "body": "",  # 原文没有任何 #编号 引用
        },
        "comments": [
            {"author": "TNT-Likely", "author_association": "OWNER", "user_type": "User"},
        ],
        "recall": [
            ("app", 814, "issue", "open",
             "[Bug] 单实例下刷新响应丢失或本地写入失败后，开启 2FA 的云同步会丢失登录状态",
             ["bug", "P2", "reproduced", "needs-discussion", "S4", "cross-repo"]),
            ("app", 559, "issue", "open", "[Feature] 关于“明细”中点击条目触发行为的优化建议", ["enhancement"]),
            ("app", 85, "issue", "open", "[Feature] 添加金额数据时优化建议", ["enhancement"]),
            ("app", 739, "issue", "open",
             "[Feature] ios端AI记账，建议利用ios快捷指令中的“从图像中提取文本”功能由ios将截图中的文本提取出来，然后交给蜜蜂记账中的AI配置来实现自动记账",
             ["enhancement"]),
            ("app", 652, "issue", "open", "[Feature] 记账性能问题", ["enhancement"]),
            ("app", 357, "issue", "open", "[Feature] 语音记账新增大模型调用协议", ["enhancement"]),
            ("app", 179, "issue", "open", "[Feature]记账或是修改账单信息的界面优化", ["enhancement"]),
            ("app", 817, "pr", "open", "feat(ui): 适配折叠屏（P0–P3）与 iPad 自适应布局", []),
            ("cloud", 100, "issue", "open",
             "[Feature] MCP 批量对账与 Agent 协作：完整转账、幂等导入、游标分页及可追溯统计",
             ["enhancement"]),
            ("cloud", 78, "issue", "closed",
             "[Bug] v1.6.3 通过 MCP 创建的账户/交易/类别在 Web 端\"资产/分类\"页完全不可见（账户卡片余额全0、整个账户缺失、分类计数全 0 笔），但\"净资产\"总额正确",
             ["bug"]),
            ("cloud", 73, "issue", "closed",
             "[Bug] Web 首屏并发请求耗尽 SQLAlchemy 连接池，导致空 UI 约 30 秒", []),
            ("cloud", 101, "issue", "closed", "[Bug] Web 重命名父分类后子分类消失", ["bug"]),
        ],
    },
    99: {
        "before": 3,
        "expected": (2, "medium"),
        "item": {
            "github": "TNT-Likely/BeeCount",
            "number": 99,
            "title": "[Feature] 数字键盘顺序调整",
            "author": "dsmOfficial",
            "body": "",  # 原文没有任何 #编号 引用
        },
        "comments": [
            {"author": "dy228a", "author_association": "NONE", "user_type": "User"},
            {"author": "dmtspoint", "author_association": "NONE", "user_type": "User"},
            {"author": "TNT-Likely", "author_association": "OWNER", "user_type": "User"},
        ],
        "recall": [
            ("app", 811, "issue", "open",
             "[Feature] 加减乘除移到键盘左边", ["enhancement", "needs-discussion", "P3", "S3"]),
            ("app", 736, "issue", "open", "[Feature] 记账时分类选择太少了", ["enhancement"]),
            ("app", 179, "issue", "open", "[Feature]记账或是修改账单信息的界面优化", ["enhancement"]),
            ("app", 774, "issue", "closed", "[Bug] 【UI错误】记账的二级分类显示不全", ["question"]),
            ("app", 339, "issue", "closed",
             "[Feature] 存在二级分类的情况下仍可以直接用一级分类记账", ["enhancement"]),
            ("app", 245, "issue", "closed", "[Feature] 数字键盘支持加减乘除", ["enhancement"]),
            ("app", 817, "pr", "open", "feat(ui): 适配折叠屏（P0–P3）与 iPad 自适应布局", []),
            ("cloud", 115, "issue", "closed", "[Feature] MCP create_transaction 支持添加交易附件", []),
        ],
    },
    820: {
        "before": 5,
        "expected": (0, "low"),
        "item": {
            "github": "TNT-Likely/BeeCount",
            "number": 820,
            "title": "[Feature] 拆分「自动关联标签」：支持只关闭「AI记账 / 图片记账」等来源标签，保留 AI 识别标签",
            "author": "H-Elden",
            "body": "把来源标签拆成独立开关，与现有「自动关联标签」互不影响（类似 #683 的思路）：",
        },
        "comments": [],
        "recall": [
            ("app", 666, "issue", "open", "[Feature] 报销单：多笔打包提交与部分可报金额", ["enhancement"]),
            ("app", 510, "issue", "open", "[Feature] 支持记录消费税,并在统计中单独展示税额", []),
            ("app", 623, "issue", "open",
             "[Feature] Group multi-currency accounts of one bank card / 多币种银行卡账户分组显示", []),
            ("app", 414, "issue", "open", "[Bug] mimo模型会出现错误异常", ["bug"]),
            ("app", 776, "issue", "closed",
             "[Bug] 备注含孤立回车符时 CSV 导出断行，重新导入会生成日期时间分类", ["bug", "P2"]),
            ("app", 799, "issue", "closed",
             "[Feature] 报销单：多笔打包结算 + 到账登记 + 多币种（延续 #666，已有完整实现，愿意提 PR）",
             ["duplicate", "enhancement", "P2", "S4", "cross-repo"]),
            ("app", 87, "issue", "open", "[Feature] 增强信用卡账户支持", ["enhancement"]),
            ("app", 821, "pr", "open", "fix(account): 修复同账户兼任默认收支时丢失收入徽标", []),
            ("app", 817, "pr", "open", "feat(ui): 适配折叠屏（P0–P3）与 iPad 自适应布局", []),
        ],
    },
}


class CommunitySignalTests(unittest.TestCase):
    def test_high_signal_uses_external_feedback_and_open_duplicates(self) -> None:
        signal = collect_context.summarize_community_signal(
            item_meta={"author": "reporter"},
            comments=[
                {"author": "alice", "author_association": "NONE", "user_type": "User"},
                {"author": "bob", "author_association": "NONE", "user_type": "User"},
                {"author": "carol", "author_association": "NONE", "user_type": "User"},
            ],
            reactions={"+1": 2, "heart": 1},
            similar_candidates=[
                {"type": "issue", "state": "open", "labels": ["duplicate"]},
                {"type": "issue", "state": "open", "labels": ["duplicate"]},
            ],
        )
        self.assertEqual(signal["level"], "high")
        self.assertEqual(signal["external_commenters"], 3)
        self.assertEqual(signal["related_open_issues"], 2)

    def test_keyword_recall_without_real_link_is_not_counted(self) -> None:
        # 关键词召回的开放 Issue：没有 duplicate 标签、标题不相近、正文也没有互相引用
        item_meta = {
            "github": "TNT-Likely/BeeCount",
            "number": 815,
            "title": "[Feature] 建议优化AI记账交互体验",
            "author": "reporter",
            "body": "每次使用AI记账时路径偏长，不太方便",
        }
        recalled = [
            _candidate("app", 652, "[Feature] 记账性能问题"),
            _candidate("app", 179, "[Feature]记账或是修改账单信息的界面优化"),
            _candidate("app", 739, "[Feature] ios端AI记账，建议利用ios快捷指令识别截图"),
            _candidate("app", 357, "[Feature] 语音记账新增大模型调用协议"),
            _candidate("cloud", 100, "[Feature] MCP 批量对账与 Agent 协作：完整转账、幂等导入、游标分页及可追溯统计"),
        ]
        signal = collect_context.summarize_community_signal(
            item_meta=item_meta, comments=[], reactions={}, similar_candidates=recalled
        )
        self.assertEqual(signal["related_open_issues"], 0)
        self.assertEqual(signal["related_open_issue_refs"], [])
        self.assertEqual(signal["level"], "low")

        # 只有一条外部评论时仍由评论决定为 medium，不因召回数量升到 high
        signal = collect_context.summarize_community_signal(
            item_meta=item_meta,
            comments=[{"author": "reader", "author_association": "NONE", "user_type": "User"}],
            reactions={},
            similar_candidates=recalled,
        )
        self.assertEqual(signal["external_commenters"], 1)
        self.assertEqual(signal["external_comment_count"], 1)
        self.assertEqual(signal["related_open_issues"], 0)
        self.assertEqual(signal["level"], "medium")

    def test_duplicate_label_and_same_title_open_issues_are_counted(self) -> None:
        item_meta = {
            "github": "TNT-Likely/BeeCount",
            "number": 99,
            "title": "[Feature] 数字键盘顺序调整",
            "author": "reporter",
            "body": "希望支持数字键盘顺序调整。",
        }
        signal = collect_context.summarize_community_signal(
            item_meta=item_meta,
            comments=[],
            reactions={},
            similar_candidates=[
                _candidate("app", 201, "[Feature] 支持自定义键盘布局", labels=["duplicate"]),
                _candidate("app", 202, "[feature] 数字键盘 顺序调整。"),
                _candidate("app", 203, "[Feature] 数字键盘顺序调整的设置入口"),
                _candidate("app", 204, "[Feature] 键盘布局", state="closed", labels=["duplicate"]),
                _candidate("app", 205, "[Feature] 数字键盘顺序调整", item_type="pr"),
            ],
        )
        self.assertEqual(signal["related_open_issues"], 3)
        self.assertEqual(signal["related_open_issue_refs"], [201, 202, 203])
        self.assertEqual(signal["level"], "high")

    def test_tag_only_title_is_not_contained_in_every_same_type_issue(self) -> None:
        # 线上仍有只写了模板前缀的开放 Issue（#713「[Bug]」、#676 与 #416「[Question]」）。
        # 归一化后只剩 bug / question，按「一方包含另一方」会被同类型任何标题命中，不能算重复。
        signal = collect_context.summarize_community_signal(
            item_meta={
                "github": "TNT-Likely/BeeCount",
                "number": 604,
                "title": "[Question] 鸿蒙手机同步问题",
                "author": "reporter",
                "body": "",
            },
            comments=[],
            reactions={},
            similar_candidates=[_candidate("app", 676, "[Question]"), _candidate("app", 416, "[Question]")],
        )
        self.assertEqual(signal["related_open_issues"], 0)
        self.assertEqual(signal["level"], "low")

        signal = collect_context.summarize_community_signal(
            item_meta={
                "github": "TNT-Likely/BeeCount",
                "number": 713,
                "title": "[Bug]",
                "author": "reporter",
                "body": "",
            },
            comments=[],
            reactions={},
            similar_candidates=[_candidate("app", 671, "[Bug] 快捷方式菜单无法展示")],
        )
        self.assertEqual(signal["related_open_issues"], 0)
        self.assertEqual(signal["level"], "low")

    def test_body_cross_references_count_as_related(self) -> None:
        item_meta = {
            "github": "TNT-Likely/BeeCount",
            "number": 900,
            "title": "[Bug] 记账页偶现闪退",
            "author": "reporter",
            "body": (
                "<!-- 完整解决默认分支问题用 Closes #123 -->\n"
                "升级后仍会闪退，现象与 #101 一致；Cloud 侧 TNT-Likely/BeeCount-Cloud#7 也有同样报告，另见 #102。"
            ),
        }
        signal = collect_context.summarize_community_signal(
            item_meta=item_meta,
            comments=[],
            reactions={},
            similar_candidates=[
                _candidate("app", 101, "[Bug] 设置页无法打开"),  # 本单正文用 #101 引用
                _candidate("app", 102, "[Bug] 导出失败"),  # 同上
                _candidate("cloud", 7, "[Bug] 登录接口 500"),  # 本单正文写了 owner/repo#7 全称
                _candidate("cloud", 102, "[Bug] 备份失败"),  # 同号不同仓，正文没有写全称
                _candidate("app", 123, "[Bug] 标签页空白"),  # 只出现在模板 HTML 注释里
                _candidate("app", 104, "[Bug] 小组件不刷新", body="和 #900 是同一个问题"),
                _candidate("cloud", 8, "[Bug] 分享链接失效", body="TNT-Likely/BeeCount#900 的服务端部分"),
                _candidate("cloud", 9, "[Bug] 导出乱码", body="同 #900"),  # 指向 Cloud 仓库自己的 #900
                _candidate("app", 105, "[Bug] 通知延迟"),  # 候选不带正文，跳过互引判断
            ],
        )
        self.assertEqual(signal["related_open_issues"], 5)
        self.assertEqual(signal["related_open_issue_refs"], [101, 102, 7, 104, 8])
        self.assertEqual(signal["level"], "high")

    def test_replay_live_contexts_815_99_820_ignore_unrelated_recall(self) -> None:
        for number, live in _LIVE_REPLAYS.items():
            with self.subTest(issue=number):
                # 夹具自检：这些候选在修复前的口径（所有开放 Issue）下确实会被计入
                open_issues = [row for row in live["recall"] if row[2] == "issue" and row[3] == "open"]
                self.assertEqual(len(open_issues), live["before"])

                signal = collect_context.summarize_community_signal(
                    item_meta=live["item"],
                    comments=live["comments"],
                    reactions={},
                    similar_candidates=[
                        _candidate(repo, num, title, item_type=kind, state=state, labels=labels)
                        for repo, num, kind, state, title, labels in live["recall"]
                    ],
                )
                self.assertEqual(signal["related_open_issues"], 0)
                self.assertEqual(signal["related_open_issue_refs"], [])
                self.assertEqual(signal["external_commenters"], live["expected"][0])
                self.assertEqual(signal["level"], live["expected"][1])

    def test_maintainer_and_bot_feedback_does_not_raise_signal(self) -> None:
        signal = collect_context.summarize_community_signal(
            item_meta={"author": "reporter"},
            comments=[
                {"author": "TNT-Likely", "author_association": "OWNER", "user_type": "User"},
                {"author": "orca-bots", "author_association": "NONE", "user_type": "Bot"},
            ],
            reactions={},
            similar_candidates=[],
        )
        self.assertEqual(signal["level"], "low")
        self.assertEqual(signal["external_comment_count"], 0)


class SyncLabelsTests(unittest.TestCase):
    def test_plan_label_sync_create_update_keep_unmanaged(self) -> None:
        existing = [
            {"name": "P0", "color": "b60205", "description": common.LABEL_SPEC["P0"][1]},
            {"name": "P1", "color": "000000", "description": "旧描述"},
            {"name": "custom-community-tag", "color": "123456", "description": "保留"},
        ]
        plan = sync_labels.plan_label_sync(existing, common.LABEL_SPEC)
        self.assertEqual([x["name"] for x in plan["unchanged"]], ["P0"])
        self.assertEqual([x["name"] for x in plan["update"]], ["P1"])
        self.assertIn("S1", [x["name"] for x in plan["create"]])
        self.assertEqual(plan["unmanaged_kept"], ["custom-community-tag"])


class PrLintTests(unittest.TestCase):
    def test_diff_tier_classification(self) -> None:
        self.assertEqual(
            pr_lint.classify_diff_tier(
                "app", ["README.md", "docs/guide.md", "lib/l10n/app_zh.arb", ".github/workflows/ci.yml"]
            ),
            "Tier S",
        )
        self.assertEqual(
            pr_lint.classify_diff_tier("app", ["lib/services/sync_helper.dart", "test/sync_test.dart"]),
            "Tier A",
        )
        self.assertEqual(
            pr_lint.classify_diff_tier("app", ["lib/services/foo.dart", "lib/pages/home_page.dart"]),
            "Tier B",
        )
        self.assertEqual(
            pr_lint.classify_diff_tier("cloud", ["frontend/apps/web/src/App.tsx"]),
            "Tier B",
        )
        self.assertEqual(
            pr_lint.classify_diff_tier("web", ["src/components/Hero.tsx"]),
            "Tier B",
        )

    def test_valid_app_pr_passes_and_markdown_passes_verify_draft(self) -> None:
        files = [
            {"filename": "lib/pages/transaction/search/search_page.dart", "additions": 40, "deletions": 8},
            {"filename": "test/widgets/search_page_test.dart", "additions": 30, "deletions": 0},
        ]
        res = pr_lint.lint_pr(
            "app",
            "fix(search): 修复搜索结果左滑删除行键错位",
            VALID_APP_PR_BODY,
            files,
            author_association="NONE",
        )
        self.assertTrue(res["passed"], res)
        self.assertEqual(res["tier"], "Tier B")
        self.assertEqual(res["signals"]["linked_issues"], [764])
        self.assertTrue(res["signals"]["has_test_files"])

        md = pr_lint.render_markdown(res)
        self.assertIn("<!-- beecount-pr-lint-bot -->", md)
        self.assertIn("🤖 自动分析，未人工复核", md)
        vd = verify_draft.verify_draft_text(md, "public_comment")
        self.assertTrue(vd["passed"], vd)

    def test_title_checks_and_suggestions(self) -> None:
        # English-only title
        r1 = pr_lint.lint_pr("app", "fix(sync): handle null tag", VALID_APP_PR_BODY, ["lib/a.dart"])
        self.assertFalse(r1["checks"]["title"]["passed"])
        self.assertIsNotNone(r1["suggested_title"])
        self.assertTrue(r1["suggested_title"].startswith("fix(sync): "))

        # Missing Conventional Commit type
        r2 = pr_lint.lint_pr("app", "修复导出 CSV 编码问题", VALID_APP_PR_BODY, ["lib/a.dart"])
        self.assertFalse(r2["checks"]["title"]["passed"])
        self.assertEqual(r2["suggested_title"], "fix: 修复导出 CSV 编码问题")

        # Trailing Chinese period
        r3 = pr_lint.lint_pr("app", "feat(search): 支持搜索结果左滑删除。", VALID_APP_PR_BODY, ["lib/a.dart"])
        self.assertFalse(r3["checks"]["title"]["passed"])
        self.assertEqual(r3["suggested_title"], "feat(search): 支持搜索结果左滑删除")

        # Too long (> 65 chars)
        long_subject = "修" * 70
        r4 = pr_lint.lint_pr("app", f"fix: {long_subject}", VALID_APP_PR_BODY, ["lib/a.dart"])
        self.assertFalse(r4["checks"]["title"]["passed"])
        self.assertLessEqual(len(r4["suggested_title"].split(": ", 1)[1]), 65)

        # Uppercase scope normalized in suggestion
        r5 = pr_lint.lint_pr("app", "feat(Search): 支持搜索。", VALID_APP_PR_BODY, ["lib/a.dart"])
        self.assertFalse(r5["checks"]["title"]["passed"])
        self.assertEqual(r5["suggested_title"], "feat(search): 支持搜索")

    def test_unmodified_repo_pr_template_fails_cleanly_without_false_issue_link(self) -> None:
        template_path = WORKTREE_ROOT / ".github/PULL_REQUEST_TEMPLATE.md"
        template_body = template_path.read_text(encoding="utf-8")
        res = pr_lint.lint_pr(
            "app",
            "fix(search): 修复搜索异常",
            template_body,
            ["lib/pages/search_page.dart"],
        )
        self.assertFalse(res["passed"])
        self.assertFalse(res["checks"]["cla"]["passed"])
        self.assertFalse(res["checks"]["description"]["passed"])
        self.assertTrue(res["checks"]["checkbox_contradiction"]["passed"])
        self.assertEqual(res["signals"]["linked_issues"], [])

    def test_cla_check_app_cloud_vs_web_mit(self) -> None:
        body_no_cla = """## 变更说明 / What & Why
更新安装文档中的环境变量示例，补充缺失的配置字段说明与默认值。

## 贡献者许可条款 / Contributor License Terms
- [ ] 我已阅读并同意贡献者许可条款
"""
        r_app = pr_lint.lint_pr("app", "docs: 补充安装文档环境变量说明", body_no_cla, ["docs/install.md"])
        self.assertFalse(r_app["checks"]["cla"]["passed"])
        self.assertEqual(r_app["checks"]["self_test_section"]["status"], "exempt")

        r_cloud = pr_lint.lint_pr("cloud", "docs: 补充安装文档环境变量说明", body_no_cla, ["docs/install.md"])
        self.assertFalse(r_cloud["checks"]["cla"]["passed"])

        r_web = pr_lint.lint_pr("web", "docs: 补充安装文档环境变量说明", body_no_cla, ["docs/install.md", "i18n/en/install.md"])
        self.assertTrue(r_web["checks"]["cla"]["passed"])
        self.assertEqual(r_web["checks"]["cla"]["status"], "exempt")
        self.assertTrue(r_web["passed"], r_web)

    def test_checkbox_contradiction_pr740_and_meta_exemption(self) -> None:
        # PR #740 contradiction pattern MUST fail
        bad_body = """## 变更说明 / What & Why
修复导入账单时日期解析失败导致的异常退出，补充空值保护分支逻辑。

## 自测情况 / Self-tested
- [x] `flutter analyze` (未执行)
- [x] `flutter test` 通过 - not run
- [x] 真机 / Real device（无法执行，手头无设备）

## 贡献者许可条款 / Contributor License Terms
- [x] 我已阅读并同意贡献者许可条款
"""
        res_bad = pr_lint.lint_pr("app", "fix(import): 修复日期解析异常", bad_body, ["lib/services/import.dart"])
        self.assertFalse(res_bad["checks"]["checkbox_contradiction"]["passed"])
        self.assertEqual(len(res_bad["checks"]["checkbox_contradiction"]["lines"]), 3)
        self.assertFalse(res_bad["passed"])

        # Meta checkbox "- [x] 不适用或未执行（说明原因：...）" MUST pass!
        good_meta_body = """## 变更说明 / What & Why
修复导入账单时日期解析失败导致的异常退出，补充空值保护分支逻辑。

## 自测情况 / Self-tested
- [ ] `flutter analyze` 无新增告警（未执行：纯远程编辑，待 CI 验证）
- [x] 不适用或未执行（说明原因：本地暂无 Flutter 3.27.3 环境，由 CI 验证）

## 贡献者许可条款 / Contributor License Terms
- [x] 我已阅读并同意贡献者许可条款
"""
        res_good = pr_lint.lint_pr("app", "fix(import): 修复日期解析异常", good_meta_body, ["lib/services/import.dart"])
        self.assertTrue(res_good["checks"]["checkbox_contradiction"]["passed"], res_good)
        self.assertTrue(res_good["passed"], res_good)

    def test_app_l10n_sync_check(self) -> None:
        r_missing_tw = pr_lint.lint_pr(
            "app",
            "docs(l10n): 调整账单搜索页空态文案",
            VALID_APP_PR_BODY,
            ["lib/l10n/app_zh.arb"],
        )
        self.assertFalse(r_missing_tw["checks"]["l10n_sync"]["passed"])

        r_both = pr_lint.lint_pr(
            "app",
            "docs(l10n): 调整账单搜索页空态文案",
            VALID_APP_PR_BODY,
            ["lib/l10n/app_zh.arb", "lib/l10n/app_zh_TW.arb", "lib/l10n/app_ko.arb"],
        )
        self.assertTrue(r_both["checks"]["l10n_sync"]["passed"])
        self.assertTrue(any(w["check"] == "l10n_sync" for w in r_both["warnings"]))

    def test_web_sqlite_block_and_i18n_warning(self) -> None:
        body = """## 变更说明
更新官网中文同步排错指南并重新整理章节目录，便于新用户快速检索问题。
"""
        r_sqlite = pr_lint.lint_pr(
            "web",
            "docs: 更新官网同步排错文档",
            body,
            ["docs/sync.md", "data/docs-index.sqlite"],
        )
        self.assertFalse(r_sqlite["checks"]["web_rules"]["passed"])
        self.assertFalse(r_sqlite["passed"])
        self.assertTrue(any(w["check"] == "web_rules" for w in r_sqlite["warnings"]))

    def test_ui_evidence_tier_b_error_vs_warning_vs_reason(self) -> None:
        body_checked_no_img = """## 变更说明 / What & Why
优化分类管理页卡片圆角与间距显示效果，避免小屏机型出现裁切。

## 自测情况 / Self-tested
- [x] UI 或可见行为变更：已附同条件前后对照截图

## 贡献者许可条款 / Contributor License Terms
- [x] 我已阅读并同意贡献者许可条款
"""
        r_err = pr_lint.lint_pr(
            "app",
            "style(category): 优化分类卡片间距",
            body_checked_no_img,
            ["lib/pages/category_page.dart"],
        )
        self.assertFalse(r_err["checks"]["ui_evidence"]["passed"])

        body_unchecked_no_reason = body_checked_no_img.replace("- [x] UI", "- [ ] UI")
        r_warn = pr_lint.lint_pr(
            "app",
            "style(category): 优化分类卡片间距",
            body_unchecked_no_reason,
            ["lib/pages/category_page.dart"],
        )
        self.assertTrue(r_warn["checks"]["ui_evidence"]["passed"])
        self.assertTrue(any(w["check"] == "ui_evidence" for w in r_warn["warnings"]))

    def test_stage0_risk_signals(self) -> None:
        # Template comment `<!-- Closes #123 -->` must NOT count as a linked issue!
        body_unlinked = """<!-- 完整解决默认分支问题用 Closes #123 -->
## 变更说明 / What & Why
新增「星夜」全页动态着色器皮肤，包含新的皮肤资源目录和偏好配置同步字段。

## 自测情况 / Self-tested
- [x] `flutter test` 通过（不适用 / 未执行：）

## 贡献者许可条款 / Contributor License Terms
- [x] 我已阅读并同意贡献者许可条款
"""
        files = [
            {"filename": "assets/header_skins/starry_night/scene.jpg", "additions": 10, "deletions": 0, "status": "added"},
            {"filename": "lib/cloud/sync/sync_engine_apply.dart", "additions": 120, "deletions": 5, "status": "modified"},
            {"filename": "lib/styles/header_skin_registry.dart", "additions": 60, "deletions": 2, "status": "added"},
            {"filename": "android/app/src/main/AndroidManifest.xml", "additions": 5, "deletions": 0, "status": "modified"},
        ]
        res = pr_lint.lint_pr("app", "feat(skin): 新增星夜动态皮肤", body_unlinked, files)
        sig = res["signals"]
        self.assertEqual(sig["linked_issues"], [])
        self.assertTrue(sig["large_unlinked_feature"])
        self.assertTrue(sig["touches_db_or_sync"])
        self.assertTrue(sig["touches_skin_assets"])
        self.assertTrue(sig["touches_security_or_privacy"])
        self.assertFalse(sig["has_test_files"])

    def test_pr_lint_offline_cli_modes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            body_file = Path(tmp) / "body.md"
            files_file = Path(tmp) / "files.json"
            body_file.write_text(VALID_APP_PR_BODY, encoding="utf-8")
            files_file.write_text(json.dumps(["lib/services/calc.dart"]), encoding="utf-8")

            stdout = io.StringIO()
            with contextlib.redirect_stdout(stdout):
                rc = pr_lint.main(
                    [
                        "--repo",
                        "app",
                        "--title",
                        "fix(calc): 修复金额舍入边界",
                        "--body-file",
                        str(body_file),
                        "--files-json",
                        str(files_file),
                        "--json",
                    ]
                )
            self.assertEqual(rc, 0)
            parsed = json.loads(stdout.getvalue())
            self.assertTrue(parsed["passed"])
            self.assertEqual(parsed["tier"], "Tier A")


class PrecheckTests(unittest.TestCase):
    def setUp(self) -> None:
        self.now = datetime(2026, 12, 24, 12, 0, 0, tzinfo=timezone.utc)

    def _ts(self, minutes_ago: int) -> str:
        return (self.now - timedelta(minutes=minutes_ago)).isoformat().replace("+00:00", "Z")

    def test_maintainer_and_bot_skip(self) -> None:
        for user, assoc in [
            ({"login": "TNT-Likely", "type": "User"}, "OWNER"),
            ({"login": "some-collab", "type": "User"}, "COLLABORATOR"),
            ({"login": "orca-bots[bot]", "type": "Bot"}, "NONE"),
            ({"login": "dependabot[bot]", "type": "Bot"}, "NONE"),
        ]:
            res = precheck.evaluate_precheck(
                {"repo": "app", "number": 10, "state": "open", "user": user, "author_association": assoc},
                item_type="issue",
                now=self.now,
            )
            self.assertEqual(res["action"], "skip")
            self.assertEqual(res["reason"], "maintainer_or_bot")
            self.assertEqual(res["exit_code"], 10)

    def test_maintainer_comment_skip(self) -> None:
        res = precheck.evaluate_precheck(
            {
                "repo": "app",
                "number": 775,
                "state": "open",
                "user": {"login": "community-user", "type": "User"},
                "author_association": "NONE",
                "comments": [
                    {"user": {"login": "TNT-Likely", "type": "User"}, "author_association": "OWNER", "body": "收到"}
                ],
            },
            item_type="issue",
            event="comment",
            now=self.now,
        )
        self.assertEqual(res["action"], "skip")
        self.assertEqual(res["reason"], "maintainer_or_bot_comment")
        self.assertEqual(res["exit_code"], 10)

    def test_private_takeover_ignore(self) -> None:
        res = precheck.evaluate_precheck(
            {
                "repo": "app",
                "number": 746,
                "state": "open",
                "user": {"login": "mashirozx", "type": "User"},
                "author_association": "CONTRIBUTOR",
                "updated_at": self._ts(30),
            },
            item_type="pr",
            ignored_items={("app", "pr", 746)},
            now=self.now,
        )
        self.assertEqual(res["action"], "skip")
        self.assertEqual(res["reason"], "maintainer_takeover")
        self.assertEqual(res["exit_code"], 10)

    def test_needs_info_skip_and_community_reply_proceed(self) -> None:
        base = {
            "repo": "app",
            "number": 780,
            "state": "open",
            "user": {"login": "reporter", "type": "User"},
            "author_association": "NONE",
            "labels": ["bug", "needs-info"],
            "comments": [
                {"user": {"login": "orca-bots[bot]", "type": "Bot"}, "body": "请补充复现步骤"}
            ],
        }
        r_open = precheck.evaluate_precheck(base, item_type="issue", event="opened", now=self.now)
        self.assertEqual(r_open["action"], "skip")
        self.assertEqual(r_open["reason"], "waiting_needs_info")
        self.assertEqual(r_open["exit_code"], 10)

        with_reply = dict(base)
        with_reply["comments"] = list(base["comments"]) + [
            {"user": {"login": "reporter", "type": "User"}, "author_association": "NONE", "body": "补充日志如下"}
        ]
        r_reply = precheck.evaluate_precheck(with_reply, item_type="issue", event="comment", now=self.now)
        self.assertEqual(r_reply["action"], "proceed")
        self.assertEqual(r_reply["exit_code"], 0)

    def test_pr_debounce_defer_and_proceed(self) -> None:
        recent_pr = {
            "repo": "app",
            "number": 790,
            "state": "open",
            "user": {"login": "contrib", "type": "User"},
            "author_association": "NONE",
            "updated_at": self._ts(2),
        }
        r_defer = precheck.evaluate_precheck(
            recent_pr, item_type="pr", event="pushed", debounce_seconds=240, now=self.now
        )
        self.assertEqual(r_defer["action"], "defer")
        self.assertEqual(r_defer["reason"], "debounce_active")
        self.assertEqual(r_defer["exit_code"], 11)
        self.assertGreater(r_defer["wait_seconds"], 0)

        older_pr = dict(recent_pr, updated_at=self._ts(10))
        r_ok = precheck.evaluate_precheck(
            older_pr, item_type="pr", event="pushed", debounce_seconds=240, now=self.now
        )
        self.assertEqual(r_ok["action"], "proceed")
        self.assertEqual(r_ok["exit_code"], 0)

    def test_pr_max_ai_review_rounds_escalate_human(self) -> None:
        pr_payload = {
            "repo": "app",
            "number": 791,
            "state": "open",
            "user": {"login": "contrib", "type": "User"},
            "author_association": "NONE",
            "updated_at": self._ts(20),
            "reviews": [
                {"user": {"login": "orca-bots[bot]", "type": "Bot"}, "body": "第一轮意见\n\n🤖 AI 辅助评审"},
                {"user": {"login": "orca-bots[bot]", "type": "Bot"}, "body": "第二轮意见\n\n🤖 AI 辅助评审"},
            ],
        }
        res = precheck.evaluate_precheck(pr_payload, item_type="pr", now=self.now)
        self.assertEqual(res["action"], "escalate_human")
        self.assertEqual(res["reason"], "max_ai_review_rounds_reached")
        self.assertEqual(res["ai_review_rounds"], 2)
        self.assertEqual(res["exit_code"], 0)

    def test_pr_author_requested_human_escalate(self) -> None:
        pr_payload = {
            "repo": "app",
            "number": 746,
            "state": "open",
            "user": {"login": "mashirozx", "type": "User"},
            "author_association": "CONTRIBUTOR",
            "updated_at": self._ts(1),  # Should escalate even inside debounce window!
            "comments": [
                {
                    "user": {"login": "mashirozx", "type": "User"},
                    "author_association": "CONTRIBUTOR",
                    "body": "@TNT-Likely 麻烦真人看一下，跟 ai 对接太累了",
                }
            ],
        }
        res = precheck.evaluate_precheck(pr_payload, item_type="pr", event="comment", now=self.now)
        self.assertEqual(res["action"], "escalate_human")
        self.assertEqual(res["reason"], "author_requested_human")
        self.assertEqual(res["exit_code"], 0)

    def test_closed_duplicate_objection_allowed(self) -> None:
        closed_dup = {
            "repo": "app",
            "number": 758,
            "state": "closed",
            "user": {"login": "reporter", "type": "User"},
            "author_association": "NONE",
            "labels": ["bug", "duplicate"],
            "comments": [
                {"user": {"login": "reporter", "type": "User"}, "body": "这不是同一个问题，我的现象不同"}
            ],
        }
        res = precheck.evaluate_precheck(closed_dup, item_type="issue", event="comment", now=self.now)
        self.assertEqual(res["action"], "proceed")

    def test_issue_lint_gate_catches_blank_prefix_and_exempts_donation_and_triaged(self) -> None:
        # Blank prefix title like #787 ("[Bug]") must be intercepted deterministically
        blank_title_issue = {
            "repo": "app",
            "number": 787,
            "title": "[Bug]",
            "body": (
                "### 前置检查\n- [x] 我已查阅官方文档\n### 问题描述\n"
                "1.我的页面选择绿支出红收入后支出的颜色还是红色。2.正方形小组件不是2x2而是2x3，截图见附件。\n"
                "### BeeCount Cloud 服务端版本\n_No response_"
            ),
            "state": "open",
            "user": {"login": "reporter", "type": "User"},
            "author_association": "NONE",
            "labels": ["bug"],
        }
        res_blank = precheck.evaluate_precheck(
            blank_title_issue, item_type="issue", event="opened", now=self.now
        )
        self.assertEqual(res_blank["action"], "needs_info")
        self.assertEqual(res_blank["reason"], "issue_lint_failed")
        codes = {p["code"] for p in res_blank["issue_lint_problems"]}
        self.assertEqual(codes, {"title_too_short", "title_vague"})

        # Boilerplate-only body with _No response_ and preflight checkboxes fails body_too_short
        empty_body_issue = {
            "repo": "app",
            "number": 799,
            "title": "[Bug] 账单页面偶尔出现显示异常现象",
            "body": (
                "### 前置检查\n"
                "- [x] 我已查阅官方文档，确认不是使用方式问题\n"
                "- [x] 我已搜过已有 Issues，没有找到重复\n"
                "### 问题描述\n闪退\n### 复现步骤\n1.\n2.\n### 日志\n```text\n```\n_No response_"
            ),
            "state": "open",
            "user": {"login": "reporter", "type": "User"},
            "author_association": "NONE",
            "labels": ["bug"],
        }
        res_empty = precheck.evaluate_precheck(
            empty_body_issue, item_type="issue", event="opened", now=self.now
        )
        self.assertEqual(res_empty["action"], "needs_info")
        self.assertEqual([p["code"] for p in res_empty["issue_lint_problems"]], ["body_too_short"])

        # [Donation] registration issues are exempt even with short title "[Donation]"
        donation_issue = {
            "repo": "app",
            "number": 786,
            "title": "[Donation]",
            "body": "### 捐赠截图\n![img](https://example.com/a.png)",
            "state": "open",
            "user": {"login": "donor", "type": "User"},
            "author_association": "NONE",
            "labels": ["donation"],
        }
        res_don = precheck.evaluate_precheck(
            donation_issue, item_type="issue", event="opened", now=self.now
        )
        self.assertEqual(res_don["action"], "proceed")

        # Already triaged issue (e.g. has P3/S3/needs-discussion) is NOT retroactively lint-blocked on replies
        triaged_issue = dict(
            blank_title_issue,
            labels=["bug", "P3", "S3", "needs-discussion"],
            comments=[{"user": {"login": "reporter", "type": "User"}, "body": "补一张桌面截图"}],
        )
        res_triaged = precheck.evaluate_precheck(
            triaged_issue, item_type="issue", event="comment", now=self.now
        )
        self.assertEqual(res_triaged["action"], "proceed")

        # After author edits title/body to meet thresholds and replies, needs-info resolves cleanly
        fixed_issue = dict(
            blank_title_issue,
            title="[Bug] 我的页负结余未跟随收支颜色且小组件占 3x2",
            labels=["bug", "needs-info"],
            comments=[{"user": {"login": "reporter", "type": "User"}, "body": "已按提示补充标题"}],
        )
        res_fixed = precheck.evaluate_precheck(
            fixed_issue, item_type="issue", event="comment", now=self.now
        )
        self.assertEqual(res_fixed["action"], "proceed")
        self.assertEqual(res_fixed["reason"], "needs_info_resolved")


GRADING_MATRIX_PATH = (
    WORKTREE_ROOT / ".agents/skills/beecount-issue-triage/references/grading-matrix.md"
)


def _public_template(letter):
    """Return the fenced body of public reply template `letter` in grading-matrix.md."""
    match = re.search(
        rf"^### 模板 {letter}[：:][^\n]*\n+```markdown\n(.*?)\n```",
        GRADING_MATRIX_PATH.read_text(encoding="utf-8"),
        flags=re.MULTILINE | re.DOTALL,
    )
    if match is None:
        raise AssertionError(f"grading-matrix.md 中找不到模板 {letter} 的 markdown 代码块")
    return match.group(1)


class VerifyDraftTests(unittest.TestCase):
    def test_public_templates_f_and_g_pass_verification(self) -> None:
        # 模板 F / G 必须能逐字使用：不含内部词；把 <…> 占位符换成中性文字后整篇通过公开评论校验
        for letter in ("F", "G"):
            template = _public_template(letter)
            for draft in (template, re.sub(r"<[^<>\n]+>", "示例", template)):
                self.assertEqual(verify_draft.find_forbidden_leaks(draft), [], f"模板 {letter} 含禁用词")
                result = verify_draft.verify_draft_text(draft, "public_comment")
                self.assertEqual(
                    [e for e in result["errors"] if e["check"] == "internal_leak"], [], f"模板 {letter}: {result}"
                )
                self.assertTrue(result["passed"], f"模板 {letter}: {result}")

    def test_forbidden_leak_words_blocked(self) -> None:
        for term in ("条目", "Needs you", "worker-start", "NO_REPLY", "private-decisions", "值守", "主人", "handoff"):
            draft = f"感谢反馈！已在内部 {term} 记录此事。\n\n🤖 自动分析，未人工复核"
            res = verify_draft.verify_draft_text(draft, "public_comment")
            self.assertFalse(res["passed"], f"Expected leak term {term!r} to fail")
            self.assertTrue(
                any(m["term"] == term and m["line"] == 1 for m in res["leak_matches"]),
                f"Missing match for {term!r}: {res}",
            )

    def test_file_line_grounding_against_real_git_head(self) -> None:
        valid_draft = (
            "经核查，`lib/main.dart:1-20` 与 `lib/main.dart:50` 为启动入口位置。\n\n"
            "🤖 AI 辅助评审"
        )
        res_ok = verify_draft.verify_draft_text(
            valid_draft,
            "pr_review",
            repo_path=WORKTREE_ROOT,
            ref="HEAD",
        )
        self.assertTrue(res_ok["passed"], res_ok)
        self.assertEqual(len(res_ok["file_line_refs"]), 2)
        self.assertTrue(all(r["valid"] for r in res_ok["file_line_refs"]))

        bad_line_draft = "请检查 `lib/main.dart:99999` 处的初始化逻辑。\n\n🤖 AI 辅助评审"
        res_oob = verify_draft.verify_draft_text(
            bad_line_draft,
            "pr_review",
            repo_path=WORKTREE_ROOT,
            ref="HEAD",
        )
        self.assertFalse(res_oob["passed"])
        self.assertTrue(any(e["check"] == "file_line_grounding" for e in res_oob["errors"]))

        missing_file_draft = "请检查 `lib/does_not_exist_xyz_999.dart:10`。\n\n🤖 AI 辅助评审"
        res_missing = verify_draft.verify_draft_text(
            missing_file_draft,
            "pr_review",
            repo_path=WORKTREE_ROOT,
            ref="HEAD",
        )
        self.assertFalse(res_missing["passed"])
        self.assertTrue(any("不存在" in e["message"] for e in res_missing["errors"]))

        # Default ref resolves automatically when repo_path is given without ref
        res_default_ref = verify_draft.verify_draft_text(
            bad_line_draft,
            "pr_review",
            repo_path=WORKTREE_ROOT,
            ref=None,
        )
        self.assertFalse(res_default_ref["passed"])
        self.assertIsNotNone(res_default_ref["ref"])
        self.assertTrue(any(e["check"] == "file_line_grounding" for e in res_default_ref["errors"]))

    def test_cloud_and_web_path_roots_extracted_and_hidden_signature_blocked(self) -> None:
        refs = verify_draft.extract_file_line_refs(
            "检查 `tests/conftest.py:12`、`alembic/env.py:8`、`i18n/en/code.json:3`、`static/img/a.png:1`。"
        )
        paths = [r["path"] for r in refs]
        self.assertIn("tests/conftest.py", paths)
        self.assertIn("alembic/env.py", paths)
        self.assertIn("i18n/en/code.json", paths)
        self.assertIn("static/img/a.png", paths)

        hidden_comment = "感谢反馈，问题已核实。\n<!-- 🤖 自动分析，未人工复核 -->"
        r_hidden_comment = verify_draft.verify_draft_text(hidden_comment, "public_comment")
        self.assertFalse(r_hidden_comment["passed"])
        self.assertTrue(any(e["check"] == "signature" for e in r_hidden_comment["errors"]))

        hidden_fence = "感谢反馈，问题已核实。\n```\n🤖 AI 辅助评审\n```"
        r_hidden_fence = verify_draft.verify_draft_text(hidden_fence, "pr_review")
        self.assertFalse(r_hidden_fence["passed"])
        self.assertTrue(any(e["check"] == "signature" for e in r_hidden_fence["errors"]))

    def test_signature_and_language_rules(self) -> None:
        # public_comment requires auto footer
        r_missing_sig = verify_draft.verify_draft_text("感谢反馈，问题已记录。", "public_comment")
        self.assertFalse(r_missing_sig["passed"])

        # public_comment with --as-owner FORBIDS auto footer
        r_owner_clean = verify_draft.verify_draft_text("感谢反馈，请升级至最新版本重试。", "public_comment", as_owner=True)
        self.assertTrue(r_owner_clean["passed"], r_owner_clean)

        r_owner_bad = verify_draft.verify_draft_text(
            "感谢反馈。\n\n🤖 自动分析，未人工复核", "public_comment", as_owner=True
        )
        self.assertFalse(r_owner_bad["passed"])

        # pr_review requires AI review signature
        r_rev_bad = verify_draft.verify_draft_text("代码整体清晰，建议补充单测。", "pr_review")
        self.assertFalse(r_rev_bad["passed"])

        r_rev_ok = verify_draft.verify_draft_text("代码整体清晰，建议补充单测。\n\n🤖 AI 辅助评审", "pr_review")
        self.assertTrue(r_rev_ok["passed"], r_rev_ok)

        # Bilingual heading blocked unless allow_english
        bilingual = "## 变更说明 / What & Why\n已核实。\n\n🤖 自动分析，未人工复核"
        r_bi = verify_draft.verify_draft_text(bilingual, "public_comment")
        self.assertFalse(r_bi["passed"])

        # English-only allowed with allow_english=True
        en_draft = "Thanks for reporting this issue.\n\n🤖 自动分析，未人工复核"
        self.assertFalse(verify_draft.verify_draft_text(en_draft, "public_comment")["passed"])
        self.assertTrue(
            verify_draft.verify_draft_text(en_draft, "public_comment", allow_english=True)["passed"]
        )


class PublishDryRunTests(unittest.TestCase):
    def test_publish_blocks_leaky_draft_on_comment_review_close(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            leaky = Path(tmp) / "leaky.md"
            leaky.write_text("已记录到 Needs you 条目里。\n\n🤖 自动分析，未人工复核", encoding="utf-8")

            err = io.StringIO()
            with contextlib.redirect_stderr(err):
                rc1 = publish.main(
                    ["comment", "--repo", "app", "--number", "775", "--body-file", str(leaky), "--dry-run"]
                )
            self.assertEqual(rc1, 1)
            self.assertIn("blocked", err.getvalue().lower())

            leaky_rev = Path(tmp) / "leaky_rev.md"
            leaky_rev.write_text("请先检查 worker-start 产物。\n\n🤖 AI 辅助评审", encoding="utf-8")
            with contextlib.redirect_stderr(io.StringIO()):
                rc2 = publish.main(
                    [
                        "review",
                        "--repo",
                        "app",
                        "--number",
                        "767",
                        "--event",
                        "comment",
                        "--body-file",
                        str(leaky_rev),
                        "--dry-run",
                    ]
                )
            self.assertEqual(rc2, 1)

            with contextlib.redirect_stderr(io.StringIO()):
                rc3 = publish.main(
                    [
                        "close",
                        "--repo",
                        "app",
                        "--type",
                        "issue",
                        "--number",
                        "758",
                        "--reason",
                        "duplicate",
                        "--body-file",
                        str(leaky),
                        "--dry-run",
                    ]
                )
            self.assertEqual(rc3, 1)

    def test_publish_dry_run_planned_actions(self) -> None:
        # 1. labels --set-grade P1,S2
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = publish.main(
                [
                    "labels",
                    "--repo",
                    "app",
                    "--number",
                    "775",
                    "--add",
                    "accepted",
                    "--set-grade",
                    "P1,S2",
                    "--json",
                ]
            )
        self.assertEqual(rc, 0)
        data = json.loads(out.getvalue())
        self.assertEqual(data["mode"], "dry-run")
        self.assertEqual(data["add"], ["P1", "S2", "accepted"])
        self.assertEqual(data["remove"], ["P0", "P2", "P3", "S1", "S3", "S4"])

        with tempfile.TemporaryDirectory() as tmp:
            # 2. comment
            comment_file = Path(tmp) / "comment.md"
            comment_file.write_text("感谢提交反馈，问题已核实。\n\n🤖 自动分析，未人工复核", encoding="utf-8")
            out_c = io.StringIO()
            with contextlib.redirect_stdout(out_c):
                rc_c = publish.main(
                    [
                        "comment",
                        "--repo",
                        "app",
                        "--number",
                        "775",
                        "--body-file",
                        str(comment_file),
                        "--marker",
                        "<!-- beecount-pr-lint-bot -->",
                        "--json",
                    ]
                )
            self.assertEqual(rc_c, 0)
            c_data = json.loads(out_c.getvalue())
            self.assertEqual(c_data["mode"], "dry-run")
            self.assertTrue(c_data["verification"]["passed"])
            self.assertTrue(c_data["planned_actions"])

            # 3. review (with real HEAD grounding)
            rev_file = Path(tmp) / "review.md"
            rev_file.write_text("查看 `lib/main.dart:1-10`，建议补充边界测试。\n\n🤖 AI 辅助评审", encoding="utf-8")
            out_r = io.StringIO()
            with contextlib.redirect_stdout(out_r):
                rc_r = publish.main(
                    [
                        "review",
                        "--repo",
                        "app",
                        "--number",
                        "767",
                        "--event",
                        "request-changes",
                        "--body-file",
                        str(rev_file),
                        "--ref",
                        "HEAD",
                        "--delete-lint-markers",
                        "--json",
                    ]
                )
            self.assertEqual(rc_r, 0)
            r_data = json.loads(out_r.getvalue())
            self.assertEqual(r_data["mode"], "dry-run")
            self.assertEqual(len(r_data["planned_actions"]), 2)

            # 5. comment --delete-marker without --body-file
            out_dm = io.StringIO()
            with contextlib.redirect_stdout(out_dm):
                rc_dm = publish.main(
                    [
                        "comment",
                        "--repo",
                        "app",
                        "--number",
                        "767",
                        "--marker",
                        "<!-- beecount-pr-lint-bot -->",
                        "--delete-marker",
                        "--json",
                    ]
                )
            self.assertEqual(rc_dm, 0)
            dm_data = json.loads(out_dm.getvalue())
            self.assertEqual(dm_data["mode"], "dry-run")
            self.assertTrue(dm_data["delete_marker"])
            self.assertEqual(len(dm_data["planned_actions"]), 1)

            # 4. close (as owner)
            close_file = Path(tmp) / "close.md"
            close_file.write_text("该问题与 #669 重复，请移步主讨论区跟进。", encoding="utf-8")
            out_cl = io.StringIO()
            with contextlib.redirect_stdout(out_cl):
                rc_cl = publish.main(
                    [
                        "close",
                        "--repo",
                        "app",
                        "--type",
                        "issue",
                        "--number",
                        "758",
                        "--reason",
                        "wontfix",
                        "--body-file",
                        str(close_file),
                        "--as-owner",
                        "--json",
                    ]
                )
            self.assertEqual(rc_cl, 0)
            cl_data = json.loads(out_cl.getvalue())
            self.assertEqual(cl_data["mode"], "dry-run")
            self.assertEqual(cl_data["gh_reason"], "not planned")

            # 6. Unknown label rejected by default, allowed with --allow-unknown-labels
            err_unk = io.StringIO()
            with contextlib.redirect_stderr(err_unk):
                rc_unk = publish.main(
                    ["labels", "--repo", "app", "--number", "776", "--add", "typo-label-xyz"]
                )
            self.assertEqual(rc_unk, 2)
            self.assertIn("Unknown label", err_unk.getvalue())

            out_unk_ok = io.StringIO()
            with contextlib.redirect_stdout(out_unk_ok):
                rc_unk_ok = publish.main(
                    [
                        "labels",
                        "--repo",
                        "app",
                        "--number",
                        "776",
                        "--add",
                        "typo-label-xyz",
                        "--allow-unknown-labels",
                        "--json",
                    ]
                )
            self.assertEqual(rc_unk_ok, 0)
            self.assertEqual(json.loads(out_unk_ok.getvalue())["add"], ["typo-label-xyz"])

    def test_publish_close_reason_invalid_maps_to_not_planned(self) -> None:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = publish.main(
                [
                    "close",
                    "--repo",
                    "app",
                    "--type",
                    "issue",
                    "--number",
                    "793",
                    "--reason",
                    "invalid",
                    "--dry-run",
                    "--json",
                ]
            )
        self.assertEqual(rc, 0)
        data = json.loads(out.getvalue())
        self.assertEqual(data["reason"], "invalid")
        self.assertEqual(data["gh_reason"], "not planned")


class CollectContextHelpersTests(unittest.TestCase):
    def test_keywords_media_and_precedent_scanning(self) -> None:
        kws = collect_context.extract_keywords(
            "[Bug] HyperOS 小组件空白无法显示",
            "在澎湃 OS 4 上添加 Android 小组件后变透明，参考 https://example.com/shot.png",
        )
        self.assertIn("HyperOS", kws)
        self.assertTrue(any("小组件" in k for k in kws))

        repos = collect_context.detect_target_repos("app", "云同步 Cloud 服务端报错")
        self.assertEqual(repos, ["app", "cloud"])

        urls = collect_context.extract_media_urls(
            [
                "![shot](https://github.com/user-attachments/assets/111-222)",
                "视频 https://gist.githubusercontent.com/user/abc/raw/demo.mp4",
                "<!-- ![ignored](https://example.com/ignored.png) -->",
            ]
        )
        self.assertEqual(len(urls), 2)

        with tempfile.TemporaryDirectory() as tmp:
            doc = Path(tmp) / "guards.md"
            doc.write_text(
                "## 桌面小组件\n| Issue | 结论 |\n|---|---|\n| #669 | HyperOS 澎湃小组件透明 |\n",
                encoding="utf-8",
            )
            matches = collect_context.scan_markdown_precedents(doc, ["HyperOS", "小组件"])
            self.assertEqual(len(matches), 1)
            self.assertEqual(matches[0]["section"], "桌面小组件")
            self.assertEqual(matches[0]["score"], 2)

    def test_boilerplate_stripping_and_domain_anchor_recall(self) -> None:
        kw_778 = collect_context.extract_keywords(
            "[Feature] 希望在「分类管理」中增加分类排序入口",
            "### 前置检查\n- [x] 我已查阅 [官方文档](https://count.beejz.com/docs/intro)\n"
            "- [x] 我已搜过 [已有 Issues / Discussions](https://github.com/TNT-Likely/BeeCount/issues)\n"
            "### 遇到的问题\n目前分类排序只能在记账页面右上角的「更多选项」里设置\n### 替代方案\n_No response_",
        )
        self.assertNotIn("Issues", kw_778)
        self.assertNotIn("response", kw_778)
        self.assertNotIn("希望在", kw_778)
        self.assertIn("分类管理", kw_778)
        self.assertEqual(
            collect_context.detect_target_repos(
                "app",
                "### 前置检查\n- [x] 我已查阅 [官方文档](https://count.beejz.com/docs/intro)\n### 遇到的问题\n分类排序入口太隐蔽",
            ),
            ["app"],
        )

        kw_178 = collect_context.extract_keywords(
            "[Bug] 数据同步问题：管理员账号只能上传、拉不到云端数据",
            "成员账号正常同步，管理员账号清数据重装也拉不到",
        )
        guards_178 = collect_context.scan_markdown_precedents(common.PUBLIC_GUARDS_PATH, kw_178)
        self.assertTrue(any("同步拉取 500 条整页原子回滚" in m["excerpt"] for m in guards_178))


class ScriptEntrypointSmokeTests(unittest.TestCase):
    def test_direct_script_help_invocations(self) -> None:
        triage_dir = SCRIPTS_DIR / "triage"
        for script_name in (
            "sync_labels.py",
            "precheck.py",
            "pr_lint.py",
            "collect_context.py",
            "verify_draft.py",
            "publish.py",
        ):
            proc = subprocess.run(
                [sys.executable, str(triage_dir / script_name), "--help"],
                capture_output=True,
                text=True,
                check=False,
            )
            self.assertEqual(proc.returncode, 0, f"{script_name} --help failed: {proc.stderr}")


if __name__ == "__main__":
    unittest.main()
