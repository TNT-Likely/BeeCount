import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/utils/reimbursement_amounts.dart';

void main() {
  late BeeDatabase db;
  late LocalRepository repo;

  setUp(() {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
  });

  tearDown(() async => db.close());

  Future<int> seedLedger() => db.into(db.ledgers).insert(
        LedgersCompanion.insert(name: '报销测试'),
      );

  Future<int> addExpense(
    int lid,
    double amount,
    DateTime at, {
    int status = ReimbursementStatus.none,
    double reimbursed = 0,
  }) =>
      repo.addTransaction(
        ledgerId: lid,
        type: 'expense',
        amount: amount,
        happenedAt: at,
        reimbursementStatus: status,
        reimbursedAmount: reimbursed,
      );

  test('报销中：当期支出为 0，垫付待报销单列', () async {
    final lid = await seedLedger();
    await addExpense(lid, 300, DateTime(2026, 8, 5),
        status: ReimbursementStatus.pending);
    await addExpense(lid, 50, DateTime(2026, 8, 6));

    final (_, expense) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(expense, 50, reason: '垫付的 300 不计入个人支出');

    final pending = await repo.advancePendingInRange(
      ledgerId: lid,
      start: DateTime(2026, 8, 1),
      end: DateTime(2026, 9, 1),
    );
    expect(pending, 300);
  });

  test('已报销全额：支出为 0', () async {
    final lid = await seedLedger();
    await addExpense(lid, 200, DateTime(2026, 8, 5),
        status: ReimbursementStatus.done, reimbursed: 200);
    final (_, expense) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(expense, 0);
  });

  test('报销打折：差额计入支出，归在原发生月', () async {
    final lid = await seedLedger();
    final id = await addExpense(lid, 100, DateTime(2026, 8, 5),
        status: ReimbursementStatus.done, reimbursed: 90);
    var (_, expense) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(expense, 10);

    // 事后补登实收 90（到账发生在 9 月），差额仍回填 8 月
    await repo.updateTransaction(
      id: id,
      type: 'expense',
      amount: 100,
      happenedAt: DateTime(2026, 8, 5),
      reimbursementStatus: ReimbursementStatus.done,
      reimbursedAmount: 90,
    );
    (_, expense) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(expense, 10);
    final (_, sept) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 9, 1));
    expect(sept, 0, reason: '9 月只有回款收入，不产生支出');
  });

  test('非报销支出保持原口径', () async {
    final lid = await seedLedger();
    await addExpense(lid, 88, DateTime(2026, 8, 7));
    final (_, expense) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(expense, 88);
  });

  test('报销中的支出不计入分类统计', () async {
    final lid = await seedLedger();
    final catId = await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            name: '交通',
            kind: 'expense',
          ),
        );
    await repo.addTransaction(
      ledgerId: lid,
      type: 'expense',
      amount: 120,
      categoryId: catId,
      happenedAt: DateTime(2026, 8, 8),
      reimbursementStatus: ReimbursementStatus.pending,
    );
    await repo.addTransaction(
      ledgerId: lid,
      type: 'expense',
      amount: 30,
      categoryId: catId,
      happenedAt: DateTime(2026, 8, 9),
    );

    final rows = await repo.totalsByCategory(
      ledgerId: lid,
      type: 'expense',
      start: DateTime(2026, 8, 1),
      end: DateTime(2026, 9, 1),
    );
    final row = rows.where((r) => r.id == catId).toList();
    expect(row.length, 1);
    expect(row.single.total, 30);
  });

  test('收入不受报销字段影响', () async {
    final lid = await seedLedger();
    await repo.addTransaction(
      ledgerId: lid,
      type: 'income',
      amount: 500,
      happenedAt: DateTime(2026, 8, 10),
      // 即便误写状态，收入也不参与报销口径
      reimbursementStatus: ReimbursementStatus.pending,
    );
    final (income, _) =
        await repo.monthlyTotals(ledgerId: lid, month: DateTime(2026, 8, 1));
    expect(income, 500);
  });

  test('advancePendingInRange 只统计本区间报销中的支出', () async {
    final lid = await seedLedger();
    await addExpense(lid, 100, DateTime(2026, 7, 31),
        status: ReimbursementStatus.pending);
    await addExpense(lid, 200, DateTime(2026, 8, 15),
        status: ReimbursementStatus.pending);
    await addExpense(lid, 300, DateTime(2026, 8, 16),
        status: ReimbursementStatus.done, reimbursed: 300);

    final pending = await repo.advancePendingInRange(
      ledgerId: lid,
      start: DateTime(2026, 8, 1),
      end: DateTime(2026, 9, 1),
    );
    expect(pending, 200);
  });
}
