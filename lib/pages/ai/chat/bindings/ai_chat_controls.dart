import '../widgets/ledger_evidence_sheet.dart';
import '../widgets/ledger_evidence_label.dart';
import '../widgets/agent_financial_answer.dart';
import '../widgets/agent_answer_header.dart';
import '../widgets/agent_write_confirmation.dart';
import '../../../../agent/model/ledger_query_replay.dart';
import '../../../../agent/runtime/agent_execution_settings.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../ai/providers/ai_provider_templates.dart';
import '../../../../services/ai/ai_chat_request_options.dart';
import '../../../../services/ai/ai_chat_run_manager.dart';
import '../../../../services/ai/chat_session_store.dart';
import '../../../../utils/format_utils.dart';
import '../../bindings/ai_scene_picker_sheet.dart';
import '../../task_center/ai_task_center_page.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';
import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart' show AgentPromptSuggestion;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:flutter_agent_ui/flutter_agent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;

import 'package:beecount/pages/ai/chat/widgets/agent_markdown_text.dart';
import 'package:beecount/pages/ai/chat/widgets/bill_card_widget.dart';
import 'package:beecount/pages/ai/chat/bindings/agent_follow_up_questions.dart';
import 'package:beecount/models/assistant_follow_up_metadata.dart';
import 'package:beecount/models/assistant_execution_metadata.dart';
import 'package:beecount/models/assistant_prompt_suggestions.dart';
import 'package:beecount/styles/tokens.dart';
import 'package:beecount/services/billing/post_processor.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/utils/transaction_edit_utils.dart';
import 'package:beecount/pages/ai/ai_settings_page.dart';
import 'package:beecount/pages/ai/ai_provider_manage_page.dart';
import 'package:beecount/pages/ai/providers/bindings/ai_provider_editor.dart'
    show AIProviderGlyph;
import 'package:beecount/pages/ai/agent_assistant_settings_page.dart';
import 'package:beecount/pages/ai/agent_message_visibility.dart';
import 'package:beecount/pages/transaction/transaction_move.dart';
import 'package:beecount/pages/ai/bindings/agent_tool_authorization_dialog.dart';
import 'package:beecount/pages/ai/chat/widgets/agent_chat_shell.dart';
import 'package:beecount/pages/ai/chat/bindings/agent_execution_timeline.dart';
import 'package:beecount/pages/ai/chat/widgets/agent_empty_conversation.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/services/system/logger_service.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:beecount/services/ai/bill_card_info_builder.dart';

/// AI 对话页面
class AIChatControls extends ConsumerStatefulWidget {
  const AIChatControls({
    super.key,
    this.view = const {},
    this.initialConversationId,
  });

  final Map<String, Object?> view;
  final int? initialConversationId;

  @override
  ConsumerState<AIChatControls> createState() => _AIChatControlsState();
}

