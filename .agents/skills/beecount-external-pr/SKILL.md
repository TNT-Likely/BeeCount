---
name: beecount-external-pr
description: 审查与收口 BeeCount 家族三仓（App/Cloud/Web）外部贡献者 PR——先执行合理性准入闸门，再分级快检、事实核验深审、2 轮熔断与维护者一键 Polish 落地。
---

# BeeCount 外部 PR 审查与收口

默认执行 Issue Skill 的 [自动收口策略](../beecount-issue-triage/references/auto-decision-policy.md)。外部 PR 的当前提交通过 GitHub PR Lint 后才开始自动评审。先判断是否值得收，再核对证据和代码。`Needs you` 只保留给安全、不可逆数据风险、证据冲突或明确真人接管。

适用仓库：`app`（`TNT-Likely/BeeCount`）、`cloud`（`TNT-Likely/BeeCount-Cloud`）、`web`（`TNT-Likely/BeeCount-Website`）的**外部贡献者 PR**。维护者自家 PR 与最终 Squash Merge 走 [BeeCount PR](../beecount-pr/SKILL.md)。

> 所有公开动作必须经 `verify_draft.py` 校验并通过 `publish.py` 发布，**严禁**依赖线程 stdout 裸输出。

## Pre-flight：确定性预检与上下文

```sh
python3 scripts/triage/precheck.py --repo <r> --type pr --number <N> --event <opened|pushed|comment> --json
python3 scripts/triage/collect_context.py --repo <r> --type pr --number <N> --output <context_path>
```

- 先执行预检。退出码 10 跳过自家 PR、私有接手名单和维护者或机器人评论。退出码 11 等待当前 PR Lint 通过。仅在退出码 0 且 `action=proceed` 时收集上下文。
- 若 `precheck.py` 返回 `action: "escalate_human"`（已达 2 轮实质 AI 评审，或作者明确要求维护者人工介入）：**立即跳过自动评审，直达 Stage 3**。
- 若复核期间 PR 已被维护者合并：不发任何公开评论，仅按文件 blob 核对落库内容与预期一致并留档。

### Orca 自动评审

- 三仓共用一条每分钟执行的自动化。预检命令为 `python3 scripts/triage/pr_recheck.py ready --sync`，确保 PATH 能找到已登录的 gh。首次成功读取各仓只记录现有外部 PR 基线，历史 PR 仅按明确范围补录。后续发现新建、重开、草稿转正或新提交时自动入队，无需另开 PR 创建和推送会话。Issue 继续即时分流。PR 评论入口使用 `precheck.py --queue-pr` 持久化，返回 `queued` 后结束。
- 脚本按仓库、PR 和当前提交核对 GitHub 的 `pull_request_target` 工作流 `.github/workflows/pr-lint.yml`。最新运行和其中的 `lint` 作业都必须成功。其他工作流不影响准入。缺失、未完成、取消、跳过、失败或查询异常均留队复查，作者只改标题或正文也能在通过后自动继续。没有固定等待时间。
- 预检返回 0 才启动新会话，使用 `--results-to none`。第一步执行 `python3 scripts/triage/pr_recheck.py claim`，只处理这一条，最多两条并行，超时一小时可回收。新活动会使旧凭据失效。不要用手动运行来测试定时预检。
- 领取时重新读取 GitHub。`idle`、`skip`、`defer` 直接结束，`escalate_human` 转 Stage 3。`proceed` 且 `pr_lint=success` 时收集上下文，核准 `head_sha` 再执行 Stage 0–2。
- 领取后每次调用 `publish.py --apply` 的对应子命令都必须附加 `--claim <claim> --ref <完整 head_sha>`，不得向外透露领取凭据。发布前会再次校验提交、最新 PR Lint 和评审资格。人工指定的补审范围优先，`mode=review-only` 只为核实的实质问题发正式 Review，禁止模板催促、标签、关闭或合并。`mode=internal` 仅本地留档。无问题时静默留档，不发通过评论。
- 在机器人私有目录 `reviews/<repo>-pr-<N>/` 留下针对本次提交的依据和结论。处理完运行 `python3 scripts/triage/pr_recheck.py finish --claim <claim> --outcome <结果>`。可选 `clean`、`reviewed`、`findings`（仅内部发现）、`needs-info`、`closed`、`handoff`。遇到网络异常、验证未完成或提交变化用 `retry`。旧凭据已失效则停止，保留新任务。
- `python3 scripts/triage/pr_recheck.py status` 查看待审及处理结果。补审只针对明确选定的编号，命令为 `python3 scripts/triage/pr_recheck.py backfill --repo <r> --mode <internal|review-only> <N> ...`。重复补录不会覆盖现有任务。

