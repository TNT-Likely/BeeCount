library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/widget/views/bee_trail_view.dart';
import 'package:beecount/widget/views/widget_view_style.dart';
import 'package:beecount/widget/widget_card_builder.dart';
import 'package:beecount/widget/widget_data_service.dart';
import 'package:beecount/widget/widget_spec.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });
  const size = Size(155, 155);

  List<DailyWidgetActivity> activity({bool empty = false}) => List.generate(
        30,
        (index) => DailyWidgetActivity(
          date: DateTime(2026, 8, index + 1),
          expenseTotal: 0,
          hasRecord: !empty && index >= 25,
        ),
      );

  Widget wrap(Widget child) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
            child:
                SizedBox(width: size.width, height: size.height, child: child)),
      );

  /// 与 HomeWidget.renderFlutterWidget 一致的离屏布局结构。固定 SizedBox
  /// 冒烟测试无法暴露 Column 给子节点松散横向约束时 CustomPaint 宽度归零。
  Widget renderHarness(Widget child) => Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [child],
        ),
      );

  for (final dark in [false, true]) {
    testWidgets('155x155 ${dark ? "暗色" : "亮色"}显示连续记账和完成率', (tester) async {
      await tester.pumpWidget(wrap(BeeTrailView(
        activity: activity(),
        themeColor: const Color(0xFFF5A623),
        dark: dark,
        titleLabel: '记账连续蜂迹',
        streakSuffix: '天',
        completionLabel: '近 28 天完成率',
        emptyLabel: '今天记一笔，点亮第一格',
        width: size.width,
        height: size.height,
      )));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('记账连续蜂迹'), findsOneWidget);
      expect(find.text('5 天'), findsOneWidget);
      expect(find.text('近 28 天完成率'), findsOneWidget);
      final grid = tester.getRect(find.byType(CustomPaint));
      expect(grid.width, greaterThan(100));
      expect(grid.height, greaterThan(30));
      expect(grid.top, greaterThan(tester.getRect(find.text('5 天')).bottom));
      expect(grid.bottom, lessThan(tester.getRect(find.text('近 28 天完成率')).top));
    });
  }

  testWidgets('较长英文完成率标签换行，完整保留百分比和蜂巢', (tester) async {
    const label = '28-day recording rate';
    await tester.pumpWidget(wrap(BeeTrailView(
      activity: activity(),
      themeColor: const Color(0xFFF5A623),
      dark: true,
      titleLabel: 'Record Bee Trail',
      streakSuffix: 'days',
      completionLabel: label,
      emptyLabel: '',
      width: size.width,
      height: size.height,
    )));
    final footer = tester.getRect(find.text(label));
    final grid = tester.getRect(find.byType(CustomPaint));
    expect(tester.takeException(), isNull);
    expect(footer.height, greaterThan(15));
    expect(footer.right, lessThan(tester.getRect(find.text('18%')).left));
    expect(grid.height, greaterThan(25));
    expect(grid.bottom, lessThan(footer.top));
  });

  testWidgets('没有记账历史时显示引导文案', (tester) async {
    await tester.pumpWidget(wrap(BeeTrailView(
      activity: activity(empty: true),
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '记账连续蜂迹',
      streakSuffix: '天',
      completionLabel: '本月完成率',
      emptyLabel: '今天记一笔，点亮第一格',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('今天记一笔，点亮第一格'), findsOneWidget);
  });

  testWidgets('home_widget 离屏布局下蜂巢画布宽高均大于 0', (tester) async {
    await tester.pumpWidget(renderHarness(BeeTrailView(
      activity: activity(),
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '记账连续蜂迹',
      streakSuffix: '天',
      completionLabel: '本月完成率',
      emptyLabel: '今天记一笔，点亮第一格',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();

    final paint = tester.renderObject<RenderBox>(find.byType(CustomPaint));
    expect(paint.size.width, greaterThan(0));
    expect(paint.size.height, greaterThan(0));
  });

  testWidgets('仅最早两天有记录时，28 天蜂巢显示为空状态', (tester) async {
    final oldestOnly = List.generate(
      30,
      (index) => DailyWidgetActivity(
        date: DateTime(2026, 8, index + 1),
        expenseTotal: 0,
        hasRecord: index < 2,
      ),
    );
    await tester.pumpWidget(wrap(BeeTrailView(
      activity: oldestOnly,
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '记账连续蜂迹',
      streakSuffix: '天',
      completionLabel: '本月完成率',
      emptyLabel: '今天记一笔，点亮第一格',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();

    expect(find.text('今天记一笔，点亮第一格'), findsOneWidget);
    expect(find.text('7%'), findsNothing);
  });

  testWidgets('连记中胶囊仅在 streak > 0 显示，底部附完成率进度条', (tester) async {
    await tester.pumpWidget(wrap(BeeTrailView(
      activity: activity(),
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: '记账连续蜂迹',
      streakSuffix: '天',
      completionLabel: '近 28 天完成率',
      emptyLabel: '今天记一笔，点亮第一格',
      activeBadgeLabel: '连记中',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(WidgetCardPill), findsOneWidget);
    expect(find.text('连记中'), findsOneWidget);
    final bar = tester.widget<WidgetProgressBar>(find.byType(WidgetProgressBar));
    expect(bar.height, 3.5);
    expect(bar.fraction, closeTo(5 / 28, 0.001));
    expect(find.byType(Scrollable), findsNothing);

    // 最近一天未记账(streak == 0)但历史有记录时，隐藏 activeBadgeLabel。
    final brokenStreak = List.generate(
      28,
      (index) => DailyWidgetActivity(
        date: DateTime(2026, 8, index + 1),
        expenseTotal: 0,
        hasRecord: index < 20,
      ),
    );
    await tester.pumpWidget(wrap(BeeTrailView(
      activity: brokenStreak,
      themeColor: const Color(0xFFF5A623),
      dark: true,
      titleLabel: '记账连续蜂迹',
      streakSuffix: '天',
      completionLabel: '近 28 天完成率',
      emptyLabel: '今天记一笔，点亮第一格',
      activeBadgeLabel: '连记中',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('0 天'), findsOneWidget);
    expect(find.text('连记中'), findsNothing);
    expect(find.byType(WidgetProgressBar), findsOneWidget);
  });

  testWidgets('英文长完成率标签搭配 Active 胶囊与进度条仍保持蜂巢高度且无溢出', (tester) async {
    const label = '28-day recording rate';
    await tester.pumpWidget(renderHarness(BeeTrailView(
      activity: activity(),
      themeColor: const Color(0xFFF5A623),
      dark: false,
      titleLabel: 'Record Bee Trail',
      streakSuffix: 'days',
      completionLabel: label,
      emptyLabel: '',
      activeBadgeLabel: 'Active',
      width: size.width,
      height: size.height,
    )));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('Active'), findsOneWidget);
    expect(find.byType(WidgetProgressBar), findsOneWidget);
    final grid = tester.getRect(find.byType(CustomPaint));
    expect(grid.height, greaterThan(25));
    expect(grid.width, greaterThan(100));
    expect(find.byType(Scrollable), findsNothing);
  });

  testWidgets('WidgetCardBuilder.trail 覆盖简中/繁中/英文与明暗模式', (tester) async {
    for (final locale in [
      const Locale('zh'),
      const Locale('zh', 'TW'),
      const Locale('en'),
    ]) {
      final l = lookupAppLocalizations(locale);
      for (final dark in [false, true]) {
        final builder = WidgetCardBuilder(
          spec: WidgetSpec.beeTrailSmall,
          canvas: size,
          l: l,
          dark: dark,
          color: const Color(0xFFF5A623),
          redForIncome: false,
          today: DateTime(2026, 8, 30),
        );
        await tester.pumpWidget(renderHarness(builder.trail(activity())));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(l.widgetBeeTrailActive), findsOneWidget);
        expect(find.byType(WidgetProgressBar), findsOneWidget);
        expect(find.byType(Scrollable), findsNothing);
      }
    }
  });
}
