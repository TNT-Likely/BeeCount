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
      creditLimit: 30000,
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
    // 合成数据：上期消费 1520 - 部分还款 1000 = 结转 520；
    // 本期普通消费 4620 + 取现转出 500 - 2 笔退款 (50 + 36.50 = 86.50) - 周期内还款 2300 = 3253.50
    // 账单日 12/05 当天消费 1466.50（默认计入下期未出账，总欠款 = 4720.00，可用 = 25280.00）
    await repo.addTransaction(
      ledgerId: 1,
      type: 'expense',
      amount: 1520.00,
      accountId: cardId,
      happenedAt: DateTime(2026, 10, 15, 12, 0),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'transfer',
      amount: 1000.00,
      accountId: bankId,
      toAccountId: cardId,
      happenedAt: DateTime(2026, 10, 25, 9, 0),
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
      amount: 50.00,
      accountId: cardId,
      happenedAt: DateTime(2026, 11, 22, 14, 0),
    );
    await repo.addTransaction(
      ledgerId: 1,
      type: 'income',
      amount: 36.50,
      accountId: cardId,
      happenedAt: DateTime(2026, 11, 25, 16, 30),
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

    // 未设账单日的备用卡不显示本期应还摘要条，但展示最小侵入轻标识「未设账单日 ›」
    expect(find.byKey(ValueKey('credit-statement-banner-$fallbackCardId')), findsNothing);
    final missingTag = find.byKey(const ValueKey('account-credit-missing-days-tag'));
    expect(missingTag, findsOneWidget);
    expect(find.text('未设账单日 ›'), findsOneWidget);

    // 点击列表轻标识直达编辑页
    await tester.ensureVisible(missingTag);
    await tester.pumpAndSettle();
    await tester.tap(missingTag);
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byType(AccountEditPage));
    expect(find.byKey(const ValueKey('account-credit-days-soft-hint')), findsOneWidget);
    Navigator.of(tester.element(find.byType(AccountEditPage))).pop();
    await tester.pumpAndSettle();
    await waitForFinder(tester, banner);

    // 点击本期应还摘要条进入详情页并默认展开本期明细
    await tester.ensureVisible(banner);
    await tester.tap(banner);
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    expect(find.byType(AccountDetailPage), findsOneWidget);
    expect(find.byType(BeeAccountSummaryCard), findsNothing);
    expect(find.byType(BeeCreditStatementHeroCard), findsOneWidget);
    final breakdown = find.byKey(const ValueKey('credit-statement-breakdown'));
    expect(breakdown, findsOneWidget);
    expect(find.text('招商银行 · •• 8862 · CNY'), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('上期结转')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('¥520.00')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('本期消费')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('+¥5,120.00')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('其中含取现 / 转出')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('单独标注')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('¥500.00')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('本期退款')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('−¥86.50')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('周期内还款')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('−¥2,300.00')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('未出账消费（计入下期）')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('¥1,466.50')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('当前总欠款（计入净资产）')), findsOneWidget);
    expect(find.descendant(of: breakdown, matching: find.text('¥4,720.00')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('详情页 v2 单一主数字层级、默认折叠降噪、展开次级卡与切换计入本期即时重算', (tester) async {
    final card = (await repo.getAccount(cardId))!;
    await pumpApp(tester, AccountDetailPage(account: card));
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    // v2 单一主数字层级：仅展示本期应还唯一 Hero，无双主卡
    final hero = tester.widget<BeeCreditStatementHeroCard>(
      find.byKey(ValueKey('credit-statement-card-$cardId')),
    );
    expect(find.byType(BeeAccountSummaryCard), findsNothing);
    expect(hero.heroLabel, '本期应还');
    expect(hero.amount, '3,253.50');
    expect(hero.subtitle, '招商银行 · •• 8862 · CNY');
    expect(find.text('11/05 – 12/04'), findsOneWidget);
    expect(find.text('每月5日出账 · 23日还款'), findsOneWidget);

    // 默认折叠态首屏降噪：本期明细与额度/账户均收起，总欠款/额度/估算可用/脚注不常驻打扰
    expect(find.byKey(const ValueKey('credit-statement-breakdown')), findsNothing);
    expect(find.byKey(const ValueKey('credit-secondary-body')), findsNothing);
    expect(find.text('额度与账户'), findsOneWidget);
    expect(find.text('已用 15.7%'), findsOneWidget);
    expect(find.text('当前总欠款（计入净资产）'), findsNothing);
    expect(find.text('¥30,000.00'), findsNothing);
    expect(find.text('¥25,280.00'), findsNothing);
    expect(find.textContaining('按已记流水'), findsNothing);

    // 展开「额度与账户」次级卡：统一展示信用额度、估算可用、当前总欠款、备注、净资产/账本与精简脚注
    await tester.ensureVisible(find.byKey(const ValueKey('credit-secondary-toggle')));
    await tester.tap(find.byKey(const ValueKey('credit-secondary-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('credit-secondary-body')), findsOneWidget);
    expect(find.text('信用额度'), findsOneWidget);
    expect(find.text('¥30,000.00'), findsOneWidget);
    expect(find.text('估算可用'), findsOneWidget);
    expect(find.text('¥25,280.00'), findsOneWidget);
    expect(find.text('当前总欠款'), findsOneWidget);
    expect(find.text('¥4,720.00'), findsOneWidget);
    expect(find.text('日常消费主卡'), findsOneWidget);
    expect(find.text('估算可用与本期应还均按已记流水计算，实际以银行为准。'), findsOneWidget);

    // 收起次级卡并滚回顶部后展开「查看本期明细」
    await tester.tap(find.byKey(const ValueKey('credit-secondary-toggle')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('credit-statement-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('credit-statement-breakdown')), findsOneWidget);
    expect(find.text('未出账消费（计入下期）'), findsOneWidget);
    expect(find.text('当前总欠款（计入净资产）'), findsOneWidget);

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
    await waitForFinder(tester, find.text('11/06 – 12/05'));
    expect(find.text('11/06 – 12/05'), findsOneWidget);
    expect(find.text('账单日计入本期'), findsOneWidget);
    expect(find.text('+¥6,586.50'), findsOneWidget);
    expect(find.text('暂无'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('加载态局部骨架、错误态回退总欠款可重试恢复、已还清与隐私隐藏正确', (tester) async {
    final card = (await repo.getAccount(cardId))!;

    // 1) 加载态：先挡住账单查询，主卡头部即刻渲染、主数字局部骨架，不阻塞操作按钮
    repo.gate = Completer<void>();
    await pumpApp(tester, AccountDetailPage(account: card));
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-hero-$cardId')));
    expect(
      tester
          .widget<BeeCreditStatementHeroCard>(
            find.byKey(ValueKey('credit-statement-hero-$cardId')),
          )
          .loading,
      isTrue,
    );
    expect(find.text('记一笔还款'), findsOneWidget);

    // 2) 错误态：触发异常 -> 主数字安全回退总欠款 4,720.00 + 内联重试条
    repo.failOnce = true;
    repo.gate!.complete();
    repo.gate = null;
    await waitForFinder(tester, find.byKey(const ValueKey('credit-statement-inline-error')));
    expect(
      tester
          .widget<BeeCreditStatementHeroCard>(
            find.byKey(ValueKey('credit-statement-hero-$cardId')),
          )
          .amount,
      '4,720.00',
    );
    expect(find.text('重试'), findsOneWidget);

    // 点击重试恢复账单 Hero
    await tester.ensureVisible(find.text('重试'));
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-card-$cardId')));

    // 3) 隐私隐藏：所有金额与已用比例遮罩为 •••• / ••%
    container.read(hideAmountsProvider.notifier).state = true;
    await tester.pumpAndSettle();
    expect(find.textContaining('3,253.50'), findsNothing);
    expect(find.text('已用 ••%'), findsOneWidget);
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

  testWidgets('未设账单日/还款日老卡在详情页显示强提示横幅，点击直达编辑页补全后强提示消失', (tester) async {
    Future<void> pickDay(ValueKey<String> key, int day) async {
      final field = find.byKey(key);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (find.byType(CloseButton).evaluate().isNotEmpty) break;
      }
      await tester.pump(const Duration(milliseconds: 300));
      final option = find.descendant(
        of: find.byType(BeeSheet),
        matching: find.text('$day'),
      );
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
    }

    final fallback = (await repo.getAccount(fallbackCardId))!;
    await pumpApp(tester, AccountDetailPage(account: fallback));
    await waitForFinder(tester, find.byKey(ValueKey('credit-statement-hero-$fallbackCardId')));
    final hero = tester.widget<BeeCreditStatementHeroCard>(
      find.byKey(ValueKey('credit-statement-hero-$fallbackCardId')),
    );
    expect(hero.heroLabel, '当前欠款');
    expect(hero.amount, '800.00');
    final prompt = find.byKey(const ValueKey('credit-statement-fallback-prompt'));
    expect(prompt, findsOneWidget);
    expect(find.text('未设置账单日，本期账单未启用'), findsOneWidget);
    expect(find.text('当前仅展示总欠款；补充账单日与还款日后，即可自动计算本期应还并开启还款提醒。'), findsOneWidget);
    expect(find.text('去设置'), findsOneWidget);
    expect(find.byKey(ValueKey('credit-secondary-card-$fallbackCardId')), findsOneWidget);
    expect(find.byKey(const ValueKey('credit-secondary-body')), findsNothing);

    // 点击详情页强提示横幅直达编辑页，呼应编辑页软提示且归属口径置灰
    await tester.tap(prompt);
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byType(AccountEditPage));
    expect(find.byKey(const ValueKey('account-credit-days-soft-hint')), findsOneWidget);
    expect(find.text('补充账单日与还款日，以启用本期账单与还款提醒'), findsOneWidget);
    final seg = tester.widget<BeeSegmented<CreditBillingDayRule>>(
      find.byKey(const ValueKey('account-credit-billing-rule-segmented')),
    );
    expect(seg.onChanged, isNull);
    expect(find.text('请先选择账单日后再设置当天消费归属。'), findsOneWidget);

    // 仅补充账单日并保存 -> 返回详情页仍提示补全还款日
    await pickDay(const ValueKey('account-billing-day'), 5);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.text('未设置还款日，还款提醒未启用'));
    expect(find.text('未设置账单日，本期账单未启用'), findsNothing);
    expect(find.text('未设置还款日，还款提醒未启用'), findsOneWidget);

    // 再次点击强提示进入编辑页补全还款日 -> 软提示消失 -> 保存返回详情页强提示彻底消失
    await tester.tap(prompt);
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.byType(AccountEditPage));
    await pickDay(const ValueKey('account-payment-due-day'), 23);
    expect(find.byKey(const ValueKey('account-credit-days-soft-hint')), findsNothing);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await waitForFinder(tester, find.text('每月5日出账 · 23日还款'));
    expect(prompt, findsNothing);
    expect(find.text('未设置账单日，本期账单未启用'), findsNothing);
    expect(find.text('未设置还款日，还款提醒未启用'), findsNothing);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('未设账单日强提示横幅与列表轻标识覆盖简/繁/英三语及 320px 暗黑小屏无溢出', (tester) async {
    final fallback = (await repo.getAccount(fallbackCardId))!;
    for (final cfg in const [
      (
        locale: Locale('zh'),
        size: Size(320, 568),
        scale: 1.4,
        brightness: Brightness.dark,
        title: '未设置账单日，本期账单未启用',
        action: '去设置',
        tag: '未设账单日 ›',
      ),
      (
        locale: Locale('zh', 'TW'),
        size: Size(375, 667),
        scale: 1.0,
        brightness: Brightness.light,
        title: '未設定結帳日，本期帳單未啟用',
        action: '去設定',
        tag: '未設結帳日 ›',
      ),
      (
        locale: Locale('en'),
        size: Size(320, 568),
        scale: 1.2,
        brightness: Brightness.dark,
        title: 'Billing day not set · Statement disabled',
        action: 'Set up',
        tag: 'Set billing day ›',
      ),
    ]) {
      await pumpApp(
        tester,
        AccountDetailPage(account: fallback),
        size: cfg.size,
        scale: cfg.scale,
        brightness: cfg.brightness,
        locale: cfg.locale,
      );
      await waitForFinder(tester, find.text(cfg.title));
      expect(find.text(cfg.title), findsOneWidget);
      expect(find.text(cfg.action), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);

      await pumpApp(
        tester,
        const AccountsPage(),
        size: cfg.size,
        scale: cfg.scale,
        brightness: cfg.brightness,
        locale: cfg.locale,
      );
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 30));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
      }
      await tester.scrollUntilVisible(
        find.text(cfg.tag),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(cfg.tag), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('暗黑模式 + 320px/375px 小屏 + 三语（zh/zh_TW/en）折叠与展开无溢出', (tester) async {
    final card = (await repo.getAccount(cardId))!;
    for (final cfg in [
      (
        size: const Size(320, 568),
        scale: 1.4,
        brightness: Brightness.dark,
        locale: const Locale('zh'),
        expectTitle: '本期应还',
        expectSecondary: '额度与账户',
      ),
      (
        size: const Size(375, 667),
        scale: 1.0,
        brightness: Brightness.light,
        locale: const Locale('zh', 'TW'),
        expectTitle: '本期應還',
        expectSecondary: '額度與帳戶',
      ),
      (
        size: const Size(320, 568),
        scale: 1.2,
        brightness: Brightness.dark,
        locale: const Locale('en'),
        expectTitle: 'Statement due',
        expectSecondary: 'Credit & Account',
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
      expect(find.text(cfg.expectSecondary), findsOneWidget);
      final toggle = find.byKey(const ValueKey('credit-secondary-toggle'));
      final list = find.byKey(const ValueKey('account-detail-content'));
      for (var i = 0; i < 10 && tester.getCenter(toggle).dy > cfg.size.height - 80; i++) {
        await tester.drag(list, const Offset(0, -240));
        await tester.pumpAndSettle();
      }
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('credit-secondary-body')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });
}
