import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:path/path.dart' as p;

// 与 docs/architecture/app-structure.md 的规则编号对应。问号表示仅提示。
const guidance = {
  'PATH': '模块和服务按 lower_snake_case 分目录，模块提供同名入口。旧 utils 仅兼容存量，详见各目录 README。',
  'R01': '将共享信号下移到 providers，禁止 Provider 反向依赖页面。',
  'R02': '领域代码只使用同域规则和允许的 Dart 标准库。',
  'R03': '页面经公开操作访问数据，模块依赖窄接口，具体实现留在 data/repositories/local。',
  'R03?': '复核 db.dart 的用途。只读类型可保留，不能在页面写表。',
  'R04': '把数据库操作交给仓储，保留已有事务或快照的原子性。',
  'R04?': '复核调用对象和用途，保持一致性读取，避免新增页面写入。',
  'R05': '本地仓储不能依赖网络客户端。网络请求应在本地提交之外发起。',
  'R06': 'AI 与自动化经授权操作写账，禁止直接使用财务写入实现。',
  'R06?': '核实调用对象是否为数据库。任务和草稿可独立持久化，入账须走授权操作。',
  'R07': '跨模块只引用 modules/<业务>/<业务>.dart 公开入口。出现循环时将双向调用移到上层编排。',
  'R08': '使用展示包和通用 SDK 的公开入口，不直接依赖 src 下的文件。',
  'R09': '用户写入保留待推登记。远端回放和完整恢复使用各自的受控入口。',
  'R09?': '核实 recordChanges 的来源，确保用户写入时不会丢失待推登记。',
  'R11': '批量改备注通过 changeNotesProvider 提交，页面不能再调用旧绑定、窄接口或自行逐笔写备注。',
  'R13': '服务由外层装配。传入参数或窄接口，页面交互和 Provider 绑定留在调用方。见 lib/services/README.md。',
  'R14': '旧工具不再扩展依赖。将逻辑放回所属业务、展示或平台适配，见 lib/utils/README.md。',
  'R15': '原始交易子仓储只在 local 内部使用。公开交易接口与 SQL 子仓储不接收 recordChanges 开关。',
  'R16': '通过 ChangeTracker 登记待推，保留业务写入的外层事务、同步作用域和重试身份。',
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

final _snakeCase = RegExp(r'^[a-z][a-z0-9]*(?:_[a-z0-9]+)*$');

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
  if (path[1] == 'services') {
    return path.length >= 4 && _snakeCase.hasMatch(path[2]);
  }
  if (path[1] != 'modules') return _roots.contains(path[1]);
  if (!_snakeCase.hasMatch(path[2])) return false;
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
const _rawTransactions =
    'lib/data/repositories/local/local_transaction_repository.dart';
const _tracker = 'lib/cloud/sync/change_tracker.dart';
bool _repository(String file) => file.startsWith('lib/data/repositories/');
bool _localOrBaseRepository(String to) =>
    to.startsWith('lib/data/repositories/local/') ||
    to == 'lib/data/repositories/base_repository.dart';
bool _storage(String to) =>
    _localOrBaseRepository(to) || to.startsWith('package:drift/');
bool _networkClient(String to) => const {
      'package:http/',
      'package:dio/',
      'package:web_socket_channel/'
    }.any(to.startsWith);
String? _module(String file) =>
    file.startsWith('lib/modules/') ? file.split('/')[2] : null;
bool _automation(String file) => const {
      'lib/agent/',
      'lib/ai/',
      'lib/services/ai/',
      'lib/services/automation/',
    }.any(file.startsWith);

bool _privatePackage(String to) =>
    const {'beecount_ui', 'beecount_business_ui', 'agentcore'}.any((name) =>
        to.startsWith('package:$name/src/') ||
        to.startsWith('packages/$name/lib/src/'));

// 对模块间的直接 import / export 做两遍 DFS（Kosaraju）。同一强连通
// 分量内的跨模块边都在环上。仅在建图时去重，诊断仍按每条原始声明计数。
Map<String, String> _moduleComponents(List<Edge> links) {
  final forward = <String, Set<String>>{};
  final reverse = <String, Set<String>>{};
  for (final edge in links) {
    final from = _module(edge.file);
    if (from == null || edge.kind.startsWith('part')) continue;
    final to = _module(edge.target);
    if (to == null || to == from) continue;
    (forward[from] ??= {}).add(to);
    (reverse[to] ??= {}).add(from);
  }

  final seen = <String>{};
  final order = <String>[];
  void visit(String module) {
    if (!seen.add(module)) return;
    forward[module]?.forEach(visit);
    order.add(module);
  }

  forward.keys.forEach(visit);
  final components = <String, String>{};
  void mark(String module, String root) {
    if (components.containsKey(module)) return;
    components[module] = root;
    for (final source in reverse[module] ?? const <String>{}) {
      mark(source, root);
    }
  }

  for (final module in order.reversed) {
    mark(module, module);
  }
  return components;
}

// 独立记录入口限制，仍沿导出链检查旧入口暴露的新依赖。
String? _entryRule(String from, Edge current) {
  final to = current.target;
  if (to.startsWith('lib/utils/')) return 'R14';
  final utility = from.startsWith('lib/utils/');
  if (!utility && !from.startsWith('lib/services/')) {
    if (to == _rawTransactions &&
        !from.startsWith('lib/data/repositories/local/')) {
      return 'R15';
    }
    return null;
  }

  // 只在进入 Provider 层时计数。总入口内部归并导出不算新调用。
  if (_page(to) ||
      (_provider(to) && (current.file == from || !_provider(current.file))) ||
      to.startsWith('lib/app/') ||
      to == 'lib/app.dart' ||
      to == 'lib/main.dart' ||
      _localOrBaseRepository(to) ||
      const {
        'package:flutter_riverpod/',
        'package:hooks_riverpod/',
        'package:riverpod/',
        'package:riverpod_annotation/',
      }.any(to.startsWith)) {
    return utility ? 'R14' : 'R13';
  }
  if (utility &&
      (to.startsWith('lib/services/') ||
          to.startsWith('lib/data/') ||
          to.startsWith('lib/cloud/') ||
          to.startsWith('package:drift/') ||
          to == 'dart:io' ||
          _networkClient(to))) {
    return 'R14';
  }
  return null;
}

String? _rule(String from, String to) {
  if (_provider(from) && _page(to)) return 'R01';
  if (_privatePackage(to)) return 'R08';
  if (from.startsWith('lib/data/repositories/local/') && _networkClient(to)) {
    return 'R05';
  }
  if (_automation(from) &&
      const {
        'lib/data/repositories/local/local_repository.dart',
        _rawTransactions,
        'lib/data/repositories/local/local_account_repository.dart',
        'lib/data/repositories/local/local_ledger_repository.dart',
        'lib/data/repositories/local/local_budget_repository.dart',
      }.contains(to)) {
    return 'R06';
  }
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

typedef _Binding = ({_Origin origin, String? table});

class _CallChecks extends GeneralizingAstVisitor<void> {
  _CallChecks(this.file, this.lines, this.out);
  final String file;
  final LineInfo lines;
  final List<Finding> out;
  final _scopes = <Map<String, _Binding>>[];
  Map<String, _Binding> _fields = const {};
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

  _Binding? _lookup(String name) {
    for (final scope in _scopes.reversed) {
      final binding = scope[name];
      if (binding != null) return binding;
    }
    return null;
  }

  void _bind(String name, _Origin origin, {String? table}) {
    _scopes.last[name] = (origin: origin, table: table);
  }

  // 局部表别名与数据库共用作用域。即使内层同名参数来源未知，也会遮蔽外层表。
  String? _table(Expression expression) => switch (_unwrap(expression)) {
        PrefixedIdentifier v => v.identifier.name,
        PropertyAccess v when v.realTarget is ThisExpression =>
          _fields[v.propertyName.name]?.table ?? v.propertyName.name,
        PropertyAccess v => v.propertyName.name,
        SimpleIdentifier v => _lookup(v.name)?.table,
        MethodInvocation v when v.realTarget != null => _table(v.realTarget!),
        _ => null,
      };

  _Origin _origin(Expression expression) {
    final value = _unwrap(expression);
    if (value is SimpleIdentifier) {
      return _lookup(value.name)?.origin ?? _Origin.unknown;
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
                  _lookup(id.prefix.name) == null =>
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
    if (owner is ThisExpression) {
      return _fields[member]?.origin ?? _Origin.unknown;
    }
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
          _lookup(owner.name) == null) {
        return _Origin.database;
      }
    }
    return _Origin.unknown;
  }

  void _bindVariable(VariableDeclaration variable) {
    final list = variable.parent! as VariableDeclarationList;
    final type = _type(list.type);
    final value = variable.initializer;
    final source = type == _Origin.unknown &&
            (list.isFinal || list.type == null) &&
            value != null
        ? _origin(value)
        : type;
    _bind(variable.name.lexeme, source,
        table: value == null ? null : _table(value));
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
    // 显式 new 时，语法解析器可能把 LocalChangesCompanion.insert 视为带前缀的类型。
    if (!_collecting &&
        file != _tracker &&
        (node is SimpleIdentifier || node is NamedType) &&
        node.endToken.lexeme == 'insert' &&
        node.endToken.previous?.lexeme == '.' &&
        node.endToken.previous?.previous?.lexeme == 'LocalChangesCompanion') {
      _report(
          node, 'R16', 'LocalChangesCompanion.insert', node.endToken.offset);
    }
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
          _bind(member.name.lexeme,
              member.isGetter ? _type(member.returnType) : _Origin.other);
        }
        if (member is FieldDeclaration) {
          member.fields.variables.forEach(_bindVariable);
        }
      }
    } else if (node is FunctionDeclarationStatement) {
      _bind(node.functionDeclaration.name.lexeme, _Origin.other);
    } else if (node is DeclaredVariablePattern) {
      _bind(node.name.lexeme, _type(node.type));
    } else if (node is FormalParameterList &&
        (node.parent is FunctionExpression ||
            node.parent is MethodDeclaration ||
            node.parent is ConstructorDeclaration)) {
      for (final param in node.parameters) {
        final name = param.name?.lexeme;
        if (name == null) continue;
        final owner = node.parent?.parent;
        if (!_collecting &&
            name == 'recordChanges' &&
            owner is ClassDeclaration &&
            const {'TransactionRepository', 'LocalTransactionRepository'}
                .contains(owner.name.lexeme)) {
          _report(param, 'R15', name, param.offset);
        }
        final inner = param is DefaultFormalParameter ? param.parameter : param;
        final source =
            _type(inner is SimpleFormalParameter ? inner.type : null);
        _bind(
            name,
            !_collecting &&
                    source == _Origin.unknown &&
                    _databaseArgs.contains(param)
                ? _Origin.database
                : source);
      }
    } else if (node is DeclaredIdentifier) {
      _bind(node.name.lexeme, _type(node.type));
    } else if (node is CatchClauseParameter) {
      _bind(node.name.lexeme, _Origin.unknown);
    }
    super.visitNode(node);
    if (node is VariableDeclaration && node.parent is VariableDeclarationList) {
      _bindVariable(node);
    }
    if (members != null) _fields = const {};
    if (scoped) _scopes.removeLast();
  }

  void _collectArguments(MethodInvocation call) {
    final name = call.methodName.name;
    final params = _functions[name]?.parameters;
    if (params == null || _lookup(name) != null) return;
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
    } else {
      _checkTracking(node);
      if (file != _tracker) _checkOutbox(node);
      if (target != null && (_page(file) || _automation(file))) {
        _checkCall(node, _unwrap(target));
      }
    }
    super.visitMethodInvocation(node);
  }

  @override
  void visitNamedType(NamedType node) {
    final name = node.name2.lexeme;
    if (!_collecting &&
        (node.parent is ImplementsClause || node.parent is ExtendsClause) &&
        const {'TransactionRepository', 'BaseRepository', 'LocalRepository'}
            .contains(name) &&
        (file == _rawTransactions ||
            node.thisOrAncestorOfType<ClassDeclaration>()?.name.lexeme ==
                'LocalTransactionRepository')) {
      _report(node, 'R15', name, node.offset);
    }
    super.visitNamedType(node);
  }

  void _checkOutbox(MethodInvocation node) {
    final name = node.methodName.name;
    final target = node.realTarget;
    final table = switch (name) {
      'into' ||
      'insert' ||
      'insertAll' =>
        node.argumentList.arguments.firstOrNull,
      'create' ||
      'bulkCreate' ||
      'createReturning' ||
      'createReturningOrNull'
          when target != null && _origin(target) == _Origin.manager =>
        target,
      _ => null,
    };
    if (table != null && _table(table) == 'localChanges') {
      _report(node, 'R16', '$name(localChanges)', node.methodName.offset);
    }
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // 只收紧已经迁移的备注操作。分类、标签仍使用原来的受保护路径。
    if (!_collecting && _page(file) && node.isQualified) {
      final name = node.name;
      final call = node.parent;
      if (name == 'replaceNotesAtomically' || name == 'replaceNotes') {
        // 普通编辑器也可能有 replaceNotes(text)。调用时要匹配批量签名。
        final batch = call is MethodInvocation
            ? call.argumentList.arguments
                .whereType<NamedExpression>()
                .any((arg) => arg.name.label.name == 'transactionIds')
            : file.startsWith('lib/pages/transaction/');
        if (batch || name == 'replaceNotesAtomically') {
          _report(node, 'R11', name, node.offset);
        }
      } else if (name == 'updateTransactionFields' &&
          call is MethodInvocation) {
        for (final arg
            in call.argumentList.arguments.whereType<NamedExpression>()) {
          if (arg.name.label.name != 'writeNote') continue;
          final flag = arg.expression.unParenthesized;
          if (flag is BooleanLiteral && !flag.value) continue;
          _report(
              node, 'R11', '$name(writeNote: ${flag.toSource()})', node.offset);
        }
      }
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitAsExpression(AsExpression node) {
    _checkCast(node, node.type);
    super.visitAsExpression(node);
  }

  @override
  void visitCastPattern(CastPattern node) {
    _checkCast(node, node.type);
    super.visitCastPattern(node);
  }

  void _checkCast(AstNode node, TypeAnnotation type) {
    if (!_collecting &&
        _page(file) &&
        type is NamedType &&
        type.name2.lexeme == 'LocalRepository') {
      _report(node, 'R03', 'as LocalRepository', type.offset);
    }
  }

  // 只识别有明确待推语义的写入和导入 API。少数回放入口的关闭操作也保留在基准里。
  void _checkTracking(MethodInvocation node) {
    final name = node.methodName.name;
    if (!const {
      'insertTransactionsBatch',
      'insertTransactionCompanion',
      'insertTransactionsBatchWithRelations',
      'deleteTransactionsBatchBySyncIds',
      'updateTransactionsBatchBySyncId',
      'importTransactionsJson',
      'importData',
      'importTransactions',
      'importAccounts',
    }.contains(name)) {
      return;
    }
    for (final arg
        in node.argumentList.arguments.whereType<NamedExpression>()) {
      if (arg.name.label.name != 'recordChanges') continue;
      final flag = arg.expression.unParenthesized;
      if (flag is BooleanLiteral && flag.value) continue;
      _report(node, flag is BooleanLiteral ? 'R09' : 'R09?',
          '$name(recordChanges: ${flag.toSource()})', arg.offset);
    }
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
    if (_automation(file)) {
      // AI 会自行保存会话、草稿与任务。只限制明确指向账务表的操作。
      final args = node.argumentList.arguments;
      String? table;
      if (source == _Origin.manager && managerWrites.contains(name)) {
        table = _table(value);
      } else if (const {'into', 'update', 'delete'}.contains(name) &&
          args.isNotEmpty &&
          source != _Origin.other) {
        table = _table(args.first);
      }
      if (const {
        'transactions',
        'accounts',
        'ledgers',
        'budgets',
        'localChanges'
      }.contains(table)) {
        _report(node, database ? 'R06' : 'R06?', '$receiver.$name($table)',
            node.methodName.offset);
      }
      return;
    }
    final ambiguousWrite = source == _Origin.unknown &&
        (receiver == 'db' || receiver == 'database');
    if (!database && name != 'transaction' && !ambiguousWrite) {
      return;
    }
    _report(node, database ? 'R04' : 'R04?', '$receiver.$name',
        node.methodName.offset);
  }

  void _report(AstNode node, String rule, String target, int offset) {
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
      rule: rule,
      file: file,
      symbol: names.reversed.join('.'),
      target: target,
      line: lines.getLocation(offset).lineNumber
    ));
  }
}

