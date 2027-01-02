# Agent Instructions

## Localization

- When adding or changing source strings, update the corresponding Traditional Chinese entries (`app_zh_TW.arb`) in the same change.
- Add or change Korean (`app_ko.arb`) and Russian (`app_ru.arb`) translations only when the user explicitly asks.
- Default localization verification covers Simplified Chinese, Traditional Chinese, and English. Run Korean or Russian localization checks only when the user explicitly asks. This applies to automated tests, manual QA, and screenshots.
- These instructions apply to agent work. Follow the project's localization generator and fallback behavior for untranslated entries.

## Git Workflow

- Commit messages must follow the project's Conventional Commits format and use Chinese for the subject and body.
- Pull request titles and descriptions must use Chinese. PR titles must follow the same Conventional Commits format as commit messages.
- Merge pull requests using **Squash Merge** (`method: "squash"` / `gh pr merge --squash`) by default to keep a clean single-commit linear history on `main`, unless the user explicitly asks to preserve individual commits.

## Local Device Data

- Never run Flutter integration tests against the user's installed app package. Flutter uninstalls the application when integration tests finish, deleting its local data.
- Device integration tests must use a separate application ID or bundle ID, verified from the built artifact before installation. Otherwise use unit/widget tests and normal app runs.
- Preserve a private backup of the device database, preferences and attachments before any operation that can reinstall, clear or replace the app. Do not print credentials or commit backups.

## Local-First Architecture

BeeCount 是本地优先（Local-First）应用，UI 始终以本地 SQLite 与本地持久状态为第一事实源，远端变化通过同步引擎落本地后响应式驱动 UI。改动页面、Provider、云同步或数据库前，必须遵守 [Local-First 工程基准原则](docs/architecture/local-first-principles.md)：

- **禁止 Network-First 阻塞页面**：业务页面进入、切 Tab/账本或后台同步刷新时，不得用全屏 `CircularProgressIndicator` 等待网络返回；云端主导对象采用本地缓存优先 + 后台静默刷新（SWR），并在同步链路预热缓存。
- **写操作本地即时生效**：不得在本地保存路径或 SQLite `db.transaction()` 锁内发起网络请求（含 token refresh、能力探测、汇率拉取）；读取当前用户 ID 优先使用同步本地态（`cachedCurrentUser` / `currentUserId`）。
- **断网不丢状态、请求必有超时**：临时网络/5xx 故障不得清除本地持久化 session；所有 HTTP 请求必须设置明确超时。
- **零闪屏与防丢草稿**：高频本地 Provider 不滥用 `.autoDispose`，监听同步/刷新 tick 的 `AsyncValue.when` 默认加 `skipLoadingOnReload: true`，禁止在 `build()` 中反复新建 `Future`；高频 SQL 过滤与 JOIN 列需在 `_ensureQueryIndexes()` 补齐索引并避免 N+1 查询。

## App 目录与依赖

- 修改 App 代码前先读 [目录与依赖约束](docs/architecture/app-structure.md)。新文件和旧文件中的新增逻辑均须遵守。兼容路径仅供原有调用，禁止扩大豁免。
- 改旧功能时按用户操作和文件路径查 [P1 迁移清单](docs/architecture/p1-migrations.md)。涉及该操作的业务逻辑时随需求迁移并更新条目，保留原有保护。仅改文案、样式或发现同文件有其他待办时不扩大范围。
- 页面绑定公开操作，Provider 不引用页面。业务规则与用例按[模块命名与职责契约](lib/modules/README.md)归入 `lib/modules/`，有真实调用再建模块。数据库读写遵循[仓储契约](lib/data/repositories/README.md)，复用现有公开接口。需要同步的写入与待推登记共同提交。页面不得新增事务或直接写表。
- 网络、文件和平台接入按[服务契约](lib/services/README.md)放在 `lib/services/<能力>/`，由调用方传入参数或窄接口。[旧工具目录](lib/utils/README.md)不新增文件或依赖它的调用者。需要复用时先查已有公开入口，按职责迁移所需符号，禁止复制实现。
- [重构默认保持业务行为与同步协议](docs/architecture/app-structure.md#重构与行为变更)。按原入口对照基线，发现疑似缺陷先核实产品约定。改变冲突策略、推送字段或其他业务预期须单独说明依据并确认，禁止用重构后的实现反推测试预期。
- 迁移已有写入先验证原行为和失败回滚，再切换入口。禁止为通过检查移除旧事务或快照保护。
- 提交 App 代码前按 [本地检查](docs/architecture/app-structure.md#本地检查) 准备依赖，运行 `dart tool/architecture/check.dart origin/main`。修复新增违规，说明需要人工复核的提示。
- 改动财务计算、交易写入、同步或数据库升级时，按[财务回归说明](tool/financial/README.md)运行 `python3 tool/financial/check.py`。先用固定预期或失败注入复现问题，再验证修复后交易、余额和待推记录。变更历史预期须说明业务依据。

## 账本与记账契约

- 新用户完成引导时，按所选币种创建并选中默认账本，持久化数据库返回的实际 ID。跳过分类不影响建账，失败必须回滚。老用户恢复尊重原配置，不额外建账，不自动改挂历史交易。
- 主动删除本地账本至少保留一本。“仅删除本地账本”和“删除账本”在确认前、确认后及级联删除事务内都要校验。仅删除本地时不得向云端发送或登记删除。Cloud 拒绝删除最后一个自有账本时，不得继续删除本地数据。共享成员退出、被移除和远端变更正常生效。
- 旧库、恢复或同步可能留下零账本或无效选中 ID。记账入口与保存时都要核验真实账本，不能把默认 ID、加载中的状态或过期缓存当作账本存在的依据。无账本提示先创建，选中失效提示重新选择。保留录入内容，记录脱敏原因，禁止静默换账本或写入孤立交易。
- 修改上述路径须回归 `test/widgets/v4_welcome_page_test.dart`、`test/widgets/v4_ledgers_page_test.dart`、`test/widgets/v4_recording_flow_test.dart`、`test/widgets/v4_transfer_inline_test.dart` 及相应仓库测试。按上方语言范围筛选用例，并验证拦截后账单、附件和同步队列没有被误删。

## App UI 契约

- 修改页面、弹层和业务组件前先读 [UI 改动完成标准](docs/contributing/ui-quality.md) 和 [控件替代表](tool/design/contracts/app-ui.json)。业务层复用 `beecount_ui` 与 `beecount_business_ui`，禁止直接新建或改写原生 Material / Cupertino 控件，也不能自行仿制同用途控件。缺少能力时先在公共组件中补齐并测试。
- 更多、排序和筛选入口使用有语义标签的 Bee 控件，菜单、弹层、表单、按钮和加载反馈使用统一组件及主题令牌。验收窄屏、大字、暗色、取消和返回。静态检查不能替代整页验收。
- 提交前执行 `python3 tool/design/check_contracts.py`、`python3 tool/v4/verify_component_coverage.py` 和 `dart tool/design/check_app_ui.dart`。用 `--audit` 定位存量，迁移后用 `--prune` 删除失效记录。不得扩大存量清单或将业务代码移入排除目录。

## Delivery Workflow

处理 BeeCount 项目开发任务时，先读取 [开发流程](.agents/skills/beecount-delivery/SKILL.md) 并按任务授权分流。用户指定单独阶段时从对应 Skill 开始，实质 UI 改动先出 HTML。
社区维护任务按对象选用 [社区 Issue 分流](.agents/skills/beecount-issue-triage/SKILL.md) 或 [外部 PR 审查与收口](.agents/skills/beecount-external-pr/SKILL.md)。
