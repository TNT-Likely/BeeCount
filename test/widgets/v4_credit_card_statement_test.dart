import 'dart:async';

import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/pages/account/account_edit_page.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/utils/credit_card_statement.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ControlledStatementRepo extends LocalRepository {
  _ControlledStatementRepo(super.db);
  Completer<void>? gate;
  bool failOnce = false;

  @override
  Future<CreditCardStatement?> getCreditCardStatement(
    int accountId, {
    CreditBillingDayRule rule = CreditBillingDayRule.nextCycle,
    DateTime? now,
  }) async {
    await gate?.future;
    if (failOnce) {
      failOnce = false;
      throw StateError('Synthetic statement error');
    }
    return super.getCreditCardStatement(accountId, rule: rule, now: now);
  }
}

void main() {
  final fixedNow = DateTime(2026, 12, 6, 10, 0);
  late BeeDatabase db;
  late _ControlledStatementRepo repo;
  late ProviderContainer container;
  late int bankId;
  late int cardId;
  late int fallbackCardId;

  Future<void> seedSyntheticCreditData() async {
    bankId = await repo.createAccount(
      ledgerId: 1,
      name: '招商储蓄卡',
      type: 'bank_card',
      initialBalance: 46200,
    );
    cardId = await repo.createAccount(
      ledgerId: 1,
      name: '招行 Visa 白金',
      type: 'credit_card',
      initialBalance: 0,
      creditLimit: 20000,
      billingDay: 5,
      paymentDueDay: 23,
      bankName: '招商银行',
      cardLastFour: '8862',
      note: '日常消费主卡',
    );
    fallbackCardId = await repo.createAccount(
      ledgerId: 1,
      name: '广发备用卡',
      type: 'credit_card',
      initialBalance: -800,
      creditLimit: 10000,
      cardLastFour: '3104',
    );
    // 合成数据：上期结转 520 + 普通消费 4620 + 取现转出 500 - 退款 86.50 - 周期内还款 2300 = 3253.50
    // 账单日 12/05 当天消费 1466.50（默认计入下期未出账，总欠款 = 4720.00）
    await repo.addTransaction(
      ledgerId: 1,
      type: 'expense',
      amount: 520.00,
      accountId: cardId,
      happenedAt: DateTime(2026, 10, 20, 12, 0),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'expense',
      amount: 4620.00,
      accountId: cardId,
      happenedAt: DateTime(2026, 11, 15, 18, 30),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'transfer',
      amount: 500.00,
      accountId: cardId,
      toAccountId: bankId,
      happenedAt: DateTime(2026, 11, 28, 9, 15),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 86.50,
      accountId: cardId,
      happenedAt: DateTime(2026, 11, 25, 14, 0),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'transfer',
      amount: 2300.00,
      accountId: bankId,
      toAccountId: cardId,
      happenedAt: DateTime(2026, 11, 20, 10, 0),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'expense',
      amount: 1466.50,
      accountId: cardId,
      happenedAt: DateTime(2026, 12, 5, 19, 20),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = _ControlledStatementRepo(db);
    await db.customStatement(
      "INSERT INTO ledgers(id,name,currency) VALUES(1,'日常生活','CNY')",
    );
    await repo.upsertAutoRates(
      base: 'CNY',
      rateDate: '2026-12-06',
      rates: {'USD': '7.1'},
      source: 'synthetic-local',
      fetchedAt: fixedNow.toUtc(),
    );
    await seedSyntheticCreditData();
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        currentLedgerIdProvider.overrideWith((ref) => 1),
        syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
        creditCardStatementClockProvider.overrideWithValue(() => fixedNow),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> pumpApp(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(398, 844),
    double scale = 1.0,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('zh'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      UncontrolledProviderScope(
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
          home: home,
        ),
      ),
    );
  }

  Future<void> waitForFinder(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 25));
      if (finder.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 120));
        return;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
    }
    expect(finder, findsWidgets);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  testWidgets('资产列表信用卡行展示本期应还摘要与倒计时，保留总欠款，点击直达详情展开明细', (tester) async {
    await pumpApp(tester, const AccountsPage());
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-banner-$cardId')));

    // 有账单日卡展示本期应还 ¥3,253.50 + 剩 17 天 + 账单日/还款日
    final banner = find.byKey(ValueKey('credit-statement-banner-$cardId'));
    expect(banner, findsOneWidget);
    expect(find.descendant(of: banner, matching: find.text('本期应还')), findsOneWidget);
    expect(find.descendant(of: banner, matching: find.textContaining('3,253.50')), findsOneWidget);
    expect(find.descendant(of: banner, matching: find.text('剩 17 天')), findsOneWidget);
    expect(find.descendant(of: banner, matching: find.text('账单日 12/05 · 还款日 12/23')), findsOneWidget);

    // 未设账单日的备用卡不显示摘要条，仅回退展示总欠款
    expect(find.byKey(ValueKey('credit-statement-banner-$fallbackCardId')), findsNothing);

    // 点击本期应还摘要条进入详情页并默认展开本期明细
    await tester.ensureVisible(banner);
    await tester.tap(banner);
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    expect(find.byType(AccountDetailPage), findsOneWidget);
    expect(find.byKey(const ValueKey('credit-statement-breakdown')), findsOneWidget);
    expect(find.text('上期结转'), findsOneWidget);
    expect(find.text('¥520.00'), findsOneWidget);
    expect(find.text('本期消费'), findsOneWidget);
    expect(find.text('+¥5,120.00'), findsOneWidget);
    expect(find.text('其中含取现 / 转出'), findsOneWidget);
    expect(find.text('单独标注'), findsOneWidget);
    expect(find.text('¥500.00'), findsOneWidget);
    expect(find.text('本期退款'), findsOneWidget);
    expect(find.text('−¥86.50'), findsOneWidget);
    expect(find.text('周期内还款'), findsOneWidget);
    expect(find.text('−¥2,300.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('详情页折叠/展开明细、跳转修改归属口径为计入本期后即时重算为 ¥4,720.00', (tester) async {
    final card = (await repo.getAccount(cardId))!;
    await pumpApp(tester, AccountDetailPage(account: card));
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    // 默认收起，主卡展示大字 3,253.50 与未出账提示
    expect(find.byKey(const ValueKey('credit-statement-breakdown')), findsNothing);
    expect(find.text('11/05 – 12/04 · 已出账'), findsOneWidget);
    expect(find.text('未出账消费 ¥1,466.50（计入下期）'), findsOneWidget);

    // 点击展开明细
    await tester.ensureVisible(find.byKey(const ValueKey('credit-statement-toggle')));
    await tester.tap(find.byKey(const ValueKey('credit-statement-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('credit-statement-breakdown')), findsOneWidget);

    // 点击明细内归属规则入口进入 AccountEditPage
    await tester.ensureVisible(find.byKey(const ValueKey('credit-statement-rule-link')));
    await tester.tap(find.byKey(const ValueKey('credit-statement-rule-link')));
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byType(AccountEditPage));

    final ruleSegmented = find.byKey(const ValueKey('account-credit-billing-rule-segmented'));
    await tester.ensureVisible(ruleSegmented);
    await tester.tap(find.descendant(of: ruleSegmented, matching: find.text('计入本期')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    // 持久化校验
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(CreditBillingDayRule.prefKey(cardId)), 'current_cycle');

    // 返回详情页后立即刷新为 11/06 – 12/05 与 ¥4,720.00
    await waitForFinder(tester, find.text('11/06 – 12/05 · 已出账'));
    expect(find.text('11/06 – 12/05 · 已出账'), findsOneWidget);
    expect(find.text('+¥6,586.50'), findsOneWidget);
    expect(find.text('账单日后暂无新增未出账消费'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('加载态占位不阻塞总欠款，错误态可重试恢复，已还清与隐私隐藏正确', (tester) async {
    final card = (await repo.getAccount(cardId))!;

    // 1) 加载态：先挡住账单查询，总欠款卡片依然可见，局部渲染骨架
    repo.gate = Completer<void>();
    await pumpApp(tester, AccountDetailPage(account: card));
    await waitForFinder(tester, find.byType(BeeAccountSummaryCard));
    expect(find.byType(BeeCreditStatementSkeleton), findsOneWidget);
    expect(
      tester.widget<BeeAccountSummaryCard>(find.byType(BeeAccountSummaryCard)).amount,
      '4,720.00',
    );

    // 2) 错误态：触发异常 -> 展示局部 BeeStatus 与重试按钮
    repo.failOnce = true;
    repo.gate!.complete();
    repo.gate = null;
    await waitForFinder(tester, find.text('本期账单加载失败'));
    expect(find.text('重试'), findsOneWidget);

    // 点击重试恢复
    await tester.ensureVisible(find.text('重试'));
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    // 3) 隐私隐藏：所有金额遮罩为 ••••
    container.read(hideAmountsProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(find.textContaining('3,253.50'), findsNothing);
    expect(find.textContaining('1,466.50'), findsNothing);
    expect(tester.takeException(), isNull);

    // 4) 已还清状态：补一笔周期内还款使本期应还归零
    container.read(hideAmountsProvider.notifier).state = false;
    await repo.addTransaction(
      ledgerId: 1,
      type: 'transfer',
      amount: 3253.50,
      accountId: bankId,
      toAccountId: cardId,
      happenedAt: DateTime(2026, 12, 1),
    );
    container.read(statsRefreshProvider.notifier).state++;
    await waitForFinder(tester, find.text('已还清'));
    expect(find.text('已还清'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('未设账单日编辑页归属口径置灰提示，详情页回退展示总欠款与原有条款', (tester) async {
    final fallback = (await repo.getAccount(fallbackCardId))!;
    await pumpApp(tester, AccountDetailPage(account: fallback));
    await waitForFinder(tester, find.byType(BeeAccountSummaryCard));
    expect(find.byType(BeeCreditStatementCard), findsNothing);
    expect(find.byType(BeeCreditCardTerms), findsOneWidget);

    await pumpApp(tester, AccountEditPage(ledgerId: 1, account: fallback));
    await waitForFinder(
      tester,
      find.byKey(const ValueKey('account-credit-billing-rule')),
    );
    final seg = tester.widget<BeeSegmented<CreditBillingDayRule>>(
      find.byKey(const ValueKey('account-credit-billing-rule-segmented')),
    );
    expect(seg.onChanged, isNull);
    expect(find.text('请先选择账单日后再设置当天消费归属。'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('暗黑模式 + 320px/375px 小屏 + 三语（zh/zh_TW/en）无溢出', (tester) async {
    final card = (await repo.getAccount(cardId))!;
    for (final cfg in [
      (
        size: const Size(320, 568),
        scale: 1.4,
        brightness: Brightness.dark,
        locale: const Locale('zh'),
        expectTitle: '本期应还',
      ),
      (
        size: const Size(375, 667),
        scale: 1.0,
        brightness: Brightness.light,
        locale: const Locale('zh', 'TW'),
        expectTitle: '本期應還',
      ),
      (
        size: const Size(320, 568),
        scale: 1.2,
        brightness: Brightness.dark,
        locale: const Locale('en'),
        expectTitle: 'Statement due',
      ),
    ]) {
      await pumpApp(
        tester,
        AccountDetailPage(account: card, initialExpandStatement: true),
        size: cfg.size,
        scale: cfg.scale,
        brightness: cfg.brightness,
        locale: cfg.locale,
      );
      await waitForFinder(tester, find.text(cfg.expectTitle));
      expect(find.text(cfg.expectTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });
}
