<!-- 欢迎贡献！提 PR 前请留意 / Welcome! A quick note before opening your PR:
- 新功能或较大交互/架构改动（S3/S4）请先开 Issue 对齐方案再提 PR / For new features or large UX/architecture changes (S3/S4), please open an Issue to align first.
- 外部贡献者按改动分级自测：纯文档/翻译（Tier S）可跳过自测勾选与截图；纯逻辑改动（Tier A）无需界面截图；环境受限时保持 `[ ]` 并写明原因即可，切勿勾选 `[x]` 同时写“未执行” / Tiered self-testing: docs/i18n-only (Tier S) may skip test checkboxes & screenshots; logic-only (Tier A) needs no UI screenshots; if an environment is unavailable, leave `[ ]` unchecked with a reason—never check `[x]` while writing "not run". -->
<!-- 创建与更新 PR 请遵守 .agents/skills/beecount-pr（质量规范见 .agents/skills/beecount-pr/references/pr-quality.md） / Please follow .agents/skills/beecount-pr when creating or updating a PR (see .agents/skills/beecount-pr/references/pr-quality.md) -->

## 变更说明 / What & Why

<!-- 这个 PR 做了什么、为什么这么做（建议从用户可见结果写起；多问题按场景列明触发条件、旧行为、原因与修复）/ What does this PR do, and why (start with user-visible impact; for multi-issue PRs list trigger, old behavior, cause, and fix per scenario) -->

## 关联 Issue / Related Issue

<!-- 完整解决默认分支问题用 Closes #123；部分覆盖或前置依赖请用普通引用并说明范围；没有可删除本节 / Use Closes #123 when fully resolved on base; use plain links with scope notes for partial/dependent work; remove this section if none -->

## 自测情况 / Self-tested

<!-- 按实际完成情况如实勾选；不适用（如纯文档/维护改动）或未执行的项请明确标注“不适用”或“未执行”及原因 / Check truthfully; explicitly mark "N/A" or "not run" with reason for inapplicable (e.g. docs/maintenance) or unexecuted items -->

- **实测基线与候选提交 / Baseline & Candidate**：<!-- 填写实测基线 SHA 或版本号，以及候选提交 SHA 或版本号（不适用请注明原因）/ Fill in tested baseline SHA/version and candidate SHA/version (or mark "N/A" with reason) -->
- [ ] `flutter analyze` 无新增告警（不适用 / 未执行：） / no new warnings (N/A / not run: )
- [ ] `flutter test` 通过（不适用 / 未执行：） / tests pass (N/A / not run: )
- 验证类型（按实际完成情况如实勾选；不适用或未执行的明确标注）/ Verification type (check truthfully as completed; mark N/A or not run):
  - [ ] 真机 / Real device（设备与系统版本 / device & OS: ）
  - [ ] iOS 模拟器 / iOS Simulator（设备与系统版本 / device & OS: ）
  - [ ] Android 模拟器 / Android Emulator（设备与系统版本 / device & OS: ）
  - [ ] Flutter 控件测试 / Flutter widget test（覆盖范围 / scope: ）
  - [ ] 不适用或未执行（说明原因）/ N/A or not run (reason: )
- [ ] UI 或可见行为变更：已附同条件前后对照截图（同一入口、同一数据、同一触发条件，并排展示；动态/闪屏类优先附短录屏、GIF 或成对关键时点截图），并标注合成数据与设备环境（不适用：） / UI or visible behavior changes: side-by-side before/after screenshots under identical conditions (same entry, data, and trigger; prefer short video/GIF or paired key-moment shots for flicker/motion) with synthetic data & device env labeled (N/A: )
- [ ] 涉及文案变更：已更新 `lib/l10n/*.arb` 并用 Flutter 3.27.3 运行 `flutter gen-l10n`（不适用：） / for copy changes: arb files updated and `flutter gen-l10n` run with Flutter 3.27.3 (N/A: )

## 贡献者许可条款 / Contributor License Terms

- [ ] 我已阅读并同意贡献者许可条款 / I have read and agree to the [Contributor License Terms](../CONTRIBUTING.md#贡献者许可条款contributor-license-terms)
