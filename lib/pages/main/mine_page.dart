import '../shared/navigation/parallel_workspace.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import '../../l10n/app_localizations.dart';
import 'mine/widgets/mine_profile.dart';
import 'mine/bindings/mine_cloud.dart';
import 'mine/bindings/mine_actions.dart';
import '../../providers/github_star_provider.dart';
import '../../providers/app_update_providers.dart';
import '../../providers/voxpop_poll_providers.dart';
import '../../services/ai/task_center/ai_task_providers.dart';
import '../../services/export/share_poster_service.dart';
import '../../utils/website_urls.dart';
import '../shared/widgets/feature_dot.dart';
import '../settings/help_center_page.dart';
import '../settings/poll_webview_page.dart';
import '../settings/data_management_page.dart';
import '../settings/appearance_settings_page.dart';
import '../settings/smart_billing_page.dart';
import '../settings/automation_page.dart';
import '../settings/about_page.dart';
import '../report/annual_report_page.dart';
import '../donation/donation_page.dart';

class MinePage extends ConsumerWidget {
  const MinePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final isParallelPrimary = ParallelWorkspaceScope.isPrimaryPaneOf(context);
    final selectedMineKey =
        isParallelPrimary ? ref.watch(parallelSelectedMineKeyProvider) : null;
    void open(Widget page, {required String key}) {
      ref.read(parallelSelectedMineKeyProvider.notifier).state = key;
      if (isParallelPrimary && key == 'appearance') {
        ParallelWorkspaceScope.resetDetailToRoot(context, tabIndex: 3);
        return;
      }
      final future = ParallelWorkspaceScope.openDetail(
        context,
        (_) => page,
        replaceRoot: true,
        selectionKey: key,
      );
      if (isParallelPrimary) {
        unawaited(future.whenComplete(() {
          if (!context.mounted) return;
          final scope = ParallelWorkspaceScope.readOf(context);
          final rightNav =
              scope?.controller.secondaryNavigatorKeys[3].currentState;
          if (rightNav != null &&
              !rightNav.canPop() &&
              ref.read(parallelSelectedMineKeyProvider) == key) {
            ref.read(parallelSelectedMineKeyProvider.notifier).state =
                'appearance';
          }
        }));
      }
    }

