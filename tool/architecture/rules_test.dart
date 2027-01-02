import 'rules.dart';

List<Finding> read(Map<String, String> files) {
  final scan = Scan();
  files.forEach(scan.read);
  scan.check();
  return scan.findings;
}

int passed = 0;
final failures = <String>[];

void check(String name, Map<String, String> before, Map<String, String> after,
    List<String> added,
    {int removed = 0, bool? failed}) {
  final base = read(before), incoming = read(after);
  final more = extra(base, incoming), less = extra(incoming, base);
  final actual = more.map((e) => e.rule).toList()..sort();
  if (actual.join(',') != (added..sort()).join(',') ||
      more.any((f) => !guidance.containsKey(f.rule) || f.line < 1) ||
      less.length != removed ||
      more.any(blocks) != (failed ?? added.isNotEmpty)) {
    failures.add('$name 预期 $added，实际新增 $more 移除 $less');
    return;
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
  if (failures.isNotEmpty) throw StateError(failures.join('\n'));
  print('共 ${passed + 1} 项');
}
