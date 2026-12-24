import 'dart:convert';
import 'dart:io';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/data/repositories/account_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/account_edit_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/utils/credit_card_statement.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingAdjustmentRepository extends LocalRepository {
  _FailingAdjustmentRepository(super.db);
  bool fail = true;
  @override
  Future<AccountBalanceUpdateResult> setAccountBalance({
    required int ledgerId,
    required int accountId,
    required double targetBalance,
    required bool createBalanceAdjustment,
    int? categoryId,
    bool excludeFromStats = false,
    bool excludeFromBudget = false,
    DateTime? happenedAt,
    String? note,
  }) async {
    final result = await super.setAccountBalance(
        ledgerId: ledgerId,
        accountId: accountId,
        targetBalance: targetBalance,
        createBalanceAdjustment: createBalanceAdjustment,
        categoryId: categoryId,
        excludeFromStats: excludeFromStats,
        excludeFromBudget: excludeFromBudget,
        happenedAt: happenedAt,
        note: note);
    if (fail) throw StateError('Synthetic adjustment rollback');
    return result;
  }
}

class _RuleSyncInspectRepository extends LocalRepository {
  _RuleSyncInspectRepository(super.db, {super.changeTracker});
  CreditBillingDayRule? ruleObservedDuringUpdate;
  bool failUpdate = false;

  @override
  Future<void> updateAccount(
    int id, {
    String? name,
    String? type,
    String? currency,
    double? initialBalance,
    double? creditLimit,
    int? billingDay,
    int? paymentDueDay,
    bool clearCreditCardFields = false,
    String? bankName,
    String? cardLastFour,
    String? note,
    bool clearMetadataFields = false,
    bool? hidden,
    bool? excludeFromTotal,
  }) async {
    ruleObservedDuringUpdate = await CreditCardBillingRuleStore.loadStored(id);
    if (failUpdate) throw StateError('Synthetic updateAccount failure');
    await super.updateAccount(
      id,
      name: name,
      type: type,
      currency: currency,
      initialBalance: initialBalance,
      creditLimit: creditLimit,
      billingDay: billingDay,
      paymentDueDay: paymentDueDay,
      clearCreditCardFields: clearCreditCardFields,
      bankName: bankName,
      cardLastFour: cardLastFour,
      note: note,
      clearMetadataFields: clearMetadataFields,
      hidden: hidden,
      excludeFromTotal: excludeFromTotal,
    );
  }
}

