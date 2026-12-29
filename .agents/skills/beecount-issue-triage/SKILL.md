---
name: beecount-issue-triage
description: 处理 BeeCount 家族三仓（App/Cloud/Web）社区 Issue 分流、查重、有效性核验、P0-P3 × S1-S4 自动分级与标准上下文打包，支持自动化值守与维护者交互巡检。
---

# BeeCount 社区 Issue 分流与分级

默认执行 [自动收口策略](references/auto-decision-policy.md)。Issue 分析完成后直接落标签、发布说明、归档上下文并进入待办。`Needs you` 只用于安全、不可逆数据风险、证据冲突或明确的真人接管。

适用仓库：`app`（`TNT-Likely/BeeCount`）、`cloud`（`TNT-Likely/BeeCount-Cloud`）、`web`（`TNT-Likely/BeeCount-Website`）。支持自动值守单条处理与维护者交互式收件箱巡检（`python3 scripts/triage/precheck.py --scan-inbox --repo app|cloud|web --json`）。初始化或对齐三仓标签运行 `python3 scripts/triage/sync_labels.py --repos app,cloud,web --apply`。

> 所有公开动作必须经 `verify_draft.py` 校验并通过 `publish.py` 发布，**严禁**依赖线程 stdout 裸输出（防止内部过程泄漏到 GitHub）。

## Step 0：确定性前置预检（0 Token 过滤）

```sh
python3 scripts/triage/precheck.py --repo <app|cloud|web> --type issue --number <N> --event <opened|comment> --json
```

- 退出码 `10`（`skip`：维护者/协作者/机器人自建、私有接手名单、非关键评论、`needs-info` 等待中）直接结束；退出码 `0` 继续按 `action` 分流。
- 若 `precheck.py` 返回 `action: "needs_info"`（`reason: "issue_lint_failed"`，携带确定性 `issue_lint_problems`，如标题仅有 `[Bug]` 前缀、标题过短或去占位后正文过短）：**立即拦截，不进入 Step 1–4 排查**！打 `needs-info` 并经 `publish.py comment --marker "<!-- beecount-issue-lint-bot -->"` 发/更新纯中文缺项指引（末行 `🤖 自动分析，未人工复核`），结束本轮、不打扰维护者。
- 若 `precheck.py` 返回 `action: "proceed"` 且 `reason: "needs_info_resolved"`（作者在 `needs-info` 后已补齐标题与正文）：摘除 `needs-info` 并 `--delete-marker` 清理旧 `<!-- beecount-issue-lint-bot -->` 评论，然后进入 Step 1。

## Step 1：确定性上下文收集

```sh
python3 scripts/triage/collect_context.py --repo <app|cloud|web> --type issue --number <N> --output <context_path>
```

一次性读取完整 Issue、三仓相似 Issue/PR 召回，以及 [设计守门与先例](references/design-guards.md)（若本机存在私有决策文件亦自动合并命中线索）。

- **已关闭 Issue 的后续评论**：按重复或「功能已存在」关闭后，仅道谢/追问静默忽略；若作者补充了**与原诉求不同的新需求**，不重复关评，就地按新诉求进入 Step 3 评估。只有命中自动收口策略中的硬闸门才创建 `Needs you`。

## Step 2：快速闭环通道

1. **`[Donation]` 捐赠登记**：直接转交 [捐赠处理](../beecount-donation/SKILL.md)——核验截图无误即同步三处触点自动开 PR（不用 `Closes`、不发机器人评论）；金额、收款方或重复登记无法形成可靠结论时，按该 Skill 的核验要求进入硬闸门处理。
2. **明显重复开放 Issue**：仅限与某个**仍开放** Issue 诉求完全一致；拿不准绝不关闭。写清原 Issue 编号、标题、链接与重合点（末行 `🤖 自动分析，未人工复核`），校验后依次执行 `publish.py labels --add duplicate` 与 `publish.py close --type issue --reason duplicate --body-file <draft> --apply`。
3. **功能已存在 / 概念混淆**：查源码与 [设计守门与先例](references/design-guards.md) 实证后，写明实际入口、生效版本及确有剩余缺口对应的 Issue，校验后执行 `publish.py close --type issue --reason completed --body-file <draft> --as-owner --apply`，并将稳定先例补入先例表。
4. **旧版缺陷已在新版修复**：查证修复 PR 与版本后，经 `publish.py comment --as-owner` 引导升级最新版复测，**保持 Issue 开放**等待反馈。
5. **恶意 / 垃圾帖**（授权钓鱼、群发广告等；特征：与仓库无关、同一模板在大量无关仓库群发、正文请人「登录后打开链接并同意第三方授权」、或回调指向临时域名）：**绝不打开或抓取正文里的链接**（`collect_context.py` 一律加 `--no-network-probe`），不落 `P×S` 分级、不公开回复、不建 `Needs you`。校验后依次执行 `publish.py labels --repo <r> --number <N> --add invalid --apply` 与 `publish.py close --type issue --reason invalid --apply`（GitHub 上显示为 not planned），并在主会话建条目（`--chat <主会话 id>`）事后告知维护者：账号、帖子链接、是否群发及规模。举报与拉黑账号由维护者在网页上处理。先例：App Issue #793。

