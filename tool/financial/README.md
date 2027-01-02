# 财务回归

[架构检查](../architecture/README.md) 能发现新依赖和一部分越界调用。同一个事务内部改错计算、漏记待推或重放两次，需要用固定输入读回业务结果。这里用实际仓储、SQLite、控件测试和模拟同步端验证这些结果。

## 本地运行

在项目根目录使用与 [App Financial](../../.github/workflows/app-financial.yml) 相同的 Flutter 3.27.3 和 Python 3.10 或以上版本。

```sh
flutter pub get --enforce-lockfile
python3 tool/financial/check_test.py
TZ=UTC python3 tool/financial/check.py
```

定位单个失败时，复制摘要或 Flutter 日志中的测试路径单独运行，例如 `flutter test --no-pub -r expanded test/repositories/transaction_patch_atomicity_test.dart`。故障注入会有预期内的错误日志，核对具体异常、提交状态和最终断言。测试只使用合成数据，不需要个人账本、登录凭证或运行中的 Cloud。

## 预期如何独立于实现

以[固定账本](../../test/repositories/financial_contract_test.dart)为例，期初为零，支出三笔 100、500、30。只对 500 设置预算排除，只对 30 设置统计排除。每组都直接写出余额、报表和预算的预期，分别调用产品查询。禁止用被测查询的返回值推导另一个查询的预期。

| 500 不计预算 | 30 不计统计 | 账户余额 | 报表支出 | 预算用量 |
|---|---|---:|---:|---:|
| 是 | 是 | −630 | 600 | 130 |
| 是 | 否 | −630 | 630 | 130 |
| 否 | 是 | −630 | 600 | 630 |
| 否 | 否 | −630 | 630 | 630 |

把预算查询故意改成按统计标记过滤，前三行都会失败。只测最后一行会漏掉这个错误。同一组样例还固定转账后重开时的两端余额、重复删除、父子分类、异账本和跨年账期的边界。

## 从风险找到测试

| 需要验证的结果 | 关键反例与入口 |
|---|---|
| A01–A07 收支、转账与编辑 | [记账流程](../../test/widgets/v4_recording_flow_test.dart)验证连点和失败重试。[批量编辑](../../test/presentation/v4/transaction_batch_binding_test.dart)核对选择范围与账本身份。[转账](../../test/widgets/v4_transfer_inline_test.dart)和固定账本检查两端及合计 |
| 批量改备注 | [用例](../../test/modules/recording/change_notes_test.dart)固定选择与清空语义。[装配](../../test/providers/change_notes_provider_test.dart)和[搜索页](../../test/widgets/v4_home_batch_entry_test.dart)检查切换仓储、取消、离页与刷新。[SQLite](../../test/data/repositories/local/transaction_notes_test.dart)复核权限、整批回滚、上千笔查询次数及重开后的待推顺序 |
| B01–B06 不同统计口径 | 四组开关、月初零点、前一秒和下一账期分别读回。父类直记与子类各计算一次，其他账本不参与 |
| C01–C05 汇率与本位币 | [外币仓储](../../test/repositories/multi_currency_repository_test.dart)与[多币种统计](../../test/repositories/multi_currency_statistics_test.dart)核对历史快照、缺率和折算。手工录入缺率由记账页拦截。切换本位币时拒绝交易待推，旧账本、折算快照与队列须一起恢复 |
| D02 待推与本地提交 | [交易原子性](../../test/repositories/transaction_patch_atomicity_test.dart)用 SQLite 触发器拒绝指定交易的待推写入。分别验证直接编辑、整笔编辑、批量第二笔失败和解除故障后重试。未启用追踪、旧交易缺同步标识的兼容行为单独验证 |
| D02 预算、手动汇率和转账分类 | [仓储回滚测试](../../test/repositories/repository_outbox_atomicity_test.dart)直接调用公开仓储，测试不额外开启事务。拒绝待推插入后检查总预算、分类预算与手动汇率，重试核对身份、作用域和动作。合并转账分类时拒绝第二条登记，交易、预算、周期规则的引用和第一条待推都要回滚 |
| D01、D03–D06 断线与重放 | [离线及重放](../../test/cloud/sync/financial_replay_test.dart)用磁盘库重开，模拟远端接受操作后丢失响应，核对重试的操作身份。重放保留同值不同 ID 的交易，删除后不复活。[同步引擎](../../test/cloud/sync/sync_engine_e2e_test.dart)核对失败页、已提交页和游标 |
| D07 升级与恢复 | [磁盘升级](../../test/data/financial_upgrade_test.dart)从合成 v39 结构实际升级，校准中断与打开时补索引失败分别验证。另有 [v30 回填 SQL](../../test/data/migration_v30_test.dart)、[索引修复](../../test/data/database_query_indexes_test.dart)和[旧格式备份恢复](../../test/services/cloud_backup_legacy_restore_test.dart) |
| D08 共享身份 | 成员账本保留所有者的同步 ID。无 ID 的旧数据只接受本账本唯一名称匹配。[批量读取](../../test/repositories/transaction_join_batch_read_test.dart)和[交易回写](../../test/cloud/sync/transaction_field_contract_test.dart)用多本同 ID、同名个人账户和镜像缺失交叉验证，覆盖转账两端 |

