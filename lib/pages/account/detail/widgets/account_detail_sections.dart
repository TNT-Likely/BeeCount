import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/db.dart' as db;
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../utils/account_type_utils.dart';
import '../../../../utils/credit_card_amounts.dart';
import '../../../../utils/currencies.dart';
import '../../../../utils/format_money.dart';
import '../../../../utils/category_utils.dart';
import '../bindings/account_detail.dart';
import '../../../../services/currency/rate_math.dart';

class AccountDetailSummary extends ConsumerWidget {
  const AccountDetailSummary(
      {super.key,
      required this.account,
      required this.stats,
      required this.onRetry,
      required this.onRepay,
      required this.onValue,
      this.ledgerCount = 0,
      this.onLedgers,
      this.onInfo,
      this.onEditCreditRule,
      this.initialExpandStatement = false,
      this.actions});
  final db.Account account;
  final AsyncValue<({double balance, double income, double expense})> stats;
  final VoidCallback onRetry, onRepay, onValue;
  final int ledgerCount;
  final VoidCallback? onLedgers, onInfo, onEditCreditRule;
  final bool initialExpandStatement;
  final Widget? actions;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context),
        hidden = ref.watch(hideAmountsProvider);
    final compact = ref.watch(compactAmountProvider);
    final base = ref.watch(baseCurrencyProvider);
    final rates = ref.watch(effectiveRatesProvider).valueOrNull;
    final credit = account.type == 'credit_card';
    final loan = account.type == 'loan';
    final symbol = getDistinctCurrencySymbol(account.currency);
    final metadata = [
      if (account.bankName?.isNotEmpty == true) account.bankName!,
      if (account.cardLastFour?.isNotEmpty == true)
        '**** ${account.cardLastFour}',
      if (account.note?.isNotEmpty == true) account.note!
    ];
    String number(double value) => hidden
        ? '••••'
        : compact
            ? formatDisplayAmount(value,
                currencyCode: account.currency,
                useCompactFormat: true,
                isChineseLocale:
                    Localizations.localeOf(context).languageCode == 'zh',
                signed: false)
            : formatMoneyCompact(value, trimZeros: false);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      stats.when(
          skipLoadingOnReload: true,
          data: (s) {
            final amounts =
                CreditCardAmounts(s.balance, limit: account.creditLimit);
            final conversionWidget =
                account.currency.toUpperCase() == base.toUpperCase()
                    ? null
                    : TextButton(
                        onPressed: () => showBeeSheet<void>(context,
                            title: l.v4AccountNetWorthLabel,
                            child: Text(l.netWorthTrendMultiCurrencyNote)),
                        child: Row(children: [
                          Expanded(
                              child: Text(l.v4DetailConvertedScope(base),
                                  style: const TextStyle(fontSize: 10))),
                          Text(
                              hidden
                                  ? '••••'
                                  : rates == null ||
                                          computeNativeAmount(
                                                  amount: s.balance,
                                                  accountCurrency:
                                                      account.currency,
                                                  ledgerBase: base,
                                                  rates: rates) ==
                                              null
                                      ? l.unconvertedBadge
                                      : '≈ ${getDistinctCurrencySymbol(base)}${number(computeNativeAmount(amount: s.balance, accountCurrency: account.currency, ledgerBase: base, rates: rates)!)}',
                              style: const TextStyle(fontSize: 11)),
                          const SizedBox(width: 4),
                          const BeeLineIcon('ChevronRight', size: 12)
                        ]));
            final properties = [
              BeeAccountProperty(
                  label: l.v4AccountNetWorthLabel,
                  value: account.excludeFromTotal
                      ? l.accountExcludedTag
                      : l.v4AccountIncluded,
                  icon: BeeLineIcon(
                      account.excludeFromTotal ? 'EyeOff' : 'Check',
                      size: 11),
                  onPressed: onInfo),
              BeeAccountProperty(
                  label: l.v4AccountLinkedBooks,
                  value: l.v4AccountLedgerCount(ledgerCount),
                  onPressed: onLedgers),
            ];
            if (credit) {
              return _CreditAccountDetailSummary(
                account: account,
                amounts: amounts,
                hidden: hidden,
                compact: compact,
                symbol: symbol,
                initialExpandStatement: initialExpandStatement,
                actions: actions,
                properties: properties,
                conversion: conversionWidget,
                onPrivacy: () =>
                    ref.read(hideAmountsProvider.notifier).state = !hidden,
                onEditCreditRule: onEditCreditRule,
              );
            }
            final value = loan && s.balance <= 0 ? s.balance.abs() : s.balance;
            final label = loan
                ? (s.balance > 0 ? l.loanOverpayment : l.valuationCurrentDebt)
                : (account.type == 'investment' ||
                        account.type == 'social_fund' ||
                        account.type == 'insurance' ||
                        account.type == 'real_estate' ||
                        account.type == 'vehicle')
                    ? l.valuationCurrentValue
                    : l.accountBalance;
            return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BeeAccountSummaryCard(
                      title: account.name,
                      caption:
                          '${getAccountTypeLabel(context, account.type)} · ${account.currency}',
                      icon: AccountTypeIcon(type: account.type, size: 32),
                      balanceLabel: label,
                      currency: account.currency,
                      prefix: hidden ? '' : symbol,
                      amount: number(value),
                      privacyLabel: hidden ? l.v4AmountsShow : l.v4AmountsHide,
                      onPrivacy: () => ref
                          .read(hideAmountsProvider.notifier)
                          .state = !hidden,
                      properties: properties,
                      conversion: conversionWidget),
                  if (actions != null) ...[
                    const SizedBox(height: 12),
                    actions!
                  ],
                  if (metadata.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    BeeSurface(
                        child: Text(metadata.join(' · '),
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: Theme.of(context).hintColor))),
                  ],
                ]);
          },
          loading: () => const BeeSurface(
              child: SizedBox(
                  height: 170,
                  child: Center(child: CircularProgressIndicator()))),
          error: (_, __) => BeeStatus(
              label: l.commonError,
              tone: BeeTone.error,
              action:
                  BeeButton(label: l.v4RecordingRetry, onPressed: onRetry))),
    ]);
  }
}

