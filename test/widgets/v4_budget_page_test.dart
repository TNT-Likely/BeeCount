import 'dart:async';
import 'package:beecount/cloud/recurring/cloud_recurring_rules.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/budget_repository.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/budget/budget_edit_page.dart';
import 'package:beecount/pages/budget/budget_page.dart';
import 'package:beecount/pages/budget/overview/bindings/budget_overview.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/services/billing/post_processor.dart';
import 'package:beecount/services/data/recurring_transaction_service.dart';
import 'package:beecount/utils/month_range.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

class _Repo extends LocalRepository {
  _Repo(super.db);
  bool fail = false;
  Completer<void>? gate;
  @override
  Future<BudgetOverview> getBudgetOverview(int ledgerId, DateTime month) async {
    await gate?.future;
    if (fail) throw StateError('synthetic budget read failure');
    return super.getBudgetOverview(ledgerId, month);
  }
}

class _BudgetUsageCloud extends FakeBeeCountCloudProvider {
  _BudgetUsageCloud(this.period);

  final DateRange period;
  final List<double> usageReads = [];

  @override
  Future<Map<String, dynamic>?> readBudgetReserveUsage(
      String ledgerId, String budgetId, double used, {String? timeZone}) async {
    usageReads.add(used);
    return {
      'period_start': period.start.toUtc().toIso8601String(),
      'period_end': period.end.toUtc().toIso8601String(),
      'recurring_reserve': 20,
      'recurring_reserve_items': [
        {
          'due_date': period.start.toIso8601String().substring(0, 10),
          'name': '云端会员',
          'amount': 20,
        },
      ],
    };
  }
}

