import '../data/db.dart';

/// 报销三态常量。
///
/// 只对支出有意义；收入与转账恒为 [none]，不做约束。
class ReimbursementStatus {
  const ReimbursementStatus._();

  /// 普通消费，全额计入个人支出。
  static const int none = 0;

  /// 已垫付，等待公司还款。个人支出为 0，单列"垫付待报销"。
  static const int pending = 1;

  /// 已到账(或直接标记已报销)。个人支出 = 原金额 - 实收，负值截断为 0。
  static const int done = 2;

  static bool isValid(int v) => v == none || v == pending || v == done;
}

/// 该笔交易计入"个人支出"的金额（账本本位币口径）。
///
/// 这是全 App 唯一的支出统计口径入口：统计、预算、小组件、AI 分析都必须
/// 走这里，否则会出现"明细对、报表错"。账户余额与本函数无关，永远按流水算。
double personalExpenseAmount(Transaction t) {
  final base = t.nativeAmount ?? t.amount;
  if (t.type != 'expense') return base;
  switch (t.reimbursementStatus) {
    case ReimbursementStatus.pending:
      return 0;
    case ReimbursementStatus.done:
      final own = base - t.reimbursedAmount;
      return own > 0 ? own : 0;
    default:
      return base;
  }
}

/// 该笔的"垫付待报销"金额（仅报销中的支出）。
///
/// 这部分既不算支出也不算收入，月报单列展示。
double advancePendingAmount(Transaction t) {
  if (t.type != 'expense' ||
      t.reimbursementStatus != ReimbursementStatus.pending) {
    return 0;
  }
  return t.nativeAmount ?? t.amount;
}
