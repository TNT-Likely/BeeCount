import 'package:beecount/data/db.dart';
import 'package:beecount/utils/reimbursement_amounts.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx({
  String type = 'expense',
  double amount = 100,
  double? nativeAmount,
  int status = 0,
  double reimbursed = 0,
}) =>
    Transaction(
      id: 1,
      ledgerId: 1,
      type: type,
      amount: amount,
      happenedAt: DateTime(2026, 8, 1),
      excludeFromStats: false,
      excludeFromBudget: false,
      currencyCode: nativeAmount == null ? null : 'USD',
      nativeAmount: nativeAmount,
      reimbursementStatus: status,
      reimbursedAmount: reimbursed,
    );

void main() {
  group('personalExpenseAmount', () {
    test('非报销：全额计入个人支出', () {
      expect(personalExpenseAmount(_tx()), 100);
    });

    test('报销中：垫付期不计入个人支出', () {
      expect(
        personalExpenseAmount(_tx(status: ReimbursementStatus.pending)),
        0,
      );
    });

    test('已报销且全额收回：个人支出为 0', () {
      expect(
        personalExpenseAmount(
          _tx(status: ReimbursementStatus.done, reimbursed: 100),
        ),
        0,
      );
    });

    test('已报销但打折：差额计入个人支出', () {
      expect(
        personalExpenseAmount(
          _tx(status: ReimbursementStatus.done, reimbursed: 90),
        ),
        10,
      );
    });

    test('实收超过原金额：截断为 0，不出负数', () {
      expect(
        personalExpenseAmount(
          _tx(status: ReimbursementStatus.done, reimbursed: 120),
        ),
        0,
      );
    });

    test('外币按本位币快照计算差额', () {
      expect(
        personalExpenseAmount(_tx(
          amount: 20,
          nativeAmount: 144,
          status: ReimbursementStatus.done,
          reimbursed: 140,
        )),
        4,
      );
    });

    test('收入与转账不受报销状态影响', () {
      expect(
        personalExpenseAmount(_tx(
          type: 'income',
          status: ReimbursementStatus.pending,
        )),
        100,
      );
    });
  });

  group('advancePendingAmount', () {
    test('只统计报销中的支出', () {
      expect(
        advancePendingAmount(_tx(status: ReimbursementStatus.pending)),
        100,
      );
      expect(advancePendingAmount(_tx()), 0);
      expect(
        advancePendingAmount(_tx(
          type: 'income',
          status: ReimbursementStatus.pending,
        )),
        0,
      );
      expect(
        advancePendingAmount(
          _tx(status: ReimbursementStatus.done, reimbursed: 100),
        ),
        0,
      );
    });

    test('外币垫付按本位币快照', () {
      expect(
        advancePendingAmount(_tx(
          amount: 20,
          nativeAmount: 144,
          status: ReimbursementStatus.pending,
        )),
        144,
      );
    });
  });

  test('ReimbursementStatus.isValid 只认 0/1/2', () {
    expect(ReimbursementStatus.isValid(0), isTrue);
    expect(ReimbursementStatus.isValid(1), isTrue);
    expect(ReimbursementStatus.isValid(2), isTrue);
    expect(ReimbursementStatus.isValid(3), isFalse);
    expect(ReimbursementStatus.isValid(-1), isFalse);
  });
}
