import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/pages/account/account_edit_page.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/account/detail/controllers/account_detail_controller.dart';
import 'package:beecount/pages/account/detail/widgets/account_reconcile_sheet.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/utils/credit_card_statement.dart';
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

    // 目标账本行绝不落入他人共享账本（应落入本人个人账本 id=1）
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('reconcile-ledger-chip')),
            matching: find.text('日常个人账本')),
        findsOneWidget);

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
        find.descendant(
            of: find.byKey(const ValueKey('reconcile-ledger-chip')),
            matching: find.text('投资个人账本')),
        findsOneWidget);

    // 切换分类到「投资收益」（复用通用分类选择器 CategorySelectorDialog / BeeCategoryPicker）
    await tester
        .ensureVisible(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.tap(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.pumpAndSettle();
    expect(find.byType(BeeCategoryPicker), findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byType(BeeCategoryPicker),
      matching: find.text('投资收益'),
    ));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('reconcile-category-chip')),
            matching: find.text('投资收益')),
        findsOneWidget);

    // 确认按钮全宽铺满，不再居中缩成窄胶囊
    final confirm = find.text(l.accountBalanceAdjustmentConfirmCreate);
    await tester.ensureVisible(confirm);
    final confirmBtnFinder = find.ancestor(
        of: confirm, matching: find.byType(BeeButton));
    expect(tester.getSize(confirmBtnFinder).width, greaterThan(280));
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

  testWidgets('个人账户详情在他人共享账本下发起记一笔/转账自动切入本人个人账本，无自有账本时温和拦截',
      (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,my_role,is_shared) VALUES(3,'他人共享账本','CNY','editor',1)");
    final bank = await repo.createAccount(
        ledgerId: 1, name: '招行卡', type: 'bank_card', initialBalance: 5000);
    await repo.createAccount(
        ledgerId: 1, name: '微信零钱', type: 'wechat', initialBalance: 1000);

    // 1. 当前活跃账本为他人共享账本(3)，点击「记一笔」自动切到个人账本(1)
    container.read(currentLedgerIdProvider.notifier).state = 3;
    await openDetail(tester, bank);
    var l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.widgetQuickAddLabel));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionEditorPage), findsOneWidget);
    expect(container.read(currentLedgerIdProvider), 1);
    Navigator.of(tester.element(find.byType(TransactionEditorPage))).pop();
    await tester.pumpAndSettle();
    expect(container.read(currentLedgerIdProvider), 3);

    // 2. 点击「转账」同样自动切到个人账本(1)，返回后恢复原活跃账本(3)
    await tester.tap(find.text(l.transferTitle));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionEditorPage), findsOneWidget);
    expect(container.read(currentLedgerIdProvider), 1);
    Navigator.of(tester.element(find.byType(TransactionEditorPage))).pop();
    await tester.pumpAndSettle();
    expect(container.read(currentLedgerIdProvider), 3);
    await close(tester);

    // 3. 删除自有账本(1)，仅剩他人共享账本(3) 时拦截并不打开编辑器
    await db.customStatement('DELETE FROM ledgers WHERE id = 1');
    container.read(currentLedgerIdProvider.notifier).state = 3;
    await openDetail(tester, bank);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.widgetQuickAddLabel));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionEditorPage), findsNothing);
    expect(find.text(l.accountDetailNoOwnedLedgerHint), findsOneWidget);
    await close(tester);
  });

  testWidgets('溢缴贷款在统一校准弹窗支持保留与切换欠款，确认弹窗以 + 号区分正溢缴', (tester) async {
    final loan = await repo.createAccount(
        ledgerId: 1, name: '溢缴房贷', type: 'loan', initialBalance: 500);

    await openDetail(tester, loan);
    final l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.accountReconcileUpdateDebt));
    await tester.pumpAndSettle();

    // 初始预填 500.00，展示 [当前欠款 | 贷款溢缴]，且目标额带 + 号
    final seg = find.byKey(const ValueKey('reconcile-loan-kind'));
    expect(seg, findsOneWidget);
    expect(find.text('+¥500.00'), findsWidgets);

    // 切到「当前欠款」后分段控件保持挂载，输入 300 确认 -> 余额变为 -300
    await tester.tap(
        find.descendant(of: seg, matching: find.text(l.valuationCurrentDebt)));
    await tester.pumpAndSettle();
    expect(seg, findsOneWidget);
    await tester.enterText(
        find.byKey(const ValueKey('reconcile-target-input')), '300');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.accountBalanceAdjustmentOnly));
    await tester.pumpAndSettle();
    final confirmOnly = find.text(l.accountBalanceAdjustmentConfirmOnly);
    await tester.ensureVisible(confirmOnly);
    await tester.tap(confirmOnly);
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    expect(await repo.getAccountBalance(loan), -300);

    // 确认弹窗（showAccountBalanceConfirmSheet）对贷款正目标值带 + 号
    final confirmFuture = showAccountBalanceConfirmSheet(
      tester.element(find.byType(AccountDetailPage)),
      repo: repo,
      accountId: loan,
      accountType: 'loan',
      currency: 'CNY',
      currentBalance: -300,
      targetBalance: 800,
      preferredLedgerId: 1,
    );
    await tester.pumpAndSettle();
    expect(find.text('+¥800.00'), findsOneWidget);
    await tester.tap(find.byType(CloseButton).last);
    await tester.pumpAndSettle();
    expect(await confirmFuture, isNull);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('v40 保持原估值只抵消旧遗留差额，保留升级后新增流水且不依赖自有活跃账本', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,my_role,is_shared) VALUES(3,'他人共享账本','CNY','editor',1)");
    final acc = await repo.createAccount(
        ledgerId: 1, name: '升级后有新流水投资户', type: 'investment', initialBalance: 50000);
    // 升级前遗留流水 +2000
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 2000,
      accountId: acc,
      happenedAt: DateTime(2026, 11, 1),
    );
    await db.customStatement(
      'INSERT INTO legacy_valuation_notices(account_id, pre_upgrade_initial_balance, legacy_flow_delta, legacy_tx_count) '
      'VALUES(?, 50000.0, 2000.0, 1)',
      [acc],
    );
    // 升级后新增流水 +1000
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 1000,
      accountId: acc,
      happenedAt: DateTime(2026, 12, 20),
    );
    // 即使当前活跃账本切在他人共享账本(3)，也能安全执行
    container.read(currentLedgerIdProvider.notifier).state = 3;

    await openDetail(tester, acc);
    await tester.tap(find.byKey(const ValueKey('legacy-notice-keep-old')));
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);

    // 初始余额更新为 50000 - 2000 = 48000，总余额 = 48000 + 2000 + 1000 = 51000（未抹掉升级后 +1000）
    expect((await repo.getAccount(acc))!.initialBalance, 48000);
    expect(await repo.getAccountBalance(acc), 51000);
    expect(await repo.getLegacyValuationNotice(acc), isNull);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('校准弹窗动态说明跟随收支/预算开关、去重「平账」分类，且无自有账本时锁定仅修改余额', (tester) async {
    final invest = await repo.createAccount(
        ledgerId: 1, name: '基金账户', type: 'investment', initialBalance: 10000);
    await repo.createCategory(name: '平账', kind: 'income');
    await repo.createCategory(name: '投资收益', kind: 'income');

    await openDetail(tester, invest);
    var l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.accountReconcileUpdateMarketValue));
    await tester.pumpAndSettle();

    // 默认双不计：动态说明准确反映不计入收支与预算
    expect(
        find.text(l.accountReconcileCreateDescExcludeBoth('平账')), findsOneWidget);

    // 取消「不计入收支」 -> 仅不计入预算
    await tester.ensureVisible(
        find.byKey(const ValueKey('reconcile-exclude-stats-chip')));
    await tester.tap(find.byKey(const ValueKey('reconcile-exclude-stats-chip')));
    await tester.pumpAndSettle();
    expect(find.text(l.accountReconcileCreateDescExcludeBudget('平账')),
        findsOneWidget);

    // 再取消「不计入预算」 -> 计入收支和预算
    await tester.tap(
        find.byKey(const ValueKey('reconcile-exclude-budget-chip')));
    await tester.pumpAndSettle();
    expect(find.text(l.accountReconcileCreateDescIncludeBoth('平账')),
        findsOneWidget);

    // 打开通用分类选择器：已有「平账」分类被去重，只剩默认项，并支持选中后切回默认「平账」
    await tester.tap(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.pumpAndSettle();
    expect(find.byType(BeeCategoryPicker), findsOneWidget);
    expect(
        find.descendant(
          of: find.byType(BeeCategoryPicker),
          matching: find.text('平账'),
        ),
        findsOneWidget);
    expect(
        find.descendant(
          of: find.byType(BeeCategoryPicker),
          matching: find.text('投资收益'),
        ),
        findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byType(BeeCategoryPicker),
      matching: find.text('投资收益'),
    ));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('reconcile-category-chip')),
            matching: find.text('投资收益')),
        findsOneWidget);
    // 再次打开切回默认「平账」
    await tester.tap(find.byKey(const ValueKey('reconcile-category-chip')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(BeeCategoryPicker),
      matching: find.text('平账'),
    ));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('reconcile-category-chip')),
            matching: find.text('平账')),
        findsOneWidget);
    await tester.tap(find.byType(CloseButton).last);
    await tester.pumpAndSettle();
    await close(tester);

    // 仅剩他人共享账本时：强制仅修改余额，禁止切到生成平账交易，展示温和提示且仍可保存余额
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,my_role,is_shared) VALUES(3,'他人共享账本','CNY','editor',1)");
    await db.customStatement('DELETE FROM ledgers WHERE id = 1');
    container.read(currentLedgerIdProvider.notifier).state = 3;

    await openDetail(tester, invest);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.accountReconcileUpdateMarketValue));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reconcile-no-writable-ledger-hint')),
        findsOneWidget);
    expect(
        tester
            .widget<BeeAccountBalanceAdjustment>(
                find.byType(BeeAccountBalanceAdjustment))
            .createTransaction,
        isFalse);
    await tester.tap(find.text(l.accountBalanceAdjustmentCreate));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<BeeAccountBalanceAdjustment>(
                find.byType(BeeAccountBalanceAdjustment))
            .createTransaction,
        isFalse);

    await tester.enterText(
        find.byKey(const ValueKey('reconcile-target-input')), '12000');
    final confirmOnly = find.text(l.accountBalanceAdjustmentConfirmOnly);
    await tester.ensureVisible(confirmOnly);
    await tester.tap(confirmOnly);
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    expect(await repo.getAccountBalance(invest), 12000);
    expect(await repo.getTransactionsByLedger(3), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('详情页进入编辑页删除后自动退出详情页且无崩溃，详情页直接删除亦清理偏好与刷新统计',
      (tester) async {
    final card = await repo.createAccount(
        ledgerId: 1,
        name: '可删信用卡',
        type: 'credit_card',
        billingDay: 5,
        paymentDueDay: 25);
    await CreditCardBillingRuleStore.save(
        card, CreditBillingDayRule.currentCycle);
    final acc = (await repo.getAccount(card))!;

    tester.view.physicalSize = const Size(398, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: beeTheme(),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AccountDetailPage(account: acc)),
              ),
              child: const Text('进详情'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('进详情'));
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    final l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));

    // 详情页 -> 菜单 -> 编辑账户 -> 删除
    await tester.tap(find.byTooltip(l.commonMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.accountEditTitle));
    await tester.pumpAndSettle();
    expect(find.byType(AccountEditPage), findsOneWidget);

    await tester.ensureVisible(find.text(l.commonDelete));
    await tester.tap(find.text(l.commonDelete));
    for (var i = 0; i < 40 && find.byType(BeeDialog).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.commonDelete)));
    await tester.pumpAndSettle();

    // 回到宿主页，AccountDetailPage 已自动 pop 且无异常
    expect(find.byType(AccountEditPage), findsNothing);
    expect(find.byType(AccountDetailPage), findsNothing);
    expect(find.text('进详情'), findsOneWidget);
    expect(await repo.getAccount(card), isNull);
    expect(await CreditCardBillingRuleStore.loadStored(card), isNull);
    expect(tester.takeException(), isNull);
    await close(tester);

    // 场景 2：详情页菜单直接删除亦递增 statsRefreshProvider 并清理信用卡归属偏好
    final card2 = await repo.createAccount(
        ledgerId: 1,
        name: '详情直删信用卡',
        type: 'credit_card',
        billingDay: 6,
        paymentDueDay: 26);
    await CreditCardBillingRuleStore.save(
        card2, CreditBillingDayRule.currentCycle);
    final acc2 = (await repo.getAccount(card2))!;
    final beforeTick = container.read(statsRefreshProvider);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: beeTheme(),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AccountDetailPage(account: acc2)),
              ),
              child: const Text('进详情2'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('进详情2'));
    await tester.pumpAndSettle();
    await waitDetailLoaded(tester);
    final l2 =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.byTooltip(l2.commonMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l2.commonDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l2.commonDelete)));
    await tester.pumpAndSettle();

    expect(find.byType(AccountDetailPage), findsNothing);
    expect(await repo.getAccount(card2), isNull);
    expect(await CreditCardBillingRuleStore.loadStored(card2), isNull);
    expect(container.read(statsRefreshProvider), greaterThan(beforeTick));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('隐藏且不计入总资产的脚注、隐藏区副标题及详情信息卡文案均准确不误导', (tester) async {
    final visible = await repo.createAccount(
        ledgerId: 1, name: '可见储蓄卡', type: 'bank_card', initialBalance: 10000);
    final hiddenExcluded = await repo.createAccount(
        ledgerId: 1,
        name: '隐藏不计入账户',
        type: 'social_fund',
        currency: 'cny',
        initialBalance: 8000,
        excludeFromTotal: true);
    await repo.setAccountHidden(hiddenExcluded, true);

    await openOverview(tester);
    var l = AppLocalizations.of(tester.element(find.byType(AccountsPage)));
    // 仅有 hidden && excludeFromTotal 账户时，脚注不再误写「含 1 个隐藏账户」，但仍可点击滚至隐藏区
    var summary = tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.footnote, l.accountExcludedSummaryCount(1));
    expect(summary.onFootnote, isNotNull);
    await tester.scrollUntilVisible(
        find.text(l.v4AssetsHiddenAllExcluded), 200,
        scrollable: find.byType(Scrollable).first, maxScrolls: 15);
    expect(find.text(l.v4AssetsHiddenAllExcluded), findsOneWidget);
    await close(tester);

    // 再加一个 hidden && !excludeFromTotal（小写币种） -> 脚注写含 1 个隐藏账户，隐藏区副标题写部分计入
    final hiddenIncluded = await repo.createAccount(
        ledgerId: 1,
        name: '隐藏计入账户',
        type: 'cash',
        currency: 'cny',
        initialBalance: 500);
    await repo.setAccountHidden(hiddenIncluded, true);
    await openOverview(tester);
    l = AppLocalizations.of(tester.element(find.byType(AccountsPage)));
    summary = tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.footnote, l.v4AssetsIncludesHidden(1));
    expect(find.byKey(const ValueKey('assets-excluded-summary-hint')),
        findsOneWidget);
    await tester.scrollUntilVisible(
        find.text(l.v4AssetsHiddenPartialIncluded), 200,
        scrollable: find.byType(Scrollable).first, maxScrolls: 15);
    expect(find.text(l.v4AssetsHiddenPartialIncluded), findsOneWidget);
    await close(tester);

    // 详情页 _info()：可见计入账户展示 accountIncludedInNetWorth，而非隐藏账户文案
    await openDetail(tester, visible);
    l = AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    final card = tester
        .widget<BeeAccountSummaryCard>(find.byType(BeeAccountSummaryCard));
    card.properties.first.onPressed!();
    await tester.pumpAndSettle();
    expect(find.textContaining(l.accountIncludedInNetWorth), findsOneWidget);
    expect(find.textContaining(l.v4AssetsHiddenIncluded), findsNothing);
    await tester.tap(find.byType(CloseButton).last);
    await tester.pumpAndSettle();
    await close(tester);
  });
}
