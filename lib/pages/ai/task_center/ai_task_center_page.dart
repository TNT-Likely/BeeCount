import 'dart:async';
import 'dart:io';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/db.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../../providers/ai_chat_providers.dart';
import '../../../services/ai/ai_chat_run_manager.dart';
import '../../../services/ai/task_center/ai_task_models.dart';
import '../../../services/ai/task_center/ai_task_providers.dart';
import '../../../services/ai/task_center/ai_task_queue_service.dart';
import '../../../styles/tokens.dart';
import '../../../utils/currencies.dart';
import '../../../utils/format_money.dart';
import '../../../utils/format_utils.dart';
import '../../settings/smart_billing_page.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';
import '../../transaction/transaction_detail_page.dart';
import '../ai_chat_page.dart';
import 'ai_task_editor_launcher.dart';

enum AiTaskCenterTab { pending, running, anomaly, done }

class AiTaskCenterPage extends ConsumerStatefulWidget {
  const AiTaskCenterPage({
    super.key,
    this.initialTab,
    this.focusTaskId,
    this.openedFromChat = false,
  });

  final AiTaskCenterTab? initialTab;
  final String? focusTaskId;
  final bool openedFromChat;

  @override
  ConsumerState<AiTaskCenterPage> createState() => _AiTaskCenterPageState();
}

class _AiTaskCenterPageState extends ConsumerState<AiTaskCenterPage> {
  AiTaskCenterTab _tab = AiTaskCenterTab.pending;
  bool _initialTabResolved = false;
  bool _busy = false;
  final Set<String> _excludedDraftIds = {};
  Timer? _elapsedTicker;

  @override
  void initState() {
    super.initState();
    if (widget.initialTab != null) {
      _tab = widget.initialTab!;
      _initialTabResolved = true;
    }
    _elapsedTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final summary = ref.read(aiTaskSummaryProvider);
      if (summary.runningCount > 0 && _tab == AiTaskCenterTab.running) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _elapsedTicker?.cancel();
    super.dispose();
  }

  void _resolveInitialTabIfNeeded(
    List<AiTaskWithDrafts> items,
    AiChatRunsSummary chatSummary,
  ) {
    if (_initialTabResolved) return;
    _initialTabResolved = true;
    final focusId = widget.focusTaskId;
    if (focusId != null) {
      if (focusId.startsWith('chat:')) {
        final runId = focusId.substring(5);
        for (final run in chatSummary.allTrackedRuns) {
          if (run.runId == runId) {
            _tab = _tabForChatRunStatus(run.status);
            return;
          }
        }
      }
      for (final item in items) {
        if (item.task.id == focusId) {
          _tab = _tabForStatus(item.task.status);
          return;
        }
      }
    }
    final summary = AiTaskQueueService.computeSummary(items);
    if (summary.pendingDraftCount + chatSummary.awaitingConfirmationCount > 0) {
      _tab = AiTaskCenterTab.pending;
    } else if (summary.activeCount + chatSummary.runningCount > 0) {
      _tab = AiTaskCenterTab.running;
    } else if (summary.anomalyCount + chatSummary.anomalyCount > 0) {
      _tab = AiTaskCenterTab.anomaly;
    } else if (chatSummary.completedUnreadCount > 0) {
      _tab = AiTaskCenterTab.done;
    } else {
      _tab = AiTaskCenterTab.pending;
    }
  }

  static AiTaskCenterTab _tabForChatRunStatus(AiChatRunStatus status) =>
      switch (status) {
        AiChatRunStatus.awaitingConfirmation => AiTaskCenterTab.pending,
        AiChatRunStatus.running => AiTaskCenterTab.running,
        AiChatRunStatus.interrupted ||
        AiChatRunStatus.failed =>
          AiTaskCenterTab.anomaly,
        AiChatRunStatus.completed ||
        AiChatRunStatus.stopped =>
          AiTaskCenterTab.done,
      };

