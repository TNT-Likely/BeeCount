library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/widget/views/consumption_rhythm_view.dart';
import 'package:beecount/widget/views/widget_view_style.dart';
import 'package:beecount/widget/widget_card_builder.dart';
import 'package:beecount/widget/widget_data_service.dart';
import 'package:beecount/widget/widget_spec.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });
  const size = Size(364, 169);

  List<DailyWidgetActivity> activity() => List.generate(
        30,
        (index) => DailyWidgetActivity(
          date: DateTime(2026, 8, index + 1),
          expenseTotal: switch (index % 4) {
            0 => 0,
            1 => 12,
            2 => 45,
            _ => 120
          },
          hasRecord: index.isEven,
        ),
      );

  Widget wrap(Widget child) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
            child:
                SizedBox(width: size.width, height: size.height, child: child)),
      );

  Widget renderHarness(Widget child) => Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [child],
        ),
      );

  for (final dark in [false, true]) {
    testWidgets('364x169 ${dark ? "暗色" : "亮色"}显示热力图和节奏提示', (tester) async {
      await tester.pumpWidget(wrap(ConsumptionRhythmView(
        activity: activity(),
        themeColor: const Color(0xFFF5A623),
        dark: dark,
        titleLabel: '消费节奏',
        stableLabel: '消费很均匀',
        increaseLabel: '比上周更快',
        decreaseLabel: '比上周更稳',
        emptyLabel: '本月还没有支出',
        width: size.width,
        height: size.height,
      )));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('消费节奏'), findsOneWidget);
      expect(find.text('Last 30 days'), findsOneWidget);
      final grid = find.byKey(const ValueKey('widget-rhythm-grid'));
      final cells =
          find.descendant(of: grid, matching: find.byType(DecoratedBox));
      expect(cells, findsNWidgets(30));
      final first = tester.getRect(cells.at(0)),
          tenth = tester.getRect(cells.at(9));
      final nextRow = tester.getRect(cells.at(10));
      expect(tenth.top, closeTo(first.top, .01));
      expect(tenth.left, greaterThan(first.right));
      expect(nextRow.top, greaterThan(first.bottom));
      expect(nextRow.left, closeTo(first.left, .01));
    });
  }

  testWidgets('无支出时显示明确的空状态文案', (tester) async {
    final empty = List.generate(
        30,
        (index) => DailyWidgetActivity(
            date: DateTime(2026, 8, index + 1),
            expenseTotal: 0,
            hasRecord: false));
    await tester.pumpWidget(wrap(ConsumptionRhythmView(
      activity: empty,
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '消费节奏',
      stableLabel: '消费很均匀',
      increaseLabel: '比上周更快',
      decreaseLabel: '比上周更稳',
      emptyLabel: '本月还没有支出',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('本月还没有支出'), findsOneWidget);
  });

  testWidgets('home_widget 离屏布局下 30 个热力格宽高均大于 0', (tester) async {
    await tester.pumpWidget(renderHarness(ConsumptionRhythmView(
      activity: activity(),
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '消费节奏',
      stableLabel: '消费很均匀',
      increaseLabel: '比上周更快',
      decreaseLabel: '比上周更稳',
      emptyLabel: '本月还没有支出',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();

    final decoratedBoxes = tester
        .renderObjectList<RenderBox>(find.descendant(
          of: find.byType(ConsumptionRhythmView),
          matching: find.byType(DecoratedBox),
        ))
        .toList();
    expect(decoratedBoxes.length, greaterThanOrEqualTo(30));
    expect(
      decoratedBoxes,
      everyElement(predicate<RenderBox>(
        (box) => box.size.width > 0 && box.size.height > 0,
      )),
    );
    expect(find.byType(Scrollable), findsNothing);
  });

  testWidgets('最新一天热力格带描边，底部显示语义胶囊与 4 阶图例', (tester) async {
    List<DailyWidgetActivity> makeDays(double prevDaily, double recentDaily) =>
        List.generate(30, (index) {
          final expense = index >= 23
              ? recentDaily
              : index >= 16
                  ? prevDaily
                  : 20.0;
          return DailyWidgetActivity(
            date: DateTime(2026, 8, index + 1),
            expenseTotal: expense,
            hasRecord: expense > 0,
          );
        });

    for (final (label, prev, recent, icon) in [
      ('比上周更稳', 100.0, 50.0, Icons.south_east_rounded),
      ('比上周更快', 50.0, 100.0, Icons.north_east_rounded),
      ('消费很均匀', 80.0, 82.0, Icons.horizontal_rule_rounded),
    ]) {
      await tester.pumpWidget(wrap(ConsumptionRhythmView(
        activity: makeDays(prev, recent),
        themeColor: const Color(0xFFF5A623),
        dark: false,
        titleLabel: '消费节奏',
        stableLabel: '消费很均匀',
        increaseLabel: '比上周更快',
        decreaseLabel: '比上周更稳',
        emptyLabel: '本月还没有支出',
        lessLabel: '少',
        moreLabel: '多',
        width: size.width,
        height: size.height,
      )));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text(label), findsOneWidget);
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.text('少'), findsOneWidget);
      expect(find.text('多'), findsOneWidget);
      // 标题 meta + 底部趋势胶囊共 2 个 WidgetCardPill
      expect(find.byType(WidgetCardPill), findsNWidgets(2));

      final grid = find.byKey(const ValueKey('widget-rhythm-grid'));
      final cells =
          find.descendant(of: grid, matching: find.byType(DecoratedBox));
      expect(cells, findsNWidgets(30));
      final latestDecoration =
          tester.widget<DecoratedBox>(cells.at(29)).decoration as BoxDecoration;
      final earlierDecoration =
          tester.widget<DecoratedBox>(cells.at(0)).decoration as BoxDecoration;
      expect(latestDecoration.border, isNotNull);
      expect(earlierDecoration.border, isNull);
    }
  });

  testWidgets('WidgetCardBuilder.rhythm 在简中/繁中/英文与明暗模式下均无溢出', (tester) async {
    for (final locale in [
      const Locale('zh'),
      const Locale('zh', 'TW'),
      const Locale('en'),
    ]) {
      final l = lookupAppLocalizations(locale);
      for (final dark in [false, true]) {
        final builder = WidgetCardBuilder(
          spec: WidgetSpec.consumptionRhythmMedium,
          canvas: size,
          l: l,
          dark: dark,
          color: const Color(0xFFF5A623),
          redForIncome: false,
          today: DateTime(2026, 8, 30),
        );
        await tester.pumpWidget(renderHarness(builder.rhythm(activity())));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(l.widgetRhythmLess), findsOneWidget);
        expect(find.text(l.widgetRhythmMore), findsOneWidget);
        expect(find.byType(Scrollable), findsNothing);
      }
    }
  });
}