## Stage 0：通过 PR Lint 后判断合理性

详规与模板见 [合理性准入闸门](references/rationality-gate.md)。先核对现有实现和需求范围。

1. **Verdict A（明确拒绝 → 自动关闭）**：`main` 已有等价功能（须源码实证并附入口）、100% 命中 [设计守门与先例](../beecount-issue-triage/references/design-guards.md) 中已公开 `wontfix` 决策且无新论据、或明显重复/垃圾 PR → `verify_draft.py` 校验后执行 `publish.py close --type pr --reason wontfix|duplicate --body-file <draft> --apply`。
2. **Verdict B（硬闸门 → 暂停并只问一次）**：命中现行安全漏洞、凭据泄露、不可逆数据风险、无法安全回滚的破坏性迁移、证据冲突，或维护者 / 作者明确要求真人接管 → **停止自动深审**，发布最小必要说明并创建一张决策卡。
3. **Verdict C（自动放行 → 进入 Stage 1）**：修复已确认 Bug、实现已确认或自动规划的 `S1/S2/S3/S4` Issue，或清晰的文档/翻译/构建/小修。`S3/S4` 仍按三端契约、兼容边界和推荐范围审查，不再因为复杂度标签单独暂停。

## Stage 1：按风险核对证据

GitHub PR Lint 已确认基础规范。按照 [评审与收口规范](references/review-and-polish.md) 的 Tier S / A / B 核实变更范围和自测证据。App 的本地 `pr_lint.py` 可辅助核对，Cloud 和 Web 以各自仓库的工作流为准。提示项和合理豁免不阻塞深审，不重复催模板、打标签或发通过评论。若最新检查状态发生变化，停止本轮并交回队列。

## Stage 2：分级深审、事实核验与自动发布

对照 [设计守门与先例](../beecount-issue-triage/references/design-guards.md)、[Local-First 原则](../../../docs/architecture/local-first-principles.md) 与 [评审与收口规范](references/review-and-polish.md) 中的专项代码审查清单：

1. **轻量验证优先**：在隔离 worktree 执行静态检查与定向测试（App：`flutter analyze` + 定向 `flutter test`；Cloud：基线对比 `pytest`；Web：`pnpm build`）；仅当涉及原生平台通道、真实渲染或布局回归时，才启用独立隔离模拟器复核（严禁触碰用户本机已装 App 数据）。堆叠 PR 必须用 `git merge-base` 核实真实父子链与合并顺序。
2. **事实核验门禁（发前必过）**：每条评论须对应实测证据，不把未证实猜测写进评审，不要求作者顺手改造无关共享组件。发布前必跑：
   ```sh
   python3 scripts/triage/verify_draft.py --draft <draft_path> --mode pr_review --repo <r> --ref <head_sha> --json
   ```
3. **自主发布评审**（纯中文 + 末行 `🤖 AI 辅助评审`）：
   ```sh
   python3 scripts/triage/publish.py review --repo <r> --number <N> --event <request-changes|comment> --body-file <draft_path> --ref <head_sha> --delete-lint-markers --apply
   ```
   - `request-changes` **仅限**代码缺陷、逻辑回归、安全风险、Local-First 违例或关键验证缺失等实质阻塞；
   - 仅有非阻塞改进建议用 `comment`；
   - 无阻塞且无需告知作者时静默留档，准备进入合并交接。

## Stage 3：2 轮熔断与维护者一键收口（`Polish & Land`）

- **硬熔断红线**：同一 PR 最多 **2 轮实质 AI 评审**；**绝不为纯形式项**（同步 PR 描述文字、更新候选 SHA、措辞微调）单独发起一轮评审。
- 触发任一条件（已满 2 轮、仅余形式项/轻微打磨、作者要求真人评审或显露疲惫）：立即停止自动评审。作者要求真人或硬闸门命中时产出「5 分钟维护者交接速览」与可选 Polish 方案。纯形式项则归档结果并等待作者活动，不创建 `Needs you`。
- **交互式 Polish Mode**：当维护者显式指令接管收口时，在隔离 worktree 检出 PR 分支，追加最小干净 Polish 提交（保留作者提交历史、**禁止 force-push**），同步真实 PR 描述并复跑受影响测试，随后交棒给 [BeeCount PR](../beecount-pr/SKILL.md) 执行 Squash Merge 与致谢。