  static AiTaskCenterTab _tabForStatus(String status) {
    if (status == AiTaskStatus.pendingReview) return AiTaskCenterTab.pending;
    if (AiTaskStatus.isActive(status)) return AiTaskCenterTab.running;
    if (AiTaskStatus.isAnomaly(status)) return AiTaskCenterTab.anomaly;
    return AiTaskCenterTab.done;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tasksAsync = ref.watch(aiTasksStreamProvider);
    final chatSummary = ref.watch(aiChatRunsSummaryProvider);
    final hideAmounts = ref.watch(hideAmountsProvider);

    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(
            title: l.aiTaskCenterTitle,
            leading: const BackButton(),
            actions: [
              BeeIconButton(
                label: l.smartBillingPageTitle,
                icon: const BeeLineIcon('SlidersHorizontal', size: 20),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SmartBillingPage(),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: tasksAsync.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(err.toString(), textAlign: TextAlign.center),
                ),
              ),
              data: (items) {
                _resolveInitialTabIfNeeded(items, chatSummary);
                final summary = AiTaskQueueService.computeSummary(items);
                final pendingItems = items
                    .where((e) =>
                        e.task.status == AiTaskStatus.pendingReview &&
                        e.pendingDrafts.isNotEmpty)
                    .toList();
                final runningItems = items
                    .where((e) => AiTaskStatus.isActive(e.task.status))
                    .toList()
                  ..sort((a, b) {
                    // running 置顶，其余按入队时间正序
                    if (a.task.status == AiTaskStatus.running &&
                        b.task.status != AiTaskStatus.running) {
                      return -1;
                    }
                    if (b.task.status == AiTaskStatus.running &&
                        a.task.status != AiTaskStatus.running) {
                      return 1;
                    }
                    return a.task.createdAt.compareTo(b.task.createdAt);
                  });
                final anomalyItems = items
                    .where((e) => AiTaskStatus.isAnomaly(e.task.status))
                    .toList();
                final doneItems = items
                    .where((e) => AiTaskStatus.isDone(e.task.status))
                    .toList();

                final chatPendingRuns = chatSummary.allTrackedRuns
                    .where((r) =>
                        r.status == AiChatRunStatus.awaitingConfirmation)
                    .toList();
                final chatRunningRuns = chatSummary.allTrackedRuns
                    .where((r) => r.status == AiChatRunStatus.running)
                    .toList();
                final chatAnomalyRuns = chatSummary.allTrackedRuns
                    .where((r) => r.status.isAnomaly)
                    .toList();
                final chatDoneRuns = chatSummary.allTrackedRuns
                    .where((r) => r.status.isDone)
                    .toList();

                final pendingBadgeCount =
                    summary.pendingDraftCount + chatPendingRuns.length;
                final runningBadgeCount =
                    summary.activeCount + chatRunningRuns.length;
                final anomalyBadgeCount =
                    summary.anomalyCount + chatAnomalyRuns.length;
                final doneBadgeCount = doneItems.length + chatDoneRuns.length;

                final selectedPendingDraftIds = <String>{
                  for (final item in pendingItems)
                    for (final d in item.pendingDrafts)
                      if (!_excludedDraftIds.contains(d.id)) d.id,
                };

                final showBatchBar = _tab == AiTaskCenterTab.pending &&
                    selectedPendingDraftIds.length >= 2;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(17, 2, 17, 8),
                      child: BeeCompactTabs<AiTaskCenterTab>(
                        value: _tab,
                        onChanged: (next) => setState(() => _tab = next),
                        items: [
                          BeeSegment(
                            AiTaskCenterTab.pending,
                            pendingBadgeCount > 0
                                ? '${l.aiTaskTabPending} $pendingBadgeCount'
                                : l.aiTaskTabPending,
                          ),
                          BeeSegment(
                            AiTaskCenterTab.running,
                            runningBadgeCount > 0
                                ? '${l.aiTaskTabRunning} $runningBadgeCount'
                                : l.aiTaskTabRunning,
                          ),
                          BeeSegment(
                            AiTaskCenterTab.anomaly,
                            anomalyBadgeCount > 0
                                ? '${l.aiTaskTabAnomaly} $anomalyBadgeCount'
                                : l.aiTaskTabAnomaly,
                          ),
                          BeeSegment(
                            AiTaskCenterTab.done,
                            doneBadgeCount > 0
                                ? '${l.aiTaskTabDone} $doneBadgeCount'
                                : l.aiTaskTabDone,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: switch (_tab) {
                        AiTaskCenterTab.pending => _buildPendingList(
                            context,
                            pendingItems,
                            chatPendingRuns,
                            hideAmounts: hideAmounts,
                            hasBottomBar: showBatchBar,
                          ),
                        AiTaskCenterTab.running => _buildRunningList(
                            context,
                            runningItems,
                            chatRunningRuns,
                            hideAmounts: hideAmounts,
                          ),
                        AiTaskCenterTab.anomaly => _buildAnomalyList(
                            context,
                            anomalyItems,
                            chatAnomalyRuns,
                            hideAmounts: hideAmounts,
                          ),
                        AiTaskCenterTab.done => _buildDoneList(
                            context,
                            doneItems,
                            chatDoneRuns,
                            hideAmounts: hideAmounts,
                          ),
                      },
                    ),
                    if (showBatchBar)
                      _buildBatchConfirmBar(
                        context,
                        pendingItems: pendingItems,
                        selectedDraftIds: selectedPendingDraftIds,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingList(
    BuildContext context,
    List<AiTaskWithDrafts> items,
    List<AiChatRunRecord> chatRuns, {
    required bool hideAmounts,
    required bool hasBottomBar,
  }) {
    final l = AppLocalizations.of(context);
    if (items.isEmpty && chatRuns.isEmpty) {
      final reviewOn = ref.watch(smartBillingReviewBeforeSaveProvider);
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BeeEmptyState(
            title: l.aiTaskEmptyPendingTitle,
            message: reviewOn
                ? l.aiTaskEmptyPendingDescReview
                : l.aiTaskEmptyPendingDescAuto,
          ),
        ),
      );
    }
    final total = chatRuns.length + items.length;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        17,
        4,
        17,
        16 + (hasBottomBar ? 0 : MediaQuery.paddingOf(context).bottom),
      ),
      itemCount: total,
      separatorBuilder: (_, __) => const SizedBox(height: 11),
      itemBuilder: (ctx, i) {
        if (i < chatRuns.length) {
          return _buildChatRunCard(
            ctx,
            chatRuns[i],
            hideAmounts: hideAmounts,
          );
        }
        return _buildPendingCard(ctx, items[i - chatRuns.length]);
      },
    );
  }

  Widget _buildPendingCard(BuildContext context, AiTaskWithDrafts item) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final task = item.task;
    final drafts = item.pendingDrafts;
    final isMulti = drafts.length > 1;
    final selectedIds = drafts
        .where((d) => !_excludedDraftIds.contains(d.id))
        .map((d) => d.id)
        .toSet();

    return BeeSurface(
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildCardHeader(
            context,
            sourceType: task.sourceType,
            providerLabel: task.providerLabel,
            trailing: _formatElapsedAndTime(task.elapsedMs, task.createdAt),
          ),
          if (_hasEvidence(task)) ...[
            const SizedBox(height: 10),
            _buildEvidenceStrip(context, task),
          ],
          const SizedBox(height: 10),
          for (var i = 0; i < drafts.length; i++) ...[
            if (i > 0)
              Divider(
                height: 18,
                thickness: 0.6,
                color: theme.dividerColor,
              ),
            _buildDraftRow(
              context,
              item: item,
              draft: drafts[i],
              isMulti: isMulti,
              selected: !_excludedDraftIds.contains(drafts[i].id),
            ),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, thickness: 0.6, color: theme.dividerColor),
          const SizedBox(height: 10),
          if (isMulti)
            Row(
              children: [
                BeeButton(
                  label: l.aiTaskActionDiscardGroup,
                  kind: BeeButtonKind.quiet,
                  compact: true,
                  onPressed: _busy ? null : () => _discardTask(task.id),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BeeButton(
                    label: l.aiTaskActionConfirmSelected(selectedIds.length),
                    icon: const BeeLineIcon('Check', size: 15),
                    kind: BeeButtonKind.primary,
                    compact: true,
                    onPressed: _busy || selectedIds.isEmpty
                        ? null
                        : () => _confirmTask(task.id, onlyIds: selectedIds),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                BeeButton(
                  label: l.aiTaskActionDiscard,
                  kind: BeeButtonKind.quiet,
                  compact: true,
                  onPressed: _busy ? null : () => _discardTask(task.id),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: BeeButton(
                    label: l.aiTaskActionEdit,
                    icon: const BeeLineIcon('Pencil', size: 14),
                    kind: BeeButtonKind.secondary,
                    compact: true,
                    onPressed: _busy
                        ? null
                        : () => AiTaskEditorLauncher.openDraftInEditor(
                              context,
                              ref,
                              item: item,
                              draft: drafts.first,
                            ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BeeButton(
                    label: l.aiTaskActionConfirm,
                    icon: const BeeLineIcon('Check', size: 15),
                    kind: BeeButtonKind.primary,
                    compact: true,
                    onPressed: _busy
                        ? null
                        : () => _confirmSingleDraft(drafts.first.id),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDraftRow(
    BuildContext context, {
    required AiTaskWithDrafts item,
    required AiRecognitionDraft draft,
    required bool isMulti,
    required bool selected,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final categoryText = draft.categoryName?.isNotEmpty == true
        ? draft.categoryName!
        : (draft.type == 'transfer' ? l.transferTitle : l.aiTaskWarningFallbackCategory);
    final noteText = draft.note?.trim() ?? '';
    final accountText = draft.accountName?.isNotEmpty == true
        ? draft.accountName!
        : l.aiTaskAccountUnmatched;
    final ledgerText = item.task.targetLedgerName.isNotEmpty
        ? translateLedgerName(context, item.task.targetLedgerName)
        : '';
    final timeText = DateFormat('MM-dd HH:mm').format(draft.happenedAt);
    final warnings = draft.warnings;

    return Opacity(
      opacity: selected ? 1.0 : 0.45,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isMulti) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() {
                    if (selected) {
                      _excludedDraftIds.add(draft.id);
                    } else {
                      _excludedDraftIds.remove(draft.id);
                    }
                  }),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected
                          ? theme.colorScheme.primary
                          : Colors.transparent,
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.hintColor,
                        width: 1.5,
                      ),
                    ),
                    child: selected
                        ? Center(
                            child: BeeLineIcon(
                              'Check',
                              size: 13,
                              color: theme.colorScheme.onPrimary,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 9),
              ],
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: cards.soft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: BeeLineIcon(
                    draft.type == 'income'
                        ? 'TrendingUp'
                        : (draft.type == 'transfer'
                            ? 'ArrowLeftRight'
                            : 'ReceiptText'),
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: categoryText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          if (noteText.isNotEmpty)
                            TextSpan(
                              text: '（$noteText）',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w400,
                                color: theme.hintColor,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        accountText,
                        if (ledgerText.isNotEmpty) ledgerText,
                        timeText,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _draftAmount(context, ref, draft),
              if (isMulti) ...[
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: _busy
                      ? null
                      : () => AiTaskEditorLauncher.openDraftInEditor(
                            context,
                            ref,
                            item: item,
                            draft: draft,
                          ),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: cards.soft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(
                      child: BeeLineIcon(
                        'Pencil',
                        size: 14,
                        color: theme.hintColor,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (warnings.isNotEmpty) ...[
            const SizedBox(height: 7),
            Padding(
              padding: EdgeInsets.only(left: isMulti ? 31 : 48),
              child: Wrap(
                spacing: 6,
                runSpacing: 5,
                children: [
                  for (final w in warnings)
                    BeeStatusPill(
                      label: _warningLabel(l, w),
                      tone: w == AiDraftWarning.ledgerMissing
                          ? BeeTone.error
                          : BeeTone.warning,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRunningList(
    BuildContext context,
    List<AiTaskWithDrafts> items,
    List<AiChatRunRecord> chatRuns, {
    required bool hideAmounts,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    if (items.isEmpty && chatRuns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BeeEmptyState(
            title: l.aiTaskEmptyRunningTitle,
            message: l.aiTaskEmptyRunningDesc,
          ),
        ),
      );
    }
    final hasOsKillNote = chatRuns.isNotEmpty;
    final total = chatRuns.length + items.length + (hasOsKillNote ? 1 : 0);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        17,
        4,
        17,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: total,
      separatorBuilder: (_, __) => const SizedBox(height: 11),
      itemBuilder: (ctx, i) {
        if (i < chatRuns.length) {
          return _buildChatRunCard(
            ctx,
            chatRuns[i],
            hideAmounts: hideAmounts,
          );
        }
        final taskIndex = i - chatRuns.length;
        if (hasOsKillNote && taskIndex == items.length) {
          return Padding(
            key: const ValueKey('chat-run-os-kill-note'),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: BeeLineIcon('Info', size: 15, color: theme.hintColor),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.aiChatRunOsKillNote,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.45,
                      color: theme.hintColor,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final task = items[taskIndex].task;
        final isRunning = task.status == AiTaskStatus.running;
        final elapsedSec = isRunning && task.startedAt != null
            ? DateTime.now().difference(task.startedAt!).inSeconds.clamp(0, 9999)
            : 0;
        final mins = (elapsedSec ~/ 60).toString().padLeft(2, '0');
        final secs = (elapsedSec % 60).toString().padLeft(2, '0');
        final stageLabel = isRunning
            ? _stageLabel(l, task.stage)
            : l.aiTaskStageQueued(taskIndex);
        return BeeSurface(
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCardHeader(
                ctx,
                sourceType: task.sourceType,
                providerLabel: task.providerLabel,
                trailing: DateFormat('HH:mm').format(task.createdAt),
              ),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      stageLabel,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isRunning)
                    Text(
                      '$mins:$secs',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.hintColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
              if (isRunning) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(3),
                  backgroundColor: cards.soft,
                ),
              ],
              const SizedBox(height: 8),
              Text(
                isRunning
                    ? (task.landingMode == AiTaskLandingMode.review
                        ? l.aiTaskRunningHintReview
                        : l.aiTaskRunningHintAuto)
                    : l.aiTaskQueueSerialHint,
                style: TextStyle(fontSize: 11.5, color: theme.hintColor),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 0.6, color: theme.dividerColor),
              const SizedBox(height: 10),
              BeeButton(
                label: l.aiTaskActionCancel,
                kind: BeeButtonKind.secondary,
                compact: true,
                onPressed: _busy ? null : () => _cancelTask(task.id),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnomalyList(
    BuildContext context,
    List<AiTaskWithDrafts> items,
    List<AiChatRunRecord> chatRuns, {
    required bool hideAmounts,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (items.isEmpty && chatRuns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BeeEmptyState(
            title: l.aiTaskEmptyAnomalyTitle,
            message: l.aiTaskEmptyAnomalyDesc,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        17,
        4,
        17,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: chatRuns.length + items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 11),
      itemBuilder: (ctx, i) {
        if (i < chatRuns.length) {
          return _buildChatRunCard(
            ctx,
            chatRuns[i],
            hideAmounts: hideAmounts,
          );
        }
        final item = items[i - chatRuns.length];
        final task = item.task;
        final isFailed = task.status == AiTaskStatus.failed;
        final reason = isFailed
            ? (task.errorMessage?.isNotEmpty == true
                ? task.errorMessage!
                : l.autoBillingNotifyRecognizeFailedBody)
            : l.aiTaskNoBillReason;
        return BeeSurface(
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _sourceTag(ctx, task.sourceType),
                  const SizedBox(width: 6),
                  BeeStatusPill(
                    label: isFailed
                        ? l.aiTaskStatusFailedBadge
                        : l.aiTaskStatusNoBillBadge,
                    tone: isFailed ? BeeTone.error : BeeTone.neutral,
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('MM-dd HH:mm').format(task.createdAt),
                    style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildAnomalyBody(ctx, task, reason),
              const SizedBox(height: 10),
              Divider(height: 1, thickness: 0.6, color: theme.dividerColor),
              const SizedBox(height: 10),
              Row(
                children: [
                  BeeButton(
                    label: l.aiTaskActionDelete,
                    kind: BeeButtonKind.quiet,
                    compact: true,
                    onPressed: _busy ? null : () => _deleteTask(task.id),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: BeeButton(
                      label: l.aiTaskActionManualBook,
                      icon: const BeeLineIcon('Pencil', size: 14),
                      kind: BeeButtonKind.secondary,
                      compact: true,
                      onPressed: _busy
                          ? null
                          : () => AiTaskEditorLauncher.openManualBookInEditor(
                                ctx,
                                ref,
                                item: item,
                              ),
                    ),
                  ),
                  if (isFailed) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: BeeButton(
                        label: l.aiTaskActionRetry,
                        icon: const BeeLineIcon('RefreshCw', size: 14),
                        kind: BeeButtonKind.primary,
                        compact: true,
                        onPressed: _busy ? null : () => _retryTask(task.id),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDoneList(
    BuildContext context,
    List<AiTaskWithDrafts> items,
    List<AiChatRunRecord> chatRuns, {
    required bool hideAmounts,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (items.isEmpty && chatRuns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BeeEmptyState(
            title: l.aiTaskEmptyDoneTitle,
            message: l.aiTaskEmptyDoneDesc,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        17,
        4,
        17,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: 1 + chatRuns.length + items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        if (i == 0) {
          return Row(
            children: [
              Expanded(
                child: Text(
                  l.aiTaskDoneRetentionHint,
                  style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _clearDoneHistory,
                child: Text(
                  l.aiTaskActionClearDone,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          );
        }
        final entryIndex = i - 1;
        if (entryIndex < chatRuns.length) {
          return _buildChatRunCard(
            ctx,
            chatRuns[entryIndex],
            hideAmounts: hideAmounts,
          );
        }
        final item = items[entryIndex - chatRuns.length];
        final task = item.task;
        final booked = task.status == AiTaskStatus.confirmed ||
            task.status == AiTaskStatus.autoBooked;
        final confirmedDrafts = booked
            ? item.drafts
                .where((d) => d.confirmedTransactionId != null)
                .toList(growable: false)
            : const <AiRecognitionDraft>[];
        final badgeText = switch (task.status) {
          AiTaskStatus.autoBooked => l.aiTaskStatusAutoBookedBadge,
          AiTaskStatus.confirmed => l.aiTaskStatusConfirmedBadge,
          AiTaskStatus.discarded => l.aiTaskStatusDiscardedBadge,
          _ => l.aiTaskStatusCancelledBadge,
        };
        final badgeTone = booked ? BeeTone.success : BeeTone.neutral;
        final summaryText = confirmedDrafts.isNotEmpty
            ? confirmedDrafts.map((d) {
                final amount = hideAmounts
                    ? '••••'
                    : formatMoneyCompact(d.amount, trimZeros: false);
                return '${_bookedBillLabel(l, d)} · $amount';
              }).join(' / ')
            : badgeText;

        return InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: confirmedDrafts.isEmpty
              ? null
              : () => _openBookedBills(ctx, confirmedDrafts),
          child: BeeSurface(
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _sourceTag(ctx, task.sourceType),
                    const SizedBox(width: 6),
                    BeeStatusPill(label: badgeText, tone: badgeTone),
                    const Spacer(),
                    Text(
                      DateFormat('MM-dd HH:mm').format(task.updatedAt),
                      style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        summaryText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (confirmedDrafts.isNotEmpty)
                      BeeLineIcon('ChevronRight',
                          size: 16, color: theme.hintColor),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openBookedBills(BuildContext context, List<AiRecognitionDraft> bills) {
    if (bills.length == 1) {
      _openBookedBill(context, bills.single);
      return;
    }
    showBeeSheet<void>(
      context,
      title: AppLocalizations.of(context).aiTaskBookedBills(bills.length),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: bills.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, index) => _BookedBillRow(bills[index]),
      ),
    );
  }

  Widget _buildBatchConfirmBar(
    BuildContext context, {
    required List<AiTaskWithDrafts> pendingItems,
    required Set<String> selectedDraftIds,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(17, 8, 17, 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: theme.dividerColor, width: 0.6)),
        ),
        child: BeeSurface(
          padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l.aiTaskBatchSummary(selectedDraftIds.length),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l.aiTaskBatchSub,
                      style: TextStyle(fontSize: 11, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              BeeButton(
                label: l.aiTaskActionConfirmAll,
                icon: const BeeLineIcon('Check', size: 15),
                kind: BeeButtonKind.primary,
                compact: true,
                onPressed: _busy
                    ? null
                    : () => _confirmSelectedAcrossAll(
                          pendingItems,
                          selectedDraftIds,
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(
    BuildContext context, {
    required String sourceType,
    String? providerLabel,
    required String trailing,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        _sourceTag(context, sourceType),
        if (providerLabel != null && providerLabel.isNotEmpty) ...[
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              providerLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: theme.hintColor),
            ),
          ),
        ] else
          const Spacer(),
        const SizedBox(width: 8),
        Text(
          trailing,
          style: TextStyle(fontSize: 11.5, color: theme.hintColor),
        ),
      ],
    );
  }

  Widget _sourceTag(BuildContext context, String sourceType) {
    final l = AppLocalizations.of(context);
    final cards = BeeCardTheme.of(context);
    final theme = Theme.of(context);
    final icon = switch (sourceType) {
      AiTaskSourceType.camera => 'Camera',
      AiTaskSourceType.voice => 'Mic',
      AiTaskSourceType.screenshot => 'ScanLine',
      AiTaskSourceType.share => 'Share2',
      AiTaskSourceType.shortcutText => 'Command',
      _ => 'Image',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: cards.soft,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BeeLineIcon(icon, size: 12, color: theme.hintColor),
          const SizedBox(width: 4),
          Text(
            AiTaskEditorLauncher.sourceLabel(l, sourceType),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  bool _hasEvidence(AiRecognitionTask task) {
    if (AiTaskSourceType.isImageLike(task.sourceType) &&
        task.stagedMediaPath != null &&
        File(task.stagedMediaPath!).existsSync()) {
      return true;
    }
    return task.rawText?.trim().isNotEmpty == true;
  }

  Widget _buildEvidenceStrip(BuildContext context, AiRecognitionTask task) {
    final l = AppLocalizations.of(context);
    final cards = BeeCardTheme.of(context);
    final theme = Theme.of(context);
    final hasImage = AiTaskSourceType.isImageLike(task.sourceType) &&
        task.stagedMediaPath != null &&
        File(task.stagedMediaPath!).existsSync();

    if (hasImage) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => AiTaskEditorLauncher.showOriginalImagePreview(
          context,
          imagePath: task.stagedMediaPath!,
          caption: AiTaskEditorLauncher.sourceLabel(l, task.sourceType),
        ),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: cards.soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.file(
                  File(task.stagedMediaPath!),
                  width: 44,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.aiTaskEvidenceImageTitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.autoAddAttachment
                          ? l.aiTaskEvidenceImageSubtitle
                          : l.aiTaskEvidenceImageNoAttach,
                      style: TextStyle(fontSize: 11, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              BeeLineIcon('ChevronRight', size: 15, color: theme.hintColor),
            ],
          ),
        ),
      );
    }

    final text = task.rawText?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: cards.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '「$text」',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            AiTaskSourceType.isAudio(task.sourceType)
                ? l.aiTaskEvidenceVoiceSubtitle
                : l.aiTaskEvidenceTextSubtitle,
            style: TextStyle(fontSize: 11, color: theme.hintColor),
          ),
        ],
      ),
    );
  }

  Widget _buildAnomalyBody(
    BuildContext context,
    AiRecognitionTask task,
    String reason,
  ) {
    final l = AppLocalizations.of(context);
    final cards = BeeCardTheme.of(context);
    final theme = Theme.of(context);
    final hasImage = AiTaskSourceType.isImageLike(task.sourceType) &&
        task.stagedMediaPath != null &&
        File(task.stagedMediaPath!).existsSync();

    if (hasImage) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => AiTaskEditorLauncher.showOriginalImagePreview(
          context,
          imagePath: task.stagedMediaPath!,
          caption: reason,
        ),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: cards.soft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Image.file(
                  File(task.stagedMediaPath!),
                  width: 44,
                  height: 54,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reason,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.aiTaskEvidenceImageNoAttach,
                      style: TextStyle(fontSize: 11, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              BeeLineIcon('ChevronRight', size: 15, color: theme.hintColor),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (task.rawText?.trim().isNotEmpty == true) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: cards.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '「${task.rawText!.trim()}」',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          reason,
          style: TextStyle(fontSize: 12.5, color: theme.hintColor),
        ),
      ],
    );
  }

  Future<void> _confirmSingleDraft(String draftId) async {
    setState(() => _busy = true);
    try {
      final l = AppLocalizations.of(context);
      final txId =
          await ref.read(aiTaskQueueServiceProvider).confirmDraft(draftId);
      if (!mounted) return;
      if (txId != null) {
        showBeeToast(context, l.aiTaskToastConfirmedCount(1),
            tone: BeeTone.success);
      } else {
        showBeeToast(context, l.aiTaskWarningLedgerMissing,
            tone: BeeTone.warning);
      }
    } catch (e) {
      if (mounted) {
        showBeeToast(context, e.toString(), tone: BeeTone.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmTask(String taskId, {Set<String>? onlyIds}) async {
    setState(() => _busy = true);
    try {
      final l = AppLocalizations.of(context);
      final res = await ref
          .read(aiTaskQueueServiceProvider)
          .confirmTask(taskId, onlyDraftIds: onlyIds);
      if (!mounted) return;
      if (res.skipped > 0) {
        showBeeToast(
            context, l.aiTaskToastConfirmedPartial(res.confirmed, res.skipped),
            tone: BeeTone.warning);
      } else if (res.confirmed > 0) {
        showBeeToast(context, l.aiTaskToastConfirmedCount(res.confirmed),
            tone: BeeTone.success);
      }
    } catch (e) {
      if (mounted) showBeeToast(context, e.toString(), tone: BeeTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmSelectedAcrossAll(
    List<AiTaskWithDrafts> pendingItems,
    Set<String> selectedDraftIds,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showBeeConfirm(
      context,
      title: l.aiTaskConfirmAllDialogTitle,
      message: l.aiTaskConfirmAllDialogBody(selectedDraftIds.length),
      confirmLabel: l.aiTaskActionConfirmAll,
      cancelLabel: l.commonCancel,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final service = ref.read(aiTaskQueueServiceProvider);
      var confirmed = 0;
      var skipped = 0;
      for (final item in pendingItems) {
        final taskSelected = item.pendingDrafts
            .where((d) => selectedDraftIds.contains(d.id))
            .map((d) => d.id)
            .toSet();
        if (taskSelected.isEmpty) continue;
        final res =
            await service.confirmTask(item.task.id, onlyDraftIds: taskSelected);
        confirmed += res.confirmed;
        skipped += res.skipped;
      }
      if (!mounted) return;
      if (skipped > 0) {
        showBeeToast(
            context, l.aiTaskToastConfirmedPartial(confirmed, skipped),
            tone: BeeTone.warning);
      } else if (confirmed > 0) {
        showBeeToast(context, l.aiTaskToastConfirmedCount(confirmed),
            tone: BeeTone.success);
      }
    } catch (e) {
      if (mounted) showBeeToast(context, e.toString(), tone: BeeTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _discardTask(String taskId) async {
    setState(() => _busy = true);
    try {
      await ref.read(aiTaskQueueServiceProvider).discardTask(taskId);
      if (mounted) {
        showBeeToast(context, AppLocalizations.of(context).aiTaskToastDiscarded);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelTask(String taskId) async {
    setState(() => _busy = true);
    try {
      await ref.read(aiTaskQueueServiceProvider).cancelTask(taskId);
      if (mounted) {
        showBeeToast(context, AppLocalizations.of(context).aiTaskToastCancelled);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _retryTask(String taskId) async {
    setState(() => _busy = true);
    try {
      final l = AppLocalizations.of(context);
      final reviewMode = ref.read(smartBillingReviewBeforeSaveProvider);
      final ok = await ref
          .read(aiTaskQueueServiceProvider)
          .retryTask(taskId, reviewBeforeSave: reviewMode);
      if (!mounted) return;
      if (ok) {
        setState(() => _tab = AiTaskCenterTab.running);
        showBeeToast(context, l.aiTaskToastRetried, tone: BeeTone.success);
      } else {
        showBeeToast(context, l.aiTaskToastRetryMediaMissing,
            tone: BeeTone.warning);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteTask(String taskId) async {
    setState(() => _busy = true);
    try {
      await ref.read(aiTaskQueueServiceProvider).deleteTask(taskId);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _buildChatRunCard(
    BuildContext context,
    AiChatRunRecord run, {
    required bool hideAmounts,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ledgerDisplay = (run.ledgerName?.trim().isNotEmpty == true)
        ? translateLedgerName(context, run.ledgerName!)
        : l.aiChatAssistantName;
    final promptText = hideAmounts
        ? l.aiChatRunPrivacySummary(ledgerDisplay)
        : run.userPrompt.trim();
    final modelDisplay = run.isOnDevice
        ? () {
            final cleanModel = AiChatRunManager.stripLegacyLocalModelPrefix(
              run.modelLabel,
              currentLocaleLocalTag: l.aiRouteLocalTag,
            );
            return cleanModel.isEmpty
                ? l.aiRouteLocalTag
                : '${l.aiRouteLocalTag} · $cleanModel';
          }()
        : (run.modelLabel ?? '').trim();
    final subtitleParts = <String>[
      ledgerDisplay,
      if (modelDisplay.isNotEmpty) modelDisplay,
    ];
    final statusLabel = switch (run.status) {
      AiChatRunStatus.running => l.aiChatRunStatusRunning,
      AiChatRunStatus.awaitingConfirmation => l.aiChatRunStatusWait,
      AiChatRunStatus.interrupted => l.aiChatRunStatusInterrupted,
      AiChatRunStatus.failed => l.aiChatRunStatusFailed,
      AiChatRunStatus.completed => l.aiChatRunStatusDone,
      AiChatRunStatus.stopped => l.aiChatRunStatusStopped,
    };
    final statusTone = switch (run.status) {
      AiChatRunStatus.running ||
      AiChatRunStatus.awaitingConfirmation =>
        BeeTone.warning,
      AiChatRunStatus.interrupted ||
      AiChatRunStatus.failed =>
        BeeTone.error,
      AiChatRunStatus.completed => BeeTone.success,
      AiChatRunStatus.stopped => BeeTone.neutral,
    };
    final primaryLabel = switch (run.status) {
      AiChatRunStatus.awaitingConfirmation => l.aiChatRunGoConfirm,
      AiChatRunStatus.completed => l.aiChatRunViewAnswer,
      _ => l.aiChatRunReturnToChat,
    };
    final timestamp = DateFormat('MM-dd HH:mm')
        .format(run.finishedAt ?? run.startedAt);

    return BeeSurface(
      key: ValueKey('chat-run-task-card-${run.runId}'),
      padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BeeLineIcon('MessageSquare', size: 16, color: theme.hintColor),
              const SizedBox(width: 6),
              Text(
                l.aiSceneChat,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BeeStatusPill(
                    label: statusLabel,
                    tone: statusTone,
                    busy: run.status == AiChatRunStatus.running,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                timestamp,
                style: TextStyle(fontSize: 11.5, color: theme.hintColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (promptText.isNotEmpty)
            Text(
              promptText,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          if (subtitleParts.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitleParts.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: theme.hintColor),
            ),
          ],
          const SizedBox(height: 10),
          Divider(height: 1, thickness: 0.6, color: theme.dividerColor),
          const SizedBox(height: 10),
          if (run.status == AiChatRunStatus.running)
            Row(
              children: [
                Expanded(
                  child: BeeButton(
                    key: ValueKey('chat-run-stop-${run.runId}'),
                    label: l.aiChatRunStopAction,
                    kind: BeeButtonKind.secondary,
                    compact: true,
                    onPressed: _busy
                        ? null
                        : () => unawaited(
                              ref
                                  .read(aiChatRunManagerProvider)
                                  .stopRun(run.runId),
                            ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BeeButton(
                    key: ValueKey('chat-run-open-${run.runId}'),
                    label: l.aiChatRunReturnToChat,
                    kind: BeeButtonKind.primary,
                    compact: true,
                    onPressed: () => _openChatForRun(run),
                  ),
                ),
              ],
            )
          else
            BeeButton(
              key: ValueKey('chat-run-open-${run.runId}'),
              label: primaryLabel,
              kind: BeeButtonKind.primary,
              compact: true,
              onPressed: () => _openChatForRun(run),
            ),
        ],
      ),
    );
  }

  void _openChatForRun(AiChatRunRecord run) {
    if (widget.openedFromChat && Navigator.of(context).canPop()) {
      ref.read(pendingAiChatConversationIdProvider.notifier).state =
          run.conversationId;
      if (ref.read(currentLedgerIdProvider) != run.ledgerId) {
        ref.read(currentLedgerIdProvider.notifier).state = run.ledgerId;
      }
      Navigator.of(context).pop();
      return;
    }
    if (ref.read(currentLedgerIdProvider) != run.ledgerId) {
      ref.read(currentLedgerIdProvider.notifier).state = run.ledgerId;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AIChatPage(initialConversationId: run.conversationId),
      ),
    );
  }

  Future<void> _clearDoneHistory() async {
    setState(() => _busy = true);
    try {
      await ref.read(aiTaskQueueServiceProvider).clearHistory();
      await ref.read(aiChatRunManagerProvider).clearCompletedRuns();
      if (mounted) {
        showBeeToast(
            context, AppLocalizations.of(context).aiTaskToastDoneCleared);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _formatElapsedAndTime(int? elapsedMs, DateTime createdAt) {
    final time = DateFormat('MM-dd HH:mm').format(createdAt);
    if (elapsedMs == null || elapsedMs <= 0) return time;
    final sec = (elapsedMs / 1000).toStringAsFixed(1);
    return '${sec}s · $time';
  }

  static String _stageLabel(AppLocalizations l, String? stage) =>
      switch (stage) {
        AiTaskStage.preparing => l.aiTaskStagePreparing,
        AiTaskStage.transcribing => l.aiTaskStageTranscribing,
        AiTaskStage.matching => l.aiTaskStageMatching,
        _ => l.aiTaskStageInferring,
      };

  static String _warningLabel(AppLocalizations l, String code) =>
      switch (code) {
        AiDraftWarning.fallbackCategory => l.aiTaskWarningFallbackCategory,
        AiDraftWarning.missingAccount => l.aiTaskWarningMissingAccount,
        AiDraftWarning.missingRate => l.aiTaskWarningMissingRate,
        AiDraftWarning.possibleDuplicate => l.aiTaskWarningPossibleDuplicate,
        AiDraftWarning.ledgerMissing => l.aiTaskWarningLedgerMissing,
        _ => code,
      };
}

String _bookedBillLabel(AppLocalizations l, AiRecognitionDraft draft) {
  final category = draft.categoryName?.trim() ?? '';
  final label = category.isNotEmpty
      ? category
      : (draft.type == 'transfer'
          ? l.transferTitle
          : l.aiTaskWarningFallbackCategory);
  final note = draft.note?.trim() ?? '';
  return note.isEmpty ? label : '$label（$note）';
}

void _openBookedBill(BuildContext context, AiRecognitionDraft draft) {
  // 在当前路由上方打开详情，返回时保留账单列表和滚动位置。
  Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => TransactionDetailPage(
        transactionId: draft.confirmedTransactionId!,
        ledgerId: draft.ledgerId,
      ),
    ),
  );
}

Widget _draftAmount(
    BuildContext context, WidgetRef ref, AiRecognitionDraft draft,
    {bool hidden = false}) {
  final (sign, color) = switch (draft.type) {
    'income' => ('+', BeeTokens.incomeColor(context, ref)),
    'transfer' => ('', Theme.of(context).colorScheme.onSurface),
    _ => ('-', BeeTokens.expenseColor(context, ref)),
  };
  final currency = draft.currencyCode?.toUpperCase() ?? '';
  final symbol =
      currency.isEmpty || currency == 'CNY' ? '' : getCurrencySymbol(currency);
  return Text(
    hidden
        ? '••••'
        : '$sign$symbol${formatMoneyCompact(draft.amount, trimZeros: false)}',
    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color),
  );
}

class _BookedBillRow extends ConsumerWidget {
  const _BookedBillRow(this.draft);

  final AiRecognitionDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hint = Theme.of(context).hintColor;
    final time = DateFormat('MM-dd HH:mm').format(draft.happenedAt);
    final account = draft.accountName?.trim() ?? '';
    return InkWell(
      onTap: () => _openBookedBill(context, draft),
      child: Container(
        constraints: const BoxConstraints(minHeight: 68),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _bookedBillLabel(l, draft),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$time · ${account.isEmpty ? l.aiTaskAccountUnmatched : account}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: hint),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _draftAmount(context, ref, draft,
                    hidden: ref.watch(hideAmountsProvider)),
              ),
            ),
            const SizedBox(width: 8),
            BeeLineIcon('ChevronRight', size: 16, color: hint),
          ],
        ),
      ),
    );
  }
}
