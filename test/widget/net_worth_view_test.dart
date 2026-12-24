/// 净资产([NetWorthView])headless 冒烟测试:小/中/大三档 × 明暗,以及
/// 空趋势/空账户明细/多语言等边界数据下都不应抛异常(尤其 RenderFlex 溢出与
/// 禁用 Scrollable 的离屏渲染约束)。
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beecount/data/db.dart' show Account;
import 'package:beecount/widget/views/net_worth_view.dart';
import 'package:beecount/widget/views/widget_view_style.dart'
    show WidgetProgressBar, WidgetSparkline;
import 'package:beecount/widget/widget_data_service.dart'
    show NetWorthAccountItem;
import 'package:beecount/widget/widget_spec.dart' show HWSize;

void main() {
  Widget wrap(Widget child, Size size) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox.fromSize(size: size, child: child)),
    );
  }

  List<({DateTime date, double assets, double liabilities, double net})>
      sampleTrend() {
    final base = DateTime(2026, 6, 1);
    return List.generate(10, (i) {
      final assets = 100000.0 + i * 500;
      final liabilities = 20000.0 - i * 100;
      return (
        date: base.add(Duration(days: i)),
        assets: assets,
        liabilities: liabilities,
        net: assets - liabilities,
      );
    });
  }

  Account sampleAccount(
    int id,
    String name, {
    String currency = 'CNY',
    String type = 'bank',
  }) {
    return Account(
      id: id,
      ledgerId: 1,
      name: name,
      type: type,
      currency: currency,
      initialBalance: 0,
      sortOrder: id,
      hidden: false,
      excludeFromTotal: false,
    );
  }

  for (final dark in [false, true]) {
    group('NetWorthView.small(${dark ? "暗色" : "亮色"})', () {
      testWidgets('155x155 正常趋势数据下不抛异常', (tester) async {
        const size = Size(155, 155);
        await tester.pumpWidget(wrap(
          NetWorthView(
            size: HWSize.small,
            netWorth: 82345.67,
            totalAssets: 102345.67,
            totalLiabilities: 20000,
            baseCurrency: 'CNY',
            trend: sampleTrend(),
            rangeLabel: '近 30 天',
            themeColor: const Color(0xFFF5A623),
            redForIncome: true,
            dark: dark,
            netWorthLabel: '净资产',
            totalAssetsLabel: '总资产',
            totalLiabilitiesLabel: '总负债',
            width: size.width,
            height: size.height,
          ),
          size,
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text('净资产'), findsOneWidget);
        expect(find.text('CNY'), findsOneWidget);
        expect(find.text('+6.8%'), findsOneWidget);
        expect(find.textContaining('近 30 天'), findsOneWidget);
        expect(
          tester.widget<WidgetSparkline>(find.byType(WidgetSparkline)).filled,
          isTrue,
        );
        expect(find.byType(Scrollable), findsNothing);
      });

      testWidgets('空趋势(新账本无历史)不抛异常,环比 chip 不渲染', (tester) async {
        const size = Size(155, 155);
        await tester.pumpWidget(wrap(
          NetWorthView(
            size: HWSize.small,
            netWorth: 0,
            totalAssets: 0,
            totalLiabilities: 0,
            baseCurrency: 'CNY',
            trend: const [],
            hasAccounts: false,
            themeColor: const Color(0xFFF5A623),
            redForIncome: true,
            dark: dark,
            netWorthLabel: '净资产',
            totalAssetsLabel: '总资产',
            totalLiabilitiesLabel: '总负债',
            width: size.width,
            height: size.height,
          ),
          size,
        ));
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.text('暂无账户'), findsOneWidget);
      });
    });
  }

  group('NetWorthView.medium', () {
    testWidgets('364x169 亮色下不抛异常', (tester) async {
      const size = Size(364, 169);
      await tester.pumpWidget(wrap(
        NetWorthView(
          size: HWSize.medium,
          netWorth: 82345.67,
          totalAssets: 102345.67,
          totalLiabilities: 20000,
          baseCurrency: 'CNY',
          trend: sampleTrend(),
          themeColor: const Color(0xFFF5A623),
          redForIncome: false,
          dark: false,
          netWorthLabel: '净资产',
          totalAssetsLabel: '总资产',
          totalLiabilitiesLabel: '总负债',
          width: size.width,
          height: size.height,
        ),
        size,
      ));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('总资产'), findsOneWidget);
      expect(find.text('总负债'), findsOneWidget);
      expect(find.byType(WidgetProgressBar), findsNWidgets(2));
      expect(
        tester.widget<WidgetSparkline>(find.byType(WidgetSparkline)).filled,
        isTrue,
      );
    });

    testWidgets('负净资产(负债>资产)暗色下不抛异常', (tester) async {
      const size = Size(364, 169);
      await tester.pumpWidget(wrap(
        NetWorthView(
          size: HWSize.medium,
          netWorth: -5000,
          totalAssets: 3000,
          totalLiabilities: 8000,
          baseCurrency: 'USD',
          trend: sampleTrend(),
          themeColor: const Color(0xFFF5A623),
          redForIncome: true,
          dark: true,
          netWorthLabel: '净资产',
          totalAssetsLabel: '总资产',
          totalLiabilitiesLabel: '总负债',
          width: size.width,
          height: size.height,
        ),
        size,
      ));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('已有零余额账户时保留零金额和历史趋势', (tester) async {
    const size = Size(155, 155);
    final day = DateTime(2026, 10, 1);
    await tester.pumpWidget(wrap(
      NetWorthView(
        size: HWSize.small,
        netWorth: 0,
        totalAssets: 0,
        totalLiabilities: 0,
        baseCurrency: 'CNY',
        hasAccounts: true,
        trend: [
          (date: day, assets: 0.0, liabilities: 0.0, net: 0.0),
          (
            date: day.add(const Duration(days: 1)),
            assets: 0.0,
            liabilities: 0.0,
            net: 0.0
          ),
        ],
        themeColor: Colors.amber,
        redForIncome: true,
        dark: true,
        netWorthLabel: '净资产',
        totalAssetsLabel: '总资产',
        totalLiabilitiesLabel: '总负债',
        rangeLabel: '近 30 天',
        width: size.width,
        height: size.height,
      ),
      size,
    ));
    expect(tester.takeException(), isNull);
    expect(find.text('¥0'), findsOneWidget);
    expect(find.text('近 30 天'), findsOneWidget);
    expect(find.text('暂无账户'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });

  group('NetWorthView.large', () {
    testWidgets('364x382 亮色 + 4 条账户明细(含未折算兜底)不抛异常', (tester) async {
      const size = Size(364, 382);
      await tester.pumpWidget(wrap(
        NetWorthView(
          size: HWSize.large,
          netWorth: 82345.67,
          totalAssets: 102345.67,
          totalLiabilities: 20000,
          baseCurrency: 'CNY',
          trend: sampleTrend(),
          topAccounts: [
            NetWorthAccountItem(
              account: sampleAccount(1, '招商银行'),
              balance: 50000,
              convertedBalance: 50000,
            ),
            NetWorthAccountItem(
              account: sampleAccount(2, '支付宝余额宝'),
              balance: 30000,
              convertedBalance: 30000,
            ),
            NetWorthAccountItem(
              account: sampleAccount(3, '美元活期', currency: 'USD'),
              balance: 200000,
              convertedBalance: null, // 缺汇率,兜底原币展示
            ),
            NetWorthAccountItem(
              account: sampleAccount(4, '现金'),
              balance: 2345.67,
              convertedBalance: 2345.67,
            ),
          ],
          themeColor: const Color(0xFFF5A623),
          redForIncome: true,
          dark: false,
          netWorthLabel: '净资产',
          totalAssetsLabel: '总资产',
          totalLiabilitiesLabel: '总负债',
          width: size.width,
          height: size.height,
        ),
        size,
      ));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('招商银行'), findsOneWidget);
      // 未折算的账户仍使用原始币种。
      expect(find.text(r'$200,000'), findsOneWidget);
    });

    testWidgets('空账户明细 + 空趋势(暗色)显示占位文案,不抛异常', (tester) async {
      const size = Size(364, 382);
      await tester.pumpWidget(wrap(
        NetWorthView(
          size: HWSize.large,
          netWorth: 0,
          totalAssets: 0,
          totalLiabilities: 0,
          baseCurrency: 'CNY',
          trend: const [],
          themeColor: const Color(0xFFF5A623),
          redForIncome: true,
          dark: true,
          netWorthLabel: '净资产',
          totalAssetsLabel: '总资产',
          totalLiabilitiesLabel: '总负债',
          width: size.width,
          height: size.height,
        ),
        size,
      ));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('暂无账户'), findsOneWidget);
    });

    testWidgets('英文长文案 + 下行趋势 + 负债账户在三档尺寸与明暗下零溢出', (tester) async {
      final base = DateTime(2026, 6, 1);
      final declining = List.generate(8, (i) {
        final assets = 100000.0 - i * 1200;
        final liabilities = 20000.0 + i * 400;
        return (
          date: base.add(Duration(days: i)),
          assets: assets,
          liabilities: liabilities,
          net: assets - liabilities,
        );
      });
      final accounts = [
        NetWorthAccountItem(
          account: sampleAccount(1, 'Checking Account', type: 'bank_card'),
          balance: 68420.5,
          convertedBalance: 68420.5,
        ),
        NetWorthAccountItem(
          account: sampleAccount(2, 'Visa Credit Card', type: 'credit_card'),
          balance: -12450.25,
          convertedBalance: -12450.25,
        ),
        NetWorthAccountItem(
          account: sampleAccount(3, 'Investment Portfolio', type: 'investment'),
          balance: 23179.5,
          convertedBalance: 23179.5,
        ),
        NetWorthAccountItem(
          account: sampleAccount(4, 'Emergency Cash', type: 'cash'),
          balance: 4800,
          convertedBalance: 4800,
        ),
      ];
      for (final dark in [false, true]) {
        for (final (hwSize, canvas) in [
          (HWSize.small, const Size(155, 155)),
          (HWSize.medium, const Size(364, 169)),
          (HWSize.large, const Size(364, 382)),
        ]) {
          await tester.pumpWidget(Center(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NetWorthView(
                    size: hwSize,
                    netWorth: 68800,
                    totalAssets: 91600,
                    totalLiabilities: 22800,
                    baseCurrency: 'USD',
                    trend: declining,
                    topAccounts: accounts,
                    rangeLabel: 'Last 30 days',
                    accountsLabel: 'Account balances',
                    noAccountsLabel: 'No Accounts',
                    themeColor: const Color(0xFFF8C91C),
                    redForIncome: false,
                    dark: dark,
                    netWorthLabel: 'Net Assets',
                    totalAssetsLabel: 'Total Assets',
                    totalLiabilitiesLabel: 'Total Liabilities',
                    width: canvas.width,
                    height: canvas.height,
                  ),
                ],
              ),
            ),
          ));
          await tester.pump();
          expect(tester.takeException(), isNull,
              reason: 'NetWorthView($hwSize, dark=$dark) EN overflow/error');
          expect(find.byIcon(Icons.trending_down), findsOneWidget);
          expect(find.byType(Scrollable), findsNothing);
        }
      }
    });
  });
}
