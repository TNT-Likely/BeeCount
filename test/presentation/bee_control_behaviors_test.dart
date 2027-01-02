import 'package:beecount_business_ui/beecount_business_ui.dart'
    show BeeFieldMapping, BeeImportMapping;
import 'package:beecount_business_ui/transaction_import.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(Widget child, {Brightness brightness = Brightness.light}) =>
      MaterialApp(
        theme: beeTheme(brightness: brightness),
        builder: (context, view) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.4)),
            child: view!),
        home: Scaffold(body: SingleChildScrollView(child: child)),
      );

  for (final brightness in Brightness.values) {
    testWidgets('两种导入字段都打开底部面板，关闭保留草稿，选择只回调一次 $brightness', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final changes = <String>[];
      await t.pumpWidget(host(
          Column(children: [
            BeeImportMapping(
                sourceLabel: '匹配文件列',
                fields: const [
                  BeeFieldMapping(
                      id: 'amount',
                      target: '金额',
                      source: '实付金额',
                      sourceOptions: ['实付金额', '商品金额', '带有很长备注的金额字段名称用于测试折行'])
                ],
                onChanged: (id, value) => changes.add('$id=$value')),
            BeeImportMappingField<int>(
                label: '导入账户',
                value: 1,
                options: const [
                  BeeImportOption(1, '现金'),
                  BeeImportOption(2, '银行卡')
                ],
                onChanged: (v) => changes.add('account=$v'))
          ]),
          brightness: brightness));
      for (final (label, other, expected) in [
        ('实付金额', '商品金额', 'amount=商品金额'),
        ('现金', '银行卡', 'account=2'),
      ]) {
        await t.tap(find.text(label));
        await t.pumpAndSettle();
        final sheet = find.byType(BeeSheet);
        expect(sheet, findsOneWidget);
        expect(t.getBottomLeft(sheet).dy, closeTo(568, 1));
        final selected = t
            .widgetList<BeeMenuRow>(
                find.descendant(of: sheet, matching: find.byType(BeeMenuRow)))
            .where((row) => row.selected);
        expect(selected.single.title, label);
        await t.tap(
            find.descendant(of: sheet, matching: find.byType(CloseButton)));
        await t.pumpAndSettle();
        expect(changes, isEmpty);
        expect(find.text(label), findsOneWidget);
        await t.tap(find.text(label));
        await t.pumpAndSettle();
        await t.tap(find.text(other));
        await t.pumpAndSettle();
        expect(sheet, findsNothing);
        expect(changes, [expected]);
        changes.clear();
        expect(t.takeException(), isNull);
      }
    });
  }

  testWidgets('长列表可滚动，禁用行不可选，显式清空和取消分开', (t) async {
    final changes = <int?>[];
    await t.pumpWidget(host(BeeSelectField<int?>(
        label: '列',
        compact: true,
        value: 1,
        onChanged: changes.add,
        items: [
          const BeeSegment<int?>(0, '不可用', enabled: false),
          for (var i = 1; i < 60; i++) BeeSegment<int?>(i, '列 $i'),
          const BeeSegment<int?>(null, '清空映射')
        ])));
    await t.tap(find.text('列 1'));
    await t.pumpAndSettle();
    await t.tap(find.text('不可用'));
    await t.pumpAndSettle();
    expect(find.byType(BeeSheet), findsOneWidget);
    expect(changes, isEmpty);
    await t.scrollUntilVisible(find.text('清空映射'), 260,
        scrollable: find.descendant(
            of: find.byType(BeeSheet), matching: find.byType(Scrollable)));
    await t.tap(find.text('清空映射'));
    await t.pumpAndSettle();
    expect(changes, [null]);
    expect(find.byType(BeeSheet), findsNothing);
  });
}
