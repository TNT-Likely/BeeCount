# App 目录与依赖约束

适用于新文件、旧文件中的新增逻辑以及迁移后重新开放的入口。原有实现可以继续服务已有调用。修正文案、样式或独立缺陷时，无需顺带迁移整个功能。

## 新代码放在哪里

| 要改的行为 | 首选位置 | 边界 |
|---|---|---|
| 启动、路由、依赖装配 | `lib/main.dart`、`lib/app.dart`，按需引入 `lib/app/{bootstrap,routes,composition}/` | 只组装实现、作用域和生命周期。保留测试通过 Provider 覆盖依赖的能力 |
| 页面、表单、草稿、展示转换 | `lib/pages/<业务>/<功能>/` | `bindings` 绑定已有查询和公开操作。`controllers` 管交互状态。只在 `widgets` 放页面私有组合。跨页面适配归 `pages/shared` |
| 通用展示、业务展示 | `packages/beecount_ui`、`packages/beecount_business_ui` | 沿用[展示层约定](presentation-packages.md)，从包的公开入口导入 |
| 可观察状态、刷新信号、操作入口 | `lib/providers/`，按业务组织 | 页面直接导入所属 Provider 文件。`lib/providers.dart` 仅供已有调用。禁止 Provider 导入或导出页面，禁止通过聚合导出或 `part` 绕行 |
| 业务规则与用例 | 按[模块契约](../../lib/modules/README.md)在 `lib/modules/<业务>/` 下按需建 `domain/` 和 `application/`，从 `<业务>.dart` 公开能力 | 规则只使用显式传入的纯 Dart 值。用例定义一次操作和失败语义，只依赖规则、公开能力和窄接口。跨模块走公开入口，不引入 Flutter、Drift、全局 Provider 或传输实现 |
| 新窄接口、查询、事务与必要的本地待推登记 | `lib/data/repositories/` 定义接口，`local/` 持有唯一的本地实现 | 优先复用已有实现。新用例的接口只暴露所需能力和纯 Dart 类型。禁止在 `modules` 下另建仓储或复制 SQL。仓储不反向依赖页面、Provider 或业务用例 |
| 远端回放、导入、恢复、升级 | 既有 `lib/cloud/sync/`、导入恢复入口和 `lib/data/` | 分开用户写入与远端应用。保留重放、游标、恢复和升级语义。遵循[本地优先原则](local-first-principles.md) |
| 网络、文件、系统与平台接入 | 按[服务契约](../../lib/services/README.md)放入 `lib/services/<能力>/`。按需复用现有服务，调用方负责装配 | 例如请求汇率归服务，手动汇率的优先级归业务。服务接收参数或窄接口，不持有页面或读取全局 Provider |
| 已有工具函数 | [旧工具目录](../../lib/utils/README.md)只兼容原有调用。新代码复用所属业务、页面或公共包的公开能力 | 单处使用的转换用私有函数。跨页展示放 `pages/shared/`，财务口径进业务规则，外部操作按服务处理 |
| AI、自动化与桌面小组件 | `lib/ai/`、`agent/`、`widget/` 及已有平台适配 | 解析和授权后调用公开业务操作，不另写入账逻辑 |
| 样式、皮肤、语言和调试 | 原有 `lib/styles/`、`skins/`、`theme.dart`、`l10n/`、`dev/` | 只放对应资源、配置或调试入口。生产功能不得依赖调试入口 |

- 先复用同一业务现有文件和入口，按职责增建有实际调用者的目录。纯展示变更无需创建模块。新增顶层位置需同时说明归属、依赖和测试，先合入对应规则再使用。
- `lib/widgets/`、`lib/utils/`、`lib/models/` 保留旧消费者，新增内容归入具体业务或已有公共包。不得把新的独立能力追加进旧文件来规避约束。
- 页面优先订阅已有 Provider，或补只读投影。新财务操作复用受保护的公开入口，缺失时先在仓储补齐原子能力。页面不得新增事务、直接写表、拿原始子仓储或强转 `LocalRepository`。读快照的一致性由查询实现保证。
- 以批量改备注的迁移为例，搜索页管理选择和确认，Provider 提供操作，`recording` 规定整批成功或失败，现有仓储用同一事务提交备注和必要的待推记录。第二笔登记失败时，第一笔也必须回滚。业务校验仍遵循 [记账约定](recording-flow.md)。

## 已迁移的操作

改旧功能时先按操作和路径查 [P1 迁移清单](p1-migrations.md)。选择本次需求确实涉及的操作，先固定原行为，再迁移、验证、更新清单。若只涉及同文件中的其他功能，不需要迁移整个文件。清理无调用者的兼容层单独处理。

### 搜索页批量改备注

