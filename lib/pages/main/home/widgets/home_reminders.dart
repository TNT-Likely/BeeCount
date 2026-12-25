import 'dart:async';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../providers/budget_providers.dart';
import '../../../../services/ai/task_center/ai_task_providers.dart';
import '../../../../services/polls/voxpop_poll_service.dart';
import '../../../../utils/month_range.dart';
import '../../../../widgets/cloud_version_notice_card.dart';
import '../../../ai/task_center/ai_task_editor_launcher.dart';

/// Retains the original reminder windows and preference keys across V4.
class HomeReminderPolicy {
  HomeReminderPolicy(this.now, this.preferences);
  final DateTime now;
  final SharedPreferences preferences;
  static const monthlyKey = 'last_month_reminder_dismissed';
  static const annualKey = 'annual_report_reminder_dismissed';
  static const budgetKey = 'budget_setup_hint_dismissed';
  String get monthKey => '${now.year}-${now.month}';
  int get reportYear => now.month == 1 ? now.year - 1 : now.year;
  bool get monthly =>
      now.day <= 7 && preferences.getString(monthlyKey) != monthKey;
  bool get annual =>
      ((now.month == 12 && now.day >= 15) || now.month == 1) &&
      preferences.getInt(annualKey) != reportYear;
  bool get budget => !(preferences.getBool(budgetKey) ?? false);
  Future<void> dismissMonthly() => preferences.setString(monthlyKey, monthKey);
  Future<void> dismissAnnual() => preferences.setInt(annualKey, reportYear);
  Future<void> dismissBudget() => preferences.setBool(budgetKey, true);
}

/// Preferences, budget visibility and month boundaries belong to the App.
/// The reusable UI only renders the status, actions and dismiss control.
class HomeReminders extends ConsumerStatefulWidget {
  const HomeReminders(
      {super.key,
      required this.onMonthly,
      required this.onAnnual,
      required this.onBudget,
      this.onCloudVersion,
      this.onPoll,
      this.onAiTasks,
      this.onUpdate,
      this.now});
  final ValueChanged<DateTime> onMonthly;
  final ValueChanged<int> onAnnual;
  final VoidCallback onBudget;
  final VoidCallback? onCloudVersion;
  final ValueChanged<VoxPopPoll>? onPoll;
  final VoidCallback? onAiTasks;
  final ValueChanged<AppUpdateOffer>? onUpdate;
  final DateTime? now;
  @override
  ConsumerState<HomeReminders> createState() => _HomeRemindersState();
}

