import 'dart:math' as math;

/// 账单日当天消费归属规则。
///
/// - [nextCycle]（默认）：账单日当天消费计入下一账期（符合多数银行规则）。
///   对应半开时间戳区间 `[上个账单日 00:00, 本账单日 00:00)`。
/// - [currentCycle]：账单日当天消费计入当期账单。
///   对应半开时间戳区间 `[上个账单日次日 00:00, 本账单日次日 00:00)`（等价自然日 `(上个账单日, 本账单日]`）。
enum CreditBillingDayRule {
  nextCycle('next_cycle'),
  currentCycle('current_cycle');

  const CreditBillingDayRule(this.storageValue);
  final String storageValue;

  static CreditBillingDayRule fromStorage(String? raw) {
    if (raw == currentCycle.storageValue) return currentCycle;
    return nextCycle;
  }

  /// 仅当 [raw] 为合法已落盘枚举值（`next_cycle` / `current_cycle`）时返回对应规则，
  /// 缺失或非法值返回 `null`，供 Cloud 同步缺键保护与防御性解析使用。
  static CreditBillingDayRule? tryFromStorage(String? raw) {
    if (raw == currentCycle.storageValue) return currentCycle;
    if (raw == nextCycle.storageValue) return nextCycle;
    return null;
  }

  /// SharedPreferences key，与 `cc_reminder_enabled_<id>` / `cc_reminder_days_<id>` 保持同一命名规范。
  static String prefKey(int accountId) => 'cc_billing_day_rule_$accountId';
}

/// 信用卡单期账单周期边界。
class CreditBillingCycle {
  const CreditBillingCycle({
    required this.start,
    required this.endExclusive,
    required this.statementDate,
    this.dueDate,
    this.daysUntilDue,
  });

  /// 周期起始时刻（含，本地日历 00:00:00）。
  final DateTime start;

  /// 周期截止时刻（不含，本地日历 00:00:00）。
  final DateTime endExclusive;

  /// 本期出账日（如 2026-12-05）。
  final DateTime statementDate;

  /// 下一次还款日（未设还款日时为 null）。
  final DateTime? dueDate;

  /// 距下一次还款日天数（0 表示今天是还款日；未设还款日时为 null）。
  final int? daysUntilDue;

  /// UI 展示的周期结束自然日（含，等于 `endExclusive - 1 天`）。
  DateTime get displayEndDate => endExclusive.subtract(const Duration(days: 1));
}

/// 信用卡本期账单派生摘要（纯派生，无 DB Schema 变更）。
class CreditCardStatement {
  const CreditCardStatement({
    required this.accountId,
    required this.cycle,
    required this.rule,
    required this.openingBalance,
    required this.normalExpense,
    required this.cashOutExpense,
    required this.refund,
    required this.repayment,
    required this.unbilledExpense,
    required this.totalTransactionCount,
  });

  final int accountId;
  final CreditBillingCycle cycle;
  final CreditBillingDayRule rule;

  /// 周期起始时刻 [cycle.start] 之前的账户有符号余额（欠款为负，溢缴为正）。
  final double openingBalance;

  /// 本期普通消费（`type == 'expense'`）。
  final double normalExpense;

  /// 本期取现/转出（`type == 'transfer' && accountId == card && toAccountId != card`）。
  final double cashOutExpense;

  /// 本期退款（`type == 'income'`）。
  final double refund;

  /// 周期内还款（`type == 'transfer' && toAccountId == card && accountId != card`）。
  final double repayment;

  /// 出账日之后截至今日末的新增未出账消费（含取现/转出），作辅助参考。
  final double unbilledExpense;

  /// 该卡历史有效流水总数（不含同卡自转）。为 0 时 UI 应回退仅显示总欠款。
  final int totalTransactionCount;

  /// 带符号的上期结转：正值表示上期结转欠款，负值表示期初溢缴款。
  double get carryoverSigned => _cleanZero(-openingBalance);

  /// 上期结转欠款（非负）。
  double get carryoverDebt => carryoverSigned > 0 ? carryoverSigned : 0.0;

  /// 期初溢缴款（非负，正向抵减本期应还）。
  double get openingOverpayment => carryoverSigned < 0 ? -carryoverSigned : 0.0;

  /// 本期消费总额 = 普通消费 + 取现/转出。
  double get cycleExpense => _cleanZero(normalExpense + cashOutExpense);

  /// 本期应还 = max(0, 上期结转 + 本期消费 − 本期退款 − 周期内还款)。
  double get statementDue {
    final raw = carryoverSigned + cycleExpense - refund - repayment;
    if (raw <= 1e-9) return 0.0;
    return _cleanZero(raw);
  }

  /// 本期已还清（或无应还金额）。
  bool get isPaidOff => statementDue <= 0.005;

  /// 是否包含需要单独标注的取现/转出。
  bool get hasCashOut => cashOutExpense > 0.005;

  /// 是否存在历史交易记录。
  bool get hasHistory => totalTransactionCount > 0;

  static double _cleanZero(double value) => value.abs() < 1e-9 ? 0.0 : value;
}

/// 轻量流水投影，供批量聚合复用同一纯函数口径。
class CreditCardTxEntry {
  const CreditCardTxEntry({
    required this.type,
    required this.amount,
    required this.accountId,
    required this.toAccountId,
    required this.happenedAt,
  });

