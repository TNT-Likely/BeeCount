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
  Map<String, AnalyticsResult>? _lastResult;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 350;
    final l = AppLocalizations.of(context),
        repo = ref.watch(repositoryProvider),
        id = ref.watch(currentLedgerIdProvider),
        month = ref.watch(selectedMonthProvider),
        sd = ref.watch(currentMonthStartDayProvider),
        tick = ref.watch(statsRefreshProvider);
    final key =
        (repo, id, month, _scope, sd, tick, DateUtils.dateOnly(DateTime.now()));
    if (_queryKey != key) {
      _queryKey = key;
      _query = loadAnalyticsViews(repo,
              ledgerId: id, scope: _scope, selMonth: month, startDay: sd)
          .then((result) {
        _lastResult = result;
        return result;
      });
    }
    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(
          title: l.tabInsights,
          compact: true,
          padding:
              EdgeInsets.symmetric(horizontal: compact ? 17 : 20, vertical: 8),
          leading: widget.showBack ? const BackButton() : null,
          actions: [
            TextButton.icon(
                label: const Text('AI', style: TextStyle(fontSize: 13)),
                icon: const BeeLineIcon('Sparkles', size: 17),
                onPressed: () async {
                  final type = _type, scope = _scope;
                  final views = await _query!
                      .onError((_, __) => <String, AnalyticsResult>{});
                  if (!context.mounted ||
                      id != ref.read(currentLedgerIdProvider) ||
                      type != _type ||
                      scope != _scope ||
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
          padding:
              EdgeInsets.fromLTRB(compact ? 15 : 19, 0, compact ? 15 : 19, 2),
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
      Expanded(
          child: FutureBuilder<Map<String, AnalyticsResult>>(
              future: _query,
              builder: (context, snapshot) {
                final resolved = snapshot.data ?? _lastResult;
                if (resolved == null && snapshot.hasError) {
                  return BeeEmptyState(
                      title: l.commonError,
                      message: '${snapshot.error}',
                      action: BeeButton(
                          label: l.v4RecordingRetry,
                          onPressed: () => setState(() => _queryKey = null)));
                }
                if (resolved == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return AnalyticsContent(
                    data: resolved[_type]!,
                    scope: _scope,
                    type: _type,
                    month: month,
                    onTypeChanged: _selectType,
                    onAnnual: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) =>
                                AnnualReportPage(initialYear: month.year))),
                    onShare: _share,
                    onPeriod: _scope == 'all' ? null : _showPeriodPicker,
                    onRecalculate: _runRecalcForeignTx,
                    onPrevious: _scope == 'all' ? null : () => _movePeriod(-1),
                    onNext: _canGoNext ? () => _movePeriod(1) : null);
              }))
    ]));
  }
}
