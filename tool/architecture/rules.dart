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
    file.startsWith('lib/providers/') ||
    const {
      'lib/providers.dart',
      'lib/cloud/sync/sync_providers.dart',
      'lib/services/ai/task_center/ai_task_providers.dart',
    }.contains(file);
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
enum _Origin { database, repository, manager, other, unknown }

class _PageCalls extends GeneralizingAstVisitor<void> {
  _PageCalls(this.file, this.lines, this.out);
  final String file;
  final LineInfo lines;
  final List<Finding> out;
  final _scopes = <Map<String, _Origin>>[];
  Map<String, _Origin> _fields = const {};
  final _prefixes = <String>{};
  final _functions = <String, FormalParameterList>{};
  final _databaseArgs = <FormalParameter>{};
  bool _collecting = false;

  void scan(CompilationUnit unit) {
    for (final directive in unit.directives.whereType<ImportDirective>()) {
      final prefix = directive.prefix;
      if (prefix != null) _prefixes.add(prefix.name);
    }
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
        final provider = switch (_unwrap(args.single)) {
          SimpleIdentifier id => id.name,
          PrefixedIdentifier id
              when _prefixes.contains(id.prefix.name) &&
                  !_scopes.any((s) => s.containsKey(id.prefix.name)) =>
            id.identifier.name,
          _ => null,
        };
        if (provider == 'databaseProvider') return _Origin.database;
        if (provider == 'repositoryProvider') return _Origin.repository;
      }
      if (method == 'categoryLibrary') return _Origin.repository;
      final target = value.realTarget;
      if (target != null &&
          const {'filter', 'orderBy', 'limit', 'withFields', 'withReferences'}
              .contains(method) &&
          _origin(target) == _Origin.manager) {
        return _Origin.manager;
      }
    }
    final (owner, member) = switch (value) {
      PrefixedIdentifier id => (id.prefix, id.identifier.name),
      PropertyAccess access => (access.realTarget, access.propertyName.name),
      _ => (null, null),
    };
    if (owner == null) return _Origin.unknown;
    if (owner is ThisExpression) return _fields[member] ?? _Origin.unknown;
    final source = _origin(owner);
    if (source == _Origin.manager ||
        source == _Origin.database && member == 'managers') {
      return _Origin.manager;
    }
    if (member == 'db') {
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

  void _bind(VariableDeclaration variable) {
    final list = variable.parent! as VariableDeclarationList;
    final type = _type(list.type);
    final value = variable.initializer;
    _scopes.last[variable.name.lexeme] = type == _Origin.unknown &&
            (list.isFinal || list.type == null) &&
            value != null
        ? _origin(value)
        : type;
  }

  // 模式变量只在 guard 和命中分支可见，不能遮蔽 else 和后面的外层变量。
  void _ifCase(Expression value, CaseClause clause, AstNode yes, AstNode? no) {
    value.accept(this);
    _scopes.add({});
    clause.accept(this);
    yes.accept(this);
    _scopes.removeLast();
    no?.accept(this);
  }

  @override
  void visitNode(AstNode node) {
    if (node is IfStatement && node.caseClause != null) {
      return _ifCase(node.expression, node.caseClause!, node.thenStatement,
          node.elseStatement);
    }
    if (node is IfElement && node.caseClause != null) {
      return _ifCase(node.expression, node.caseClause!, node.thenElement,
          node.elseElement);
    }
    final members = switch (node) {
      ClassDeclaration n => n.members,
      MixinDeclaration n => n.members,
      ExtensionDeclaration n => n.members,
      EnumDeclaration n => n.members,
      _ => null,
    };
    // 每个作用域独立绑定，包括未知来源的同名变量。离开作用域恢复外层绑定。
    final scoped = node is CompilationUnit ||
        members != null ||
        node is MethodDeclaration ||
        node is ConstructorDeclaration ||
        node is FunctionExpression ||
        node is Block ||
        node is CatchClause ||
        node is ForStatement ||
        node is ForElement ||
        node is SwitchPatternCase ||
        node is SwitchExpressionCase;
    if (scoped) _scopes.add({});
    if (members != null) {
      // 成员在整个类内可见，按声明顺序遍历会漏掉写在方法后面的字段与重名方法。
      _fields = _scopes.last;
      for (final member in members) {
        if (member is MethodDeclaration) {
          _fields[member.name.lexeme] =
              member.isGetter ? _type(member.returnType) : _Origin.other;
        }
        if (member is FieldDeclaration) {
          member.fields.variables.forEach(_bind);
        }
      }
    } else if (node is FunctionDeclarationStatement) {
      _scopes.last[node.functionDeclaration.name.lexeme] = _Origin.other;
    } else if (node is DeclaredVariablePattern) {
      _scopes.last[node.name.lexeme] = _type(node.type);
    } else if (node is FormalParameterList &&
        (node.parent is FunctionExpression ||
            node.parent is MethodDeclaration ||
            node.parent is ConstructorDeclaration)) {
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
      _bind(node);
    }
    if (members != null) _fields = const {};
    if (scoped) _scopes.removeLast();
  }

  void _collectArguments(MethodInvocation call) {
    final name = call.methodName.name;
    final params = _functions[name]?.parameters;
    if (params == null || _scopes.any((s) => s.containsKey(name))) return;
    var position = 0;
    for (final arg in call.argumentList.arguments) {
      if (arg is NamedExpression) {
        if (_origin(arg.expression) != _Origin.database) continue;
        for (final p in params.where((p) => p.isNamed)) {
          if (p.name?.lexeme == arg.name.label.name) _databaseArgs.add(p);
        }
      } else {
        // Dart 允许具名参数出现在位置参数前。
        final p = params.elementAtOrNull(position++);
        if (p != null && !p.isNamed && _origin(arg) == _Origin.database) {
          _databaseArgs.add(p);
        }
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
      'customWriteReturning',
      'customStatement'
    };
    const managerWrites = {
      'update',
      'delete',
      'create',
      'createReturning',
      'createReturningOrNull',
      'bulkCreate',
      'replace',
      'bulkReplace',
    };
    final direct = name == 'transaction' || writes.contains(name);
    if (!direct && !managerWrites.contains(name)) return;
    final source = _origin(value);
    final receiver = value.toSource();
    final database = direct && source == _Origin.database ||
        managerWrites.contains(name) && source == _Origin.manager;
    if (!direct && !database) return;
    final ambiguousWrite = source == _Origin.unknown &&
        (receiver == 'db' || receiver == 'database');
    if (!database && name != 'transaction' && !ambiguousWrite) {
      return;
    }
    final names = <String>[];
    for (AstNode? n = node.parent; n != null; n = n.parent) {
      if (n is MethodDeclaration) names.add(n.name.lexeme);
      if (n is FunctionDeclaration) names.add(n.name.lexeme);
      if (n is ConstructorDeclaration) names.add(n.name?.lexeme ?? '<new>');
      if (n is VariableDeclaration && n.initializer is FunctionExpression) {
        names.add(n.name.lexeme);
      }
      if (n is ClassDeclaration) names.add(n.name.lexeme);
      if (n is EnumDeclaration) names.add(n.name.lexeme);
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
      final seen = <Edge>{};
      // 一条导出只展开一次，保留每个真实声明的 show / hide 范围。
      void visit(Edge current, String path) {
        if (!seen.add(current)) return;
        final to = current.target;
        var rule = _rule(edge.file, to);
        final part = current.kind.startsWith('part');
        if (part &&
            (current.file.split('/')[1] != to.split('/').elementAtOrNull(1) ||
                _module(current.file) != _module(to) ||
                (_module(current.file) != null &&
                    current.file.split('/')[3] !=
                        to.split('/').elementAtOrNull(3)))) {
          rule ??= 'PART';
        }
        if (rule != null) {
          findings.add((
            rule: rule,
            file: edge.file,
            symbol: edge.kind,
            target: path,
            line: edge.line
          ));
          if (!rule.endsWith('?')) return;
        }
        // part 仅校验主库与分文件的直接关系。主库的依赖以主库本身为起点检查。
        if (part) return;
        // 公开模块可以导出自己的内部类型。该入口的导出另以自身为起点检查。
        if (_module(to) != null && _module(edge.file) != _module(to)) return;
        // 即使只引用接口，导入了 Drift 或原始实现的旧仓储也不能带进业务模块。
        final checkContract = _module(edge.file) != null && _repository(to);
        for (final next in _outgoing[to] ?? const <Edge>[]) {
          if (checkContract || next.kind.startsWith('export')) {
            visit(next, '$path → ${next.kind} ${next.target}');
          }
        }
      }

      visit(edge, edge.target);
    }
  }
}
