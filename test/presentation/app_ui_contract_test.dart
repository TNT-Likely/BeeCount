import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/design/check_app_ui.dart' as ui;

void main() {
  final contract =
      ui.UiContract(jsonDecode(File(ui.rulesPath).readAsStringSync()));
  const path = 'lib/pages/example.dart';
  List<ui.Hit> inspect(String source) => contract.inspect(path, source);

  test('识别前缀、泛型、命名构造器和嵌套控件', () {
    final hits = inspect(r'''
import 'package:flutter/material.dart' as m;
void build() {
  m.PopupMenuButton<int>();
  const m.AlertDialog();
  m.showModalBottomSheet<int>(builder: (_) => m.ListTile());
  TextButton.icon();
  m.FilledButton.icon();
  IconButton.filled();
  Switch.adaptive();
  Radio<int>();
  DropdownButtonFormField<String>();
  new m.ChoiceChip();
  CupertinoButton.filled();
  showDialog<void>(builder: (_) => BeeDialog());
}
''');
    expect(hits.map((h) => h.name), [
      'PopupMenuButton',
      'AlertDialog',
      'showModalBottomSheet',
      'ListTile',
      'TextButton',
      'FilledButton',
      'IconButton',
      'Switch',
      'Radio',
      'DropdownButtonFormField',
      'ChoiceChip',
      'CupertinoButton',
      'showDialog'
    ]);
    expect(hits.first.line, 3);
    expect(hits.every((h) => h.path == path), isTrue);
  });

  test('注释、字符串、类型、样式方法和 Bee 组件不误报', () {
    expect(inspect(r'''
// IconButton()
/* showMenu() */
final title = 'FilterChip()';
TextButton? old;
void build() {
  TextButton.styleFrom();
  BeeIconButton();
  showBeeDialogRoute(builder: (_) => BeeDialog());
  showBeeSheet(builder: (_) => BeeChoiceChip());
}
'''), isEmpty);
  });

  test('存量按文件和调用内容逐次扣除，不能用旧额度替换、复制或搬家', () {
    const source = "final button = TextButton(child: Text('old'));";
    final old = inspect(source).single;
    final previous = ui.readInventory(ui.encodeInventory({
      path: [old.id]
    }));
    final moved =
        inspect("\nfinal button = TextButton( /* keep */ child: Text('old'));");
    expect(ui.compare(moved, previous).added, isEmpty);
    expect(ui.compare([...moved, old], previous).added, [old]);
    expect(
        ui.compare(contract.inspect('lib/other.dart', source), previous).added,
        hasLength(1));
    final edited =
        ui.compare(inspect(source.replaceFirst('old', 'new')), previous);
    expect(edited.added, hasLength(1));
    expect(edited.stale, previous);
    expect(ui.compare([], previous).stale, previous);
    expect(ui.compare([old], previous).stale, isEmpty);
  });

  test('业务包和 App 一起检查，基础组件内部、开发目录和生成文件不计入', () {
    final root = Directory.systemTemp.createTempSync('beecount-app-ui-');
    addTearDown(() => root.deleteSync(recursive: true));
    const business = 'packages/beecount_business_ui/lib/example.dart';
    for (final file in [
      path,
      business,
      'lib/dev/demo.dart',
      'lib/l10n/example.dart',
      'lib/db.g.dart',
      'lib/state.freezed.dart',
      'packages/beecount_ui/lib/primitive.dart'
    ]) {
      File.fromUri(root.uri.resolve(file))
        ..createSync(recursive: true)
        ..writeAsStringSync('final a = BackButton();');
    }
    expect(contract.scan(root).map((h) => h.path), [path, business]);
  });
}
