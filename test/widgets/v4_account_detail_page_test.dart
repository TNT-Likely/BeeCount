import 'dart:async';
import 'package:beecount/data/db.dart';
import 'package:beecount/pages/account/detail/controllers/account_detail_controller.dart';
import 'package:beecount/services/currency/exchange_rate_service.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/pages/account/detail/bindings/account_detail.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LocalRates extends ExchangeRateService {
  @override
  Future<RateFetchResult> fetch(String base) async => RateFetchResult(
      rateDate: '2026-10-26',
      source: 'synthetic-widget-transport',
      ratesBaseToQuote:
          base == 'CNY' ? {'USD': '0.1408450704'} : {'CNY': '7.1'});
}

class AccountDetailTestRepository extends LocalRepository {
  AccountDetailTestRepository(super.db);
  bool failPageOnce = false;
  Completer<void>? pageGate;
  @override
  Future<List<Transaction>> getAccountTransactions(int id,
      {int limit = 50,
      int offset = 0,
      String? flow,
      DateTime? startDate,
      DateTime? endExclusive,
      String query = '',
      bool ascending = false,
      bool orderByAmount = false}) async {
    await pageGate?.future;
    if (failPageOnce) {
      failPageOnce = false;
      throw StateError('Synthetic page error');
    }
    return super.getAccountTransactions(id,
        limit: limit,
        offset: offset,
        flow: flow,
        startDate: startDate,
        endExclusive: endExclusive,
        query: query,
        ascending: ascending,
        orderByAmount: orderByAmount);
  }
}

