import 'dart:io';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 手算的合成账本。金额、期间和笔数直接给定，不能从另一个业务查询生成预期。
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final at = DateTime(2026, 6, 18, 12);

  LocalRepository memoryRepository() {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    return LocalRepository(db);
  }

  const cases = [
    (omitBudget: true, omitStats: true, expense: 600, used: 130),
    (omitBudget: true, omitStats: false, expense: 630, used: 130),
    (omitBudget: false, omitStats: true, expense: 600, used: 630),
    (omitBudget: false, omitStats: false, expense: 630, used: 630),
  ];
  for (final item in cases) {
    test('B01 B02 · 500 元不计预算 ${item.omitBudget}，30 元不计统计 ${item.omitStats}',
        () async {
      final repo = memoryRepository();
      final ledger = await repo.createLedger(name: '日用');
      final cash = await repo.createAccount(ledgerId: ledger, name: '现金');
      final budget = await repo.createBudget(
          ledgerId: ledger, type: 'total', amount: 1000);

      Future<int> spend(double amount,
              {bool omitBudget = false, bool omitStats = false}) =>
          repo.addTransaction(
            ledgerId: ledger,
            accountId: cash,
            type: 'expense',
            amount: amount,
            happenedAt: at,
            excludeFromBudget: omitBudget,
            excludeFromStats: omitStats,
          );

      await spend(100);
      await spend(500, omitBudget: item.omitBudget);
      await spend(30, omitStats: item.omitStats);

      expect(await repo.getAccountBalance(cash), -630);
      expect(await repo.getLedgerStats(ledgerId: ledger),
          (balance: -630, transactionCount: 3));
      final totals = await repo.totalsInRange(
          ledgerId: ledger, start: DateTime(2026, 6), end: DateTime(2026, 7));
      expect(totals, (0, item.expense), reason: '报表支出只看统计标记');
      expect((await repo.getBudgetUsage(budget, at)).used, item.used,
          reason: '预算用量只看预算标记');
    });
  }

  test('A01 A02 A03 A05 B03 · 同币转账重开后仍只影响两端账户，重复删除只冲销一次', () async {
    final dir = await Directory.systemTemp.createTemp('financial-contract-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/ledger.sqlite');
    final db = BeeDatabase.forTesting(NativeDatabase(file));
    late final int ledger, cash, card, transfer;
    try {
      final repo = LocalRepository(db);
      ledger = await repo.createLedger(name: '日用');
      cash = await repo.createAccount(
          ledgerId: ledger, name: '现金', initialBalance: 100);
      card = await repo.createAccount(
          ledgerId: ledger, name: '银行卡', type: 'bank_card', initialBalance: 50);
      await repo.addTransaction(
          ledgerId: ledger,
          type: 'income',
          amount: 40,
          accountId: cash,
          happenedAt: at);
      expect(await repo.getAccountBalance(cash), 140);
      await repo.addTransaction(
          ledgerId: ledger,
          type: 'expense',
          amount: 20,
          accountId: cash,
          happenedAt: at);
      expect(await repo.getAccountBalance(cash), 120);
      transfer = await repo.addTransaction(
        ledgerId: ledger,
        type: 'transfer',
        amount: 30,
        accountId: cash,
        toAccountId: card,
        happenedAt: at,
      );
    } finally {
      await db.close();
    }

    final reopened = BeeDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);
    final repo = LocalRepository(reopened);
    Future<void> check(int from, int to, int count) async {
      expect(await repo.getAccountBalance(cash), from);
      expect(await repo.getAccountBalance(card), to);
      expect(await repo.getLedgerStats(ledgerId: ledger),
          (balance: 20, transactionCount: count));
      expect(await repo.monthlyTotals(ledgerId: ledger, month: at), (40, 20));
    }

    await check(90, 80, 3);
    await repo.deleteTransaction(transfer);
    await check(120, 50, 2);
    await repo.deleteTransaction(transfer);
    await check(120, 50, 2);
  });

  test('B04 B05 B06 · 跨年账期按本地零点切分，父分类只汇总本账本的直接支出与子分类支出', () async {
    final repo = memoryRepository();
    final ledger = await repo.createLedger(name: '日用');
    final other = await repo.createLedger(name: '旅行');
    await repo.updateLedger(id: ledger, monthStartDay: 10);
    final food = await repo.createCategory(name: '餐饮', kind: 'expense');
    final lunch = await repo.createSubCategory(
        name: '午餐', kind: 'expense', parentId: food);
    final bus = await repo.createCategory(name: '交通', kind: 'expense');
    final budget = await repo.createBudget(
        ledgerId: ledger, type: 'category', categoryId: food, amount: 1000);

    Future<int> spend(int book, int category, double amount, DateTime time) =>
        repo.addTransaction(
            ledgerId: book,
            categoryId: category,
            type: 'expense',
            amount: amount,
            happenedAt: time);

    final first = DateTime(2026, 12, 10);
    final last = DateTime(2027, 1, 9, 23, 59, 59);
    final next = DateTime(2027, 1, 10);
    await spend(ledger, food, 5, DateTime(2026, 12, 9, 23, 59, 59));
    await spend(ledger, food, 7, first);
    await spend(ledger, bus, 19, first);
    await spend(ledger, lunch, 11, last);
    await spend(ledger, lunch, 13, next);
    await spend(other, lunch, 101, last);

    // 12 月账期含餐饮 7 + 11 和交通 19。年度还包含上个账期的餐饮 5。
    expect((await repo.getBudgetUsage(budget, first)).used, 18);
    expect((await repo.getBudgetUsage(budget, last)).used, 18);
    expect((await repo.getBudgetUsage(budget, next)).used, 13);
    expect(await repo.totalsInRange(ledgerId: ledger, start: first, end: next),
        (0, 37));
    expect(
        await repo.monthlyTotals(ledgerId: ledger, month: DateTime(2026, 12)),
        (0, 37));
    expect(await repo.yearlyTotals(ledgerId: ledger, year: 2026), (0, 42));
    expect(await repo.yearlyTotals(ledgerId: ledger, year: 2027), (0, 13));
    expect(await repo.yearlyTotals(ledgerId: other, year: 2027), (0, 101));
  });
}
