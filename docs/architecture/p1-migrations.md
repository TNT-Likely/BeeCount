# P1 业务操作迁移清单

**改到哪条业务操作，就迁哪条。** 先搜功能名、文件名或方法名。同一文件可以承载几条独立操作。只改文案、样式或无关缺陷时沿用[目录约定](app-structure.md)，无需顺带重写。新操作直接走规范入口。

## 使用与维护

1. **开工前**找到对应编号，检查页面、后台和其他调用者。漏项追加新编号，已有编号保持稳定。一个条目只完成一部分时拆出剩余操作，保留原编号和关联。
2. **先留对照**。按[原入口固定行为](app-structure.md#重构与行为变更)，至少核对成功、取消、失败、重试及作用域变化。涉及同步时对照待推身份、顺序、实际请求及双方分别胜出的结果。疑似缺陷单列，确认后再改预期。
3. **迁移后再勾选**。页面或平台入口只负责交互、授权与调用。业务规则使用公开操作。本地提交、必要的待推登记或一致性读取遵循[仓储契约](../../lib/data/repositories/README.md)。保留原子性、离线能力、注入替身和刷新时机。只修复仓储时，页面仍有待迁移逻辑的条目不勾选。
4. **同一 PR 更新清单**。附新入口、回归测试、PR 链接和残留调用者。按[本地检查](app-structure.md#本地检查)和[财务回归](../../tool/financial/README.md)验收，补能发现旧路径回归的反例。勾选表示代码已切换且有回归保护，合并与设备验收状态另列。

## 已迁移

- [x] P1-01 **搜索页批量改备注、清空备注**　[#873](https://github.com/TNT-Likely/BeeCount/pull/873) 从[搜索页](../../lib/pages/transaction/search_page.dart)经 [Provider](../../lib/providers/recording/change_notes_provider.dart) 接入 [ChangeNotes](../../lib/modules/recording/application/change_notes.dart)，复用 [TransactionRepository](../../lib/data/repositories/transaction_repository.dart)。[仓储测试](../../test/data/repositories/local/transaction_notes_test.dart)验证分块、整批回滚与独立待推，[同步测试](../../test/cloud/sync/sync_outbox_test.dart)验证整笔 LWW，R11 拦截旧调用。分类、标签仍使用下方的 `_edit`，旧备注转发仅兼容基准分支测试。

## 待迁移 · 页面持有事务或读取快照

从 [P1 首次迁移](https://github.com/TNT-Likely/BeeCount/commit/e9535b2b049280880490b4464938222407b6a800) 盘点到 14 个页面文件中的 16 处显式事务，含 14 处写入保护和 2 处只读快照。标签命令跨两个本地事务。多条操作共享保护时，等最后一条迁走再删除旧保护。

### 交易与账户

- [ ] P1-02 **搜索页批量改分类**　[changeCategory → _edit](../../lib/pages/transaction/search/bindings/transaction_batch.dart)。拒绝转账、收支类型不符、越账本或失效分类。共享分类按同步身份写入，第二笔失败整批回滚。[现有用例](../../test/presentation/v4/transaction_batch_binding_test.dart)
- [ ] P1-03 **搜索页批量改标签**　[applyTags、replaceTags → _edit](../../lib/pages/transaction/search/bindings/transaction_batch.dart)。保留追加、移除、替换、清空的差异。预览变化时整批拒绝，验证共享标签引用、关联与待推共同回滚。
- [ ] P1-04 **编辑收支与转账**　[_editExisting](../../lib/pages/transaction/recording/bindings/recording_save.dart)。编辑时交易被移走要拒绝。复核转出与转入、共享引用、标签、附件关联和编辑人。完整编辑与局部字段写入分别对照原请求。[记账契约](recording-flow.md)
- [ ] P1-05 **编辑账户并平账**　[_save](../../lib/pages/account/edit/bindings/account_edit_actions.dart)。资料已改、平账失败时数据库一起回滚。账单日偏好单独核对补偿和中断恢复。[余额测试](../../test/repositories/account_balance_adjustment_test.dart)

### 账本与分类

- [ ] P1-06 **新用户初始化**　[_finishWelcome](../../lib/pages/auth/welcome/bindings/welcome_actions.dart)。按选定币种建账，跳过分类仍选中真实 ID。分类失败整批回滚，恢复老配置不得额外建账。[引导测试](../../test/widgets/v4_welcome_page_test.dart)
- [ ] P1-07 **新建账本**　[_showCreateLedgerDialog](../../lib/pages/main/ledgers/bindings/ledger_actions.dart)。创建与月起始日更新共同成功。失败不切换账本，成功后只唤醒对应账本的同步。
- [ ] P1-08 **创建、编辑和移动分类**　[分类编辑器](../../lib/pages/category/editor/bindings/category_edit_actions.dart)。提交时复核原分类、父级和移动选择，移动后保存失败要回滚。另验自定义图标文件处理。
- [ ] P1-09 **生成默认分类**　[_generateDefaultCategories](../../lib/pages/category/manage/bindings/category_management_actions.dart)。新增和跳过清单与确认一致，子类失败不留下半套分类。
- [ ] P1-10 **迁移分类引用**　[performCategoryMigration](../../lib/pages/category/migration/bindings/category_migration_actions.dart)。重新读取源、目标及引用分布，确认期间引用变化时拒绝旧预览。

### 标签与聊天

- [ ] P1-11 **清理、生成和导入标签**　[_atomic](../../lib/pages/tag/manage/bindings/tag_library_data.dart)。迁移 `clearUnused`、`generate`、`importYaml` 时分别记录进度。覆盖前重新排除交易和周期规则引用，导入失败撤销删除。[标签库测试](../../test/presentation/v4/tag_library_data_test.dart)
- [ ] P1-12 **删除或合并标签**　[confirmTagAction](../../lib/pages/tag/manage/bindings/tag_session.dart) 和 [applyTagImpact](../../lib/data/tag_workflow.dart)。本地预处理与任务一起落盘，远端请求在锁外，回执应用和任务清理一起提交。验证断点重试及仍被引用时的拒绝路径。
- [ ] P1-13 **处理标签冲突**　[_review](../../lib/pages/tag/manage/bindings/tag_library_actions.dart)。复核交易归属和标签集合，预览过期时不写。专测写入成功、任务清理前中断后的再次处理。
- [ ] P1-14 **撤销聊天记账**　[聊天操作](../../lib/pages/ai/chat/bindings/ai_chat_controls.dart) 与 [undoTransaction](../../lib/services/ai/ai_chat_service.dart)。核对会话、账本、同步身份和已撤销状态，删除与消息标记共同提交，重复点击不会误删。

### 一致性读取

- [ ] P1-15 **年度报告快照**　[首页邀请](../../lib/pages/main/home/widgets/annual_invitation.dart)、[报告页](../../lib/pages/report/annual/annual_story_page.dart)、[年度数据](../../lib/pages/report/annual/bindings/annual_story_data.dart)。将账本设置、期间和汇总移入只读查询，并发编辑时仍读到同一时点。[年度测试](../../test/pages/report/annual_story_test.dart)
- [ ] P1-16 **对话查询凭据快照**　[凭据明细](../../lib/pages/ai/chat/widgets/ledger_evidence_sheet.dart) 和[账单卡片](../../lib/pages/ai/chat/widgets/bill_card_widget.dart)。筛选、排序、总额、分页及展示值使用一致快照，切换账本后不得拼接旧结果。[查询测试](../../test/pages/ai/ledger_evidence_sheet_test.dart)

## 待迁移 · 其他业务入口

以下入口把多步业务判断或存储细节留在页面、Provider 或平台适配中。按本次改动涉及的操作取一项，先查已有实现和调用方，避免重复维护一套写法。

### 交易、账户与分类

- [ ] P1-17 **手动新增收支或转账**　[记账保存](../../lib/pages/transaction/recording/bindings/recording_save.dart)、[账本检查](../../lib/pages/transaction/recording/bindings/recording_ledger.dart)、[作者回填](../../lib/services/data/tx_author_service.dart)。保存时再验账本、权限和共享身份。后续标签或附件失败沿用已创建 ID，保留草稿且不重复入账。
- [ ] P1-18 **删除单笔交易**　[首页](../../lib/pages/main/home/bindings/transaction_list.dart)、[分类详情](../../lib/pages/transaction/category_detail_page.dart)、[标签详情](../../lib/pages/tag/tag_detail_page.dart)、[搜索页](../../lib/pages/transaction/search_page.dart)。复核来源账本，核对取消、删除、附件清理、待推与预算统计刷新。
- [ ] P1-19 **搜索页批量删除**　[_deleteTransactions](../../lib/pages/transaction/search_page.dart)。保留全选范围预检，先复现逐笔删除中途失败的实际结果。是否改为整批回滚须单独确认。
- [ ] P1-20 **跨账本移动**　[移动入口](../../lib/pages/transaction/transaction_move.dart)、[云端移动](../../lib/cloud/sync/sync_engine_transaction_moves.dart)。按原能力和权限选择本地或云端路径，核对双账本余额、附件、待推与中断恢复。[移动测试](../../test/repositories/transaction_ledger_move_test.dart)
- [ ] P1-21 **补传和删除附件**　[记账面板](../../lib/pages/transaction/recording/bindings/amount_editor_sheet.dart)、[附件查看器](../../lib/pages/attachment/widgets/attachment_viewer.dart)、[附件服务](../../lib/services/attachment_service.dart)。区分文件、数据库关联和同步重试。部分失败后不重复引用、不误删共享文件。
- [ ] P1-22 **创建账户和信用卡**　[账户保存](../../lib/pages/account/edit/bindings/account_edit_actions.dart)。移出页面对追踪器的直接操作。分别验证创建记录尚未推送、已冻结、已推送时账单日规则的补登。[同步测试](../../test/cloud/sync/credit_card_billing_day_rule_sync_test.dart)
- [ ] P1-23 **详情页校准余额与处理旧估值提示**　[账户详情](../../lib/pages/account/detail/bindings/account_detail_actions.dart)。复用原有平账事务，核对默认可写账本、生成调整交易与否、余额及重复确认。
- [ ] P1-24 **账户隐藏、恢复、删除和排序**　[详情页](../../lib/pages/account/detail/bindings/account_detail_actions.dart)、[编辑页](../../lib/pages/account/edit/bindings/account_edit_actions.dart)、[总览](../../lib/pages/account/overview/bindings/account_overview.dart)、[排序](../../lib/pages/account/accounts_page.dart)。分别核对历史交易、可选列表、统计范围及排序失败后的界面恢复。
- [ ] P1-25 **分类排序、删除与覆盖导入**　[分类库装配](../../lib/pages/category/category_library_actions.dart)、[分类管理](../../lib/pages/category/manage/bindings/category_management_actions.dart)、[分类库](../../lib/services/data/category_library.dart)、[分类包](../../lib/services/category_package_service.dart)。核对同级顺序、父子引用、已有预算、替换预览与中途失败。[分类库测试](../../test/services/category_library_test.dart)
- [ ] P1-26 **标签编辑、置顶和排序**　[编辑](../../lib/pages/tag/editor/bindings/tag_editor.dart)、[置顶](../../lib/pages/tag/manage/bindings/tag_library_actions.dart)、[排序](../../lib/pages/tag/tag_manage_page.dart)。区分标签本身与用户偏好，换账号、离线和冲突后不串用顺序。

### 账本、预算与周期

- [ ] P1-27 **修改账本和本位币**　[_handleEditLedger](../../lib/pages/main/ledgers/bindings/ledger_actions.dart)。名称、账期变更和本位币重算分别验收。拉取汇率在锁外，重算沿用仓储原子提交和逐笔待推。[多币种测试](../../test/repositories/multi_currency_repository_test.dart)
- [ ] P1-28 **清空和删除账本**　[账本管理](../../lib/pages/main/ledgers/bindings/ledger_actions.dart)、[账本仓储](../../lib/data/repositories/local/local_ledger_repository.dart)。区分清空、只删本地、同时删云端。主动删除前后和事务内复核最后一本，远端拒绝时保留本地，仅删本地不得登记云端删除。
- [ ] P1-29 **邀请、加入、移除、转让和退出共享账本**　[邀请与移除](../../lib/pages/cloud/shared/bindings/cloud_shared_actions.dart)、[加入](../../lib/pages/cloud/shared/bindings/cloud_shared_join_shared_ledger.dart)、[成员页](../../lib/pages/cloud/shared/bindings/cloud_shared_member_list.dart)。复核角色和目标账本，区分主动删账与失去权限，处理零账本和失效选中项。
- [ ] P1-30 **创建、编辑和删除预算**　[预算编辑](../../lib/pages/budget/editor/bindings/budget_editor_actions.dart)。仓储已保护总预算增改删、分类预算新建和恢复的[失败回滚与重试](../../test/repositories/repository_outbox_atomicity_test.dart)。后续迁移编辑入口，复核账本、分类、周期、金额和重复提交，核对预算用量与统计排除条件各自独立。
- [ ] P1-31 **汇率调整与外币补折算**　[手动汇率](../../lib/pages/currency/exchange_rates/bindings/exchange_rate_actions.dart)的增改删已与用户级待推[共同回滚](../../test/repositories/repository_outbox_atomicity_test.dart)。后续迁移调整入口，核对[自动刷新](../../lib/providers/currency_providers.dart)与[补折算](../../lib/pages/main/analytics/bindings/analytics_actions.dart)，验证手动覆盖优先级、缺汇率、重复重算以及网络失败时本地可用性。
- [ ] P1-32 **编辑、启停和删除本地周期规则**　[编辑器](../../lib/pages/transaction/recurring/bindings/recurring_editor_actions.dart)、[启停](../../lib/pages/transaction/recurring/bindings/recurring_bill_controls.dart)。复核生成边界、账户可用性和待推，防止编辑后补跑同一期。
- [ ] P1-33 **云端周期规则与本地交接**　[规则编辑](../../lib/pages/transaction/recurring/cloud_rule_editor.dart)、[接管入口](../../lib/pages/transaction/recurring/cloud_recurring_page.dart)、[交接实现](../../lib/cloud/recurring/recurring_handoff.dart)。先确认执行归属。覆盖冲突草稿、冻结、回执丢失与重试，不让两端重复生成。

### AI、自动化与平台

- [ ] P1-34 **识别后落账**　[persistBills](../../lib/services/ai/ai_bookkeeper.dart)、[建单服务](../../lib/services/billing/bill_creation_service.dart)。把识别、匹配与正式提交分开。验证多笔部分成功、汇率不可用、标签及附件失败，保持每笔原有提交边界。
- [ ] P1-35 **任务中心确认和自动入账**　[任务队列](../../lib/services/ai/task_center/ai_task_queue_service.dart)、[转手工编辑](../../lib/pages/ai/task_center/ai_task_editor_launcher.dart)。保留授权、确认与手工接管差异。验证重复点击、抢占、取消、部分成功、进程恢复及失效账本。
- [ ] P1-36 **对话工具记账**　[recordTransaction](../../lib/agent/tools/local_agent_tools.dart)、[消息回执](../../lib/services/ai/chat_receipt_store.dart)。保留权限控制、来源消息复核、逐笔失败隔离及交易和回执同库提交。重放同一请求不重复入账。[工具测试](../../test/agent/tools/local_agent_tools_test.dart)
- [ ] P1-37 **快捷指令与链接记账**　[_handleAddTransaction](../../lib/services/platform/app_link_service.dart)。平台侧保留解析和授权，核对目标账本、账户和标签匹配或新建、失败后的副作用与原账本恢复。

### 导入、恢复与同步

- [ ] P1-38 **账单导入**　[导入确认](../../lib/pages/data/import/bindings/import_confirm_controls.dart)、[导入服务](../../lib/services/data_import_service.dart)。核对币种方案、关联映射、分批提交、取消后的实际成功数和待推。导入与远端恢复分别验收。[性能约定](large-import-performance.md)
- [ ] P1-39 **配置与附件恢复**　[引导恢复](../../lib/pages/auth/welcome/bindings/welcome_actions.dart)、[配置迁移](../../lib/pages/settings/configuration/bindings/config_transfer_actions.dart)、[附件迁移](../../lib/pages/settings/attachments/bindings/attachment_transfer_actions.dart)。对照覆盖范围、原 ID 映射、重复导入、损坏归档和失败重试，保留原始数据。
- [ ] P1-40 **文件备份、恢复和冲突选择**　[云备份](../../lib/pages/cloud/backup/bindings/cloud_backup_controls.dart)、[账本操作](../../lib/pages/main/ledgers/bindings/ledger_actions.dart)、[文件同步](../../lib/cloud/transactions_sync_manager.dart)。区分上传、单本覆盖、批量恢复与删除远端备份。核对确认目标、弱网中断、原附件及离线待推。
- [ ] P1-41 **手动同步、补推与远端账本恢复**　[手动同步](../../lib/pages/cloud/shared/bindings/cloud_shared_beecount_cloud_sync.dart)、[账本恢复](../../lib/pages/main/ledgers/bindings/ledger_actions.dart)。保留先拉取再补推及重放次序。复核游标、失败重试、权限变化、重复投递与本地未推记录。

## 先核实 · 触及对应能力时检查

这些位置已经具备部分保护，或只读取数据。先核实真实调用者、写入所有者和既有测试。需要迁移时转入上方并保留编号。边界已合适时记录依据，避免仅为消除一次导入增加包装。

- [ ] P1-42 **共享资源选择与身份解析**　[交易编辑器](../../lib/pages/transaction/transaction_editor_page.dart)、[账户选择](../../lib/pages/shared/selectors/account_selector.dart)、[分类选择](../../lib/pages/shared/selectors/bindings/category_selector.dart)、[转账](../../lib/pages/transaction/recording/bindings/transfer_inline_accounts.dart)、[记账分类](../../lib/pages/transaction/recording/bindings/recording_category_section.dart)、[搜索](../../lib/pages/transaction/search/bindings/transaction_search.dart)。检查能否复用只读投影，保留同名个人资源隔离、失效镜像处理和提交时复核。
- [ ] P1-43 **首页、统计与预算投影**　[首页首屏](../../lib/pages/main/home/bindings/home_startup_gate.dart)、[统计](../../lib/providers/statistics_providers.dart)、[预算](../../lib/data/repositories/local/local_budget_repository.dart)。核对换账、账期边界、币种与排除口径，避免跨作用域复用缓存和逐笔查询。
- [ ] P1-44 **定期自动生成**　[周期服务](../../lib/services/data/recurring_transaction_service.dart)、[generateRecurringOccurrence](../../lib/data/repositories/local/local_repository.dart)。核实后台、前台及旧回退入口。交易与进度共同落盘，重复调度同一期不得重复记账。
- [ ] P1-45 **自动记账、图片和语音入口**　[自动记账](../../lib/services/automation/auto_billing_service.dart)、[图片](../../lib/utils/image_billing_helper.dart)、[语音](../../lib/utils/voice_billing_helper.dart)。从当前入口验证权限、去重、任务投递和中断恢复。已复用队列的入口沿用 P1-35。
- [ ] P1-46 **导出与归档**　[按条件导出](../../lib/pages/data/export/bindings/export_controls.dart)、[全量导出页](../../lib/pages/data/full_data_export_page.dart)、[全量导出](../../lib/services/export/full_data_export_service.dart)。核对本地快照、附件缺失和临时文件清理，文件及网络操作留在读事务外。
- [ ] P1-47 **孤立数据维护**　[维护页](../../lib/pages/maintenance/orphans/bindings/maintenance_orphans.dart)、[清理实现](../../lib/services/maintenance/orphan_cleaner.dart)。验证已恢复引用、部分失败、文件和待推清理范围。调试造数与生产修复分开。
- [ ] P1-48 **远端回放与待推确认**　[同步引擎](../../lib/cloud/sync/sync_engine.dart)、[回放](../../lib/cloud/sync/sync_engine_apply.dart)、[待推](../../lib/cloud/sync/sync_engine_outbox.dart)。核对协议、重试标识、共享身份及游标提交。保留远端应用专用路径，避免产生回传循环。
- [ ] P1-49 **切换助手与会话历史**　[助手设置](../../lib/pages/ai/assistant/bindings/assistant_settings_controls.dart)、[会话存储](../../lib/services/ai/chat_session_store.dart)。核对会话与账本归属、历史分界和失败降级。消息、记忆及草稿不走财务待推。
- [ ] P1-50 **更换云服务与初次上传**　[云配置](../../lib/pages/cloud/configuration/bindings/cloud_configuration_controls.dart)、[同步装配](../../lib/providers/sync_providers.dart)。核实服务切换期间的会话、目标账本、追踪器和本地缓存归属，断网保留本地状态。
- [ ] P1-51 **转账分类读取和修复**　[图标查询](../../lib/providers/database_providers.dart)调用 [getTransferCategory](../../lib/data/repositories/local/local_repository.dart) 时仍可能补建或合并分类。重复项合并已覆盖[关联与待推共同回滚](../../test/repositories/repository_outbox_atomicity_test.dart)。拆分只读查询和显式修复前，先核对[分类管理](../../lib/pages/category/manage/bindings/category_management_actions.dart)与[配置导出](../../lib/services/export/config_export_service.dart)，保留缺失兜底、最小 ID 和原修复时机。

**后续顺序。** 先随需求处理 P1-02、P1-03，保留原有批量快照与事务。收窄 `BaseRepository`、删除总仓储冗余转发、统一旧批量写入的待推登记需要单独讨论。先核对调用者、测试替身、同步身份和重试顺序，再决定迁移范围。

## 怎样复核覆盖范围

在仓库根目录用以下命令找候选，再沿调用链核对业务意图。第一条复核页面显式事务。第二条补查直接接触数据库和追踪器的位置。新增一条操作时同时核对服务、后台入口和测试替身，不能只看命中次数。

```sh
rg -n '\.transaction\s*(<[^;{]*>)?\s*\(' lib/pages
rg -n 'databaseProvider|\.db\b|LocalRepository|changeTracker|recordChanges:' lib/pages lib/providers lib/services lib/agent lib/cloud
```

**P2 单独整理。** 纯目录搬迁、合并导出、精简宽接口、删除无消费者的旧组件和兼容别名，按引用及测试替身单独核验。P1 只跟踪业务操作和必要的行为边界。历史清单不构成 CI 豁免。
