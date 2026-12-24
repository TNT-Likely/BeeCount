import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

Color? _legendDotColor(WidgetTester tester, int index) {
  final row = find.byKey(Key('asset-composition-legend-$index'));
  final containers = tester.widgetList<Container>(
    find.descendant(of: row, matching: find.byType(Container)),
  );
  for (final c in containers) {
    final decoration = c.decoration;
    if (decoration is BoxDecoration && decoration.shape == BoxShape.circle) {
      return decoration.color;
    }
  }
  return null;
}

void main() {
  testWidgets('下划线选择显式点击且禁用项不触发，小屏大字换行没有横滑', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected = 'all';
    await tester.pumpWidget(MaterialApp(
        theme: beeTheme(),
        home: Scaffold(
            body: MediaQuery(
                data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
                child: StatefulBuilder(
                    builder: (context, update) => SizedBox(
                        width: 185,
                        child: BeeUnderlineTabs(
                            items: const [
                              BeeSegment('all', 'All accounts'),
                              BeeSegment('assets', 'Assets'),
                              BeeSegment('disabled', 'Disabled', enabled: false)
                            ],
                            value: selected,
                            onChanged: (v) => update(() => selected = v))))))));
    await tester.tap(find.text('Assets'));
    await tester.pumpAndSettle();
    expect(selected, 'assets');
    await tester.tap(find.text('Disabled'));
    expect(selected, 'assets');
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('新版账户行的隐私覆盖原币折算和可用额度，恢复按钮不会打开详情', (tester) async {
    var details = 0, edits = 0, restores = 0;
    await tester.pumpWidget(MaterialApp(
        theme: beeTheme(brightness: Brightness.dark),
        home: Scaffold(
            body: BeeSurface(
                child: BeeCompactAccountRow(
                    name: 'Hidden foreign credit',
                    subtitle: '•• 7718',
                    amount: r'$-120.00',
                    converted: '≈ ¥-852.00',
                    hidden: true,
                    icon: const BeeLineIcon('CreditCard'),
                    onTap: () => details++,
                    onEdit: () => edits++,
                    onRestore: () => restores++,
                    restoreLabel: 'Restore',
                    includedLabel: 'Included in net worth',
                    creditLeft: r'Available $19,880.00',
                    creditRight: 'Bills 12 · Due 30',
                    progress: .006)))));
    for (final value in ['120.00', '852.00', '19,880.00']) {
      expect(find.textContaining(value, findRichText: true), findsNothing);
    }
    await tester.tap(find.text('Restore'));
    expect([details, edits, restores], [0, 0, 1]);
    await tester.tap(find.text('Hidden foreign credit'));
    expect(details, 1);
    await tester.longPress(find.text('Hidden foreign credit'));
    expect(edits, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('彩色环形资产构成过滤非正值并严格降序，点选图例可看精确金额且隐私态零泄露', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      var hidden = false;
      await tester.pumpWidget(MaterialApp(
        theme: beeTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  BeeAssetComposition(
                    totalLabel: '正余额资产',
                    totalAmount: '¥100.00',
                    items: const [
                      BeeAssetAllocation(
                        label: 'Bank',
                        value: 30,
                        amount: '¥30.00',
                      ),
                      BeeAssetAllocation(
                        label: 'Cash',
                        value: 70,
                        amount: '¥70.00',
                      ),
                      BeeAssetAllocation(
                        label: 'Negative cash',
                        value: -20,
                        amount: '¥-20.00',
                      ),
                      BeeAssetAllocation(
                        label: 'Zero',
                        value: 0,
                        amount: '¥0.00',
                      ),
                      BeeAssetAllocation(
                        label: 'Invalid',
                        value: double.nan,
                        amount: '¥NaN',
                      ),
                    ],
                    hidden: hidden,
                    note: '已排除负余额账户',
                  ),
                  TextButton(
                    onPressed: () => update(() => hidden = !hidden),
                    child: const Text('ToggleHide'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ));

      // Negative / zero / NaN filtered out
      expect(find.textContaining('Negative cash'), findsNothing);
      expect(find.textContaining('Zero'), findsNothing);
      expect(find.textContaining('Invalid'), findsNothing);
      expect(find.text('已排除负余额账户'), findsOneWidget);

      // Strictly descending: Cash (70%) above Bank (30%)
      final legend0 = find.byKey(const Key('asset-composition-legend-0'));
      final legend1 = find.byKey(const Key('asset-composition-legend-1'));
      expect(
        find.descendant(of: legend0, matching: find.text('Cash')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: legend0, matching: find.text('70.0%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: legend1, matching: find.text('Bank')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: legend1, matching: find.text('30.0%')),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(legend0).dy,
        lessThan(tester.getTopLeft(legend1).dy),
      );

      // Distinct fallback semantic colors (not faded monochrome)
      final color0 = _legendDotColor(tester, 0);
      final color1 = _legendDotColor(tester, 1);
      expect(color0, isNotNull);
      expect(color1, isNotNull);
      expect(color0, isNot(equals(color1)));

      // Unselected center readout shows total
      final center = find.byKey(const Key('asset-composition-center'));
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('¥100.00')),
        findsOneWidget,
      );

      // Tap legend 0 -> center switches to Cash exact amount & percentage
      await tester.tap(legend0);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: center, matching: find.text('Cash')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('¥70.00')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('70.0%')),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(legend0).hasFlag(SemanticsFlag.isSelected),
        isTrue,
      );
      expect(
        tester.getSemantics(legend1).hasFlag(SemanticsFlag.isSelected),
        isFalse,
      );

      // Enable privacy mode while selected -> masks selected amount with zero leakage
      await tester.tap(find.text('ToggleHide'));
      await tester.pumpAndSettle();
      expect(find.textContaining('¥70.00'), findsNothing);
      expect(find.textContaining('¥100.00'), findsNothing);
      expect(
        find.descendant(of: center, matching: find.text('••••')),
        findsOneWidget,
      );
      final donutSemantics = tester.getSemantics(
        find.byKey(const Key('asset-composition-donut')),
      );
      expect(donutSemantics.label, isNot(contains('70.00')));
      expect(donutSemantics.label, isNot(contains('100.00')));
      expect(donutSemantics.label, contains('••••'));

      // Tap legend 0 again -> deselects back to masked total
      await tester.tap(legend0);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('••••')),
        findsOneWidget,
      );
      expect(find.textContaining('100.00'), findsNothing);

      // Turn off privacy -> total restored
      await tester.tap(find.text('ToggleHide'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: center, matching: find.text('¥100.00')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('10 项输入按 Top 6 + 合并第 7 项展示，且各色块互相区分', (tester) async {
    final tenItems = [
      const BeeAssetAllocation(
          label: '现金', value: 1850, amount: '¥1,850', color: Color(0xFFF97316)),
      const BeeAssetAllocation(
          label: '银行卡',
          value: 66400,
          amount: '¥66,400',
          color: Color(0xFF3B82F6)),
      const BeeAssetAllocation(
          label: '车辆',
          value: 128000,
          amount: '¥128,000',
          color: Color(0xFFF59E0B)),
      const BeeAssetAllocation(
          label: '微信', value: 2980, amount: '¥2,980', color: Color(0xFF22C55E)),
      const BeeAssetAllocation(
          label: '投资理财',
          value: 58200,
          amount: '¥58,200',
          color: Color(0xFFEC4899)),
      const BeeAssetAllocation(
          label: '支付宝',
          value: 6320,
          amount: '¥6,320',
          color: Color(0xFF06B6D4)),
      const BeeAssetAllocation(
          label: '公积金/社保',
          value: 68400,
          amount: '¥68,400',
          color: Color(0xFF84CC16)),
      const BeeAssetAllocation(
          label: '保险',
          value: 24000,
          amount: '¥24,000',
          color: Color(0xFF14B8A6)),
      const BeeAssetAllocation(
          label: '其他账户',
          value: 3500,
          amount: '¥3,500',
          color: Color(0xFF64748B)),
      const BeeAssetAllocation(
          label: '应收款',
          value: 8000,
          amount: '¥8,000',
          color: Color(0xFF0D9488)),
    ];

    await tester.pumpWidget(MaterialApp(
      theme: beeTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 360,
          child: BeeAssetComposition(
            items: tenItems,
            hidden: false,
            totalLabel: '正余额资产',
            totalAmount: '¥36.77万',
            formatAmount: (v) => '¥${v.toStringAsFixed(0)}',
            mergedOthersLabelBuilder: (n) => '其他 ($n项)',
          ),
        ),
      ),
    ));

    // Exactly 7 legend rows: Top 6 + merged 7th ("其他 (4项)")
    final expectedOrder = [
      '车辆',
      '公积金/社保',
      '银行卡',
      '投资理财',
      '保险',
      '应收款',
      '其他 (4项)',
    ];
    final seenColors = <Color>{};
    for (var i = 0; i < expectedOrder.length; i++) {
      final row = find.byKey(Key('asset-composition-legend-$i'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.text(expectedOrder[i])),
        findsOneWidget,
      );
      final dotColor = _legendDotColor(tester, i);
      expect(dotColor, isNotNull);
      seenColors.add(dotColor!);
    }
    expect(find.byKey(const Key('asset-composition-legend-7')), findsNothing);
    expect(seenColors.length, 7);
    expect(_legendDotColor(tester, 6), const Color(0xFF94A3B8));

    // Tapping merged 7th item shows summed amount (6320+3500+2980+1850 = 14650)
    await tester.tap(find.byKey(const Key('asset-composition-legend-6')));
    await tester.pumpAndSettle();
    final center = find.byKey(const Key('asset-composition-center'));
    expect(
      find.descendant(of: center, matching: find.text('其他 (4项)')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('¥14650')),
      findsOneWidget,
    );

    // Default merged label builder produces 'Other (4)' and fallback amount when omitted
    await tester.pumpWidget(MaterialApp(
      theme: beeTheme(),
      home: Scaffold(
        body: SizedBox(
          width: 360,
          child: BeeAssetComposition(
            items: tenItems,
            hidden: false,
          ),
        ),
      ),
    ));
    expect(
      find.descendant(
        of: find.byKey(const Key('asset-composition-legend-6')),
        matching: find.text('Other (4)'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('14650.00')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('点击圆环扇区选中并可切换，点击中心空洞恢复总额', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: beeTheme(),
      home: const Scaffold(
        body: SizedBox(
          width: 340,
          child: BeeAssetComposition(
            totalLabel: '正余额资产',
            totalAmount: '¥100.00',
            items: [
              BeeAssetAllocation(
                label: 'Cash',
                value: 70,
                amount: '¥70.00',
                color: Color(0xFF3B82F6),
              ),
              BeeAssetAllocation(
                label: 'Bank',
                value: 30,
                amount: '¥30.00',
                color: Color(0xFFEC4899),
              ),
            ],
            hidden: false,
          ),
        ),
      ),
    ));

    final donut = find.byKey(const Key('asset-composition-donut'));
    final center = find.byKey(const Key('asset-composition-center'));
    final rect = tester.getRect(donut);
    expect(rect.width, 132);

    // Tap 3 o'clock on the ring (fraction 0.25 -> falls inside Cash 0..0.70)
    await tester.tapAt(rect.center + const Offset(55, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('Cash')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('¥70.00')),
      findsOneWidget,
    );

    // Tap ~10 o'clock on the ring (fraction ~0.83 -> falls inside Bank 0.70..1.0)
    await tester.tapAt(rect.center + const Offset(-45, -26));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('Bank')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('¥30.00')),
      findsOneWidget,
    );

    // Tap inside the inner hole -> clears selection back to total
    await tester.tapAt(rect.center);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('正余额资产')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('¥100.00')),
      findsOneWidget,
    );

    // Tap 3 o'clock twice -> selects then toggles off
    await tester.tapAt(rect.center + const Offset(55, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('¥70.00')),
      findsOneWidget,
    );
    await tester.tapAt(rect.center + const Offset(55, 0));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('¥100.00')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('按分组模式聚合降序展示，切换维度或缩减数据时安全重置选中状态', (tester) async {
    var groupMode = false;
    var shrinkItems = false;

    const fullItems = [
      BeeAssetAllocation(
        label: '银行卡',
        value: 66400,
        amount: '¥66,400',
        color: Color(0xFF3B82F6),
        groupKey: 'daily',
        groupLabel: '日常资金',
        groupColor: Color(0xFF3B82F6),
      ),
      BeeAssetAllocation(
        label: '支付宝',
        value: 14650,
        amount: '¥14,650',
        color: Color(0xFF06B6D4),
        groupKey: 'daily',
        groupLabel: '日常资金',
        groupColor: Color(0xFF3B82F6),
      ),
      BeeAssetAllocation(
        label: '投资理财',
        value: 92400,
        amount: '¥92,400',
        color: Color(0xFFEC4899),
        groupKey: 'investment',
        groupLabel: '投资与储蓄',
        groupColor: Color(0xFFEC4899),
      ),
      BeeAssetAllocation(
        label: '公积金',
        value: 58200,
        amount: '¥58,200',
        color: Color(0xFF84CC16),
        groupKey: 'investment',
        groupLabel: '投资与储蓄',
        groupColor: Color(0xFFEC4899),
      ),
      BeeAssetAllocation(
        label: '车辆',
        value: 128000,
        amount: '¥128,000',
        color: Color(0xFFF59E0B),
        groupKey: 'fixed',
        groupLabel: '固定与应收',
        groupColor: Color(0xFFF59E0B),
      ),
    ];

    await tester.pumpWidget(MaterialApp(
      theme: beeTheme(),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, update) => SizedBox(
            width: 360,
            child: Column(
              children: [
                BeeAssetComposition(
                  items: shrinkItems ? fullItems.take(2).toList() : fullItems,
                  hidden: false,
                  groupMode: groupMode,
                  totalLabel: '正余额资产',
                  totalAmount: '¥35.97万',
                  formatAmount: (v) => '¥${v.toStringAsFixed(0)}',
                  groupCountSubtitleBuilder: (count) => '$count 大分组',
                ),
                TextButton(
                  onPressed: () => update(() => groupMode = !groupMode),
                  child: const Text('ToggleGroup'),
                ),
                TextButton(
                  onPressed: () => update(() => shrinkItems = !shrinkItems),
                  child: const Text('ShrinkItems'),
                ),
              ],
            ),
          ),
        ),
      ),
    ));

    final center = find.byKey(const Key('asset-composition-center'));

    // Select last item (index 4) in type mode
    await tester.tap(find.byKey(const Key('asset-composition-legend-4')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('¥14,650')),
      findsOneWidget,
    );

    // Switch to groupMode -> resets selection safely and shows 3 descending groups
    await tester.tap(find.text('ToggleGroup'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('正余额资产')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: center, matching: find.text('3 大分组')),
      findsOneWidget,
    );

    // Descending group totals: 投资与储蓄 (150600) > 固定与应收 (128000) > 日常资金 (81050)
    expect(
      find.descendant(
        of: find.byKey(const Key('asset-composition-legend-0')),
        matching: find.text('投资与储蓄'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('asset-composition-legend-1')),
        matching: find.text('固定与应收'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('asset-composition-legend-2')),
        matching: find.text('日常资金'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('asset-composition-legend-3')), findsNothing);

    // Tap top group -> shows formatted sum ¥150600
    await tester.tap(find.byKey(const Key('asset-composition-legend-0')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('¥150600')),
      findsOneWidget,
    );

    // Switch back to type mode, select index 4, then shrink items to 2 -> zero RangeError
    await tester.tap(find.text('ToggleGroup'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('asset-composition-legend-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ShrinkItems'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: center, matching: find.text('正余额资产')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('asset-composition-legend-2')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('单类 100%、深色模式与 320px 1.4x 大字窄屏配标题附件均零溢出异常',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var mode = 'comp';
    await tester.pumpWidget(MaterialApp(
      theme: beeTheme(brightness: Brightness.dark),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.4)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, update) => Column(
              children: [
                BeeAssetChartSection<String>(
                  compact: true,
                  title: '资产构成',
                  titleAccessory: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: BeeCardTheme.of(context).soft,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Text(
                      '按类型 | 按分组',
                      style: TextStyle(fontSize: 10),
                    ),
                  ),
                  segments: const [
                    BeeSegment('trend', '趋势'),
                    BeeSegment('comp', '构成'),
                  ],
                  selected: mode,
                  onSelected: (v) => update(() => mode = v),
                  child: const BeeAssetComposition(
                    totalLabel: '正余额资产',
                    totalAmount: '¥66,400',
                    items: [
                      BeeAssetAllocation(
                        label: '招商银行储蓄卡超长账户名称测试',
                        value: 66400,
                        amount: '¥66,400',
                        color: Color(0xFF3B82F6),
                      ),
                    ],
                    hidden: false,
                  ),
                ),
                const SizedBox(height: 12),
                BeeAssetChartSection<String>(
                  compact: false,
                  title: '非紧凑标题与附件',
                  titleAccessory: const Text(
                    '分组视图',
                    style: TextStyle(fontSize: 11),
                  ),
                  segments: const [
                    BeeSegment('trend', '趋势'),
                    BeeSegment('comp', '构成'),
                  ],
                  selected: mode,
                  onSelected: (v) => update(() => mode = v),
                  detailLabel: '详情',
                  onDetails: () {},
                  child: const BeeAssetComposition(
                    items: [
                      BeeAssetAllocation(
                        label: '银行卡',
                        value: 52000,
                        amount: '¥52,000',
                      ),
                      BeeAssetAllocation(
                        label: '投资理财',
                        value: 28400,
                        amount: '¥28,400',
                      ),
                    ],
                    hidden: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));

    await tester.pumpAndSettle();
    expect(find.text('100.0%'), findsOneWidget);
    expect(find.text('按类型 | 按分组'), findsOneWidget);
    expect(find.text('分组视图'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
