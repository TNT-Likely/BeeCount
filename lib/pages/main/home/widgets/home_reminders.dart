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
import '../../../../services/ai/ai_chat_run_manager.dart';
import '../../../../services/ai/task_center/ai_task_providers.dart';
import '../../../../services/polls/voxpop_poll_service.dart';
import '../../../../utils/format_utils.dart';
import '../../../../utils/month_range.dart';
import '../../../../widgets/cloud_version_notice_card.dart';
import '../../../ai/ai_chat_page.dart';
import '../../../ai/task_center/ai_task_editor_launcher.dart';
import '../../../report/annual/annual_reminder.dart';
import 'annual_invitation.dart';

/// Monthly and budget reminders have independent dismissal preferences.
class HomeReminderPolicy {
  HomeReminderPolicy(this.now, this.preferences);
  final DateTime now;
  final SharedPreferences preferences;
  static const monthlyKey = 'last_month_reminder_dismissed';
  // Kept for callers that seed an existing pre-upgrade dismissal.
  static const annualKey = AnnualReminder.legacyKey;
  static const budgetKey = 'budget_setup_hint_dismissed';
  String get monthKey => '${now.year}-${now.month}';
  bool get monthly =>
      now.day <= 7 && preferences.getString(monthlyKey) != monthKey;
  bool get budget => !(preferences.getBool(budgetKey) ?? false);
  Future<void> dismissMonthly() => preferences.setString(monthlyKey, monthKey);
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
  bool monthly = false, budget = false;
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
    final cloudCompat =
        ref.watch(cloudVersionCompatibilityProvider).valueOrNull;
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

    final hideAmounts = ref.watch(hideAmountsProvider);
    final aiAttention =
        widget.onAiTasks != null ? ref.watch(aiAttentionSummaryProvider) : null;
    Widget? aiTaskBanner;
    if (aiAttention != null && aiAttention.hasHomeBanner) {
      final taskSummary = aiAttention.taskSummary;
      final chatSummary = aiAttention.chatSummary;
      final isChatOnly = chatSummary.hasHomeBanner &&
          !taskSummary.hasHomeBanner &&
          chatSummary.mostUrgentRun != null;
      late final String iconName;
      late final String labelText;
      late final String detailText;
      late final String actionText;
      late final VoidCallback onTapBanner;
      if (isChatOnly) {
        final run = chatSummary.mostUrgentRun!;
        final ledgerDisplay = (run.ledgerName?.trim().isNotEmpty == true)
            ? translateLedgerName(context, run.ledgerName!)
            : l10n.aiChatAssistantName;
        final privacySummary = l10n.aiChatRunPrivacySummary(ledgerDisplay);
        switch (run.status) {
          case AiChatRunStatus.awaitingConfirmation:
            iconName = 'ShieldCheck';
            labelText = l10n.aiChatRunStatusWait;
            actionText = l10n.aiChatRunGoConfirm;
          case AiChatRunStatus.running:
            iconName = 'RefreshCw';
            labelText = l10n.aiChatRunStatusRunning;
            actionText = l10n.aiTaskHomeBannerView;
          case AiChatRunStatus.interrupted:
            iconName = 'CircleAlert';
            labelText = l10n.aiChatRunStatusInterrupted;
            actionText = l10n.aiTaskHomeBannerView;
          case AiChatRunStatus.failed:
            iconName = 'CircleAlert';
            labelText = l10n.aiChatRunStatusFailed;
            actionText = l10n.aiTaskHomeBannerView;
          case AiChatRunStatus.completed:
            iconName = 'CircleCheck';
            labelText = l10n.aiChatRunStatusDone;
            actionText = l10n.aiChatRunViewAnswer;
          case AiChatRunStatus.stopped:
            iconName = 'MessageSquare';
            labelText = l10n.aiChatRunStatusStopped;
            actionText = l10n.aiTaskHomeBannerView;
        }
        final trimmedPrompt = run.userPrompt.trim();
        detailText = hideAmounts || trimmedPrompt.isEmpty
            ? privacySummary
            : '$privacySummary · $trimmedPrompt';
        onTapBanner = () {
          if (ref.read(currentLedgerIdProvider) != run.ledgerId) {
            ref.read(currentLedgerIdProvider.notifier).state = run.ledgerId;
          }
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AIChatPage(
                initialConversationId: run.conversationId,
              ),
            ),
          );
        };
      } else {
        if (aiAttention.awaitingConfirmationCount > 0) {
          iconName = 'Inbox';
          labelText = l10n.aiTaskHomeBannerPendingTitle(
              aiAttention.awaitingConfirmationCount);
          detailText = aiAttention.runningCount > 0
              ? l10n.aiTaskHomeBannerPendingWithRunning(
                  aiAttention.runningCount)
              : (aiAttention.anomalyCount > 0
                  ? l10n.aiTaskHomeBannerPendingWithAnomaly(
                      aiAttention.anomalyCount)
                  : l10n.aiTaskHomeBannerPendingDetail);
          actionText = l10n.aiTaskHomeBannerGoReview;
        } else if (aiAttention.runningCount > 0) {
          iconName = 'RefreshCw';
          labelText =
              l10n.aiTaskHomeBannerRunningTitle(aiAttention.runningCount);
          final src = taskSummary.activeRunningTask?.sourceType;
          detailText = l10n.aiTaskHomeBannerRunningDetail(
            src != null
                ? AiTaskEditorLauncher.sourceLabel(l10n, src)
                : l10n.aiTaskCenterTitle,
          );
          actionText = l10n.aiTaskHomeBannerView;
        } else {
          iconName = 'CircleAlert';
          labelText =
              l10n.aiTaskHomeBannerFailedTitle(aiAttention.anomalyCount);
          detailText = l10n.aiTaskHomeBannerFailedDetail;
          actionText = l10n.aiTaskHomeBannerView;
        }
        onTapBanner = widget.onAiTasks!;
      }
      aiTaskBanner = Padding(
        key: const ValueKey('home-ai-task-banner'),
        padding: const EdgeInsets.fromLTRB(17, 0, 17, 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTapBanner,
          child: BeeSurface(
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
            child: BeeStatus(
              label: labelText,
              detail: detailText,
              detailMaxLines: 1,
              detailOverflow: TextOverflow.ellipsis,
              icon: BeeLineIcon(
                iconName,
                size: 20,
                color: Theme.of(context).hintColor,
              ),
              action: BeeButton(
                  label: actionText,
                  kind: BeeButtonKind.quiet,
                  compact: true,
                  onPressed: onTapBanner),
            ),
          ),
        ),
      );
    }

    final cards = <Widget>[
      AnnualInvitation(
        blocked:
            aiTaskBanner != null || showCloudVersion || updateOffer != null,
        onClassic: widget.onAnnual,
        now: widget.now,
      ),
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
            onDismiss: () =>
                unawaited(ref.read(appUpdateStateProvider.notifier).snooze())),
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
      if (showBudget)
        _notice(context,
            icon: 'ChartPie',
            label: l10n.budgetSetupHint,
            action: l10n.budgetSetupAction,
            onOpen: widget.onBudget,
            onDismiss: () =>
                _dismiss(current.dismissBudget, () => budget = false)),
    ];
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
                  action: BeeButton(
                      label: action,
                      kind: BeeButtonKind.quiet,
                      compact: true,
                      onPressed: onOpen),
                  onDismiss: onDismiss)));
}
