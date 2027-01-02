import 'dart:async';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/report/annual_report_page.dart';
import 'package:beecount/pages/report/annual/annual_reminder.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/pages/report/annual/widgets/annual_report_sections.dart';
import 'package:beecount_business_ui/annual_report.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget host(Widget child) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child);

class _ReportRepository extends LocalRepository {
  _ReportRepository(super.db);

  Completer<void>? pending;

  @override
  Future<(double, double)> yearlyTotals(
      {required int ledgerId, required int year}) async {
    await pending?.future;
    return super.yearlyTotals(ledgerId: ledgerId, year: year);
  }
}

Widget reportLauncher() => host(Builder(
    builder: (context) => Scaffold(
        body: TextButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const AnnualReportPage(initialYear: 2025))),
            child: const Text('Open report')))));

void main() {
  setUpAll(() => initializeDateFormatting());
  group('年度账单刷新', () {
    late BeeDatabase db;
    late _ReportRepository repo;
    late int ledger;
    late ProviderContainer container;
    final poster = find.byKey(const ValueKey('annual-generate-poster'));

    setUp(() async {
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = _ReportRepository(db);
      ledger = await repo.createLedger(name: '日常', currency: 'CNY');
      container = ProviderContainer(overrides: [
        repositoryProvider.overrideWithValue(repo),
        currentLedgerIdProvider.overrideWith((ref) => ledger),
      ]);
    });
    tearDown(() async {
      container.dispose();
      await db.close();
    });

    Future<int> spend(double amount) => repo.addTransaction(
        ledgerId: ledger,
        type: 'expense',
        amount: amount,
        happenedAt: DateTime(2025, 6, 1));

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container, child: reportLauncher()));
      await tester.tap(find.text('Open report'));
      await tester.pumpAndSettle();
    }

    testWidgets('退出后补记、编辑或删除，重开同一年不再沿用旧金额或空结果', (tester) async {
      Future<void> check(String expected) async {
        await open(tester);
        expect(find.text(expected), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('annual-close')));
        await tester.pumpAndSettle();
        expect(find.byType(AnnualReportPage), findsNothing);
      }

      await check('No data for 2025');
      final first = await spend(10);
      await check('¥10.00');
      final second = await spend(20);
      await check('¥30.00');
      await repo.updateTransaction(id: second, type: 'expense', amount: 50);
      await check('¥60.00');
      await repo.deleteTransaction(first);
      await repo.deleteTransaction(second);
      await check('No data for 2025');
    });

    testWidgets('同账本刷新保留页面并暂停海报生成，切换账本不显示上一账本的金额', (tester) async {
      await spend(10);
      await open(tester);
      await spend(20);
      repo.pending = Completer<void>();
      container.read(statsRefreshProvider.notifier).state++;
      await tester.pump();
      expect(find.text('¥10.00'), findsOneWidget);
      expect(tester.widget<BeeButton>(poster).onPressed, isNull);

      repo.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text('¥30.00'), findsOneWidget);
      expect(tester.widget<BeeButton>(poster).onPressed, isNotNull);

      final other = await repo.createLedger(name: '出差');
      repo.pending = Completer<void>();
      container.read(currentLedgerIdProvider.notifier).state = other;
      await tester.pump();
      expect(find.text('¥30.00'), findsNothing);
      expect(poster, findsNothing);
      repo.pending!.complete();
      await tester.pumpAndSettle();
      expect(find.text('No data for 2025'), findsOneWidget);
    });
  });

  test(
      'provider preserves custom annual period, ledger isolation and native comparison',
      () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    final repo = LocalRepository(db);
    final a = await repo.createLedger(name: 'QA Taiwan', currency: 'TWD');
    final b = await repo.createLedger(name: 'QA Japan', currency: 'JPY');
    await repo.updateLedger(id: a, monthStartDay: 10);
    await repo.addTransaction(
        ledgerId: a,
        type: 'expense',
        amount: 999,
        happenedAt: DateTime(2025, 1, 9));
    final converted = await repo.addTransaction(
        ledgerId: a,
        type: 'expense',
        amount: 5,
        currencyCode: 'USD',
        nativeAmount: 150,
        happenedAt: DateTime(2025, 1, 10));
    await repo.addTransaction(
        ledgerId: a,
        type: 'expense',
        amount: 1000,
        currencyCode: 'JPY',
        nativeAmount: 20,
        happenedAt: DateTime(2026, 1, 9));
    await repo.addTransaction(
        ledgerId: a,
        type: 'expense',
        amount: 999,
        happenedAt: DateTime(2026, 1, 10));
    await repo.addTransaction(
        ledgerId: b,
        type: 'expense',
        amount: 5000,
        happenedAt: DateTime(2025, 1, 11));
    final c = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => a)
    ]);
    try {
      final report = (await c.read(annualReportDataProvider(2025).future))!;
      expect(report.currencyCode, 'TWD');
      expect(report.totalRecords, 2);
      expect(report.totalExpense, 170);
      expect(report.largestExpense!.id, converted);
      expect(report.largestExpense!.currencyCode, 'USD');
      expect(report.monthlyData.first.expense, 150);
      expect(report.monthlyData.last.expense, 20);
      c.read(currentLedgerIdProvider.notifier).state = b;
      final other = (await c.read(annualReportDataProvider(2025).future))!;
      expect(other.currencyCode, 'JPY');
      expect(other.totalExpense, 5000);
      expect(other.totalRecords, 1);
    } finally {
      c.dispose();
      await db.close();
    }
  });
  test('monthStartDay 更新后即使未递增 statsRefreshProvider 也会重算年度账单', () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    final repo = LocalRepository(db);
    final ledgerId = await repo.createLedger(name: '周期测试', currency: 'CNY');
    await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 100,
      happenedAt: DateTime(2025, 1, 9),
    );
    await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 200,
      happenedAt: DateTime(2025, 1, 15),
    );
    final c = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => ledgerId),
    ]);
    final monthStartDaySub = c.listen(currentMonthStartDayProvider, (_, __) {});
    final reportSub = c.listen(annualReportDataProvider(2025), (_, __) {});
    try {
      await c.read(currentLedgerProvider.future);
      expect(c.read(currentMonthStartDayProvider), 1);
      final before = (await c.read(annualReportDataProvider(2025).future))!;
      expect(before.totalExpense, 300);
      expect(before.totalRecords, 2);

      final dayUpdated = Completer<int>();
      final waitDay = c.listen<int>(currentMonthStartDayProvider, (_, next) {
        if (next == 10 && !dayUpdated.isCompleted) {
          dayUpdated.complete(next);
        }
      });
      await repo.updateLedger(id: ledgerId, monthStartDay: 10);
      await dayUpdated.future.timeout(const Duration(seconds: 5));
      waitDay.close();
      await Future<void>.delayed(Duration.zero);

      final after = (await c.read(annualReportDataProvider(2025).future))!;
      expect(after.totalExpense, 200);
      expect(after.totalRecords, 1);
    } finally {
      reportSub.close();
      monthStartDaySub.close();
      c.dispose();
      await db.close();
    }
  });
  testWidgets(
      'old initial year, empty result and loading retain accessible controls',
      (tester) async {
    final completer = Completer<AnnualReportData?>();
    await tester.pumpWidget(ProviderScope(overrides: [
      annualReportDataProvider(2010).overrideWith((ref) => completer.future)
    ], child: host(const AnnualReportPage(initialYear: 2010))));
    await tester.pump();
    expect(find.byKey(const ValueKey('annual-close')), findsOneWidget);
    expect(find.text('2010'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    completer.complete(null);
    await tester.pumpAndSettle();
    expect(find.text('No data for 2010'), findsOneWidget);
    expect(find.byKey(const ValueKey('annual-generate-poster')), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('年度选择面板保留历史年份，关闭不切换，选中后更新报表', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 568);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(ProviderScope(overrides: [
      annualClockProvider.overrideWithValue(() => DateTime(2027, 1, 2)),
      for (final year in [2010, 2027])
        annualReportDataProvider(year).overrideWith((ref) async => null),
    ], child: host(const AnnualReportPage(initialYear: 2010))));
    await t.pumpAndSettle();
    final picker = find.byKey(const ValueKey('annual-year'));
    expect(t.widget<BeeSelectField<int>>(picker).value, 2010);
    await t.tap(picker);
    await t.pumpAndSettle();
    expect(find.byType(BeeSheet), findsOneWidget);
    expect(
        t
            .widgetList<BeeMenuRow>(find.byType(BeeMenuRow))
            .where((it) => it.selected)
            .single
            .title,
        '2010');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('No data for 2010'), findsOneWidget);
    await t.tap(picker);
    await t.pumpAndSettle();
    await t.tap(find.text('2027'));
    await t.pumpAndSettle();
    expect(t.widget<BeeSelectField<int>>(picker).value, 2027);
    expect(find.text('No data for 2027'), findsOneWidget);
    expect(find.byType(BeeSheet), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('failed report can retry without replacing page', (tester) async {
    int calls = 0;
    await tester.pumpWidget(ProviderScope(overrides: [
      annualReportDataProvider(2025).overrideWith((ref) async {
        calls++;
        if (calls == 1) throw StateError('QA synthetic failure');
        return null;
      })
    ], child: host(const AnnualReportPage(initialYear: 2025))));
    await tester.pumpAndSettle();
    expect(find.textContaining('QA synthetic failure'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('No data for 2025'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('all chapters remain readable at 320px and 1.4 text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const data = AnnualReportData(
        year: 2025,
        currencyCode: 'TWD',
        totalDays: 123,
        totalRecords: 345,
        totalIncome: 12345678.9,
        totalExpense: 999999.1,
        netSavings: 11345679.8,
        topExpenseCategories: [],
        monthlyData: [(month: 1, income: 12345678.9, expense: 999999.1)]);
    for (var i = 0; i < 7; i++) {
      await tester.pumpWidget(host(Builder(
          builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.4)),
              child: Scaffold(
                  backgroundColor: BeeCardTheme.of(context).canvas,
                  body: annualReportSections(context, data,
                      monthStartDay: 10, now: DateTime(2026, 1, 10))[i])))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'chapter $i');
    }
  });
  testWidgets(
      'twelve-month trend adapts to narrow columns at system text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final scale in [1.4, 2.0]) {
      await tester.pumpWidget(host(Builder(
          builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Scaffold(
                    body: Padding(
                        padding: const EdgeInsets.all(32),
                        child: BeeAnnualTrend(
                            points: List.generate(
                                12,
                                (i) => BeeAnnualTrendPoint(
                                    label: '${i + 1}',
                                    amount: 'TWD 100',
                                    fraction: 1))))),
              ))));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final scroll = find.byType(SingleChildScrollView);
      expect(scroll, findsOneWidget);
      await tester.drag(scroll, const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('12')).right,
          lessThanOrEqualTo(tester.getRect(scroll).right));
      expect(MediaQuery.textScalerOf(tester.element(find.text('12'))).scale(11),
          11 * scale);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets('cancelling generation never pops the annual report underneath',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    const data = AnnualReportData(
        year: 2025,
        totalDays: 1,
        totalRecords: 1,
        totalIncome: 20,
        totalExpense: 10,
        netSavings: 10,
        topExpenseCategories: [],
        monthlyData: [(month: 1, income: 20.0, expense: 10.0)]);
    await tester.pumpWidget(ProviderScope(overrides: [
      annualReportDataProvider(2025).overrideWith((ref) async => data),
      currentMonthStartDayProvider.overrideWithValue(1),
    ], child: reportLauncher()));
    await tester.tap(find.text('Open report'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('annual-generate-poster')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 20));
      final button = tester.widget<BeeButton>(
          find.byKey(const ValueKey('annual-generate-poster')));
      if (button.onPressed != null) break;
    }
    expect(find.byType(AnnualReportPage), findsOneWidget);
    expect(find.byType(BeeAnnualPosterPreview), findsNothing);
    expect(
        tester
            .widget<BeeButton>(
                find.byKey(const ValueKey('annual-generate-poster')))
            .onPressed,
        isNotNull);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
  testWidgets('poster privacy and native action callbacks obey busy state',
      (tester) async {
    var privacy = 0, save = 0, share = 0, close = 0;
    Widget preview(bool busy) => host(BeeAnnualPosterPreview(
        title: 'QA annual',
        closeLabel: 'Close',
        privacyLabel: 'Hide income',
        saveLabel: 'Save',
        shareLabel: 'Share',
        preview: const SizedBox(width: 120, height: 180),
        onPrivacy: () => privacy++,
        onSave: () => save++,
        onShare: () => share++,
        onClose: () => close++,
        busy: busy));
    await tester.pumpWidget(preview(false));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('annual-poster-privacy')));
    await tester.tap(find.byKey(const ValueKey('annual-poster-save')));
    await tester.tap(find.byKey(const ValueKey('annual-poster-share')));
    expect([privacy, save, share], [1, 1, 1]);
    await tester.pumpWidget(preview(true));
    await tester.pump();
    for (final id in ['privacy', 'save', 'share']) {
      final finder = find.byKey(ValueKey('annual-poster-$id'));
      expect(
          id == 'privacy'
              ? tester.widget<ButtonStyleButton>(finder).onPressed
              : tester.widget<BeeButton>(finder).onPressed,
          isNull);
    }
    expect(close, 0);
    expect(tester.takeException(), isNull);
  });
}
