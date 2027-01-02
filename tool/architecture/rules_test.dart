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
const requiredBlocks = {
  'PATH',
  'PART',
  'R01',
  'R02',
  'R03',
  'R04',
  'R05',
  'R06',
  'R07',
  'R08',
  'R09',
  'R11',
  'R13',
  'R14',
  'R15',
  'R16',
};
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
    'lib/providers.dart': "export 'services/platform/all.dart';",
    'lib/services/platform/all.dart':
        "export 'ok.dart' if (dart.library.io) '../../pages/edit.dart';",
  }, [
    'R01',
    'R13'
  ]);
  check('聚合文件新增间接依赖', {
    provider: "import '../services/b.dart';",
    'lib/services/b.dart': '',
  }, {
    provider: "import '../services/b.dart';",
    'lib/services/b.dart': "export '../pages/edit.dart';"
  }, [
    'R01',
    'R13'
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
      ['R01', 'R13'],
      removed: 2);
  check('同层 part 不会因主库的合法导出误判跨层', {}, {
    page: "export '../providers.dart' show value; part 'bindings/save.dart';",
    'lib/pages/bindings/save.dart': "part of '../edit.dart';",
  }, []);
  const tagsEntry = 'lib/modules/tags/tags.dart';
  const recordingEntry = 'lib/modules/recording/recording.dart';
  check('具名 part of 不能把领域规则并入用例库', {}, {
    tagsEntry: 'class Tags {}',
    'lib/modules/tags/application/save.dart':
        "library tags; part '../domain/value.dart';",
    'lib/modules/tags/domain/value.dart': 'part of tags;',
  }, [
    'PART'
  ]);
  check('递归导出终止', {}, {
    provider: "import '../dev/a.dart';",
    'lib/dev/a.dart': "export 'b.dart';",
    'lib/dev/b.dart': "export 'a.dart';export '../pages/edit.dart';"
  }, [
    'R01'
  ]);
  check('跨界 part', {}, {provider: "part '../pages/edit.dart';"}, ['R01']);
  check('同层 part 与 part of', {}, {
    page: "part 'bindings/save.dart';",
    'lib/pages/bindings/save.dart': "part of '../edit.dart';",
  }, []);
  check(
      '跨层 part of',
      {},
      {'lib/services/platform/save.dart': "part of '../../pages/edit.dart';"},
      ['PART']);
  check('不能把另一个模块的公开入口用作 part', {}, {
    tagsEntry: 'class Tags {}',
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
  for (final name in [
    'recordingV2',
    'recording-v2',
    'a__b',
    '_tags',
    'tags_',
    '2fa'
  ]) {
    check('模块名不符合 lower_snake_case $name', {}, {
      'lib/modules/$name/$name.dart': 'class Entry {}',
    }, [
      'PATH'
    ]);
  }
  const exportJob = 'lib/modules/import_export/application/export_data.dart';
  const exportEntry = 'lib/modules/import_export/import_export.dart';
  const exportModule = {
    exportEntry: "export 'application/export_data.dart' show ExportData;",
    exportJob: 'class ExportData {}',
  };
  check('复合业务名和同名入口合法', {}, exportModule, []);
  check('删除唯一公开入口', exportModule, {exportJob: 'class ExportData {}'}, ['PATH']);
  check('缺入口的模块只报一次', {}, {
    exportJob: 'class ExportData {}',
    'lib/modules/import_export/domain/format.dart': 'class Format {}',
  }, [
    'PATH'
  ]);
  check('错名入口不能代替同名入口', {}, {
    'lib/modules/import_export/export.dart': 'class ExportData {}',
  }, [
    'PATH'
  ]);
  check(
      '仅导入实现仍然没有公开入口',
      {},
      {...exportModule, exportEntry: "import 'application/export_data.dart';"},
      ['PATH']);
  check('仅用注释占位不能建立新模块', {}, {exportEntry: '// TODO'}, ['PATH']);
  check('拒绝第二套存储目录', {}, {'lib/modules/recording/infrastructure/db.dart': ''},
      ['PATH']);
  check('模块纯计算合法', {}, {
    recordingEntry: 'class Recording {}',
    'lib/modules/recording/domain/value.dart': "import 'dart:math';"
  }, []);
  check('领域代码拿 UI', {}, {
    recordingEntry: 'class Recording {}',
    'lib/modules/recording/domain/r.dart':
        "import 'package:flutter/material.dart';"
  }, [
    'R02'
  ]);
  check('领域禁止平台 I/O', {}, {
    tagsEntry: 'class Tags {}',
    'lib/modules/tags/domain/value.dart': "import 'dart:io';"
  }, [
    'R02'
  ]);
  check('业务操作拿具体仓储', {}, {
    recordingEntry: 'class Recording {}',
    'lib/modules/recording/application/save.dart':
        "import 'package:beecount/data/repositories/local/local_repository.dart';"
  }, [
    'R03'
  ]);
  const command = 'lib/modules/recording/application/save.dart';
  const reader = 'lib/data/repositories/reader.dart';
  const useReader = "import '../../../data/repositories/reader.dart';";
  check('用例依赖的窄接口不能泄漏数据库', {}, {
    recordingEntry: 'class Recording {}',
    command: useReader,
    reader: "import '../db.dart'; abstract class Reader { Ledger read(); }",
  }, [
    'R03'
  ]);
  check('用例可依赖纯 Dart 窄接口', {}, {
    recordingEntry: 'class Recording {}',
    command: useReader,
    reader:
        "import 'dart:async'; abstract class Reader { Future<int> read(); }",
  }, []);
  check('窄接口经其他接口引入本地实现', {}, {
    recordingEntry: 'class Recording {}',
    command: useReader,
    reader: "import 'helper.dart';",
    'lib/data/repositories/helper.dart': "import 'local/writer.dart';",
  }, [
    'R03'
  ]);
  check('用例可用同域规则与窄接口', {}, {
    recordingEntry: 'class Recording {}',
    command: "import '../domain/value.dart';"
        "import '../../../data/repositories/note_writer.dart';"
  }, []);
  check('领域禁止依赖同域用例', {}, {
    recordingEntry: 'class Recording {}',
    'lib/modules/recording/domain/value.dart':
        "import '../application/save.dart';"
  }, [
    'R02'
  ]);
  check('聚合文件转出本地仓储', {}, {
    page: "import '../services/platform/all.dart';",
    'lib/services/platform/all.dart':
        "export '../../data/repositories/local/r.dart';",
  }, [
    'R03',
    'R13'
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
    tagsEntry: 'class Tags {}',
    'lib/modules/tags/application/task.dart':
        "import '../../recording/recording.dart';",
    'lib/modules/recording/recording.dart': "export 'domain/value.dart';"
  }, []);
  check('跨模块深引', {}, {
    tagsEntry: 'class Tags {}',
    'lib/modules/tags/application/task.dart':
        "import '../../recording/domain/value.dart';"
  }, [
    'R07'
  ]);
  check('外部页面深引模块内部文件', {},
      {page: "import '../modules/recording/application/save.dart';"}, ['R07']);
  _moduleCycleCases();
  _serviceAndUtilityCases();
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
  _writeBoundaryCases();
  _noteEntryCases();
  _repositoryCases();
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

void _moduleCycleCases() {
  const a = 'lib/modules/a/a.dart';
  const b = 'lib/modules/b/b.dart';
  const c = 'lib/modules/c/c.dart';
  const useB = "import '../b/b.dart' show B;";
  const useA = "export 'package:beecount/modules/a/a.dart';";
  const cycle = {a: '$useB class A {}', b: useA};
  const chain = {a: '$useB class A {}', b: "export '../c/c.dart';"};
  const triangle = {...chain, c: useA};

  check('单向链与同模块内的相互引用不构成跨模块循环', {}, {
    ...chain,
    c: "export 'application/use.dart';",
    'lib/modules/c/application/use.dart': "import '../c.dart';",
  }, []);
  check('不同文件经公开入口成环，仅报环内两条直接声明', {}, {
    a: "export 'application/use.dart';",
    'lib/modules/a/application/use.dart':
        "export 'local.dart' if (dart.library.io) '../../b/b.dart';",
    b: useA,
    c: '$useB class C {}',
  }, [
    'R07',
    'R07'
  ]);
  check('存量环移动行号不增加违规', cycle, {...cycle, a: '// 指令换行\n$useB class A {}'}, []);
  const separate = {
    ...cycle,
    c: "export '../d/d.dart';",
    'lib/modules/d/d.dart': "import '../c/c.dart'; class D {}",
  };
  check('两个存量环之间允许单向依赖', separate, {...separate, c: "${separate[c]}$useB"}, []);
  check('切断三方循环后清除全部环边', triangle, chain, [], removed: 3);
  check('恢复循环时三条成环声明都能定位', chain, triangle, ['R07', 'R07', 'R07']);
  check(
      '旧环内增加反向边只拦新边', triangle, {...triangle, b: "${chain[b]}$useA"}, ['R07']);
  check(
      '复制旧环的直接声明单独计次', cycle, {...cycle, a: '$useB$useB class A {}'}, ['R07']);
  check('同一环边更改 show 按新声明复核', cycle,
      {...cycle, a: "import '../b/b.dart' show Other; class A {}"}, ['R07'],
      removed: 1);
  check('深引已有诊断时不重复报环', {}, {
    a: "import '../b/domain/value.dart'; class A {}",
    b: useA,
  }, [
    'R07',
    'R07'
  ]);
  check('跨模块 part 独立拦截，不将反向导入误判为循环', {},
      {a: "part '../b/b.dart'; class A {}", b: useA}, ['PART']);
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

void _serviceAndUtilityCases() {
  const service = 'lib/services/currency/rate_source.dart';
  const util = 'lib/utils/format_money.dart';
  const page = 'lib/pages/summary.dart';
  const old = "import '../utils/format_money.dart' show formatMoney;";
  const legacy = 'lib/services/old.dart';
  check('服务按能力归组，根目录和非法能力名拒绝新增', {}, {
    'lib/services/reader.dart': '',
    'lib/services/newAPI/reader.dart': '',
  }, [
    'PATH',
    'PATH'
  ]);
  check('根目录旧服务可原地修复', {legacy: ''}, {legacy: 'void fix() {}'}, []);
  check('业务规则和用例不能反向引用服务或旧工具', {}, {
    'lib/modules/currency/currency.dart': 'class Currency {}',
    'lib/modules/currency/domain/amount.dart':
        "import '../../../utils/format_money.dart';",
    'lib/modules/currency/application/refresh.dart':
        "import '../../../services/currency/rate_source.dart';",
  }, [
    'R02',
    'R03'
  ]);
  check('Provider 可组装服务。服务可用平台、网络、窄接口和模块公开入口', {}, {
    'lib/providers/rates.dart':
        "import '../services/currency/rate_source.dart';",
    service: "import 'dart:io'; import 'package:dio/dio.dart';"
        "import '../../data/repositories/transaction_note_writer.dart';"
        "import '../../modules/recording/recording.dart';"
        "import 'package:other/pages/rates.dart';",
    'lib/modules/recording/recording.dart': 'class ChangeNotes {}',
  }, []);
  for (final target in [
    '../../pages/rates.dart',
    '../../app/composition/recording.dart',
    '../../providers/database_providers.dart',
    'package:beecount/cloud/sync/sync_providers.dart',
    '../ai/task_center/ai_task_providers.dart',
    'package:flutter_riverpod/flutter_riverpod.dart',
    'package:riverpod/riverpod.dart',
    '../../data/repositories/local/local_repository.dart',
    '../../data/repositories/base_repository.dart',
  ]) {
    check('服务不能依赖 $target', {}, {service: "import '$target';"}, ['R13']);
  }
  check('已有服务内的 Provider 文件不能再引入应用状态', {}, {
    'lib/services/ai/task_center/ai_task_providers.dart':
        "import '../../../providers/rates.dart';",
  }, [
    'R13'
  ]);
  check('旧服务新增条件分支也要检查', {
    legacy: "import '../pages/old.dart';",
  }, {
    legacy:
        "import '../pages/old.dart' if (dart.library.io) '../pages/new.dart';",
  }, [
    'R13'
  ]);
  check('服务不能借旧转发取得 Provider', {
    'lib/dev/bridge.dart': "export '../providers/rates.dart';",
  }, {
    'lib/dev/bridge.dart': "export '../providers/rates.dart';",
    service: "import '../../dev/bridge.dart';",
  }, [
    'R13'
  ]);
  check('旧服务导入总入口，收起中间导出层不增加服务依赖', {
    service: "import '../../providers.dart';",
    'lib/providers.dart': "export 'providers/barrel.dart';",
    'lib/providers/barrel.dart': "export 'rates.dart';",
  }, {
    service: "import '../../providers.dart';",
    'lib/providers.dart': "export 'providers/rates.dart';",
  }, []);
  check('页面和服务不能扩散旧工具', {}, {
    page: old,
    service: "import 'package:beecount/utils/format_money.dart' as fmt;",
  }, [
    'R14',
    'R14'
  ]);
  check('旧工具调用者可原地修复', {page: old}, {page: '// 修复\n$old'}, []);
  check('删除旧依赖不再计入基线', {page: old}, {page: ''}, [], removed: 1);
  check('旧工具可以转发已迁移的公开业务能力', {
    util: ''
  }, {
    util: "export '../modules/currency/currency.dart' show Amount;",
    'lib/modules/currency/currency.dart': "export 'domain/amount.dart';",
    'lib/modules/currency/domain/amount.dart': 'class Amount {}',
  }, []);
  check('跨文件平移旧工具仍要迁移', {page: old}, {'lib/pages/new.dart': old}, ['R14'],
      removed: 1);
  check('扩大旧工具的可见范围需要迁移', {page: old},
      {page: "import '../utils/format_money.dart';"}, ['R14'],
      removed: 1);
  check('已有条件转发不能向新调用者暴露旧工具', {
    'lib/dev/shim.dart':
        "export 'ok.dart' if (dart.library.io) '../utils/money.dart';",
  }, {
    'lib/dev/shim.dart':
        "export 'ok.dart' if (dart.library.io) '../utils/money.dart';",
    page: "import '../dev/shim.dart';",
  }, [
    'R14'
  ]);
  check('保留旧入口仍检查新增的转发内容', {
    page: old,
    util: '',
  }, {
    page: old,
    util: "export '../data/repositories/local/x.dart';",
  }, [
    'R14',
    'R03'
  ]);
  for (final target in [
    '../pages/edit.dart',
    '../providers/rates.dart',
    '../services/currency/rates.dart',
    '../data/db.dart',
    '../cloud/sync/change_tracker.dart',
    'package:drift/drift.dart',
    'package:flutter_riverpod/flutter_riverpod.dart',
    'dart:io',
    'package:http/http.dart',
  ]) {
    check('旧工具不能新增 $target', {util: ''}, {util: "import '$target';"}, ['R14']);
  }
  check('旧工具可修复纯计算，第三方同名目录不误报', {
    util: ''
  }, {
    util: "import 'dart:math';",
    page: "import 'package:other/utils/format.dart';",
  }, []);
}

void _writeBoundaryCases() {
  const page = 'lib/pages/record/edit.dart';
  const local = 'lib/data/repositories/local/note_store.dart';
  const automation = 'lib/services/automation/worker.dart';
  const remote = "import 'package:http/http.dart';";
  check('本地仓储不依赖网络客户端', {}, {local: remote}, ['R05']);
  check('本地仓储经聚合导出引入网络', {}, {
    local: "import '../../../services/currency/client.dart';",
    'lib/services/currency/client.dart': "export 'package:dio/dio.dart';"
  }, [
    'R05'
  ]);
  check(
      '外部服务可以依赖 HTTP，本地仓储可使用文件',
      {},
      {'lib/services/currency/client.dart': remote, local: "import 'dart:io';"},
      []);
  check(
      '旧页面新增本地仓储强转',
      {},
      {page: 'void f(repo) { final local = repo as data.LocalRepository; }'},
      ['R03']);
  check('类型判断和其他类型转换不触发仓储强转', {}, {
    page: 'void f(repo) { if (repo is LocalRepository) read(repo as Object); }'
  }, []);
  const cast =
      'void f(repo) { if (repo case final local as data.LocalRepository) read(local); }';
  check('页面模式强转也不能拿到本地仓储', {}, {page: cast}, ['R03']);
  check(
      '同一函数的表达式和模式强转共用历史计数',
      {page: 'void f(repo) { read(repo as LocalRepository); }'},
      {page: cast},
      []);
  check('普通模式强转合法', {},
      {page: cast.replaceFirst('data.LocalRepository', 'Object')}, []);
  check('AI 不能新引入原始交易仓储', {}, {
    'lib/ai/write.dart':
        "import '../data/repositories/local/local_transaction_repository.dart';"
  }, [
    'R06'
  ]);
  check('AI 不能直接引入预算仓储', {}, {
    'lib/services/ai/write.dart':
        "import '../../data/repositories/local/local_budget_repository.dart';"
  }, [
    'R06'
  ]);
  const alias = '''
    class Queue {
      final BeeDatabase _db;
      Queue(this._db);
      Future<void> run() async {
        final tx = _db.transactions;
        await _db.delete(tx).go();
      }
    }
  ''';
  final cleaned = alias.replaceFirst('await _db.delete(tx).go();', '');
  check('删除改走局部交易表别名不改变历史计数', {
    automation: alias.replaceFirst('delete(tx)', 'delete(_db.transactions)')
  }, {
    automation: alias
  }, []);
  check('删掉别名写入释放历史次数', {automation: alias}, {automation: cleaned}, [],
      removed: 1);
  check('再次通过局部变量删交易必须拦截', {automation: cleaned}, {automation: alias}, ['R06']);
  check('闭包经连续表别名写预算', {}, {
    automation: '''void run(BeeDatabase db) {
      final t = db.budgets;
      final budgets = (t);
      runLater(() => db.update(budgets));
    }''',
  }, [
    'R06'
  ]);
  check('草稿、参数和循环变量遮蔽财务表，离开局部后恢复', {}, {
    automation: '''void run(BeeDatabase db) {
      final tx = db.transactions;
      if (ok) { final tx = db.aiRecognitionDrafts; db.delete(tx); }
      runLater((tx) => db.update(tx));
      for (final tx in tables) { db.into(tx); }
      db.update(tx);
    }''',
  }, [
    'R06'
  ]);
  check(
      '未知数据库操作表别名只提示',
      {},
      {
        automation:
            'void f(store) { final t = store.accounts; store.update(t); }',
      },
      ['R06?'],
      failed: false);
  check('未知表、已知普通集合及读取别名不阻断', {}, {
    automation: '''void f(BeeDatabase db, Map cache, table) {
      final t = db.transactions;
      db.select(t);
      db.update(table);
      cache.update(t, transform);
    }''',
  }, []);
  check('自动化使用已有数据库对象写交易', {}, {
    automation: 'void f(BeeDatabase db) { db.into(db.transactions); }',
  }, [
    'R06'
  ]);
  check('AI 不能从明确数据库的 manager 删除交易', {}, {
    automation: 'void f(BeeDatabase db) { db.managers.transactions.delete(); }',
  }, [
    'R06'
  ]);
  check('自动化经 manager 别名和过滤写入也要看目标表', {}, {
    automation: '''void f(BeeDatabase db) {
      final tx = db.managers.transactions.filter(where);
      tx.update(patch);
      db.managers.aiRecognitionDrafts.delete();
      db.managers.transactions.get();
    }''',
  }, [
    'R06'
  ]);
  check('Agent 经仓储别名直接删除账户', {}, {
    'lib/agent/tools/edit.dart':
        'void f(LocalRepository repo) { final store=repo.db; store.delete(store.accounts); }',
  }, [
    'R06'
  ]);
  check('自动化的草稿、消息、任务存储和只读查询合法', {}, {
    automation:
        'void f(BeeDatabase db) { db.into(db.messages); db.delete(db.aiRecognitionDrafts); db.select(db.transactions); db.transaction(read); }',
  }, []);
  check('普通集合的同名更新不算写账', {}, {
    automation:
        'void f(Map cache) { cache.update(view.transactions, transform); }',
  }, []);
  check(
      'AI 未知数据库来源按提示处理',
      {},
      {
        automation: 'void f(store) { store.update(store.transactions); }',
      },
      ['R06?'],
      failed: false);
  for (final package in ['beecount_ui', 'beecount_business_ui', 'agentcore']) {
    check('禁止绕过 $package 的公开入口', {},
        {page: "import 'package:$package/src/internal.dart';"}, ['R08']);
    check('允许 $package 公开入口', {},
        {page: "import 'package:$package/$package.dart';"}, []);
  }
  check('相对路径也不能绕过组件入口', {}, {
    'lib/providers/view.dart':
        "export '../../packages/beecount_ui/lib/src/panel.dart';"
  }, [
    'R08'
  ]);
  const bypass =
      'void f(repo) { repo.insertTransactionsBatch(items, recordChanges: (false)); }';
  check('业务写入不能关掉待推', {}, {page: bypass}, ['R09']);
  check('旧页面将正常登记改为停用', {page: bypass.replaceFirst('false', 'true')},
      {page: bypass}, ['R09']);
  check('普通导入不应冒用远端回放', {}, {
    automation:
        'void f() { importTransactionsJson(repo, id, json, recordChanges:false); }',
  }, [
    'R09'
  ]);
  for (final entry in ['importData', 'importTransactions', 'importAccounts']) {
    final call =
        'void f(flag) { service.$entry(repo, items, recordChanges: flag); }';
    final enabled = call.replaceFirst(': flag', ': true');
    final disabled = call.replaceFirst(': flag', ': false');
    check('$entry 正常登记不提示', {}, {page: enabled}, []);
    check('$entry 关闭待推必须拦截', {page: enabled}, {page: disabled}, ['R09']);
    check('$entry 动态开关需复核', {}, {page: call}, ['R09?'], failed: false);
  }
  const replay = 'lib/cloud/sync/sync_engine_realtime.dart';
  check('受控回放保留原行为，普通同名参数不匹配', {
    replay: bypass
  }, {
    replay: bypass,
    page: 'void f() { controller.update(recordChanges:false); }'
  }, []);
  check('既有回放文件不豁免新增的关闭调用', {replay: bypass},
      {replay: '$bypass ${bypass.replaceFirst("void f", "void g")}'}, ['R09']);
  check(
      '转发动态开关需要复核',
      {},
      {
        page:
            'void f(flag) { repo.deleteTransactionsBatchBySyncIds(ids,recordChanges:flag); }',
      },
      ['R09?'],
      failed: false);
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

void _repositoryCases() {
  const raw = 'lib/data/repositories/local/local_transaction_repository.dart';
  const local = 'lib/data/repositories/local/local_repository.dart';
  const provider = 'lib/providers/recording/notes.dart';
  const source =
      'package:beecount/data/repositories/local/local_transaction_repository.dart';
  const importRaw = "import '$source';";
  check('总仓储可以使用原始查询', {}, {
    local: "$importRaw class LocalRepository extends BaseRepository {}",
    raw: 'class LocalTransactionRepository implements TransactionQueries {}',
  }, []);
  check('Provider 不得导入原始交易仓储', {}, {provider: importRaw}, ['R15']);
  check('通过转发暴露原始交易仓储', {}, {
    provider: "import 'package:beecount/data/repositories/local/all.dart';",
    'lib/data/repositories/local/all.dart': "export '$source';"
  }, [
    'R15'
  ]);
  for (final parent in [
    'implements q.TransactionRepository',
    'extends BaseRepository'
  ]) {
    check('原始交易仓储 $parent', {},
        {raw: 'class LocalTransactionRepository $parent {}'}, ['R15']);
  }
  const write = 'void write({bool recordChanges = true});';
  for (final type in ['TransactionRepository', 'LocalTransactionRepository']) {
    check('$type 不接收待推开关', {}, {
      raw: 'abstract class $type { $write } '
          'abstract class LegacyTransactionWrites { $write }'
    }, [
      'R15'
    ]);
  }
  const old = 'void old() { batch.insert(db.localChanges, row); }';
  check('保留原位置的待推登记', {local: old}, {local: '\n$old'}, []);
  check('跨方法不能抵消旧登记', {local: old}, {local: old.replaceFirst('old', 'fresh')},
      ['R16'],
      removed: 1);
  for (final call in [
    'LocalChangesCompanion.insert()',
    'new LocalChangesCompanion.insert()',
    'new d.LocalChangesCompanion.insert()',
    'd.LocalChangesCompanion.insert',
    'db.into(db.localChanges).insert(row)',
    'batch.insertAll(queue, rows)',
    'db.managers.localChanges.create(makeRow)',
  ]) {
    check('待推写入 $call', {}, {
      local:
          'void f(BeeDatabase db) { final queue = db.localChanges; final v = $call; }'
    }, [
      'R16'
    ]);
  }
  check('登记入口和合法维护', {}, {
    'lib/cloud/sync/change_tracker.dart':
        'void f() { db.into(db.localChanges).insert(LocalChangesCompanion.insert()); }',
    local: '''void f() {
      db.select(db.localChanges);
      db.update(db.localChanges).write(LocalChangesCompanion());
      db.delete(db.localChanges).go();
      db.into(db.transactions).insert(row);
      tracker.recordLedgerChange();
      const hint = 'LocalChangesCompanion.insert()';
    }''',
  }, []);
}

void _noteEntryCases() {
  const page = 'lib/pages/transaction/search_page.dart';
  const args = 'ledgerId: id, transactionIds: ids, note: text';
  const current = 'void f() {ref.read(changeNotesProvider)($args);}';
  const old = 'void f() {binding.replaceNotes($args);}';
  check('搜索页调用公开操作', {}, {page: current}, []);
  check('切回旧备注入口', {page: current}, {page: old}, ['R11']);
  check('移除旧调用', {page: old}, {page: current}, [], removed: 1);
  check('将旧方法保存成回调', {}, {page: 'final save = binding.replaceNotes;'}, ['R11']);
  check('页面绕过用例调用存储', {}, {
    page: 'void f() { repo.transactionNotes.replaceNotesAtomically($args); }'
  }, [
    'R11'
  ]);
  for (final flag in ['true', 'enabled']) {
    check('旧字段入口写备注 $flag', {}, {
      page:
          'void save() {repo.updateTransactionFields(id: id, writeNote: $flag);}'
    }, [
      'R11'
    ]);
  }
  check('保留分类操作和无关的同名方法', {}, {
    page: '''void save() {
      repo.updateTransactionFields(id: id, writeCategory: true, writeNote: false);
      editor.replaceNotes(selection);
    }''',
  }, []);
  check('模块可以调用窄接口', {}, {
    'lib/modules/recording/recording.dart': 'class Recording {}',
    'lib/modules/recording/application/change_notes.dart':
        'void f() {writer.replaceNotesAtomically($args);}'
  }, []);
}
