import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import 'overview/bindings/budget_overview.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import '../../providers.dart';
import '../../providers/budget_providers.dart';
import '../../utils/currencies.dart';

class BudgetPage extends ConsumerStatefulWidget {
  const BudgetPage({super.key});
  @override
  ConsumerState<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends ConsumerState<BudgetPage> {
  int? _loadedLedgerId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        ledgerId = ref.watch(currentLedgerIdProvider),
        overview = ref.watch(budgetOverviewProvider),
        ledger = ref.watch(currentLedgerProvider).asData?.value;
    ref.listen<int>(currentLedgerIdProvider, (prev, next) {
      if (prev != next) {
        _loadedLedgerId = null;
      }
    });
    if (!overview.isLoading && overview.asData != null) {
      _loadedLedgerId = ledgerId;
    }
    final keepOverviewOnReload = _loadedLedgerId == ledgerId;
    final canEdit =
        ledger == null || !ledger.isShared || ledger.myRole == 'owner';
    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(
          title: l.budgetTitle,
          leading: const BackButton(),
          actions: [
            if (canEdit)
              BeeIconButton(
                  label: l.commonAdd,
                  icon: const BeeLineIcon('Plus'),
                  onPressed: () => openBudgetEditor(context, ref))
          ]),
      Expanded(
          child: overview.when(
              skipLoadingOnReload: keepOverviewOnReload,
              skipLoadingOnRefresh: keepOverviewOnReload,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => BeeEmptyState(
                  title: 'Error: $error',
                  icon: const BeeLineIcon('CircleAlert', size: 36),
                  action: BeeButton(
                      label: l.v4RecordingRetry,
                      onPressed: () => ref.invalidate(budgetOverviewProvider))),
              data: (data) {
                if (data == null || data.totalBudget == null) {
                  return BeeEmptyState(
                      title: l.budgetEmptyHint,
                      icon: const BeeLineIcon('Wallet', size: 48),
                      action: canEdit
                          ? BeeButton(
                              label: l.budgetAddTotal,
                              icon: const BeeLineIcon('Plus', size: 18),
                              onPressed: () => openBudgetEditor(context, ref))
                          : null);
                }
                return BeePageBody(eager: true, children: [
                  BudgetOverviewContent(
                      overview: data,
                      symbol: getCurrencySymbol(ledger?.currency ?? 'CNY'),
                      canEdit: canEdit)
                ]);
              }))
    ]));
  }
}
