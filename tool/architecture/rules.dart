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

// 仅做词法来源分析，不加载或执行被检查的应用。
// other 表示有其他类型依据，unknown 表示当前文件无法确定来源。
enum _Origin { database, repository, other, unknown }

class _PageCalls extends GeneralizingAstVisitor<void> {
  _PageCalls(this.file, this.lines, this.out);
  final String file;
  final LineInfo lines;
  final List<Finding> out;
  final _scopes = <Map<String, _Origin>>[];
  final _functions = <String, FormalParameterList>{};
  final _databaseArgs = <FormalParameter>{};
  bool _collecting = false;

  void scan(CompilationUnit unit) {
    // 先记录同文件顶层函数的直接传参，函数定义在调用前后都可以。
    for (final fn in unit.declarations.whereType<FunctionDeclaration>()) {
      final params = fn.functionExpression.parameters;
      if (params != null && params.parameters.isNotEmpty) {
        _functions[fn.name.lexeme] = params;
      }
    }
    if (_functions.isNotEmpty) {
      _collecting = true;
      unit.accept(this);
      _collecting = false;
    }
    unit.accept(this);
  }

  static Expression _unwrap(Expression expression) {
    var value = expression.unParenthesized;
    while (value is PostfixExpression && value.operator.lexeme == '!') {
      value = value.operand.unParenthesized;
    }
    return value;
  }

  static _Origin _type(TypeAnnotation? type) {
    final name = type is NamedType ? type.name2.lexeme : null;
    return switch (name) {
      'BeeDatabase' => _Origin.database,
      'LocalRepository' ||
      'BaseRepository' ||
      'CategoryLibrary' =>
        _Origin.repository,
      null || 'dynamic' || 'Object' => _Origin.unknown,
      _ => _Origin.other,
    };
  }

  _Origin _origin(Expression expression) {
    final value = _unwrap(expression);
    if (value is SimpleIdentifier) {
      final name = value.name;
      for (final scope in _scopes.reversed) {
        if (scope.containsKey(name)) return scope[name]!;
      }
      return _Origin.unknown;
    }
    if (value is AsExpression) return _type(value.type);
    if (value is InstanceCreationExpression) {
      return _type(value.constructorName.type);
    }
    if (value is SetOrMapLiteral || value is ListLiteral) return _Origin.other;
    if (value is MethodInvocation) {
      final method = value.methodName.name;
      final args = value.argumentList.arguments;
      if (method == 'Map') return _Origin.other;
      if ((method == 'read' || method == 'watch') && args.length == 1) {
        final provider = _unwrap(args.single).toSource();
        if (provider == 'databaseProvider') return _Origin.database;
        if (provider == 'repositoryProvider') return _Origin.repository;
      }
      if (method == 'categoryLibrary') return _Origin.repository;
    }
    final owner = switch (value) {
      PrefixedIdentifier() when value.identifier.name == 'db' => value.prefix,
      PropertyAccess() when value.propertyName.name == 'db' => value.realTarget,
      _ => null,
    };
    if (owner != null) {
      final source = _origin(owner);
      if (source == _Origin.repository) return _Origin.database;
      // 兼容外部注入的 repo.db。当前作用域存在同名声明时尊重声明，
      // 不能仅凭局部变量的名字把普通对象的 Map 当成数据库。
      if (owner is SimpleIdentifier &&
          const {'repo', 'repository'}.contains(owner.name) &&
          !_scopes.any((s) => s.containsKey(owner.name))) {
        return _Origin.database;
      }
    }
    return _Origin.unknown;
  }

  @override
  void visitNode(AstNode node) {
    // 每个作用域独立绑定，包括未知来源的同名变量。离开作用域恢复外层绑定。
    final scoped = node is CompilationUnit ||
        node is ClassDeclaration ||
        node is MethodDeclaration ||
        node is ConstructorDeclaration ||
        node is FunctionExpression ||
        node is Block ||
        node is CatchClause ||
        node is ForStatement ||
        node is ForElement ||
        node is ExtensionDeclaration ||
        node is MixinDeclaration;
    if (scoped) _scopes.add({});
    if (node is FormalParameterList) {
      for (final param in node.parameters) {
        final name = param.name?.lexeme;
        if (name == null) continue;
        final inner = param is DefaultFormalParameter ? param.parameter : param;
        final source =
            _type(inner is SimpleFormalParameter ? inner.type : null);
        _scopes.last[name] = !_collecting &&
                source == _Origin.unknown &&
                _databaseArgs.contains(param)
            ? _Origin.database
            : source;
      }
    } else if (node is DeclaredIdentifier) {
      _scopes.last[node.name.lexeme] = _type(node.type);
    } else if (node is CatchClauseParameter) {
      _scopes.last[node.name.lexeme] = _Origin.unknown;
    }
    super.visitNode(node);
    if (node is VariableDeclaration && node.parent is VariableDeclarationList) {
      final list = node.parent! as VariableDeclarationList;
      final type = _type(list.type);
      final value = node.initializer;
      _scopes.last[node.name.lexeme] = type == _Origin.unknown &&
              (list.isFinal || list.type == null) &&
              value != null
          ? _origin(value)
          : type;
    }
    if (scoped) _scopes.removeLast();
  }

  void _collectArguments(MethodInvocation call) {
    final name = call.methodName.name;
    final params = _functions[name]?.parameters;
    if (params == null || _scopes.any((s) => s.containsKey(name))) return;
    final args = call.argumentList.arguments;
    for (var i = 0; i < args.length; i++) {
      final arg = args[i];
      if (arg is NamedExpression) {
        if (_origin(arg.expression) != _Origin.database) continue;
        for (final p in params.where((p) => p.isNamed)) {
          if (p.name?.lexeme == arg.name.label.name) _databaseArgs.add(p);
        }
      } else if (i < params.length &&
          !params[i].isNamed &&
          _origin(arg) == _Origin.database) {
        _databaseArgs.add(params[i]);
      }
    }
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.realTarget;
    if (_collecting) {
      if (target == null) _collectArguments(node);
    } else if (target != null) {
      _checkCall(node, _unwrap(target));
    }
    super.visitMethodInvocation(node);
  }

  void _checkCall(MethodInvocation node, Expression value) {
    final name = node.methodName.name;
    const writes = {
      'into',
      'update',
      'delete',
      'batch',
      'customInsert',
      'customUpdate',
      'customStatement'
    };
    if (name != 'transaction' && !writes.contains(name)) return;
    final source = _origin(value);
    final receiver = value.toSource();
    final database = source == _Origin.database;
    final ambiguousWrite = source == _Origin.unknown &&
        (receiver == 'db' || receiver == 'database');
    if (!database && name != 'transaction' && !ambiguousWrite) {
      return;
    }
    final names = <String>[];
    for (AstNode? n = node.parent; n != null; n = n.parent) {
      if (n is MethodDeclaration) names.add(n.name.lexeme);
      if (n is FunctionDeclaration) names.add(n.name.lexeme);
      if (n is ClassDeclaration) names.add(n.name.lexeme);
      if (n is MixinDeclaration) names.add(n.name.lexeme);
      if (n is ExtensionDeclaration) names.add(n.name?.lexeme ?? '<extension>');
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

class Scan {
  final findings = <Finding>[];
  final scannedFiles = <String>{};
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
      _PageCalls(file, parsed.lineInfo, findings).scan(parsed.unit);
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
    if (!scannedFiles.add(file)) throw StateError('重复扫描 $file');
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
