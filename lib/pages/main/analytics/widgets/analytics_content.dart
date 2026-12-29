import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/category_manage_page.dart';
import '../../../../providers.dart';
import '../../../../utils/format_money.dart';
import '../bindings/analytics_data.dart';
import 'analytics_ranking.dart';
import 'analytics_trend.dart';

class AnalyticsContent extends ConsumerStatefulWidget {
  const AnalyticsContent(
      {super.key,
      required this.data,
      required this.scope,
      required this.type,
      required this.month,
      required this.onTypeChanged,
      required this.onAnnual,
      required this.onShare,
      required this.onRecalculate,
      this.onPeriod,
      this.onPrevious,
      this.onNext,
      this.dualPane});
  final AnalyticsResult data;
  final String scope, type;
  final DateTime month;
  final ValueChanged<String> onTypeChanged;
  final ValueChanged<int> onRecalculate;
  final VoidCallback onAnnual, onShare;
  final VoidCallback? onPeriod, onPrevious, onNext;
  final BeeDualPaneMetrics? dualPane;

  @override
  ConsumerState<AnalyticsContent> createState() => _AnalyticsContentState();
}

class _AnalyticsContentState extends ConsumerState<AnalyticsContent> {
  final _summaryKey = GlobalKey();
  final _trendKey = GlobalKey();
  final _pieKey = GlobalKey();
  final _rankingKey = GlobalKey();
  final _compositionKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final scope = widget.scope;
    final type = widget.type;
    final month = widget.month;
    final onTypeChanged = widget.onTypeChanged;
    final onAnnual = widget.onAnnual;
    final onShare = widget.onShare;
    final onRecalculate = widget.onRecalculate;
    final onPeriod = widget.onPeriod;
    final onPrevious = widget.onPrevious;
    final onNext = widget.onNext;
    final l = AppLocalizations.of(context),
        theme = Theme.of(context),
        hide = ref.watch(hideAmountsProvider),
        base = ref.watch(currentLedgerCurrencyProvider),
        ledger = ref.watch(currentLedgerProvider).valueOrNull,
        unconverted =
            ref.watch(ledgerUnconvertedForeignTxCountProvider).valueOrNull ?? 0,
        foreign = ref.watch(ledgerForeignTxCountProvider).valueOrNull ?? 0;
    final customEndInclusive =
        data.end.subtract(const Duration(days: 1));
    final period = scope == 'all'
        ? l.analyticsAllYears
        : scope == 'year'
            ? l.homeYear(month.year)
            : scope == 'custom'
                ? formatCustomRangeLabel(data.start, customEndInclusive)
                : DateFormat.yMMM(l.localeName).format(month);
    final label = type == 'expense'
        ? l.homeExpense
        : type == 'income'
            ? l.homeIncome
            : l.homeBalance;
    String money(double v) => hide
        ? '****'
        : formatDisplayAmount(v,
            signed: false, showCurrency: true, currencyCode: base);
    final averageLabel = scope == 'year'
        ? l.analyticsMonthlyAvg
        : scope == 'all'
            ? l.analyticsOverallAvg
            : l.analyticsDailyAvg;
    final chartSeriesIsMonth =
        data.series is List<({DateTime month, double total})>;
    final chartSeriesIsYear = data.series is List<({int year, double total})>;
    final chartAverageLabel = scope == 'custom'
        ? (chartSeriesIsMonth
            ? l.analyticsMonthlyAvg
            : chartSeriesIsYear
                ? l.analyticsOverallAvg
                : l.analyticsDailyAvg)
        : averageLabel;
    final customBucketLabel = chartSeriesIsMonth
        ? l.v4InsightsBucketMonth
        : chartSeriesIsYear
            ? l.v4InsightsBucketYear
            : l.v4InsightsBucketDay;
    final avgDenom =
        scope == 'custom' ? data.elapsedDays : data.values.length;
    final avgTotal = scope == 'custom'
        ? data.total
        : data.values.fold<double>(0, (sum, value) => sum + value);
    final avgUnit = scope == 'year'
        ? l.v4InsightsMonthsUnit
        : scope == 'all'
            ? l.v4InsightsYearsUnit
            : l.v4InsightsDaysUnit;
    void average() => showDialog<void>(
        context: context,
        anchorPoint: BeeWindowScope.resolveAnchorPoint(context),
        builder: (ctx) => BeeDialog(
                title: Text(l.v4InsightsAverageTitle),
                content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BeeSurface(
                          child: Text(
                              '${money(avgTotal)} ÷ $avgDenom '
                              '$avgUnit'
                              ' = ${money(data.average)}',
                              style: const TextStyle(fontSize: 14))),
                      const SizedBox(height: 14),
                      Text(
                          scope == 'custom'
                              ? l.v4InsightsAverageCustomDays
                              : scope == 'month'
                                  ? l.v4InsightsAverageDays
                                  : scope == 'year'
                                      ? l.v4InsightsAverageMonths
                                      : l.v4InsightsAverageYears,
                          style: const TextStyle(fontSize: 12))
                    ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l.commonKnow))
                ]));
    Widget card(String title, Widget child, {Widget? action}) => BeeSurface(
        padding: const EdgeInsets.all(18),
        borderRadius: BorderRadius.circular(23),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600))),
            if (action != null)
              Flexible(
                  child: Align(alignment: Alignment.centerRight, child: action))
          ]),
          const SizedBox(height: 16),
          child
        ]));
    final bannerWidget = unconverted > 0
        ? BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(children: [
              const BeeLineIcon('ArrowLeftRight', size: 16),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(l.recalcForeignTxBanner,
                      style: const TextStyle(fontSize: 11))),
              TextButton(
                  onPressed: () => onRecalculate(unconverted),
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(44, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(fontSize: 11)),
                  child: Text(l.v4AnalyticsRecalculate))
            ]))
        : null;
    final summaryWidget = KeyedSubtree(
      key: _summaryKey,
      child: BeeAnalyticsSummary(
          period: period,
          viewLabel: label,
          onPeriod: onPeriod,
          views: [
            BeeSegment('expense', l.homeExpense),
            BeeSegment('income', l.homeIncome),
            BeeSegment('balance', l.homeBalance)
          ],
          selectedView: type,
          onViewChanged: onTypeChanged,
          totalLabel: l
              .analyticsTotal(label)
              .trim()
              .replaceAll(RegExp(r'[:：]\s*$'), ''),
          ledgerLabel: scope == 'custom' && data.elapsedDays > 0
              ? [
                  if (ledger?.name.isNotEmpty ?? false) ledger!.name,
                  l.v4InsightsCustomSpanDays(data.elapsedDays),
                ].join(' · ')
              : ledger?.name,
          total: money(data.total),
          countLabel: l.sharePosterRecordCount,
          count: '${data.count}',
          averageLabel: '$averageLabel$label',
          average: money(data.average),
          onAverage: average),
    );
    final foreignFootnote = foreign > 0
        ? Text(l.statsConvertedFootnote(base),
            style: TextStyle(fontSize: 10, color: theme.hintColor))
        : null;
    final trendWidget = data.empty
        ? null
        : KeyedSubtree(
            key: _trendKey,
            child: AnalyticsTrend(
                key: ValueKey((scope, month, type, data)),
                data: data,
                scope: scope,
                title: l.v4InsightsTrendTitle(label),
                unit: scope == 'custom'
                    ? '$customBucketLabel · ${l.v4InsightsAmountUnit(base)}'
                    : l.v4InsightsAmountUnit(base),
                averageLabel: '$chartAverageLabel ${money(data.chartAverage)}',
                formatValue: money,
                onAverage: average,
                onPrevious: onPrevious,
                onNext: onNext),
          );
    final compositionWidget = (!data.empty && type == 'balance')
        ? KeyedSubtree(
            key: _compositionKey,
            child: card(
                l.v4InsightsBalanceComposition,
                Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  BeeAnalyticsComposition(
                      incomeLabel: l.homeIncome,
                      expenseLabel: l.homeExpense,
                      income: money(data.incomeTotal),
                      expense: money(data.expenseTotal),
                      onIncome: () => onTypeChanged('income'),
                      onExpense: () => onTypeChanged('expense')),
                  const SizedBox(height: 11),
                  Text(l.v4InsightsBalanceEquation,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: theme.hintColor))
                ])),
          )
        : null;
    final pieWidget = (!data.empty && type != 'balance' && data.total > 0)
        ? KeyedSubtree(
            key: _pieKey,
            child: card(
                l.v4InsightsCategoryShare,
                AnalyticsPie(
                    key: ValueKey((scope, month, type, data)), data: data),
                action: TextButton(
                    style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 24),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: theme.hintColor),
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => CategoryManagePage(
                                  initialTabIndex: type == 'income' ? 1 : 0)));
                      if (context.mounted) {
                        ref.read(statsRefreshProvider.notifier).state++;
                      }
                    },
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Flexible(
                          child: Text(l.categoryTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10))),
                      const BeeLineIcon('ChevronRight', size: 12)
                    ]))),
          )
        : null;
    final rankingWidget = (!data.empty && type != 'balance')
        ? KeyedSubtree(
            key: _rankingKey,
            child: card(
                l.analyticsCategoryRanking,
                AnalyticsRanking(
                    key: ValueKey((scope, month, type, data.total)),
                    data: data,
                    scope: scope,
                    month: month),
                action: Text(l.v4InsightsSortedByAmount,
                    style: TextStyle(fontSize: 10, color: theme.hintColor))),
          )
        : null;
    final footerCard = BeeSurface(
        padding: EdgeInsets.zero,
        child: Column(children: [
          ListTile(
              leading: const BeeLineIcon('ChartNoAxesCombined', size: 20),
              title: Text(l.annualReportTitle,
                  style: const TextStyle(fontSize: 12)),
              subtitle: Text(l.annualReportEntrySubtitle,
                  style: const TextStyle(fontSize: 10)),
              trailing: const BeeLineIcon('ChevronRight', size: 14),
              onTap: onAnnual),
          Divider(
              height: 1,
              indent: 17,
              endIndent: 17,
              color: BeeCardTheme.of(context).divider),
          ListTile(
              leading: const BeeLineIcon('Image', size: 20),
              title: Text(l.annualReportShareButton,
                  style: const TextStyle(fontSize: 12)),
              trailing: const BeeLineIcon('ChevronRight', size: 14),
              onTap: onShare)
        ]));

    final metrics = widget.dualPane;
    final bottomInset = 84 + MediaQuery.paddingOf(context).bottom;
    if (metrics != null && metrics.isDualPane && !data.empty) {
      final leftChildren = <Widget>[
        if (bannerWidget != null) bannerWidget,
        summaryWidget,
        if (foreignFootnote != null) foreignFootnote,
        if (trendWidget != null) trendWidget,
        footerCard,
      ];
      final rightChildren = <Widget>[
        if (compositionWidget != null) compositionWidget,
        if (pieWidget != null) pieWidget,
        if (rankingWidget != null) rankingWidget,
      ];
      Widget paneScroll(List<Widget> items, EdgeInsets padding) =>
          SingleChildScrollView(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  items[i],
                ],
              ],
            ),
          );
      return BeeTwoPane(
        key: const ValueKey('insights-dual-pane'),
        metrics: metrics,
        primaryFlex: 48,
        secondaryFlex: 52,
        horizontalPadding:
            metrics.physicalSplit ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16),
        primary: paneScroll(
          leftChildren,
          EdgeInsets.fromLTRB(
            metrics.physicalSplit ? 16 : 0,
            1,
            metrics.physicalSplit ? 16 : 0,
            bottomInset,
          ),
        ),
        secondary: paneScroll(
          rightChildren,
          EdgeInsets.fromLTRB(
            metrics.physicalSplit ? 16 : 0,
            1,
            metrics.physicalSplit ? 16 : 0,
            bottomInset,
          ),
        ),
      );
    }

    final children = <Widget>[
      if (bannerWidget != null) bannerWidget,
      summaryWidget,
      if (foreignFootnote != null) foreignFootnote,
      if (data.empty)
        BeeSurface(
            child: BeeEmptyState(
                title: l.commonEmpty,
                message: l.v4InsightsNoData,
                action: BeeButton(
                    label: l.analyticsSwitchTo(type == 'expense'
                        ? l.homeIncome
                        : type == 'income'
                            ? l.homeBalance
                            : l.homeExpense),
                    onPressed: () => onTypeChanged(type == 'expense'
                        ? 'income'
                        : type == 'income'
                            ? 'balance'
                            : 'expense'))))
      else ...[
        if (trendWidget != null) trendWidget,
        if (compositionWidget != null) compositionWidget,
        if (pieWidget != null) pieWidget,
        if (rankingWidget != null) rankingWidget,
      ],
      footerCard,
    ];
    return LayoutBuilder(
        builder: (context, bounds) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
                bounds.maxWidth < 350 ? 12 : 16,
                1,
                bounds.maxWidth < 350 ? 12 : 16,
                bottomInset),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    children[i]
                  ]
                ])));
  }
}
