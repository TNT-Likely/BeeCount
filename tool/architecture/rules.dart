import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

// 与 docs/architecture/app-structure.md 的规则编号对应。问号表示仅提示。
const guidance = {
  'PATH': '按目录表归位。展示适配放 pages/shared，业务计算归所属模块。',
  'R01': '将共享信号下移到 providers，禁止 Provider 反向依赖页面。',
  'R02': '领域代码只使用同域规则和允许的 Dart 标准库。',
  'R03': '页面经公开操作访问数据，模块依赖窄接口，具体实现留在 data/repositories/local。',
  'R03?': '复核 db.dart 的用途。只读类型可保留，不能在页面写表。',
  'R04': '把数据库操作交给仓储，保留已有事务或快照的原子性。',
  'R04?': '复核调用对象和用途，保持一致性读取，避免新增页面写入。',
  'R07': '跨模块使用 modules/<业务>/<业务>.dart 公开入口。',
  'PART': 'part 与主库应在同一层，避免用分文件绕过依赖限制。',
};

typedef Finding = ({
  String rule,
  String file,
  String symbol,
  String target,
  int line
});
typedef Edge = ({String file, String kind, String target, int line});
bool blocks(Finding item) => !item.rule.endsWith('?');

// 行号只用于定位。每个位置可抵扣的历史次数独立，避免相互抵消。
List<Finding> extra(List<Finding> before, List<Finding> after) {
  (String, String, String, String) key(Finding f) =>
      (f.rule, f.file, f.symbol, f.target);
  final budget = <(String, String, String, String), int>{};
  for (final item in before) {
    budget.update(key(item), (n) => n + 1, ifAbsent: () => 1);
  }
  return after.where((item) {
    final id = key(item);
    final left = budget[id] ?? 0;
    if (left == 0) return true;
    budget[id] = left - 1;
    return false;
  }).toList();
}

const _roots = {
  'agent',
  'ai',
  'cloud',
  'data',
  'dev',
  'l10n',
  'pages',
  'providers',
  'services',
  'skins',
  'styles',
  'widget',
};
const _standard = {
  'dart:core',
  'dart:math',
  'dart:collection',
  'dart:typed_data',
  'dart:convert',
  'dart:async',
};

bool _allowedPath(String file) {
  final path = file.split('/');
  if (path.length == 2) {
    return const {'app.dart', 'main.dart', 'providers.dart', 'theme.dart'}
        .contains(path.last);
  }
  if (path[1] == 'app') {
    return path.length >= 4 &&
        const {'routes', 'bootstrap', 'composition'}.contains(path[2]);
  }
  if (path[1] != 'modules') return _roots.contains(path[1]);
  return path.length == 4 && path[3] == '${path[2]}.dart' ||
      path.length >= 5 && const {'application', 'domain'}.contains(path[3]);
}

String _resolve(String file, String raw) {
  final uri = Uri.parse(raw);
  if (uri.scheme == 'dart') return raw;
  if (uri.scheme == 'package') {
    final name = p.posix.normalize(Uri.decodeComponent(uri.path));
    if (!name.startsWith('beecount/')) return 'package:$name';
    return 'lib/${name.substring('beecount/'.length)}';
  }
  if (uri.hasScheme || uri.hasAbsolutePath || uri.hasAuthority) {
    throw FormatException('不支持的导入路径 $file → $raw');
  }
  return p.posix.normalize(
      p.posix.join(p.posix.dirname(file), Uri.decodeComponent(uri.path)));
}

bool _provider(String file) =>
    file.startsWith('lib/providers/') || file == 'lib/providers.dart';
bool _page(String file) => file.startsWith('lib/pages/');
bool _repository(String file) => file.startsWith('lib/data/repositories/');
bool _storage(String to) =>
    to.startsWith('lib/data/repositories/local/') ||
    to == 'lib/data/repositories/base_repository.dart' ||
    to.startsWith('package:drift/');
String? _module(String file) =>
    file.startsWith('lib/modules/') ? file.split('/')[2] : null;

String? _rule(String from, String to) {
  if (_provider(from) && _page(to)) return 'R01';
  if (_page(from) && to == 'lib/data/db.dart') return 'R03?';
  if (_page(from) && _storage(to)) return 'R03';
  final module = _module(from);
  final other = _module(to);
  if (_repository(from) && (_page(to) || _provider(to) || other != null)) {
    return 'R03';
  }
  if (module != null) {
    if (_standard.contains(to)) return null;
    final domain = 'lib/modules/$module/domain/';
    if (from.startsWith(domain)) return to.startsWith(domain) ? null : 'R02';
    if (other == null && (!_repository(to) || _storage(to))) return 'R03';
  }
  if (other != null &&
      other != module &&
      to != 'lib/modules/$other/$other.dart') {
    return 'R07';
  }
  return null;
}

// 仅对明确的数据库接收者拦截。任意对象上的同名方法不能当作 Drift 写入。
class _PageCalls extends RecursiveAstVisitor<void> {
  _PageCalls(this.file, this.lines, this.out);
  final String file;
  final LineInfo lines;
  final List<Finding> out;

  static Expression _unwrap(Expression expression) {
    var value = expression.unParenthesized;
    while (value is PostfixExpression && value.operator.lexeme == '!') {
      value = value.operand.unParenthesized;
    }
    return value;
  }

