import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/repositories/budget_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../budget_edit_page.dart';
import '../../../../providers.dart';
import '../../../../providers/budget_providers.dart';
import '../../../../providers/budget_reserve_provider.dart';
import '../../../../services/data/recurring_transaction_service.dart';
import '../../../../utils/category_utils.dart';
import '../../../../utils/month_range.dart';
import '../../../category/editor/bindings/category_line_icon_names.dart';
import '../../../shared/resources/bindings/recording_category_icon.dart';

bool canEditLedgerBudget(WidgetRef ref) {
  final ledger = ref.read(currentLedgerProvider).asData?.value;
  return ledger == null || !ledger.isShared || ledger.myRole == 'owner';
}

BeeBudgetTone budgetTone(BudgetUsage usage) => switch (usage.status) {
      'warning' => BeeBudgetTone.warning,
      'danger' => BeeBudgetTone.danger,
      'exceeded' => BeeBudgetTone.exceeded,
      _ => BeeBudgetTone.normal,
    };
Future<void> openBudgetEditor(BuildContext context, WidgetRef ref,
    {int? budgetId, bool category = false, bool total = false}) async {
  if (!canEditLedgerBudget(ref)) return;
  if (budgetId == null && !total) {
    await Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => BudgetEditPage(isCategory: category)));
    return;
  }
  try {
    final budget = total
        ? await ref.read(totalBudgetProvider.future)
        : (await ref.read(allBudgetsProvider.future))
            .where((b) => b.id == budgetId)
            .firstOrNull;
    if (budget != null && context.mounted && canEditLedgerBudget(ref)) {
      await Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => BudgetEditPage(budget: budget)));
    }
  } catch (error) {
    if (context.mounted) {
      showBeeToast(context, error.toString(), tone: BeeTone.error);
    }
  }
}

