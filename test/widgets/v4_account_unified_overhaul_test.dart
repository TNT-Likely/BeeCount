import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/account/detail/controllers/account_detail_controller.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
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

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,my_role,is_shared) VALUES(1,'日常个人账本','CNY','owner',0)");
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
    await repo.upsertAutoRates(
      base: 'CNY',
      rateDate: '2026-12-24',
      rates: {'USD': '7.1'},
      source: 'synthetic-local',
      fetchedAt: DateTime.now().toUtc(),
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> ready(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (target.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    expect(target, findsWidgets);
  }

  Future<void> openOverview(WidgetTester tester,
      {Size size = const Size(398, 844),
      double scale = 1,
      Brightness brightness = Brightness.light,
      Locale locale = const Locale('zh')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: beeTheme(brightness: brightness),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const AccountsPage(),
      ),
    ));
    await ready(tester, find.byType(BeeAssetSummary));
  }

  AccountDetailController detailModel(WidgetTester tester) =>
      (tester.state(find.byType(AccountDetailPage)) as dynamic).c
          as AccountDetailController;

  Future<void> waitDetailLoaded(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && detailModel(tester).loading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await tester.pumpAndSettle();
  }

  Future<void> openDetail(WidgetTester tester, int accountId,
      {Size size = const Size(398, 844),
      double scale = 1,
      Brightness brightness = Brightness.light,
      Locale locale = const Locale('zh')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final account = (await repo.getAccount(accountId))!;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: beeTheme(brightness: brightness),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: AccountDetailPage(account: account),
      ),
    ));
    await waitDetailLoaded(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('资产总览按4大分组展示、可折叠，且不计入账户带徽标并跳过分组小计与净资产', (tester) async {
    await repo.createAccount(
        ledgerId: 1, name: '招商储蓄卡', type: 'bank_card', initialBalance: 40000);
    await repo.createAccount(
        ledgerId: 1, name: '杭州房贷', type: 'loan', initialBalance: -100000);
    await repo.createAccount(
        ledgerId: 1, name: '沪深300定投', type: 'investment', initialBalance: 50000);
    await repo.createAccount(
        ledgerId: 1,
        name: '杭州公积金',
        type: 'social_fund',
        initialBalance: 68400,
        excludeFromTotal: true);
    await repo.createAccount(
        ledgerId: 1, name: '应收老张', type: 'receivable', initialBalance: 5000);

    await openOverview(tester);
    final l = AppLocalizations.of(tester.element(find.byType(AccountsPage)));

    // 净资产汇总跳过不计入账户，且底部给出不计入数量提示
    final summary =
        tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.assets, ['95,000']);
    expect(summary.liabilities, ['100,000']);
    expect(summary.balances.single.text, '-5,000');
    expect(summary.footnote, l.accountExcludedSummaryCount(1));

    // 4 大分组均存在
    for (final key in [
      'account-group-daily',
      'account-group-liability',
      'account-group-investment',
      'account-group-fixedReceivable',
    ]) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 220,
          scrollable: find.byType(Scrollable).first, maxScrolls: 20);
      expect(find.byKey(ValueKey(key)), findsOneWidget);
    }

    // 投资与储蓄分组：带「含不计入」角标，且分组小计只计入 50,000（不含 68,400）
    await tester.scrollUntilVisible(
        find.byKey(const ValueKey('account-group-investment')), -200,
        scrollable: find.byType(Scrollable).first, maxScrolls: 20);
    expect(find.byKey(const ValueKey('group-has-excluded-investment')),
        findsOneWidget);
    expect(
        tester
            .widget<Text>(
                find.byKey(const ValueKey('account-group-subtotal-investment')))
            .data,
        '¥50,000');
    final excludedRow = tester.widget<BeeCompactAccountRow>(
        find.byWidgetPredicate(
            (w) => w is BeeCompactAccountRow && w.name == '杭州公积金'));
    expect(excludedRow.badge, contains(l.accountExcludedTag));

    // 点击分组头折叠后再展开
    await tester
        .tap(find.byKey(const ValueKey('account-group-header-investment')));
    await tester.pumpAndSettle();
    expect(find.text('沪深300定投'), findsNothing);
    await tester
        .tap(find.byKey(const ValueKey('account-group-header-investment')));
    await tester.pumpAndSettle();
    expect(find.text('沪深300定投'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('角色化详情操作栏：投资/定存/房产/应收/贷款匹配各自按钮且放开全账户互转', (tester) async {
    final invest = await repo.createAccount(
        ledgerId: 1, name: '证券投资', type: 'investment', initialBalance: 50000);
    final deposit = await repo.createAccount(
        ledgerId: 1, name: '三年定存', type: 'deposit', initialBalance: 100000);
    final house = await repo.createAccount(
        ledgerId: 1, name: '自住房产', type: 'real_estate', initialBalance: 500000);
    final recv = await repo.createAccount(
        ledgerId: 1, name: '应收老张', type: 'receivable', initialBalance: 5000);
    final loan = await repo.createAccount(
        ledgerId: 1, name: '杭州房贷', type: 'loan', initialBalance: -485000);

    // 投资：转账 + 更新市值
    await openDetail(tester, invest);
    var l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    expect(find.text(l.transferTitle), findsOneWidget);
    expect(find.text(l.accountReconcileUpdateMarketValue), findsOneWidget);
    // 菜单里可进入「记一笔」
    await tester.tap(find.byTooltip(l.commonMore));
    await tester.pumpAndSettle();
    expect(find.text(l.widgetQuickAddLabel), findsOneWidget);
    await close(tester);

    // 定存：转账 + 校准余额
    await openDetail(tester, deposit);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    expect(find.text(l.transferTitle), findsOneWidget);
    expect(find.text(l.accountReconcileAdjustBalance), findsOneWidget);
    await close(tester);

    // 房产：转账 + 更新估值
    await openDetail(tester, house);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    expect(find.text(l.transferTitle), findsOneWidget);
    expect(find.text(l.accountReconcileUpdateValuation), findsOneWidget);
    await close(tester);

    // 应收款：收款/借出 + 校准余额
    await openDetail(tester, recv);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    expect(find.text(l.accountReconcileActionCollect), findsOneWidget);
    expect(find.text(l.accountReconcileAdjustBalance), findsOneWidget);
    await close(tester);

    // 贷款：还本/转账（目标默认为贷款账户本身，且即使只有非日常账户也能发起转账）
    await openDetail(tester, loan);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    expect(find.text(l.accountReconcileActionRepay), findsOneWidget);
    expect(find.text(l.accountReconcileUpdateDebt), findsOneWidget);
    await tester.tap(find.text(l.accountReconcileActionRepay));
    await tester.pumpAndSettle();
    final editor = tester
        .widget<TransactionEditorPage>(find.byType(TransactionEditorPage));
    expect(editor.initialKind, 'transfer');
    expect(editor.initialToAccountId, loan);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('贷款超额还本转正时详情页展示温和提示条', (tester) async {
    final loan = await repo.createAccount(
        ledgerId: 1, name: '溢缴贷款', type: 'loan', initialBalance: 500);
    await openDetail(tester, loan);
    expect(find.byKey(const ValueKey('loan-overpay-notice')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('统一校准弹窗防串入他人共享账本，支持切换本人个人账本与自定义分类', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,my_role,is_shared) VALUES(2,'投资个人账本','CNY','owner',0),(3,'他人共享账本','CNY','editor',1)");
    final invest = await repo.createAccount(
        ledgerId: 1, name: '基金账户', type: 'investment', initialBalance: 50000);
    final gainCat = await repo.createCategory(name: '投资收益', kind: 'income');

    // 当前活跃账本切在他人共享账本（id=3）
    container.read(currentLedgerIdProvider.notifier).state = 3;
    await openDetail(tester, invest);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));

    await tester.tap(find.text(l.accountReconcileUpdateMarketValue));
    await tester.pumpAndSettle();

    // 目标账本芯片绝不落入他人共享账本（应落入本人个人账本 id=1）
    final ledgerChip = tester.widget<BeeChoiceChip>(
        find.byKey(const ValueKey('reconcile-ledger-chip')));
    expect(ledgerChip.label, l.accountReconcileTargetLedger('日常个人账本'));

    // 输入新市值 53200
    await tester.enterText(
        find.byKey(const ValueKey('reconcile-target-input')), '53200');
    await tester.pumpAndSettle();

    // 切换目标账本到「投资个人账本」
    await tester.ensureVisible(find.byKey(const ValueKey('reconcile-ledger-chip')));
    await tester.tap(find.byKey(const ValueKey('reconcile-ledger-chip')));
    await tester.pumpAndSettle();
    // 他人共享账本不应出现在可写账本列表中
    expect(find.text('他人共享账本'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('reconcile-ledger-option-2')));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<BeeChoiceChip>(
                find.byKey(const ValueKey('reconcile-ledger-chip')))
            .label,
        l.accountReconcileTargetLedger('投资个人账本'));

    // 切换分类到「投资收益」
    await tester
        .ensureVisible(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.tap(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(ValueKey('reconcile-category-option-$gainCat')));
    await tester.pumpAndSettle();

    final confirm = find.text(l.accountBalanceAdjustmentConfirmCreate);
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);

    // 交易落入「投资个人账本」(id=2)，带自定义分类和默认不计收支/预算标记
    expect(await repo.getTransactionsByLedger(3), isEmpty);
    final txs = await repo.getTransactionsByLedger(2);
    expect(txs, hasLength(1));
    expect(txs.single.type, 'income');
    expect(txs.single.amount, 3200);
    expect(txs.single.categoryId, gainCat);
    expect(txs.single.excludeFromStats, isTrue);
    expect(txs.single.excludeFromBudget, isTrue);
    expect(await repo.getAccountBalance(invest), 53200);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('v40 云同步旧估值历史流水核对横幅支持「保持原估值」与「按流水重算」', (tester) async {
    // 场景 1：保持原估值
    final keepAcc = await repo.createAccount(
        ledgerId: 1, name: '旧投资户A', type: 'investment', initialBalance: 50000);
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 2000,
      accountId: keepAcc,
      happenedAt: DateTime(2026, 11, 1),
    );
    await db.customStatement(
      'INSERT INTO legacy_valuation_notices(account_id, pre_upgrade_initial_balance, legacy_flow_delta, legacy_tx_count) '
      'VALUES(?, 50000.0, 2000.0, 1)',
      [keepAcc],
    );

    await openDetail(tester, keepAcc);
    expect(find.byKey(const ValueKey('legacy-valuation-notice-banner')),
        findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('legacy-notice-keep-old')));
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    expect(find.byKey(const ValueKey('legacy-valuation-notice-banner')),
        findsNothing);
    expect(await repo.getLegacyValuationNotice(keepAcc), isNull);
    expect(await repo.getAccountBalance(keepAcc), 50000);
    // 未额外创建交易
    expect(await repo.getTransactionsByLedger(1), hasLength(1));
    await close(tester);

    // 场景 2：按流水重算
    final recalcAcc = await repo.createAccount(
        ledgerId: 1, name: '旧投资户B', type: 'investment', initialBalance: 50000);
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 2000,
      accountId: recalcAcc,
      happenedAt: DateTime(2026, 11, 2),
    );
    await db.customStatement(
      'INSERT INTO legacy_valuation_notices(account_id, pre_upgrade_initial_balance, legacy_flow_delta, legacy_tx_count) '
      'VALUES(?, 50000.0, 2000.0, 1)',
      [recalcAcc],
    );

    await openDetail(tester, recalcAcc,
        size: const Size(320, 568), scale: 1.4, brightness: Brightness.dark);
    expect(find.byKey(const ValueKey('legacy-valuation-notice-banner')),
        findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('legacy-notice-recalc')));
    await tester.tap(find.byKey(const ValueKey('legacy-notice-recalc')));
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    expect(find.byKey(const ValueKey('legacy-valuation-notice-banner')),
        findsNothing);
    expect(await repo.getLegacyValuationNotice(recalcAcc), isNull);
    expect(await repo.getAccountBalance(recalcAcc), 52000);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
