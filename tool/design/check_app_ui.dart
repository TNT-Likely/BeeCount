// Run from the App root after flutter pub get. Use --audit for file:line inventory.
import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:crypto/crypto.dart';

const rulesPath = 'tool/design/contracts/app-ui.json';
const baselinePath = 'tool/design/native-control-baseline.json';

typedef Hit = ({String path, int line, String name, String id});
typedef Inventory = Map<String, List<String>>;

class UiContract {
  UiContract(Map<String, dynamic> config)
      : roots = List<String>.from(config['roots']),
        exclude = List<String>.from(config['exclude']) {
    for (final rule in config['rules']) {
      for (final String call in rule['calls']) {
        if (rules.containsKey(call)) throw FormatException('重复规则 $call');
        rules[call] = (group: rule['group'], use: rule['use']);
      }
    }
  }

  final List<String> roots, exclude;
  final rules = <String, ({String group, String use})>{};

  List<Hit> inspect(String path, String source) {
    final unit = parseString(content: source, path: path).unit;
    final visitor = _Controls(this, path, unit);
    unit.accept(visitor);
    return visitor.hits;
  }

  List<Hit> scan(Directory root) {
    final hits = <Hit>[];
    for (final dir in roots) {
      final files = Directory.fromUri(root.uri.resolve('$dir/'))
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final path = file.uri.path.substring(root.absolute.uri.path.length);
        if (exclude.any(path.startsWith) ||
            path.endsWith('.g.dart') ||
            path.endsWith('.freezed.dart')) {
          continue;
        }
        final source = file.readAsStringSync();
        if (rules.keys.any(source.contains)) hits.addAll(inspect(path, source));
      }
    }
    return hits;
  }
}

class _Controls extends RecursiveAstVisitor<void> {
  _Controls(this.contract, this.path, this.unit);
  final UiContract contract;
  final String path;
  final CompilationUnit unit;
  final hits = <Hit>[];

  void record(String name, AstNode call) {
    if (!contract.rules.containsKey(name)) return;
    // Fingerprint Dart tokens rather than offsets. Comments and formatting
    // outside string literals do not invalidate historical occurrences.
    final tokens = <String>[];
    for (var t = call.beginToken;; t = t.next!) {
      tokens.add(t.lexeme);
      if (t == call.endToken) break;
    }
    final hash = sha256.convert(utf8.encode(jsonEncode(tokens))).toString();
    hits.add((
      path: path,
      line: unit.lineInfo.getLocation(call.offset).lineNumber,
      name: name,
      id: '$name:${hash.substring(0, 16)}'
    ));
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    record(node.constructorName.type.name2.lexeme, node);
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    // Without resolution, Dart also parses implicit constructors as calls.
    final method = node.methodName.name;
    if (contract.rules.containsKey(method)) {
      record(method, node);
    } else if (method != 'styleFrom') {
      final target = node.realTarget;
      if (target is Identifier) record(target.name.split('.').last, node);
    }
    super.visitMethodInvocation(node);
  }
}

Inventory readInventory(String source) =>
    (jsonDecode(source) as Map<String, dynamic>)
        .map((path, ids) => MapEntry(path, List<String>.from(ids)));

String encodeInventory(Inventory entries) =>
    '{\n${entries.entries.map((e) => '  ${jsonEncode(e.key)}: ${jsonEncode(e.value)}').join(',\n')}\n}\n';

({List<Hit> added, Inventory stale}) compare(List<Hit> hits, Inventory legacy) {
  final remaining = legacy.map((path, ids) => MapEntry(path, [...ids]));
  final added = <Hit>[];
  for (final hit in hits) {
    if (remaining[hit.path]?.remove(hit.id) != true) added.add(hit);
  }
  remaining.removeWhere((_, ids) => ids.isEmpty);
  return (added: added, stale: remaining);
}

void main(List<String> args) {
  final contract = UiContract(jsonDecode(File(rulesPath).readAsStringSync()));
  final hits = contract.scan(Directory.current);
  final baseline = File(baselinePath);
  final legacy = readInventory(baseline.readAsStringSync());
  final diff = compare(hits, legacy);
  for (final hit in args.contains('--audit') ? hits : diff.added) {
    final rule = contract.rules[hit.name]!;
    stdout.writeln(
        '${hit.path}:${hit.line}  ${rule.group}  ${hit.name} → ${rule.use}');
  }
  if (diff.added.isNotEmpty) {
    stderr.writeln('新增或改写的原生控件 ${diff.added.length} 处，请按 App 组件契约迁移。');
    exitCode = 1;
  }
  if (diff.stale.isNotEmpty) {
    if (args.contains('--prune') && diff.added.isEmpty) {
      for (final entry in diff.stale.entries) {
        final ids = legacy[entry.key]!;
        for (final id in entry.value) {
          ids.remove(id);
        }
        if (ids.isEmpty) legacy.remove(entry.key);
      }
      baseline.writeAsStringSync(encodeInventory(legacy));
    } else {
      stderr.writeln(
          '以下文件的旧记录已失效，请运行 dart tool/design/check_app_ui.dart --prune');
      stderr.writeln(diff.stale.keys.join('\n'));
      exitCode = 1;
    }
  }
  stdout.writeln(
      'App UI · ${hits.length} 处直接调用，涉及 ${hits.map((h) => h.path).toSet().length} 个文件');
}
