import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/analytics/bindings/analytics_data.dart';
import 'package:beecount/pages/main/analytics/widgets/analytics_content.dart';
import 'package:beecount/pages/main/analytics/widgets/custom_range_dialog.dart';
import 'package:beecount/pages/main/analytics_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/services/export/share_poster_data_service.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late BeeDatabase db;
  late LocalRepository repo;
  late ProviderContainer container;
  late int foodCat;

  Future<void> insertTx({
    required String type,
    required double amount,
    double? nativeAmount,
    String currency = 'CNY',
    int? categoryId,
    required DateTime at,
    bool excludeFromStats = false,
  }) async {
    final ts = at.millisecondsSinceEpoch ~/ 1000;
    await db.customStatement(
      '''INSERT INTO transactions(ledger_id,type,amount,native_amount,currency_code,category_id,happened_at,note,exclude_from_stats,exclude_from_budget)
         VALUES(1, ?, ?, ?, ?, ?, ?, '', ?, 0)''',
      [
        type,
        amount,
        nativeAmount,
        currency,
        categoryId,
        ts,
        excludeFromStats ? 1 : 0,
      ],
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'自定义测试账本','CNY')");
    foodCat =
        await repo.createCategory(name: '餐饮', kind: 'expense', icon: 'utensils');

    final today = DateUtils.dateOnly(DateTime.now());
    // Current month + recent 7d & 30d data
    await insertTx(
        type: 'expense',
        amount: 25,
        categoryId: foodCat,
        at: today.add(const Duration(hours: 10)));
    await insertTx(
        type: 'expense',
        amount: 10,
        nativeAmount: 72.5,
        currency: 'USD',
        categoryId: foodCat,
        at: today.subtract(const Duration(days: 2)).add(const Duration(hours: 12)));
    await insertTx(
        type: 'expense',
        amount: 40,
        categoryId: foodCat,
        at: today.subtract(const Duration(days: 10)).add(const Duration(hours: 12)));
    await insertTx(
        type: 'expense',
        amount: 99,
        categoryId: foodCat,
        at: today.subtract(const Duration(days: 1)).add(const Duration(hours: 12)),
        excludeFromStats: true);
    await insertTx(
        type: 'income',
        amount: 5000,
        at: today.subtract(const Duration(days: 5)).add(const Duration(hours: 9)));

    // Historical cross-year data (for monthly & yearly buckets)
    await insertTx(
        type: 'expense',
        amount: 120,
        categoryId: foodCat,
        at: DateTime(2025, 11, 15, 12));
    await insertTx(
        type: 'expense',
        amount: 200,
        categoryId: foodCat,
        at: DateTime(2025, 12, 20, 12));
    await insertTx(
        type: 'expense',
        amount: 180,
        categoryId: foodCat,
        at: DateTime(2026, 2, 10, 12));
    await insertTx(
        type: 'income',
        amount: 1000,
        at: DateTime(2025, 12, 1, 10));
    await insertTx(
        type: 'expense',
        amount: 300,
        categoryId: foodCat,
        at: DateTime(2023, 5, 1, 12));

    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      selectedMonthProvider.overrideWith(
          (ref) => DateTime(today.year, today.month, 1)),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> ready(WidgetTester t, Finder f) async {
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 30));
      if (f.evaluate().isNotEmpty) {
        await t.pump(const Duration(milliseconds: 180));
        return;
      }
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(f, findsWidgets);
  }

  Future<void> openPage(
    WidgetTester t, {
    Size size = const Size(390, 844),
    Locale locale = const Locale('zh'),
    Brightness brightness = Brightness.light,
    double textScale = 1.0,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: beeTheme(brightness: brightness),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const AnalyticsPage(),
        ),
      ),
    );
    await ready(t, find.byType(BeeAnalyticsSummary));
  }

  Future<void> closePage(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 300));
  }

  group('自定义时间数据与分桶逻辑', () {
    test('customRangeBucket 按跨度切换天/月/年', () {
      expect(
          customRangeBucket(DateTime(2026, 11, 2), DateTime(2026, 12, 1)), 'day');
      expect(
          customRangeBucket(DateTime(2026, 10, 3), DateTime(2026, 12, 1)), 'day');
      expect(customRangeBucket(DateTime(2026, 10, 1), DateTime(2026, 12, 1)),
          'month');
      expect(customRangeBucket(DateTime(2025, 1, 1), DateTime(2026, 12, 1)),
          'month');
      expect(customRangeBucket(DateTime(2023, 1, 1), DateTime(2026, 12, 1)),
          'year');
    });

    test('跨年自定义按月分桶保留上年月份且汇总均值按已发生天数算日均', () async {
      final clock = DateTime(2026, 4, 15);
      final start = DateTime(2025, 11, 1);
      final end = DateTime(2026, 3, 31);
      final res = await loadAnalyticsData(
        repo,
        ledgerId: 1,
        scope: 'custom',
        type: 'expense',
        selMonth: DateTime(2026, 4, 1),
        startDay: 1,
        customRange: (start: start, end: end),
        clock: clock,
      );
      expect(res.series, isA<List<({DateTime month, double total})>>());
      final months = res.series as List<({DateTime month, double total})>;
      expect(months.length, 5); // 2025.11, 2025.12, 2026.01, 2026.02, 2026.03
      expect(months[0].total, closeTo(120, 1e-8));
      expect(months[1].total, closeTo(200, 1e-8));
      expect(months[3].total, closeTo(180, 1e-8));
      expect(res.total, closeTo(500, 1e-8));
      final expectedDays = end.difference(start).inDays + 1;
      expect(res.elapsedDays, expectedDays);
      expect(res.average, closeTo(500 / expectedDays, 1e-8));
      expect(res.chartAverage, closeTo(500 / 5, 1e-8));

      final balance = await loadAnalyticsData(
        repo,
        ledgerId: 1,
        scope: 'custom',
        type: 'balance',
        selMonth: DateTime(2026, 4, 1),
        startDay: 1,
        customRange: (start: start, end: end),
        clock: clock,
      );
      expect(balance.incomeTotal, closeTo(1000, 1e-8));
      expect(balance.expenseTotal, closeTo(500, 1e-8));
      expect(balance.total, closeTo(500, 1e-8));
    });

    test('超 24 个月自定义区间自动按年聚合', () async {
      final res = await loadAnalyticsData(
        repo,
        ledgerId: 1,
        scope: 'custom',
        type: 'expense',
        selMonth: DateTime(2026, 4, 1),
        startDay: 1,
        customRange: (start: DateTime(2023, 1, 1), end: DateTime(2026, 3, 31)),
        clock: DateTime(2026, 4, 15),
      );
      expect(res.series, isA<List<({int year, double total})>>());
      final years = res.series as List<({int year, double total})>;
      expect(years.map((e) => e.year).toList(), [2023, 2024, 2025, 2026]);
      expect(years[0].total, closeTo(300, 1e-8));
      expect(years[2].total, closeTo(320, 1e-8));
      expect(years[3].total, closeTo(180, 1e-8));
    });

    test('AI 上下文解析支持 custom 范围', () {
      final parsed = aiChatInsightsRange({
        'source': 'insights',
        'ledgerId': 1,
        'scope': 'custom',
        'flow': 'expense',
        'start': DateTime(2026, 11, 2).toIso8601String(),
        'end': DateTime(2026, 12, 2).toIso8601String(),
      }, 1);
      expect(parsed, isNotNull);
      expect(parsed!.scope, 'custom');
      expect(parsed.start, DateTime(2026, 11, 2));
      expect(parsed.end, DateTime(2026, 12, 2));
    });

    test('分享海报数据支持自定义时间范围汇总', () async {
      final service = SharePosterDataService(
        repo,
        clock: () => DateTime(2026, 4, 15),
      );
      final data = await service.calculateCustomRangeSummary(
        ledgerId: 1,
        start: DateTime(2025, 11, 1),
        endInclusive: DateTime(2026, 3, 31),
        title: '25.11.01 - 26.03.31',
      );
      expect(data.customTitle, '25.11.01 - 26.03.31');
      expect(data.totalExpense, closeTo(500, 1e-8));
      expect(data.totalIncome, closeTo(1000, 1e-8));
      expect(data.balance, closeTo(500, 1e-8));
      expect(data.recordCount, 4);
    });
  });

  group('方案 A 轻图标入口与自定义区间交互', () {
    testWidgets('默认3段Tab+右侧轻图标，打开弹窗选预设应用、切回月并记忆上次区间',
        (t) async {
      await openPage(t);
      expect(find.text('月'), findsOneWidget);
      expect(find.text('年'), findsOneWidget);
      expect(find.text('全部'), findsOneWidget);
      final customBtn =
          find.byKey(const ValueKey('analytics-custom-range-button'));
      expect(customBtn, findsOneWidget);

      // 打开自定义弹窗 -> 取消不切换 scope
      await t.tap(customBtn);
      await t.pumpAndSettle();
      expect(find.text('自定义时间'), findsOneWidget);
      await t.tap(find.text('取消'));
      await t.pumpAndSettle();
      expect(
          t.widget<AnalyticsContent>(find.byType(AnalyticsContent)).scope,
          'month');

      // 再次打开 -> 选择近半年（按月聚合）-> 应用
      await t.tap(customBtn);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('custom-range-preset-6m')));
      await t.pump();
      expect(find.textContaining('自动按月聚合'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('custom-range-apply')));
      await ready(t, find.textContaining('按月 · 单位：CNY'));

      final content =
          t.widget<AnalyticsContent>(find.byType(AnalyticsContent));
      expect(content.scope, 'custom');
      expect(content.onPrevious, isNull);
      expect(content.onNext, isNull);
      expect(content.onPeriod, isNotNull);
      expect(find.text('上一期'), findsNothing);
      expect(find.text('下一期'), findsNothing);

      // 点击日均说明验证自定义日均文案
      await t.tap(find.text('日均支出'));
      await t.pumpAndSettle();
      expect(find.textContaining('自定义区间内截至今天已发生的天数'), findsOneWidget);
      await t.tap(find.text('知道了'));
      await t.pumpAndSettle();

      // 切回月 -> 退出自定义；再点图标保留上次区间（仍高亮近半年）
      await t.tap(find.text('月'));
      await ready(t, find.text('上一期'));
      expect(
          t.widget<AnalyticsContent>(find.byType(AnalyticsContent)).scope,
          'month');

      await t.tap(customBtn);
      await t.pumpAndSettle();
      expect(find.textContaining('自动按月聚合'), findsOneWidget);
      await t.tap(find.text('取消'));
      await t.pumpAndSettle();
      await closePage(t);
    });

    testWidgets('上半年选近半年跨年，按上年目标月的最后一天截断', (t) async {
      final end = DateTime(2027, 3, 31);
      await t.pumpWidget(MaterialApp(
        theme: beeTheme(),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SizedBox()),
      ));
      final result = showCustomRangeDialog(t.element(find.byType(Scaffold)),
          initial: (start: end, end: end), clock: end);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('custom-range-preset-6m')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('custom-range-apply')));
      await t.pumpAndSettle();
      expect(await result, (start: DateTime(2026, 9, 30), end: end));
    });

    testWidgets('非法日期区间禁用应用按钮并展示错误提示', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (ctx) => Scaffold(
              body: TextButton(
                onPressed: () => showCustomRangeDialog(
                  ctx,
                  initial: (
                    start: DateTime(2026, 12, 1),
                    end: DateTime(2026, 11, 10),
                  ),
                  clock: DateTime(2026, 12, 1),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.text('开始日期不能晚于结束日期'), findsOneWidget);
      final applyBtn =
          t.widget<BeeButton>(find.byKey(const ValueKey('custom-range-apply')));
      expect(applyBtn.onPressed, isNull);
    });

    for (final locale in [
      const Locale('zh'),
      const Locale('zh', 'TW'),
      const Locale('en'),
    ]) {
      testWidgets('320px 窄屏深色 140% 字号多语言无溢出 (${locale.toLanguageTag()})',
          (t) async {
        await openPage(
          t,
          size: const Size(320, 640),
          locale: locale,
          brightness: Brightness.dark,
          textScale: 1.4,
        );
        expect(t.takeException(), isNull);
        await t.tap(find.byKey(const ValueKey('analytics-custom-range-button')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        await t.tap(find.byKey(const ValueKey('custom-range-preset-30d')));
        await t.pump();
        await t.tap(find.byKey(const ValueKey('custom-range-apply')));
        await ready(t, find.byType(BeeAnalyticsSummary));
        expect(t.takeException(), isNull);
        await closePage(t);
      });
    }
  });
}
