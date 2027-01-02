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

  testWidgets('禁用时不弹出选择面板，禁用按钮与开关不提交', (t) async {
    await t.pumpWidget(host(const Column(children: [
      BeeSelectField<int>(
          label: '类型', items: [BeeSegment(1, '默认')], value: 1, onChanged: null),
      BeeInlineAction(onPressed: null, child: Text('删除')),
      BeeToggleRow(title: '提醒', value: false, onChanged: null),
      BeeKeypadButton(onPressed: null, child: Text('保存')),
    ])));
    for (final label in ['类型', '删除', '提醒', '保存']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    expect(find.byType(BeeSheet), findsNothing);
    expect(t.widget<BeeToggle>(find.byType(BeeToggle)).value, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets('点整行和开关各切换一次，撤销后操作不重复执行', (t) async {
    var count = 0;
    var undo = 0;
    await t.pumpWidget(host(StatefulBuilder(
        builder: (context, refresh) => Column(children: [
              BeeToggleRow(
                  title: '年度提醒',
                  value: count.isOdd,
                  onChanged: (value) {
                    expect(value, !count.isOdd);
                    refresh(() => count++);
                  }),
              BeeButton(
                  label: '静音',
                  onPressed: () => showBeeUndo(context,
                      message: '已静音', undoLabel: '撤销', onUndo: () => undo++))
            ]))));
    await t.tap(find.text('年度提醒'));
    await t.pumpAndSettle();
    expect(count, 1);
    await t.tap(find.byType(BeeToggle));
    await t.pumpAndSettle();
    expect(count, 2);
    await t.tap(find.text('静音'));
    await t.pumpAndSettle();
    expect(t.widget<SnackBar>(find.byType(SnackBar)).duration,
        const Duration(seconds: 8));
    await t.tap(find.text('撤销'));
    await t.pumpAndSettle();
    expect(undo, 1);
    expect(find.text('撤销'), findsNothing);
  });

  testWidgets('环形进度跟随父级尺寸，确定进度截断异常值', (t) async {
    await t.pumpWidget(host(const Column(children: [
      SizedBox.square(dimension: 72, child: BeeSpinner(value: 2, label: '预算')),
      BeeProgress.bar(value: double.nan),
    ])));
    final ring = find.byType(CircularProgressIndicator);
    expect(t.getSize(ring), const Size.square(72));
    expect(t.widget<CircularProgressIndicator>(ring).value, 1);
    expect(t.widget<CircularProgressIndicator>(ring).semanticsLabel, '预算');
    expect(
        t
            .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator))
            .value,
        0);
  });
}