class _HomeRemindersState extends ConsumerState<HomeReminders> {
  HomeReminderPolicy? policy;
  bool monthly = false, annual = false, budget = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    final loaded =
        HomeReminderPolicy(widget.now ?? DateTime.now(), preferences);
    setState(() {
      policy = loaded;
      monthly = loaded.monthly;
      annual = loaded.annual;
      budget = loaded.budget;
    });
  }

  Future<void> _dismiss(
      Future<void> Function() persist, VoidCallback hide) async {
    await persist();
    if (mounted) setState(hide);
  }

  @override
  Widget build(BuildContext context) {
    final current = policy;
    if (current == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final overview = ref.watch(budgetOverviewProvider);
    final showBudget =
        ref.watch(homeSummaryStyleProvider) == BeeHomeSummaryStyle.full &&
            budget &&
            overview.hasValue &&
            !overview.hasError &&
            overview.valueOrNull?.totalBudget == null;
    final label =
        labelForDate(current.now, ref.watch(currentMonthStartDayProvider));
    final lastMonth = DateTime(label.year, label.month - 1);
    final cloudCompat = ref.watch(cloudVersionCompatibilityProvider).valueOrNull;
    final dismissedPairs =
        ref.watch(cloudVersionDismissedPairsProvider).valueOrNull;
    final showCloudVersion = widget.onCloudVersion != null &&
        cloudCompat != null &&
        cloudCompat.needsNotice &&
        dismissedPairs != null &&
        !dismissedPairs.contains(cloudCompat.dismissPairKey);
    final appUpdate = ref.watch(appUpdateStateProvider);
    final updateOffer = widget.onUpdate != null
        ? appUpdate.offer(Localizations.localeOf(context), current.now)
        : null;
    final pollState = ref.watch(voxPopPollStateProvider);
    // 升级提醒在场时让投票横幅让位，首屏最多只留一条公告型提醒。
    final bannerPoll = widget.onPoll != null && updateOffer == null
        ? pollState.homeBannerPoll(current.now)
        : null;
    final pendingPollsCount = pollState.pendingPolls(current.now).length;
    String? pollDetail(VoxPopPoll poll) {
      if (pendingPollsCount > 1) {
        return l10n.pollBannerMetaMulti(pendingPollsCount);
      }
      final closeAt = poll.closeAt;
      if (closeAt == null) return l10n.pollBannerMetaLongTerm;
      final date =
          DateTime.fromMillisecondsSinceEpoch(closeAt * 1000, isUtc: true);
      return l10n.pollBannerMetaDeadline(
          DateFormat.MMMd(l10n.localeName).format(date));
    }

    final aiTaskSummary = widget.onAiTasks != null
        ? ref.watch(aiTaskSummaryProvider)
        : null;
    Widget? aiTaskBanner;
    if (aiTaskSummary != null && aiTaskSummary.hasHomeBanner) {
      late final String iconName;
      late final String labelText;
      late final String detailText;
      late final String actionText;
      if (aiTaskSummary.pendingDraftCount > 0) {
        iconName = 'Inbox';
        labelText =
            l10n.aiTaskHomeBannerPendingTitle(aiTaskSummary.pendingDraftCount);
        detailText = aiTaskSummary.activeCount > 0
            ? l10n.aiTaskHomeBannerPendingWithRunning(aiTaskSummary.activeCount)
            : (aiTaskSummary.anomalyCount > 0
                ? l10n.aiTaskHomeBannerPendingWithAnomaly(
                    aiTaskSummary.anomalyCount)
                : l10n.aiTaskHomeBannerPendingDetail);
        actionText = l10n.aiTaskHomeBannerGoReview;
      } else if (aiTaskSummary.activeCount > 0) {
        iconName = 'RefreshCw';
        labelText =
            l10n.aiTaskHomeBannerRunningTitle(aiTaskSummary.activeCount);
        final src = aiTaskSummary.activeRunningTask?.sourceType;
        detailText = l10n.aiTaskHomeBannerRunningDetail(
          src != null
              ? AiTaskEditorLauncher.sourceLabel(l10n, src)
              : l10n.aiTaskCenterTitle,
        );
        actionText = l10n.aiTaskHomeBannerView;
      } else {
        iconName = 'CircleAlert';
        labelText =
            l10n.aiTaskHomeBannerFailedTitle(aiTaskSummary.anomalyCount);
        detailText = l10n.aiTaskHomeBannerFailedDetail;
        actionText = l10n.aiTaskHomeBannerView;
      }
      aiTaskBanner = Padding(
        key: const ValueKey('home-ai-task-banner'),
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: widget.onAiTasks,
          child: BeeSurface(
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
            child: BeeStatus(
              label: labelText,
              detail: detailText,
              icon: BeeLineIcon(
                iconName,
                size: 20,
                color: Theme.of(context).hintColor,
              ),
              action: TextButton(
                onPressed: widget.onAiTasks,
                child: Text(actionText, style: const TextStyle(fontSize: 12)),
              ),
            ),
          ),
        ),
      );
    }

    final cards = <Widget>[
      if (aiTaskBanner != null) aiTaskBanner,
      if (showCloudVersion)
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
          child: CloudVersionNoticeCard(
            compatibility: cloudCompat,
            compact: true,
            primaryLabel: l10n.cloudVersionViewAction,
            onPrimary: widget.onCloudVersion,
            secondaryLabel: cloudCompat.isBlocking
                ? l10n.cloudVersionUseOfflineAction
                : l10n.cloudVersionDismissAction,
            onSecondary: () => ref
                .read(cloudVersionDismissedPairsProvider.notifier)
                .dismiss(cloudCompat.dismissPairKey),
          ),
        ),
      if (updateOffer != null)
        _notice(context,
            key: const ValueKey('home-update-banner'),
            icon: 'Download',
            label: l10n.updateNewVersionTitle(updateOffer.manifest.version),
            detail: updateOffer.notes,
            // 摘要保持单行，超出用省略号，提醒条高度与标题行数无关
            detailMaxLines: 1,
            action: l10n.updateBannerAction,
            onOpen: () => widget.onUpdate!(updateOffer),
            onDismiss: () => unawaited(
                ref.read(appUpdateStateProvider.notifier).snooze())),
      if (bannerPoll != null)
        _notice(context,
            key: ValueKey('home-poll-banner-${bannerPoll.id}'),
            icon: 'MessageSquare',
            label: bannerPoll.title,
            detail: pollDetail(bannerPoll),
            action: l10n.pollBannerAction,
            onOpen: () => widget.onPoll!(bannerPoll),
            onDismiss: () => unawaited(ref
                .read(voxPopPollStateProvider.notifier)
                .dismissBanner(bannerPoll.id))),
      if (monthly)
        _notice(context,
            icon: 'Sparkles',
            label:
                '${DateFormat.MMMM(l10n.localeName).format(lastMonth)} ${l10n.homeLastMonthReportSubtitle}',
            action: l10n.homeLastMonthReportView,
            onOpen: () {
              widget.onMonthly(lastMonth);
              setState(() => monthly = false);
            },
            onDismiss: () =>
                _dismiss(current.dismissMonthly, () => monthly = false)),
      if (annual)
        _notice(context,
            icon: 'ChartNoAxesCombined',
            label: l10n.homeAnnualReportReminder(current.reportYear),
            action: l10n.homeAnnualReportView,
            onOpen: () {
              widget.onAnnual(current.reportYear);
              setState(() => annual = false);
            },
            onDismiss: () =>
                _dismiss(current.dismissAnnual, () => annual = false)),
      if (showBudget)
        _notice(context,
            icon: 'ChartPie',
            label: l10n.budgetSetupHint,
            action: l10n.budgetSetupAction,
            onOpen: widget.onBudget,
            onDismiss: () =>
                _dismiss(current.dismissBudget, () => budget = false)),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Column(mainAxisSize: MainAxisSize.min, children: cards);
  }

  Widget _notice(BuildContext context,
          {Key? key,
          required String icon,
          required String label,
          String? detail,
          int? detailMaxLines,
          required String action,
          required VoidCallback onOpen,
          required VoidCallback onDismiss}) =>
      Padding(
          key: key,
          padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
          child: BeeSurface(
              padding: const EdgeInsets.fromLTRB(12, 4, 2, 4),
              child: BeeStatus(
                  label: label,
                  detail: detail,
                  detailMaxLines: detailMaxLines,
                  detailOverflow:
                      detailMaxLines == null ? null : TextOverflow.ellipsis,
                  icon: BeeLineIcon(icon,
                      size: 20, color: Theme.of(context).hintColor),
                  action: TextButton(
                      onPressed: onOpen,
                      child:
                          Text(action, style: const TextStyle(fontSize: 12))),
                  onDismiss: onDismiss)));
}