  static bool _database(Expression value) {
    final target = _unwrap(value);
    if (target is PrefixedIdentifier) return target.identifier.name == 'db';
    if (target is PropertyAccess) return target.propertyName.name == 'db';
    if (target is! MethodInvocation ||
        !const {'read', 'watch'}.contains(target.methodName.name)) {
      return false;
    }
    final args = target.argumentList.arguments;
    return args.length == 1 &&
        _unwrap(args.first).toSource() == 'databaseProvider';
  }

  // 只追踪同一块内、调用之前的 final 直接绑定，不跨闭包猜测类型。
  static bool _localDatabase(SimpleIdentifier target) {
    final block = target.thisOrAncestorOfType<Block>();
    if (block == null) return false;
    for (final statement in block.statements) {
      if (statement.offset >= target.offset) break;
      if (statement is! VariableDeclarationStatement) continue;
      final variables = statement.variables;
      for (final variable in variables.variables) {
        if (variable.name.lexeme == target.name) {
          final value = variable.initializer;
          return variables.isFinal && value != null && _database(value);
        }
      }
    }
    return false;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.realTarget;
    final name = node.methodName.name;
    if (target != null) {
      final write = const {
        'into',
        'update',
        'delete',
        'batch',
        'customInsert',
        'customUpdate',
        'customStatement'
      }.contains(name);
      if (write || name == 'transaction') {
        final value = _unwrap(target);
        final receiver = value.toSource();
        final database = _database(value) ||
            (value is SimpleIdentifier && _localDatabase(value));
        if (!database &&
            name != 'transaction' &&
            receiver != 'db' &&
            receiver != 'database') {
          return super.visitMethodInvocation(node);
        }
        final names = <String>[];
        for (AstNode? n = node.parent; n != null; n = n.parent) {
          if (n is MethodDeclaration) names.add(n.name.lexeme);
          if (n is FunctionDeclaration) names.add(n.name.lexeme);
          if (n is ClassDeclaration) names.add(n.name.lexeme);
          if (n is MixinDeclaration) names.add(n.name.lexeme);
          if (n is ExtensionDeclaration) {
            names.add(n.name?.lexeme ?? '<extension>');
          }
        }
        out.add((
          rule: database ? 'R04' : 'R04?',
          file: file,
          symbol: names.reversed.join('.'),
          target: '$receiver.$name',
          line: lines.getLocation(node.methodName.offset).lineNumber
        ));
      }
    }
    super.visitMethodInvocation(node);
  }
}

class Scan {
  final findings = <Finding>[];
  final _links = <Edge>[];
  final _outgoing = <String, List<Edge>>{};

  void read(String file, String content) {
    if (!_allowedPath(file)) {
      findings.add(
          (rule: 'PATH', file: file, symbol: 'file', target: file, line: 1));
    }
    final parsed =
        parseString(content: content, path: file, throwIfDiagnostics: true);
    if (_page(file)) {
      parsed.unit.accept(_PageCalls(file, parsed.lineInfo, findings));
    }
    for (final d in parsed.unit.directives) {
      void link(String kind, StringLiteral literal) {
        final value = literal.stringValue;
        if (value == null) throw FormatException('无法解析 $file 的导入');
        final to = _resolve(file, value);
        final edge = (
          file: file,
          kind: kind,
          target: to,
          line: parsed.lineInfo.getLocation(literal.offset).lineNumber
        );
        _links.add(edge);
        (_outgoing[file] ??= []).add(edge);
      }

      if (d is NamespaceDirective) {
        final action = d is ImportDirective ? 'import' : 'export';
        // 改变历史违规依赖的可见接口也需复核。前缀别名不改变依赖。
        final kind =
            [action, ...d.combinators.map((c) => c.toSource())].join(' ');
        link(kind, d.uri);
        for (final c in d.configurations) {
          link(kind, c.uri);
        }
      }
      if (d is PartDirective) link('part', d.uri);
      if (d is PartOfDirective && d.uri != null) link('part of', d.uri!);
    }
  }

  void check() {
    for (final edge in _links) {
      final seen = <String>{};
      void visit(String to) {
        if (!seen.add(to)) return;
        var rule = _rule(edge.file, to);
        if (edge.kind.startsWith('part') &&
            (edge.file.split('/')[1] != to.split('/').elementAtOrNull(1) ||
                _module(edge.file) != _module(to))) {
          rule ??= 'PART';
        }
        if (rule != null) {
          findings.add((
            rule: rule,
            file: edge.file,
            symbol: edge.kind,
            target: to == edge.target ? to : '${edge.target} → $to',
            line: edge.line
          ));
          return;
        }
        // 公开模块可以导出自己的内部类型。该入口的导出另以自身为起点检查。
        if (_module(to) != null && _module(edge.file) != _module(to)) return;
        // 即使只引用接口，导入了 Drift 或原始实现的旧仓储也不能带进业务模块。
        final checkContract = _module(edge.file) != null && _repository(to);
        for (final next in _outgoing[to] ?? const <Edge>[]) {
          if (checkContract || next.kind.startsWith('export')) {
            visit(next.target);
          }
        }
      }

      visit(edge.target);
    }
  }
}