| 职责 | 代码和边界 |
|---|---|
| 选择与确认 | [搜索页](../../lib/pages/transaction/search_page.dart)保存这次选中的 ID。取消不写，确认时校验选中的账本和仓储仍属于当前页面。提交后按原作用域刷新并唤醒同步，页面离开只影响提示与选择状态 |
| 取得操作 | [Provider](../../lib/providers/recording/change_notes_provider.dart)观察当前仓储，由[装配函数](../../lib/app/composition/recording.dart)只取备注写入能力。切换仓储重新装配，缺少实现时拒绝，不回退到默认数据库 |
| 输入和结果 | 通过 [recording.dart](../../lib/modules/recording/recording.dart) 公开 [ChangeNotes](../../lib/modules/recording/application/change_notes.dart)。一次去重、保留顺序、空集合不访问数据库。提交空白代表清空，整批完成才返回笔数 |
| 提交和追踪 | [窄接口](../../lib/data/repositories/transaction_note_writer.dart)只接收账本、交易 ID 和备注。[本地实现](../../lib/data/repositories/local/local_transaction_writes.dart)先检查权限、全部归属与必要同步身份，再分块更新。开启追踪时在同一外层事务内按选择顺序调用通用的 [recordLedgerChanges](../../lib/cloud/sync/change_tracker.dart)。本地只写备注，同步仍逐笔登记原有的整笔更新，不传字段补丁 |

页面与财务基线都已迁走，`TransactionBatchBinding.replaceNotes` 的临时转发已移除。分类、标签保留原事务和快照校验。每次迁移都应像[本例的测试](../../tool/financial/README.md)一样，先固定行为，再迁移调用，并用反例防止重新引入旧写法。

## 精简已无消费者的入口

- 先查 App、测试替身、集成测试、QA、脚本和公开导出，复核 PR 目标分支仍会执行的测试。转发中如果还有权限、事务、待推或订阅管理，先保留这些行为。
- 交易全量流统一使用 `watchTransactionsWithCategoryAll`。单次导出仍取 `.first`，首页保留预览与全量流的切换、共享和释放。账本数量使用 `getLedgerCount()`。业务仓储仍按原条件开启追踪。
- `lib/providers.dart` 为存量调用保留原导出，第二层 `providers/all_providers.dart` 已移除。修改某个功能时按需改为直接导入，如[搜索结果](../../lib/pages/transaction/search/bindings/search_results.dart)。同步引擎专用的追踪器在[同步装配](../../lib/providers/sync_providers.dart)内持有，移除追踪器装配对 App Provider 的反向导入。其他存量依赖随对应能力单独处理。
- 清理未使用的控件时验证实际入口，只删除对应的历史记录。旧接口移除后继续运行原有防回退规则。结构清理不计作 [P1 清单](p1-migrations.md)中的业务迁移。

## 本地检查

在仓库根目录运行。首次使用或工具依赖变更后先安装独立的 Dart 依赖。对比前更新目标分支引用。

```sh
(cd tool/architecture && PUB_HOSTED_URL=https://pub.dev dart pub get --enforce-lockfile)
git fetch origin main
dart tool/architecture/check.dart origin/main
```

[检查器](../../tool/architecture/check.dart)默认对比当前工作树，包含 `lib/` 下未跟踪的 Dart 文件。追加第二个参数 `HEAD` 则仅比较两个提交。修改检查器后再运行 `(cd tool/architecture && dart analyze --fatal-infos . && dart rules_test.dart && dart check_test.dart)`。

例如在 `lib/providers/sync_providers.dart` 新增 `import '../pages/transaction/search_page.dart';` 会触发 `R01`。如果只是需要刷新列表，将刷新信号放在对应的 Provider 中，让页面和同步层使用同一实例。

## PR 检查如何判定

检查流程图、各条规则的技术依据和新增反例的方法见[架构检查器说明](../../tool/architecture/README.md)。

[App Architecture](../../.github/workflows/app-architecture.yml) 对比每个 PR 的目标提交与合并候选的 `lib/` Dart 源码。用目标提交的规则检查两边，修改工具或工作流时再验证候选版本。首次引入时使用候选版本。

按规则、文件、依赖声明或所在符号、目标和次数比较。行号变化不影响结果。清理并合入后，再引入同一依赖算新增。

