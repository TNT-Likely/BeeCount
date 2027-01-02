# 从一笔页面事务读懂架构检查器

[运行与排障](README.md) · [目录与依赖约束](../../docs/architecture/app-structure.md) · [命令入口](check.dart#L131) · [规则入口](rules.dart#L445)

搜索页的 [`applyTags`](../../lib/pages/transaction/search/bindings/transaction_batch.dart#L42) 和 [`_edit`](../../lib/pages/transaction/search/bindings/transaction_batch.dart#L131) 都会调用 `repo.db.transaction(run)`。两处都能被识别为 R04。为什么改一行注释能通过，复制一行事务会失败，把 `_edit` 改名也可能失败？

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

[`Scan.read`](rules.dart#L451) 在一个文件中做三件事。先按路径检查归属，然后用 `analyzer.parseString` 构造语法树，最后收集依赖指令。页面还会走一次调用分析。语法解析失败会中断检查。注释和字符串中的 `db.transaction(...)` 不会变成方法调用。

[`Edge` 和 `Finding`](rules.dart#L20) 都是 Dart 记录。前者描述一条引用，后者描述一次命中。合法引用也要先记下来，因为下游文件可能重新导出不允许的依赖。

| 字段 | PATH 目录问题 | R01 反向引用示例 | R04 页面事务示例 |
|---|---|---|---|
| `file` | 新文件的路径 | 发起导入的 Provider 文件 | 搜索页的绑定文件 |
| `symbol` | `file` | `import show aiProviderListRefreshProvider` | `TransactionBatchBinding.applyTags` |
| `target` | 同一文件的路径 | 归一化后的页面路径 | `repo.db.transaction` |
| `line` | 1 | 导入 URI 所在行 | 方法名所在行 |

[`_allowedPath`](rules.dart#L70) 分别处理根文件、`app/`、`modules/` 和普通顶层目录。比如 `modules/recording/recording.dart` 是公开入口，`modules/recording/domain/amount.dart` 是领域文件，`modules/recording/infrastructure/db.dart` 会命中 PATH。持久化实现仍放在 `data/repositories/local/`。PATH 按文件计数，向已有旧文件添加一个类不会自动多出一条 PATH，新增的导入和页面调用仍会单独检查。

### 引用分析为什么要等全部文件读完

假设一个 PR 只改了聚合文件 `services/all.dart`，新增一条导出。

```mermaid
flowchart LR
    A["providers/sync.dart"] -->|"原有 import"| B["services/all.dart"]
    B -->|"新增 export"| C["pages/edit.dart"]
    A -.->|"R01 归在原始导入处"| C
```

1. [`_resolve`](rules.dart#L85) 将 `../pages/edit.dart` 和 `package:beecount/pages/edit.dart` 统一成 `lib/pages/edit.dart`。外部包保留包名，避免把其他库的 `pages/` 当成 App 页面。
2. `read` 在 `_links` 里保存全部边，在 `_outgoing` 里按源文件分组。条件导入与导出的默认路径、备用分支都会记录。`show` 和 `hide` 进入 `kind`，改别名 `as` 不改变依赖身份。带 URI 的 `part` 和 `part of` 也进入图。
3. [`Scan.check`](rules.dart#L492) 从每条边出发，始终把最初的源文件交给 [`_rule(from, to)`](rules.dart#L116)。Provider 引用聚合文件本身合法。继续走到页面时，源文件仍是 Provider，于是得到 R01。报告位置指向旧的导入行，目标显示 `lib/services/all.dart → export lib/pages/edit.dart`。排查时要看新改的导出。
4. 每条起始边都有自己的 `seen`，避免遇到循环导出时无限递归。阻断规则命中后停止该分支。遇到 R03? 提示仍继续追踪，防止数据库类型文件再导出具体仓储。间接引用的历史身份保留沿途声明的可见范围。普通依赖只继续跟随导出。若聚合文件只在内部 `import` 页面，外层 Provider 不会因此获得同一条 R01。

还有两个重要的停止或继续条件。

- 跨模块到达合法公开入口时停止，入口自己的导出另行检查。外部深引其他模块的内部文件会触发 R07。领域文件更严格，只允许本域 `domain/` 与 [六个 Dart 标准库](rules.dart#L61)，越界优先报 R02。
- 业务模块引用仓储接口时，继续检查仓储的导入等所有边。接口再引入 `db.dart`、Drift 或本地实现可能触发 R03。普通页面导入 `db.dart` 也可能只用生成的值类型，单独记作 R03?。PART 只核对主库与分文件之间的直接关系，禁止跨层、跨模块或把领域文件拆到用例库。主库路径上的普通导出不继承分文件约束。

这里没有求解所有符号实际可见性。即使 `show` 限制了名称，依赖路径仍会参与判断。

## 3. 怎样辨认页面里的数据库调用

[`_PageCalls`](rules.dart#L143) 只访问 `lib/pages/` 的语法树。它根据局部声明和表达式推断来源，不启动 Flutter、不连接数据库，也没有加载整个 App 做类型解析。

以下是搜索页调用的简化片段。读代码时可以跟着右侧注释看每一步的结果。

```dart
final BaseRepository repository;  // 字段声明，记录为 repository
// 在 applyTags 方法中
final repo = repository;          // 从初始化表达式继承来源
return repo is LocalRepository
    ? repo.db.transaction(run)    // 仓储的 db 推断为 database，命中 R04
    : run();
```

[`_origin`](rules.dart#L196) 会先去掉外层括号和非空断言，再按表达式形式识别来源。类字段先统一登记，方法在字段前声明、使用 `this.repository` 或导入前缀都能识别。函数类型内部的参数不参与外层变量绑定。检查器没有证明运行时一定走到条件的真分支。

| 来源 | 典型依据 |
|---|---|
| `manager` | 数据库的 `.managers` 表管理器，跟随筛选、排序等调用检查创建、更新和删除 |
| `database` | `BeeDatabase`、`read/watch(databaseProvider)`、已识别仓储的 `.db` |
| `repository` | `BaseRepository`、`LocalRepository`、`CategoryLibrary`、`read/watch(repositoryProvider)` |
| `other` | 其他明确类型、Map 或 List 字面量等 |
| `unknown` | 动态对象、未识别的方法返回值等 |

为兼容外部注入，没有本地声明的 `repo.db` 和 `repository.db` 也按数据库处理。若本地声明了同名对象，以局部绑定为准。

### 变量作用域与传参

[`visitNode`](rules.dart#L282) 用一组映射保存嵌套作用域。进入类、方法、代码块、循环、闭包或异常处理时压入一层，退出时移除。查找变量从内向外，内层即使来源未知也会遮住外层。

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

同文件存在带参数的顶层函数时，[`scan`](rules.dart#L155) 先收集函数签名，再用第一遍遍历记录直接传入数据库的形参，第二遍才检查调用。[`_collectArguments`](rules.dart#L356) 按位置或具名参数对齐。这样 `save() → _persist(repo.db)` 中的 `_persist(store) { store.into(t); }` 可以命中。它只追踪一跳，不会沿任意跨文件调用链、重赋值或动态分派推导来源。

### 为什么有些调用只提示

[`_checkCall`](rules.dart#L388) 从 `realTarget` 取得接收者，包含级联调用。写方法清单为 `into`、`update`、`delete`、`batch`、`customInsert`、`customUpdate`、`customWriteReturning`、`customStatement`。

| 调用 | 已识别数据库 | 来源未知 | 已知为其他对象 |
|---|---|---|---|
| `transaction` | R04 | R04? | R04? |
| 清单中的写方法 | R04 | 接收者文字恰为 `db` 或 `database` 才报 R04? | 不报告 |
| 其他方法 | 不报告 | 不报告 | 不报告 |

事务也能保护一致性读取。遇到既有事务，先确认读写范围、失败回滚和快照要求，再考虑将其整体下移到仓储。直接移除事务可能让架构报告变好，同时破坏数据一致性。

## 4. 为什么两个同名调用不能互相抵消

[`extra`](rules.dart#L31) 用四元组 `(rule, file, symbol, target)` 作键，为基准中的每个键记录出现次数。遍历候选时，有剩余次数就扣一次，否则把该项加入新增列表。把参数交换再跑一次，得到移除列表。

回到开头的搜索页。两个 R04 的文件与目标完全相同，但 `TransactionBatchBinding.applyTags` 和 `TransactionBatchBinding._edit` 各有自己的 1 次记录。在前者多写一次、后者少写一次，会得到新增 1 和移除 1。新增仍然阻断。

以下四次试验都从同一份搜索页源码单独出发，在内存中修改文本并重跑 `Scan` 与 `extra`。没有执行事务。

| 唯一改动 | 新增 | 移除 | 原因 |
|---|---:|---:|---|
| 在文件开头插入注释 | 0 | 0 | 行号只用于定位 |
| 在 `applyTags` 多调用一次同样的事务 | 1 | 0 | 同一键出现两次，基准只有一次 |
| 将 `_edit` 改名为 `_edit2` | 1 | 1 | 所属符号改变，原记录不能沿用 |
| 将 `transaction(run)` 改成 `transaction(() => run())` | 0 | 0 | 调用参数不参与键的构造 |

当多个完全相同的调用并存时，报告会指向匹配次数耗尽后的那一次。它能说明多了几次，未必能指出开发者复制的是哪一行。另一个容易忽略的情况是 R04? 变为 R04。规则编号也在键中，因此会移除一个提示并新增一个阻断项。

[`blocks`](rules.dart#L28) 将以 `?` 结尾的规则标为提示。只要新增列表中有阻断项，进程就返回 1。只有提示、只有移除或没有变化都返回 0。读取、解析或清单校验失败返回 2，参数数量不合法返回 64。[`_report`](check.dart#L115) 在终端打印完整明细，Actions 摘要最多展示前 30 行。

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
App 架构 · 拦截 1 · 提示 0 · 移除 0
拦截 R01  lib/providers/sync.dart:1  import → lib/services/all.dart → export lib/pages/edit.dart
```

示例省略了摘要中的版本和处理建议。即使没有创建目标页面，引用路径已足够判断依赖方向。目标是否真的存在、代码是否能编译，需要另外运行项目分析和测试。

## 6. 改规则的人需要验证什么

- **先写反例。** 在 [规则测试](rules_test.dart#L16) 用两份内存源码说明允许、阻断、提示、清理与复发。新增硬规则还要在独立的 `requiredBlocks` 中声明，至少有一条仅命中它的测试。修改比较键时加入等量替换和复制案例。
- **变更文件读取或退出码时跑真实 Git。** [命令测试](check_test.dart#L47) 在临时仓库验证原始对象、忽略文件、改名、漏扫、语法错误和 Actions 摘要。只跑内存规则测试覆盖不到这里。
- **核对规则版本。** [工作流](../../.github/workflows/app-architecture.yml#L71) 用 Git 差异判断检查器或工作流自身是否变化。正常情况下先用目标分支的同一版规则扫描两端，工具有变化再用候选版各扫一次。首次引入时目标分支没有这两项，才直接用候选版。每次对比的两端都使用相同规则。
- **单独验证业务结果。** 既有事务内改金额、改待推参数或改变异常处理，四元组可以完全不变。应在业务测试中固定输入和预期，注入失败，再读回交易与待推记录。架构检查通过只能说明没有检测到新增阻断项。
