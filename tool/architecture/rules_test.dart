import 'rules.dart';

List<Finding> read(Map<String, String> files) {
  final scan = Scan();
  files.forEach(scan.read);
  scan.check();
  return scan.findings;
}

int passed = 0;
final failures = <String>[];
// 预期独立于被测规则。删除检测、改成仅提示或删掉唯一反例都应使自测失败。
const requiredBlocks = {'PATH', 'PART', 'R01', 'R02', 'R03', 'R04', 'R07'};
final verifiedBlocks = <String>{};

void check(String name, Map<String, String> before, Map<String, String> after,
    List<String> added,
    {int removed = 0, bool? failed}) {
  final base = read(before), incoming = read(after);
  final more = extra(base, incoming), less = extra(incoming, base);
  final actual = more.map((e) => e.rule).toList()..sort();
  if (actual.join(',') != (added..sort()).join(',') ||
      more.any((f) => !guidance.containsKey(f.rule) || f.line < 1) ||
      more.any((f) => blocks(f) != requiredBlocks.contains(f.rule)) ||
      less.length != removed ||
      more.any(blocks) != (failed ?? added.isNotEmpty)) {
    failures.add('$name 预期 $added，实际新增 $more 移除 $less');
    return;
  }
  if (more.length == 1 && blocks(more.single)) {
    verifiedBlocks.add(more.single.rule);
  }
  print('通过 $name');
  passed++;
}

