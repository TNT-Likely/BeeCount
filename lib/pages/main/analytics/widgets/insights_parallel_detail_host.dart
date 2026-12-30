import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../shared/navigation/parallel_workspace.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';
import '../../../transaction/category_detail_page.dart';

/// Right-pane root host for Tab 1 (Insights) in Parallel Pages ("平行视界")
/// mode. Reactively displays the active category's [CategoryDetailPage] or a
/// HeaderSkin-synchronized empty state when no category is available.
class InsightsParallelDetailHost extends ConsumerWidget {
  const InsightsParallelDetailHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(parallelInsightsSelectionProvider);
    final ledgerId = ref.watch(currentLedgerIdProvider);
    if (selection != null && selection.ledgerId == ledgerId) {
      return CategoryDetailPage(
        key: ValueKey(
          'parallel-cat-${selection.ledgerId}-${selection.categoryId}'
          '-${selection.directOnly}-${selection.startDate}-${selection.endDate}',
        ),
        categoryId: selection.categoryId,
        categoryName: selection.categoryName,
        directOnly: selection.directOnly,
        startDate: selection.startDate,
        endDate: selection.endDate,
        periodLabel: selection.periodLabel,
        showBackButton: false,
      );
    }

    final l = AppLocalizations.of(context);
    return V4PageScaffold(
      backgroundColor: BeeCardTheme.of(context).canvas,
      body: Column(
        children: [
          BeePageHeader(title: l.categoryDetailTooltip),
          Expanded(
            child: Center(
              child: BeeEmptyState(
                title: l.analyticsCategoryRanking,
                message: l.v4InsightsNoData,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
