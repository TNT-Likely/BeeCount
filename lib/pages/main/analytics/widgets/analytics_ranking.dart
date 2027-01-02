import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/db.dart' show Category;
import '../../../../l10n/app_localizations.dart';
import '../../../shared/navigation/parallel_workspace.dart';
import '../../../transaction/category_detail_page.dart';
import '../../../../providers.dart';
import '../../../../utils/category_utils.dart';
import '../../../../utils/format_money.dart';
import '../bindings/analytics_data.dart';
import '../../../shared/resources/bindings/recording_category_icon.dart';

class AnalyticsRanking extends ConsumerStatefulWidget {
  const AnalyticsRanking(
      {super.key,
      required this.data,
      required this.scope,
      required this.month,
      this.type = 'expense'});
  final AnalyticsResult data;
  final String scope;
  final String type;
  final DateTime month;
  @override
  ConsumerState<AnalyticsRanking> createState() => _AnalyticsRankingState();
}

class _AnalyticsRankingState extends ConsumerState<AnalyticsRanking> {
  final expanded = <String>{};
  bool showAll = false;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        hide = ref.watch(hideAmountsProvider),
        isParallelPrimary = ParallelWorkspaceScope.isPrimaryPaneOf(context);
    String amount(double n) =>
        hide ? '****' : formatMoneyCompact(n, signed: false);
    BeeRankItem item(String id, String name, Category? category, double total,
            [List<BeeRankItem> children = const []]) =>
        BeeRankItem(
            id: id,
            label: CategoryUtils.getDisplayName(name, context),
            amount: amount(total),
            fraction: widget.data.total == 0 ? 0 : total / widget.data.total,
            description: hide
                ? '****'
                : '${(widget.data.total == 0 ? 0 : total / widget.data.total * 100).toStringAsFixed(1)}%',
            icon: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    color: BeeCardTheme.of(context).soft,
                    borderRadius: BorderRadius.circular(11)),
                child: Center(
                    child: category == null
                        ? BeeLineIcon('Shapes',
                            size: 18,
                            color: Theme.of(context).colorScheme.onSurface)
                        : RecordingCategoryIcon(
                            category: category,
                            color: Theme.of(context).colorScheme.onSurface))),
            children: children);
    final list = widget.data.categories.map((e) {
      final children = [
        for (final child in e.subCategories)
          if (child.total > 0)
            item('${child.id}', child.name, child.category, child.total),
      ];
      if (e.id != null && e.directTotal > 0 && children.isNotEmpty) {
        children.add(item('direct:${e.id}', l.analyticsCategoryUnspecified,
            e.category, e.directTotal));
      }
      return item('${e.id}', e.name, e.category, e.total, children);
    }).toList();
    void detail(String id) {
      const directPrefix = 'direct:';
      final directOnly = id.startsWith(directPrefix);
      final categoryId =
          int.tryParse(directOnly ? id.substring(directPrefix.length) : id);
      if (categoryId == null) return;
      final names = <int?, String>{
        for (final e in widget.data.categories) e.id: e.name,
        for (final e in widget.data.categories)
          for (final s in e.subCategories) s.id: s.name
      };
      final name = names[categoryId];
      if (name == null) return;
      final startDate = widget.scope == 'all' ? null : widget.data.start;
      final endDate = widget.scope == 'all' ? null : widget.data.end;
      final periodLabel = widget.scope == 'all'
          ? null
          : widget.scope == 'year'
              ? '${widget.month.year}'
              : widget.scope == 'custom'
                  ? formatCustomRangeLabel(
                      widget.data.start,
                      widget.data.end.subtract(const Duration(days: 1)))
                  : '${widget.month.year}.${widget.month.month.toString().padLeft(2, '0')}';
      if (isParallelPrimary) {
        ref.read(parallelInsightsSelectionProvider.notifier).state =
            ParallelInsightsSelection(
          categoryId: categoryId,
          categoryName: name,
          ledgerId: ref.read(currentLedgerIdProvider),
          scope: widget.scope,
          type: widget.type,
          directOnly: directOnly,
          startDate: startDate,
          endDate: endDate,
          periodLabel: periodLabel,
          selectionKey: id,
          userSelected: true,
        );
        ParallelWorkspaceScope.resetDetailToRoot(context, tabIndex: 1);
        return;
      }
      Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => CategoryDetailPage(
                  categoryId: categoryId,
                  categoryName: name,
                  directOnly: directOnly,
                  startDate: startDate,
                  endDate: endDate,
                  periodLabel: periodLabel)));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      BeeAnalyticsRankingList(
          items: showAll ? list : list.take(4).toList(),
          expanded: expanded,
          onExpand: (id) => setState(() {
                expanded.contains(id) ? expanded.remove(id) : expanded.add(id);
              }),
          onDetail: detail),
      if (list.length > 4)
        TextButton(
            onPressed: () => setState(() => showAll = !showAll),
            child: Text(
                showAll
                    ? l.v4InsightsCollapseCategories
                    : l.v4InsightsAllCategories(list.length),
                style: TextStyle(
                    fontSize: 11, color: Theme.of(context).hintColor)))
    ]);
  }
}

class AnalyticsPie extends ConsumerStatefulWidget {
  const AnalyticsPie({super.key, required this.data});
  final AnalyticsResult data;
  @override
  ConsumerState<AnalyticsPie> createState() => _AnalyticsPieState();
}

class _AnalyticsPieState extends ConsumerState<AnalyticsPie> {
  int selected = 0;
  @override
  void didUpdateWidget(AnalyticsPie old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) selected = 0;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        hide = ref.watch(hideAmountsProvider);
    final sorted = List<AnalyticsCategory>.of(widget.data.categories)
      ..sort((a, b) => b.total.compareTo(a.total));
    final positive = sorted.where((c) => c.total > 0).toList();
    if (positive.isEmpty || widget.data.total <= 0) {
      return const SizedBox.shrink();
    }
    final entries = <({String name, double total})>[
      for (final category in positive.take(3))
        (
          name: CategoryUtils.getDisplayName(category.name, context),
          total: category.total
        ),
      if (positive.length > 3)
        (
          name: l.v4InsightsOtherCategories,
          total: positive.skip(3).fold<double>(0, (sum, c) => sum + c.total)
        )
    ];
    return BeeAnalyticsProportion(
        items: entries
            .map((e) => BeeAnalyticsShare(
                label: e.name,
                fraction: e.total / widget.data.total,
                valueLabel: hide
                    ? '****'
                    : '${(e.total / widget.data.total * 100).toStringAsFixed(1)}%'))
            .toList(),
        selected: selected,
        onSelected: (i) => setState(() => selected = i),
        hint: l.v4InsightsShareHint);
  }
}
