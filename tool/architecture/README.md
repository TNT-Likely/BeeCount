# App 架构检查器

每次 PR 都扫描目标提交和合并候选的完整 `lib/`，**只对新增的违规项作出判定**。修一处旧问题后，下次比较自然收紧。无需维护一份会越写越长的历史豁免表。

要决定代码放在哪里，先看[目录与依赖约束](../../docs/architecture/app-structure.md)。想从源码追到 CI 结果，读 [check.dart 与 rules.dart 实现详解](implementation.md)。里面有真实调用、逐步推演和可复制的临时仓库实验。

## 一分钟复现

在仓库根目录运行。需要 Git 和 Dart，版本与 [CI](../../.github/workflows/app-architecture.yml) 使用的 Flutter 3.27.3 所带的 Dart 3.6.1 对齐。独立安装检查器依赖即可。

```sh
(cd tool/architecture && PUB_HOSTED_URL=https://pub.dev dart pub get --enforce-lockfile)
git fetch origin main
dart tool/architecture/check.dart origin/main          # 含本地未提交和未跟踪的 Dart 源码
dart tool/architecture/check.dart origin/main HEAD     # 仅比较两次提交
```

精确复现 CI 时，将最后一条命令的两个参数换成摘要中的基准和合并候选 SHA。需要本地 Git 能读取这两个对象。PR 分支的 `HEAD` 和合并候选可能不同。

[合并候选校验](verify_pr_merge.sh)要求检出的提交与事件一致，且合并的第二父提交为 PR 的提交。普通 PR 的第一父提交就是目标分支。堆叠 PR 的第一父提交也可能是上一层合并候选，此时至少检出三层，验证上一层的第二父提交正好是目标分支，并核对两者的整棵 Git 文件树相同。若上游引入额外变化，先同步分支再检查。两种情况都用事件中的目标 SHA 读取规则和基线。可在仓库根目录运行 `bash tool/architecture/verify_pr_merge_test.sh` 验证这些条件。

| 退出码 | 含义 | 如何处理 |
|---|---|---|
| `0` | 没有新增阻断项，可能仍有提示 | 复核带 `?` 的新增项 |
| `1` | 检出新增违规 | 看规则编号、文件、符号、目标和处理建议 |
| `2` | 检查未完成 | 检查 Git 引用、漏扫路径、软链或 Dart 语法。不可当作通过 |
| `64` | 参数数量错误 | 检查是否传入基准和可选的候选引用 |

## 1. 为什么要扫描两棵完整的树

例如 `providers/sync.dart` 本来就导入旧的 `services/all.dart`。PR 只修改后者，新增导出一个页面。服务导出页面触发 R13，旧 Provider 也能经转发访问页面，触发 R01。只检查改动的文件会漏掉后者。

```mermaid
flowchart TD
    A["目标提交"] --> S["同版规则分别读两棵树"]
    B["合并候选或本地工作区"] --> S
    S --> P["记录已解析的文件"]
    S --> L["独立获取应扫描的文件"]
    P --> V{"清单一致？"}
    L --> V
    V -->|否| X["检查未完成 · 退出 2"]
    V -->|是| D["按违规项与次数比较"]
    D -->|有新增阻断项| R["拦截 · 退出 1"]
    D -->|无新增阻断项| G["通过 · 退出 0"]
```

[check.dart](check.dart) 从 `git ls-tree` 取得对象 ID，按 `git cat-file --batch` 读取原始内容。另用 `git ls-tree --name-only` 核对路径。工作流也从原始 Git 对象提取检查器，拒绝非普通文件，避免归档规则删改工具或分析配置。工作区模式分别使用文件系统和 `git ls-files --cached --others`，包含被忽略但存在的 Dart 文件，排除本地已删除的文件。`Scan.read` 完成解析后才登记路径。重复、遗漏、额外路径都会失败，文件总数相同也无法抵消。扫描范围是 App 的 `lib/**/*.dart`，包括根文件和生成文件，包边界另见[展示层契约](../../docs/architecture/presentation-packages.md)。

**如何比较历史项。** `extra(before, after)` 按「规则编号、文件路径、声明或所在符号、目标」分别计数。候选每命中一次就消耗同一键的一次历史记录。反向再比较一次得到已移除项。行号只用于定位。

| 同一旧文件的变化 | 结果 |
|---|---|
| 在旧导入上方加注释 | 通过，行号变化不产生新项 |
| 又复制一次同样的违规导入 | 多出一次，拦截 |
| 删除对页面 A 的引用，增加对页面 B 的引用 | 旧目标移除，新目标拦截 |
| 同一方法、同一接收者和调用名，仅改变 SQL 参数 | 可能没有差异。需要业务回归验证 |