/// 贷款账户超额还本转正时的温和提示条（不阻塞操作）。
class LoanOverpaymentNoticeBanner extends StatelessWidget {
  const LoanOverpaymentNoticeBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final tint = isDark ? const Color(0xFF60A5FA) : const Color(0xFF1890FF);
    return Container(
      key: const ValueKey('loan-overpay-notice'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: isDark ? 0.16 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tint.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: BeeLineIcon('Info', size: 15, color: tint),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12,
                height: 1.45,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// v40 云同步升级检测到的原估值账户历史遗留流水一次性核对横幅（防多设备二次扣减）。
class LegacyValuationNoticeBanner extends StatelessWidget {
  const LegacyValuationNoticeBanner({
    super.key,
    required this.title,
    required this.body,
    required this.keepOldLabel,
    required this.recalcLabel,
    required this.onKeepOld,
    required this.onRecalc,
  });

  final String title;
  final String body;
  final String keepOldLabel;
  final String recalcLabel;
  final VoidCallback onKeepOld;
  final VoidCallback onRecalc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final warnColor = beeToneColor(context, BeeTone.warning);
    return Container(
      key: const ValueKey('legacy-valuation-notice-banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warnColor.withValues(alpha: isDark ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: warnColor.withValues(alpha: 0.35)),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final stackActions = bounds.maxWidth < 310 ||
              MediaQuery.textScalerOf(context).scale(12) > 14;
          final keepBtn = BeeButton(
            key: const ValueKey('legacy-notice-keep-old'),
            compact: true,
            label: keepOldLabel,
            onPressed: onKeepOld,
          );
          final recalcBtn = BeeButton(
            key: const ValueKey('legacy-notice-recalc'),
            compact: true,
            kind: BeeButtonKind.secondary,
            label: recalcLabel,
            onPressed: onRecalc,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: BeeLineIcon('TriangleAlert',
                        size: 16, color: warnColor),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        color: warnColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                body,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.45,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(height: 10),
              if (stackActions) ...[
                keepBtn,
                const SizedBox(height: 6),
                recalcBtn,
              ] else
                Row(
                  children: [
                    Expanded(child: keepBtn),
                    const SizedBox(width: 8),
                    Expanded(child: recalcBtn),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _CreditAccountDetailSummary extends ConsumerStatefulWidget {
  const _CreditAccountDetailSummary({
    required this.account,
    required this.amounts,
    required this.hidden,
    required this.compact,
    required this.symbol,
    required this.initialExpandStatement,
    required this.properties,
    required this.onPrivacy,
    this.actions,
    this.conversion,
    this.onEditCreditRule,
  });

  final db.Account account;
  final CreditCardAmounts amounts;
  final bool hidden;
  final bool compact;
  final String symbol;
  final bool initialExpandStatement;
  final List<BeeAccountProperty> properties;
  final VoidCallback onPrivacy;
  final Widget? actions;
  final Widget? conversion;
  final VoidCallback? onEditCreditRule;

  @override
  ConsumerState<_CreditAccountDetailSummary> createState() =>
      _CreditAccountDetailSummaryState();
}

class _CreditAccountDetailSummaryState
    extends ConsumerState<_CreditAccountDetailSummary> {
  late bool _breakdownExpanded = widget.initialExpandStatement;
  bool _secondaryExpanded = false;

  @override
  void didUpdateWidget(covariant _CreditAccountDetailSummary oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account.id != widget.account.id) {
      _breakdownExpanded = widget.initialExpandStatement;
      _secondaryExpanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final account = widget.account;
    final amounts = widget.amounts;
    final scheme = Theme.of(context).colorScheme;
    final statementAsync = account.billingDay != null
        ? ref.watch(creditCardStatementProvider(account.id))
        : null;

    String number(double value) => widget.hidden
        ? '••••'
        : widget.compact
            ? formatDisplayAmount(
                value,
                currencyCode: account.currency,
                useCompactFormat: true,
                isChineseLocale:
                    Localizations.localeOf(context).languageCode == 'zh',
                signed: false,
              )
            : formatMoneyCompact(value, trimZeros: false);

    String money(double value) =>
        widget.hidden ? '••••' : '${widget.symbol}${number(value)}';

    String md(DateTime d) =>
        '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

    // 银行与尾号并入卡片副标题，消除独立元信息卡片
    final subtitleParts = [
      if (account.bankName?.isNotEmpty == true) account.bankName!,
      if (account.cardLastFour?.isNotEmpty == true) '•• ${account.cardLastFour}',
    ];
    final subtitle = subtitleParts.isNotEmpty
        ? '${subtitleParts.join(' · ')} · ${account.currency}'
        : '${getAccountTypeLabel(context, account.type)} · ${account.currency}';

    final debt = amounts.debt;
    final available = amounts.estimatedAvailable;
    final fallbackAmount = amounts.overpayment > 0 ? amounts.overpayment : debt;
    final fallbackLabel = amounts.overpayment > 0
        ? l.creditCardOverpayment
        : l.creditCardOwed;
    final usage = available != null &&
            account.creditLimit != null &&
            account.creditLimit! > 0
        ? (debt / account.creditLimit!).clamp(0.0, 1.0)
        : null;
    final usageColor = usage == null
        ? null
        : usage < .5
            ? const Color(0xff25856d)
            : usage < .8
                ? const Color(0xffaa8b29)
                : scheme.error;

    final stmt = statementAsync?.valueOrNull;
    final isStatementLoading = statementAsync != null &&
        statementAsync.isLoading &&
        !statementAsync.hasValue;
    final isStatementError = statementAsync != null &&
        statementAsync.hasError &&
        !statementAsync.hasValue;
    final hasStatement = stmt != null && stmt.hasHistory;

    Widget buildHeroCard() {
      if (isStatementLoading) {
        return BeeCreditStatementHeroCard(
          key: ValueKey('credit-statement-hero-${account.id}'),
          title: account.name,
          subtitle: subtitle,
          icon: AccountTypeIcon(type: account.type, size: 32),
          heroLabel: l.creditStatementDueTitle,
          amount: '',
          loading: true,
        );
      }

      if (isStatementError) {
        return BeeCreditStatementHeroCard(
          key: ValueKey('credit-statement-hero-${account.id}'),
          title: account.name,
          subtitle: subtitle,
          icon: AccountTypeIcon(type: account.type, size: 32),
          heroLabel: fallbackLabel,
          amount: number(fallbackAmount),
          prefix: widget.hidden ? '' : widget.symbol,
          hidden: widget.hidden,
          onPrivacy: widget.onPrivacy,
          privacyLabel: widget.hidden ? l.v4AmountsShow : l.v4AmountsHide,
          errorLabel: l.creditDetailStatementFallbackError,
          retryLabel: l.v4RecordingRetry,
          onRetry: () =>
              ref.invalidate(creditCardStatementProvider(account.id)),
        );
      }

      if (hasStatement) {
        final dueDays = stmt.cycle.daysUntilDue;
        final (badgeLabel, badgeTone) = stmt.isPaidOff
            ? (l.creditStatementPaidOff, BeeTone.success)
            : dueDays == null
                ? (null, BeeTone.neutral)
                : dueDays == 0
                    ? (l.creditStatementDueTodayShort, BeeTone.error)
                    : (
                        l.creditStatementDaysLeft(dueDays),
                        dueDays <= 3
                            ? BeeTone.error
                            : dueDays <= 7
                                ? BeeTone.warning
                                : BeeTone.neutral,
                      );

        final range = '${md(stmt.cycle.start)} – ${md(stmt.cycle.displayEndDate)}';
        final billingDay = account.billingDay!;
        final dueDay = account.paymentDueDay;
        final datesLabel = dueDay != null
            ? l.creditDetailDatesCompact(billingDay, dueDay)
            : l.creditDetailBillingDayCompact(billingDay);

        final carryoverRow = stmt.openingOverpayment > 0.005
            ? BeeStatementBreakdownRow(
                label: l.creditStatementOpeningOverpayment,
                value: '−${money(stmt.openingOverpayment)}',
                valueTone: BeeTone.success,
              )
            : BeeStatementBreakdownRow(
                label: l.creditStatementCarryover,
                value: money(stmt.carryoverDebt),
              );

        final expenseRow = BeeStatementBreakdownRow(
          label: l.creditStatementCycleExpense,
          value: '+${money(stmt.cycleExpense)}',
          subLabel: stmt.hasCashOut ? l.creditStatementCashOutSublabel : null,
          subBadge: stmt.hasCashOut ? l.creditStatementCashOutBadge : null,
          subValue: stmt.hasCashOut ? money(stmt.cashOutExpense) : null,
        );

        final refundRow = BeeStatementBreakdownRow(
          label: l.creditStatementCycleRefund,
          value: '−${money(stmt.refund)}',
          valueTone: BeeTone.success,
        );

        final repaymentRow = BeeStatementBreakdownRow(
          label: l.creditStatementCycleRepayment,
          value: '−${money(stmt.repayment)}',
          valueTone: BeeTone.success,
        );

        final reconcileRows = [
          stmt.unbilledExpense > 0.005
              ? BeeCreditDetailRow(
                  label: l.creditDetailUnbilledNextCycle,
                  value: money(stmt.unbilledExpense),
                )
              : BeeCreditDetailRow(
                  label: l.creditDetailUnbilledLabel,
                  value: l.creditDetailUnbilledNone,
                ),
          BeeCreditDetailRow(
            label: amounts.overpayment > 0
                ? l.creditDetailOverpaymentNetWorth
                : l.creditDetailTotalDebtNetWorth,
            value: money(fallbackAmount),
          ),
        ];

        return BeeCreditStatementHeroCard(
          key: ValueKey('credit-statement-card-${account.id}'),
          title: account.name,
          subtitle: subtitle,
          icon: AccountTypeIcon(type: account.type, size: 32),
          heroLabel: l.creditStatementDueTitle,
          amount: number(stmt.statementDue),
          prefix: widget.hidden ? '' : widget.symbol,
          hidden: widget.hidden,
          onPrivacy: widget.onPrivacy,
          privacyLabel: widget.hidden ? l.v4AmountsShow : l.v4AmountsHide,
          badgeLabel: badgeLabel,
          badgeTone: badgeTone,
          cycleLabel: range,
          datesLabel: datesLabel,
          ruleTagLabel: stmt.rule == CreditBillingDayRule.currentCycle
              ? l.creditDetailRuleCurrentPill
              : null,
          ruleActionLabel:
              widget.onEditCreditRule == null ? null : l.creditStatementRuleButton,
          onRuleTap: widget.onEditCreditRule,
          showBreakdownToggle: true,
          expanded: _breakdownExpanded,
          onToggleExpanded: () =>
              setState(() => _breakdownExpanded = !_breakdownExpanded),
          expandLabel: l.creditStatementExpandBreakdown,
          collapseLabel: l.creditStatementCollapseBreakdown,
          breakdownRows: [
            carryoverRow,
            expenseRow,
            refundRow,
            repaymentRow,
          ],
          totalLabel: l.creditStatementTotalDue,
          totalValue: money(stmt.statementDue),
          reconcileRows: reconcileRows,
          ruleSummaryLabel: l.creditStatementRuleSummaryPrefix,
          ruleSummaryValue: stmt.rule == CreditBillingDayRule.nextCycle
              ? l.creditBillingDayRuleNextCycleShort
              : l.creditBillingDayRuleCurrentCycleShort,
          ruleModifyLabel:
              widget.onEditCreditRule == null ? null : l.creditStatementRuleModify,
          fallbackPromptTitle: account.paymentDueDay == null &&
                  widget.onEditCreditRule != null
              ? l.creditDetailPaymentDueMissingTitle
              : null,
          fallbackPromptLabel: account.paymentDueDay == null &&
                  widget.onEditCreditRule != null
              ? l.creditDetailPaymentDueMissingBody
              : null,
          fallbackActionLabel: l.creditDetailSetBillingDayAction,
          onFallbackAction: widget.onEditCreditRule,
          disclaimer: l.creditDetailStatementFootnote,
        );
      }

      // 回退态（未设置账单日或暂无历史流水）：无缝回退展示当前欠款唯一 Hero
      final fallbackDatesLabel = account.billingDay != null
          ? (account.paymentDueDay != null
              ? l.creditDetailDatesCompact(
                  account.billingDay!,
                  account.paymentDueDay!,
                )
              : l.creditDetailBillingDayCompact(account.billingDay!))
          : null;
      final missingBillingDay = account.billingDay == null;
      final missingPaymentDueDay =
          !missingBillingDay && account.paymentDueDay == null;
      return BeeCreditStatementHeroCard(
        key: ValueKey('credit-statement-hero-${account.id}'),
        title: account.name,
        subtitle: subtitle,
        icon: AccountTypeIcon(type: account.type, size: 32),
        heroLabel: fallbackLabel,
        amount: number(fallbackAmount),
        prefix: widget.hidden ? '' : widget.symbol,
        hidden: widget.hidden,
        onPrivacy: widget.onPrivacy,
        privacyLabel: widget.hidden ? l.v4AmountsShow : l.v4AmountsHide,
        datesLabel: fallbackDatesLabel,
        fallbackPromptTitle: widget.onEditCreditRule == null
            ? null
            : missingBillingDay
                ? l.creditDetailBillingDayMissingTitle
                : missingPaymentDueDay
                    ? l.creditDetailPaymentDueMissingTitle
                    : null,
        fallbackPromptLabel: widget.onEditCreditRule == null
            ? null
            : missingBillingDay
                ? l.creditDetailBillingDayMissingBody
                : missingPaymentDueDay
                    ? l.creditDetailPaymentDueMissingBody
                    : null,
        fallbackActionLabel: l.creditDetailSetBillingDayAction,
        onFallbackAction: widget.onEditCreditRule,
      );
    }

    final due = daysUntilAccountPayment(account.paymentDueDay, DateTime.now());
    final detailRows = <BeeCreditDetailRow>[
      BeeCreditDetailRow(
        label: amounts.overpayment > 0
            ? l.creditCardOverpayment
            : l.creditDetailTotalDebtLabel,
        value: money(fallbackAmount),
      ),
      if (!hasStatement && account.paymentDueDay != null && due != null)
        BeeCreditDetailRow(
          label: l.creditDetailPaymentDueLabel,
          value: l.creditDetailPaymentDayCountdown(
            account.paymentDueDay!,
            due == 0
                ? l.creditStatementDueTodayShort
                : l.creditStatementDaysLeft(due),
          ),
        ),
      if (account.note?.isNotEmpty == true)
        BeeCreditDetailRow(
          label: l.creditDetailCardNoteLabel,
          value: account.note!,
        ),
    ];

    final usagePercentLabel = usage == null
        ? null
        : l.creditDetailUsedPercent(
            widget.hidden ? '••%' : '${(usage * 100).toStringAsFixed(1)}%',
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        buildHeroCard(),
        if (widget.actions != null) ...[
          const SizedBox(height: 12),
          widget.actions!,
        ],
        const SizedBox(height: 12),
        BeeCreditSecondaryCard(
          key: ValueKey('credit-secondary-card-${account.id}'),
          title: account.creditLimit != null
              ? l.creditDetailLimitAndAccount
              : l.creditDetailAccountInfo,
          expanded: _secondaryExpanded,
          onToggleExpanded: () =>
              setState(() => _secondaryExpanded = !_secondaryExpanded),
          usagePercentLabel: usagePercentLabel,
          usage: usage,
          usageColor: usageColor,
          hidden: widget.hidden,
          creditLimitLabel:
              account.creditLimit != null ? l.creditLimit : null,
          creditLimitValue: account.creditLimit != null
              ? money(account.creditLimit!)
              : null,
          availableLabel: available != null ? l.creditAvailable : null,
          availableValue: available != null ? money(available) : null,
          detailRows: detailRows,
          conversion: widget.conversion,
          properties: widget.properties,
          footnote: account.creditLimit != null || hasStatement
              ? l.creditDetailEstimateFootnote
              : null,
        ),
      ],
    );
  }
}

class AccountDetailDistribution extends ConsumerStatefulWidget {
  const AccountDetailDistribution(
      {super.key,
      required this.accountId,
      required this.credit,
      required this.value,
      required this.onChanged,
      this.startDate,
      this.endExclusive});
  final int accountId;
  final bool credit;
  final String value;
  final ValueChanged<String> onChanged;
  final DateTime? startDate, endExclusive;
  @override
  ConsumerState<AccountDetailDistribution> createState() =>
      _AccountDistributionState();
}

class _AccountDistributionState
    extends ConsumerState<AccountDetailDistribution> {
  int _selected = -1;
  String _signature = '';
  static const colors = [
    Color(0xff5b8ff9),
    Color(0xff5ad8a6),
    Color(0xfff6bd16),
    Color(0xffe86452),
    Color(0xff6dc8ec),
    Color(0xff945fb9),
    Color(0xffff9845),
    Color(0xff1e9493),
    Color(0xffff99c3)
  ];
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hidden = ref.watch(hideAmountsProvider);
    final kind = widget.credit ? 'expense' : widget.value;
    final params = (accountId: widget.accountId, type: kind);
    final periodParams = (
      accountId: widget.accountId,
      type: kind,
      start: widget.startDate,
      end: widget.endExclusive,
    );
    final allTime = widget.startDate == null && widget.endExclusive == null;
    final data = allTime
        ? ref.watch(accountCategoryStatsProvider(params))
        : ref.watch(accountPeriodCategoryStatsProvider(periodParams));
    return BeeSurface(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.credit)
        Text(l.accountCategoryExpense,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))
      else
        BeeSegmented<String>(
            value: widget.value,
            items: [
              BeeSegment('expense', l.accountCategoryExpense),
              BeeSegment('income', l.accountCategoryIncome)
            ],
            onChanged: widget.onChanged),
      const SizedBox(height: 12),
      data.when(
          skipLoadingOnReload: true,
          data: (rows) {
            final positive = rows
                .where((r) => r.total > 0 && r.total.isFinite)
                .toList()
              ..sort((a, b) => b.total.compareTo(a.total));
            if (positive.isEmpty) return BeeEmptyState(title: l.commonEmpty);
            final total = positive.fold(0.0, (sum, r) => sum + r.total);
            final parts = positive
                .take(8)
                .map((r) => (
                      label: CategoryUtils.getDisplayName(r.name, context,
                          kind: kind),
                      value: r.total
                    ))
                .toList();
            final other = positive.skip(8).fold(0.0, (sum, r) => sum + r.total);
            if (other > 0) parts.add((label: l.commonOther, value: other));
            final signature =
                '$kind:${parts.map((p) => '${p.label}:${p.value}').join('|')}';
            if (signature != _signature) {
              _signature = signature;
              _selected = -1;
            }
            final chosen = _selected >= 0 && _selected < parts.length
                ? parts[_selected]
                : null;
            String number(double value) =>
                hidden ? '••••' : formatMoneyCompact(value, trimZeros: false);
            return BeeDonutChart(
                items: [
                  for (var i = 0; i < parts.length; i++)
                    BeeChartSlice(
                        label: parts[i].label,
                        value: parts[i].value,
                        color: colors[i % colors.length],
                        valueLabel:
                            '${number(parts[i].value)} · ${(parts[i].value / total * 100).toStringAsFixed(1)}%')
                ],
                centerLabel:
                    '${chosen?.label ?? l.analyticsTotalAmount}\n${number(chosen?.value ?? total)}',
                selected: _selected,
                onSelected: (i) => setState(() => _selected = i));
          },
          loading: () => const SizedBox(
              height: 180, child: Center(child: CircularProgressIndicator())),
          error: (_, __) => BeeStatus(
              label: l.commonError,
              tone: BeeTone.error,
              action: BeeButton(
                  label: l.v4RecordingRetry,
                  onPressed: () {
                    if (allTime) {
                      ref.invalidate(accountCategoryStatsProvider(params));
                    } else {
                      ref.invalidate(accountPeriodCategoryStatsProvider(periodParams));
                    }
                  }))),
    ]));
  }
}
