// `TransactionRepository.getRecentTransactions` 契约测试。
//
// 供桌面小组件「最近交易」类型取数用(.docs/home-widget/plan.md §一.3):
// 按 happenedAt 降序取前 limit 笔、按 ledgerId 隔离、不做任何 exclude 过滤
// (与 totalsByCategory 等统计口径不同 —— 这里是纯"最近记录"列表)。

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/exceptions.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late BeeDatabase db;
  late LocalRepository repo;

  setUp(() async {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await repo.createLedger(name: '日常');
    await repo.createLedger(name: '旅行');
  });

  tearDown(() async => db.close());

  test('账本已删除时，即使显式传入本位币快照也不能新建或改写历史交易', () async {
    final id = await repo.addTransaction(
        ledgerId: 1, type: 'expense', amount: 10, happenedAt: DateTime(2026));
    // 模拟旧版已有账单，但账本行缺失。另一账本存在也不允许自动改投。
    await (db.delete(db.ledgers)..where((l) => l.id.equals(1))).go();
    for (final kind in ['expense', 'income', 'transfer']) {
      await expectLater(
          repo.addTransaction(
              ledgerId: 1,
              type: kind,
              amount: 99,
              currencyCode: 'CNY',
              nativeAmount: 99,
              happenedAt: DateTime(2026)),
          throwsA(RecordingLedgerException.missing));
    }
    await expectLater(
        repo.updateTransaction(id: id, type: 'expense', amount: 99),
        throwsA(RecordingLedgerException.missing));
    final rows = await db.select(db.transactions).get();
    expect(rows.single.ledgerId, 1);
    expect(rows.single.amount, 10);
    expect((await repo.getAllLedgers()).single.id, 2);
  });

  test('按 happenedAt 降序返回,且遵守 limit', () async {
    await repo.addTransaction(
        ledgerId: 1, type: 'expense', amount: 10, happenedAt: DateTime(2026, 7, 1));
    await repo.addTransaction(
        ledgerId: 1, type: 'expense', amount: 20, happenedAt: DateTime(2026, 7, 3));
    await repo.addTransaction(
        ledgerId: 1, type: 'expense', amount: 30, happenedAt: DateTime(2026, 7, 2));

    final result = await repo.getRecentTransactions(1, limit: 2);

    expect(result.length, 2);
    expect(result[0].amount, 20); // 7-3 最新
    expect(result[1].amount, 30); // 7-2 次新;7-1 那笔被 limit 截掉
  });

  test('按 ledgerId 隔离,不泄漏其它账本的交易', () async {
    await repo.addTransaction(
        ledgerId: 1, type: 'expense', amount: 10, happenedAt: DateTime(2026, 7, 1));
    await repo.addTransaction(
        ledgerId: 2, type: 'expense', amount: 999, happenedAt: DateTime(2026, 7, 5));

    final result = await repo.getRecentTransactions(1, limit: 10);

    expect(result.length, 1);
    expect(result.single.amount, 10);
  });

  test('不做任何 exclude 过滤:excludeFromStats/excludeFromBudget/转账均返回', () async {
    final accA = await repo.createAccount(ledgerId: 1, name: 'A');
    final accB = await repo.createAccount(ledgerId: 1, name: 'B');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 10,
        happenedAt: DateTime(2026, 7, 1),
        excludeFromStats: true);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 20,
        happenedAt: DateTime(2026, 7, 2),
        excludeFromBudget: true);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 30,
        accountId: accA,
        toAccountId: accB,
        happenedAt: DateTime(2026, 7, 3));

    final result = await repo.getRecentTransactions(1, limit: 10);

    expect(result.length, 3);
    expect(result.map((t) => t.type).toSet(), {'expense', 'transfer'});
  });

  test('空账本返回空列表', () async {
    final result = await repo.getRecentTransactions(999, limit: 10);
    expect(result, isEmpty);
  });
}