void main() {
  const provider = 'lib/providers/sync.dart';
  const page = 'lib/pages/edit.dart';
  const use = "import '../pages/edit.dart';";
  const base = {provider: use};
  const tx = 'void save() { db.transaction(write); }';
  check('无关改动保留旧依赖', base, {provider: '// text\n$use\nvoid f(){}'}, []);
  check('清理后基准立即减少', base, {provider: ''}, [], removed: 1);
  check('清掉后再引入', {provider: ''}, base, ['R01']);
  check('旧文件增加导入', base, {provider: "$use\nimport '../pages/list.dart';"},
      ['R01']);
  check('同文件复制同一次依赖', base, {provider: '$use\n$use'}, ['R01']);
  check('换文件抵消无效', base, {'lib/providers/copy.dart': use}, ['R01'], removed: 1);
  check(
      '同文件替换目标总数不变', base, {provider: "import '../pages/other.dart';"}, ['R01'],
      removed: 1);
  check('扩大旧导入的可见范围', {provider: "import '../pages/edit.dart' show refresh;"},
      base, ['R01'],
      removed: 1);
  check(
      '按 URI 规范化',
      base,
      {provider: "import 'package:beecount/pages/../pages/edit.dart' as ui;"},
      []);
  check('包名和别名', {},
      {provider: "import 'package:beecount/pages/edit.dart' as ui;"}, ['R01']);
  check('包路径转义', {}, {provider: "import 'package:beecount/%70ages/edit.dart';"},
      ['R01']);
  check('其他包同名目录不误报', {},
      {provider: "import 'package:reader/pages/edit.dart';"}, []);
  check(
      '条件导入备用实现',
      {},
      {provider: "import 'ok.dart' if (dart.library.io) '../pages/edit.dart';"},
      ['R01']);
  check('重新导出', {}, {provider: "export '../pages/edit.dart';"}, ['R01']);
  check('根导出经聚合文件的条件分支', {}, {
    'lib/providers.dart': "export 'services/all.dart';",
    'lib/services/all.dart':
        "export 'ok.dart' if (dart.library.io) '../pages/edit.dart';",
  }, [
    'R01'
  ]);
  check('聚合文件新增间接依赖', {
    provider: "import '../services/b.dart';"
  }, {
    provider: "import '../services/b.dart';",
    'lib/services/b.dart': "export '../pages/edit.dart';"
  }, [
    'R01'
  ]);
  check('旧数据库类型提示后继续核验新增具体实现', {
    page: "import '../data/db.dart';",
  }, {
    page: "import '../data/db.dart';",
    'lib/data/db.dart':
        "export 'repositories/local/local_tag_repository.dart';",
  }, [
    'R03'
  ]);
  for (final file in [
    'lib/cloud/sync/sync_providers.dart',
    'lib/services/ai/task_center/ai_task_providers.dart'
  ]) {
    check('独立 Provider 入口 $file', {}, {
      file: "import 'package:beecount/pages/edit.dart';",
    }, [
      'R01'
    ]);
  }
  const bridge = 'lib/services/bridge.dart';
  const entry = "import '../services/bridge.dart';";
  check(
      '扩大中间导出的可见范围',
      {provider: entry, bridge: "export '../pages/edit.dart' show oldValue;"},
      {
        provider: entry,
        bridge: "export '../pages/edit.dart' show oldValue, newValue;"
      },
      ['R01'],
      removed: 1);
  check('同层 part 不会因主库的合法导出误判跨层', {}, {
    page: "export '../providers.dart' show value; part 'bindings/save.dart';",
    'lib/pages/bindings/save.dart': "part of '../edit.dart';",
  }, []);
  check('具名 part of 不能把领域规则并入用例库', {}, {
    'lib/modules/tags/application/save.dart':
        "library tags; part '../domain/value.dart';",
    'lib/modules/tags/domain/value.dart': 'part of tags;',
  }, [
    'PART'
  ]);
  check('递归导出终止', {}, {
    provider: "import '../services/a.dart';",
    'lib/services/a.dart': "export 'b.dart';",
    'lib/services/b.dart': "export 'a.dart';export '../pages/edit.dart';"
  }, [
    'R01'
  ]);
  check('跨界 part', {}, {provider: "part '../pages/edit.dart';"}, ['R01']);
  check('同层 part 与 part of', {}, {
    page: "part 'bindings/save.dart';",
    'lib/pages/bindings/save.dart': "part of '../edit.dart';",
  }, []);
  check('跨层 part of', {},
      {'lib/services/save.dart': "part of '../pages/edit.dart';"}, ['PART']);
  check('不能把另一个模块的公开入口用作 part', {}, {
    'lib/modules/tags/application/edit.dart':
        "part '../../recording/recording.dart';",
  }, [
    'PART'
  ]);
  check('新顶层目录', {}, {'lib/misc/new.dart': ''}, ['PATH']);
  check('旧目录的历史文件未增加', {'lib/utils/old.dart': ''},
      {'lib/utils/old.dart': '// old'}, []);
  check('向兼容目录新增文件', {}, {'lib/widgets/new.dart': ''}, ['PATH']);
  for (final path in ['utils/new', 'models/new', 'app/misc/new', 'feature']) {
    check('限制新增 lib/$path.dart', {}, {'lib/$path.dart': ''}, ['PATH']);
  }
  check('允许已有入口及按职责拆分的应用代码', {}, {
    'lib/main.dart': '',
    'lib/app/bootstrap/start.dart': '',
    'lib/app/composition/recording.dart': '',
    'lib/app/routes/deep_link.dart': '',
  }, []);
  check('桌面小组件仍合法', {}, {'lib/widget/next.dart': ''}, []);
  check('拒绝第二套存储目录', {}, {'lib/modules/recording/infrastructure/db.dart': ''},
      ['PATH']);
  check('模块纯计算合法', {},
      {'lib/modules/recording/domain/value.dart': "import 'dart:math';"}, []);
  check('领域代码拿 UI', {}, {
    'lib/modules/recording/domain/r.dart':
        "import 'package:flutter/material.dart';"
  }, [
    'R02'
  ]);
  check('领域禁止平台 I/O', {},
      {'lib/modules/tags/domain/value.dart': "import 'dart:io';"}, ['R02']);
  check('业务操作拿具体仓储', {}, {
    'lib/modules/recording/application/save.dart':
        "import 'package:beecount/data/repositories/local/local_repository.dart';"
  }, [
    'R03'
  ]);
  const command = 'lib/modules/recording/application/save.dart';
  const reader = 'lib/data/repositories/reader.dart';
  const useReader = "import '../../../data/repositories/reader.dart';";
  check('用例依赖的窄接口不能泄漏数据库', {}, {
    command: useReader,
    reader: "import '../db.dart'; abstract class Reader { Ledger read(); }",
  }, [
    'R03'
  ]);
  check('用例可依赖纯 Dart 窄接口', {}, {
    command: useReader,
    reader:
        "import 'dart:async'; abstract class Reader { Future<int> read(); }",
  }, []);
  check('窄接口经其他接口引入本地实现', {}, {
    command: useReader,
    reader: "import 'helper.dart';",
    'lib/data/repositories/helper.dart': "import 'local/writer.dart';",
  }, [
    'R03'
  ]);
  check('用例可用同域规则与窄接口', {}, {
    command: "import '../domain/value.dart';"
        "import '../../../data/repositories/note_writer.dart';"
  }, []);
  check('领域禁止依赖同域用例', {}, {
    'lib/modules/recording/domain/value.dart':
        "import '../application/save.dart';"
  }, [
    'R02'
  ]);
  check('聚合文件转出本地仓储', {}, {
    page: "import '../services/all.dart';",
    'lib/services/all.dart': "export '../data/repositories/local/r.dart';",
  }, [
    'R03'
  ]);
  check('页面导入生成类型单列', {}, {page: "import '../data/db.dart' show Category;"},
      ['R03?'],
      failed: false);
  check('页面导入数据库文件待复核', {}, {page: "import '../data/db.dart';"}, ['R03?'],
      failed: false);
  check('页面拿具体写入实现', {}, {page: "import '../data/repositories/local/r.dart';"},
      ['R03']);
  check('页面拿总仓储', {},
      {page: "import '../data/repositories/base_repository.dart';"}, ['R03']);
  check(
      '页面直接拿 Drift', {}, {page: "import 'package:drift/drift.dart';"}, ['R03']);
  check('分享适配放到页面共享目录', {}, {
    'lib/pages/shared/sharing/share_origin.dart':
        "import 'package:flutter/widgets.dart';"
  }, []);
  check('仓储反向导入用例', {}, {
    'lib/data/repositories/local/r.dart':
        "import '../../../modules/recording/recording.dart';"
  }, [
    'R03'
  ]);
  check('模块间走公开入口', {}, {
    'lib/modules/tags/application/task.dart':
        "import '../../recording/recording.dart';",
    'lib/modules/recording/recording.dart': "export 'domain/value.dart';"
  }, []);
  check('跨模块深引', {}, {
    'lib/modules/tags/application/task.dart':
        "import '../../recording/domain/value.dart';"
  }, [
    'R07'
  ]);
  check('外部页面深引模块内部文件', {},
      {page: "import '../modules/recording/application/save.dart';"}, ['R07']);
  check('事务换行和注释', {page: tx},
      {page: '// ok\nvoid save(){db . transaction(write);}'}, []);
  const direct = 'void save() { repo.db.transaction(write); }';
  check('声明局部变量后仍识别 Provider 数据库写入', {}, {
    page:
        'void f() { final store = ref.read(databaseProvider); store.into(t); }',
  }, [
    'R04'
  ]);
  check('局部变量来自普通缓存不误报', {}, {
    page: 'void f() { final cache = readCache(); cache.update(value); }',
  }, []);
  _databaseScopeCases(page);
  _writeRegressionCases(page);
  check('跨类同名方法不能共享历史次数', {page: 'class A { $direct }'},
      {page: 'class B { $direct }'}, ['R04'],
      removed: 1);
  check('旧方法内新增直接写表', {
    page: direct
  }, {
    page: 'void save() { repo.db.transaction(write); repo.db.into(table); }'
  }, [
    'R04'
  ]);
  check('Provider 事务与级联写入', {}, {
    page: 'void f() {ref.read(databaseProvider).transaction(run);'
        'ref.watch(databaseProvider)..customUpdate(sql);}'
  }, [
    'R04',
    'R04'
  ]);
  check('接收者括号不改变旧事务身份', {page: direct},
      {page: 'void save() { (repo.db).transaction(write); }'}, []);
  check('接收者非空断言不绕过写入限制', {}, {page: 'void f() {repo.db!.delete(rows);}'},
      ['R04']);
  check(
      '未确认类型时仅提示',
      {},
      {page: 'void f() {database.customStatement(sql); bus.transaction(run);}'},
      ['R04?', 'R04?'],
      failed: false);
  check('无关对象同名方法不误报', {},
      {page: 'void f() {cache.update(key); controller.delete(row);}'}, []);
  check('仓储内可开事务', {}, {'lib/data/repositories/local/r.dart': direct}, []);
  check(
      '同一旧方法内复制事务',
      {page: tx},
      {page: 'void save(){db.transaction(write);db.transaction(write);}'},
      ['R04?'],
      failed: false);
  check('删一处换到另一个方法', {page: tx},
      {page: 'void other(){db.transaction(write);}'}, ['R04?'],
      removed: 1, failed: false);
  check('旧文件中新增泛型事务', {page: tx},
      {page: '$tx\nvoid x(){ ref.read(db).transaction<int>(op); }'}, ['R04?'],
      failed: false);
  check('注释与字符串不计', {},
      {page: "// db.transaction(f);\nconst s = 'db.transaction(f);';"}, []);
  var rejected = false;
  try {
    read({page: 'void missing('});
  } on ArgumentError {
    rejected = true;
  }
  if (!rejected) throw StateError('无法解析时不得静默通过');
  print('通过 无法解析时退出');
  final missing = requiredBlocks.difference(verifiedBlocks);
  if (missing.isNotEmpty) failures.add('缺少独立的拦截反例 $missing');
  if (failures.isNotEmpty) throw StateError(failures.join('\n'));
  print('共 ${passed + 1} 项');
}