## 2. 依赖方向与判定依据

图中箭头表示**代码引用方向**。例如用例依赖仓储接口，本地仓储实现同一接口。运行时由装配层提供具体实现。

```mermaid
flowchart TD
    UI["pages · 页面与交互"] --> P["providers · 状态与操作入口"]
    UI --> V["展示包 · 受控组件"]
    P --> M["modules · 业务公开入口"]
    P --> S["services · 网络、文件和平台"]
    S --> X["外部系统"]
    M --> A["application · 业务用例"]
    A --> D["domain · 纯业务规则"]
    A --> I["data/repositories · 窄接口"]
    L["local · 仓储实现"] --> I
    L --> DB["Drift · 事务与待推"]
```

[规则实现](rules.dart)通过 `analyzer` 解析导入、导出、条件分支和 `part` 指令。相对 URI 与 `package:beecount/` 路径归一化后再比较。递归检查聚合导出，按访问过的目标去重。条件分支取并集，`show` 和 `hide` 参与历史身份比较，不做完整的符号可见性求解。

| 规则 | 判定重点 | 常见修复 |
|---|---|---|
| `PATH` | 未登记的顶层路径，向 `widgets/`、`models/`、`utils/` 加新文件，`app/`、`services/` 或 `modules/` 结构错误 | 新服务放在 `services/<能力>/`。能力名和模块名用小写下划线命名，按[模块契约](../../lib/modules/README.md)为模块提供同名入口。仅注释或导入的入口无法通过。`widget/` 仍是桌面小组件目录 |
| `R01`、`PART` | Provider 引用页面，跨层、跨业务模块或跨模块内部职责拆 `part` | 将刷新信号放进 Provider，分文件保留在所属层 |
| `R02` | 领域代码依赖同域 `domain/` 和允许的 Dart 标准库以外的代码 | 将环境状态变成显式输入，允许列表见 `_standard` |
| `R03` | 页面直接引用存储实现或强转为本地仓储，仓储反向依赖业务或展示层，用例引入不允许的实现 | 模块使用纯 Dart 窄接口。检查会继续追踪仓储接口的导入，防止接口间接引入 Drift |
| `R05` | 本地仓储引入网络客户端 | 在事务外获取数据，向仓储传入已确定的值 |
| `R06`、`R06?` | AI 与自动化引入具体记账仓储或直接写财务表 | 通过授权操作入账，区分草稿存储与真实交易 |
| `R07` | 从模块外部直引内部文件或模块间形成循环 | 使用 `modules/业务名/业务名.dart`，由上层用例编排多模块操作 |
| `R08` | 直接依赖组件包或 Agent SDK 的内部文件 | 从包公开入口导入 |
| `R09`、`R09?` | 交易或导入入口关闭待推，或开关值无法静态确定 | 核实用户写入与远端回放的不同语义，用[财务回归](../financial/README.md)验证失败状态 |
| `R11` | 页面重新走旧绑定、窄写入接口或字段补丁改备注 | 参考[已迁移操作](../../docs/architecture/app-structure.md#已迁移的操作)，读取 `changeNotesProvider` |
| `R13` | 服务反向依赖页面、App 装配、Provider、Riverpod、总仓储或本地仓储实现 | 按[服务契约](../../lib/services/README.md)传入参数、回调或窄接口，导航、状态绑定留在外层 |
| `R14` | 直接或经转发依赖 `lib/utils/`，或在旧工具中新增上述依赖、服务、数据、云端、Drift、`dart:io` 或 R05 所列网络包 | 按[旧工具契约](../../lib/utils/README.md)查已有公开能力。新实现归入对应业务、展示或适配层 |
| `R15` | 在本地仓储外引入原始交易子仓储，子仓储继承或实现公开写入契约，或公开交易接口、原始交易子仓储新增 `recordChanges` 参数 | 按[仓储契约](../../lib/data/repositories/README.md)注入当前仓储，业务用例依赖 `TransactionRepository` |
| `R16` | 在 `ChangeTracker` 外新增 `LocalChangesCompanion.insert` 或直接向 `localChanges` 插入 | 复用已有登记方法。用[故障回归](../../test/repositories/repository_outbox_atomicity_test.dart)验证业务数据和待推共同提交 |
| `R03?` | 页面导入 `data/db.dart` | 确认是否仅使用生成的值类型 |
| `R04`、`R04?` | 页面直接发起事务或写入 | 按下节核实接收者，保留原有事务和快照语义 |

## 3. 页面数据库调用如何判断

仅凭 `update` 这个名字无法判断调用方在写 SQLite 还是更新 Map。`_CallChecks` 按语法树的词法作用域查找变量来源。

```mermaid
flowchart TD
    C["页面事务或写入调用"] --> T{"接收者来自哪里？"}
    T -->|数据库或仓储的 db| B["R04 · 新增时拦截"]
    T -->|普通对象更新| N["忽略普通同名方法"]
    T -->|其他调用| Q{"疑似数据库调用？"}
    Q -->|是| H["R04? · 仅提示复核"]
    Q -->|否| N
```

- 识别 `BeeDatabase` 类型、`read/watch(databaseProvider)` 和仓储的 `.db`。对没有本地声明的 `repo.db`、`repository.db` 保留兼容识别，本地同名声明优先。处理括号、非空断言、初始化时的别名链和同文件顶层函数的一次直接传参。
- 检查已知数据库的 `.managers` 写入链。从最近的作用域向外查找。条件块、循环和闭包可以使用外层绑定。内层同名局部变量、循环变量和参数遮蔽外层，退出后恢复。只追踪同文件的一次直接传参，不做多跳调用推断。
- 检查 `transaction`、`into`、`update`、`delete`、`batch`、`customInsert`、`customUpdate`、`customWriteReturning` 和 `customStatement`。未能确认数据库来源的 `transaction`，以及名叫 `db` 或 `database` 的未知对象上的写方法只作提示。事务也可能用于一致性读取。迁移前先验证原行为，不要直接删除事务来消除告警。

```dart
final store = ref.read(databaseProvider);
if (confirmed) {
  await store.customUpdate(sql); // R04，来源是外层数据库
}
caches.forEach((store) {
  store.update(key, transform);  // 同名参数遮蔽外层绑定
});
```

当前只做语法和有限的来源分析。跨文件函数调用、动态分派、重新赋值后的数据流、旧事务内只改参数或业务结果都可能超出覆盖范围。新增测试仍需验证金额、回滚和待推登记。

## 4. 怎样证明规则仍然有效

```sh
cd tool/architecture
dart analyze --fatal-infos .
dart rules_test.dart
dart check_test.dart
```

1. [规则自测](rules_test.dart)对正常与违规源码分别给出预期，独立列出必须拦截的规则。每条至少有一个单独命中的阻断样例。降级为提示、删掉唯一反例、把不同目标混算，都会使自测失败。
2. [Git 自测](check_test.dart)在临时仓库运行真实命令，核对退出码和摘要。覆盖归档排除、未跟踪文件、缺失基准、解析错误、领域文件漏扫及等量重命名。只给规则函数传字符串无法检验文件发现过程。
3. 修改检查器时，在独立副本一次只破坏一项行为，确认原测试会失败。例如关闭 R01、比较时忽略目标、遇到违规仍退出 0、让读取器跳过 `lib/modules/`。这是维护者可复现的故障演练，日常 CI 运行前两组自测。

**规则如何升级。** [工作流](../../.github/workflows/app-architecture.yml)核对两个父提交，先用目标分支的检查器检查两端。工具或工作流变化时再验证候选版本。首次引入工具和工作流时只有候选版可用。修改规则需同时审查扫描范围、预期和工作流。检查失败能否阻止合并取决于仓库的必过设置。

**为什么选 Dart。** Git、文件清单与 CI 编排可以使用其他语言。这里保留 Dart 是为了直接复用 `analyzer` 的语法树，让本地与 CI 共用一套规则。检查器用[独立依赖](pubspec.yaml)和[锁文件](pubspec.lock)，不加载待检查应用的依赖或执行其业务代码。

### 检查展示包和同步信号

完成 App 与 `packages/agentcore` 的依赖安装后，在根目录运行 `python3 -B tool/architecture/boundary_tests.py`。检查器逐文件核对 Flutter 和 Agent SDK 的 JSON 报告，拒绝跳过、漏跑和空报告。展示包测试解析真实指令和条件分支，忽略注释与字符串。测试或核验脚本变更时，CI 先用目标分支已有的边界套件验证候选代码。

R03 同时识别表达式和模式中的强转。R06 检查显式表访问与局部初始化别名，包括预算仓储。R09 覆盖 `importData`、`importTransactions`、`importAccounts` 等显式关闭待推的调用。重赋值、跨文件传参和动态调用仍需业务回归验证。