void main() {
  final currentMonth = DateTime.now();
  late BeeDatabase db;
  late AccountDetailTestRepository repo;
  late ProviderContainer container;
  late int cash, bank, food, salary;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = AccountDetailTestRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'日常生活','CNY'),(2,'旅行','USD')");
    cash = await repo.createAccount(
        ledgerId: 1, name: '日常现金', initialBalance: 1000);
    bank =
        await repo.createAccount(ledgerId: 1, name: '银行卡', type: 'bank_card');
    food = await repo.createCategory(name: '餐饮', kind: 'expense');
    salary = await repo.createCategory(name: '工资', kind: 'income');
    container = ProviderContainer(overrides: [
      exchangeRateServiceProvider.overrideWithValue(_LocalRates()),
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo)
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });
  Future<int> tx(
          {required String type,
          required double amount,
          int? from,
          int? to,
          int ledger = 1,
          String currency = 'CNY',
          double? native,
          int? category,
          String? note,
          DateTime? at}) =>
      repo.addTransaction(
          ledgerId: ledger,
          type: type,
          amount: amount,
          accountId: from,
          toAccountId: to,
          currencyCode: currency,
          nativeAmount: native,
          categoryId: category,
          note: note,
          happenedAt: at ??
              DateTime(currentMonth.year, currentMonth.month, 24, 12, 34, 56));
  AccountDetailController model(WidgetTester tester) =>
      (tester.state(find.byType(AccountDetailPage)) as dynamic).c
          as AccountDetailController;
  Future<void> waitLoaded(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (var i = 0; i < 100 && model(tester).loading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, int id,
      {double scale = 1, Size size = const Size(398, 844)}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final account = (await repo.getAccount(id))!;
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(
                brightness: scale > 1 ? Brightness.dark : Brightness.light),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            home: Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    AccountDetailPage(account: account))),
                        child: const Text('打开真实账户')))))));
    await tester.tap(find.text('打开真实账户'));
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    await tester
        .runAsync(() => container.read(accountDetailReferencesProvider.future));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  List<BeeTransactionRow> rows(WidgetTester tester) => tester
      .widgetList<BeeTransactionRow>(find.byType(BeeTransactionRow))
      .toList();

  testWidgets('空月份切换全部时保留整页与滚动树，加载结束原位更新', (tester) async {
    await tx(
        type: 'expense',
        amount: 12,
        from: cash,
        category: food,
        at: DateTime(currentMonth.year, currentMonth.month - 1, 12));
    await open(tester, cash);
    expect(model(tester).rows, isEmpty);
    final content = find.byKey(const ValueKey('account-detail-content'));
    final element = tester.element(content);
    repo.pageGate = Completer<void>();
    final pending = model(tester).choosePeriod('all');
    await tester.pump();
    expect(model(tester).loading, isTrue);
    expect(tester.element(content), same(element));
    expect(find.text('日常现金'), findsWidgets);
    repo.pageGate!.complete();
    await tester.runAsync(() => pending);
    await tester.pumpAndSettle();
    expect(model(tester).rows, hasLength(1));
    expect(tester.element(content), same(element));
    expect(tester.takeException(), isNull);
  });

  testWidgets('账户主卡类型与币种只在名称下展示一次，底部保留净资产和账本', (tester) async {
    await open(tester, cash);
    final card = find.byType(BeeAccountSummaryCard);
    expect(find.descendant(of: card, matching: find.text('CNY')), findsNothing);
    expect(find.descendant(of: card, matching: find.text('现金 · CNY')),
        findsOneWidget);
    final summary = tester.widget<BeeAccountSummaryCard>(card);
    expect(summary.properties.length, 2);
    expect(summary.properties.map((p) => p.value), isNot(contains('现金')));
    expect(summary.properties.every((p) => p.onPressed != null), isTrue);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('账户余额与原币流水一致，转入转出保留方向、来源账本、时间、真实标签附件', (tester) async {
    await tx(type: 'income', amount: 100, from: cash, category: salary);
    final id = await tx(
        type: 'expense', amount: 32, from: cash, category: food, note: '午餐');
    await tx(type: 'transfer', amount: 20, from: cash, to: bank);
    await tx(type: 'transfer', amount: 10, from: bank, to: cash);
    final tag = await repo.createTag(name: '工作日', color: '#219c9c');
    await repo.updateTransactionTags(transactionId: id, tagIds: [tag]);
    await repo.createAttachment(
        transactionId: id, fileName: 'synthetic.png', fileSize: 20);
    final before = await repo.getTransactionsByLedger(1);
    await open(tester, cash);
    expect(
        tester
            .widget<BeeAccountSummaryCard>(find.byType(BeeAccountSummaryCard))
            .amount,
        '1,058.00');
    final cashflow = tester
        .widget<BeeAccountCashflowCard>(find.byType(BeeAccountCashflowCard));
    expect(cashflow.income, '¥100.00');
    expect(cashflow.expense, '¥32.00');
    expect(cashflow.net, '¥68.00');
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    final visible = rows(tester);
    expect(visible.any((r) => r.amount == '−¥20.00'), isTrue);
    expect(visible.any((r) => r.amount == '+¥10.00'), isTrue);
    final expense = visible.singleWhere((r) => r.amount == '−¥32.00');
    expect(expense.tags.single.label, '工作日');
    expect(expense.attachmentCount, 1);
    expect(expense.ledgerName, '日常生活');
    expect(expense.showFullDate, isTrue);
    expect(await repo.getTransactionsByLedger(1), before);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('信用卡欠款、溢缴款、未设额度均有还款入口且目标身份不丢', (tester) async {
    for (final sample in [
      (
        balance: -3200.0,
        limit: 20000.0,
        label: '当前欠款',
        available: '¥16,800.00'
      ),
      (balance: 500.0, limit: 20000.0, label: '溢缴款', available: '¥20,500.00'),
      (balance: -800.0, limit: null, label: '当前欠款', available: null)
    ]) {
      final id = await repo.createAccount(
          ledgerId: 1,
          name: '信用卡${sample.balance}',
          type: 'credit_card',
          initialBalance: sample.balance,
          creditLimit: sample.limit,
          billingDay: 12,
          paymentDueDay: 28);
      await open(tester, id);
      final hero = tester.widget<BeeCreditStatementHeroCard>(
          find.byType(BeeCreditStatementHeroCard));
      expect(hero.heroLabel, sample.label);
      expect(find.byType(BeeCreditSecondaryCard), findsOneWidget);
      if (sample.available != null) {
        await tester.ensureVisible(find.byKey(const ValueKey('credit-secondary-toggle')));
        await tester.tap(find.byKey(const ValueKey('credit-secondary-toggle')));
        await tester.pumpAndSettle();
        expect(find.textContaining(sample.available!), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('credit-secondary-toggle')));
        await tester.pumpAndSettle();
      }
      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('记一笔还款'));
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<TransactionEditorPage>(find.byType(TransactionEditorPage))
              .initialToAccountId,
          id);
      expect(await repo.getTransactionsByLedger(1), isEmpty);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('贷款详情展示完整流水能力，统一校准弹窗校验非法数、取消不写、基线模式存为负值且不生成交易',
      (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '住房贷款', type: 'loan', initialBalance: -120000);
    await open(tester, id);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    // 统一流水模型：贷款账户同样展示周期切页与收支流向区
    expect(find.byType(BeeCompactTabs<String>), findsOneWidget);
    expect(find.text(l.accountReconcileActionRepay), findsOneWidget);
    await tester.tap(find.text(l.accountReconcileUpdateDebt));
    await tester.pumpAndSettle();

    // 默认选中「生成平账交易」+ 双勾「不计收支」「不计预算」
    expect(
        tester
            .widget<BeeAccountBalanceAdjustment>(
                find.byType(BeeAccountBalanceAdjustment))
            .createTransaction,
        isTrue);
    expect(
        tester
            .widget<Semantics>(find.ancestor(
                of: find.byKey(const ValueKey('reconcile-exclude-stats-chip')),
                matching: find.byType(Semantics)).first)
            .properties
            .checked,
        isTrue);
    expect(
        tester
            .widget<Semantics>(find.ancestor(
                of: find.byKey(const ValueKey('reconcile-exclude-budget-chip')),
                matching: find.byType(Semantics)).first)
            .properties
            .checked,
        isTrue);

    // 非有限数拦截
    final input = find.byKey(const ValueKey('reconcile-target-input'));
    await tester.enterText(input, 'NaN');
    final confirmCreate = find.text(l.accountBalanceAdjustmentConfirmCreate);
    await tester.ensureVisible(confirmCreate);
    await tester.tap(confirmCreate);
    await tester.pumpAndSettle();
    expect(find.text(l.v4AmountInvalid), findsOneWidget);

    // 取消无写入
    await tester.tap(find.byType(CloseButton).last);
    await tester.pumpAndSettle();
    expect((await repo.getAccount(id))!.initialBalance, -120000);

    // 切到「仅修改余额」输入正数 119000 -> 内部存为 -119000 且不生成交易
    await tester.tap(find.text(l.accountReconcileUpdateDebt));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('reconcile-target-input')), '119000');
    await tester.tap(find.text(l.accountBalanceAdjustmentOnly));
    await tester.pumpAndSettle();
    final confirmOnly = find.text(l.accountBalanceAdjustmentConfirmOnly);
    await tester.ensureVisible(confirmOnly);
    await tester.tap(confirmOnly);
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    expect((await repo.getAccount(id))!.initialBalance, -119000);
    expect(await repo.getAccountBalance(id), -119000);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('美元账户显示美元余额，流水折算使用来源账本历史快照', (tester) async {
    final usd = await repo.createAccount(
        ledgerId: 1, name: '美元账户', currency: 'USD', initialBalance: 100);
    await tx(
        type: 'expense',
        amount: 12,
        from: usd,
        currency: 'USD',
        native: 85.2,
        category: food);
    await tx(
        type: 'expense',
        amount: 5,
        from: usd,
        ledger: 2,
        currency: 'USD',
        native: 5,
        category: food);
    await open(tester, usd);
    final hero = tester
        .widget<BeeAccountSummaryCard>(find.byType(BeeAccountSummaryCard));
    expect(hero.prefix, 'US\$');
    expect(hero.amount, '83.00');
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -550));
      await tester.pumpAndSettle();
    }
    await tester.pumpAndSettle();
    final actual = rows(tester);
    expect(
        actual.any((r) => r.converted == '≈ ¥85.20' && r.ledgerName == '日常生活'),
        isTrue,
        reason: actual
            .map((r) => '${r.amount}/${r.converted}/${r.ledgerName}')
            .join('|'));
    expect(
        actual.any((r) =>
            r.amount == '−US\$5.00' &&
            r.converted == null &&
            r.ledgerName == '旅行'),
        isTrue);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('真实分页按50条增量加载，滚动后仍保留全部53条且没有重复', (tester) async {
    for (var i = 0; i < 53; i++) {
      await tx(
          type: 'expense',
          amount: i + 1,
          from: cash,
          category: food,
          at: DateTime(currentMonth.year, currentMonth.month, 24, 12, i));
    }
    await open(tester, cash);
    expect(model(tester).rows.length, 50);
    for (var i = 0; i < 18; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
    }
    final loaded = model(tester);
    expect(loaded.rows.length, 53);
    expect(loaded.rows.map((t) => t.id).toSet().length, 53);
    expect(loaded.hasMore, isFalse);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('分页异常显示可重试状态，点击重试读取真实数据', (tester) async {
    await tx(type: 'expense', amount: 3, from: cash, category: food);
    repo.failPageOnce = true;
    await open(tester, cash);
    expect(find.text('重试'), findsOneWidget);
    await tester.ensureVisible(find.text('重试'));
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    expect(model(tester).rows.length, 1);
    expect(find.text('重试'), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('320深色140%信用卡隐私隐藏金额，日期和还款仍可达', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1,
        name: '长名称信用卡',
        type: 'credit_card',
        initialBalance: -3200,
        creditLimit: 20000,
        billingDay: 12,
        paymentDueDay: 28);
    container.read(hideAmountsProvider.notifier).state = true;
    await open(tester, id, scale: 1.4, size: const Size(320, 568));
    final hero = tester.widget<BeeCreditStatementHeroCard>(
        find.byType(BeeCreditStatementHeroCard));
    expect(hero.amount, '••••');
    expect(find.textContaining('20,000.00'), findsNothing);
    await tester.ensureVisible(find.text('记一笔还款'));
    expect(find.textContaining('12日出账'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('流水搜索确认取消与键盘提交在关闭动画期间安全且不改账单', (tester) async {
    final match = await tx(
        type: 'expense', amount: 32, from: cash, category: food, note: '午餐');
    await tx(
        type: 'income', amount: 100, from: cash, category: salary, note: '工资');
    final before = await repo.getTransactionsByLedger(1);
    await open(tester, cash);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    final search = find.byWidgetPredicate(
        (w) => w is BeeIconButton && w.label == l.searchTitle);
    Future<void> searchOpen() async {
      await tester.ensureVisible(search);
      await tester.drag(find.byType(ListView).first, const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(search);
      await tester.pumpAndSettle();
    }

    await searchOpen();
    await tester.enterText(find.byType(TextField).last, '午餐');
    await tester.tap(find.text(l.commonConfirm));
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.takeException(), isNull);
    await waitLoaded(tester);
    expect(model(tester).rows.map((t) => t.id).toList(), [match]);
    await searchOpen();
    await tester.enterText(find.byType(TextField).last, '不提交的草稿');
    await tester.tap(find.byType(CloseButton).last);
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(model(tester).query, '午餐');
    await searchOpen();
    await tester.enterText(find.byType(TextField).last, '工资');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.takeException(), isNull);
    await waitLoaded(tester);
    expect(model(tester).query, '工资');
    expect(await repo.getTransactionsByLedger(1), before);
    await close(tester);
  });

  testWidgets('资金流向筛选只列本账户支出转出或收入转入', (tester) async {
    final expense =
        await tx(type: 'expense', amount: 32, from: cash, category: food);
    final income =
        await tx(type: 'income', amount: 100, from: cash, category: salary);
    final outgoing =
        await tx(type: 'transfer', amount: 20, from: cash, to: bank);
    final incoming =
        await tx(type: 'transfer', amount: 10, from: bank, to: cash);
    final before = await repo.getTransactionsByLedger(1);
    await open(tester, cash);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.ensureVisible(find.byWidgetPredicate(
        (w) => w is BeeIconButton && w.label == l.accountAllFlows));
    await tester.drag(find.byType(ListView).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate(
        (w) => w is BeeIconButton && w.label == l.accountAllFlows));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.accountOutflows));
    await tester.tap(find.text(l.commonConfirm));
    await waitLoaded(tester);
    expect(model(tester).rows.map((t) => t.id).toSet(), {expense, outgoing});
    expect(find.byKey(const ValueKey('account-filter-sort')), findsOneWidget);
    expect(
        find.text(
            '${l.categoryDetailSortTitle} · ${l.categoryDetailSortTimeDesc}'),
        findsOneWidget);
    await tester
        .ensureVisible(find.byKey(const ValueKey('account-filter-sort')));
    await tester.tap(find.byKey(const ValueKey('account-filter-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BeeSelectField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryDetailSortAmountDesc));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.commonConfirm));
    await waitLoaded(tester);
    expect(model(tester).sort, 'amountDesc');
    expect(
        find.text(
            '${l.categoryDetailSortTitle} · ${l.categoryDetailSortAmountDesc}'),
        findsOneWidget);
    final applied = find
        .descendant(
            of: find.byType(BeeAccountTransactionTools),
            matching: find.byKey(const ValueKey('bee-choice-chip-visual')))
        .last;
    expect(tester.getSize(applied).height, lessThan(40));
    final firstRow = find.byType(BeeTransactionRow).first;
    expect(tester.getTopLeft(firstRow).dy - tester.getBottomLeft(applied).dy,
        greaterThanOrEqualTo(12));

    await tester.ensureVisible(find.byWidgetPredicate(
        (w) => w is BeeIconButton && w.label == l.accountAllFlows));
    await tester.drag(find.byType(ListView).first, const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate(
        (w) => w is BeeIconButton && w.label == l.accountAllFlows));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.accountInflows));
    await tester.tap(find.text(l.commonConfirm));
    await waitLoaded(tester);
    expect(model(tester).rows.map((t) => t.id).toSet(), {income, incoming});
    expect(await repo.getTransactionsByLedger(1), before);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('分类分布保留最多八类加其他，并可选中查看金额', (tester) async {
    for (var i = 1; i <= 10; i++) {
      final category = await repo.createCategory(name: '分类$i', kind: 'expense');
      await tx(
          type: 'expense',
          amount: i.toDouble(),
          from: cash,
          category: category);
    }
    await open(tester, cash);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.ensureVisible(find.text(l.accountCategoryBreakdown));
    await tester.tap(find.text(l.accountCategoryBreakdown));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(BeeDonutChart));
    await tester.pumpAndSettle();
    final chart = tester.widget<BeeDonutChart>(find.byType(BeeDonutChart));
    expect(chart.items.length, 9);
    expect(chart.items.last.label, '其他');
    expect(chart.items.last.value, 3);
    final other = find.widgetWithText(BeeChoiceChip,
        '${chart.items.last.label} ${chart.items.last.valueLabel}');
    await tester.ensureVisible(other);
    await tester.tap(other);
    await tester.pumpAndSettle();
    expect(tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
        '其他\n3.00');
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('全部时间段分类环形图在 statsRefresh 与 syncGeneration 递增后原地刷新且不串账户',
      (tester) async {
    final first = await tx(
      type: 'expense',
      amount: 30,
      from: cash,
      category: food,
      at: DateTime(currentMonth.year - 1, 5, 10),
    );
    await open(tester, cash);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.analyticsAll));
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    expect(model(tester).period, 'all');
    expect(model(tester).start, isNull);
    expect(model(tester).endExclusive, isNull);

    await tester.ensureVisible(find.text(l.accountCategoryBreakdown));
    await tester.tap(find.text(l.accountCategoryBreakdown));
    await tester.pumpAndSettle();
    expect(
      tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
      '${l.analyticsTotalAmount}\n30.00',
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // 1. 编辑交易 + statsRefreshProvider++（模拟本地改动）
    await repo.updateTransaction(id: first, type: 'expense', amount: 75);
    container.read(statsRefreshProvider.notifier).state++;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(
      tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
      '${l.analyticsTotalAmount}\n75.00',
    );

    // 2. 新增交易 + syncGenerationProvider++（模拟云同步拉取）
    await tx(
      type: 'expense',
      amount: 25,
      from: cash,
      category: food,
      at: DateTime(currentMonth.year, currentMonth.month, 12),
    );
    container.read(syncGenerationProvider.notifier).state++;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(
      tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
      '${l.analyticsTotalAmount}\n100.00',
    );

    // 3. 删除交易 + statsRefreshProvider++
    await repo.deleteTransaction(first);
    container.read(statsRefreshProvider.notifier).state++;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pumpAndSettle();
    expect(
      tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
      '${l.analyticsTotalAmount}\n25.00',
    );

    // 4. 其他账户交易改动不串入当前账户环形图
    await tx(type: 'expense', amount: 999, from: bank, category: food);
    container.read(statsRefreshProvider.notifier).state++;
    container.read(syncGenerationProvider.notifier).state++;
    await tester.pumpAndSettle();
    expect(
      tester.widget<BeeDonutChart>(find.byType(BeeDonutChart)).centerLabel,
      '${l.analyticsTotalAmount}\n25.00',
    );
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('统一校准弹窗保存后立即刷新详情页与全局余额缓存', (tester) async {
    final loan = await repo.createAccount(
        ledgerId: 1, name: '住房贷款', type: 'loan', initialBalance: -200);
    await repo.upsertAutoRates(
        base: 'CNY',
        rateDate: '2026-10-24',
        rates: {'USD': '7.1'},
        source: 'synthetic-local',
        fetchedAt: DateTime.now().toUtc());
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(398, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AccountsPage())));
    await tester.pumpAndSettle();
    await tester.runAsync(() => container.read(allAccountStatsProvider.future));
    await tester.pumpAndSettle();
    expect(container.read(allAccountStatsProvider).requireValue[loan]!.balance,
        -200);
    await tester.scrollUntilVisible(find.text('住房贷款'), 350,
        scrollable: find.byType(Scrollable).first, maxScrolls: 30);
    await tester.ensureVisible(find.text('住房贷款'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('住房贷款'));
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    final l =
        AppLocalizations.of(tester.element(find.byType(AccountDetailPage)));
    await tester.tap(find.text(l.accountReconcileUpdateDebt));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('reconcile-target-input')), '190');
    final confirm = find.text(l.accountBalanceAdjustmentConfirmCreate);
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    await waitLoaded(tester);
    final global = await tester
        .runAsync(() => container.read(allAccountStatsProvider.future));
    expect(global![loan]!.balance, -190);
    final txs = await repo.getTransactionsByLedger(1);
    expect(txs, hasLength(1));
    expect(txs.single.type, 'income');
    expect(txs.single.amount, 10);
    expect(txs.single.excludeFromStats, isTrue);
    expect(txs.single.excludeFromBudget, isTrue);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  test('还款倒计时保留当日、闰月和跨年规则', () {
    expect(daysUntilAccountPayment(null, DateTime(2026, 10, 24)), isNull);
    expect(daysUntilAccountPayment(24, DateTime(2026, 10, 24)), 0);
    expect(daysUntilAccountPayment(2, DateTime(2024, 2, 28)), 3);
    expect(daysUntilAccountPayment(28, DateTime(2026, 12, 31)), 28);
  });
}