void _databaseScopeCases(String page) {
  const binding = 'final store = ref.read(databaseProvider);';
  void scope(String name, String body, List<String> expected) {
    check(name, {}, {page: 'void save() { $binding $body }'}, expected);
  }

  scope('条件块访问外层数据库', 'if (ok) { store.customUpdate(sql); }', ['R04']);
  scope('循环体访问外层数据库', 'for (final row in rows) { store.into(t); }', ['R04']);
  scope('闭包捕获外层数据库', 'run(() { store.delete(rows); });', ['R04']);
  scope('别名链指向数据库', 'final next = store; final last = next; last.batch(fn);',
      ['R04']);
  scope('局部 Map 遮蔽数据库', '''
    if (ok) {
      final store = <String, int>{};
      store.update(key, change);
    }
  ''', []);
  scope('循环变量遮蔽数据库', 'for (final store in caches) { store.update(key); }', []);
  scope('闭包参数遮蔽数据库', 'caches.forEach((store) { store.delete(key); });', []);
  scope('退出遮蔽作用域后恢复外层数据库', '''
    if (ok) { final store = readCache(); store.update(key); }
    store.customInsert(sql);
  ''', ['R04']);
  check('Map 字段 db 的 update 不属于写表', {}, {
    page: '''
      class State { final db = <String, int>{}; }
      void save(State state) { state.db.update(key, change); }
    ''',
  }, []);
  check('局部 Map 叫 db 或 database 不属于写表', {}, {
    page: '''
      void save() {
        final db = <String, int>{};
        final Map<String, int> database = {};
        db.update(key, change);
        database.update(key, change);
      }
    ''',
  }, []);
  check('缓存同名方法不属于写表', {}, {
    page:
        'void save(Cache cache) {cache.batch(fn); cache.customUpdate(value);}',
  }, []);
  check('无法判断接收者的事务只提示', {},
      {page: 'void save(store) {store.transaction(fn);}'}, ['R04?'],
      failed: false);
  check('显式数据库参数', {}, {page: 'void save(BeeDatabase store) {store.into(t);}'},
      ['R04']);
  const helper = 'void _persist(store) {store.into(t);}';
  check('同文件私有函数接收数据库', {}, {page: 'void save() {_persist(repo.db);} $helper'},
      ['R04']);
  check('同文件私有函数接收普通对象', {}, {page: 'void save() {_persist(cache);} $helper'},
      []);
  check('具名参数不依赖声明次序', {}, {
    page: '''
      void _persist({required store}) {if (ok) {store.batch(write);}}
      void save() {var local = ref.watch(databaseProvider); _persist(store: local);}
    ''',
  }, [
    'R04'
  ]);
  check('声明为普通类型的同名 repo.db 不拦截', {}, {
    page: 'void show(DisplayState repo) {repo.db.update(key, f);}',
  }, []);
  check('局部变量 repo 的名字不能把 Map 变成数据库', {}, {
    page: 'void show() {final repo = DisplayState(); repo.db.update(key, f);}',
  }, []);
  check('仓储改名后仍按来源识别写入', {}, {
    page:
        'void save() {final data = ref.read(repositoryProvider); data.db.into(rows);}',
  }, [
    'R04'
  ]);
  check('Map 构造器与数据库同名', {}, {
    page: 'void show() {var db = Map<String, int>(); db.update(key, f);}',
  }, []);
  scope('异常参数遮蔽外层数据源', '''
    try { saveDraft(); } catch (store) { store.delete(key); }
    store.into(rows);
  ''', ['R04']);
}

