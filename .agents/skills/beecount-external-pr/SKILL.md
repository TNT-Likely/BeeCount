---
name: beecount-external-pr
description: 审查与收口 BeeCount 家族三仓（App/Cloud/Web）外部贡献者 PR——先执行合理性准入闸门，再分级快检、事实核验深审、2 轮熔断与维护者一键 Polish 落地。
---

# BeeCount 外部 PR 审查与收口

默认执行 Issue Skill 的 [自动收口策略](../beecount-issue-triage/references/auto-decision-policy.md)。外部 PR 先自动判断是否值得收，再按推荐范围继续合规检查和深审。`Needs you` 只保留给安全、不可逆数据风险、证据冲突或明确真人接管。

适用仓库：`app`（`TNT-Likely/BeeCount`）、`cloud`（`TNT-Likely/BeeCount-Cloud`）、`web`（`TNT-Likely/BeeCount-Website`）的**外部贡献者 PR**。维护者自家 PR 与最终 Squash Merge 走 [BeeCount PR](../beecount-pr/SKILL.md)。

> 所有公开动作必须经 `verify_draft.py` 校验并通过 `publish.py` 发布，**严禁**依赖线程 stdout 裸输出。

## Pre-flight：确定性预检与上下文

```sh
python3 scripts/triage/precheck.py --repo <r> --type pr --number <N> --event <opened|pushed|comment> --debounce-seconds 240 --json
python3 scripts/triage/collect_context.py --repo <r> --type pr --number <N> --output <context_path>
```

- `precheck.py` 退出码约定：`10`（`skip`，自家 PR / 私有接手名单 / 维护者或机器人评论）直接结束；`11`（`defer`，未满 4 分钟防抖窗口）暂缓待作者改完再查；`0` 继续处理。
- 若 `precheck.py` 返回 `action: "escalate_human"`（已达 2 轮实质 AI 评审，或作者明确要求维护者人工介入）：**立即跳过自动评审，直达 Stage 3**。
- 若复核期间 PR 已被维护者合并：不发任何公开评论，仅按文件 blob 核对落库内容与预期一致并留档。

### Orca 自动复查

- 三仓事件入口给上面的预检命令加 `--queue-pr`。PR 返回 `queued`（退出码 11）即已持久化。Issue 仍即时处理。重复推送或评论会更新同一条任务，并让旧的领取凭据失效。普通只读预检不写队列。
- 只配置一条三仓共用的定时自动化，每两分钟用 `python3 scripts/triage/pr_recheck.py ready` 做本地预检。只有返回 0 才唤醒模型，使用新会话和 `--results-to none`。每次先运行 `python3 scripts/triage/pr_recheck.py claim`，只审返回的这一条。最多两条并行，领取超过一小时可重新领取。
- 领取时重新读取 GitHub 并执行上述预检。`idle`、`skip`、`defer` 直接结束，脚本已处理延期或跳过。`escalate_human` 转 Stage 3。`proceed` 先收集上下文，核准 `head_sha` 再执行 Stage 0–2。
- 领取后每次调用 `publish.py --apply` 的对应子命令都必须附加 `--claim <claim> --ref <完整 head_sha>`，不得向外透露领取凭据。发布前会再次校验提交和资格。人工指定的补审范围优先，`mode=review-only` 只为核实的实质问题发正式 Review，禁止模板催促、标签、关闭或合并。`mode=internal` 仅本地留档。无问题时静默留档，不发通过评论。
- 在机器人私有目录 `reviews/<repo>-pr-<N>/` 留下针对本次提交的依据和结论。处理完运行 `python3 scripts/triage/pr_recheck.py finish --claim <claim> --outcome <结果>`。可选 `clean`、`reviewed`、`findings`（仅内部发现）、`needs-info`、`closed`、`handoff`。遇到网络异常、验证未完成或提交变化用 `retry`。旧凭据已失效则停止，保留新任务。
- `python3 scripts/triage/pr_recheck.py status` 查看待审及处理结果。补审只针对明确选定的编号，命令为 `python3 scripts/triage/pr_recheck.py backfill --repo <r> --mode <internal|review-only> <N> ...`。重复补录不会覆盖现有任务。

## Stage 0：合理性与准入审查（永远先于模板 Lint！）

详规与模板见 [合理性准入闸门](references/rationality-gate.md)。先判断“值不值得收”，再谈模板规范：

1. **Verdict A（明确拒绝 → 自动关闭）**：`main` 已有等价功能（须源码实证并附入口）、100% 命中 [设计守门与先例](../beecount-issue-triage/references/design-guards.md) 中已公开 `wontfix` 决策且无新论据、或明显重复/垃圾 PR → `verify_draft.py` 校验后执行 `publish.py close --type pr --reason wontfix|duplicate --body-file <draft> --apply`。
2. **Verdict B（硬闸门 → 暂停并只问一次）**：命中现行安全漏洞、凭据泄露、不可逆数据风险、无法安全回滚的破坏性迁移、证据冲突，或维护者 / 作者明确要求真人接管 → **停止自动深审**，发布最小必要说明并创建一张决策卡。
3. **Verdict C（自动放行 → 进入 Stage 1）**：修复已确认 Bug、实现已确认或自动规划的 `S1/S2/S3/S4` Issue，或清晰的文档/翻译/构建/小修。`S3/S4` 仍按三端契约、兼容边界和推荐范围审查，不再因为复杂度标签单独暂停。

## Stage 1：外部贡献者分级合规快检（`pr_lint.py`）

```sh
python3 scripts/triage/pr_lint.py --repo <r> --number <N> --json   # 需直接生成中文缺项草稿可加 --markdown
```

按 [评审与收口规范](references/review-and-polish.md) 的 Tier S / A / B 分级标准核对，**严禁**拿内部重型 Agent 验收清单苛责外部人类作者。

- 若该 PR 已有维护者正式 Review，不再挂或更新机器人缺项清单（保持一线声音），直接进 Stage 2。
- 存在合理缺项：校验后 `publish.py comment --marker "<!-- beecount-pr-lint-bot -->" --apply`（原地幂等更新，末行 `🤖 自动分析，未人工复核`）。注：GitHub Actions `pr-lint.yml` 在 Stage 0 完成前仅输出 Check 红绿灯与 Job Summary、不抢先发评论；一旦 Stage 1 发出该标记评论，作者后续编辑 PR 标题/正文时 `pr-lint.yml` 会秒级原地刷新并在通过后自动清评摘标。
- 作者写明了合理豁免（如纯新增页面无“旧界面”截图、单平台作者无法跑另一端模拟器）：尊重豁免并直接进入 Stage 2，将豁免前提记作深审待核项。
- 合规通过：`publish.py comment --marker "<!-- beecount-pr-lint-bot -->" --delete-marker --apply` 清理旧清单（不发“合规通过”空评），无缝进入 Stage 2。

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