  final String type;
  final double amount;
  final int? accountId;
  final int? toAccountId;
  final DateTime happenedAt;
}

/// 将 `(year, month, day)` 对齐到合法的本地日期：
/// 支持 `month` 跨年溢出/下溢，且对 29/30/31 遇小月/闰年按当月最后一天夹紧。
DateTime clampCreditCalendarDay(int year, int month, int day) {
  final firstOfMonth = DateTime(year, month, 1);
  final daysInMonth = DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0).day;
  final clamped = day.clamp(1, daysInMonth);
  return DateTime(firstOfMonth.year, firstOfMonth.month, clamped);
}

/// 计算指定参考日期 [now] 对应的最近一期已出账单周期边界。
CreditBillingCycle resolveLatestCreditBillingCycle({
  required int billingDay,
  int? paymentDueDay,
  required CreditBillingDayRule rule,
  required DateTime now,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final thisMonthBilling = clampCreditCalendarDay(
    today.year,
    today.month,
    billingDay,
  );

  final DateTime statementDate;
  final DateTime prevBilling;
  if (!today.isBefore(thisMonthBilling)) {
    statementDate = thisMonthBilling;
    prevBilling = clampCreditCalendarDay(today.year, today.month - 1, billingDay);
  } else {
    statementDate =
        clampCreditCalendarDay(today.year, today.month - 1, billingDay);
    prevBilling = clampCreditCalendarDay(today.year, today.month - 2, billingDay);
  }

  final DateTime start;
  final DateTime endExclusive;
  switch (rule) {
    case CreditBillingDayRule.nextCycle:
      // 账单日当天计入下期：半开区间 [上个账单日 00:00, 本账单日 00:00)
      start = prevBilling;
      endExclusive = statementDate;
    case CreditBillingDayRule.currentCycle:
      // 账单日当天计入本期：等价自然日 (上个账单日, 本账单日]
      start = prevBilling.add(const Duration(days: 1));
      endExclusive = statementDate.add(const Duration(days: 1));
  }

  DateTime? dueDate;
  int? daysUntilDue;
  if (paymentDueDay != null) {
    final thisMonthDue =
        clampCreditCalendarDay(today.year, today.month, paymentDueDay);
    dueDate = !today.isAfter(thisMonthDue)
        ? thisMonthDue
        : clampCreditCalendarDay(today.year, today.month + 1, paymentDueDay);
    daysUntilDue = math.max(0, dueDate.difference(today).inDays);
  }

  return CreditBillingCycle(
    start: start,
    endExclusive: endExclusive,
    statementDate: statementDate,
    dueDate: dueDate,
    daysUntilDue: daysUntilDue,
  );
}

/// 纯函数：根据期初余额与流水列表计算单卡本期账单摘要。
///
/// 当账户无任何有效历史流水时返回 `null`（UI 回退展示总欠款）。
CreditCardStatement? computeCreditCardStatementFromRows({
  required int accountId,
  required double initialBalance,
  required int billingDay,
  int? paymentDueDay,
  required CreditBillingDayRule rule,
  required Iterable<CreditCardTxEntry> transactions,
  required DateTime now,
}) {
  final cycle = resolveLatestCreditBillingCycle(
    billingDay: billingDay,
    paymentDueDay: paymentDueDay,
    rule: rule,
    now: now,
  );
  final todayEndExclusive =
      DateTime(now.year, now.month, now.day).add(const Duration(days: 1));

  var totalCount = 0;
  var openingDelta = 0.0;
  var normalExpense = 0.0;
  var cashOutExpense = 0.0;
  var refund = 0.0;
  var repayment = 0.0;
  var unbilledExpense = 0.0;

  for (final tx in transactions) {
    final isFrom = tx.accountId == accountId;
    final isTo = tx.toAccountId == accountId;
    if (!isFrom && !isTo) continue;
    // 同卡自转净变动为 0，消费与还款两侧均忽略。
    if (tx.type == 'transfer' && isFrom && isTo) continue;

    totalCount++;
    final at = tx.happenedAt;

    if (at.isBefore(cycle.start)) {
      if (isFrom) {
        if (tx.type == 'income') {
          openingDelta += tx.amount;
        } else if (tx.type == 'expense' || tx.type == 'transfer') {
          openingDelta -= tx.amount;
        }
      }
      if (isTo && tx.type == 'transfer') {
        openingDelta += tx.amount;
      }
    } else if (at.isBefore(cycle.endExclusive)) {
      if (isFrom) {
        if (tx.type == 'expense') {
          normalExpense += tx.amount;
        } else if (tx.type == 'transfer') {
          cashOutExpense += tx.amount;
        } else if (tx.type == 'income') {
          refund += tx.amount;
        }
      } else if (isTo && tx.type == 'transfer') {
        repayment += tx.amount;
      }
    } else if (at.isBefore(todayEndExclusive)) {
      if (isFrom && (tx.type == 'expense' || tx.type == 'transfer')) {
        unbilledExpense += tx.amount;
      }
    }
  }

  if (totalCount == 0) return null;

  return CreditCardStatement(
    accountId: accountId,
    cycle: cycle,
    rule: rule,
    openingBalance: initialBalance + openingDelta,
    normalExpense: normalExpense,
    cashOutExpense: cashOutExpense,
    refund: refund,
    repayment: repayment,
    unbilledExpense: unbilledExpense,
    totalTransactionCount: totalCount,
  );
}