| [规则](../../tool/architecture/rules.dart) | 新增时的处理 |
|---|---|
| `PATH` | 拦截未登记的顶层路径、旧 `widgets/`、`utils/`、`models/` 中的新文件，以及不符合上表的 `app/`、`modules/` 和 `services/` 路径。模块名和服务的首级能力目录用 `lower_snake_case`。模块还必须有同名入口且包含声明或导出 |
| `R01`、`PART` | 拦截 Provider 反向引用页面、跨层或跨模块内部职责拆分 `part`。检查条件导入及聚合导出的可见范围，也覆盖同步与 AI 任务目录中已登记的 Provider 文件 |
| `R02`、`R07` | 领域只依赖本域规则和允许的 Dart 标准库。外部只能引用 `modules/<业务>/<业务>.dart`。使用公开入口也不能形成模块间循环依赖 |
| `R03` | 拦截页面引用 Drift、`BaseRepository` 或具体本地仓储、表达式与模式中的强转 `as LocalRepository`，以及仓储反向依赖页面、Provider 或业务模块。沿模块使用的仓储接口继续检查导入，不能通过其他接口引入 `db.dart` 等禁用依赖 |
| `R04` | 拦截页面经 `repo.db`、`ref.read(databaseProvider)` 等入口新增的事务或写表调用。检查 Drift 管理器写入和 `customWriteReturning`。追踪类字段、外层变量、初始化别名及同文件顶层函数的一次直接传参，区分内层同名参数与普通 Map 更新 |
| `R05` | 本地仓储不得新增对 `http`、`dio`、`web_socket_channel` 网络包的依赖。间接网络调用仍需按本地优先原则检查 |
| `R06` | AI、Agent 和自动化服务不能直接引入具体记账仓储或直接操作财务表。覆盖预算仓储、表的初始化别名和已识别的表管理器。会话、任务和草稿可以独立存储 |
| `R08` | App 不得直接引用 `beecount_ui`、`beecount_business_ui` 或 `agentcore` 的 `src/`。CI 同时运行包边界测试 |
| `R09` | 交易批量写入、删除、更新及 `importData`、`importTransactions`、`importAccounts` 等导入入口不得新增 `recordChanges: false`。用户写入与远端回放分开处理，不按目录豁免 |
| `R11` | 已迁移的批量备注操作只经 `changeNotesProvider` 提交。页面不得再调用旧批量方法、直接调用窄接口或用 `updateTransactionFields` 写备注 |
| `R12` | 禁止新增对 `lib/providers.dart` 总入口的导入或转发。已有依赖按原位置和可见范围比较，`PATH` 阻止重建旧的第二层总入口 |
| `R13` | 服务不得新增对页面、App 入口与装配、Provider、Riverpod、总仓储或本地仓储实现的依赖。入参由调用方提供，外部接入仍可使用网络和平台 SDK |
| `R14` | 不新增对 `lib/utils/` 的导入或转发。旧工具也不得新增上述反向依赖，或依赖服务、数据层、云端、Drift、`dart:io` 与 R05 识别的网络包 |
| `R03?`、`R04?`、`R06?`、`R09?` | 仅提示。核实数据库生成类型、同名调用、自动化写入对象与动态传递的待推开关 |

新增阻断项或检查无法完成时，检查命令以非零状态退出。要让失败的检查阻止合并，还需在 GitHub 仓库规则中将 `App Architecture` 设为必过。

语法树无法证明每个间接调用的行为。例如在既有事务里多写一张表，可能没有新增依赖或事务调用。改动交易、账本、同步或数据库时运行[财务回归](../../tool/financial/README.md)，核对业务结果和失败回滚。组件包边界与 UI 契约见[展示层检查](presentation-packages.md)。

## 改旧代码时怎么验收

1. 新文件和老文件中的新增依赖、调用都要合规。按目标分支与合并结果的具体差异判断。历史遗留只保留原位置和原用途，删掉一处不能抵消别处新增。禁止整文件豁免。
2. 修改旧写入流程时先用回归用例保护原有行为。已有外层事务、快照、身份复核、重试和草稿保护须保留，直到替代入口证明等价。禁止为消除告警直接删事务。
3. 在同一业务迭代中迁移一条完整操作，切换调用后收紧对应约束。保留必要的兼容调用，最后一个消费者和相关测试迁走后才删除旧入口。
4. 改动说明列出新增入口和依赖、消除的旧调用、实际执行的测试及无法自动判定的部分。涉及放宽规则、修改扫描范围或重定义历史预期时单独说明并审查。

## 重构与行为变更

**架构迁移和性能优化默认保持原入口的业务结果与同步协议。** 每次先找出用户实际走的入口，用同一组输入验证改动前后的结果。相邻入口可能有不同约定。例如交易局部编辑按整笔登记，完整编辑会记录变动字段。仅凭两个入口结果不同，无法认定其中一个有缺陷。

1. **固定基线。** 对照目标提交、既有测试和产品约定。写入路径至少核对本地结果、待推内容与顺序、实际请求及失败回滚。涉及同步时还要验证冲突双方分别胜出后的结果。示例见[财务回归](../../tool/financial/README.md#局部编辑与增量同步相遇时)。
2. **区分优化与策略。** 批量写入可以减少查询和保存点，仍须保留每笔操作的身份、顺序、重试与确认语义。新增用例优先复用通用登记能力，业务校验由用例和仓储负责。
3. **把疑似缺陷单列。** 记录复现步骤、原结果、期望结果及依据。经确认的行为变更单独提交并补回归。依据不足时保留原行为，避免把推断写成新的 CI 预期。PR 分开说明保持不变的行为与有意改变的行为。
