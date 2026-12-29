import '../ai/ai_chat_page.dart';
import '../report/annual_report_page.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../shared/pickers/wheel_date_picker.dart';
import '../../services/export/share_poster_service.dart';
import '../../utils/month_range.dart';
import 'analytics/bindings/analytics_data.dart';
import 'analytics/widgets/analytics_content.dart';
import 'analytics/widgets/custom_range_dialog.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
part 'analytics/bindings/analytics_actions.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key, this.showBack = false});
  final bool showBack;
  @override
  ConsumerState<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends ConsumerState<AnalyticsPage>
    with _AnalyticsActions {
  final _results = <Object, Map<String, AnalyticsResult>>{};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        repo = ref.watch(repositoryProvider),
        id = ref.watch(currentLedgerIdProvider),
        month = ref.watch(selectedMonthProvider),
        sd = ref.watch(currentMonthStartDayProvider),
        tick = ref.watch(statsRefreshProvider);
    final activeCustomRange = _scope == 'custom' ? _customRange : null;
    final periodKey = (
      repo,
      id,
      month,
      _scope,
      activeCustomRange,
      sd,
      DateUtils.dateOnly(DateTime.now())
    );
    final key = (periodKey, tick);
    if (_queryKey != key) {
      _queryKey = key;
      _query = loadAnalyticsViews(repo,
              ledgerId: id,
              scope: _scope,
              selMonth: month,
              startDay: sd,
              customRange: activeCustomRange)
          .then((result) {
        if (mounted && _queryKey == key) {
          _results.remove(periodKey);
          _results[periodKey] = result;
          if (_results.length > 8) _results.remove(_results.keys.first);
        }
        return result;
      });
    }
    final windowLayout = BeeWindowScope.layoutOf(context);
    final adaptiveConfig = BeeWindowScope.configOf(context);
    final dualPane = windowLayout.resolveDualPane(
      minPrimaryWidth: 320,
      minSecondaryWidth: 360,
      minHeight: 480,
      enabled: adaptiveConfig.insightsDualPane,
    );
    return V4PageScaffold(
        widthPolicy: BeePageWidthPolicy.fullWidth,
        body: BeeActivePane(
          avoidPartition: !dualPane.physicalSplit,
          maxWidth: dualPane.isDualPane
              ? (dualPane.physicalSplit ? null : dualPane.maxTotalWidth)
              : 840,
          child: LayoutBuilder(builder: (context, bounds) {
            final compact = bounds.hasBoundedWidth
                ? bounds.maxWidth < 350
                : MediaQuery.sizeOf(context).width < 350;
            return Column(children: [
              BeePageHeader(
                  title: l.tabInsights,
                  compact: true,
                  padding: EdgeInsets.symmetric(
                      horizontal: compact ? 17 : 20, vertical: 8),
                  leading: widget.showBack ? const BackButton() : null,
                  actions: [
                    TextButton.icon(
                        label: const Text('AI', style: TextStyle(fontSize: 13)),
                        icon: const BeeLineIcon('Sparkles', size: 17),
                        onPressed: () async {
                          final type = _type,
                              scope = _scope,
                              customRange = _customRange;
                          final views = await _query!
                              .onError((_, __) => <String, AnalyticsResult>{});
                          if (!context.mounted ||
                              id != ref.read(currentLedgerIdProvider) ||
                              type != _type ||
                              scope != _scope ||
                              customRange != _customRange ||
                              month != ref.read(selectedMonthProvider)) {
                            return;
                          }
                          final data = views[type];
                          await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                  builder: (_) => AIChatPage(view: {
                                        if (data != null) ...{
                                          'source': 'insights',
                                          'ledgerId': id,
                                          'scope': scope,
                                          'flow': type,
                                          'start': data.start.toIso8601String(),
                                          'end': data.end.toIso8601String(),
                                        }
                                      })));
                        }),
                    BeeIconButton(
                        label: l.sharePosterShare,
                        icon: const BeeLineIcon('Share2'),
                        onPressed: _share)
                  ]),
              Padding(
                  padding: EdgeInsets.fromLTRB(
                      compact ? 15 : 19, 0, compact ? 15 : 19, 2),
                  child: Row(children: [
                    Expanded(
                        child: BeeCompactTabs<String>(
                            trackHeight: compact ? 33 : 35,
                            fontSize: compact ? 12 : 13,
                            value: _scope,
                            items: [
                              BeeSegment('month', l.analyticsMonth),
                              BeeSegment('year', l.analyticsYear),
                              BeeSegment('all', l.analyticsAll)
                            ],
                            onChanged: (v) => setState(() => _scope = v))),
                    SizedBox(width: compact ? 6 : 8),
                    _CustomRangeIconButton(
                        active: _scope == 'custom',
                        compact: compact,
                        tooltip: l.v4InsightsCustomRangeTitle,
                        onPressed: _showCustomRangePicker)
                  ])),
              Expanded(
                  child: FutureBuilder<Map<String, AnalyticsResult>>(
                      key: ValueKey(periodKey),
                      initialData: _results[periodKey],
                      future: _query,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return BeeEmptyState(
                              title: l.commonError,
                              message: '${snapshot.error}',
                              action: BeeButton(
                                  label: l.v4RecordingRetry,
                                  onPressed: () =>
                                      setState(() => _queryKey = null)));
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final isPaged = _scope == 'month' || _scope == 'year';
                        return AnalyticsContent(
                            data: snapshot.requireData[_type]!,
                            scope: _scope,
                            type: _type,
                            month: month,
                            dualPane: dualPane,
                            onTypeChanged: _selectType,
                            onAnnual: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) => AnnualReportPage(
                                        initialYear: month.year))),
                            onShare: _share,
                            onPeriod:
                                _scope == 'all' ? null : _showPeriodPicker,
                            onRecalculate: _runRecalcForeignTx,
                            onPrevious:
                                isPaged ? () => _movePeriod(-1) : null,
                            onNext: _canGoNext ? () => _movePeriod(1) : null);
                      }))
            ]);
          }),
        ));
  }
}

class _CustomRangeIconButton extends StatelessWidget {
  const _CustomRangeIconButton({
    required this.active,
    required this.compact,
    required this.tooltip,
    required this.onPressed,
  });

  final bool active, compact;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final size = compact ? 33.0 : 35.0;
    return Semantics(
      button: true,
      selected: active,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: InkWell(
          key: const ValueKey('analytics-custom-range-button'),
          borderRadius: BorderRadius.circular(11),
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: 40,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: active ? cards.surface : cards.soft,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: active
                      ? const [
                          BoxShadow(
                            color: Color(0x0b202a36),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    BeeLineIcon(
                      'CalendarDays',
                      size: compact ? 15 : 16,
                      color: active
                          ? theme.colorScheme.onSurface
                          : theme.hintColor,
                    ),
                    if (active)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
