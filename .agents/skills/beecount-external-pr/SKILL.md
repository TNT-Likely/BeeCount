---
name: beecount-external-pr
description: 审查与收口 BeeCount 家族三仓（App/Cloud/Web）外部贡献者 PR——先执行合理性准入闸门，再分级快检、事实核验深审、2 轮熔断与维护者一键 Polish 落地。
---

# BeeCount 外部 PR 审查与收口

默认执行 Issue Skill 的 [自动收口策略](../beecount-issue-triage/references/auto-decision-policy.md)。外部 PR 的当前提交通过 GitHub PR Lint 后再进入评审。先判断是否值得收，再核对证据和代码。仅在涉及安全、不可逆数据风险、证据冲突或明确要求人工接管时请维护者介入。

适用仓库：`app`（`TNT-Likely/BeeCount`）、`cloud`（`TNT-Likely/BeeCount-Cloud`）、`web`（`TNT-Likely/BeeCount-Website`）的**外部贡献者 PR**。维护者自家 PR 与最终 Squash Merge 走 [BeeCount PR](../beecount-pr/SKILL.md)。

> 所有公开动作必须经 `verify_draft.py` 校验并通过 `publish.py` 发布，**严禁**依赖线程 stdout 裸输出。

## Pre-flight：确定性预检与上下文

```sh
python3 scripts/triage/precheck.py --repo <r> --type pr --number <N> --event <opened|pushed|comment> --json
python3 scripts/triage/collect_context.py --repo <r> --type pr --number <N> --output <context_path>
```

- 先执行预检。退出码 10 跳过自家 PR、私有接手名单和维护者或机器人评论。退出码 11 表示暂缓。以当前提交最新的 GitHub PR Lint 为准，跳过、未完成和失败均不放行。仅在退出码 0 且 `action=proceed` 时收集上下文。
- 若 `precheck.py` 返回 `action: "escalate_human"`（已达 2 轮实质 AI 评审，或作者明确要求维护者人工介入）：**立即跳过自动评审，直达 Stage 3**。
- 若复核期间 PR 已被维护者合并：不发任何公开评论，仅按文件 blob 核对落库内容与预期一致并留档。

## Stage 0：通过 PR Lint 后判断合理性

详规与模板见 [合理性准入闸门](references/rationality-gate.md)。先核对现有实现和需求范围。

1. **Verdict A（明确拒绝 → 自动关闭）**：`main` 已有等价功能（须源码实证并附入口）、100% 命中 [设计守门与先例](../beecount-issue-triage/references/design-guards.md) 中已公开 `wontfix` 决策且无新论据、或明显重复/垃圾 PR → `verify_draft.py` 校验后执行 `publish.py close --type pr --reason wontfix|duplicate --body-file <draft> --apply`。
2. **Verdict B（硬闸门 → 暂停并只问一次）**：命中现行安全漏洞、凭据泄露、不可逆数据风险、无法安全回滚的破坏性迁移、证据冲突，或维护者 / 作者明确要求真人接管 → **停止自动深审**，仅公开必要且可披露的信息，私下向维护者说明风险和建议，一次问清需要决定的问题。
3. **Verdict C（自动放行 → 进入 Stage 1）**：修复已确认 Bug、实现已确认或自动规划的 `S1/S2/S3/S4` Issue，或清晰的文档/翻译/构建/小修。`S3/S4` 仍按三端契约、兼容边界和推荐范围审查，不再因为复杂度标签单独暂停。

## Stage 1：按风险核对证据

GitHub PR Lint 已确认基础规范。按照 [评审与收口规范](references/review-and-polish.md) 的 Tier S / A / B 核实变更范围和自测证据。App 的本地 `pr_lint.py` 可辅助核对，Cloud 和 Web 以各自仓库的工作流为准。提示项和合理豁免不阻塞深审，不重复催模板、打标签或发通过评论。若提交或检查状态发生变化，停止本轮，重新预检。

## Stage 2：分级深审、事实核验与自动发布

对照 [设计守门与先例](../beecount-issue-triage/references/design-guards.md)、[Local-First 原则](../../../docs/architecture/local-first-principles.md) 与 [评审与收口规范](references/review-and-polish.md) 中的专项代码审查清单：

1. **轻量验证优先**：在隔离 worktree 执行静态检查与定向测试（App：`flutter analyze` + 定向 `flutter test`；Cloud：基线对比 `pytest`；Web：`pnpm build`）；仅当涉及原生平台通道、真实渲染或布局回归时，才启用独立隔离模拟器复核（严禁触碰用户本机已装 App 数据）。堆叠 PR 必须用 `git merge-base` 核实真实父子链与合并顺序。
2. **事实核验门禁（发前必过）**：每条评论须对应实测证据，不把未证实猜测写进评审，不要求作者顺手改造无关共享组件。发布前必跑：
   ```sh
   python3 scripts/triage/verify_draft.py --draft <draft_path> --mode pr_review --repo <r> --ref <head_sha> --json
   ```
3. **发布评审**。实际发布时必须用 `--ref` 传入审查时记录的完整 40 位提交 SHA。发布前复核当前提交和 PR Lint，期间有新变更则重新预检。正文使用中文，末行附 `🤖 AI 辅助评审`。
   ```sh
   python3 scripts/triage/publish.py review --repo <r> --number <N> --event <request-changes|comment> --body-file <draft_path> --ref <head_sha> --delete-lint-markers --apply
   ```
   - `request-changes` **仅限**代码缺陷、逻辑回归、安全风险、Local-First 违例或关键验证缺失等实质阻塞；
   - 仅有非阻塞改进建议用 `comment`；
   - 无阻塞且无需告知作者时静默留档，准备进入合并交接。

## Stage 3：2 轮熔断与维护者一键收口（`Polish & Land`）

- **硬熔断红线**：同一 PR 最多 **2 轮实质 AI 评审**；**绝不为纯形式项**（同步 PR 描述文字、更新候选 SHA、措辞微调）单独发起一轮评审。
- 触发任一条件（已满 2 轮、仅余形式项/轻微打磨、作者要求真人评审或显露疲惫）：立即停止自动评审。作者要求真人或硬闸门命中时产出「5 分钟维护者交接速览」与可选 Polish 方案。纯形式项则归档结果并等待作者活动，无需维护者确认。
- **交互式 Polish Mode**：当维护者显式指令接管收口时，在隔离 worktree 检出 PR 分支，追加最小干净 Polish 提交（保留作者提交历史、**禁止 force-push**），同步真实 PR 描述并复跑受影响测试，随后交棒给 [BeeCount PR](../beecount-pr/SKILL.md) 执行 Squash Merge 与致谢。