class BudgetOverviewContent extends ConsumerWidget {
  const BudgetOverviewContent(
      {super.key,
      required this.overview,
      required this.symbol,
      required this.canEdit,
      this.showHomeSetting = true});
  final BudgetOverview overview;
  final String symbol;
  final bool canEdit, showHomeSetting;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context), total = overview.totalBudget!;
    final used = '$symbol${total.used.toStringAsFixed(2)}',
        remaining = '$symbol${total.remaining.toStringAsFixed(2)}';
    final ledger =
        showHomeSetting ? ref.watch(currentLedgerProvider).asData?.value : null;
    final setting =
        budgetReserveEnabledProvider(ledger?.syncId ?? 'local.${ledger?.id}');
    final enabled = ledger != null && ref.watch(setting);
    final details = enabled ? ref.watch(budgetReserveDetailsProvider) : null;
    final reserve = details?.total;
    final disposable = reserve == null ? null : total.remaining - reserve;
    final now = DateTime.now();
    final days = enabled
        ? RecurringTransactionService.calendarDaysBetween(
            periodContaining(now, ledger.monthStartDay).end, now)
        : overview.daysRemaining;
    final daily = !enabled
        ? overview.dailyAvailable
        : disposable == null
            ? null
            : disposable > 0 && days > 0
                ? disposable / days
                : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BeeBudgetOverview(
          title: l.budgetMonthlyBudget,
          totalLabel: l.budgetTypeTotalLabel,
          amount: '$symbol${total.budget.toStringAsFixed(2)}',
          usedLabel: l.budgetUsed,
          used: used,
          remainingLabel: l.budgetRemaining,
          remaining: remaining,
          daysLabel:
              enabled ? l.budgetReserveDays(days) : l.budgetDaysRemaining(days),
          dailyLabel: l.budgetDailyAvailable(daily == null
              ? '—'
              : '$symbol${daily.toStringAsFixed(enabled ? 2 : 0)}'),
          footer: !enabled
              ? null
              : reserve == null || disposable == null
                  ? Text(l.budgetReserveUnavailable,
                      style: Theme.of(context).textTheme.bodySmall)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          _reserveValue(context, l.budgetReserved, reserve,
                              onTap: () => _openReserveDetails(
                                  context,
                                  ledger.id,
                                  periodContaining(now, ledger.monthStartDay))),
                          const SizedBox(width: 12),
                          _reserveValue(context, l.budgetDisposable, disposable,
                              end: true),
                        ]),
          progress: total.rate,
          progressLabel: '${(total.rate * 100).toStringAsFixed(0)}%',
          tone: budgetTone(total),
          negativeRemaining: total.remaining < 0,
          editLabel: l.commonEdit,
          onEdit: canEdit
              ? () => openBudgetEditor(context, ref, total: true)
              : null),
      if (ledger != null) ...[
        const SizedBox(height: 12),
        BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: BeeToggleRow(
                title: l.budgetReserveToggle,
                value: enabled,
                onChanged: (value) => ref.read(setting.notifier).toggle(value)))
      ],
      if (overview.categoryBudgets.isNotEmpty) ...[
        const SizedBox(height: 12),
        BeeSurface(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
              ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(children: [
                    Expanded(
                        child: Text(l.budgetCategoryBudgets,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w600))),
                    if (canEdit)
                      TextButton(
                          style: TextButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                          onPressed: () =>
                              openBudgetEditor(context, ref, category: true),
                          child: Text(l.commonAdd))
                  ])),
              for (final item in overview.categoryBudgets)
                BeeBudgetCategoryRow(
                    name: CategoryUtils.getDisplayName(
                        item.categoryName, context),
                    amounts:
                        '$symbol${item.usage.used.toStringAsFixed(0)} / $symbol${item.usage.budget.toStringAsFixed(0)}',
                    percent: '${(item.usage.rate * 100).toStringAsFixed(0)}%',
                    progress: item.usage.rate,
                    tone: budgetTone(item.usage),
                    icon: item.category == null
                        ? BeeLineIcon(
                            categoryLineIconNames[item.categoryIcon] ??
                                'Shapes',
                            size: 20)
                        : RecordingCategoryIcon(
                            category: item.category!, size: 20),
                    onTap: canEdit
                        ? () => openBudgetEditor(context, ref,
                            budgetId: item.budgetId)
                        : null)
            ]))
      ],
      if (showHomeSetting) ...[
        const SizedBox(height: 12),
        BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            child: BeeToggleRow(
                title: l.budgetShowOnHome,
                leading: const BeeLineIcon('Eye', size: 20),
                value: ref.watch(homeBudgetCardEnabledProvider),
                onChanged: (value) => ref
                    .read(homeBudgetCardEnabledProvider.notifier)
                    .toggle(value)))
      ]
    ]);
  }

  Widget _reserveValue(BuildContext context, String label, double value,
      {bool end = false, VoidCallback? onTap}) {
    final theme = Theme.of(context);
    final content = Column(
        crossAxisAlignment:
            end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Wrap(
              spacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(label,
                    style: theme.textTheme.bodySmall,
                    textAlign: end ? TextAlign.end : TextAlign.start),
                if (onTap != null)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(AppLocalizations.of(context).budgetReserveDetails,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600)),
                    Icon(Icons.chevron_right,
                        size: 15, color: theme.colorScheme.primary),
                  ]),
              ]),
          const SizedBox(height: 4),
          FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$symbol${value.toStringAsFixed(2)}',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: value < 0 ? theme.colorScheme.error : null))),
        ]);
    return Expanded(
        child: onTap == null
            ? content
            : Semantics(
                button: true,
                child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(8),
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: content))));
  }

  void _openReserveDetails(
      BuildContext context, int ledgerId, DateRange period) {
    final l = AppLocalizations.of(context);
    showBeeSheet<void>(context,
        title: l.budgetReserveTitle,
        child: _ReserveDetails(
            ledgerId: ledgerId, period: period, symbol: symbol));
  }
}

class _ReserveDetails extends ConsumerWidget {
  const _ReserveDetails(
      {required this.ledgerId, required this.period, required this.symbol});
  final int ledgerId;
  final DateRange period;
  final String symbol;

  String _date(DateTime value) =>
      value.toIso8601String().substring(0, 10).replaceAll('-', '/');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final ledger = ref.watch(currentLedgerProvider).valueOrNull;
    final details = ref.watch(budgetReserveDetailsProvider);
    if (ledger == null ||
        ledger.id != ledgerId ||
        details == null ||
        period != periodContaining(DateTime.now(), ledger.monthStartDay)) {
      return Text(l.budgetReserveUnavailable);
    }
    final items = details.items;
    final end = DateTime(period.end.year, period.end.month, period.end.day - 1);
    final minor = Theme.of(context).textTheme.bodySmall;
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
              '${_date(period.start)} – ${_date(end)} · ${l.budgetReservePending}',
              style: minor),
          const SizedBox(height: 8),
          Flexible(
              child: items == null || items.isEmpty
                  ? SingleChildScrollView(
                      child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(items == null
                              ? l.budgetReserveNoItems
                              : l.budgetReserveEmpty)))
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(children: [
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        item.name.isEmpty
                                            ? l.recurringTransactionTitle
                                            : item.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    Text(_date(item.dueDate), style: minor),
                                  ])),
                              const SizedBox(width: 12),
                              Flexible(
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                          '$symbol${item.amount.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)))),
                            ]));
                      })),
          const Divider(height: 20),
          Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Text(items == null
                    ? l.budgetReserveTotal
                    : l.budgetReserveCount(items.length)),
                Text('$symbol${details.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ]),
        ]);
  }
}