class Scan {
  final findings = <Finding>[];
  final scannedFiles = <String>{};
  final _links = <Edge>[];
  final _outgoing = <String, List<Edge>>{};
  final _moduleEntries = <String, String>{};

  void read(String file, String content) {
    final parsed =
        parseString(content: content, path: file, throwIfDiagnostics: true);
    final module = _module(file);
    if (!_allowedPath(file)) {
      findings.add(
          (rule: 'PATH', file: file, symbol: 'file', target: file, line: 1));
    } else if (module != null) {
      final entry = 'lib/modules/$module/$module.dart';
      _moduleEntries.putIfAbsent(entry, () => file);
      if (file == entry &&
          parsed.unit.declarations.isEmpty &&
          parsed.unit.directives.whereType<ExportDirective>().isEmpty) {
        findings.add(
            (rule: 'PATH', file: file, symbol: '空入口', target: entry, line: 1));
      }
    }
    if (_page(file) ||
        _automation(file) ||
        file == _rawTransactions ||
        content.contains('LocalTransactionRepository') ||
        content.contains('recordChanges') ||
        content.contains('LocalChangesCompanion') ||
        content.contains('localChanges')) {
      _CallChecks(file, parsed.lineInfo, findings).scan(parsed.unit);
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
    // 读完整棵树再判断，避免依赖 Git 或文件系统的遍历顺序。
    for (final MapEntry(key: entry, value: file) in _moduleEntries.entries) {
      if (!scannedFiles.contains(entry)) {
        findings.add((
          rule: 'PATH',
          file: file,
          symbol: '缺少公开入口',
          target: entry,
          line: 1
        ));
      }
    }
    final components = _moduleComponents(_links);
    for (final edge in _links) {
      final from = _module(edge.file);
      final component = components[from];
      final seen = <Edge>{};
      // 一条导出只展开一次，保留每个真实声明的 show / hide 范围。
      void visit(Edge current, String path) {
        if (!seen.add(current)) return;
        final to = current.target;
        final module = _module(to);
        final crosses = module != null && from != module;
        var rule = _rule(edge.file, to);
        final part = current.kind.startsWith('part');
        // 已有更具体的阻断（如 R01、R06）时不重复报 R13/R14。
        final entry = part ? null : _entryRule(edge.file, current);
        if (entry != null && rule == null) {
          findings.add((
            rule: entry,
            file: edge.file,
            symbol: edge.kind,
            target: path,
            line: edge.line
          ));
        }
        if (part &&
            (current.file.split('/')[1] != to.split('/').elementAtOrNull(1) ||
                _module(current.file) != _module(to) ||
                (_module(current.file) != null &&
                    current.file.split('/').elementAtOrNull(3) !=
                        to.split('/').elementAtOrNull(3)))) {
          rule ??= 'PART';
        }
        // 只标记直接成环的声明。中间导出与已有的深引等诊断各自单独处理。
        final cycle = rule == null &&
            current == edge &&
            crosses &&
            component != null &&
            component == components[module];
        if (cycle) rule = 'R07';
        if (rule != null) {
          findings.add((
            rule: rule,
            file: edge.file,
            symbol: cycle ? '${edge.kind}（模块循环）' : edge.kind,
            target: path,
            line: edge.line
          ));
          if (!rule.endsWith('?')) return;
        }
        // part 仅校验主库与分文件的直接关系。主库的依赖以主库本身为起点检查。
        if (part) return;
        // 公开模块可以导出自己的内部类型。该入口的导出另以自身为起点检查。
        if (crosses) return;
        // 即使只引用接口，导入了 Drift 或原始实现的旧仓储也不能带进业务模块。
        final checkContract = from != null && _repository(to);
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
