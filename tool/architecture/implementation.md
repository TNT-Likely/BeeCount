# 从一笔页面事务读懂架构检查器

[运行与排障](README.md) · [目录与依赖约束](../../docs/architecture/app-structure.md) · [命令入口](check.dart#L131) · [规则入口](rules.dart#L764)

搜索页的 [`applyTags`](../../lib/pages/transaction/search/bindings/transaction_batch.dart#L43) 和 [`_edit`](../../lib/pages/transaction/search/bindings/transaction_batch.dart#L130) 都会调用 `repo.db.transaction(run)`。两处都能被识别为 R04。为什么改一行注释能通过，复制一行事务会失败，把 `_edit` 改名也可能失败？

答案在两次扫描之间。**每个版本都独立生成一份完整的发现记录。只有候选中多出来的记录才会进入本次判定。** 本文先走一遍主程序，再追踪两种记录如何生成，最后用一个临时仓库复现。

## 1. 从命令行到两份记录

以下是 [`main`](check.dart#L131) 中负责比较的原代码。读到 `before` 和 `after` 时，可以把 Git 先放在一边。后面的函数只处理 Dart 数据。

```dart
final previous = await _snapshot(base);
final candidate = head == null ? _workingTree() : await _snapshot(head);
final before = _scan(previous, base);
final after = _scan(candidate, head);
final added = extra(before, after);
final removed = extra(after, before);
final stopped = added.where(blocks).length;
```

```mermaid
sequenceDiagram
    participant C as check.dart
    participant G as Git 或文件系统
    participant S as rules.dart 的 Scan
    participant D as rules.dart 的 extra
    C->>G: 获取基准和候选的路径与源码
    G-->>C: 两份独立的源码映射
    loop 每个版本各建一个 Scan
        loop 按路径排序的每个 Dart 文件
            C->>S: read 解析一个文件
        end
        C->>S: check 追踪跨文件依赖
        S-->>C: findings 和 scannedFiles
        C->>G: 另取这个版本应扫描的路径
        G-->>C: 核对有无缺漏或多余
    end
    C->>D: 正向求新增，反向求移除
    D-->>C: 两份差异明细
    C->>C: 统计阻断项，写摘要和退出码
```

### 两种候选来源

| 在项目根目录运行的命令 | 基准 | 候选 |
|---|---|---|
| `dart tool/architecture/check.dart origin/main` | 本地的 `origin/main` 引用 | 磁盘上当前的 `lib/`，含未暂存、未跟踪及被忽略的 Dart 文件 |
| `dart tool/architecture/check.dart origin/main HEAD` | 同上 | 已提交的 `HEAD`，本地未提交的修改不参与 |
| CI 传入两个 SHA | PR 目标分支的提交 | GitHub 生成的合并候选，可能与 PR 分支的最新提交不同 |

命令不会自动拉取远端。叠放的 PR 要选自己的直接目标分支。要复现某次 CI，使用那次摘要里的两个 SHA 和对应版本的检查器。

[`_snapshot`](check.dart#L20) 先用 `git ls-tree -rz` 获得路径和对象 ID。路径之间用 NUL 分隔，中文、空格和换行也可以区分。它拒绝非普通文件，再把所有 Dart 文件的对象 ID 一次发给 `git cat-file --batch`。每块数据都有对象 ID、类型和字节数。程序校验头部，按字节切出内容，再解码 UTF-8。中文字符可能占多个字节，先把整块内容转成字符串再按字符截取会错位。

这样既能避免每个文件启动一次 Git，也能在工作区与提交内容不同时读到正确源码。`.gitattributes` 的 `export-ignore` 影响归档，不能让这里的 App 源码消失。

[`_workingTree`](check.dart#L59) 直接递归读取磁盘文件，拒绝软链。两条路径都产生 `Map<String, String>`，键为统一使用 `/` 的仓库相对路径，值为源码。检查器扫描 App 的 `lib/`，含生成文件。其他 package 有各自的检查。

### 读到了多少文件，怎么知道有没有漏

[`_scan`](check.dart#L97) 要求存在 `lib/main.dart`，逐个调用 `Scan.read`，最后调用 `Scan.check`。每个文件解析完成后才登记到 `scannedFiles`，重复登记会报错。

[`_verifyCoverage`](check.dart#L77) 另取一份路径清单。提交用 `git ls-tree --name-only`，工作区用 `git ls-files --cached --others` 并排除实际已经删除的文件。它分别计算应扫减实扫、实扫减应扫。假设应扫 `{main, a}`，实际扫了 `{main, b}`，两边数量都是 2，仍会报告漏扫 a、多扫 b。

每个版本对照自己的清单。PR 正常新增或删除文件不会因此失败。这一步只证明路径覆盖，判断规则是否正确还要靠独立反例。

## 2. 文件内容怎样变成 Finding

[`Scan.read`](rules.dart#L771) 在一个文件中做三件事。先按路径检查归属，然后用 `analyzer.parseString` 构造语法树，最后收集依赖指令。页面、自动化代码、原始交易子仓储和含有待推相关标识的文件还会做调用分析。语法解析失败会中断检查。注释和字符串中的 `db.transaction(...)` 不会变成方法调用。

[`Edge` 和 `Finding`](rules.dart#L31) 都是 Dart 记录。前者描述一条引用，后者描述一次命中。合法引用也要先记下来，因为下游文件可能重新导出不允许的依赖。

| 字段 | PATH 目录问题 | R01 反向引用示例 | R04 页面事务示例 |
|---|---|---|---|
| `file` | 新文件的路径 | 发起导入的 Provider 文件 | 搜索页的绑定文件 |
| `symbol` | `file` | `import show aiProviderListRefreshProvider` | `TransactionBatchBinding.applyTags` |
| `target` | 同一文件的路径 | 归一化后的页面路径 | `repo.db.transaction` |
| `line` | 1 | 导入 URI 所在行 | 方法名所在行 |

[`_allowedPath`](rules.dart#L82) 分别处理根文件、`app/`、`modules/`、`services/` 和普通顶层目录。比如 `modules/recording/recording.dart` 是公开入口，`modules/recording/domain/amount.dart` 是领域文件，`modules/recording/infrastructure/db.dart` 会命中 PATH。持久化实现仍放在 `data/repositories/local/`。PATH 按文件计数，向已有旧文件添加一个类不会自动多出一条 PATH，新增的导入和页面调用仍会单独检查。

模块名按 `^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$` 核对。扫描时按模块记下期望的同名入口，读取全部文件后再查入口是否存在。删除入口时定位到仍在使用该目录的首个文件，同一模块只报一次。入口如果既无顶层声明也无 `export`，单独报空入口。该检查不推断导出符号是否有效，也不按业务名维护白名单。新模块的职责与边界按[模块契约](../../lib/modules/README.md)评审。

### 引用分析为什么要等全部文件读完

假设一个 PR 只改了旧聚合文件 `services/all.dart`，新增一条导出。

```mermaid
flowchart LR
    A["providers/sync.dart"] -->|"原有 import"| B["services/all.dart"]
    B -->|"新增 export · R13"| C["pages/edit.dart"]
    A -.->|"R01 归在原始导入处"| C
```

1. [`_resolve`](rules.dart#L101) 将 `../pages/edit.dart` 和 `package:beecount/pages/edit.dart` 统一成 `lib/pages/edit.dart`。外部包保留包名，避免把其他库的 `pages/` 当成 App 页面。
2. `read` 在 `_links` 里保存全部边，在 `_outgoing` 里按源文件分组。条件导入与导出的默认路径、备用分支都会记录。`show` 和 `hide` 进入 `kind`，改别名 `as` 不改变依赖身份。带 URI 的 `part` 和 `part of` 也进入图。
3. [`Scan.check`](rules.dart#L828) 从每条边出发，始终把最初的源文件交给 [`_rule(from, to)`](rules.dart#L230)。Provider 引用聚合文件本身合法。继续走到页面时，源文件仍是 Provider，于是得到 R01。报告位置指向旧的导入行，目标显示 `lib/services/all.dart → export lib/pages/edit.dart`。排查时要看新改的导出。
4. 每条起始边都有自己的 `seen`，避免遇到循环导出时无限递归。`_rule` 返回阻断项时停止该分支。遇到 R03? 提示仍继续追踪，防止数据库类型文件再导出具体仓储。间接引用的历史身份保留沿途声明的可见范围。普通依赖只继续跟随导出。若聚合文件只在内部 `import` 页面，服务仍触发 R13，外层 Provider 不会因此获得同一条 R01。

还有两个重要的停止或继续条件。

- 跨模块到达合法公开入口时停止，入口自己的导出另行检查。外部深引其他模块的内部文件会触发 R07。领域文件更严格，只允许本域 `domain/` 与 [六个 Dart 标准库](rules.dart#L71)，越界优先报 R02。
- 业务模块引用仓储接口时，继续检查仓储的导入等所有边。接口再引入 `db.dart`、Drift 或本地实现可能触发 R03。普通页面导入 `db.dart` 也可能只用生成的值类型，单独记作 R03?。PART 只核对主库与分文件之间的直接关系，禁止跨层、跨模块或把领域文件拆到用例库。主库路径上的普通导出不继承分文件约束。

这里没有求解所有符号实际可见性。即使 `show` 限制了名称，依赖路径仍会参与判断。

## 3. 怎样辨认页面里的数据库调用

[`_CallChecks`](rules.dart#L273) 负责页面、AI 与自动化、待推开关的调用检查。本节先读 `lib/pages/` 的判断路径。它根据局部声明和表达式推断来源，不启动 Flutter、不连接数据库，也没有加载整个 App 做类型解析。

以下是搜索页调用的简化片段。读代码时可以跟着右侧注释看每一步的结果。

```dart
final BaseRepository repository;  // 字段声明，记录为 repository
// 在 applyTags 方法中
final repo = repository;          // 从初始化表达式继承来源
return repo is LocalRepository
    ? repo.db.transaction(run)    // 仓储的 db 推断为 database，命中 R04
    : run();
```

[`_origin`](rules.dart#L349) 会先去掉外层括号和非空断言，再按表达式形式识别来源。类字段先统一登记，方法在字段前声明、使用 `this.repository` 或导入前缀都能识别。函数类型内部的参数不参与外层变量绑定。检查器没有证明运行时一定走到条件的真分支。

| 来源 | 典型依据 |
|---|---|
| `manager` | 数据库的 `.managers` 表管理器，跟随筛选、排序等调用检查创建、更新和删除 |
| `database` | `BeeDatabase`、`read/watch(databaseProvider)`、已识别仓储的 `.db` |
| `repository` | `BaseRepository`、`LocalRepository`、`CategoryLibrary`、`read/watch(repositoryProvider)` |
| `other` | 其他明确类型、Map 或 List 字面量等 |
| `unknown` | 动态对象、未识别的方法返回值等 |

为兼容外部注入，没有本地声明的 `repo.db` 和 `repository.db` 也按数据库处理。若本地声明了同名对象，以局部绑定为准。

### 变量作用域与传参

[`visitNode`](rules.dart#L435) 用一组映射保存嵌套作用域。进入类、方法、代码块、循环、闭包或异常处理时压入一层，退出时移除。查找变量从内向外，内层即使来源未知也会遮住外层。

```dart
final store = ref.read(databaseProvider);
if (ok) {
  final copy = store;
  copy.customUpdate(sql);         // R04，copy 指向外层数据库
}
caches.forEach((store) {
  store.update(key, transform);   // 闭包参数遮住外层同名变量
});
store.delete(rows);               // R04，已离开闭包
```

同文件存在带参数的顶层函数时，[`scan`](rules.dart#L285) 先收集函数签名，再用第一遍遍历记录直接传入数据库的形参，第二遍才检查调用。[`_collectArguments`](rules.dart#L529) 按位置或具名参数对齐。这样 `save() → _persist(repo.db)` 中的 `_persist(store) { store.into(t); }` 可以命中。它只追踪一跳，不会沿任意跨文件调用链、重赋值或动态分派推导来源。

### 为什么有些调用只提示

[`_checkCall`](rules.dart#L679) 从 `realTarget` 取得接收者，包含级联调用。写方法清单为 `into`、`update`、`delete`、`batch`、`customInsert`、`customUpdate`、`customWriteReturning`、`customStatement`。

| 调用 | 已识别数据库 | 来源未知 | 已知为其他对象 |
|---|---|---|---|
| `transaction` | R04 | R04? | R04? |
| 清单中的写方法 | R04 | 接收者文字恰为 `db` 或 `database` 才报 R04? | 不报告 |
| 其他方法 | 不报告 | 不报告 | 不报告 |

事务也能保护一致性读取。遇到既有事务，先确认读写范围、失败回滚和快照要求，再考虑将其整体下移到仓储。直接移除事务可能让架构报告变好，同时破坏数据一致性。

### 同样的语法树还检查哪些操作

| 入口 | 可自动判断的范围 | 仍要复核的情况 |
|---|---|---|
| R03 页面 | `as LocalRepository` 以及带库前缀的同名强转，包含模式里的 `as` | 仅 `is` 判断、别名类型和隐藏在其他函数里的强转 |
| R05 本地仓储 | 导入、导出或聚合导出引入 `http`、`dio`、`web_socket_channel` | 依赖注入、回调及通过 `dart:io` 发起的网络访问。文件访问也使用 `dart:io`，不能整库禁用 |
| R06 自动化 | `lib/ai`、`lib/agent`、`lib/services/ai` 和 `lib/services/automation` 引入具体交易、账本、账户、预算或总仓储，或在已识别的数据库上用 `into/update/delete` 直接操作交易、账户、账本、预算和本地变更表 | 同形调用来源不明时提示。会话、识别任务和草稿允许独立存储。动态 SQL、授权结果和间接写入需要业务回归 |
| R08 公共包 | App 直接从两个展示包或 `agentcore` 的 `src/` 导入内部文件，包括包路径和仓库内相对路径 | 包自身对外有哪些依赖，由工作流另跑展示层和 Agent SDK 的边界测试 |
| R09 待推 | [九个交易与导入方法](rules.dart#L654)显式传入 `recordChanges: false` 时阻断新增。省略参数或传 `true` 不产生记录 | 变量和表达式进入 R09?。既有回放只保留原位置及次数，在同一个文件新增调用也要复核 |
| R11 批量备注 | 页面中带 `transactionIds` 的 `.replaceNotes`、交易页中对该方法的直接引用、`.replaceNotesAtomically` 以及 `.updateTransactionFields` 中未明确关闭的 `writeNote` | 不检查任意函数别名或动态调用。搜索页的[真实注入测试](../../test/widgets/v4_home_batch_entry_test.dart)另行确认只调用一次公开操作 |
| R15 原始交易仓储 | 在 `local/` 之外引入原始交易子仓储，或让该文件中的类及 `LocalTransactionRepository` 直接继承、实现 `TransactionRepository`、`BaseRepository`、`LocalRepository`。也检查 `TransactionRepository` 和 `LocalTransactionRepository` 成员直接声明的 `recordChanges` 参数。存量开关保留在 `LegacyTransactionWrites` | 按文件、类名和直接父类型判断，不能解析任意类型别名或多层继承 |
| R16 待推登记 | [ChangeTracker](../../lib/cloud/sync/change_tracker.dart) 文件以外的 `LocalChangesCompanion.insert` 调用和引用，以及向 `localChanges` 发出的 `into`、`insert`、`insertAll` 和可识别表管理器的创建操作 | 同一语句中构造与写表分别计数。查询、更新确认和清理可继续使用。动态 SQL、跨文件别名和事务范围由[仓储测试](../../test/repositories/repository_outbox_atomicity_test.dart)和评审补查 |

例如，`db.into(db.messages)` 可以用来记录 AI 会话，`db.into(db.transactions)` 会直接入账。R06 会检查第一项参数或表管理器的来源，包含局部初始化别名。R09 则关心写入的待推选项，特意将参数写入目标，避免旧调用只改一个布尔值就漏检。

### 公开入口也可以成环

[`_moduleComponents`](rules.dart#L154) 把每个业务模块视作一个顶点，只用跨模块的直接导入和导出建图。先按正向边深度优先遍历，记录完成顺序，再按相反顺序沿反向边遍历。能相互到达的模块会进入同一个强连通分量。两次遍历的成本与模块数和模块间依赖数之和成正比。

假设 `recording` 已经引用 `tags/tags.dart`。本次只给 `tags` 加入对 `recording/recording.dart` 的引用。两条引用都走公开入口，但它们一起形成了环。R07 会标出两条成环声明，包含那个没有修改过的文件。取消其中一条依赖就能让两处循环提示同时消失。

建图时同方向只留一条边。输出仍逐条检查原始声明，沿用真实文件、导入方式和目标。旧环里再复制一次导入仍属新增。已有更具体的领域越界、跨层分文件或深引诊断时，不再叠加同一次循环诊断。

### 逐个关闭旧入口

把本版规则应用到迁移前的搜索页，R11 会分别记录页面调用旧绑定、旧绑定逐笔写备注两处。迁移提交移除两处，分类和标签继续使用的两个 R04 仍原样计数。目标分支采用本版之后，重新放回任一旧调用都会新增阻断。原绑定只为目标分支的历史测试保留转发。

### 限制服务和旧工具的新增依赖

[服务](../../lib/services/README.md)允许按能力新增文件。`PATH` 对 `lib/services/<能力>/` 的首级目录使用与模块相同的名称检查，服务不需要同名导出。[旧工具](../../lib/utils/README.md)仍由 PATH 限制新增文件。两者的存量路径都和目标分支逐个比较。

[`_entryRule`](rules.dart#L191) 处理导入、导出及条件分支。R13、R14 的记录不会提前结束遍历。例如页面已经导入 `utils/old.dart`，旧工具这次新增转发本地仓储。页面对旧工具的引用没有增加，但工具引入存储触发 R14，页面经转发取得具体仓储触发 R03。命中更具体的 R01、R02、R03、R06 等阻断时，同一条路径不重复报告 R13、R14。`part` 仍由 PART 等原规则检查。

- R13 检查服务对页面、App 入口和装配、Provider、Riverpod、总仓储与本地仓储实现的依赖。从服务进入 Provider 层时记录一次。Provider 内部收拢导出时不会把它的每个下游文件都计成服务新增依赖。
- R14 检查新增的旧工具导入和导出路径。反向也检查旧工具引入 R13 所限的依赖，以及服务、数据、云端、Drift、`dart:io` 和 R05 覆盖的网络包。外部包的同名目录不算 App 的 `utils/`。
- 检查器按声明和导出路径计数，无法识别所有第三方 SDK 的副作用，也无法从未变化的导入判断是否新增了业务调用。旧文件内的业务逻辑仍需对照契约评审。

## 4. 为什么两个同名调用不能互相抵消

[`extra`](rules.dart#L42) 用四元组 `(rule, file, symbol, target)` 作键，为基准中的每个键记录出现次数。遍历候选时，有剩余次数就扣一次，否则把该项加入新增列表。把参数交换再跑一次，得到移除列表。

回到开头的搜索页。两个 R04 的文件与目标完全相同，但 `TransactionBatchBinding.applyTags` 和 `TransactionBatchBinding._edit` 各有自己的 1 次记录。在前者多写一次、后者少写一次，会得到新增 1 和移除 1。新增仍然阻断。

以下四次试验都从同一份搜索页源码单独出发，在内存中修改文本并重跑 `Scan` 与 `extra`。没有执行事务。

| 唯一改动 | 新增 | 移除 | 原因 |
|---|---:|---:|---|
| 在文件开头插入注释 | 0 | 0 | 行号只用于定位 |
| 在 `applyTags` 多调用一次同样的事务 | 1 | 0 | 同一键出现两次，基准只有一次 |
| 将 `_edit` 改名为 `_edit2` | 1 | 1 | 所属符号改变，原记录不能沿用 |
| 将 `transaction(run)` 改成 `transaction(() => run())` | 0 | 0 | R04 不把事务参数写入键 |

当多个完全相同的调用并存时，报告会指向匹配次数耗尽后的那一次。它能说明多了几次，未必能指出开发者复制的是哪一行。另一个容易忽略的情况是 R04? 变为 R04。规则编号也在键中，因此会移除一个提示并新增一个阻断项。

[`blocks`](rules.dart#L39) 将以 `?` 结尾的规则标为提示。只要新增列表中有阻断项，进程就返回 1。只有提示、只有移除或没有变化都返回 0。读取、解析或清单校验失败返回 2，参数数量不合法返回 64。[`_report`](check.dart#L115) 在终端打印完整明细，Actions 摘要最多展示前 30 行。

## 5. 自己复现一次

先按 [README](README.md) 安装检查器依赖。在仓库根目录运行以下命令。实验在临时 Git 仓库中创建三个短文件，退出时只清理该临时目录。示例只需通过语法解析。

```sh
(
  set -eu
  checker="$PWD/tool/architecture/check.dart"
  sandbox=$(mktemp -d)
  trap 'rm -rf "$sandbox"' EXIT
  cd "$sandbox"
  git init -q
  mkdir -p lib/providers lib/services
  echo 'void main() {}' > lib/main.dart
  echo "import '../services/all.dart';" > lib/providers/sync.dart
  echo '// 聚合入口' > lib/services/all.dart
  git add lib
  git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm base
  dart "$checker" HEAD
  echo "export '../pages/edit.dart';" > lib/services/all.dart
  code=0
  dart "$checker" HEAD || code=$?
  test "$code" -eq 1
  dart "$checker" HEAD HEAD
)
```

第一次工作区与提交一致，退出 0。第二次只改聚合文件，预期看到以下关键信息。最后一次显式传入两个提交，忽略未提交的改动，退出 0。

```text
App 架构 · 拦截 2 · 提示 0 · 移除 0
拦截 R01  lib/providers/sync.dart:1  import → lib/services/all.dart → export lib/pages/edit.dart
拦截 R13  lib/services/all.dart:1  export → lib/pages/edit.dart
```

示例省略了摘要中的版本和处理建议。即使没有创建目标页面，引用路径已足够判断依赖方向。目标是否真的存在、代码是否能编译，需要另外运行项目分析和测试。

## 6. 改规则的人需要验证什么

- **先写反例。** 在 [规则测试](rules_test.dart#L33) 用两份内存源码说明允许、阻断、提示、清理与复发。新增硬规则还要在独立的 `requiredBlocks` 中声明，至少有一条仅命中它的测试。修改比较键时加入等量替换和复制案例。
- **变更文件读取或退出码时跑真实 Git。** [命令测试](check_test.dart#L47) 在临时仓库验证原始对象、忽略文件、改名、漏扫、语法错误和 Actions 摘要。只跑内存规则测试覆盖不到这里。
- **核对规则版本。** [工作流](../../.github/workflows/app-architecture.yml#L65) 用 Git 差异判断检查器或工作流自身是否变化。正常情况下先用目标分支的同一版规则扫描两端，工具有变化再用候选版各扫一次。首次引入时目标分支没有这两项，才直接用候选版。每次对比的两端都使用相同规则。
- **保护历史预期（R10）。** 这是工作流和自测共同执行的约束。它没有对应的 Dart 导入诊断。工作流自身仍需独立审查。修改过的财务用例要用[目标分支原预期](../financial/README.md)再检验一次候选 App。
- **单独验证业务结果。** 既有事务内改金额、改待推参数或改变异常处理，四元组可以完全不变。应在业务测试中固定输入和预期，注入失败，再读回交易与待推记录。架构检查通过只能说明没有检测到新增阻断项。