void main() {
  late BeeDatabase db;
  late LocalRepository repo;
  late ProviderContainer container;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'生活','CNY')");
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });
  Future<void> open(WidgetTester tester,
      {Account? account,
      Size size = const Size(398, 844),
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
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => AccountEditPage(
                                    ledgerId: 1, account: account))),
                        child: const Text('打开账户')))))));
    await tester.tap(find.text('打开账户'));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester, {bool decision = false}) async {
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    final button = find.text(l.commonSave);
    await tester.ensureVisible(button);
    await tester.tap(button);
    if (decision) {
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final close = find.byType(CloseButton);
        if (close.evaluate().length == 1 &&
            tester.getCenter(close).dy < tester.view.physicalSize.height) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(CloseButton).hitTestable(), findsOneWidget);
    } else {
      await tester.pumpAndSettle();
    }
  }

  Future<void> modal(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.byType(CloseButton).evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> pickCreditDay(
      WidgetTester tester, ValueKey<String> fieldKey, int day) async {
    final field = find.byKey(fieldKey);
    await tester.ensureVisible(field);
    await tester.pumpAndSettle();
    await tester.tap(field);
    await modal(tester);
    final option = find.descendant(
        of: find.byType(BeeSheet), matching: find.text('$day'));
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  }

  Future<Account> cashWithHistory() async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '现金', type: 'cash', initialBalance: 100);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        accountId: id,
        amount: 20,
        happenedAt: DateTime(2026, 10, 24));
    return (await repo.getAccount(id))!;
  }

  final geometry = jsonDecode(
      File('test/fixtures/v4-account-editor-geometry.json')
          .readAsStringSync()) as Map<String, dynamic>;
  for (final raw in geometry['sizes'] as List) {
    final m = raw as Map<String, dynamic>;
    testWidgets('账户表单与浏览器冻结图标格、字段和币种行一致 ${m['width']} / ${m['scale']}',
        (tester) async {
      await open(tester,
          size: Size(
              (m['width'] as num).toDouble(), (m['height'] as num).toDouble()),
          scale: (m['scale'] as num).toDouble());
      // The browser phone frame has a 1px border on each side; Flutter owns the full canvas.
      expect(
          tester
              .getSize(find.byKey(const ValueKey('account-section-type')))
              .height,
          closeTo(m['typeCardHeight'] as num, 2));
      expect(tester.getSize(find.byType(GridView)).height,
          closeTo(m['gridHeight'] as num, 2));
      expect(tester.getSize(find.byKey(const ValueKey('account-name'))).height,
          closeTo(m['nameHeight'] as num, 2));
      final note = tester.widget<TextField>(find.descendant(
          of: find.byKey(const ValueKey('account-note')),
          matching: find.byType(TextField)));
      // Ahem test glyphs have different line metrics from native CJK fonts.
      // Keep three editable lines and 12px padding; native 69dp is checked separately.
      expect(note.maxLines, 3);
      expect(note.style!.fontSize, 13);
      expect(note.decoration!.contentPadding,
          const EdgeInsets.symmetric(horizontal: 12, vertical: 12));
      final currency = find.byKey(const ValueKey('account-currency'));
      expect(tester.getSize(currency).height,
          greaterThanOrEqualTo(m['currencyHeight'] as num));
      final rowLabels = tester
          .widgetList<Text>(
              find.descendant(of: currency, matching: find.byType(Text)))
          .toList();
      expect(rowLabels[0].style!.fontSize, 14);
      expect(rowLabels[1].style!.fontSize, 11);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('新建账户校验必填且保存真实币种、类型和初始金额，不生成账单', (tester) async {
    await open(tester);
    await save(tester);
    expect(await repo.getAllAccounts(), isEmpty);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '合成现金');
    await tester.enterText(
        find.byKey(const ValueKey('account-balance-amount')), '100.25');
    await save(tester);
    final account = (await repo.getAllAccounts()).single;
    expect(account.name, '合成现金');
    expect(account.type, 'cash');
    expect(account.currency, 'CNY');
    expect(account.initialBalance, 100.25);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(find.byType(AccountEditPage), findsNothing);
    await close(tester);
  });
  Future<void> selectGroupAndType(
      WidgetTester tester, String groupLabel, String typeLabel) async {
    final groupFinder = find.text(groupLabel);
    await tester.ensureVisible(groupFinder);
    await tester.tap(groupFinder);
    await tester.pumpAndSettle();
    final typeFinder = find.text(typeLabel);
    await tester.ensureVisible(typeFinder);
    await tester.tap(typeFinder);
    await tester.pumpAndSettle();
  }

  for (final overpayment in [false, true]) {
    testWidgets('信用卡欠款与溢缴款符号正确，并保存全部资料 $overpayment', (tester) async {
      await open(tester);
      final l =
          AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
      await selectGroupAndType(
          tester, l.accountGroupLiability, l.accountTypeCreditCard);
      await tester.enterText(
          find.byKey(const ValueKey('account-name')), '信用卡测试');
      await tester.enterText(
          find.byKey(const ValueKey('account-balance-amount')), '100');
      if (overpayment) {
        await tester.ensureVisible(find.text(l.creditCardOverpayment));
        await tester.tap(find.text(l.creditCardOverpayment));
      }
      final limitField = find.byKey(const ValueKey('account-credit-limit'));
      await tester.ensureVisible(limitField);
      await tester.enterText(limitField, '1000');
      await pickCreditDay(tester, const ValueKey('account-billing-day'), 5);
      await pickCreditDay(
          tester, const ValueKey('account-payment-due-day'), 25);
      for (final item in {
        'account-bank-name': '合成银行',
        'account-card-last-four': '6789',
        'account-note': '信用卡备注'
      }.entries) {
        final field = find.byKey(ValueKey(item.key));
        await tester.ensureVisible(field);
        await tester.enterText(field, item.value);
      }
      await save(tester);
      final saved = (await repo.getAllAccounts()).single;
      expect(saved.type, 'credit_card');
      expect(saved.initialBalance, overpayment ? 100 : -100);
      expect(saved.creditLimit, 1000);
      expect(saved.billingDay, 5);
      expect(saved.paymentDueDay, 25);
      expect(saved.bankName, '合成银行');
      expect(saved.cardLastFour, '6789');
      expect(saved.note, '信用卡备注');
      expect(await repo.getTransactionsByLedger(1), isEmpty);
      expect(
          (await SharedPreferences.getInstance())
              .getBool('cc_reminder_enabled_${saved.id}'),
          false);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('小屏大字体信用卡保留1至28号选择和清除，并定位屏外必填错误', (tester) async {
    await open(tester,
        size: const Size(320, 568), scale: 1.4, brightness: Brightness.dark);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeCreditCard);
    await tester.ensureVisible(find.text(l.billingDay));
    await tester.tap(find.text(l.billingDay));
    await modal(tester);
    expect(find.text('29'), findsNothing);
    final day =
        find.descendant(of: find.byType(BeeSheet), matching: find.text('28'));
    await tester.ensureVisible(day);
    await tester.tap(day);
    await tester.pumpAndSettle();
    expect(find.text(l.dayOfMonth(28)), findsOneWidget);
    await tester.ensureVisible(find.byTooltip(l.commonRemove));
    await tester.tap(find.byTooltip(l.commonRemove));
    await tester.pumpAndSettle();
    expect(find.text(l.dayOfMonth(28)), findsNothing);
    await tester.ensureVisible(find.byKey(const ValueKey('account-note')));
    await save(tester);
    expect(await repo.getAllAccounts(), isEmpty);
    expect(find.text(l.accountNameRequired).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('开启还款提醒而未选还款日时阻止保存', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '提醒待配置', type: 'credit_card');
    await open(tester, account: await repo.getAccount(id));
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    final toggle = find.widgetWithText(BeeToggleRow, l.creditCardReminderTitle);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.byType(AccountEditPage), findsOneWidget);
    expect(find.text(l.creditCardReminderDueRequired), findsOneWidget);
    expect(
        (await SharedPreferences.getInstance())
            .getBool('cc_reminder_enabled_$id'),
        isNull);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('新建信用卡未填账单日与还款日时拦截并提示，补全后保存成功', (tester) async {
    await open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeCreditCard);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('account-billing-day')),
            matching: find.text(' *')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('account-payment-due-day')),
            matching: find.text(' *')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('account-credit-days-soft-hint')),
        findsNothing);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '招行信用卡');
    await save(tester);
    expect(await repo.getAllAccounts(), isEmpty);
    expect(find.byType(AccountEditPage), findsOneWidget);
    expect(find.text(l.creditCardBillingDayRequired), findsOneWidget);
    expect(find.text(l.creditCardPaymentDueDayRequired), findsOneWidget);

    await pickCreditDay(tester, const ValueKey('account-billing-day'), 5);
    expect(find.text(l.creditCardBillingDayRequired), findsNothing);
    expect(find.text(l.creditCardPaymentDueDayRequired), findsOneWidget);
    await save(tester);
    expect(await repo.getAllAccounts(), isEmpty);
    expect(find.byType(AccountEditPage), findsOneWidget);

    await pickCreditDay(tester, const ValueKey('account-payment-due-day'), 25);
    expect(find.text(l.creditCardPaymentDueDayRequired), findsNothing);
    await save(tester);
    final saved = (await repo.getAllAccounts()).single;
    expect(saved.name, '招行信用卡');
    expect(saved.type, 'credit_card');
    expect(saved.billingDay, 5);
    expect(saved.paymentDueDay, 25);
    expect(find.byType(AccountEditPage), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('编辑无账单日与还款日老信用卡显示软提示且可不填保存', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '老信用卡', type: 'credit_card');
    await open(tester, account: await repo.getAccount(id));
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('account-billing-day')),
            matching: find.text(' *')),
        findsNothing);
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('account-payment-due-day')),
            matching: find.text(' *')),
        findsNothing);
    final softHint = find.byKey(const ValueKey('account-credit-days-soft-hint'));
    await tester.ensureVisible(softHint);
    expect(softHint, findsOneWidget);
    expect(find.text(l.creditCardDaysSoftHint), findsOneWidget);
    final note = find.byKey(const ValueKey('account-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, '老卡备注更新');
    await save(tester);
    final saved = (await repo.getAccount(id))!;
    expect(saved.billingDay, isNull);
    expect(saved.paymentDueDay, isNull);
    expect(saved.note, '老卡备注更新');
    expect(find.byType(AccountEditPage), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('编辑仅缺一项日期的老信用卡仍显示软提示，补全后消失并保存', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '半完整老卡', type: 'credit_card', billingDay: 10);
    await open(tester, account: await repo.getAccount(id));
    final softHint = find.byKey(const ValueKey('account-credit-days-soft-hint'));
    await tester.ensureVisible(softHint);
    expect(softHint, findsOneWidget);
    await pickCreditDay(tester, const ValueKey('account-payment-due-day'), 28);
    expect(softHint, findsNothing);
    await save(tester);
    final saved = (await repo.getAccount(id))!;
    expect(saved.billingDay, 10);
    expect(saved.paymentDueDay, 28);
    expect(find.byType(AccountEditPage), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  for (final entry in <Locale, ({String billing, String due, String hint})>{
    const Locale('zh'): (
      billing: '请选择账单日',
      due: '请选择还款日',
      hint: '补充账单日与还款日，以启用本期账单与还款提醒',
    ),
    const Locale('zh', 'TW'): (
      billing: '請選擇帳單日',
      due: '請選擇還款日',
      hint: '補充帳單日與還款日，以啟用本期帳單與還款提醒',
    ),
    const Locale('en'): (
      billing: 'Please select a billing day',
      due: 'Please select a payment due day',
      hint:
          'Add billing and payment due days to enable current statement and payment reminders',
    ),
  }.entries) {
    testWidgets('信用卡必填校验与老卡软提示文案覆盖 ${entry.key}', (tester) async {
      await open(tester, locale: entry.key);
      final l =
          AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
      await selectGroupAndType(
          tester, l.accountGroupLiability, l.accountTypeCreditCard);
      await tester.enterText(
          find.byKey(const ValueKey('account-name')), 'Locale Card');
      await save(tester);
      expect(find.text(entry.value.billing), findsOneWidget);
      expect(find.text(entry.value.due), findsOneWidget);
      await close(tester);

      final legacyId = await repo.createAccount(
          ledgerId: 1, name: 'Legacy ${entry.key}', type: 'credit_card');
      await open(tester,
          account: await repo.getAccount(legacyId), locale: entry.key);
      expect(find.text(entry.value.hint), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('无流水账户可以选择美元并实际保存币种', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '合成美元');
    final currency = find.byKey(const ValueKey('account-currency'));
    await tester.ensureVisible(currency);
    await tester.tap(currency);
    await modal(tester);
    final usd = find.descendant(
        of: find.byType(BeeSheet), matching: find.textContaining('(USD)'));
    await tester.ensureVisible(usd);
    await tester.tap(usd);
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('account-balance-amount')), '12.50');
    await save(tester);
    final saved = (await repo.getAllAccounts()).single;
    expect(saved.currency, 'USD');
    expect(saved.initialBalance, 12.5);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    await close(tester);
  });
  testWidgets('仅修改元信息不覆盖打开页面后并发新增账单的余额', (tester) async {
    final account = await cashWithHistory();
    await open(tester, account: account);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '更名现金');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        accountId: account.id,
        amount: 5,
        happenedAt: DateTime(2026, 10, 24));
    await save(tester);
    expect((await repo.getAccount(account.id))!.name, '更名现金');
    expect(await repo.getAccountBalance(account.id), 75);
    expect((await repo.getTransactionsByLedger(1)).length, 2);
    await close(tester);
  });
  testWidgets('银行卡切换为现金清除卡信息，同时保留正在编辑的备注', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1,
        name: '银行卡',
        type: 'bank_card',
        initialBalance: 100,
        bankName: '合成银行',
        cardLastFour: '1234',
        note: '旧备注');
    await open(tester, account: await repo.getAccount(id));
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await tester.tap(find.text(l.accountTypeCash));
    await tester.pumpAndSettle();
    final note = find.byKey(const ValueKey('account-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, '现金仍保留这条备注');
    await save(tester);
    final saved = (await repo.getAccount(id))!;
    expect(saved.type, 'cash');
    expect(saved.bankName, isEmpty);
    expect(saved.cardLastFour, isEmpty);
    expect(saved.note, '现金仍保留这条备注');
    expect(await repo.getAccountBalance(id), 100);
    await close(tester);
  });
  testWidgets('备注可以实际清空，原估值账户展示可编辑余额且仅改元信息保留原价值', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1,
        name: '合成投资',
        type: 'investment',
        initialBalance: -100,
        note: '需要清除');
    await open(tester, account: await repo.getAccount(id));
    expect(find.byKey(const ValueKey('account-balance-amount')), findsOneWidget);
    final note = find.byKey(const ValueKey('account-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, '');
    await save(tester);
    final saved = (await repo.getAccount(id))!;
    expect(saved.initialBalance, -100);
    expect(saved.note, isEmpty);
    await close(tester);
  });
  testWidgets('开启不计入总资产后保存账户带该标记，编辑可关闭', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '个税账户');
    final toggle = find.byKey(const ValueKey('account-exclude-from-total'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await save(tester);
    final created = (await repo.getAllAccounts()).single;
    expect(created.excludeFromTotal, isTrue);

    await open(tester, account: created);
    final editToggle = find.byKey(const ValueKey('account-exclude-from-total'));
    await tester.ensureVisible(editToggle);
    await tester.tap(editToggle);
    await tester.pumpAndSettle();
    await save(tester);
    expect((await repo.getAccount(created.id))!.excludeFromTotal, isFalse);
    await close(tester);
  });
  testWidgets('编辑资产账户可在12种资产类自由切换（如其他→定期存款），禁止跨切负债类', (tester) async {
    final id = await repo.createAccount(
        ledgerId: 1, name: '三年存单', type: 'other', initialBalance: 50000);
    await open(tester, account: await repo.getAccount(id));
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    expect(find.text(l.accountTypeSwitchAssetOnlyHint), findsOneWidget);

    // 尝试切到负债类：被禁用
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeLoan);
    // 再切到投资与储蓄下的「定期存款」：允许
    await selectGroupAndType(
        tester, l.accountGroupInvestment, l.accountTypeDeposit);
    await save(tester);
    final saved = (await repo.getAccount(id))!;
    expect(saved.type, 'deposit');
    expect(saved.initialBalance, 50000);
    await close(tester);
  });
  testWidgets('新建贷款正数欠款存为负值，溢缴贷款编辑备注不意外翻转符号', (tester) async {
    await open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeLoan);
    expect(find.byKey(const ValueKey('account-loan-input-hint')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '杭州房贷');
    await tester.enterText(
        find.byKey(const ValueKey('account-balance-amount')), '485000');
    await save(tester);
    final loan = (await repo.getAllAccounts()).single;
    expect(loan.type, 'loan');
    expect(loan.initialBalance, -485000);

    // 溢缴贷款（balance > 0）编辑备注不翻转正号
    final overpaidId = await repo.createAccount(
        ledgerId: 1, name: '溢缴贷款', type: 'loan', initialBalance: 500);
    await open(tester, account: await repo.getAccount(overpaidId));
    expect(find.byKey(const ValueKey('account-loan-balance-kind')),
        findsOneWidget);
    final note = find.byKey(const ValueKey('account-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, '超额还本备注');
    await save(tester);
    final updated = (await repo.getAccount(overpaidId))!;
    expect(updated.initialBalance, 500);
    expect(updated.note, '超额还本备注');
    await close(tester);
  });
  testWidgets('有交易的账户保持原币种锁，并使用规范提示弹窗', (tester) async {
    final account = await cashWithHistory();
    await open(tester, account: account);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    final currency = find.byKey(const ValueKey('account-currency'));
    await tester.ensureVisible(currency);
    await tester.tap(currency);
    await modal(tester);
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(find.text(l.accountCurrencyLocked), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect((await repo.getAccount(account.id))!.currency, 'CNY');
    expect(await repo.getAccountBalance(account.id), 80);
    await close(tester);
  });
  testWidgets('隐藏取消不改数据，确认清空目标默认账户，恢复不擅自重设默认', (tester) async {
    final account = await cashWithHistory();
    final other =
        await repo.createAccount(ledgerId: 1, name: '其他现金', type: 'cash');
    await container
        .read(defaultAccountSetterProvider)
        .setDefaultExpenseAccountId(account.id);
    await container
        .read(defaultAccountSetterProvider)
        .setDefaultIncomeAccountId(other);
    await open(tester, account: account);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    Future<void> ask() async {
      await tester.ensureVisible(find.text(l.accountHide));
      await tester.tap(find.text(l.accountHide));
      await modal(tester);
    }

    await ask();
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.commonCancel)));
    await tester.pumpAndSettle();
    expect((await repo.getAccount(account.id))!.hidden, isFalse);
    expect(await container.read(defaultExpenseAccountIdProvider.future),
        account.id);
    await ask();
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.accountHide)));
    await tester.pumpAndSettle();
    expect((await repo.getAccount(account.id))!.hidden, isTrue);
    expect(
        await container.read(defaultExpenseAccountIdProvider.future), isNull);
    expect(await container.read(defaultIncomeAccountIdProvider.future), other);
    await open(tester, account: await repo.getAccount(account.id));
    await tester.ensureVisible(find.text(l.accountUnhide));
    await tester.tap(find.text(l.accountUnhide));
    await tester.pumpAndSettle();
    expect((await repo.getAccount(account.id))!.hidden, isFalse);
    expect(await repo.getAccountBalance(account.id), 80);
    expect(
        await container.read(defaultExpenseAccountIdProvider.future), isNull);
    await close(tester);
  });
  testWidgets('删除规范确认的取消和确认均保留原有流水', (tester) async {
    final account = await cashWithHistory();
    final original = await repo.getTransactionsByLedger(1);
    await open(tester, account: account);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    Future<void> ask() async {
      await tester.ensureVisible(find.text(l.commonDelete));
      await tester.tap(find.text(l.commonDelete));
      await modal(tester);
      expect(find.text(l.accountDeleteWarningMessage(1)), findsOneWidget);
    }

    await ask();
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.commonCancel)));
    await tester.pumpAndSettle();
    expect(await repo.getAccount(account.id), account);
    await ask();
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.commonDelete)));
    await tester.pumpAndSettle();
    expect(await repo.getAccount(account.id), isNull);
    expect(await repo.getTransactionsByLedger(1), original);
    await close(tester);
  });
  testWidgets('余额写入失败回滚资料和平账记录，重试只产生一次调整', (tester) async {
    final account = await cashWithHistory();
    final before = await repo.getTransactionsByLedger(1);
    final failing = _FailingAdjustmentRepository(db);
    container.dispose();
    repo = failing;
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
    await open(tester, account: account);
    await tester.enterText(find.byKey(const ValueKey('account-name')), '失败后重试');
    await tester.enterText(
        find.byKey(const ValueKey('account-balance-amount')), '90');
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    Future<void> adjust() async {
      await save(tester, decision: true);
      await tester.tap(find.text(l.accountBalanceAdjustmentCreate));
      await tester.pump(const Duration(milliseconds: 300));
      final confirm = find.text(l.accountBalanceAdjustmentConfirmCreate);
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
    }

    await adjust();
    expect(await repo.getAccount(account.id), account);
    expect(await repo.getTransactionsByLedger(1), before);
    expect(await repo.getAllCategories(), isEmpty);
    failing.fail = false;
    await adjust();
    expect((await repo.getAccount(account.id))!.name, '失败后重试');
    expect(await repo.getAccountBalance(account.id), 90);
    expect((await repo.getTransactionsByLedger(1)).length, 2);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  for (final choice in <bool?>[null, false, true]) {
    testWidgets('真实账户余额修改保留取消/仅改余额/平账记录三分支 $choice', (tester) async {
      final account = await cashWithHistory();
      final before = await repo.getTransactionsByLedger(1);
      await open(tester, account: account);
      await tester.enterText(
          find.byKey(const ValueKey('account-balance-amount')), '90');
      await save(tester, decision: true);
      final l =
          AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
      if (choice == null) {
        await tester.tap(find.byType(CloseButton));
      } else {
        if (choice) {
          await tester.tap(find.text(l.accountBalanceAdjustmentCreate));
          await tester.pump(const Duration(milliseconds: 300));
        }
        final confirm = find.text(choice
            ? l.accountBalanceAdjustmentConfirmCreate
            : l.accountBalanceAdjustmentConfirmOnly);
        await tester.ensureVisible(confirm);
        await tester.tap(confirm);
      }
      await tester.pumpAndSettle();
      expect(
          await repo.getAccountBalance(account.id), choice == null ? 80 : 90);
      final after = await repo.getTransactionsByLedger(1);
      expect(after.length, choice == true ? before.length + 1 : before.length);
      for (final original in before) {
        expect(after.singleWhere((item) => item.id == original.id), original);
      }
      if (choice == true) {
        final created = after
            .singleWhere((item) => !before.any((old) => old.id == item.id));
        expect(created.type, 'income');
        expect(created.amount, 10);
        expect(created.accountId, account.id);
      }
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('编辑信用卡仅切换归属规则时先写偏好再记同步变更，DB 失败自动回滚偏好', (tester) async {
    final tracker = ChangeTracker(db);
    final inspectRepo = _RuleSyncInspectRepository(db, changeTracker: tracker);
    container.dispose();
    repo = inspectRepo;
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
    final id = await repo.createAccount(
      ledgerId: 1,
      name: '归属同步测试卡',
      type: 'credit_card',
      billingDay: 5,
      paymentDueDay: 23,
      syncId: 'cc-rule-sync-widget',
    );
    await tracker.markPushed(
      (await tracker.getUnpushedChangesForLedger(0)).map((c) => c.id).toList(),
    );
    await CreditCardBillingRuleStore.save(id, CreditBillingDayRule.nextCycle);

    // 1. DB 写入失败时，归属偏好回滚回旧值 nextCycle
    inspectRepo.failUpdate = true;
    final account = (await repo.getAccount(id))!;
    await open(tester, account: account);
    final seg = find.byKey(const ValueKey('account-credit-billing-rule-segmented'));
    await tester.ensureVisible(seg);
    await tester.pumpAndSettle();
    await tester.tap(find.text('计入本期'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(inspectRepo.ruleObservedDuringUpdate, CreditBillingDayRule.currentCycle);
    expect(await CreditCardBillingRuleStore.loadStored(id), CreditBillingDayRule.nextCycle);
    expect(await tracker.getUnpushedChangesForLedger(0), isEmpty);

    // 2. DB 正常写入时，updateAccount 阶段即可读到最新 currentCycle，并登记 user-global account change
    inspectRepo.failUpdate = false;
    inspectRepo.ruleObservedDuringUpdate = null;
    await save(tester);
    expect(inspectRepo.ruleObservedDuringUpdate, CreditBillingDayRule.currentCycle);
    expect(await CreditCardBillingRuleStore.loadStored(id), CreditBillingDayRule.currentCycle);
    final unpushed = await tracker.getUnpushedChangesForLedger(0);
    expect(
      unpushed.any(
        (c) =>
            c.entityType == 'account' &&
            c.entitySyncId == 'cc-rule-sync-widget' &&
            c.action == 'update',
      ),
      isTrue,
    );
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('溢缴贷款在编辑页切到「当前欠款」后仍保留切换分段控件，可来回切换并保存', (tester) async {
    final overpaidId = await repo.createAccount(
        ledgerId: 1, name: '溢缴房贷', type: 'loan', initialBalance: 500);
    await open(tester, account: await repo.getAccount(overpaidId));
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));

    final seg = find.byKey(const ValueKey('account-loan-balance-kind'));
    expect(seg, findsOneWidget);

    // 切到「当前欠款」时分段控件保持挂载，不会消失
    await tester.tap(find.descendant(
        of: seg, matching: find.text(l.valuationCurrentDebt)));
    await tester.pumpAndSettle();
    expect(seg, findsOneWidget);

    // 可再切回「贷款溢缴」
    await tester.tap(
        find.descendant(of: seg, matching: find.text(l.loanOverpayment)));
    await tester.pumpAndSettle();
    expect(seg, findsOneWidget);

    // 再切回「当前欠款」并保存，确认余额符号翻转为 -500
    await tester.tap(find.descendant(
        of: seg, matching: find.text(l.valuationCurrentDebt)));
    await tester.pumpAndSettle();
    await save(tester, decision: true);
    await tester.tap(find.text(l.accountBalanceAdjustmentOnly));
    await tester.pump(const Duration(milliseconds: 300));
    final confirmOnly = find.text(l.accountBalanceAdjustmentConfirmOnly);
    await tester.ensureVisible(confirmOnly);
    await tester.tap(confirmOnly);
    await tester.pumpAndSettle();
    expect(await repo.getAccountBalance(overpaidId), -500);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('编辑页临时切类型再切回信用卡时保留额度、账单日、银行卡号与提醒草稿', (tester) async {
    await open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeCreditCard);
    await tester.enterText(
        find.byKey(const ValueKey('account-name')), '草稿保留信用卡');
    final limitField = find.byKey(const ValueKey('account-credit-limit'));
    await tester.ensureVisible(limitField);
    await tester.enterText(limitField, '20000');
    await pickCreditDay(tester, const ValueKey('account-billing-day'), 5);
    await pickCreditDay(tester, const ValueKey('account-payment-due-day'), 25);
    final bankField = find.byKey(const ValueKey('account-bank-name'));
    await tester.ensureVisible(bankField);
    await tester.enterText(bankField, '招行');
    final lastFourField = find.byKey(const ValueKey('account-card-last-four'));
    await tester.ensureVisible(lastFourField);
    await tester.enterText(lastFourField, '8888');
    final reminderToggle =
        find.widgetWithText(BeeToggleRow, l.creditCardReminderTitle);
    await tester.ensureVisible(reminderToggle);
    await tester.tap(reminderToggle);
    await tester.pumpAndSettle();

    // 误点切到贷款，再切回信用卡
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeLoan);
    await selectGroupAndType(
        tester, l.accountGroupLiability, l.accountTypeCreditCard);

    expect(find.text('20000'), findsOneWidget);
    expect(find.text(l.dayOfMonth(5)), findsOneWidget);
    expect(find.text(l.dayOfMonth(25)), findsOneWidget);
    expect(find.text('招行'), findsOneWidget);
    expect(find.text('8888'), findsOneWidget);
    expect(find.byKey(const ValueKey('account-credit-reminder-days')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('编辑页删除账户递增 statsRefreshProvider、清理信用卡归属偏好并返回 deleted',
      (tester) async {
    final id = await repo.createAccount(
      ledgerId: 1,
      name: '待删信用卡',
      type: 'credit_card',
      billingDay: 5,
      paymentDueDay: 25,
    );
    await CreditCardBillingRuleStore.save(id, CreditBillingDayRule.currentCycle);
    final account = (await repo.getAccount(id))!;
    final beforeTick = container.read(statsRefreshProvider);

    Object? popResult;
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
              onPressed: () async {
                popResult = await Navigator.push<Object?>(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AccountEditPage(ledgerId: 1, account: account),
                  ),
                );
              },
              child: const Text('打开编辑'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('打开编辑'));
    await tester.pumpAndSettle();

    final l = AppLocalizations.of(tester.element(find.byType(AccountEditPage)));
    await tester.ensureVisible(find.text(l.commonDelete));
    await tester.tap(find.text(l.commonDelete));
    await modal(tester);
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l.commonDelete)));
    await tester.pumpAndSettle();

    expect(popResult, 'deleted');
    expect(await repo.getAccount(id), isNull);
    expect(await CreditCardBillingRuleStore.loadStored(id), isNull);
    expect(container.read(statsRefreshProvider), greaterThan(beforeTick));
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
