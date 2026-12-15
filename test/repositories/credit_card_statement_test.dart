import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/utils/credit_card_statement.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late LocalRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
      "INSERT INTO ledgers(id,name,currency,is_shared,my_role) VALUES"
      "(1,'日常生活','CNY',0,'owner'),"
      "(2,'旅行','CNY',0,'owner'),"
      "(3,'他人共享','CNY',1,'editor'),"
      "(4,'我发起的共享','CNY',1,'owner')",
    );
  });

  tearDown(() async => db.close());

  group('账期边界与纯函数计算', () {
    test('默认口径（账单日当天计入下期）与切换口径（计入本期）边界精确切分', () {
      final now = DateTime(2026, 12, 6, 10, 0);
      final nextCycle = resolveLatestCreditBillingCycle(
        billingDay: 5,
        paymentDueDay: 23,
        rule: CreditBillingDayRule.nextCycle,
        now: now,
      );
      expect(nextCycle.start, DateTime(2026, 11, 5));
      expect(nextCycle.endExclusive, DateTime(2026, 12, 5));
      expect(nextCycle.displayEndDate, DateTime(2026, 12, 4));
      expect(nextCycle.statementDate, DateTime(2026, 12, 5));
      expect(nextCycle.dueDate, DateTime(2026, 12, 23));
      expect(nextCycle.daysUntilDue, 17);

      final currentCycle = resolveLatestCreditBillingCycle(
        billingDay: 5,
        paymentDueDay: 23,
        rule: CreditBillingDayRule.currentCycle,
        now: now,
      );
      expect(currentCycle.start, DateTime(2026, 11, 6));
      expect(currentCycle.endExclusive, DateTime(2026, 12, 6));
      expect(currentCycle.displayEndDate, DateTime(2026, 12, 5));
      expect(currentCycle.statementDate, DateTime(2026, 12, 5));
      expect(currentCycle.daysUntilDue, 17);
    });

    test('小月/闰年 29/30/31 日自动夹紧，跨年周期与跨月还款日计算正确', () {
      // 非闰年 2 月：billingDay=31 在 3/2 查上期（2/28）
      final febNonLeap = resolveLatestCreditBillingCycle(
        billingDay: 31,
        paymentDueDay: 20,
        rule: CreditBillingDayRule.nextCycle,
        now: DateTime(2026, 3, 2),
      );
      expect(febNonLeap.start, DateTime(2026, 1, 31));
      expect(febNonLeap.endExclusive, DateTime(2026, 2, 28));
      expect(febNonLeap.daysUntilDue, 18);

      // 闰年 2 月：2024-02-29
      final febLeap = resolveLatestCreditBillingCycle(
        billingDay: 31,
        paymentDueDay: 2,
        rule: CreditBillingDayRule.nextCycle,
        now: DateTime(2024, 2, 29),
      );
      expect(febLeap.start, DateTime(2024, 1, 31));
      expect(febLeap.endExclusive, DateTime(2024, 2, 29));
      expect(febLeap.dueDate, DateTime(2024, 3, 2));
      expect(febLeap.daysUntilDue, 2);

      // 跨年周期 12/26 – 01/25 且账单日 > 还款日（26 > 13）
      final crossYear = resolveLatestCreditBillingCycle(
        billingDay: 26,
        paymentDueDay: 13,
        rule: CreditBillingDayRule.nextCycle,
        now: DateTime(2027, 1, 27),
      );
      expect(crossYear.start, DateTime(2026, 12, 26));
      expect(crossYear.endExclusive, DateTime(2027, 1, 26));
      expect(crossYear.displayEndDate, DateTime(2027, 1, 25));
      expect(crossYear.dueDate, DateTime(2027, 2, 13));
      expect(crossYear.daysUntilDue, 17);
    });
  });

  group('SQLite 聚合查询与边界场景', () {
    test('设计稿合成数据精确验算：默认口径 ¥3,253.50，切换当期 ¥4,720.00，单卡与批量一致', () async {
      final bank = await repo.createAccount(
        ledgerId: 1,
        name: '招商储蓄卡',
        type: 'bank_card',
        initialBalance: 50000,
      );
      final card = await repo.createAccount(
        ledgerId: 1,
        name: '招行 Visa 白金',
        type: 'credit_card',
        initialBalance: 0,
        creditLimit: 20000,
        billingDay: 5,
        paymentDueDay: 23,
      );

      // 上期结转：10/20 消费 520（严格早于 11/05 00:00）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 520.00,
        accountId: card,
        happenedAt: DateTime(2026, 10, 20, 12, 0),
      );
      // 本期普通消费：4,620.00（11/15）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 4620.00,
        accountId: card,
        happenedAt: DateTime(2026, 11, 15, 18, 30),
      );
      // 本期取现/转出：500.00（11/28，计入消费并单独标注）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 500.00,
        accountId: card,
        toAccountId: bank,
        happenedAt: DateTime(2026, 11, 28, 9, 15),
      );
      // 本期退款：86.50（11/25）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'income',
        amount: 86.50,
        accountId: card,
        happenedAt: DateTime(2026, 11, 25, 14, 0),
      );
      // 周期内还款：2,300.00（11/20）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 2300.00,
        accountId: bank,
        toAccountId: card,
        happenedAt: DateTime(2026, 11, 20, 10, 0),
      );
      // 账单日 12/05 当天消费：1,466.50
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 1466.50,
        accountId: card,
        happenedAt: DateTime(2026, 12, 5, 19, 20),
      );

      final now = DateTime(2026, 12, 6, 9, 0);
      expect(await repo.getAccountBalance(card), closeTo(-4720.00, 1e-6));

      // 默认口径：账单日当天计入下期
      final sNext = (await repo.getCreditCardStatement(
        card,
        rule: CreditBillingDayRule.nextCycle,
        now: now,
      ))!;
      expect(sNext.carryoverDebt, closeTo(520.00, 1e-6));
      expect(sNext.normalExpense, closeTo(4620.00, 1e-6));
      expect(sNext.cashOutExpense, closeTo(500.00, 1e-6));
      expect(sNext.cycleExpense, closeTo(5120.00, 1e-6));
      expect(sNext.hasCashOut, isTrue);
      expect(sNext.refund, closeTo(86.50, 1e-6));
      expect(sNext.repayment, closeTo(2300.00, 1e-6));
      expect(sNext.statementDue, closeTo(3253.50, 1e-6));
      expect(sNext.unbilledExpense, closeTo(1466.50, 1e-6));
      expect(sNext.cycle.daysUntilDue, 17);

      // 批量查询与单卡 SQL 完全一致
      final batchNext = await repo.getAllCreditCardStatements(
        rules: {card: CreditBillingDayRule.nextCycle},
        now: now,
      );
      final bNext = batchNext[card]!;
      expect(bNext.statementDue, closeTo(sNext.statementDue, 1e-6));
      expect(bNext.cashOutExpense, closeTo(sNext.cashOutExpense, 1e-6));
      expect(bNext.unbilledExpense, closeTo(sNext.unbilledExpense, 1e-6));

      // 切换口径：账单日当天计入本期
      final sCurrent = (await repo.getCreditCardStatement(
        card,
        rule: CreditBillingDayRule.currentCycle,
        now: now,
      ))!;
      expect(sCurrent.carryoverDebt, closeTo(520.00, 1e-6));
      expect(sCurrent.cycleExpense, closeTo(6586.50, 1e-6));
      expect(sCurrent.cashOutExpense, closeTo(500.00, 1e-6));
      expect(sCurrent.statementDue, closeTo(4720.00, 1e-6));
      expect(sCurrent.unbilledExpense, closeTo(0.0, 1e-6));

      final batchCurrent = await repo.getAllCreditCardStatements(
        rules: {card: CreditBillingDayRule.currentCycle},
        now: now,
      );
      expect(batchCurrent[card]!.statementDue, closeTo(4720.00, 1e-6));
    });

    test('未设账单日或新卡无历史流水均返回 null 回退总欠款', () async {
      final noBillingDay = await repo.createAccount(
        ledgerId: 1,
        name: '无账单日卡',
        type: 'credit_card',
        initialBalance: -800,
      );
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 100,
        accountId: noBillingDay,
        happenedAt: DateTime(2026, 11, 20),
      );
      final newCard = await repo.createAccount(
        ledgerId: 1,
        name: '新卡无流水',
        type: 'credit_card',
        initialBalance: -500,
        billingDay: 5,
        paymentDueDay: 23,
      );

      final now = DateTime(2026, 12, 6);
      expect(
        await repo.getCreditCardStatement(noBillingDay, now: now),
        isNull,
      );
      expect(await repo.getCreditCardStatement(newCard, now: now), isNull);
      expect(await repo.getAllCreditCardStatements(now: now), isEmpty);
    });

    test('已还清/期初溢缴款、账单日后还款不冲减、同卡自转忽略、多账本与 excludeFromStats 口径', () async {
      final bank = await repo.createAccount(
        ledgerId: 1,
        name: '储蓄卡',
        type: 'bank_card',
        initialBalance: 10000,
      );
      final card = await repo.createAccount(
        ledgerId: 1,
        name: '边界测试卡',
        type: 'credit_card',
        initialBalance: 200.0, // 期初溢缴款 200
        billingDay: 5,
        paymentDueDay: 23,
      );

      // 周期内消费 1000（跨旅行个人账本 2，且 excludeFromStats = true，仍计入账单）
      await repo.addTransaction(
        ledgerId: 2,
        type: 'expense',
        amount: 1000.0,
        accountId: card,
        excludeFromStats: true,
        happenedAt: DateTime(2026, 11, 10),
      );
      // 自己 Owner 的共享账本 4 消费 100（计入）
      await repo.addTransaction(
        ledgerId: 4,
        type: 'expense',
        amount: 100.0,
        accountId: card,
        happenedAt: DateTime(2026, 11, 11),
      );
      // 加入的他人共享账本 3 消费 999（必须排除）
      await repo.addTransaction(
        ledgerId: 3,
        type: 'expense',
        amount: 999.0,
        accountId: card,
        happenedAt: DateTime(2026, 11, 12),
      );
      // 同卡自转 300（必须忽略）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 300.0,
        accountId: card,
        toAccountId: card,
        happenedAt: DateTime(2026, 11, 13),
      );
      // 账单日后 12/06 还款 500（归下期，不冲减已出账本期应还）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 500.0,
        accountId: bank,
        toAccountId: card,
        happenedAt: DateTime(2026, 12, 6, 8, 0),
      );
      // 未来日期 12/20 消费 888（不计入本期也不污染未出账）
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 888.0,
        accountId: card,
        happenedAt: DateTime(2026, 12, 20),
      );

      final now = DateTime(2026, 12, 6, 12, 0);
      final stmt = (await repo.getCreditCardStatement(card, now: now))!;
      expect(stmt.openingOverpayment, closeTo(200.0, 1e-6));
      expect(stmt.carryoverDebt, 0.0);
      expect(stmt.cycleExpense, closeTo(1100.0, 1e-6));
      expect(stmt.cashOutExpense, 0.0);
      expect(stmt.repayment, 0.0);
      // -200 (期初溢缴) + 1100 (本期消费) = 900
      expect(stmt.statementDue, closeTo(900.0, 1e-6));
      expect(stmt.unbilledExpense, 0.0);

      // 周期内再还 1000 -> 超额还清，本期应还钳制为 0
      await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 1000.0,
        accountId: bank,
        toAccountId: card,
        happenedAt: DateTime(2026, 11, 25),
      );
      final paid = (await repo.getCreditCardStatement(card, now: now))!;
      expect(paid.statementDue, 0.0);
      expect(paid.isPaidOff, isTrue);

      final batchPaid = await repo.getAllCreditCardStatements(now: now);
      expect(batchPaid[card]!.statementDue, 0.0);
      expect(batchPaid[card]!.isPaidOff, isTrue);
    });
  });
}