    Widget wrapSelected(String? selectionKey, Widget child) {
      if (!isParallelPrimary ||
          selectionKey == null ||
          selectedMineKey != selectionKey) {
        return child;
      }
      return DecoratedBox(
        decoration: BoxDecoration(
          color: parallelSelectedTileColor(context),
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      );
    }

    Widget row(String title, String subtitle, String icon, VoidCallback onTap,
            {bool highlight = false,
            Widget? trailing,
            String? selectionKey}) =>
        wrapSelected(
            selectionKey,
            BeeMenuRow(
                title: title,
                subtitle: subtitle,
                onTap: onTap,
                trailing: trailing,
                leading: highlight
                    ? FeatureDot(
                        anchor: 'personalize',
                        child: BeeLineIcon(icon, size: 19))
                    : BeeLineIcon(icon, size: 19)));
    Widget group(String label, List<Widget> rows) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(4, 21, 4, 10),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 11, color: Theme.of(context).hintColor))),
          BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 12, endIndent: 12),
                  rows[i]
                ]
              ]))
        ]);
    final stars = ref.watch(githubStarCountProvider).valueOrNull ??
        githubStarFallbackCount;
    final pollState = ref.watch(voxPopPollStateProvider);
    final activePolls = pollState.activePolls();
    final pendingPolls = pollState.pendingPolls();
    Widget? pollEntryRow() {
      if (activePolls.isEmpty) return null;
      final subtitle = pendingPolls.length > 1
          ? l.pollEntryPendingMulti(pendingPolls.length)
          : pendingPolls.length == 1
              ? pendingPolls.first.title
              : l.pollEntryAllCompleted;
      final trailing = pendingPolls.isNotEmpty
          ? BeeStatusPill(
              label: pendingPolls.length > 1
                  ? l.pollBadgePendingCount(pendingPolls.length)
                  : l.pollBadgeOngoing,
              tone: BeeTone.warning,
            )
          : BeeStatusPill(
              label: l.pollBadgeVoted,
              tone: BeeTone.success,
            );
      return BeeMenuRow(
        key: const ValueKey('mine-voxpop-polls'),
        title: l.pollEntryTitle,
        subtitle: subtitle,
        leading: const BeeLineIcon('MessageSquare', size: 19),
        trailing: trailing,
        onTap: () => openVoxPopPollEntry(context, ref, activePolls),
      );
    }

    final pollRow = pollEntryRow();
    final aiAttention = ref.watch(aiAttentionSummaryProvider);
    Widget smartBillingRow() {
      Widget? trailing;
      if (aiAttention.awaitingConfirmationCount > 0 &&
          aiAttention.anomalyCount > 0) {
        trailing = BeeStatusPill(
          label: l.aiTaskBadgePendingAndAnomaly(
            aiAttention.awaitingConfirmationCount,
            aiAttention.anomalyCount,
          ),
          tone: BeeTone.warning,
        );
      } else if (aiAttention.awaitingConfirmationCount > 0) {
        trailing = BeeStatusPill(
          label: l.aiTaskBadgePending(aiAttention.awaitingConfirmationCount),
          tone: BeeTone.warning,
        );
      } else if (aiAttention.runningCount > 0) {
        trailing = BeeStatusPill(
          label: l.aiTaskBadgeRunning(aiAttention.runningCount),
          tone: BeeTone.neutral,
        );
      } else if (aiAttention.anomalyCount > 0) {
        trailing = BeeStatusPill(
          label: l.aiTaskBadgeFailed(aiAttention.anomalyCount),
          tone: BeeTone.error,
        );
      } else if (aiAttention.completedUnreadChatCount > 0) {
        trailing = BeeStatusPill(
          label: l.aiChatRunStatusDone,
          tone: BeeTone.success,
        );
      }
      return row(
        l.smartBilling,
        l.smartBillingDesc,
        'Sparkles',
        () => open(const SmartBillingPage(), key: 'smart_billing'),
        trailing: trailing,
        selectionKey: 'smart_billing',
      );
    }
    // APK 渠道发现新版本时的持久入口；提醒条被关闭后仍然可见。
    final appUpdate = ref.watch(appUpdateStateProvider).available;
    return V4PageScaffold(
        profileHeaderSkin: true,
        backgroundColor: BeeCardTheme.of(context).canvas,
        body: Column(children: [
          BeePageHeader(title: l.mineTitle, actions: [
            BeeIconButton(
                label: l.commonSettings,
                icon: const BeeLineIcon('Settings2'),
                onPressed: () =>
                    open(const AppearanceSettingsPage(), key: 'appearance'))
          ]),
          Expanded(
              child: ListView(
                  // extendBody publishes the actual floating navigation height
                  // in padding.bottom; its original viewPadding is already
                  // consumed by the outer Scaffold (notably on iOS).
                  padding: EdgeInsets.fromLTRB(
                      17, 0, 17, MediaQuery.paddingOf(context).bottom + 16),
                  children: [
                const MineProfileBinding(),
                group(l.v4MineCloudGroup, [const MineCloudBinding()]),
                group(l.v4MineFeaturesGroup, [
                  smartBillingRow(),
                  row(
                      l.dataManagement,
                      l.dataManagementDesc,
                      'Database',
                      () => open(const DataManagementPage(),
                          key: 'data_management'),
                      selectionKey: 'data_management'),
                  row(l.automation, l.automationDesc, 'Clock',
                      () => open(const AutomationPage(), key: 'automation'),
                      selectionKey: 'automation'),
                  row(
                      l.appearanceSettings,
                      l.appearanceSettingsDesc,
                      'Palette',
                      () => open(const AppearanceSettingsPage(),
                          key: 'appearance'),
                      highlight: true,
                      selectionKey: 'appearance')
                ]),
                group(l.v4MineHelpGroup, [
                  if (pollRow != null) pollRow,
                  row(l.about, l.aboutDesc, 'Info',
                      () => open(const AboutPage(), key: 'about'),
                      selectionKey: 'about',
                      trailing: appUpdate == null
                          ? null
                          : BeeStatusPill(
                              key: const ValueKey('mine-about-update'),
                              label: l.updateAvailablePill(appUpdate.version),
                              tone: BeeTone.warning,
                              icon: BeeLineIcon('Download',
                                  size: 12,
                                  color: beeToneColor(context, BeeTone.warning)))),
                  row(l.mineHelp, l.mineHelpSubtitle, 'CircleHelp', () async {
                    if (kHelpCenterInApp) {
                      open(const HelpCenterPage(), key: 'help');
                    } else {
                      await tryOpenMineUrl(Uri.parse(
                          WebsiteUrls.docs(Localizations.localeOf(context))));
                    }
                  }, selectionKey: 'help')
                ]),
                group(l.v4MineSupportGroup, [
                  if (Platform.isIOS)
                    row(l.donationTitle, l.donationEntrySubtitle, 'Heart',
                        () => open(const DonationPage(), key: 'donation'),
                        selectionKey: 'donation'),
                  row(
                      l.mineSupportAuthor,
                      l.mineSupportAuthorSubtitle(stars.toString()),
                      'Star',
                      () => showMineGitHubStarGuide(context)),
                  row(
                      l.annualReportTitle,
                      l.annualReportEntrySubtitle,
                      'ChartNoAxesCombined',
                      () =>
                          open(const AnnualReportPage(), key: 'annual_report'),
                      selectionKey: 'annual_report'),
                  row(
                      l.mineShareApp,
                      l.mineShareWithFriends,
                      'Share2',
                      () => SharePosterService.showPosterCarouselPreview(
                          context)),
                  row(l.mineCopyPromoText, l.mineCopyPromoSubtitle, 'Copy',
                      () async {
                    await Clipboard.setData(
                        ClipboardData(text: l.shareGuidanceCopyText));
                    if (context.mounted) {
                      showBeeToast(context, l.shareGuidanceCopied,
                          tone: BeeTone.success);
                    }
                  }),
                  if (Platform.isIOS)
                    row(l.mineRateApp, l.mineRateAppSubtitle, 'Star',
                        () => rateMineApp(context)),
                ])
              ]))
        ]));
  }
}
