# 仓储契约

**公开方法要让调用方知道成功提交了什么、失败会留下什么、能否重试。** 新增业务先查同一领域的接口和已有实现。已有能力足够时直接复用，不按按钮、表或页面新增 Writer、Tracker 和转发文件。

## 选择入口

| 需求 | 调用约定 |
|---|---|
| 展示查询、订阅 | Provider 可直接复用本地查询。需要多表一致性时由仓储读取同一快照。新查询不修改数据、不做隐式修复 |
| 用户写入 | [业务模块](../../modules/README.md)处理输入与业务规则，调用纯 Dart 公开接口。仓储复核当前数据并提交。页面不操作数据库或待推队列 |
| 导入、恢复、远端回放 | 走原有专用入口，区分用户导入与远端应用，避免回放后反向推送。新业务接口不暴露 `recordChanges` |
| 缓存、修复 | 明确说明触发条件、修改范围和同步策略。自动汇率只更新缓存，手动汇率属于用户级写入。旧 `getTransferCategory` 可能补建分类或合并重复项，不能当作只读查询 |

## 以交易为例

- [TransactionRepository](transaction_repository.dart) 提供 `addTransaction` 和 `replaceNotesAtomically`。新能力只暴露调用所需的纯 Dart 参数与结果。数据库行、Drift Companion 和同步开关留在数据层。
- [TransactionQueries 与 LegacyTransactionWrites](transaction_storage.dart) 分别承接带数据库类型的读取和存量写入。[BaseRepository](base_repository.dart) 组合这些接口，兼容原有调用。[Provider](../../providers/recording/change_notes_provider.dart) 直接把当前仓储传给 `ChangeNotes`，用例只依赖 `TransactionRepository`。沿用当前作用域和测试注入的实例，不另开默认库。
- [LocalRepository](local/local_repository.dart) 对外保证整次提交。[交易子仓储](local/local_transaction_repository.dart) 实现查询并提供内部 SQL，不能作为用户写入接口注入。需要跨表提交时，由仓储提供一次完整操作。

## 如何保证一次提交

1. **声明结果。** 说明空选择、失效目标、无权限和重试的行为。批量改备注时，用例先去重，空选择返回 0，空白表示清空。选中交易跨账本或失效时仓储整批拒绝。
2. **在同一事务复核并写入。** 复用 [trackedWrite](local/tracked_write.dart) 时，传入当前数据库和跟踪策略。事务内核验最新归属、权限与必要的同步身份，写业务行和关联，核对实际影响范围。SQL 可以[分块](sqlite_batch.dart)，整批操作仍共同回滚。
3. **明确登记责任。** 指定一个实现负责必要的[待推登记](../../cloud/sync/change_tracker.dart)，按原协议选择账本级或用户级作用域。跟踪开启时，离线也要登记。纯本地模式保留事务。批量改备注只改本地备注列，每笔按原顺序登记整笔 LWW 更新，保留独立身份。不要改变其他入口的字段差异、重试或确认方式。
4. **验证失败。** 直接调用公开仓储，拒绝一次待推插入，核对业务行、关联和队列都恢复，再解除故障重试。测试额外开启事务会掩盖缺陷。网络请求留在事务外，文件和偏好等外部操作需独立验证补偿。

[架构检查](../../../docs/architecture/app-structure.md#本地检查)防止新增越界依赖，[财务回归](../../../tool/financial/README.md)核对实际落库结果。后续迁移按 [P1 清单](../../../docs/architecture/p1-migrations.md)逐项收口。