void _writeRegressionCases(String page) {
  void probe(String name, String source, [List<String> rules = const ['R04']]) {
    check(name, {}, {page: source}, rules.toList());
  }

  probe('自定义 SQL 返回写入行',
      'void f() {ref.read(databaseProvider).customWriteReturning(sql);}');
  probe('有导入前缀的 Provider', """
    import '../providers.dart' as p;
    void f() {ref.watch(p.databaseProvider).customUpdate(sql);}
  """);
  probe('仓储 Provider 前缀别名', """
    import '../providers.dart' as p;
    void f() {ref.read(p.repositoryProvider).db.into(rows);}
  """);
  probe('普通对象的同名属性不算 Provider',
      'void f(Cache p) {ref.watch(p.databaseProvider).update(key);}', []);
  probe('表管理器链式过滤后删除', '''
    void f() {
      ref.read(databaseProvider).managers.transactions.filter((t) => t.id.equals(1)).delete();
    }
  ''');
  probe('表管理器别名与写入', '''
    void f(BeeDatabase db) {
      final accounts = db.managers.accounts;
      accounts.createReturning(fn);
      accounts.filter(fn).limit(1).update(fn);
      accounts.bulkReplace(rows);
    }
  ''', ['R04', 'R04', 'R04']);
  probe('表管理器只读和同名缓存不误报', '''
    void f(BeeDatabase db, Cache cache) {
      db.managers.accounts.filter(fn).get();
      cache.managers.accounts.delete();
    }
  ''', []);
  probe('方法后的仓储字段与 this 引用', '''
    class Page {
      void save() {
        final repo = this.repository;
        repo.db.customStatement(sql);
        repository.db.delete(rows);
      }
      final BaseRepository repository;
    }
  ''', ['R04', 'R04']);
  probe('后声明的 getter 保留仓储类型', """
    class Page {
      void save() {this.repository.db.delete(rows);}
      BaseRepository get repository => load();
    }
  """);
  probe('this 引用字段且局部参数同名', '''
    class Page {
      void save(Map store) {
        this.store.update(rows);
        store.update(key, change);
      }
      final BeeDatabase store;
    }
  ''');
  probe('后声明的普通字段遮蔽外层仓储', '''
    final BaseRepository repo = load();
    class Page {
      void save() {repo.db.update(key, change);}
      final Cache repo;
    }
  ''', []);
  probe('函数类型中的参数不能覆盖数据库', '''
    void save(BeeDatabase store, void Function(int store) cb) {store.customStatement(sql);}
  ''');
  probe('回调签名中的数据库参数不能污染外层 Map', '''
    void save(Map store, void cb(BeeDatabase store)) {store.update(key, fn);}
  ''', []);
  probe('if case 变量只遮蔽命中分支', '''
    void save(BeeDatabase store) {
      if (v case Map<String, int> store) {store.update(key, fn);}
      else {store.delete(rows);}
      store.customStatement(sql);
    }
  ''', ['R04', 'R04']);
  probe('模式中声明的数据库只在该分支可见', '''
    void save(Map store) {
      if (v case BeeDatabase store) {store.update(rows);}
      else {store.update(key, fn);}
    }
  ''');
  const helper = 'void _persist(store, {sql}) {store.customStatement(sql);}';
  probe('位置参数在具名参数之后', '$helper void save() {_persist(sql: sql, repo.db);}');
  probe('同名类方法遮蔽顶层函数', '''
    $helper
    class Page {
      void save() {_persist(repo.db);}
      void _persist(store) {}
    }
  ''', []);
  probe('同名局部函数遮蔽顶层函数', '''
    $helper
    void save() {void _persist(store) {} _persist(repo.db);}
  ''', []);
  const write = 'repo.db.customStatement(sql)';
  for (final (label, source) in [
    ('命名构造函数', 'class Entry { Entry.edit() { $write; } }'),
    ('顶层回调变量', 'final edit = () => $write;'),
  ]) {
    check('更换$label需重新核验', {page: source},
        {page: source.replaceFirst('edit', 'create')}, ['R04'],
        removed: 1);
  }
}