void main() {
  DateTime? nowForBudget;
  late BeeDatabase db;
  late _Repo repo;
  late ProviderContainer c;
  late int parent, child, total, category;

  ProviderContainer makeContainer({_BudgetUsageCloud? cloud}) =>
      ProviderContainer(overrides: [
        budgetClockProvider
            .overrideWithValue(() => nowForBudget ?? DateTime.now()),
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        currentLedgerIdProvider.overrideWith((ref) => 1),
        syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
        if (cloud != null) ...[
          cloudRecurringModeProvider.overrideWith((ref) async => true),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      ]);

  setUp(() async {
    nowForBudget = null;
    SharedPreferences.setMockInitialValues(
        {'auto_sync': false, 'home_budget_card_enabled': true});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = _Repo(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,month_start_day) VALUES(1,'预算测试','USD',8)");
    parent = await repo.createCategory(
        name: '合成餐饮', kind: 'expense', icon: 'restaurant');
    child = await repo.createSubCategory(
        name: '合成午餐', kind: 'expense', parentId: parent);
    total = await repo.createBudget(
        ledgerId: 1, type: 'total', amount: 200, startDay: 1);
    category = await repo.createBudget(
        ledgerId: 1, type: 'category', categoryId: parent, amount: 100);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await db.customStatement(
        "INSERT INTO transactions(ledger_id,type,amount,native_amount,category_id,happened_at,exclude_from_stats,exclude_from_budget) VALUES(1,'expense',100,NULL,$parent,$now,0,0),(1,'expense',30,NULL,$child,$now,1,0),(1,'expense',12,85.2,$child,$now,0,0),(1,'expense',500,NULL,$parent,$now,0,1),(1,'income',99,NULL,NULL,$now,0,0)");
    c = makeContainer();
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });
  Future<void> ready(WidgetTester t, Finder f) async {
    for (var i = 0; i < 80; i++) {
      await t.pump(const Duration(milliseconds: 30));
      if (f.evaluate().isNotEmpty) {
        await t.pump(const Duration(milliseconds: 300));
        return;
      }
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(f, findsWidgets);
  }

  Future<void> open(WidgetTester t,
      {bool narrow = false, Finder? target}) async {
    t.view.physicalSize = narrow ? const Size(320, 568) : const Size(398, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await c.read(currentLedgerProvider.future);
    await t.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
            theme: beeTheme(
                brightness: narrow ? Brightness.dark : Brightness.light),
            locale: narrow ? const Locale('en') : const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(narrow ? 1.4 : 1)),
                child: child!),
            home: const BudgetPage())));
    await ready(t, target ?? find.byType(BeeBudgetOverview));
  }

  AppLocalizations l(WidgetTester t) =>
      AppLocalizations.of(t.element(find.byType(BudgetPage)));
  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 3));
  }

  Future<List<Map<String, Object?>>> tx() async =>
      (await db.customSelect('SELECT * FROM transactions ORDER BY id').get())
          .map((r) => r.data)
          .toList();
  testWidgets('原口径含子分类/历史折算/仅预算排除，原超支百分比和剩余负数完整展示', (t) async {
    final before = await tx();
    await open(t);
    final overview =
        t.widget<BeeBudgetOverview>(find.byType(BeeBudgetOverview));
    expect(overview.used, '\$215.20');
    expect(overview.remaining, '\$-15.20');
    expect(overview.progress, closeTo(1.076, 1e-9));
    expect(overview.tone, BeeBudgetTone.exceeded);
    expect(overview.negativeRemaining, true);
    final cat =
        t.widget<BeeBudgetCategoryRow>(find.byType(BeeBudgetCategoryRow));
    expect(cat.percent, '215%');
    expect(cat.amounts, '\$215 / \$100');
    expect(cat.onTap, isNotNull);
    expect(await tx(), before);
    await close(t);
  });
  testWidgets('新增、总预算编辑和分类预算编辑沿用原路由与对象', (t) async {
    await open(t);
    await t.tap(find.text(l(t).commonEdit));
    await ready(t, find.byType(BudgetEditPage));
    expect(t.widget<BudgetEditPage>(find.byType(BudgetEditPage)).budget!.id,
        total);
    await close(t);
  });
  test('自动入账后，同一个预算页面能读到新的已用金额', () async {
    final now = DateTime.now();
    await repo.addRecurringTransaction(
        ledgerId: 1,
        type: 'expense',
        categoryId: child,
        amount: 100,
        frequency: 'monthly',
        interval: 1,
        dayOfMonth: now.day,
        startDate: now);
    final before = (await c.read(budgetOverviewProvider.future))!.totalBudget!;
    final affected =
        await RecurringTransactionService.generatePendingTransactionsStatic(
            repository: repo);
    expect(affected, {1});
    await PostProcessor.runC(c, ledgerId: 1);
    final after = (await c.read(budgetOverviewProvider.future))!.totalBudget!;
    expect(after.used, closeTo(before.used + 100, 0.001));
    expect(after.remaining, closeTo(before.remaining - 100, 0.001));
  });

  testWidgets('点击预留标题和金额都能逐笔查看，关闭后不改流水', (t) async {
    final now = DateTime.now();
    for (final entry in [('音乐会员', 20.0), ('视频会员', 80.0)]) {
      await repo.addRecurringTransaction(
          ledgerId: 1,
          type: 'expense',
          note: entry.$1,
          amount: entry.$2,
          frequency: 'monthly',
          interval: 1,
          dayOfMonth: now.day,
          startDate: now);
    }
    final before = await tx();
    await open(t);
    await t.tap(find.text('预留本期周期支出'));
    await ready(t, find.text('周期支出预留'));
    for (final entry in ['周期支出预留', '\$100.00']) {
      final trigger = find.text(entry);
      await t.ensureVisible(trigger);
      await t.tap(trigger);
      await t.pumpAndSettle();
      expect(find.text('本期预留明细'), findsOneWidget);
      final sheet = find.byType(BeeSheet);
      for (final label in [
        '音乐会员',
        '视频会员',
        '\$20.00',
        '\$80.00',
        '\$100.00',
        '共 2 笔 · 合计'
      ]) {
        expect(find.descendant(of: sheet, matching: find.text(label)),
            findsOneWidget);
      }
      final date = now.toIso8601String().substring(0, 10).replaceAll('-', '/');
      expect(find.text(date), findsNWidgets(2));
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      expect(sheet, findsNothing);
    }
    expect(await tx(), before);
    await close(t);
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('预留不可用时保留原剩余天数，日均不显示虚假可用金额', (t) async {
    final now = DateTime.now();
    await repo.addRecurringTransaction(
        ledgerId: 1,
        type: 'expense',
        currencyCode: 'EUR',
        amount: 100,
        frequency: 'monthly',
        interval: 1,
        dayOfMonth: now.day,
        startDate: now);
    await open(t);
    final card = find.byType(BeeBudgetOverview);
    final before = t.widget<BeeBudgetOverview>(card);
    await t.tap(find.text('预留本期周期支出'));
    await ready(t, find.text(l(t).budgetReserveUnavailable));
    final after = t.widget<BeeBudgetOverview>(card);
    expect(after.daysLabel, before.daysLabel);
    expect(after.dailyLabel, l(t).budgetDailyAvailable('—'));
    expect(find.text('可支配'), findsNothing);
    await close(t);
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('同账期自动补记刷新时，金额和打开的明细维持上一份快照', (t) async {
    final now = DateTime.now();
    await repo.updateBudget(total, amount: 1000);
    await repo.addRecurringTransaction(
      ledgerId: 1,
      type: 'expense',
      note: '本地会员',
      amount: 20,
      frequency: 'monthly',
      interval: 1,
      dayOfMonth: now.day,
      startDate: now,
      endDate: now,
    );
    await open(t);
    await t.tap(find.text('预留本期周期支出'));
    await ready(t, find.text('周期支出预留'));
    await t.tap(find.text('周期支出预留'));
    await t.pumpAndSettle();
    final card = find.byType(BeeBudgetOverview, skipOffstage: false);
    final before = t.widget<BeeBudgetOverview>(card);
    expect(find.text('本地会员'), findsOneWidget);

    repo.gate = Completer<void>();
    await db.transaction(() async {
      await db.customStatement(
          "INSERT INTO transactions(ledger_id,type,amount,happened_at) VALUES(1,'expense',20,?)",
          [now.millisecondsSinceEpoch ~/ 1000]);
      await db.update(db.recurringTransactions).write(
          RecurringTransactionsCompanion(lastGeneratedDate: Value(now)));
    });
    c.read(statsRefreshProvider.notifier).state++;
    await t.pump();
    expect(c.read(budgetOverviewProvider).isLoading, isTrue);
    final during = t.widget<BeeBudgetOverview>(card);
    expect(during.used, before.used);
    expect(during.daysLabel, before.daysLabel);
    expect(during.dailyLabel, before.dailyLabel);
    expect(find.text('本地会员'), findsOneWidget);
    expect(find.text(r'$764.80', skipOffstage: false), findsOneWidget);
    expect(find.text(l(t).budgetReserveUnavailable, skipOffstage: false),
        findsNothing);

    repo.gate!.complete();
    await ready(t, find.text('本期没有待入账的周期支出'));
    final after = t.widget<BeeBudgetOverview>(card);
    expect(after.used, r'$235.20');
    expect(find.descendant(
        of: find.byWidget(after.footer!, skipOffstage: false),
        matching: find.text(r'$764.80', skipOffstage: false),
        skipOffstage: false), findsOneWidget);
    await close(t);
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}));

  testWidgets('同账期云端概览重载保留明细且不重复请求预留', (t) async {
    await db.customStatement("UPDATE ledgers SET sync_id='qa-budget' WHERE id=1");
    final cloud = _BudgetUsageCloud(periodContaining(DateTime.now(), 8));
    c.dispose();
    c = makeContainer(cloud: cloud);
    await open(t);
    await t.tap(find.text('预留本期周期支出'));
    await ready(t, find.text('周期支出预留'));
    await t.tap(find.text('周期支出预留'));
    await t.pumpAndSettle();
    expect(find.text('云端会员'), findsOneWidget);
    expect(cloud.usageReads, [215.2]);

    repo.gate = Completer<void>();
    c.read(statsRefreshProvider.notifier).state++;
    await t.pump();
    expect(c.read(budgetOverviewProvider).isLoading, isTrue);
    expect(find.text('云端会员'), findsOneWidget);
    expect(cloud.usageReads, [215.2]);

    repo.gate!.complete();
    for (var i = 0; i < 30 && c.read(budgetOverviewProvider).isLoading; i++) {
      await t.pump(const Duration(milliseconds: 30));
    }
    expect(c.read(budgetOverviewProvider).isLoading, isFalse);
    expect(find.text('云端会员'), findsOneWidget);
    expect(cloud.usageReads, [215.2]);
    await close(t);
  });

  for (final resume in [false, true]) {
    testWidgets('打开的预留明细随账期更新，后台恢复=$resume', (t) async {
      nowForBudget = DateTime(2027, 1, 7, 23, 59, 30);
      for (final day in [7, 8]) {
        await repo.addRecurringTransaction(
            ledgerId: 1,
            type: 'expense',
            note: '扣款$day',
            amount: day.toDouble(),
            frequency: 'monthly',
            interval: 1,
            dayOfMonth: day,
            startDate: DateTime(2027, 1, day),
            endDate: DateTime(2027, 1, day));
      }
      final before = await tx();
      await open(t);
      await t.tap(find.text('预留本期周期支出'));
      await ready(t, find.text('周期支出预留'));
      await t.tap(find.text('周期支出预留'));
      await t.pumpAndSettle();
      expect(find.text('扣款7'), findsOneWidget);
      expect(find.text('扣款8'), findsNothing);
      if (resume) {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      }
      repo.gate = Completer<void>();
      nowForBudget = DateTime(2027, 1, 8, 0, 0, 1);
      if (resume) {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      } else {
        await t.pump(const Duration(seconds: 31));
      }
      await t.pump();
      // Don't pair a new period's reserve with the previous period's balance.
      final stale =
          find.text('可支配', skipOffstage: false).evaluate().isNotEmpty ||
              find.text('扣款7').evaluate().isNotEmpty ||
              find.text('扣款8').evaluate().isNotEmpty;
      repo.gate!.complete();
      await ready(t, find.text('扣款8'));
      expect(stale, isFalse);
      expect(find.textContaining('2027/01/08 – 2027/02/07'), findsOneWidget);
      expect(find.text('扣款7'), findsNothing);
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      await ready(t, find.text('\$8.00'));
      expect(find.text('剩余 31 天（含今天）'), findsOneWidget);
      expect(await tx(), before);
      await close(t);
    },
        variant: const TargetPlatformVariant(
            {TargetPlatform.iOS, TargetPlatform.android}));
  }

  testWidgets('预留明确为零时仍可查看空清单', (t) async {
    await open(t);
    await t.tap(find.text('预留本期周期支出'));
    await ready(t, find.text('周期支出预留'));
    await t.tap(find.text('周期支出预留'));
    await t.pumpAndSettle();
    expect(find.text('本期没有待入账的周期支出'), findsOneWidget);
    expect(find.text('共 0 笔 · 合计'), findsOneWidget);
    await close(t);
  });

  testWidgets('周期预留默认关闭，开启后仅影响可支配余额和日均额度', (t) async {
    final today = DateTime.now();
    await repo.addRecurringTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 100,
        frequency: 'monthly',
        interval: 1,
        dayOfMonth: today.day,
        startDate: today);
    final before = await tx();
    await open(t);
    final toggle = find.text('预留本期周期支出');
    expect(toggle, findsOneWidget);
    expect(find.text('可支配'), findsNothing);
    await t.ensureVisible(toggle);
    await t.tap(toggle);
    await ready(t, find.text('可支配'));
    expect(find.text('\$100.00'), findsOneWidget);
    expect(find.text('\$-115.20'), findsOneWidget);
    final card = t.widget<BeeBudgetOverview>(find.byType(BeeBudgetOverview));
    expect(card.remaining, '\$-15.20');
    expect(card.daysLabel, contains('含今天'));
    expect(card.dailyLabel, l(t).budgetDailyAvailable('\$0.00'));
    expect(await tx(), before);
    await t.ensureVisible(toggle);
    await t.tap(toggle);
    await t.pumpAndSettle();
    expect(find.text('可支配'), findsNothing);
    await close(t);
  });
  testWidgets('分类预算点击带原预算对象，首页显示开关真实持久化', (t) async {
    await open(t);
    final strings = l(t);
    await t.ensureVisible(find.text(strings.budgetShowOnHome));
    await t.pump();
    await t.tap(find.text(strings.budgetShowOnHome));
    await t.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getBool('home_budget_card_enabled'),
        false);
    await t.ensureVisible(find.byType(BeeBudgetCategoryRow));
    await t.pump();
    await t.tap(find.byType(BeeBudgetCategoryRow));
    await ready(t, find.byType(BudgetEditPage));
    expect(t.widget<BudgetEditPage>(find.byType(BudgetEditPage)).budget!.id,
        category);
    await close(t);
  });
  testWidgets('共享编辑者只读金额，隐藏新增和编辑且保留本人首页偏好', (t) async {
    await db.customStatement(
        "UPDATE ledgers SET is_shared=1,my_role='editor' WHERE id=1");
    await open(t);
    expect(find.byTooltip(l(t).commonAdd), findsNothing);
    expect(t.widget<BeeBudgetOverview>(find.byType(BeeBudgetOverview)).onEdit,
        isNull);
    expect(
        t.widget<BeeBudgetCategoryRow>(find.byType(BeeBudgetCategoryRow)).onTap,
        isNull);
    expect(find.text(l(t).budgetShowOnHome), findsOneWidget);
    expect(find.text(l(t).budgetReserveToggle), findsOneWidget);
    await close(t);
  });
  testWidgets('320英文深色140%大字和长金额，剩余天数/日均/开关全部可达', (t) async {
    await open(t, narrow: true);
    await t.ensureVisible(find.text(l(t).budgetShowOnHome));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await close(t);
  });
  for (final shared in [false, true]) {
    testWidgets('仅有分类预算时显示原用量并遵守编辑权限 shared=$shared', (t) async {
      // 模拟云端只同步了分类预算，直接删除总预算行以避开主动删除的级联。
      await db.customStatement('DELETE FROM budgets WHERE id = ?', [total]);
      if (shared) {
        await db.customStatement(
            "UPDATE ledgers SET is_shared=1,my_role='editor' WHERE id=1");
      }
      await open(t, target: find.byType(BeeBudgetCategoryRow));
      final row =
          t.widget<BeeBudgetCategoryRow>(find.byType(BeeBudgetCategoryRow));
      expect(row.amounts, '\$215 / \$100');
      expect(find.byType(BeeBudgetOverview), findsNothing);
      expect(find.text(l(t).budgetEmptyHint), findsNothing);
      expect(find.text(l(t).budgetReserveToggle), findsNothing);
      if (shared) {
        expect(row.onTap, isNull);
        expect(find.byTooltip(l(t).commonAdd), findsNothing);
      } else {
        expect(find.byTooltip(l(t).commonAdd), findsOneWidget);
        await t.tap(find.byType(BeeBudgetCategoryRow));
        await ready(t, find.byType(BudgetEditPage));
        expect(t.widget<BudgetEditPage>(find.byType(BudgetEditPage)).budget!.id,
            category);
      }
      await close(t);
    });
    testWidgets('原空预算 shared=$shared 保留原所有者新增权限与路由', (t) async {
      await repo.deleteBudget(total);
      if (shared) {
        await db.customStatement(
            "UPDATE ledgers SET is_shared=1,my_role='editor' WHERE id=1");
      }
      final before = await tx();
      await open(t, target: find.byType(BeeEmptyState));
      final strings = l(t);
      expect(find.text(strings.budgetEmptyHint), findsOneWidget);
      if (shared) {
        expect(find.text(strings.budgetAddTotal), findsNothing);
        expect(find.byTooltip(strings.commonAdd), findsNothing);
      } else {
        await t.tap(find.text(strings.budgetAddTotal));
        await ready(t, find.byType(BudgetEditPage));
        expect(t.widget<BudgetEditPage>(find.byType(BudgetEditPage)).budget,
            isNull);
      }
      expect(await tx(), before);
      await close(t);
    });
  }
  testWidgets('原仓库读取失败可重试，恢复后读真实原用量', (t) async {
    repo.fail = true;
    await open(t, target: find.byType(BeeEmptyState));
    expect(
        find.textContaining('synthetic budget read failure'), findsOneWidget);
    repo.fail = false;
    await t.tap(find.text(l(t).v4RecordingRetry));
    await ready(t, find.byType(BeeBudgetOverview));
    expect(t.widget<BeeBudgetOverview>(find.byType(BeeBudgetOverview)).used,
        '\$215.20');
    await close(t);
  });
  testWidgets('加载不误展示空预算，完成后显示真实数据', (t) async {
    repo.gate = Completer<void>();
    await open(t, target: find.byType(CircularProgressIndicator));
    expect(find.byType(BeeEmptyState), findsNothing);
    repo.gate!.complete();
    await ready(t, find.byType(BeeBudgetOverview));
    expect(t.widget<BeeBudgetOverview>(find.byType(BeeBudgetOverview)).used,
        '\$215.20');
    await close(t);
  });
  test('预算周期跟随账本8日起始且左闭右开，忽略历史预算startDay', () async {
    await db.customStatement('DELETE FROM transactions');
    for (final entry in [
      (DateTime(2026, 10, 7, 23, 59, 59), 100),
      (DateTime(2026, 10, 8), 2),
      (DateTime(2026, 11, 7, 23, 59, 59), 3),
      (DateTime(2026, 11, 8), 200)
    ]) {
      await db.customStatement(
          "INSERT INTO transactions(ledger_id,type,amount,category_id,happened_at) VALUES(1,'expense',?, ?, ?)",
          [entry.$2, child, entry.$1.millisecondsSinceEpoch ~/ 1000]);
    }
    expect((await repo.getBudgetUsage(total, DateTime(2026, 10, 20))).used, 5);
    expect(
        (await repo.getBudgetUsage(category, DateTime(2026, 10, 20))).used, 5);
  });
  test('原70/90/100阈值映射与超过100%语义保留', () {
    for (final (used, expected) in [
      (69, BeeBudgetTone.normal),
      (70, BeeBudgetTone.warning),
      (90, BeeBudgetTone.danger),
      (100, BeeBudgetTone.exceeded),
      (150, BeeBudgetTone.exceeded)
    ]) {
      expect(budgetTone(BudgetUsage(used: used.toDouble(), budget: 100)),
          expected);
    }
  });
}
