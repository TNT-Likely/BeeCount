---
name: beecount-pr
description: 创建、更新、复查或合并 BeeCount 家族仓库的 PR。核对实际差异、可合并性、逐项验收证据及 Issue 关联，可独立处理普通 PR。
---

# BeeCount PR

按当前任务授权创建、更新、复查或合并。标题采用 Conventional Commits，标题主题和正文用中文。

## 创建、更新与复查

- 核对目标 remote、base、head 分支和实际 SHA。创建前查同仓、同 base 和 head 的已有 PR，超时后先向 GitHub 查证。复查既有 PR 时同时读取最新正文、审查意见、检查与冲突状态。
- 先读实际差异，再使用 [PR 正文与验收质量规范](references/pr-quality.md)。每个独立问题写清触发条件、旧行为、原因、修复和对应验证。界面行为变化优先给出同条件实测对照，较小的文档或维护改动使用简版。
- 若有合并冲突，按更新分支的已有授权处理。对照两边意图解决冲突，复跑受影响场景，推送后回读 head 与合并状态。复查时发现正文范围或证据与 head 不符，先定位实际差异再更新结论。
- 已有验收轮次时，拿到规范 PR URL 即执行 `python3 scripts/qa/pr_lifecycle.py bind <轮次> <URL>`。跨仓工作使用 BeeCount 的共同登记位置，提前用 `start <轮次> --expect-pr OWNER/REPO` 记录待关联仓库。报告经 `pr_lifecycle.py report` 按内容哈希独立归档到 run 与工作树之外。
- 跨仓 PR 相互链接，分别写本仓变更、依赖和验证。已授权发布时按 [验收证据](../beecount-pr-qa-evidence/SKILL.md) 交付，一份联调报告由一条 PR 发布，其余 PR 引用。发布后回读实际正文，核对证据和 Issue 关联；交付说明列出当前验收环境状态、恢复入口及是否已执行 `prune-build`。
- 已登记隔离验收的 App 或 Cloud 开发轮次，交付前运行 [交付校验](references/pr-quality.md#交付校验)。`check-handoff` 在构建目录保留时比对构建产物，在 `prune-build` 后继续对照受保护的正常入口构建记录核验已安装二进制与 Flutter 载荷。校验失败时保留草稿，注明需补齐的证据或环境。

## 关联 Issue

- 先读用户给出的 Issue 及既有 PR 关联。需要查找时，用功能入口与症状搜本仓 Issue，包含开放、已关闭和评论里的反馈。涉及跨仓依赖时也查相关仓库。读候选 Issue 的描述、补充条件、已有修复和状态，再与当前差异及验收逐项比对。
- 默认分支为 base 且本次完整解决时，正文逐条写 `Closes #123` 或 `Closes OWNER/REPO#123`。只覆盖部分行为、背景或依赖时用正文普通链接，在相关场景下说明覆盖和仍需跟踪的部分。Development 区域的手工关联也会随合并关闭 Issue。仅关键词或模块相同的条目省略。[GitHub Issue 关联规则](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue)
- 需要多条 PR 才完整交付时，由最后完成交付的 PR 使用关闭关键词，前置 PR 普通引用。合并顺序未确定时，待所需 PR 都合并后核对交付并关闭。
- 创建或更新关联后，以及合并前，从 GitHub 的 Development 区域回读关闭关联，或用支持 `closingIssuesReferences` 的接口查询。预期关闭的 Issue 缺失时，核对目标分支、仓库和正文中的关闭语句。

## 合并

- 由用户授权后核对实际 head SHA、分支规则、审查和本轮约定的验收结果。默认使用 **Squash Merge**（`method: "squash"` 或 `gh pr merge --squash`），保持 `main` 线性单提交历史。仅在用户明确要求保留多提交时用其他方式。使用可校验预期 head 的入口，回读 GitHub 的 MERGED 状态和合并 SHA。网络失败后先查询远端。
- 合并成功或接续网页合并时，逐条回读本次应关闭的 Issue。若 Issue 已完整解决、所需 PR 均合入各自默认分支，且 Issue 仍打开，将它标为 `completed` 并回读确认。
- 调用 [验收回收](../beecount-qa-cleanup/SKILL.md) 查相同 PR 的已登记轮次。共用资源由该轮全部关联 PR 的合并状态决定。
