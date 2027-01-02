# 业务模块契约

这里放跨入口复用的业务规则和需要明确成功、失败边界的操作。先查 [P1 迁移清单](../../docs/architecture/p1-migrations.md)，根据**用户在改变什么**找归属。页面负责展示和交互，Provider 负责绑定，数据库与待推登记继续复用原仓储。纯展示调整、简单读取、已有仓储足够表达的操作，都可以沿用现有入口。

## 先选归属，再建目录

目前落地的模块只有 [recording](recording/recording.dart)。下表给出后续命名建议，首个真实用例进来时才建目录。不要提前提交占位文件、空出口或成套分层。新增业务名时先查表中是否已有同义范围，确有独立职责就在本表补上归属、边界和第一个用例。

| 名称 | 负责的业务 | 如何区分 |
|---|---|---|
| `recording` | 收支、转账与对交易的操作 | 批量改备注、给选中交易改分类或贴标签都改变交易，继续放在这里 |
| `categories`、`tags` | 分类树、分类迁移和标签本身的生命周期 | 移动分类、合并标签分别归各自模块。涉及交易引用时沿用原有事务和快照 |
| `ledgers`、`accounts` | 账本、成员与账户的生命周期 | 退出共享账本归前者，账户平账归后者。交易选中某账户仍是记账输入 |
| `budgets`、`recurring` | 预算规则、周期规则与执行条件 | 周期生成时复用已有的受保护写入，不重复实现入账 |
| `currency`、`insights` | 折算规则、统计口径和报表计算 | 汇率请求由服务负责，SQL 查询留在仓储，图表留在展示层 |
| `attachments`、`import_export`、`assistant` | 附件关联、导入导出策略、助手确认规则 | 文件读写、模型调用与平台接入留在适配层。正式记账复用记账能力 |

- 模块名使用英文业务词，目录名用 `lower_snake_case`，以小写字母开头，单词间用一个下划线。实体集合沿用 `accounts` 等复数名，过程沿用 `recording` 等业务称呼。不要再建 `transactions`、`batch_notes`、`search_page`、`recording_v2` 或 `common` 分散同一职责。
- 用例按动作命名，例如 `ChangeNotes` 放在 `application/change_notes.dart`。只有独立的纯规则、值或计算才需要 `domain/`。同一领域内先复用已有用例和接口，单次提交不按表数或页面数拆模块。
- 跨业务只依赖对方公开入口。出现双向依赖时，将调用顺序移到拥有该操作的上层，或把共同需要的能力收窄为接口。涉及共同回滚时由原仓储提供一次原子提交，不能把事务拆给多个页面或多个异步调用。

## 最小实例

```text
lib/modules/
└── recording/
    ├── recording.dart
    └── application/
        └── change_notes.dart
```

[公开入口](recording/recording.dart)通过 `export 'application/change_notes.dart' show ChangeNotes;` 公开操作。外部只导入 `package:beecount/modules/recording/recording.dart`。同模块内部可以引用自己的实现。测试按 `test/modules/<业务>/` 组织。

| 需要做什么 | 真实落点 |
|---|---|
| 处理选择、取消和提示 | [搜索页](../pages/transaction/search_page.dart) 调用 [changeNotesProvider](../providers/recording/change_notes_provider.dart)，[装配](../app/composition/recording.dart)绑定当前仓储 |
| 去重、保序、把空白输入转换成清空 | [ChangeNotes](recording/application/change_notes.dart) 只接收纯 Dart 参数，通过 [TransactionNoteWriter](../data/repositories/transaction_note_writer.dart) 提交一次 |
| 复核权限、账本与身份，写入和回滚 | [本地仓储](../data/repositories/local/local_transaction_writes.dart)持有事务，复用[通用批量登记](../cloud/sync/change_tracker.dart)。本地只改备注，同步逐笔沿用原有整笔 LWW |

### 接口和装配各管什么

`ChangeNotes` 只依赖写入接口。[总仓储](../data/repositories/local/local_repository.dart)持有 `transactionNotes`，内部实现与总仓储共用数据库和追踪策略。原始交易子仓储 `_transactionRepo` 仍是私有成员。用例直接依赖 [BaseRepository](../data/repositories/base_repository.dart) 会引入账户、预算等无关能力，还会带入数据库类型，R03 会拦截这种导入。

- **用例能要求什么**由 `TransactionNoteWriter` 约定。输入账本、交易集合和备注，全部提交后返回笔数，失败整批回滚。用例看不到数据库、Provider 和追踪器。已有接口能表达相同约束时直接复用，无需按按钮新增 Writer。
- **这次用哪个实现**由 [bindChangeNotes](../app/composition/recording.dart) 决定。[repositoryProvider](../providers/database_providers.dart) 返回的 `BaseRepository` 没有公开 `transactionNotes`，装配函数从当前 `LocalRepository` 取出实现并构造用例。缺少能力就拒绝，不能换库。切换仓储和测试替身由 [Provider 测试](../../test/providers/change_notes_provider_test.dart)覆盖。
- 如果将来上游直接提供有类型的写入能力，且测试与其他入口不再共用装配函数，Provider 可以直接构造用例。每个模块只需一个公开入口，无需每个用例都建装配文件。

与外部系统交互时按[服务契约](../services/README.md)传入结果或回调，纯业务规则留在模块。不要从模块直接导入 `services/` 或[旧工具](../utils/README.md)。

## 开始和完成一次迁移

1. 用同一输入固定原入口的结果、失败回滚和同步请求。按[重构原则](../../docs/architecture/app-structure.md#重构与行为变更)单列需要产品决策的差异。
2. 从一个调用者接入，补[用例测试](../../test/modules/recording/change_notes_test.dart)、[仓储测试](../../test/data/repositories/local/transaction_notes_test.dart)和真实入口回归。切换后更新 P1 清单。等原入口的最后一个消费者和目标分支测试迁走，再删除兼容代码。
3. 在仓库根目录执行 `dart tool/architecture/check.dart origin/main`。按[财务回归说明](../../tool/financial/README.md)验证受影响的写入。完整规则见[目录与依赖约束](../../docs/architecture/app-structure.md)。

[架构 CI](../../tool/architecture/README.md) 用 PATH 检查模块目录名、同名入口及允许的分层。入口必须含声明或导出，只有注释或 import 的文件无法通过。R02、R03、R07 和 PART 限制依赖方向、内部文件访问、循环和跨层拆分。检查器无法判断名称是否合适、导出的符号是否有用、调用者是否真实或事务语义是否正确。这些内容需要在 PR 中说明和验证。