### 为什么升级要检查两个失败时刻

两笔估值账户原余额均为 100，各有收入 10 和 20。纯本地 v40 升级将期初调成 90 和 80，计入历史流水后余额应仍为 100 和 100。只要再次执行校准就会重复扣减。用例在 Drift 重试之前读取磁盘状态，再解除故障重新打开。

| 故障位置 | 应落盘的版本与期初 | 重开时的动作 |
|---|---|---|
| 第二个账户更新时抛错 | v39，100 和 100 | 版本、表列和余额均已回滚，重新完整迁移 |
| 校准提交后 `beforeOpen` 补索引失败 | v40，90 和 80 | 重建索引，跳过已提交的校准 |
| 已绑定共享或云同步 | v40，保留原期初 | 保留核对提示、交易身份、折算快照、操作 ID 和游标 |

版本号与本次校准同一事务提交。旧版本已造成的余额偏差缺少可信的原始快照，不能凭当前值自动反推。测试未模拟真实断电或在用户库上执行修复。

### 局部编辑与增量同步相遇时

[重构前先固定原入口的行为](../../docs/architecture/app-structure.md#重构与行为变更)。普通交易同步沿用实体级 LWW，接收哪次写入和这次写入包含哪些字段是两个独立问题。用[实际待推队列与模拟回执](../../test/cloud/sync/sync_outbox_test.dart)分别核对。

- `updateTransactionFields` 只修改本地指定列，仍登记整笔更新。队列的 `payloadJson` 为空，推送不带 `changed_fields`。输入相同值也沿用原有登记行为。完整编辑的 `recordTransactionEdit` 保留字段差异，附件和标签等已有专用协议不变。
- 先拉取金额 15、折算 107.25 的交易。本地修改或清空备注，待推期间收到金额 45、折算 321.75 的远端版本。请求携带 15、107.25 和本地备注。模拟服务端接受时保留本地整笔，返回冲突及远端胜者时采用 45、321.75 和远端原备注。两路均核对待推已结清。这里验证客户端行为，服务端的时钟判定需独立验证。
- 搜索页批量改备注与原来的逐笔局部编辑运行同一组同步断言。业务入口在仓储内校验归属和权限，[通用批量登记](../../lib/cloud/sync/change_tracker.dart)只接收同一账本的操作序列，不判断备注或分类。每次操作有独立 ID。已有补丁原样传递，省略时保持整笔同步。[登记契约](../../test/cloud/sync/change_tracker_test.dart)覆盖混合实体、全局实体误入、时钟回拨、分块顺序和静默漏写。
- [增量回放](../../test/cloud/sync/sync_engine_e2e_test.dart)把同一交易标识分别用于个人和共享账本。更新、删除、已有本地待推或缓存命中重复身份时均阻断该页，保留游标、原交易、标签和附件。旧版数字账本键只允许匹配没有同步身份的本地账本。
- [共享交易](../../test/cloud/sync/financial_replay_test.dart)分别交换角色、镜像和账户的到达先后，核对转出与转入账户。账本和交易在同次提交更新时，[订阅读取](../../test/repositories/transaction_join_batch_read_test.dart)必须丢弃较早的查询结果。

## 如何防止检查失效

1. [唯一执行清单](check.py)按文件声明最低通过数。Flutter 运行后，检查器读取本次临时目录下的 JSON 事件，关联文件、开始和结束。隐藏的加载事件不计数。命令失败、跳过测试、缺文件、未结束、重复编号、失败或报告不完整都会让检查失败。[报告自测](check_test.py)会构造这些反例。
2. 工作流[核对目标提交、PR 提交与合并候选](../architecture/verify_pr_merge.sh)。堆叠 PR 仅接受第二父提交指向目标分支且文件树与该分支完全相同的上层合并候选。测试、检查器、固定样例或工作流变化时，先在一次性 runner 中使用目标分支的测试验证候选 App，再恢复候选测试重新验证。首次接入只运行候选版本。两个阶段共用合并候选的生产代码与依赖。
3. 增加契约时同步提升对应的最低数。修改预期时给出旧结果、新结果、业务依据和失败样例。计数无法证明断言足够强，旧预期与本次行为确实冲突时，应单独审查规则变更。禁止通过删除测试、放宽断言或改成跳过解决。

日常检查覆盖上述具体场景。模拟端按操作 ID 去重，只能验证客户端重试语义。真实服务端幂等、双设备离线冲突、历史发行包全集与大容量恢复需按涉及的范围另做[隔离联调](../../docs/contributing/ISOLATED_APP_CLOUD_QA_ZH.md)。PR 检查能否强制阻止合并还取决于仓库保护设置。
