---
name: beecount-delivery
description: BeeCount 功能开发的默认入口。按任务授权从设计、实现、隔离 QA 串联到 PR 证据、合并和验收回收，支持从任何阶段接续。
---

# BeeCount 开发流程

1. 用户授权开工的功能和修复默认交付实现、隔离验收、所有相关 PR 和运行中的验收环境。开工授权覆盖创建 PR 及发布脱敏验收证据。用户指定仅方案确认、设计或验收等独立阶段时，按该阶段目标交付。合并和发版分别取得授权。
2. 新页面、布局重组、入口移动或关键交互变化先用 [HTML 设计](../beecount-ui-design/SKILL.md) 出稿。交付实测基线和可操作的设计稿，取得用户对当前版本的确认后再实现界面。已有确认的设计或用户明确跳过审稿时可以继续。内部逻辑、CI、单点文案及细微样式调整可直接实现。
3. 开工及进入验证前，先用主 BeeCount checkout 的 `scripts/qa/pr_lifecycle.py overview` 或 `status <轮次>` 查找已有轮次，并查看当前资源负荷与排队状态。读写代码、设计、审查和定向单元/widget 测试无需排队；高开销编译与设备自动化由脚本按步骤动态调度（常规 2 并行、持续低负荷允许第 3 项，原生完整编译最多 2 项），排队时说明阻塞原因与活跃阶段。
4. 实现后按实际范围运行快速回归及 [隔离验收](../isolated-app-cloud-qa/SKILL.md)。在准备时统一传 `--round <轮次>`；纯 App 默认复用一台隔离模拟器，需要双向联调时才启动 Cloud。同轮改代码默认原地增量重建并复用设备；旧工作树缺少最新脚本时，直接调用主 BeeCount checkout 的管理入口并传 `--app-repo "$PWD"`。将本轮报告和 ZIP 通过 `pr_lifecycle.py report` 按内容哈希独立归档到 run 与工作树外。
5. 使用 [PR 操作](../beecount-pr/SKILL.md) 创建并准备所有相关 PR。核对实际差异、冲突和 Issue，按问题把方案与验证写在一起。已有验收轮次时立即 `bind`，按 [验收证据](../beecount-pr-qa-evidence/SKILL.md) 发布并回验正文内的实测前后对照和报告。首次交付时一起提供可复核的 PR、版本、能直接操作的验收环境及恢复入口；正常入口与 `check-handoff` 通过后，可用 `prune-build --apply` 释放本轮可再生的构建中间物与独占 DerivedData，同时保留运行中的设备、账本和 Cloud 供用户复核。确有阻塞时标明具体缺项并保留可用的环境，提前创建的 PR 仍以草稿交接。
6. 用户授权合并或接续网页已合并的 PR 时，按 [PR 操作](../beecount-pr/SKILL.md) 核对合并结果及本次已解决的 Issue，再接续 [回收](../beecount-qa-cleanup/SKILL.md)。本机也可通过用户级 `launchd` 定时执行 `reconcile --auto` 自动补查外部合并后的待回收轮次。回收状态与 PR 证据交付状态分别记录。

同一机器由主 BeeCount checkout 持有登记位置（`.git/beecount-qa`）。换会话先按 `overview`、轮次 ID 或 PR URL 查询状态，再继续第一项缺失的阶段。多个 run 使用同一个轮次 ID。具体命令见 [PR 验收交接](../isolated-app-cloud-qa/references/pr-lifecycle.md)。

建立开发轮次时登记需要确认的设计和需要前后对照的 PR 仓库。实现 UI 前运行 `check-design`，交付 PR 和验收环境前运行 `check-handoff`。完整命令与通过条件见 [交付校验](../beecount-pr/references/pr-quality.md#交付校验)。
