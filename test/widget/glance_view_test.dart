import 'package:beecount/widget/views/glance_view.dart';
import 'package:beecount/widget/views/widget_view_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const largeExpense = 'HK\$9,999,999.99';

Widget card(Widget child) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: child),
    );

Finder money(String value) =>
    find.byWidgetPredicate((w) => w is WidgetCardMoney && w.amount == value);

void main() {
  testWidgets('小号底栏完整显示英文月份标签', (tester) async {
    const labels = ["Month's Expense", "Month's Income"];
    await tester.pumpWidget(card(GlanceView.small(
      todayExpense: '¥24.85',
      monthExpense: '¥100.25',
      monthIncome: '¥50.00',
      themeColor: Colors.cyan,
      redForIncome: false,
      dark: false,
      todayLabel: 'Today',
      todayExpenseLabel: 'Expense',
      monthExpenseLabel: labels.first,
      monthIncomeLabel: labels.last,
      width: 155,
      height: 155,
    )));
    expect(tester.takeException(), isNull);
    for (final label in labels) {
      final text = tester.widget<Text>(find.text(label));
      expect(text.maxLines, isNull);
      expect(tester.getSize(find.text(label)).height, greaterThan(16));
    }
    expect(tester.getRect(money('¥100.25')).bottom,
        closeTo(tester.getRect(money('¥50.00')).bottom, 0.01));
    expect(tester.widget<WidgetCardMoney>(money('¥24.85')).color,
        widgetExpenseColor(false, dark: false));
    expect(tester.widget<WidgetCardMoney>(money('¥100.25')).color,
        widgetExpenseColor(false, dark: false));
    expect(tester.widget<WidgetCardMoney>(money('¥50.00')).color,
        widgetIncomeColor(false, dark: false));
  });
  for (final dark in [false, true]) {
    testWidgets('中号按系统画布居中，软卡网格、描边、语义色与快速记账徽标 ($dark)',
        (tester) async {
      final height = dark ? 182.0 : 169.0;
      await tester.pumpWidget(card(GlanceView.medium(
        todayExpense: largeExpense,
        todayIncome: 'HK\$0.00',
        monthExpense: 'HK\$32,456.78',
        monthIncome: 'HK\$100,000.00',
        themeColor: Colors.indigo,
        redForIncome: !dark,
        dark: dark,
        titleLabel: 'Overview',
        monthSuffix: '',
        periodLabel: 'Nov',
        currencyCode: 'HKD',
        todayExpenseLabel: "Today's expense",
        todayIncomeLabel: "Today's income",
        monthExpenseLabel: "Month's Expense",
        monthIncomeLabel: "Month's Income",
        width: 364,
        height: height,
      )));

      expect(tester.takeException(), isNull);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Nov · HKD'), findsOneWidget);
      expect(
          tester.widget<WidgetCardHeading>(find.byType(WidgetCardHeading)).accent,
          Colors.indigo);
      final surface = tester.getRect(find.byType(WidgetCardSurface));
      expect(surface.size, const Size(364, 169));
      expect(surface.center, tester.getRect(find.byType(GlanceView)).center);
      final surfaceContainer = tester.widget<Container>(find
          .descendant(
            of: find.byType(WidgetCardSurface),
            matching: find.byType(Container),
          )
          .first);
      final border =
          (surfaceContainer.decoration! as BoxDecoration).border! as Border;
      expect(border.top.width, 1);
      expect(border.top.color, widgetCardBorder(dark));
      expect(tester.getCenter(money(largeExpense)).dx,
          lessThan(surface.center.dx));
      expect(tester.getCenter(money('HK\$0.00')).dx,
          greaterThan(surface.center.dx));
      expect(tester.getTopLeft(money('HK\$32,456.78')).dy,
          greaterThan(tester.getTopLeft(money(largeExpense)).dy));

      final expenseColor = widgetExpenseColor(!dark, dark: dark);
      final incomeColor = widgetIncomeColor(!dark, dark: dark);
      final plusIcons = tester
          .widgetList<Icon>(find.byIcon(Icons.add_rounded))
          .map((icon) => icon.color)
          .toList();
      expect(plusIcons, [
        expenseColor.withValues(alpha: 0.72),
        incomeColor.withValues(alpha: 0.72),
      ]);
      final circleDots = tester
          .widgetList<Container>(find.byType(Container))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.shape == BoxShape.circle)
          .map((d) => d.color)
          .toList();
      expect(circleDots, [expenseColor, incomeColor]);
      final grayBoxes = tester
          .widgetList<Container>(find.byType(Container))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color == widgetCardSoft(dark));
      expect(grayBoxes, isEmpty);
      expect(tester.widget<WidgetCardMoney>(money(largeExpense)).color,
          expenseColor);
      expect(tester.widget<WidgetCardMoney>(money('HK\$0.00')).color,
          incomeColor);
      expect(tester.widget<WidgetCardMoney>(money('HK\$32,456.78')).color,
          expenseColor);
      expect(tester.widget<WidgetCardMoney>(money('HK\$100,000.00')).color,
          incomeColor);
    });

    testWidgets('小号突出今日支出并保留长金额、语义色和两个月度字段 ($dark)', (tester) async {
      await tester.pumpWidget(card(GlanceView.small(
        todayExpense: largeExpense,
        monthExpense: 'HK\$100,000.00',
        monthIncome: 'HK\$0.00',
        themeColor: Colors.indigo,
        redForIncome: true,
        dark: dark,
        todayLabel: 'Today',
        titleLabel: dark ? 'Overview' : '',
        todayExpenseLabel: "Today's expense",
        monthExpenseLabel: 'Monthly expense',
        monthIncomeLabel: 'Monthly income',
        width: 155,
        height: 155,
      )));
      expect(tester.takeException(), isNull);
      expect(find.text(dark ? 'Overview' : 'Today'), findsOneWidget);
      final primary = tester.widget<WidgetCardMoney>(money(largeExpense));
      final monthly = tester.widget<WidgetCardMoney>(money('HK\$100,000.00'));
      final monthlyIncome = tester.widget<WidgetCardMoney>(money('HK\$0.00'));
      expect(primary.fontSize, greaterThan(monthly.fontSize));
      expect(primary.color, widgetExpenseColor(true, dark: dark));
      expect(monthly.color, widgetExpenseColor(true, dark: dark));
      expect(monthlyIncome.color, widgetIncomeColor(true, dark: dark));
      expect(tester.getRect(money(largeExpense)).bottom,
          lessThan(tester.getRect(money('HK\$100,000.00')).top));
      expect(tester.getCenter(money('HK\$100,000.00')).dx,
          lessThan(tester.getCenter(money('HK\$0.00')).dx));
    });
  }

  testWidgets('简中/繁中/英文与 1.4x 字号缩放下中/小号零溢出', (tester) async {
    final locales = [
      ('收支速览', '今日支出', '今日收入', '本月支出', '本月收入', '11月', 'CNY'),
      ('收支速覽', '今日支出', '今日收入', '本月支出', '本月收入', '11月', 'TWD'),
      (
        'Overview',
        "Today's Expense",
        "Today's Income",
        "Month's Expense",
        "Month's Income",
        'Nov',
        'HKD'
      ),
    ];
    for (final (title, te, ti, me, mi, period, code) in locales) {
      for (final small in [false, true]) {
        await tester.pumpWidget(MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
          child: card(small
              ? GlanceView.small(
                  todayExpense: largeExpense,
                  monthExpense: largeExpense,
                  monthIncome: largeExpense,
                  themeColor: Colors.amber,
                  redForIncome: false,
                  dark: false,
                  todayLabel: title,
                  titleLabel: title,
                  todayExpenseLabel: te,
                  monthExpenseLabel: me,
                  monthIncomeLabel: mi,
                  width: 155,
                  height: 155,
                )
              : GlanceView.medium(
                  todayExpense: largeExpense,
                  todayIncome: largeExpense,
                  monthExpense: largeExpense,
                  monthIncome: largeExpense,
                  themeColor: Colors.amber,
                  redForIncome: false,
                  dark: false,
                  titleLabel: title,
                  periodLabel: period,
                  currencyCode: code,
                  todayExpenseLabel: te,
                  todayIncomeLabel: ti,
                  monthExpenseLabel: me,
                  monthIncomeLabel: mi,
                  width: 364,
                  height: 169,
                )),
        ));
        expect(tester.takeException(), isNull,
            reason: 'locale=$title small=$small');
      }
    }
  });
}