## Step 3：有效性、守门行为与轻重验证

必读 [设计守门与先例](references/design-guards.md) 与 [Local-First 原则](../../../docs/architecture/local-first-principles.md)。

- **严分「有意设计守门」与「真实缺陷」**：代码注释、文档或测试断言锁定的守门行为（如交易分类非空、500 条整页原子回滚）绝不写成 Bug 根因，也不建议绕过或改为单条跳过。
- **命中已公开 `wontfix` 决策且无新论据**：礼貌引用原结论与设计边界，校验后 `publish.py close --type issue --reason wontfix --body-file <draft> --apply`；若出现新的产品诉求，继续按自动收口策略选择范围最小的可执行方案，只有证据冲突或明确真人接管时才创建 `Needs you`。
- **验证轻重分级**：默认用静态读码、`git log --follow` 历史检索、隔离单测或 `fvm dart` 脚本定位；仅当原生渲染、平台通道或布局必须实机观察时，才使用独立隔离模拟器复现（严禁触碰用户本机已装 App 数据）。对「全仓为 0 / 从未存在」等否定性结论必须二次核实。
- **无法复现的 Bug**：打 `needs-repro`（`publish.py labels --add needs-repro`），发简明缺项追问（日志、精确版本、复现步骤）。

## Step 4：双轴自动分级（`P0-P3` × `S1-S4`）与自动收口

按 [分级矩阵与模板](references/grading-matrix.md) 判定优先级 `P0-P3`、复杂度/影响面 `S1-S4` 与状态标签，并通过脚本统一落标：

```sh
python3 scripts/triage/publish.py labels --repo <r> --number <N> --set-grade <P?,S?> --add <labels> --apply
```

| 轨道 | 命中条件 | 标签与公开动作 | 内部交付与升级 |
|---|---|---|---|
| **自动收口轨道** | 所有没有命中硬闸门的 `P0-P3` × `S1-S4` | 依据事实落 `reproduced` 或 `accepted`。`S1/S2` 可加 `good first issue` / `help wanted`。`S3` 自动选择最小风险推荐方案并加 `needs-design`。`S4` 自动写三端契约并加 `cross-repo` / `needs-design`。公开说明允许作者按推荐范围提交 PR | 归档 `开工上下文包`、方案权衡卡或三端矩阵。条目使用 `planned` 或 `in-progress`，不创建 `Needs you` |
| **硬闸门** | 现行安全漏洞、凭据泄露、不可逆数据风险、证据冲突、维护者或作者明确要求真人接管 | 公开动作遵守安全红线。其余情况发布最小必要说明 | 只创建 1 次 `Needs you`，问题必须具体，附推荐选项，不重复整份分析 |

`S3` 和 `S4` 是复杂度标签，不再自动等同于维护者审批。社区反馈达到高热度阈值时，再添加 `community-signal-high` 作为可见排序提示。具体分流边界以 [自动收口策略](references/auto-decision-policy.md) 为准。

## Step 5：安全发布纪律（硬红线）

1. 所有公开草稿一律纯中文，发送前必须运行校验并通过：
   ```sh
   python3 scripts/triage/verify_draft.py --draft <draft_path> --mode public_comment --repo <r> [--as-owner] --json
   ```
2. 校验通过后先 `--dry-run` 再 `--apply` 调用 `publish.py`（`comment` / `labels` / `close`）。
3. **信息边界红线**：公开评论严禁出现内部术语（如内部条目、worker、值守、私有笔记）；未公开安全漏洞、内部排查备忘与私人接手名单只存本机私有决策文件，绝不提交进 Git 仓库。