class _AIChatControlsState extends ConsumerState<AIChatControls>
    with WidgetsBindingObserver, RouteAware {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AIChatService _chatService;
  late final AiChatRunManager _runManager;
  late final RouteObserver<ModalRoute<void>> _routeObserver;
  ModalRoute<dynamic>? _subscribedRoute;
  Animation<double>? _secondaryAnimation;
  bool _routeCoveredByObserver = false;
  int _pushedChildPageCount = 0;
  bool _isConversationAttached = false;
  late final AgentConversationScrollCoordinator _chatScrollCoordinator =
      AgentConversationScrollCoordinator(_scrollController);
  int? _conversationId;
  final FocusNode _inputFocus = FocusNode();
  // A streaming delta rebuilds visible turns. Parse large frozen evidence only
  // once per message revision, with a bounded cache for long conversations.
  final _presentations = <int, _SavedTurn>{};
  _SavedTurn _saved(Message message) {
    final existing = _presentations[message.id];
    if (existing != null && existing.metadata == message.metadata) {
      return existing;
    }
    if (_presentations.length >= 32) {
      _presentations.remove(_presentations.keys.first);
    }
    return _presentations[message.id] =
        _SavedTurn(message.metadata, ref.read(currentLedgerIdProvider));
  }

  bool _switching = false;
  late final ChatSessionStore _sessions;
  AgentExecutionSettings _executionSettings = AgentExecutionSettings();
  bool _speedBannerDismissed = false;
  bool _showScrollToBottom = false; // 是否显示"回到底部"按钮
  bool _followLatest = true;
  bool _isUserScrolling = false;
  bool _isFirstLoad = true; // 是否首次加载
  int? _queryAnchorSource;
  String? _anchoredRunId;
  bool _liveCardPositioned = false;
  int? _pendingResponseMessageId;
  bool _isAuthorizationDialogOpen = false;
  bool _dismissingStaleAuthDialog = false;
  String? _dialogAuthId;

  // Bounded 1-slot cache for the currently streaming run's frozen evidence.
  String? _cachedLiveRunId;
  Map<String, dynamic>? _cachedLiveQueryContext;
  AgentFinancialPresentation? _cachedLivePresentation;

  bool get _isBusy {
    final id = _conversationId;
    if (id == null) return false;
    return _runManager.activeRunForConversation(id) != null;
  }

  @override
  void initState() {
    super.initState();
    // Cache services while [ref] is valid. Calling ref.read during dispose is
    // invalid because Riverpod may already have detached this element.
    _chatService = ref.read(aiChatServiceProvider);
    _runManager = ref.read(aiChatRunManagerProvider);
    _routeObserver = ref.read(aiChatRouteObserverProvider);
    WidgetsBinding.instance.addObserver(this);
    _sessions = ChatSessionStore(ref.read(databaseProvider));
    unawaited(_loadExecutionSettings());
    unawaited(_initConversation());
    _scrollController.addListener(_handleScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _subscribedRoute) {
      _unsubscribeRoute();
      _subscribedRoute = route;
      if (route != null) {
        _routeObserver.subscribe(this, route);
        _secondaryAnimation = route.secondaryAnimation;
        _secondaryAnimation?.addStatusListener(_handleSecondaryAnimationStatus);
      }
    }
    // Subscribe to TickerMode so opaque covering routes update visibility even
    // when a RouteObserver is not attached to the enclosing Navigator.
    TickerMode.of(context);
    _syncRouteAttachment();
  }

  void _unsubscribeRoute() {
    if (_subscribedRoute != null) {
      _routeObserver.unsubscribe(this);
      _subscribedRoute = null;
    }
    _secondaryAnimation?.removeStatusListener(_handleSecondaryAnimationStatus);
    _secondaryAnimation = null;
  }

  bool get _isRouteCovered {
    if (_routeCoveredByObserver) return true;
    if (_pushedChildPageCount > 0) return true;
    final secStatus = _secondaryAnimation?.status;
    if (secStatus == AnimationStatus.forward ||
        secStatus == AnimationStatus.completed) {
      return true;
    }
    if (mounted && !TickerMode.of(context)) {
      return true;
    }
    return false;
  }

  void _handleSecondaryAnimationStatus(AnimationStatus status) {
    if (!mounted) return;
    final wasAttached = _isConversationAttached;
    _syncRouteAttachment();
    if (!wasAttached && !_isRouteCovered) {
      unawaited(_consumePendingConversationId());
      _schedulePendingAuthorizationCheck();
    }
  }

  @override
  void didPushNext() {
    if (_isAuthorizationDialogOpen) return;
    _routeCoveredByObserver = true;
    _syncRouteAttachment();
  }

  @override
  void didPopNext() {
    _routeCoveredByObserver = false;
    _syncRouteAttachment();
    unawaited(_consumePendingConversationId());
    _schedulePendingAuthorizationCheck();
  }

  void _syncRouteAttachment() {
    final id = _conversationId;
    if (id == null) return;
    if (_isRouteCovered) {
      if (_isConversationAttached) {
        _isConversationAttached = false;
        _runManager.detachConversation(id);
      }
      return;
    }
    if (!_isConversationAttached) {
      final pendingTarget = ref.read(pendingAiChatConversationIdProvider);
      if (pendingTarget != null && pendingTarget != id) {
        // Switching to a different conversation on return; avoid clearing
        // unread state on the previous conversation before switching.
        return;
      }
      final inBuildPhase = WidgetsBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks;
      if (inBuildPhase) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted ||
              _conversationId != id ||
              _isRouteCovered ||
              _isConversationAttached) {
            return;
          }
          final latestPending = ref.read(pendingAiChatConversationIdProvider);
          if (latestPending != null && latestPending != id) {
            return;
          }
          _isConversationAttached = true;
          _runManager.attachConversation(id);
          unawaited(_consumePendingConversationId());
          _schedulePendingAuthorizationCheck();
        });
      } else {
        _isConversationAttached = true;
        _runManager.attachConversation(id);
      }
    }
  }

  Future<T?> _pushChildPage<T>(Route<T> route) async {
    _pushedChildPageCount++;
    _syncRouteAttachment();
    try {
      return await Navigator.of(context).push(route);
    } finally {
      _pushedChildPageCount = (_pushedChildPageCount - 1).clamp(0, 999);
      if (mounted) {
        _syncRouteAttachment();
        if (!_isRouteCovered) {
          unawaited(_consumePendingConversationId());
          _schedulePendingAuthorizationCheck();
        }
      }
    }
  }

  Future<void> _consumePendingConversationId([int? requested]) async {
    if (!mounted) return;
    final targetId = requested ?? ref.read(pendingAiChatConversationIdProvider);
    if (targetId == null) return;
    if (targetId == _conversationId) {
      if (ref.read(pendingAiChatConversationIdProvider) == targetId) {
        ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
      }
      _syncRouteAttachment();
      _schedulePendingAuthorizationCheck();
      return;
    }
    final ledgerId = ref.read(currentLedgerIdProvider);
    if (await _sessions.belongsToLedger(targetId, ledgerId)) {
      await _sessions.select(ledgerId, targetId);
      if (!mounted) return;
      if (ref.read(pendingAiChatConversationIdProvider) == targetId) {
        ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
      }
      _attachConversation(targetId);
    } else if (mounted) {
      if (ref.read(pendingAiChatConversationIdProvider) == targetId) {
        ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
      }
      _syncRouteAttachment();
    }
  }

  void _schedulePendingAuthorizationCheck() {
    if (!mounted || _isRouteCovered) return;
    final conversationId = _conversationId;
    if (conversationId == null) return;
    final activeRun = _runManager.activeRunForConversation(conversationId);
    _dismissStaleAuthorizationDialogIfNeeded(activeRun);
    final pending = activeRun?.pendingAuthorization;
    final ledgerId = ref.read(currentLedgerIdProvider);
    final matchesLedger =
        pending == null || pending.ledgerId == null || pending.ledgerId == ledgerId;
    if (pending != null &&
        matchesLedger &&
        pending.toolName != 'record_transaction_from_text' &&
        !_isAuthorizationDialogOpen &&
        _dialogAuthId != pending.authorizationId) {
      final runId = activeRun!.runId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_maybeShowToolAuthorizationDialog(runId, pending));
      });
    }
  }

  void _dismissStaleAuthorizationDialogIfNeeded(AiChatRunRecord? activeRun) {
    if (!_isAuthorizationDialogOpen || _dismissingStaleAuthDialog) return;
    final pendingId = activeRun?.pendingAuthorization?.authorizationId;
    if (pendingId != null && pendingId == _dialogAuthId) return;
    final staleAuthId = _dialogAuthId;
    _dismissingStaleAuthDialog = true;
    _dialogAuthId = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isAuthorizationDialogOpen) {
        _dismissingStaleAuthDialog = false;
        return;
      }
      final currentPendingId = _conversationId == null
          ? null
          : _runManager
              .activeRunForConversation(_conversationId!)
              ?.pendingAuthorization
              ?.authorizationId;
      if (staleAuthId != null && currentPendingId == staleAuthId) {
        _dialogAuthId = staleAuthId;
        _dismissingStaleAuthDialog = false;
        return;
      }
      if (ModalRoute.of(context)?.isCurrent != true) {
        unawaited(Navigator.of(context, rootNavigator: true).maybePop());
      } else {
        _dismissingStaleAuthDialog = false;
      }
    });
  }

  Future<void> _loadExecutionSettings() async {
    try {
      final loaded =
          await ref.read(agentExecutionSettingsStoreProvider).read();
      if (mounted) {
        setState(() => _executionSettings = loaded);
      }
    } catch (_) {}
  }

  /// 处理滚动事件
  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    final scrollOffset = position.pixels;
    final maxScroll = position.maxScrollExtent;

    // 列表可滚动 且 距离底部超过50像素时显示按钮
    final shouldShow = maxScroll > 0 && (maxScroll - scrollOffset) > 50;

    if (shouldShow != _showScrollToBottom) {
      setState(() {
        _showScrollToBottom = shouldShow;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // 当应用从后台恢复到前台时，重新验证API配置并核查活跃运行态
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(aiChatTextModelConfiguredProvider);
      _runManager.checkLiveRunsOnResume();
    }
  }

  Future<void> _initConversation() async {
    final ledgerId = ref.read(currentLedgerIdProvider);
    final pendingId = ref.read(pendingAiChatConversationIdProvider);
    final requestedId = pendingId ?? widget.initialConversationId;
    int? resolvedId;
    if (requestedId != null &&
        await _sessions.belongsToLedger(requestedId, ledgerId)) {
      resolvedId = requestedId;
      await _sessions.select(ledgerId, requestedId);
    }
    final id = resolvedId ?? await _sessions.open(ledgerId);
    if (!mounted) return;
    if (pendingId != null &&
        ref.read(pendingAiChatConversationIdProvider) == pendingId) {
      ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
    }
    _attachConversation(id);
  }

  void _attachConversation(int id) {
    if (_conversationId == id) {
      _syncRouteAttachment();
      _schedulePendingAuthorizationCheck();
      return;
    }
    if (_conversationId case final int old) {
      _runManager.saveDraft(old, _inputController.text);
      _runManager.clearNextOverride(old);
      if (_isConversationAttached) {
        _isConversationAttached = false;
        _runManager.detachConversation(old);
      }
    }
    final savedDraft = _runManager.draftFor(id);
    _inputController.value = savedDraft.isEmpty
        ? TextEditingValue.empty
        : TextEditingValue(
            text: savedDraft,
            selection: TextSelection.collapsed(offset: savedDraft.length),
          );
    _chatScrollCoordinator.onUserScroll();
    _presentations.clear();
    _cachedLiveRunId = null;
    _cachedLiveQueryContext = null;
    _cachedLivePresentation = null;
    _anchoredRunId = null;
    _liveCardPositioned = false;
    _dialogAuthId = null;
    setState(() {
      _conversationId = id;
      _queryAnchorSource = null;
      _isFirstLoad = true;
      _followLatest = true;
      _showScrollToBottom = false;
      _pendingResponseMessageId = null;
    });
    if (!_isRouteCovered) {
      _isConversationAttached = true;
      _runManager.attachConversation(id);
    }
    unawaited(_runManager.loadHistoryBoundary(id));
    ref.read(currentConversationIdProvider.notifier).state = id;
    _schedulePendingAuthorizationCheck();
  }

  Future<void> _configureModel() async {
    await _pushChildPage(
      MaterialPageRoute<void>(builder: (_) => const AISettingsPage()),
    );
    if (!mounted) return;
    ref.invalidate(aiChatTextModelConfiguredProvider);
    ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
    ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
    await _loadExecutionSettings();
  }

  Future<void> _openChatSettings() async {
    final ledger = ref.read(currentLedgerIdProvider);
    await _pushChildPage(
      MaterialPageRoute<void>(
        builder: (_) => AgentAssistantSettingsPage(ledgerId: ledger),
      ),
    );
    if (!mounted) return;
    ref.invalidate(aiChatTextModelConfiguredProvider);
    ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
    ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
    await _loadExecutionSettings();
  }

  Future<void> _openTaskCenter({AiTaskCenterTab? initialTab}) async {
    await _pushChildPage(
      MaterialPageRoute<void>(
        builder: (_) => AiTaskCenterPage(
          initialTab: initialTab,
          openedFromChat: true,
        ),
      ),
    );
  }

  void _draftEntry() {
    if (_isBusy) return;
    if (_inputController.text.trim().isEmpty) {
      final text = AppLocalizations.of(context).aiChatStartRecordDraft;
      _inputController.value = TextEditingValue(
          text: text, selection: TextSelection.collapsed(offset: text.length));
    }
    _inputFocus.requestFocus();
  }

  Future<void> _conversationMenu() async {
    final l = AppLocalizations.of(context);
    final ledger = ref.read(currentLedgerIdProvider);
    final selected = await showBeeSheet<String>(context,
        title: l.aiChatNavigation,
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          _menuRow('permissions', l.aiChatSettingsTitle, 'SlidersHorizontal',
              'agent-chat-permissions'),
          _menuRow('tasks', l.aiTaskCenterTitle, 'Inbox', 'agent-chat-tasks'),
          if (!_switching)
            _menuRow(
                'history', l.aiChatHistory, 'History', 'agent-chat-history'),
          if (!_switching)
            _menuRow('new', l.aiChatNew, 'MessageSquare', 'agent-chat-new'),
          _menuRow('ai-settings', l.aiSettingsTitle, 'Sparkles',
              'agent-chat-ai-settings'),
          if (!_switching)
            _menuRow(
                'clear', l.aiChatClearCurrent, 'Trash2', 'agent-chat-clear',
                danger: true),
        ])));
    if (!mounted ||
        selected == null ||
        ledger != ref.read(currentLedgerIdProvider)) {
      return;
    }
    if (selected == 'permissions') {
      await _openChatSettings();
      return;
    }
    if (selected == 'tasks') {
      await _openTaskCenter();
      return;
    }
    if (selected == 'ai-settings') {
      await _configureModel();
      return;
    }
    if (_switching) return;
    if (selected == 'clear') {
      await _showClearHistoryDialog();
      return;
    }
    setState(() => _switching = true);
    try {
      if (selected == 'new') {
        final id = await _sessions.start(ledger, _conversationId!);
        if (mounted) _attachConversation(id);
      } else if (selected == 'history') {
        final rows = await _sessions.history(ledger);
        if (!mounted) return;
        final hidden = ref.read(hideAmountsProvider);
        final id = await showBeeSheet<int>(context,
            title: l.aiChatHistory,
            child: rows.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l.aiChatNoHistory))
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final row = rows[i];
                      final running =
                          _runManager.activeRunForConversation(row.id);
                      final dateText = MaterialLocalizations.of(context)
                          .formatMediumDate(row.updated);
                      final subtitle = running == null
                          ? dateText
                          : '${_runStatusLabel(l, running.status)} · $dateText';
                      return BeeMenuRow(
                          leading: const BeeLineIcon('MessageSquare', size: 19),
                          title: hidden ? l.aiChatHiddenMessage : row.title,
                          subtitle: subtitle,
                          selected: _conversationId == row.id,
                          onTap: () => Navigator.pop(context, row.id));
                    }));
        if (!mounted || id == null) return;
        final ok = await _sessions.select(ledger, id);
        if (ok && mounted) _attachConversation(id);
      }
    } finally {
      if (mounted) setState(() => _switching = false);
    }
  }

  Widget _menuRow(String value, String label, String icon, String key,
          {bool danger = false}) =>
      Builder(
          builder: (ctx) => BeeMenuRow(
              key: ValueKey(key),
              title: label,
              danger: danger,
              leading: BeeLineIcon(icon, size: 19),
              onTap: () => Navigator.pop(ctx, value)));

  AgentFinancialPresentation? _presentationForLiveRun(
    AiChatRunRecord run,
    int ledgerId,
  ) {
    final qc = run.liveQueryContext;
    if (qc == null || qc.isEmpty) return null;
    if (_cachedLiveRunId == run.runId &&
        identical(_cachedLiveQueryContext, qc)) {
      return _cachedLivePresentation;
    }
    _cachedLiveRunId = run.runId;
    _cachedLiveQueryContext = qc;
    _cachedLivePresentation = AgentFinancialPresentation.select(
      LedgerEvidenceSheet.fromQueryContext(qc, ledgerId),
    );
    return _cachedLivePresentation;
  }

  void _syncLiveRunSideEffects(
    AiChatRunRecord? previous,
    AiChatRunRecord? next,
    int ledgerId,
  ) {
    _dismissStaleAuthorizationDialogIfNeeded(next);
    if (next != null) {
      final presentation = _presentationForLiveRun(next, ledgerId);
      if (presentation?.hasDeclaredMetric == true &&
          _anchoredRunId != next.runId &&
          next.sourceMessageId != null &&
          _followLatest &&
          next.continuingMessageId == null) {
        _anchoredRunId = next.runId;
        _followLatest = false;
        _queryAnchorSource = next.sourceMessageId;
        _liveCardPositioned = false;
        _chatScrollCoordinator.onUserScroll();
        if (_scrollController.hasClients &&
            _scrollController.position.isScrollingNotifier.value) {
          _scrollController.jumpTo(_scrollController.position.pixels);
        }
        final sourceId = next.sourceMessageId;
        WidgetsBinding.instance.endOfFrame.then((_) {
          if (mounted &&
              _queryAnchorSource == sourceId &&
              !_liveCardPositioned &&
              _scrollController.hasClients) {
            _scrollController.jumpTo(
              _scrollController.position.maxScrollExtent,
            );
          }
        });
      }

      if (next.streamingText != previous?.streamingText ||
          next.executionSteps.length != previous?.executionSteps.length ||
          next.pendingAuthorization?.authorizationId !=
              previous?.pendingAuthorization?.authorizationId) {
        _scrollToBottomSmooth();
      }

      final pending = next.pendingAuthorization;
      final matchesLedger = pending == null ||
          pending.ledgerId == null ||
          pending.ledgerId == ledgerId;
      if (!_isRouteCovered &&
          pending != null &&
          matchesLedger &&
          pending.toolName != 'record_transaction_from_text' &&
          !_isAuthorizationDialogOpen &&
          _dialogAuthId != pending.authorizationId) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(_maybeShowToolAuthorizationDialog(next.runId, pending));
        });
      }
    } else if (previous != null) {
      // Active run transitioned to terminal.
      final terminal = _runManager.runById(previous.runId);
      if (terminal != null &&
          terminal.persistedMessageId != null &&
          _followLatest) {
        _pendingResponseMessageId = terminal.persistedMessageId;
        _chatScrollCoordinator.request();
      }
    }
  }

  Future<void> _maybeShowToolAuthorizationDialog(
    String runId,
    AgentToolAuthorizationRequest request,
  ) async {
    if (!mounted ||
        _isRouteCovered ||
        _isAuthorizationDialogOpen ||
        _dialogAuthId == request.authorizationId) {
      return;
    }
    final current = _runManager.runById(runId);
    if (current == null ||
        current.conversationId != _conversationId ||
        current.pendingAuthorization?.authorizationId !=
            request.authorizationId) {
      return;
    }
    final currentLedgerId = ref.read(currentLedgerIdProvider);
    if (request.ledgerId != null && request.ledgerId != currentLedgerId) {
      return;
    }
    _isAuthorizationDialogOpen = true;
    _dismissingStaleAuthDialog = false;
    _dialogAuthId = request.authorizationId;
    try {
      final choice = await AgentToolAuthorizationDialog.show(
        context: context,
        request: request,
      );
      if (!mounted) {
        // If page popped before user decided, leave pendingAuthorization
        // pending in AiChatRunManager rather than denying.
        return;
      }
      if (_dismissingStaleAuthDialog) {
        return;
      }
      final resolved = _runManager.resolveAuthorization(
        runId,
        choice,
        currentLedgerId: ref.read(currentLedgerIdProvider),
      );
      if (!resolved) {
        _dialogAuthId = null;
      }
    } finally {
      _isAuthorizationDialogOpen = false;
      if (_dismissingStaleAuthDialog || !mounted) {
        _dialogAuthId = null;
      }
      _dismissingStaleAuthDialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledgerId = ref.watch(currentLedgerIdProvider);
    ref.listen<int>(aiCapabilityBindingRefreshProvider, (prev, next) {
      if (prev != next) {
        unawaited(_loadExecutionSettings());
      }
    });
    ref.listen<int?>(pendingAiChatConversationIdProvider, (_, next) {
      if (next == null) return;
      unawaited(_consumePendingConversationId(next));
    });

    if (_conversationId == null) {
      return V4PageScaffold(
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final conversationId = _conversationId!;
    ref.listen<AiChatRunRecord?>(
      aiChatRunForConversationProvider(conversationId),
      (previous, next) => _syncLiveRunSideEffects(previous, next, ledgerId),
    );

    final activeRun =
        ref.watch(aiChatRunForConversationProvider(conversationId));
    final latestRun =
        ref.watch(aiChatLatestRunForConversationProvider(conversationId));
    final oneOffOverride = ref.watch(
      aiChatRunManagerProvider.select((m) => m.nextOverrideFor(conversationId)),
    );
    final isBusy = activeRun != null;

    _dismissStaleAuthorizationDialogIfNeeded(activeRun);

    // If we just opened/re-entered a conversation that already has a pending
    // non-write authorization waiting, present the dialog now.
    final pendingAuth = activeRun?.pendingAuthorization;
    final pendingMatchesLedger = pendingAuth == null ||
        pendingAuth.ledgerId == null ||
        pendingAuth.ledgerId == ledgerId;
    if (!_isRouteCovered &&
        pendingAuth != null &&
        pendingMatchesLedger &&
        pendingAuth.toolName != 'record_transaction_from_text' &&
        !_isAuthorizationDialogOpen &&
        _dialogAuthId != pendingAuth.authorizationId) {
      final runId = activeRun!.runId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_maybeShowToolAuthorizationDialog(runId, pendingAuth));
      });
    }

    final messagesAsync = ref.watch(messagesProvider(conversationId));
    final configured = ref.watch(aiChatTextModelConfiguredProvider).valueOrNull;
    final resolvedChatSelection = ref
        .watch(aiResolvedSceneSelectionProvider(AICapabilityType.chat))
        .valueOrNull;
    final legacyUnavailable =
        resolvedChatSelection?.isLegacyUnavailable == true;
    final local = configured == false &&
        (resolvedChatSelection?.isOnDevice == true ||
            ref
                    .watch(aiCapabilityBindingProvider)
                    .valueOrNull
                    ?.providerIdFor(AICapabilityType.chat) ==
                AIServiceProviderConfig.onDeviceId);

    final l10n = AppLocalizations.of(context);
    final name = ref.watch(currentLedgerProvider).valueOrNull?.name;
    return AgentChatShell(
      title: l10n.aiChatAssistantName,
      backTooltip: l10n.commonBack,
      ledgerName: name == null ? null : translateLedgerName(context, name),
      moreLabel: l10n.aiChatNavigation,
      onBack: () => Navigator.of(context).maybePop(),
      onMore: _conversationMenu,
      child: Column(
        children: [
          // API配置警告横幅
          if ((configured == false || legacyUnavailable) &&
              messagesAsync.valueOrNull?.isNotEmpty == true)
            BeeConversationNotice(
                label: legacyUnavailable
                    ? l10n.aiProviderLegacyBannerTitle
                    : local
                        ? l10n.aiOnDeviceRecovery
                        : l10n.aiChatConfigWarning,
                actionLabel: legacyUnavailable
                    ? l10n.aiProviderLegacyChooseOther
                    : l10n.aiChatGoToSettings,
                onAction: _configureModel),

          // 消息列表
          Expanded(
            child: Stack(
              children: [
                messagesAsync.when(
                  skipLoadingOnReload: true,
                  data: (messages) {
                    AiChatRunRecord? liveRun;
                    if (activeRun != null) {
                      liveRun = activeRun;
                    } else if (latestRun != null) {
                      final persistedAlreadyInList =
                          latestRun.persistedMessageId != null &&
                              messages.any(
                                (m) => m.id == latestRun.persistedMessageId,
                              );
                      if (latestRun.liveResponse != null &&
                          !persistedAlreadyInList) {
                        liveRun = latestRun;
                      } else if (latestRun.status != AiChatRunStatus.completed &&
                          latestRun.persistedMessageId == null) {
                        liveRun = latestRun;
                      }
                    }

                    final continuingId = liveRun?.continuingMessageId;
                    final displayMessages =
                        AgentMessageVisibility.forLiveResponse(
                      messages,
                      liveResponse:
                          continuingId == null ? liveRun?.liveResponse : null,
                      persistedMessageId: liveRun?.persistedMessageId,
                    );
                    final pendingResponseId = _pendingResponseMessageId;
                    if (pendingResponseId != null &&
                        displayMessages.any(
                          (message) => message.id == pendingResponseId,
                        )) {
                      _pendingResponseMessageId = null;
                      _chatScrollCoordinator.onContentLaidOut(
                        targetReady: true,
                      );
                    }
                    // 首次加载完成且有消息时，自动滚动到底部
                    if (_isFirstLoad &&
                        (displayMessages.isNotEmpty || liveRun != null)) {
                      _isFirstLoad = false;
                      if (_queryAnchorSource == null) {
                        _chatScrollCoordinator.requestInitialPositioning();
                      }
                    }

                    if (displayMessages.isEmpty && liveRun == null) {
                      return AgentEmptyConversation(
                          view: widget.view,
                          onPrompt: _sendMessageText,
                          onConfigureModel: _configureModel,
                          onRecord: _draftEntry);
                    }

                    return NotificationListener<ScrollMetricsNotification>(
                      onNotification: (notification) {
                        _chatScrollCoordinator.onScrollMetricsChanged();
                        if (notification.depth == 0 && !_followLatest) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) _handleScroll();
                          });
                        }
                        return false;
                      },
                      child: NotificationListener<ScrollNotification>(
                          onNotification: (notification) {
                            if (notification.depth != 0) return false;
                            if (notification is ScrollStartNotification &&
                                notification.dragDetails != null) {
                              _isUserScrolling = true;
                              _queryAnchorSource = null;
                              _followLatest = false;
                              _chatScrollCoordinator.onUserScroll();
                            }
                            if (notification is ScrollEndNotification &&
                                _isUserScrolling) {
                              _isUserScrolling = false;
                              _followLatest = _scrollController.hasClients &&
                                  _scrollController.position.extentAfter <= 50;
                            }
                            return false;
                          },
                          child: ListView.builder(
                            key: ValueKey('conversation-$conversationId'),
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 17,
                              vertical: 8,
                            ),
                            itemCount: displayMessages.length +
                                (liveRun != null && continuingId == null
                                    ? 1
                                    : 0),
                            itemBuilder: (context, index) {
                              if (index == displayMessages.length) {
                                return _buildLiveRunBubble(liveRun!, ledgerId);
                              }
                              final message = displayMessages[index];
                              if (liveRun != null &&
                                  message.id == continuingId) {
                                return _buildLiveRunBubble(liveRun, ledgerId);
                              }
                              final queries = message.role == 'assistant'
                                  ? _saved(message).queries
                                  : const <Map<String, Object?>>[];
                              final suggestions = !isBusy &&
                                      liveRun == null &&
                                      index == displayMessages.length - 1 &&
                                      message.role == 'assistant' &&
                                      _saved(message).allowsSuggestions &&
                                      (message.messageType == 'text' ||
                                          message.messageType == 'bill_card')
                                  ? AssistantPromptSuggestions.sections(
                                      l10n,
                                      contextual: _saved(message).suggestions,
                                      recentPrompts: displayMessages
                                          .where((row) => row.role == 'user')
                                          .map((row) => row.content)
                                          .toList()
                                          .reversed
                                          .take(12),
                                    )
                                  : (
                                      questions: const <AgentPromptSuggestion>[],
                                      templates: const <AgentPromptSuggestion>[]
                                    );
                              final matchingRun =
                                  latestRun?.persistedMessageId == message.id
                                      ? latestRun
                                      : null;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildMessageBubble(
                                    message,
                                    queries: queries,
                                    source: _originalRequest(
                                        displayMessages, index),
                                    isBusy: isBusy,
                                    matchingRun: matchingRun,
                                  ),
                                  if (suggestions.questions.isNotEmpty ||
                                      suggestions.templates.isNotEmpty)
                                    Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 12),
                                        child: AgentFollowUpQuestions(
                                          key: ValueKey(
                                              'follow-ups-${message.id}'),
                                          compact: true,
                                          suggestions: suggestions.questions,
                                          templates: suggestions.templates,
                                          onSuggestionTap:
                                              _handlePromptSuggestion,
                                        )),
                                ],
                              );
                            },
                          )),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Center(
                    child: Text(l10n.aiChatMessagesLoadFailed(e.toString())),
                  ),
                ),

                // 回到底部按钮
                if (_showScrollToBottom)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Center(
                        child: AgentScrollToLatestButton(
                      key: const ValueKey('agent-scroll-to-latest'),
                      label: l10n.agentScrollToLatest,
                      onPressed: _scrollToBottomWithAnimation,
                    )),
                  ),
              ],
            ),
          ),

          _buildComposerStrip(
            resolvedSelection: resolvedChatSelection,
            oneOffOverride: oneOffOverride,
            isBusy: isBusy,
            configured: configured != false && !legacyUnavailable,
          ),
          _buildInputArea(
            isBusy: isBusy,
            configured: configured != false && !legacyUnavailable,
          ),
        ],
      ),
    );
  }

  Message? _originalRequest(List<Message> messages, int index) {
    final reply = messages[index];
    if (reply.role != 'assistant') return null;
    final metadata = _saved(reply).data;
    final id = metadata['sourceMessageId'] ?? metadata['receiptSourceId'];
    for (var i = index - 1; i >= 0; i--) {
      if (messages[i].role == 'user' && (id == null || id == messages[i].id)) {
        return messages[i];
      }
    }
    return null;
  }

  static Map _readMetadata(String? metadata) {
    try {
      final data = jsonDecode(metadata ?? '{}');
      return data is Map ? data : const {};
    } on FormatException {
      return const {};
    }
  }

  Widget _buildMessageBubble(
    Message message, {
    required List<Map<String, Object?>> queries,
    required Message? source,
    required bool isBusy,
    AiChatRunRecord? matchingRun,
  }) {
    final l = AppLocalizations.of(context);
    final ledger = ref.watch(currentLedgerIdProvider);
    final hidden = ref.watch(hideAmountsProvider);
    if (message.messageType == 'bill_card' && message.metadata != null) {
      final parsed = _parseBillMetadata(message);
      Widget cards;
      if (parsed.bills.length == 1) {
        final bill = parsed.bills.first;
        final txId = parsed.txIds.isNotEmpty ? parsed.txIds.first : null;
        final isUndone = txId != null && parsed.undoneIds.contains(txId);
        cards = GestureDetector(
          onLongPressStart: (details) =>
              _showBillCardMenu(details.globalPosition, message),
          child: BillCardWidget(
            compact: true,
            expectedLedgerId: ref.read(currentLedgerIdProvider),
            billInfo: bill,
            transactionId: txId,
            isUndone: isUndone,
            onUndo: txId != null && !isUndone
                ? () => _handleUndoOne(message.id, txId)
                : null,
            onEdit: txId != null && !isUndone
                ? () => _handleEdit(message.id, txId)
                : null,
            onChangeLedger: txId != null && !isUndone
                ? () => _handleChangeLedger(txId)
                : null,
          ),
        );
      } else {
        cards = _buildMultiBillBubble(message, parsed);
      }
      final note = (jsonDecode(message.metadata!) as Map)['supplementalText'];
      return _answerView(
          activity: _answerHeader(message, source, queries),
          content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                cards,
                if (note is String && note.isNotEmpty) _answerText(note)
              ]));
    }

    if (message.role != 'user') {
      final responseAction = AIResponseAction.values
          .where((v) => v.name == _saved(message).data['action'])
          .firstOrNull;
      final data = _saved(message).data;
      final status = data['replyStatus'];
      final interrupted = message.messageType == 'error' || status == 'stopped';
      final presentation = _saved(message).presentation;
      final retained = interrupted && presentation?.hasDeclaredMetric == true;
      final failedRead = data['queryReadFailed'] == true;
      return _answerView(
        key: ValueKey('agent-answer-${message.id}'),
        activity: _answerHeader(message, source, queries),
        content:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (retained) _financialCard(presentation!, sourceId: source?.id),
          if (interrupted &&
              !retained &&
              !failedRead &&
              data['partialText'] is String)
            _answerText(data['partialText'] as String),
          if (interrupted)
            BeeSurface(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(
                      retained
                          ? l.agentQueryRetained
                          : status == 'stopped'
                              ? l.aiChatStopped
                              : failedRead
                                  ? l.agentQueryReadFailed
                                  : l.aiChatInterrupted,
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  if (!retained &&
                      !(failedRead &&
                          message.content == l.agentQueryReadFailed))
                    _answerText(status == 'stopped'
                        ? l.aiChatRunStoppedNotice
                        : status == 'interrupted'
                            ? l.aiChatRunInterruptedNotice
                            : message.content),
                  if (source != null &&
                      !isBusy &&
                      data['writeRequested'] != true)
                    TextButton.icon(
                        key: ValueKey('agent-retry-${message.id}'),
                        icon: const BeeLineIcon('RotateCcw', size: 16),
                        label: Text(retained
                            ? l.agentQueryResume
                            : failedRead
                                ? l.agentQueryRetry
                                : l.aiChatRunRetryAction),
                        onPressed: () {
                          if (retained) {
                            _sendMessageText(source.content,
                                readOnly: true,
                                continuation: (reply: message, source: source));
                          } else if (matchingRun != null &&
                              matchingRun.canRetry) {
                            _retryRun(matchingRun);
                          } else {
                            _repeat(message, source, queries);
                          }
                        }),
                ]))
          else if (presentation == null)
            GestureDetector(
                onLongPressStart: (details) => _showTextMessageMenu(
                    details.globalPosition, message, false),
                child: _answerText(message.content))
          else
            _financialContent(presentation, message.content,
                sourceId: source?.id,
                key: PageStorageKey('detail-${message.id}'),
                keepLead: data['writeRequested'] == true ||
                    data['continuedExplanation'] == true ||
                    _saved(message).queryContext['limit'] != null),
          if (presentation == null && !interrupted && queries.isNotEmpty)
            BeeMenuRow(
                title: l.agentEvidenceBills,
                leading: const BeeLineIcon('ReceiptText', size: 18),
                onTap: () => LedgerEvidenceSheet.show(context,
                    ledgerId: ledger, queries: queries)),
          if (responseAction != null) _buildResponseAction(responseAction),
        ]),
      );
    }

    return BeeConversationUserMessage(
        child: GestureDetector(
            onLongPressStart: (details) =>
                _showTextMessageMenu(details.globalPosition, message, true),
            child: Text(hidden ? l.aiChatHiddenMessage : message.content,
                style: TextStyle(
                    color: BeeTokens.textPrimary(context),
                    fontSize: 14,
                    height: 1.5))));
  }

  Widget _answerView({Key? key, required Widget content, Widget? activity}) =>
      Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AgentAnswerView(
              key: key,
              content: content,
              activity: activity ?? const AgentAnswerHeader()));

  Widget _answerText(String text) => AgentMarkdownText(
      data: ref.watch(hideAmountsProvider)
          ? AppLocalizations.of(context).aiChatHiddenMessage
          : text,
      style: TextStyle(
          color: BeeTokens.textPrimary(context), fontSize: 14, height: 1.6));

  Widget _financialCard(AgentFinancialPresentation presentation,
          {required int? sourceId, bool live = false}) =>
      Builder(builder: (anchor) {
        if (sourceId != null &&
            _queryAnchorSource == sourceId &&
            (!live || !_liveCardPositioned)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted ||
                !anchor.mounted ||
                !_scrollController.hasClients ||
                _queryAnchorSource != sourceId) {
              return;
            }
            final card = anchor.findRenderObject();
            if (card == null || !card.attached) return;
            final viewport = RenderAbstractViewport.maybeOf(card);
            if (viewport == null) return;
            final position = _scrollController.position;
            final top = viewport.getOffsetToReveal(card, 0).offset;
            final bottom = viewport.getOffsetToReveal(card, 1).offset;
            if (position.pixels > top || position.pixels < bottom) {
              position.jumpTo((top - 8)
                  .clamp(position.minScrollExtent, position.maxScrollExtent));
            }
            if (live) {
              _liveCardPositioned = true;
            } else {
              _queryAnchorSource = null;
            }
          });
        }
        return AgentFinancialAnswer(
            presentation: presentation,
            onEvidence: (scope) => LedgerEvidenceSheet.show(context,
                ledgerId: ref.read(currentLedgerIdProvider), queries: scope));
      });

  Widget _financialContent(AgentFinancialPresentation p, String text,
      {required Key key,
      required int? sourceId,
      bool live = false,
      bool keepLead = false}) {
    final paragraphs = text.trim().split(RegExp(r'\n\s*\n'));
    final showLead = paragraphs.first.isNotEmpty && (!p.isCompact || keepLead);
    final lead = Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: _answerText(paragraphs.first));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (showLead && !p.hasDeclaredMetric) lead,
      _financialCard(p, sourceId: sourceId, live: live),
      if (showLead && p.hasDeclaredMetric) lead,
      if (paragraphs.length > 1 && !ref.watch(hideAmountsProvider))
        ExpansionTile(
            key: key,
            title: Text(AppLocalizations.of(context).aiChatReplyDetails),
            dense: true,
            tilePadding: EdgeInsets.zero,
            shape: const Border(),
            collapsedShape: const Border(),
            children: [
              Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _answerText(paragraphs.skip(1).join('\n\n')))
            ]),
    ]);
  }

  AgentActivityStep? _basis(AgentFinancialPresentation? p, Map queryContext) {
    if (p == null || !p.hasDeclaredMetric) return null;
    final l = AppLocalizations.of(context);
    if (ref.watch(hideAmountsProvider)) {
      return AgentActivityStep(
          title: l.agentQueryBasis, status: AgentActivityStatus.completed);
    }
    final book = queryContext['ledgerName'] ??
        ref.watch(currentLedgerProvider).valueOrNull?.name;
    return AgentActivityStep(
        title: p.countLabel(l),
        status: AgentActivityStatus.completed,
        details: [
          if (book is String)
            '${l.transactionReceiptLedger} · ${translateLedgerName(context, book)}',
          '${l.importFieldDate} · ${p.rangeLabel(context)}',
          [
            p.flowLabel(l),
            ...ledgerEvidenceFilterLabels(context, p.filters,
                accountsEnabled:
                    ref.watch(accountFeatureEnabledProvider).valueOrNull ??
                        true)
          ].join(' · '),
          p.filters['includeExcludedFromStats'] == true
              ? l.agentQueryStatsIncluded
              : l.agentQueryStatsExcluded,
        ]);
  }

  bool _basisExpanded(int? sourceId) =>
      sourceId != null &&
      PageStorage.maybeOf(context)
              ?.readState(context, identifier: 'query-basis-$sourceId') ==
          true;

  void _saveExpansion(int? sourceId, bool value) {
    if (sourceId != null) {
      PageStorage.maybeOf(context)
          ?.writeState(context, value, identifier: 'query-basis-$sourceId');
    }
  }

  Widget _answerHeader(
          Message m, Message? source, List<Map<String, Object?>> queries) =>
      AgentAnswerHeader(
          steps: _saved(m).steps,
          basis: _basis(_saved(m).presentation, _saved(m).queryContext),
          initiallyExpanded: _basisExpanded(source?.id),
          onExpansionChanged: (value) => _saveExpansion(source?.id, value),
          readQuery: queries.isNotEmpty,
          messageId: m.id,
          hideDetails: ref.watch(hideAmountsProvider),
          onMore: () => _answerMenu(m, source, queries));

  List<Map<String, Object?>> _replayFor(
      Message message, List<Map<String, Object?>> queries) {
    final context = _saved(message).data['queryContext'];
    if (context is! Map ||
        context['completeReplay'] != true ||
        context['displayRefs'] is! List ||
        (context['displayRefs'] as List).length != queries.length) {
      return const [];
    }
    return LedgerQueryReplay.definitions(
        queries, ref.read(currentLedgerIdProvider));
  }

  Future<void> _answerMenu(
      Message m, Message? source, List<Map<String, Object?>> queries) async {
    final l = AppLocalizations.of(context);
    final replay = _replayFor(m, queries);
    final canRepeat = !_isBusy &&
        !_switching &&
        source != null &&
        m.messageType != 'bill_card' &&
        _saved(m).data['writeRequested'] != true;
    final action = await showBeeSheet<String>(context,
        title: l.aiChatAnswerActions,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _menuRow(
              'copy', l.aiChatCopyAnswer, 'Copy', 'agent-answer-copy-${m.id}'),
          if (_saved(m).presentation?.isCompact == true &&
              m.messageType == 'text' &&
              !_saved(m).data.containsKey('replyStatus') &&
              !ref.read(hideAmountsProvider))
            _menuRow('text', l.aiChatReplyDetails, 'MessageSquare',
                'agent-answer-full-text'),
          if (canRepeat)
            _menuRow(
                'repeat',
                replay.isEmpty ? l.aiChatAskAgain : l.aiChatRepeatQuery,
                'RefreshCw',
                'agent-answer-repeat'),
        ]));
    if (!mounted) return;
    if (action == 'copy') {
      await _copyMessage(m);
    } else if (action == 'text') {
      await showBeeSheet<void>(context,
          title: l.aiChatReplyDetails,
          child: SingleChildScrollView(
              child: Consumer(
                  builder: (context, ref, _) => AgentMarkdownText(
                      data: ref.watch(hideAmountsProvider)
                          ? l.aiChatHiddenMessage
                          : m.content,
                      style: TextStyle(
                          color: BeeTokens.textPrimary(context),
                          fontSize: 14,
                          height: 1.6)))));
    } else if (action == 'repeat' && canRepeat) {
      await _repeat(m, source, queries);
    }
  }

  Future<void> _repeat(
      Message m, Message source, List<Map<String, Object?>> queries) async {
    if (_isBusy ||
        _switching ||
        m.conversationId != _conversationId ||
        source.conversationId != _conversationId) {
      return;
    }
    final data = _readMetadata(source.metadata);
    final ledger = ref.read(currentLedgerIdProvider);
    if (data['contextLedgerId'] != null && data['contextLedgerId'] != ledger) {
      return;
    }
    await _sendMessageText(source.content,
        readOnly: true,
        review: data['review'] == true,
        viewOverride: data['view'] is Map
            ? Map<String, Object?>.from(data['view'] as Map)
            : const {},
        repeatQueries: _replayFor(m, queries));
  }

  Future<void> _copyMessage(Message m) async {
    final l = AppLocalizations.of(context);
    String text = l.aiChatHiddenMessage;
    if (!ref.read(hideAmountsProvider)) {
      final card = m.role == 'assistant'
          ? AgentFinancialAnswer.copyText(context, _saved(m).queries,
              accountsEnabled:
                  ref.read(accountFeatureEnabledProvider).valueOrNull ?? true)
          : null;
      text = [m.content, if (card != null) card]
          .where((v) => v.isNotEmpty)
          .join('\n\n');
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) showBeeToast(context, l.aiChatCopied, tone: BeeTone.success);
  }

  static String _runStatusLabel(AppLocalizations l, AiChatRunStatus status) =>
      switch (status) {
        AiChatRunStatus.running => l.aiChatRunStatusRunning,
        AiChatRunStatus.awaitingConfirmation => l.aiChatRunStatusWait,
        AiChatRunStatus.completed => l.aiChatRunStatusDone,
        AiChatRunStatus.stopped => l.aiChatRunStatusStopped,
        AiChatRunStatus.interrupted => l.aiChatRunStatusInterrupted,
        AiChatRunStatus.failed => l.aiChatRunStatusFailed,
      };

  static String _effortLabel(AppLocalizations l, AIThinkingEffort effort) =>
      switch (effort) {
        AIThinkingEffort.low => l.aiThinkingEffortLow,
        AIThinkingEffort.high => l.aiThinkingEffortHigh,
        AIThinkingEffort.max => l.aiThinkingEffortMax,
      };

  static String _thinkingLabelForRun(AppLocalizations l, AiChatRunRecord run) {
    if (run.isOnDevice) return '';
    return switch (run.thinkingMode) {
      AgentThinkingMode.off => l.aiThinkingFastLabel,
      AgentThinkingMode.followModel => l.aiThinkingModelDefaultLabel,
      AgentThinkingMode.on => l.aiThinkingActiveLabel,
    };
  }

  Widget _buildLiveRunModelHeader(BuildContext context, AiChatRunRecord run) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final routeTag = run.isOnDevice ? l.aiRouteLocalTag : l.aiRouteCloudTag;
    final cleanLabel = run.isOnDevice
        ? AiChatRunManager.stripLegacyLocalModelPrefix(
            run.modelLabel,
            currentLocaleLocalTag: l.aiRouteLocalTag,
          )
        : (run.modelLabel ?? '').trim();
    final thinkingText = _thinkingLabelForRun(l, run);
    final detailParts = <String>[
      if (cleanLabel.isNotEmpty) cleanLabel,
      if (thinkingText.isNotEmpty) thinkingText,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          BeeStatusPill(
            label: routeTag,
            tone: run.isOnDevice ? BeeTone.success : BeeTone.warning,
            icon: BeeLineIcon(
              run.isOnDevice ? 'Smartphone' : 'Cloud',
              size: 12,
              color: beeToneColor(
                context,
                run.isOnDevice ? BeeTone.success : BeeTone.warning,
              ),
            ),
          ),
          if (detailParts.isNotEmpty) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                detailParts.join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: theme.hintColor),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLiveRunBubble(AiChatRunRecord run, int ledgerId) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hidden = ref.watch(hideAmountsProvider);

    // 1. Inline pending write confirmation card.
    final pending = run.pendingAuthorization;
    if (pending != null && pending.toolName == 'record_transaction_from_text') {
      return _answerView(
        key: const ValueKey('agent-live-answer'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLiveRunModelHeader(context, run),
            AgentWriteConfirmation(
              quote: hidden ? l.aiChatHiddenMessage : run.userPrompt,
              onCancel: () =>
                  _resolveAuthorization(run, AgentToolAuthorizationChoice.deny),
              onConfirm: () => _resolveAuthorization(
                  run, AgentToolAuthorizationChoice.allowOnce),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: BeeLineIcon('ShieldCheck',
                      size: 15, color: theme.hintColor),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.aiChatRunWriteWaitNote,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.hintColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. Completed live response (transitional frame until Drift emits persisted row).
    final response = run.liveResponse;
    if (response != null) {
      return _buildLiveAgentResponse(run, response, ledgerId);
    }

    // 3. Fallback terminal card for stopped / interrupted / failed runs without
    // a persisted SQLite row.
    if (run.isTerminal) {
      final isStopped = run.status == AiChatRunStatus.stopped;
      return _answerView(
        key: const ValueKey('agent-live-answer'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildLiveRunModelHeader(context, run),
            if (run.streamingText.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _answerText(run.streamingText),
              ),
            BeeSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isStopped ? l.aiChatStopped : l.aiChatInterrupted,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 6),
                  _answerText(
                    isStopped
                        ? l.aiChatRunStoppedNotice
                        : l.aiChatRunInterruptedNotice,
                  ),
                  if (run.canRetry)
                    TextButton.icon(
                      key: ValueKey('chat-run-retry-${run.runId}'),
                      icon: const BeeLineIcon('RotateCcw', size: 16),
                      label: Text(l.aiChatRunRetryAction),
                      onPressed: () => _retryRun(run),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 4. Active running / streaming card.
    final p = _presentationForLiveRun(run, ledgerId);
    final hasMetric = p?.hasDeclaredMetric == true;
    final queryContext = run.liveQueryContext ?? const <String, Object?>{};
    return _answerView(
      key: const ValueKey('agent-live-answer'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLiveRunModelHeader(context, run),
          AgentExecutionTimeline(
            key: ValueKey('execution-live-${run.runId}'),
            steps: run.executionSteps,
            isStreaming: true,
            streamingText: hasMetric
                ? null
                : hidden && run.streamingText.isNotEmpty
                    ? l.aiChatHiddenMessage
                    : run.streamingText,
            basis: _basis(p, queryContext),
            initiallyExpanded: _basisExpanded(run.sourceMessageId),
            onExpansionChanged: (value) =>
                _saveExpansion(run.sourceMessageId, value),
            hideDetails: hidden,
            modelPhase: run.modelPhase,
          ),
          if (hasMetric)
            _financialCard(p!, sourceId: run.sourceMessageId, live: true),
          if (hasMetric &&
              (!p!.isCompact || run.continuingMessageId != null) &&
              run.streamingText.isNotEmpty)
            _answerText(run.streamingText),
          const SizedBox(height: 10),
          Text(
            l.aiChatRunBackgroundHint,
            style: TextStyle(
              fontSize: 12,
              color: theme.hintColor,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              BeeButton(
                key: const ValueKey('chat-run-back-home'),
                label: l.aiChatRunBackHome,
                icon: const BeeLineIcon('ChevronLeft', size: 15),
                kind: BeeButtonKind.secondary,
                compact: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              BeeButton(
                key: const ValueKey('chat-run-view-tasks'),
                label: l.aiChatRunViewTasks,
                kind: BeeButtonKind.secondary,
                compact: true,
                onPressed: () =>
                    _openTaskCenter(initialTab: AiTaskCenterTab.running),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The completed answer retains the same full-width list slot while the
  /// database row and bill post-processing finish; no replayed typewriter.
  Widget _buildLiveAgentResponse(
    AiChatRunRecord run,
    AIResponse response,
    int ledgerId,
  ) {
    final p = _presentationForLiveRun(run, ledgerId);
    final queryContext = run.liveQueryContext ?? response.queryContext;
    final interrupted = response.wasStopped || response.type == 'error';
    final activity = AgentAnswerHeader(
        steps: AgentExecutionTimeline.projectSteps(
            AppLocalizations.of(context), run.executionSteps,
            finished: true),
        basis: _basis(p, queryContext),
        initiallyExpanded: _basisExpanded(run.sourceMessageId),
        onExpansionChanged: (value) =>
            _saveExpansion(run.sourceMessageId, value),
        hideDetails: ref.watch(hideAmountsProvider));
    if (response.type == 'bill_card' && response.bills.isNotEmpty) {
      return _answerView(
          activity: activity,
          content:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var index = 0; index < response.bills.length; index++)
              BillCardWidget(
                compact: true,
                expectedLedgerId: ref.read(currentLedgerIdProvider),
                billInfo: response.bills[index],
                transactionId: index < response.transactionIds.length
                    ? response.transactionIds[index]
                    : null,
              ),
            if (response.supplementalText case final String note)
              _answerText(note),
          ]));
    }
    return _answerView(
      activity: activity,
      content:
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (p?.hasDeclaredMetric == true && interrupted) ...[
          _financialCard(p!, sourceId: run.sourceMessageId, live: true),
          Text(AppLocalizations.of(context).agentQueryRetained),
        ] else if (p != null && !interrupted)
          _financialContent(p, response.text,
              sourceId: run.sourceMessageId,
              live: true,
              key: ValueKey('live-detail-${run.runId}'),
              keepLead: run.declinedWrite ||
                  run.continuingMessageId != null ||
                  response.queryContext['limit'] != null)
        else
          _answerText(response.text),
        if (response.action != null) _buildResponseAction(response.action!),
      ]),
    );
  }

  Widget _buildResponseAction(AIResponseAction action) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: TextButton.icon(
        onPressed: switch (action) {
          AIResponseAction.openProviderSettings => _openProviderSettings,
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: const Icon(Icons.settings_outlined, size: 16),
        label: Text(AppLocalizations.of(context).aiProviderManageTitle),
      ),
    );
  }

  void _openProviderSettings() {
    unawaited(
      _pushChildPage(
        MaterialPageRoute<void>(builder: (_) => const AIProviderManagePage()),
      ),
    );
  }

  Widget _buildComposerStrip({
    required ResolvedAIModelSelection? resolvedSelection,
    required AiChatNextMessageOverride? oneOffOverride,
    required bool isBusy,
    required bool configured,
  }) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final effectiveSelection = oneOffOverride?.selection ?? resolvedSelection;
    final isOneOff = oneOffOverride != null;
    final isOnDevice = effectiveSelection?.isOnDevice == true;
    final showSpeedBanner =
        configured && isOnDevice && !isBusy && !_speedBannerDismissed;

    final modelLabel = effectiveSelection?.displayName ?? l.aiSceneChat;
    final thinkingInfo = effectiveSelection == null
        ? null
        : AIProviderTemplates.inferThinkingControl(
            effectiveSelection.provider,
            effectiveSelection.modelId,
          );
    final control = thinkingInfo?.control ?? AIModelThinkingControl.unsupported;
    final supportsThinking = control == AIModelThinkingControl.toggle ||
        control == AIModelThinkingControl.effortLevels;
    final effectiveThinkingMode =
        oneOffOverride?.thinkingMode ?? _executionSettings.thinkingMode;
    final effectiveThinkingEffort =
        oneOffOverride?.thinkingEffort ?? _executionSettings.thinkingEffort;

    final String thinkingIcon;
    final String thinkingLabel;
    if (!supportsThinking) {
      thinkingIcon = 'SlidersHorizontal';
      thinkingLabel = l.aiChatOnceSettingsLabel;
    } else if (effectiveThinkingMode == AgentThinkingMode.off) {
      thinkingIcon = 'Zap';
      thinkingLabel = l.aiThinkingFastLabel;
    } else if (effectiveThinkingMode == AgentThinkingMode.followModel) {
      thinkingIcon = 'Brain';
      thinkingLabel = l.aiThinkingModelDefaultLabel;
    } else {
      thinkingIcon = 'Brain';
      thinkingLabel = control == AIModelThinkingControl.effortLevels
          ? '${l.aiThinkingActiveLabel} · ${_effortLabel(l, effectiveThinkingEffort)}'
          : l.aiThinkingActiveLabel;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showSpeedBanner)
          Padding(
            key: const ValueKey('chat-speed-banner'),
            padding: const EdgeInsets.fromLTRB(17, 4, 17, 2),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
              decoration: BoxDecoration(
                color: cards.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l.aiChatSpeedBannerText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: theme.hintColor),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('chat-speed-banner-action'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: _openChatSettings,
                    child: Text(
                      l.aiChatSpeedBannerAction,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  InkWell(
                    key: const ValueKey('chat-speed-banner-dismiss'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _speedBannerDismissed = true),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child:
                          BeeLineIcon('X', size: 14, color: theme.hintColor),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          key: const ValueKey('chat-composer-quick-bar'),
          padding: const EdgeInsets.fromLTRB(17, 4, 17, 0),
          child: Row(
            children: [
              Flexible(
                flex: 2,
                child: _ComposerQuickChip(
                  key: const ValueKey('chat-quick-model-chip'),
                  icon: isOnDevice ? 'Smartphone' : 'Cloud',
                  label: '${isOneOff ? l.aiChatOncePrefix : ''}$modelLabel',
                  highlighted: isOneOff,
                  onTap: isBusy
                      ? null
                      : () => _pickOneOffModel(effectiveSelection),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  height: 14,
                  child: VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: theme.dividerColor,
                  ),
                ),
              ),
              Flexible(
                flex: 1,
                child: _ComposerQuickChip(
                  key: const ValueKey('chat-quick-thinking-chip'),
                  icon: thinkingIcon,
                  label: thinkingLabel,
                  highlighted: isOneOff ||
                      (supportsThinking &&
                          effectiveThinkingMode == AgentThinkingMode.on),
                  onTap: isBusy
                      ? null
                      : () => _openOneOffSheet(effectiveSelection),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickOneOffModel(
    ResolvedAIModelSelection? currentSelection,
  ) async {
    final conversationId = _conversationId;
    if (conversationId == null || _isBusy) return;
    final picked = await showAiSceneModelPicker(
      context,
      ref,
      scene: AICapabilityType.chat,
      currentSelection: currentSelection,
      persistSelection: false,
      isOneOff: true,
    );
    if (picked == null || !mounted || _conversationId != conversationId) return;
    final existing = _runManager.nextOverrideFor(conversationId);
    final thinkingInfo = AIProviderTemplates.inferThinkingControl(
      picked.selection.provider,
      picked.selection.modelId,
    );
    final supportsThinking =
        thinkingInfo.control == AIModelThinkingControl.toggle ||
            thinkingInfo.control == AIModelThinkingControl.effortLevels;
    final nextMode = supportsThinking
        ? (existing?.thinkingMode ?? _executionSettings.thinkingMode)
        : AgentThinkingMode.followModel;
    final nextEffort =
        existing?.thinkingEffort ?? _executionSettings.thinkingEffort;
    _runManager.setNextOverride(
      conversationId,
      AiChatNextMessageOverride(
        selection: picked.selection,
        thinkingMode: nextMode,
        thinkingEffort: nextEffort,
        excludePriorHistory: !picked.includeHistory,
      ),
    );
  }

  Future<void> _openOneOffSheet(
    ResolvedAIModelSelection? currentSelection,
  ) async {
    final conversationId = _conversationId;
    if (conversationId == null || _isBusy) return;
    final l = AppLocalizations.of(context);
    final existing = _runManager.nextOverrideFor(conversationId);
    final initialSelection = existing?.selection ??
        currentSelection ??
        await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
    if (!mounted || _conversationId != conversationId) return;

    final result = await showBeeSheet<_OneOffSheetResult>(
      context,
      title: l.aiChatOnceTitle,
      child: _OneOffChatSettingsSheet(
        initialSelection: initialSelection,
        initialThinkingMode:
            existing?.thinkingMode ?? _executionSettings.thinkingMode,
        initialThinkingEffort:
            existing?.thinkingEffort ?? _executionSettings.thinkingEffort,
        initialExcludePriorHistory: existing?.excludePriorHistory ?? false,
      ),
    );
    if (result == null || !mounted || _conversationId != conversationId) return;
    if (result.reset) {
      _runManager.clearNextOverride(conversationId);
    } else if (result.override != null) {
      _runManager.setNextOverride(conversationId, result.override);
    }
  }

  Widget _buildInputArea({
    required bool isBusy,
    required bool configured,
  }) {
    final l = AppLocalizations.of(context);
    return BeeConversationInput(
        controller: _inputController,
        focusNode: _inputFocus,
        hint: configured ? l.aiChatComposerHint : l.aiChatComposerUnconfigured,
        sendLabel: l.v4AIChatSend,
        stopLabel: l.agentRunStop,
        quickActionsLabel: l.aiChatStartQuickActions,
        onQuickActions: () => showAgentQuickActions(context,
            view: widget.view,
            onPrompt: _sendMessageText,
            onRecord: _draftEntry),
        busy: isBusy,
        enabled: !_switching && configured,
        onSend: _sendMessage,
        onStop: _stopCurrentAgentRun);
  }

  void _resolveAuthorization(
    AiChatRunRecord run,
    AgentToolAuthorizationChoice choice,
  ) {
    if (!mounted) return;
    _runManager.resolveAuthorization(
      run.runId,
      choice,
      currentLedgerId: ref.read(currentLedgerIdProvider),
    );
  }

  void _stopCurrentAgentRun() {
    final conversationId = _conversationId;
    if (conversationId == null) return;
    final active = _runManager.activeRunForConversation(conversationId);
    if (active == null) return;
    unawaited(_runManager.stopRun(active.runId));
    if (_isAuthorizationDialogOpen && !_dismissingStaleAuthDialog && mounted) {
      _dismissingStaleAuthDialog = true;
      _dialogAuthId = null;
      if (ModalRoute.of(context)?.isCurrent != true) {
        unawaited(Navigator.of(context, rootNavigator: true).maybePop());
      }
    }
  }

  Future<void> _retryRun(AiChatRunRecord run) async {
    if (!mounted || _isBusy || _switching) return;
    final locale = Localizations.localeOf(context);
    await _runManager.retryRun(
      run.runId,
      languageCode: locale.languageCode,
    );
  }

  Future<void> _showLegacyUnavailableDialog() async {
    final l = AppLocalizations.of(context);
    final goSettings = await showBeeConfirm(
      context,
      title: l.aiProviderLegacyDialogTitle,
      message: l.aiProviderLegacyDialogBody,
      cancelLabel: l.commonCancel,
      confirmLabel: l.aiProviderLegacyChooseOther,
    );
    if (goSettings && mounted) {
      await _configureModel();
    }
  }

  /// Recommended questions use exactly the same visible/persisted text and
  /// Agent execution path as a manually typed question.
  Future<void> _handlePromptSuggestion(AgentPromptSuggestion suggestion) =>
      _sendMessageText(suggestion.prompt, readOnly: true);

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (!mounted || text.isEmpty || _isBusy) return;

    if (_switching || !_inputController.value.composing.isCollapsed) return;
    await _sendMessageText(text, clearInputOnEnqueue: true);
  }

  /// 发送消息文本
  ///
  /// [text] is both the visible user message and the Agent's current request.
  Future<void> _sendMessageText(
    String text, {
    bool readOnly = false,
    bool review = false,
    Map<String, Object?>? viewOverride,
    ({Message reply, Message source})? continuation,
    List<Map<String, Object?>> repeatQueries = const [],
    bool clearInputOnEnqueue = false,
  }) async {
    final trimmed = text.trim();
    if (!mounted ||
        trimmed.isEmpty ||
        _isBusy ||
        _switching ||
        _conversationId == null) {
      return;
    }
    final conversationId = _conversationId!;
    final ledgerId = ref.read(currentLedgerIdProvider);
    final oneOff = _runManager.nextOverrideFor(conversationId);
    final selection = oneOff?.selection ??
        ref
            .read(aiResolvedSceneSelectionProvider(AICapabilityType.chat))
            .valueOrNull ??
        await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
    if (!mounted || _conversationId != conversationId) return;

    if (selection?.isLegacyUnavailable == true) {
      await _showLegacyUnavailableDialog();
      return;
    }
    if (oneOff == null &&
        ref.read(aiChatTextModelConfiguredProvider).valueOrNull == false) {
      await _configureModel();
      return;
    }

    if (continuation != null &&
        (continuation.reply.conversationId != conversationId ||
            continuation.source.conversationId != conversationId ||
            _saved(continuation.reply).data['contextLedgerId'] != ledgerId)) {
      return;
    }

    final settings =
        await ref.read(agentExecutionSettingsStoreProvider).read();
    if (!mounted || _conversationId != conversationId) return;
    _executionSettings = settings;

    final boundary = _runManager.historyBoundaryFor(conversationId);
    final requestOptions = AiChatRequestOptions(
      selection: selection,
      thinkingMode: oneOff?.thinkingMode ?? settings.thinkingMode,
      thinkingEffort: oneOff?.thinkingEffort ?? settings.thinkingEffort,
      contextWindowMode: settings.contextWindowMode,
      generationOptions: settings.generationOptions,
      historyBoundaryMessageId: boundary,
      excludePriorHistory: oneOff?.excludePriorHistory ?? false,
      isOneOff: oneOff != null,
    );

    final chosen = viewOverride ?? widget.view;
    final view =
        chosen['ledgerId'] == ledgerId ? chosen : const <String, Object?>{};
    final currentLocale = Localizations.localeOf(context);
    final ledgerName = ref.read(currentLedgerProvider).valueOrNull?.name;

    if (clearInputOnEnqueue) {
      _inputController.clear();
      _runManager.clearDraft(conversationId);
    }

    setState(() {
      _queryAnchorSource = null;
      _anchoredRunId = null;
      _liveCardPositioned = false;
      _followLatest = continuation == null;
      _isUserScrolling = false;
    });

    try {
      final started = await _runManager.startRun(
        ledgerId: ledgerId,
        conversationId: conversationId,
        text: trimmed,
        ledgerName: ledgerName,
        languageCode: currentLocale.languageCode,
        readOnly: readOnly,
        review: review,
        view: view,
        repeatQueries: repeatQueries,
        continuation: continuation,
        requestOptions: requestOptions,
        l10n: AppLocalizations.of(context),
      );
      if (started == null) {
        if (clearInputOnEnqueue && mounted && _inputController.text.isEmpty) {
          _inputController.value = TextEditingValue(
            text: trimmed,
            selection: TextSelection.collapsed(offset: trimmed.length),
          );
        }
        return;
      }
      if (continuation == null && mounted) {
        _scrollToBottom();
      }
    } catch (e) {
      if (clearInputOnEnqueue && mounted && _inputController.text.isEmpty) {
        _inputController.value = TextEditingValue(
          text: trimmed,
          selection: TextSelection.collapsed(offset: trimmed.length),
        );
      }
      if (mounted) {
        showBeeToast(
            context, '${AppLocalizations.of(context).aiChatSendFailed}: $e',
            tone: BeeTone.error);
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients && mounted && _followLatest) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// 点击按钮时滚动到底部（立即执行）
  Future<void> _scrollToBottomWithAnimation() async {
    _queryAnchorSource = null;
    _followLatest = true;
    _isUserScrolling = false;
    final id = _conversationId;
    if (!_scrollController.hasClients) return;
    await _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut);
    if (mounted && _followLatest && _conversationId == id) {
      // Rows with variable Markdown height may finish layout during the animation.
      _chatScrollCoordinator.requestInitialPositioning();
    }
  }

  /// 平滑滚动到底部（用于打字机效果期间）
  /// 使用 jumpTo 避免频繁调用 animateTo 造成性能问题
  void _scrollToBottomSmooth() {
    if (!_followLatest) return;
    // 使用 postFrameCallback 确保在布局完成后滚动
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && mounted && _followLatest) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  Future<void> _showClearHistoryDialog() async {
    final conversationId = _conversationId;
    if (conversationId == null) return;
    final l = AppLocalizations.of(context);
    final hasActiveRun =
        _runManager.activeRunForConversation(conversationId) != null;
    final confirmed = await showBeeConfirm(context,
        title: l.aiChatClearHistoryDialogTitle,
        message: hasActiveRun
            ? l.aiChatRunClearActiveConfirm
            : l.aiChatClearHistoryDialogContent,
        cancelLabel: l.commonCancel,
        confirmLabel: l.commonConfirm,
        danger: true);
    if (confirmed && mounted) await _clearHistory();
  }

  Future<void> _clearHistory() async {
    final conversationId = _conversationId;
    if (conversationId == null) return;
    await _runManager.cancelRunsForConversation(conversationId);
    final repo = ref.read(repositoryProvider);
    await repo.deleteMessagesByConversation(conversationId);

    if (mounted) {
      showBeeToast(context, AppLocalizations.of(context).aiChatHistoryCleared,
          tone: BeeTone.success);
    }
  }

  /// 撤销单笔(多笔卡片里的某一笔,或单笔卡片)
  Future<void> _handleUndoOne(int messageId, int transactionId) async {
    final db = ref.read(databaseProvider);
    final repo = ref.read(repositoryProvider);
    final ledger = ref.read(currentLedgerIdProvider);
    final conversation = _conversationId;
    final l = AppLocalizations.of(context);
    bool undone;
    try {
      undone = await db.transaction(() async {
        final message = await repo.getMessageById(messageId);
        if (message == null ||
            message.conversationId != conversation ||
            message.metadata == null) {
          return false;
        }
        final parsed = _parseBillMetadata(message);
        if (!parsed.txIds.contains(transactionId) ||
            parsed.undoneIds.contains(transactionId)) {
          return false;
        }
        if (!await _chatService.undoTransaction(transactionId,
            expectedLedgerId: ledger)) {
          return false;
        }
        await repo.updateMessage(message.copyWith(
            metadata: Value(_encodeBillMetadata(parsed.bills, parsed.txIds,
                {...parsed.undoneIds, transactionId},
                existingMetadata: message.metadata))));
        return true;
      });
    } catch (error, stack) {
      logger.error('AIChat', '撤销回执失败', error, stack);
      undone = false;
    }
    if (!mounted) return;
    if (!undone) {
      showBeeToast(context, l.aiChatUndoFailed, tone: BeeTone.error);
      return;
    }
    ref.read(statsRefreshProvider.notifier).state++;
    await PostProcessor.sync(ref, ledgerId: ledger);
    if (mounted) showBeeToast(context, l.aiChatUndone, tone: BeeTone.success);
  }

  Future<void> _handleEdit(int messageId, int transactionId) async {
    try {
      final ledger = ref.read(currentLedgerIdProvider);
      final repo = ref.read(repositoryProvider);

      final transaction = await repo.getTransactionById(transactionId);

      if (transaction == null || transaction.ledgerId != ledger) {
        if (mounted) {
          showBeeToast(
              context, AppLocalizations.of(context).aiChatTransactionNotFound,
              tone: BeeTone.warning);
        }
        return;
      }

      if (mounted) {
        await TransactionEditUtils.editTransaction(
            context, ref, transaction, null);

        // 从编辑页面返回后，无论是否保存，都刷新账单卡片
        if (mounted) {
          logger.info('AIChat',
              '编辑页面返回,刷新账单卡片: messageId=$messageId, txId=$transactionId');
          await _refreshBillCard(messageId, transactionId);
        }
      }
    } catch (e) {
      if (mounted) {
        showBeeToast(
            context, AppLocalizations.of(context).aiChatOpenEditorFailed,
            tone: BeeTone.error);
      }
    }
  }

  /// 刷新账单卡片信息(根据 messageId 定位消息,根据 txId 在多笔里定位行)
  Future<void> _refreshBillCard(int messageId, int transactionId) async {
    try {
      final ledger = ref.read(currentLedgerIdProvider);
      final repo = ref.read(repositoryProvider);
      final message = await repo.getMessageById(messageId);
      if (message == null || message.metadata == null) return;

      final transaction = await repo.getTransactionById(transactionId);
      if (transaction == null || transaction.ledgerId != ledger) return;

      final category = transaction.categoryId == null
          ? null
          : await repo.getCategoryById(transaction.categoryId!);
      final account = transaction.accountId == null
          ? null
          : await repo.getAccount(transaction.accountId!);
      final toAccount = transaction.toAccountId == null
          ? null
          : await repo.getAccount(transaction.toAccountId!);
      final tagsByTransaction = await repo.getTagsForTransactions([
        transactionId,
      ]);
      final updatedBillInfo = buildBillCardInfoFromTransaction(
        amount: transaction.amount,
        time: transaction.happenedAt,
        note: transaction.note,
        category: category?.name,
        transactionType: transaction.type,
        account: account?.name,
        fromAccount: account?.name,
        toAccount: toAccount?.name,
        tags: tagsByTransaction[transactionId]?.map((tag) => tag.name).toList(),
        currency: transaction.currencyCode ?? account?.currency,
        ledgerId: transaction.ledgerId,
      );

      final parsed = _parseBillMetadata(message);
      final idx = parsed.txIds.indexOf(transactionId);
      if (idx < 0 || idx >= parsed.bills.length) {
        logger.warning('AIChat',
            '_refreshBillCard: 在 message $messageId 中找不到 txId=$transactionId');
        return;
      }
      final newBills = List<BillInfo>.from(parsed.bills);
      newBills[idx] = updatedBillInfo;

      await repo.updateMessage(message.copyWith(
        metadata: Value(_encodeBillMetadata(
          newBills,
          parsed.txIds,
          parsed.undoneIds,
          existingMetadata: message.metadata,
        )),
      ));

      logger.info(
          'AIChat', '账单卡片已刷新: messageId=$messageId, txId=$transactionId');
    } catch (e, st) {
      logger.error('AIChat', '刷新账单卡片失败', e, st);
    }
  }

  Future<void> _handleChangeLedger(int transactionId) async {
    final transaction =
        await ref.read(repositoryProvider).getTransactionById(transactionId);
    if (!mounted) return;
    if (transaction == null ||
        transaction.ledgerId != ref.read(currentLedgerIdProvider)) {
      showBeeToast(
          context, AppLocalizations.of(context).aiChatTransactionNotFound,
          tone: BeeTone.warning);
      return;
    }
    await showTransactionMove(context, ref,
        sourceLedgerId: transaction.ledgerId, transactionIds: {transactionId});
  }

  /// The page owns clipboard and deletion; the shared package owns the menu.
  Future<void> _showTextMessageMenu(
      Offset position, Message message, bool isUser) async {
    final l10n = AppLocalizations.of(context);
    HapticFeedback.mediumImpact();
    final selected =
        await showBeeContextMenu<String>(context, anchor: position, items: [
      BeeMenuAction(
          value: 'copy',
          label: l10n.aiChatCopy,
          icon: const Icon(Icons.copy, size: 20)),
      if (!_isBusy)
        BeeMenuAction(
            value: 'delete',
            label: l10n.commonDelete,
            icon: const Icon(Icons.delete_outline, size: 20),
            danger: true),
    ]);
    if (!mounted) return;
    if (selected == 'copy') {
      await _copyMessage(message);
    } else if (selected == 'delete') {
      await _deleteMessage(message);
    }
  }

  Future<void> _showBillCardMenu(Offset position, Message message) async {
    if (_isBusy) return;
    final l10n = AppLocalizations.of(context);
    HapticFeedback.mediumImpact();
    final selected =
        await showBeeContextMenu<String>(context, anchor: position, items: [
      if (!_isBusy)
        BeeMenuAction(
            value: 'delete',
            label: l10n.commonDelete,
            icon: const Icon(Icons.delete_outline, size: 20),
            danger: true),
    ]);
    if (selected == 'delete' && mounted) await _deleteMessage(message);
  }

  /// 删除单条消息
  Future<void> _deleteMessage(Message message) async {
    final l10n = AppLocalizations.of(context);

    // 确认删除
    final confirmed = await showBeeConfirm(context,
        title: l10n.commonDelete,
        message: l10n.aiChatDeleteMessageConfirm,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.commonDelete,
        danger: true);

    if (confirmed != true) return;

    try {
      final repo = ref.read(repositoryProvider);
      await repo.deleteMessage(message.id);

      if (mounted) {
        showBeeToast(context, l10n.aiChatMessageDeleted, tone: BeeTone.success);
      }
    } catch (e) {
      if (mounted) {
        showBeeToast(context, l10n.commonFailed, tone: BeeTone.error);
      }
    }
  }

  // ============================================================
  // 多笔账单 metadata 编解码
  //
  // 新格式: {"bills":[...], "txIds":[...], "undoneIds":[...]}
  // 老格式: {"billInfo":{...}, "isUndone":bool}  ← 自动转
  //
  // bills.length == txIds.length;undoneIds 是 txIds 的子集。
  // ============================================================

  ({List<BillInfo> bills, List<int> txIds, Set<int> undoneIds})
      _parseBillMetadata(Message m) {
    final raw = jsonDecode(m.metadata!) as Map<String, dynamic>;

    // 新格式
    if (raw['bills'] is List) {
      final bills = (raw['bills'] as List)
          .whereType<Map>()
          .map((j) => BillInfo.fromJson(Map<String, dynamic>.from(j)))
          .toList();
      final txIds =
          ((raw['txIds'] as List?) ?? const []).whereType<int>().toList();
      final undoneIds =
          ((raw['undoneIds'] as List?) ?? const []).whereType<int>().toSet();
      return (bills: bills, txIds: txIds, undoneIds: undoneIds);
    }

    // 老格式
    final billJson = raw['billInfo'] is Map
        ? Map<String, dynamic>.from(raw['billInfo'] as Map)
        : raw;
    final bill = BillInfo.fromJson(billJson);
    final txId = m.transactionId;
    final isUndone = raw['isUndone'] == true;
    return (
      bills: [bill],
      txIds: txId != null ? <int>[txId] : <int>[],
      undoneIds: (isUndone && txId != null) ? <int>{txId} : <int>{},
    );
  }

  String _encodeBillMetadata(
    List<BillInfo> bills,
    List<int> txIds,
    Set<int> undoneIds, {
    String? existingMetadata,
  }) {
    return jsonEncode({
      if (existingMetadata != null)
        ...jsonDecode(existingMetadata) as Map<String, dynamic>,
      'bills': bills.map((b) => b.toJson()).toList(),
      'txIds': txIds,
      'undoneIds': undoneIds.toList(),
    });
  }

  // ============================================================
  // 多笔账单气泡: 直接渲染 N 张 BillCardWidget,无额外汇总/折叠/全部撤销。
  // 每张卡保留单笔已有的 undo/edit/changeLedger。
  // ============================================================

  Widget _buildMultiBillBubble(
    Message message,
    ({List<BillInfo> bills, List<int> txIds, Set<int> undoneIds}) parsed,
  ) {
    final bills = parsed.bills;
    final txIds = parsed.txIds;
    final undoneIds = parsed.undoneIds;

    return GestureDetector(
      onLongPressStart: (details) => _showBillCardMenu(
        details.globalPosition,
        message,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < bills.length; i++)
            Builder(builder: (_) {
              final txId = i < txIds.length ? txIds[i] : null;
              final isUndone = txId != null && undoneIds.contains(txId);
              return BillCardWidget(
                compact: true,
                expectedLedgerId: ref.read(currentLedgerIdProvider),
                billInfo: bills[i],
                transactionId: txId,
                isUndone: isUndone,
                onUndo: txId != null && !isUndone
                    ? () => _handleUndoOne(message.id, txId)
                    : null,
                onEdit: txId != null && !isUndone
                    ? () => _handleEdit(message.id, txId)
                    : null,
                onChangeLedger: txId != null && !isUndone
                    ? () => _handleChangeLedger(txId)
                    : null,
              );
            }),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _unsubscribeRoute();
    WidgetsBinding.instance.removeObserver(this);
    if (_conversationId case final int id) {
      _runManager.saveDraft(id, _inputController.text);
      if (_isConversationAttached) {
        _isConversationAttached = false;
        _runManager.detachConversation(id);
      }
    }
    _inputFocus.dispose();
    _inputController.dispose();
    _chatScrollCoordinator.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class _ComposerQuickChip extends StatelessWidget {
  const _ComposerQuickChip({
    super.key,
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final color = highlighted
        ? Color.lerp(theme.colorScheme.primary, theme.colorScheme.onSurface, .35)
        : theme.colorScheme.onSurfaceVariant;
    return Material(
      color: highlighted
          ? theme.colorScheme.primary.withValues(alpha: 0.12)
          : cards.soft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BeeLineIcon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              BeeLineIcon('ChevronDown', size: 13, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _OneOffSheetResult {
  const _OneOffSheetResult({this.override, this.reset = false});
  final AiChatNextMessageOverride? override;
  final bool reset;
}

class _OneOffChatSettingsSheet extends ConsumerStatefulWidget {
  const _OneOffChatSettingsSheet({
    required this.initialSelection,
    required this.initialThinkingMode,
    required this.initialThinkingEffort,
    required this.initialExcludePriorHistory,
  });

  final ResolvedAIModelSelection? initialSelection;
  final AgentThinkingMode initialThinkingMode;
  final AIThinkingEffort initialThinkingEffort;
  final bool initialExcludePriorHistory;

  @override
  ConsumerState<_OneOffChatSettingsSheet> createState() =>
      _OneOffChatSettingsSheetState();
}

class _OneOffChatSettingsSheetState
    extends ConsumerState<_OneOffChatSettingsSheet> {
  late ResolvedAIModelSelection? _selection = widget.initialSelection;
  late AgentThinkingMode _thinkingMode = widget.initialThinkingMode;
  late AIThinkingEffort _thinkingEffort = widget.initialThinkingEffort;
  late bool _excludePriorHistory = widget.initialExcludePriorHistory;

  Future<void> _pickModel() async {
    final picked = await showAiSceneModelPicker(
      context,
      ref,
      scene: AICapabilityType.chat,
      currentSelection: _selection,
      persistSelection: false,
      isOneOff: true,
    );
    if (picked == null || !mounted) return;
    final info = AIProviderTemplates.inferThinkingControl(
      picked.selection.provider,
      picked.selection.modelId,
    );
    final supports = info.control == AIModelThinkingControl.toggle ||
        info.control == AIModelThinkingControl.effortLevels;
    setState(() {
      _selection = picked.selection;
      _excludePriorHistory = !picked.includeHistory;
      if (!supports) {
        _thinkingMode = AgentThinkingMode.followModel;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final sel = _selection;
    final info = sel == null
        ? null
        : AIProviderTemplates.inferThinkingControl(sel.provider, sel.modelId);
    final control = info?.control ?? AIModelThinkingControl.unsupported;
    final supportsToggle = control == AIModelThinkingControl.toggle ||
        control == AIModelThinkingControl.effortLevels;
    final efforts = info != null && info.efforts.isNotEmpty
        ? info.efforts
        : const <AIThinkingEffort>[
            AIThinkingEffort.low,
            AIThinkingEffort.high,
            AIThinkingEffort.max,
          ];
    final effectiveEffort =
        efforts.contains(_thinkingEffort) ? _thinkingEffort : efforts.first;

    final modeDesc = switch (_thinkingMode) {
      AgentThinkingMode.off => l.aiThinkingOffDesc,
      AgentThinkingMode.followModel => l.aiThinkingFollowDesc,
      AgentThinkingMode.on => l.aiThinkingOnDesc,
    };

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BeeLineIcon('Zap', size: 15, color: theme.hintColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.aiChatOnceNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: BeeMenuRow(
              key: const ValueKey('chat-once-pick-model'),
              leading: sel != null && !sel.isOnDevice
                  ? AIProviderGlyph(config: sel.provider, size: 28)
                  : BeeLineIcon(
                      sel?.isOnDevice == true ? 'Smartphone' : 'Cloud',
                      size: 20,
                    ),
              title: sel?.displayName ?? l.aiSceneChat,
              subtitle: sel == null
                  ? l.aiSceneManageProvidersAction
                  : (sel.isOnDevice
                      ? l.aiChatLocalSlowSubtitle
                      : '${sel.provider.name} · ${l.aiRouteCloudTag}'),
              trailing: const BeeLineIcon('ChevronRight', size: 16),
              onTap: _pickModel,
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              l.aiThinkingTitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (!supportsToggle)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: cards.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                control == AIModelThinkingControl.fixedOn
                    ? l.aiThinkingFixedOnSubtitle
                    : l.aiThinkingUnsupportedSubtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.hintColor,
                  height: 1.45,
                ),
              ),
            )
          else ...[
            BeeCompactTabs<AgentThinkingMode>(
              value: _thinkingMode,
              onChanged: (next) => setState(() => _thinkingMode = next),
              items: [
                BeeSegment(AgentThinkingMode.off, l.aiThinkingOff),
                BeeSegment(
                  AgentThinkingMode.followModel,
                  l.aiThinkingFollowModel,
                ),
                BeeSegment(AgentThinkingMode.on, l.aiThinkingOn),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                modeDesc,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.hintColor,
                  height: 1.45,
                ),
              ),
            ),
            if (_thinkingMode == AgentThinkingMode.on &&
                control == AIModelThinkingControl.effortLevels) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l.aiThinkingEffortTitle,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.hintColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              BeeCompactTabs<AIThinkingEffort>(
                value: effectiveEffort,
                onChanged: (next) => setState(() => _thinkingEffort = next),
                items: [
                  for (final effort in efforts)
                    BeeSegment(
                      effort,
                      _AIChatControlsState._effortLabel(l, effort),
                    ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: BeeButton(
                  key: const ValueKey('chat-once-reset'),
                  label: l.aiChatOnceReset,
                  kind: BeeButtonKind.secondary,
                  onPressed: () => Navigator.pop(
                    context,
                    const _OneOffSheetResult(reset: true),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BeeButton(
                  key: const ValueKey('chat-once-apply'),
                  label: l.aiChatOnceApply,
                  kind: BeeButtonKind.primary,
                  onPressed: sel == null
                      ? null
                      : () => Navigator.pop(
                            context,
                            _OneOffSheetResult(
                              override: AiChatNextMessageOverride(
                                selection: sel,
                                thinkingMode: supportsToggle
                                    ? _thinkingMode
                                    : AgentThinkingMode.followModel,
                                thinkingEffort: effectiveEffort,
                                excludePriorHistory: _excludePriorHistory,
                              ),
                            ),
                          ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

final class _SavedTurn {
  _SavedTurn(this.metadata, this.ledgerId);
  final String? metadata;
  final int ledgerId;
  late final Map data = _AIChatControlsState._readMetadata(metadata);
  late final Map<String, Object?> queryContext =
      data['contextLedgerId'] == ledgerId && data['queryContext'] is Map
          ? Map<String, Object?>.from(data['queryContext'] as Map)
          : const {};
  late final queries =
      LedgerEvidenceSheet.fromQueryContext(queryContext, ledgerId);
  late final presentation = AgentFinancialPresentation.select(queries);
  late final steps = AssistantExecutionMetadata.decode(metadata);
  late final suggestions =
      AssistantFollowUpMetadata.decode(metadata, ledgerId: ledgerId);
  late final allowsSuggestions =
      AssistantFollowUpMetadata.allowsAnalysisTemplates(metadata);
}
