import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:flutter_test/flutter_test.dart';

Iterable<String> _dependencies(String source) sync* {
  final unit = parseString(content: source, throwIfDiagnostics: true).unit;
  for (final directive in unit.directives.whereType<NamespaceDirective>()) {
    for (final literal in [
      directive.uri,
      for (final branch in directive.configurations) branch.uri,
    ]) {
      final value = literal.stringValue;
      if (value == null) throw FormatException('无法确定展示包依赖');
      yield Uri.parse(value).normalizePath().toString();
    }
  }
}

void main() {
  test('只读取真实指令，同时核验条件导入和导出的每个分支', () {
    expect(_dependencies("""
      /// An adapter can import 'dart:io' separately.
      import 'package:flutter/widgets.dart' if (dart.library.io) 'package:http/http.dart';
      export 'dart:async' if (dart.library.io) 'dart:io';
      const example = "export 'package:beecount/providers.dart';";
    """), [
      'package:flutter/widgets.dart',
      'package:http/http.dart',
      'dart:async',
      'dart:io',
    ]);
  });

  test('两个纯表现组件包不依赖App、Riverpod、Repo或网络服务', () {
    for (final name in ['beecount_ui', 'beecount_business_ui']) {
      final allowed = ['package:flutter/', 'package:beecount_ui/'];
      if (name == 'beecount_ui') allowed.add('package:flutter_svg/');
      final root = Directory('packages/$name/lib');
      final prefix =
          '${root.resolveSymbolicLinksSync()}${Platform.pathSeparator}';
      final files = root
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      for (final file in files) {
        for (final path in _dependencies(file.readAsStringSync())) {
          final uri = Uri.parse(path);
          final reason = '${file.path}: $path';
          if (uri.scheme == 'dart') {
            expect(uri.path, isNot('io'), reason: reason);
          } else if (uri.scheme == 'package') {
            expect(allowed.any(path.startsWith), isTrue, reason: reason);
          } else {
            expect(uri.hasScheme || uri.hasAbsolutePath || uri.hasAuthority,
                isFalse,
                reason: reason);
            final target = File.fromUri(file.absolute.uri.resolveUri(uri))
                .resolveSymbolicLinksSync();
            expect(target.startsWith(prefix), isTrue, reason: reason);
          }
        }
      }
    }
  });
}
