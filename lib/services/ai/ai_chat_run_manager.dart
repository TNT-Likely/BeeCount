import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart' show AgentNativeModelPhase;
import 'package:drift/drift.dart' as d;
import 'package:flutter/foundation.dart';
import 'package:flutter_agent_ui/flutter_agent_ui.dart'
    show AgentActivityStatus, AgentActivityStep;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../agent/memory/agent_memory_repository.dart';
import '../../agent/permission/agent_authorization_gate.dart';
import '../../agent/policy/p0_agent_policy.dart';
import '../../agent/runtime/agent_execution_settings.dart';
import '../../ai/core/bill_info.dart';
import '../../ai/providers/ai_provider_config.dart';
import '../../ai/providers/ai_provider_headers.dart';
import '../../ai/providers/ai_provider_manager.dart';
import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../models/assistant_execution_metadata.dart';
import '../../models/assistant_follow_up_metadata.dart';
import '../../pages/ai/chat/bindings/agent_execution_timeline.dart';
import '../system/logger_service.dart';
import 'agent_app_facade.dart';
import 'ai_chat_request_options.dart';
import 'ai_chat_service.dart';
import 'chat_receipt_store.dart';
import 'chat_session_store.dart';
import 'task_center/ai_task_background_bridge.dart';

export '../../agent/permission/agent_authorization_gate.dart'
    show AgentToolAuthorizationChoice, AgentToolAuthorizationRequest;

/// Alias kept for callers referencing the shorter authorization choice name.
typedef AgentAuthorizationChoice = AgentToolAuthorizationChoice;

typedef AiChatAfterBillPersistedCallback = Future<void> Function(
  int ledgerId,
);

typedef AiChatBackgroundNotifyCallback = Future<void> Function({
  required String runId,
  required int conversationId,
  required int ledgerId,
  required AiChatRunStatus status,
  required String title,
  required String body,
});

enum AiChatRunStatus {
  running,
  awaitingConfirmation,
  completed,
  stopped,
  interrupted,
  failed,
}

extension AiChatRunStatusX on AiChatRunStatus {
  bool get isActive =>
      this == AiChatRunStatus.running ||
      this == AiChatRunStatus.awaitingConfirmation;

  bool get isTerminal => !isActive;

  bool get isAnomaly =>
      this == AiChatRunStatus.interrupted || this == AiChatRunStatus.failed;

  bool get isDone =>
      this == AiChatRunStatus.completed || this == AiChatRunStatus.stopped;

  static AiChatRunStatus fromName(String? value) => switch (value) {
        'running' => AiChatRunStatus.running,
        'awaitingConfirmation' => AiChatRunStatus.awaitingConfirmation,
        'completed' => AiChatRunStatus.completed,
        'stopped' => AiChatRunStatus.stopped,
        'interrupted' => AiChatRunStatus.interrupted,
        'failed' => AiChatRunStatus.failed,
        _ => AiChatRunStatus.interrupted,
      };
}

/// App-scoped immutable snapshot of a single AI Chat execution run.
class AiChatRunRecord {
  const AiChatRunRecord({
    required this.runId,
    this.userId,
    required this.ledgerId,
    this.ledgerName,
    required this.conversationId,
    this.sourceMessageId,
    required this.userPrompt,
    this.modelLabel,
    this.providerId,
    this.modelId,
    this.isOnDevice = false,
    this.thinkingMode = AgentThinkingMode.followModel,
    this.thinkingEffort = AIThinkingEffort.high,
    this.isOneOff = false,
    this.isWriteAttempt = false,
    this.readOnly = false,
    this.review = false,
    this.continuingMessageId,
    this.view = const <String, Object?>{},
    required this.status,
    this.streamingText = '',
    this.modelPhase,
    this.executionSteps = const <AgentExecutionStep>[],
    this.liveQueryContext,
    this.livePresentation,
    this.pendingAuthorization,
    this.declinedWrite = false,
    this.liveResponse,
    this.persistedMessageId,
    this.errorMessage,
    this.unread = false,
    required this.startedAt,
    this.finishedAt,
  });

  // Identity
  final String runId;
  final String? userId;
  final int ledgerId;
  final String? ledgerName;
  final int conversationId;
  final int? sourceMessageId;

  // Request metadata
  final String userPrompt;
  final String? modelLabel;
  final String? providerId;
  final String? modelId;
  final bool isOnDevice;
  final AgentThinkingMode thinkingMode;
  final AIThinkingEffort thinkingEffort;
  final bool isOneOff;
  final bool isWriteAttempt;
  final bool readOnly;
  final bool review;
  final int? continuingMessageId;
  final Map<String, Object?> view;

  // Live / terminal state
  final AiChatRunStatus status;
  final String streamingText;
  final AgentNativeModelPhase? modelPhase;
  final List<AgentExecutionStep> executionSteps;
  final Map<String, dynamic>? liveQueryContext;
  final Map<String, dynamic>? livePresentation;
  final AgentToolAuthorizationRequest? pendingAuthorization;
  final bool declinedWrite;
  final AIResponse? liveResponse;
  final int? persistedMessageId;
  final String? errorMessage;
  final bool unread;

  // Timestamps
  final DateTime startedAt;
  final DateTime? finishedAt;

  bool get isActive => status.isActive;
  bool get isTerminal => status.isTerminal;

  /// Manual retry is allowed ONLY for non-write terminal abnormal/stopped runs.
  bool get canRetry =>
      !isWriteAttempt &&
      (status == AiChatRunStatus.interrupted ||
          status == AiChatRunStatus.failed ||
          status == AiChatRunStatus.stopped);

  AiChatRunRecord copyWith({
    String? userId,
    String? ledgerName,
    int? sourceMessageId,
    String? modelLabel,
    String? providerId,
    String? modelId,
    bool? isOnDevice,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    bool? isOneOff,
    bool? isWriteAttempt,
    bool? readOnly,
    bool? review,
    int? continuingMessageId,
    bool clearContinuingMessageId = false,
    Map<String, Object?>? view,
    AiChatRunStatus? status,
    String? streamingText,
    AgentNativeModelPhase? modelPhase,
    bool clearModelPhase = false,
    List<AgentExecutionStep>? executionSteps,
    Map<String, dynamic>? liveQueryContext,
    bool clearLiveQueryContext = false,
    Map<String, dynamic>? livePresentation,
    bool clearLivePresentation = false,
    AgentToolAuthorizationRequest? pendingAuthorization,
    bool clearPendingAuthorization = false,
    bool? declinedWrite,
    AIResponse? liveResponse,
    bool clearLiveResponse = false,
    int? persistedMessageId,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? unread,
    DateTime? startedAt,
    DateTime? finishedAt,
  }) {
    return AiChatRunRecord(
      runId: runId,
      userId: userId ?? this.userId,
      ledgerId: ledgerId,
      ledgerName: ledgerName ?? this.ledgerName,
      conversationId: conversationId,
      sourceMessageId: sourceMessageId ?? this.sourceMessageId,
      userPrompt: userPrompt,
      modelLabel: modelLabel ?? this.modelLabel,
      providerId: providerId ?? this.providerId,
      modelId: modelId ?? this.modelId,
      isOnDevice: isOnDevice ?? this.isOnDevice,
      thinkingMode: thinkingMode ?? this.thinkingMode,
      thinkingEffort: thinkingEffort ?? this.thinkingEffort,
      isOneOff: isOneOff ?? this.isOneOff,
      isWriteAttempt: isWriteAttempt ?? this.isWriteAttempt,
      readOnly: readOnly ?? this.readOnly,
      review: review ?? this.review,
      continuingMessageId: clearContinuingMessageId
          ? null
          : (continuingMessageId ?? this.continuingMessageId),
      view: view ?? this.view,
      status: status ?? this.status,
      streamingText: streamingText ?? this.streamingText,
      modelPhase: clearModelPhase ? null : (modelPhase ?? this.modelPhase),
      executionSteps: executionSteps ?? this.executionSteps,
      liveQueryContext: clearLiveQueryContext
          ? null
          : (liveQueryContext ?? this.liveQueryContext),
      livePresentation: clearLivePresentation
          ? null
          : (livePresentation ?? this.livePresentation),
      pendingAuthorization: clearPendingAuthorization
          ? null
          : (pendingAuthorization ?? this.pendingAuthorization),
      declinedWrite: declinedWrite ?? this.declinedWrite,
      liveResponse:
          clearLiveResponse ? null : (liveResponse ?? this.liveResponse),
      persistedMessageId: persistedMessageId ?? this.persistedMessageId,
      errorMessage:
          clearErrorMessage ? null : (errorMessage ?? this.errorMessage),
      unread: unread ?? this.unread,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  /// Lightweight device-local crash-recovery snapshot (no API keys, no raw
  /// tool payloads or frozen bill snapshots).
  Map<String, dynamic> toSnapshotJson() {
    final clippedText = streamingText.length > 16000
        ? streamingText.substring(0, 16000)
        : streamingText;
    return {
      'v': 1,
      'runId': runId,
      if (userId != null) 'userId': userId,
      'ledgerId': ledgerId,
      if (ledgerName != null) 'ledgerName': ledgerName,
      'conversationId': conversationId,
      if (sourceMessageId != null) 'sourceMessageId': sourceMessageId,
      'userPrompt': userPrompt,
      if (modelLabel != null) 'modelLabel': modelLabel,
      if (providerId != null) 'providerId': providerId,
      if (modelId != null) 'modelId': modelId,
      'isOnDevice': isOnDevice,
      'thinkingMode': thinkingMode.name,
      'thinkingEffort': thinkingEffort.name,
      'isOneOff': isOneOff,
      'isWriteAttempt': isWriteAttempt,
      'readOnly': readOnly,
      'review': review,
      if (continuingMessageId != null)
        'continuingMessageId': continuingMessageId,
      'status': status.name,
      if (clippedText.isNotEmpty) 'streamingText': clippedText,
      if (persistedMessageId != null) 'persistedMessageId': persistedMessageId,
      if (errorMessage != null) 'errorMessage': errorMessage,
      'unread': unread,
      'startedAt': startedAt.toIso8601String(),
      if (finishedAt != null) 'finishedAt': finishedAt!.toIso8601String(),
    };
  }

  static AiChatRunRecord? fromSnapshotJson(Map<String, dynamic> json) {
    final runId = (json['runId'] as String? ?? '').trim();
    final ledgerId = (json['ledgerId'] as num?)?.toInt();
    final conversationId = (json['conversationId'] as num?)?.toInt();
    if (runId.isEmpty || ledgerId == null || conversationId == null) {
      return null;
    }
    final startedAt = DateTime.tryParse(json['startedAt'] as String? ?? '') ??
        DateTime.now();
    final finishedAt = json['finishedAt'] is String
        ? DateTime.tryParse(json['finishedAt'] as String)
        : null;
    return AiChatRunRecord(
      runId: runId,
      userId: json['userId'] as String?,
      ledgerId: ledgerId,
      ledgerName: json['ledgerName'] as String?,
      conversationId: conversationId,
      sourceMessageId: (json['sourceMessageId'] as num?)?.toInt(),
      userPrompt: json['userPrompt'] as String? ?? '',
      modelLabel: json['modelLabel'] as String?,
      providerId: json['providerId'] as String?,
      modelId: json['modelId'] as String?,
      isOnDevice: json['isOnDevice'] as bool? ?? false,
      thinkingMode: AgentThinkingModeX.fromName(json['thinkingMode'] as String?),
      thinkingEffort:
          AIThinkingEffortX.fromWire(json['thinkingEffort'] as String?),
      isOneOff: json['isOneOff'] as bool? ?? false,
      isWriteAttempt: json['isWriteAttempt'] as bool? ?? false,
      readOnly: json['readOnly'] as bool? ?? false,
      review: json['review'] as bool? ?? false,
      continuingMessageId: (json['continuingMessageId'] as num?)?.toInt(),
      status: AiChatRunStatusX.fromName(json['status'] as String?),
      streamingText: json['streamingText'] as String? ?? '',
      persistedMessageId: (json['persistedMessageId'] as num?)?.toInt(),
      errorMessage: json['errorMessage'] as String?,
      unread: json['unread'] as bool? ?? false,
      startedAt: startedAt,
      finishedAt: finishedAt,
    );
  }
}

/// Aggregated summary of tracked AI Chat runs for Home, Mine, SmartBilling,
/// and Task Center surfaces.
class AiChatRunsSummary {
  const AiChatRunsSummary({
    this.awaitingConfirmationCount = 0,
    this.runningCount = 0,
    this.interruptedCount = 0,
    this.failedCount = 0,
    this.completedUnreadCount = 0,
    this.activeRuns = const <AiChatRunRecord>[],
    this.allTrackedRuns = const <AiChatRunRecord>[],
    this.mostUrgentRun,
    this.hasAttention = false,
  });

  final int awaitingConfirmationCount;
  final int runningCount;
  final int interruptedCount;
  final int failedCount;
  final int completedUnreadCount;
  final List<AiChatRunRecord> activeRuns;
  final List<AiChatRunRecord> allTrackedRuns;
  final AiChatRunRecord? mostUrgentRun;
  final bool hasAttention;

  int get activeCount => awaitingConfirmationCount + runningCount;
  int get anomalyCount => interruptedCount + failedCount;
  bool get hasHomeBanner =>
      awaitingConfirmationCount > 0 ||
      runningCount > 0 ||
      anomalyCount > 0 ||
      completedUnreadCount > 0;

  static const empty = AiChatRunsSummary();
}

/// Global foreground toast event emitted when an AI Chat run reaches a notable
/// state while the user is NOT viewing that conversation.
class AiChatBackgroundToastEvent {
  const AiChatBackgroundToastEvent({
    required this.runId,
    required this.conversationId,
    required this.ledgerId,
    required this.status,
    required this.message,
  });

  final String runId;
  final int conversationId;
  final int ledgerId;
  final AiChatRunStatus status;
  final String message;
}

class _LiveRunContext {
  _LiveRunContext({
    required this.runId,
    required this.ledgerId,
    required this.conversationId,
    required this.sourceMessageId,
    required this.userPrompt,
    required this.readOnly,
    required this.review,
    required this.view,
    this.continuation,
    this.retainedQueryContext,
    this.retainedSteps,
    this.l10n,
  });

  final String runId;
  final int ledgerId;
  final int conversationId;
  final int sourceMessageId;
  final String userPrompt;
  final bool readOnly;
  final bool review;
  final Map<String, Object?> view;
  final ({Message reply, Message source})? continuation;
  final Map<String, Object?>? retainedQueryContext;
  final List<AgentActivityStep>? retainedSteps;
  final AppLocalizations? l10n;

  StreamSubscription<AgentRunEvent>? subscription;
  final Completer<void> streamDone = Completer<void>();
  AIResponse? completedResponse;
  bool stopRequested = false;
  bool discarded = false;
  bool finalized = false;
  Timer? snapshotTimer;
  int charsSinceLastSnapshot = 0;

  void completeStreamDone() {
    if (!streamDone.isCompleted) {
      streamDone.complete();
    }
  }
}

/// App-scoped manager decoupling AI Chat execution lifecycle from `AIChatPage`.
///
/// Guarantees:
/// - Navigating away (`detachConversation`) NEVER cancels running requests.
/// - Only one active run exists per conversation at any time.
/// - Tool authorizations pause cleanly in `awaitingConfirmation` without
///   popping dialogs on other pages and NEVER auto-commit on timeout.
/// - Final SQLite writeback executes widget-free, verifies conversation and
///   ledger still exist, and reuses `ChatReceiptStore` idempotency.
/// - Active run progress is persisted locally (`ai_chat_active_runs_v1`) with
///   throttling for crash/OS-kill recovery; NEVER synced to cloud.
class AiChatRunManager extends ChangeNotifier {
  AiChatRunManager({
    required BeeDatabase db,
    BaseRepository? repository,
    BaseRepository Function()? repositoryResolver,
    AIChatService? chatService,
    AIChatService Function()? chatServiceResolver,
    required AgentMemoryRepository memoryRepository,
    required AgentExecutionSettingsStore executionSettingsStore,
    required AppLocalizations Function() l10nResolver,
    AiTaskBackgroundBridge? backgroundBridge,
    AiChatAfterBillPersistedCallback? onAfterBillPersisted,
    AiChatBackgroundNotifyCallback? onBackgroundNotify,
    bool Function()? isAppInForeground,
    bool Function()? isPrivacyMode,
    String? Function()? currentUserIdResolver,
    Future<void> Function()? ensureCurrentUserResolved,
    Future<ResolvedAIModelSelection?> Function()? chatSelectionResolver,
    String Function()? runIdFactory,
    DateTime Function()? now,
    Future<SharedPreferences> Function()? getPreferences,
    Duration snapshotThrottle = const Duration(milliseconds: 800),
    int snapshotCharThreshold = 120,
  })  : assert(repository != null || repositoryResolver != null,
            'Either repository or repositoryResolver is required'),
        assert(chatService != null || chatServiceResolver != null,
            'Either chatService or chatServiceResolver is required'),
        _db = db,
        _repositoryResolver = repositoryResolver ?? (() => repository!),
        _chatServiceResolver = chatServiceResolver ?? (() => chatService!),
        _memoryRepository = memoryRepository,
        _executionSettingsStore = executionSettingsStore,
        _l10nResolver = l10nResolver,
        _bgBridge = backgroundBridge ?? AiTaskBackgroundBridge(enabled: false),
        _onAfterBillPersisted = onAfterBillPersisted,
        _onBackgroundNotify = onBackgroundNotify,
        _isAppInForeground = isAppInForeground ?? (() => true),
        _isPrivacyMode = isPrivacyMode ?? (() => false),
        _currentUserIdResolver = currentUserIdResolver,
        _ensureCurrentUserResolved = ensureCurrentUserResolved,
        _chatSelectionResolver = chatSelectionResolver ??
            (() => AIProviderManager.resolveSceneSelection(
                  AICapabilityType.chat,
                )),
        _runIdFactory = runIdFactory ?? const Uuid().v4,
        _now = now ?? DateTime.now,
        _getPreferences = getPreferences ?? SharedPreferences.getInstance,
        _snapshotThrottle = snapshotThrottle,
        _snapshotCharThreshold = snapshotCharThreshold {
    _bgBridge.addIosExpiringListener(_handleIosBackgroundExpiring);
  }

  static const String _tag = 'AiChatRunManager';

  /// Device-local crash-recovery snapshot key (NEVER synced to cloud).
  static const String activeRunsPrefsKey = 'ai_chat_active_runs_v1';

  static const int maxRetainedTerminalRuns = 20;
  static const Duration terminalRetention = Duration(hours: 24);

  final BeeDatabase _db;
  final BaseRepository Function() _repositoryResolver;
  final AIChatService Function() _chatServiceResolver;
  final AgentMemoryRepository _memoryRepository;
  final AgentExecutionSettingsStore _executionSettingsStore;
  final AppLocalizations Function() _l10nResolver;
  final AiTaskBackgroundBridge _bgBridge;
  final AiChatAfterBillPersistedCallback? _onAfterBillPersisted;
  final AiChatBackgroundNotifyCallback? _onBackgroundNotify;
  final bool Function() _isAppInForeground;
  final bool Function() _isPrivacyMode;
  final String? Function()? _currentUserIdResolver;
  final Future<void> Function()? _ensureCurrentUserResolved;
  final Future<ResolvedAIModelSelection?> Function() _chatSelectionResolver;
  final String Function() _runIdFactory;
  final DateTime Function() _now;
  final Future<SharedPreferences> Function() _getPreferences;
  final Duration _snapshotThrottle;
  final int _snapshotCharThreshold;

  final Map<String, AiChatRunRecord> _runs = <String, AiChatRunRecord>{};
  final Map<int, String> _activeRunByConversation = <int, String>{};
  final Map<String, _LiveRunContext> _liveContexts =
      <String, _LiveRunContext>{};
  final Map<String, Completer<AiChatRunRecord?>> _runWaiters =
      <String, Completer<AiChatRunRecord?>>{};
  final Set<int> _startingConversations = <int>{};
  final Map<int, int> _attachedCounts = <int, int>{};

  // App-scoped drafts, one-off next-message overrides, and history boundaries.
  final Map<int, String> _drafts = <int, String>{};
  final Map<int, AiChatNextMessageOverride> _nextOverrides =
      <int, AiChatNextMessageOverride>{};
  final Map<int, int> _historyBoundaries = <int, int>{};

  final StreamController<AiChatBackgroundToastEvent> _toastController =
      StreamController<AiChatBackgroundToastEvent>.broadcast();

  AiChatRunsSummary? _cachedSummary;
  String? _cachedSummaryUserId;
  String? _activeUserId;
  bool _hasActiveUserOverride = false;
  int _accountEpoch = 0;
  late final _routingNamespace = const Uuid().v4();
  Future<void> _snapshotWriteChain = Future<void>.value();
  bool _recovered = false;
  bool _disposed = false;

  BaseRepository get _repo => _repositoryResolver();
  AIChatService get _chatService => _chatServiceResolver();

  /// Currently bound account ID (`null` when signed out / offline).
  String? get currentUserId => _hasActiveUserOverride
      ? _activeUserId
      : _normalizeUserId(_currentUserIdResolver?.call());

  static String? _normalizeUserId(String? userId) {
    final trimmed = userId?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static bool _matchesUser(String? recordUserId, String? activeUserId) {
    return _normalizeUserId(recordUserId) == _normalizeUserId(activeUserId);
  }

  /// Strips legacy hardcoded localized/Simplified Chinese on-device prefixes
  /// (such as `'本机 · '` or `'本机'`) so UI surfaces always render the current
  /// locale's [AppLocalizations.aiRouteLocalTag].
  static String stripLegacyLocalModelPrefix(
    String? rawLabel, {
    String? currentLocaleLocalTag,
  }) {
    final label = (rawLabel ?? '').trim();
    if (label.isEmpty) return '';
    final candidates = <String>[
      '本机',
      '本機',
      'On-Device',
      'On-device',
      if (currentLocaleLocalTag != null &&
          currentLocaleLocalTag.trim().isNotEmpty)
        currentLocaleLocalTag.trim(),
    ];
    for (final prefix in candidates) {
      if (label == prefix) return '';
      if (label.startsWith('$prefix · ')) {
        return label.substring(prefix.length + 3).trim();
      }
      if (label.startsWith('$prefix·')) {
        return label.substring(prefix.length + 1).trim();
      }
    }
    return label;
  }

  /// Foreground toast stream for background completion/confirmation/error.
  Stream<AiChatBackgroundToastEvent> get toastEvents => _toastController.stream;

  // =========================================================================
  // Visibility & Unread Tracking (NEVER cancels runs!)
  // =========================================================================

  bool isConversationAttached(int conversationId) =>
      (_attachedCounts[conversationId] ?? 0) > 0;

  void attachConversation(int conversationId) {
    if (_disposed) return;
    _attachedCounts[conversationId] =
        (_attachedCounts[conversationId] ?? 0) + 1;
    markConversationRead(conversationId);
  }

  void detachConversation(int conversationId) {
    final current = _attachedCounts[conversationId] ?? 0;
    if (current <= 1) {
      _attachedCounts.remove(conversationId);
    } else {
      _attachedCounts[conversationId] = current - 1;
    }
    // Deliberately NEVER cancels running tasks or pending authorizations.
  }

  void markConversationRead(int conversationId) {
    var changed = false;
    final activeUserId = currentUserId;
    for (final entry in _runs.entries.toList()) {
      final run = entry.value;
      if (run.conversationId == conversationId &&
          run.unread &&
          _matchesUser(run.userId, activeUserId)) {
        _runs[entry.key] = run.copyWith(unread: false);
        changed = true;
      }
    }
    if (changed) {
      _invalidateSummaryAndNotify();
      unawaited(_persistSnapshot());
    }
  }

  // =========================================================================
  // Drafts, One-Off Overrides & History Boundaries
  // =========================================================================

  void saveDraft(int conversationId, String text) {
    if (text.isEmpty) {
      _drafts.remove(conversationId);
    } else {
      _drafts[conversationId] = text;
    }
  }

  String draftFor(int conversationId) => _drafts[conversationId] ?? '';

  void clearDraft(int conversationId) {
    _drafts.remove(conversationId);
  }

  AiChatNextMessageOverride? nextOverrideFor(int conversationId) =>
      _nextOverrides[conversationId];

  void setNextOverride(
    int conversationId,
    AiChatNextMessageOverride? override,
  ) {
    if (override == null) {
      if (_nextOverrides.remove(conversationId) != null) {
        _notifyIfAlive();
      }
    } else {
      _nextOverrides[conversationId] = override;
      _notifyIfAlive();
    }
  }

  void clearNextOverride(int conversationId) {
    if (_nextOverrides.remove(conversationId) != null) {
      _notifyIfAlive();
    }
  }

  void clearAllNextOverrides() {
    if (_nextOverrides.isNotEmpty) {
      _nextOverrides.clear();
      _notifyIfAlive();
    }
  }

  int? historyBoundaryFor(int conversationId) =>
      _historyBoundaries[conversationId];

  Future<int?> loadHistoryBoundary(int conversationId) async {
    final prefs = await _getPreferences();
    final boundary = await ChatSessionStore.readHistoryBoundary(
      conversationId,
      prefs: prefs,
    );
    if (boundary != null) {
      _historyBoundaries[conversationId] = boundary;
    } else {
      _historyBoundaries.remove(conversationId);
    }
    return boundary;
  }

  Future<void> setConversationHistoryBoundary(
    int conversationId,
    int messageId,
  ) async {
    final prefs = await _getPreferences();
    await ChatSessionStore.saveHistoryBoundary(
      conversationId,
      messageId,
      prefs: prefs,
    );
    if (messageId <= 0) {
      _historyBoundaries.remove(conversationId);
    } else {
      _historyBoundaries[conversationId] = messageId;
    }
    _notifyIfAlive();
  }

  Future<void> clearConversationHistoryBoundary(int conversationId) async {
    final prefs = await _getPreferences();
    await ChatSessionStore.clearHistoryBoundary(conversationId, prefs: prefs);
    if (_historyBoundaries.remove(conversationId) != null) {
      _notifyIfAlive();
    }
  }

  // =========================================================================
  // Queries & Composed Summary
  // =========================================================================

  AiChatRunRecord? runById(String runId) {
    final record = _runs[runId];
    if (record == null) return null;
    return _matchesUser(record.userId, currentUserId) ? record : null;
  }

  AiChatRunRecord? activeRunForConversation(int conversationId) {
    final runId = _activeRunByConversation[conversationId];
    if (runId == null) return null;
    final record = _runs[runId];
    if (record == null || !record.isActive) return null;
    if (!_matchesUser(record.userId, currentUserId)) return null;
    return record;
  }

  AiChatRunRecord? latestRunForConversation(int conversationId) {
    final active = activeRunForConversation(conversationId);
    if (active != null) return active;
    final activeUserId = currentUserId;
    AiChatRunRecord? best;
    for (final run in _runs.values) {
      if (run.conversationId != conversationId) continue;
      if (!_matchesUser(run.userId, activeUserId)) continue;
      if (best == null || run.startedAt.isAfter(best.startedAt)) {
        best = run;
      }
    }
    return best;
  }

  List<AiChatRunRecord> get allRuns {
    final activeUserId = currentUserId;
    final list = _runs.values
        .where((run) => _matchesUser(run.userId, activeUserId))
        .toList(growable: false);
    list.sort(_compareRunsForDisplay);
    return list;
  }

  AiChatRunsSummary get summary {
    final activeUserId = currentUserId;
    final cached = _cachedSummary;
    if (cached != null && _cachedSummaryUserId == activeUserId) {
      return cached;
    }

    var awaitingConfirmationCount = 0;
    var runningCount = 0;
    var interruptedCount = 0;
    var failedCount = 0;
    var completedUnreadCount = 0;
    final activeRuns = <AiChatRunRecord>[];
    final allTracked = _runs.values
        .where((run) => _matchesUser(run.userId, activeUserId))
        .toList(growable: false)
      ..sort(_compareRunsForDisplay);

    for (final run in allTracked) {
      switch (run.status) {
        case AiChatRunStatus.awaitingConfirmation:
          awaitingConfirmationCount++;
          activeRuns.add(run);
        case AiChatRunStatus.running:
          runningCount++;
          activeRuns.add(run);
        case AiChatRunStatus.interrupted:
          interruptedCount++;
        case AiChatRunStatus.failed:
          failedCount++;
        case AiChatRunStatus.completed:
          if (run.unread) completedUnreadCount++;
        case AiChatRunStatus.stopped:
          break;
      }
    }

    AiChatRunRecord? mostUrgent;
    for (final run in allTracked) {
      if (_urgencyRank(run) == null) continue;
      if (mostUrgent == null ||
          _urgencyRank(run)! < _urgencyRank(mostUrgent)!) {
        mostUrgent = run;
      }
    }

    final computed = AiChatRunsSummary(
      awaitingConfirmationCount: awaitingConfirmationCount,
      runningCount: runningCount,
      interruptedCount: interruptedCount,
      failedCount: failedCount,
      completedUnreadCount: completedUnreadCount,
      activeRuns: List.unmodifiable(activeRuns),
      allTrackedRuns: List.unmodifiable(allTracked),
      mostUrgentRun: mostUrgent,
      hasAttention: awaitingConfirmationCount > 0 ||
          interruptedCount > 0 ||
          failedCount > 0 ||
          completedUnreadCount > 0,
    );
    _cachedSummary = computed;
    _cachedSummaryUserId = activeUserId;
    return computed;
  }

  /// Waits for [runId] to reach a terminal state and returns its final record.
  Future<AiChatRunRecord?> waitForRun(String runId) {
    final existing = runById(runId);
    if (existing != null && existing.isTerminal) {
      return Future<AiChatRunRecord?>.value(existing);
    }
    if (!_liveContexts.containsKey(runId)) {
      return Future<AiChatRunRecord?>.value(existing);
    }
    return _runWaiters
        .putIfAbsent(runId, () => Completer<AiChatRunRecord?>())
        .future;
  }

  // =========================================================================
  // Start / Stop / Authorize / Retry Lifecycle
  // =========================================================================

  /// Starts a new app-scoped AI Chat run for [conversationId].
  ///
  /// Enforces a single active run per conversation, persists the user message
  /// (or reuses [continuation.source] / [existingSourceMessageId]) BEFORE
  /// opening the event stream, consumes any one-off next-message override ONLY
  /// upon successful enqueue, and acquires a reference-counted background
  /// keep-alive lease.
  Future<AiChatRunRecord?> startRun({
    required int ledgerId,
    required int conversationId,
    required String text,
    String? ledgerName,
    String? languageCode,
    bool readOnly = false,
    bool review = false,
    Map<String, Object?> view = const <String, Object?>{},
    List<Map<String, Object?>> repeatQueries = const <Map<String, Object?>>[],
    ({Message reply, Message source})? continuation,
    int? existingSourceMessageId,
    AiChatRequestOptions? requestOptions,
    AppLocalizations? l10n,
  }) async {
    final trimmed = text.trim();
    if (_disposed || trimmed.isEmpty) return null;

    // Single active run per conversation invariant.
    if (activeRunForConversation(conversationId) != null ||
        _startingConversations.contains(conversationId)) {
      return null;
    }
    final startEpoch = _accountEpoch;
    _startingConversations.add(conversationId);

    try {
      // Verify conversation exists and matches ledger (if scoped).
      final conversation = await (_db.select(_db.conversations)
            ..where((c) => c.id.equals(conversationId)))
          .getSingleOrNull();
      if (conversation == null) {
        return null;
      }
      if (conversation.ledgerId != null && conversation.ledgerId != ledgerId) {
        return null;
      }

      // Continuation integrity check (same as AIChatControls).
      Map<String, Object?>? retainedQueryContext;
      List<AgentActivityStep>? retainedSteps;
      if (continuation != null) {
        if (continuation.reply.conversationId != conversationId ||
            continuation.source.conversationId != conversationId) {
          return null;
        }
        final decoded = _readMetadataMap(continuation.reply.metadata);
        if (decoded['contextLedgerId'] != ledgerId) {
          return null;
        }
        if (decoded['queryContext'] is Map) {
          retainedQueryContext =
              Map<String, Object?>.from(decoded['queryContext'] as Map);
        }
        retainedSteps =
            AssistantExecutionMetadata.decode(continuation.reply.metadata);
      }

      final resolvedLedgerName =
          ledgerName ?? (await _repo.getLedgerById(ledgerId))?.name;
      final executionSettings = await _executionSettingsStore.read();
      final oneOff = _nextOverrides[conversationId];
      final selection = requestOptions?.selection ??
          oneOff?.selection ??
          await _chatSelectionResolver();
      // 同一会话的多轮请求复用路由，切换账号或服务商后隔离。
      // 随机命名空间仅保留在内存中，账本及对话编号不直接发送给服务商。
      final provider = selection?.provider;
      final routingSessionId = provider != null && provider.usesOpenCodeSession
          ? const Uuid().v5(_routingNamespace,
              '$startEpoch/$ledgerId/$conversationId/${provider.id}')
          : null;

      final prefs = await _getPreferences();
      final storedBoundary = _historyBoundaries[conversationId] ??
          await ChatSessionStore.readHistoryBoundary(
            conversationId,
            prefs: prefs,
          );
      if (storedBoundary != null) {
        _historyBoundaries[conversationId] = storedBoundary;
      }

      final effectiveOptions = requestOptions != null
          ? requestOptions.copyWith(
              selection: selection,
              routingSessionId: routingSessionId,
              historyBoundaryMessageId:
                  requestOptions.historyBoundaryMessageId ?? storedBoundary,
            )
          : AiChatRequestOptions(
              selection: selection,
              routingSessionId: routingSessionId,
              thinkingMode:
                  oneOff?.thinkingMode ?? executionSettings.thinkingMode,
              thinkingEffort:
                  oneOff?.thinkingEffort ?? executionSettings.thinkingEffort,
              contextWindowMode: executionSettings.contextWindowMode,
              generationOptions: executionSettings.generationOptions,
              historyBoundaryMessageId: storedBoundary,
              excludePriorHistory: oneOff?.excludePriorHistory ?? false,
              isOneOff: oneOff != null,
            );

      final validView =
          view['ledgerId'] == ledgerId ? view : const <String, Object?>{};

      if (_disposed || _accountEpoch != startEpoch) return null;

      // Persist user message BEFORE starting stream (or reuse existing source).
      final int sourceMessageId;
      if (continuation != null) {
        sourceMessageId = continuation.source.id;
      } else if (existingSourceMessageId != null) {
        sourceMessageId = existingSourceMessageId;
      } else {
        sourceMessageId = await _repo.createMessage(
          MessagesCompanion.insert(
            conversationId: conversationId,
            role: 'user',
            content: trimmed,
            messageType: 'text',
            metadata: d.Value(jsonEncode({
              'contextLedgerId': ledgerId,
              if (review) 'review': true,
              if (validView.isNotEmpty) 'view': validView,
            })),
            createdAt: d.Value(_now()),
          ),
        );
      }

      if (_disposed || _accountEpoch != startEpoch) return null;

      // Consume one-off override ONLY after enqueue & persistence succeed.
      if ((requestOptions == null && oneOff != null) ||
          requestOptions?.isOneOff == true) {
        _nextOverrides.remove(conversationId);
      }

      final runId = _runIdFactory();
      final startedAt = _now();
      final record = AiChatRunRecord(
        runId: runId,
        userId: currentUserId,
        ledgerId: ledgerId,
        ledgerName: resolvedLedgerName,
        conversationId: conversationId,
        sourceMessageId: sourceMessageId,
        userPrompt: trimmed,
        modelLabel: _formatModelLabel(selection),
        providerId: selection?.provider.id,
        modelId: selection?.modelId,
        isOnDevice: selection?.isOnDevice ?? false,
        thinkingMode: effectiveOptions.thinkingMode,
        thinkingEffort: effectiveOptions.thinkingEffort,
        isOneOff: effectiveOptions.isOneOff,
        isWriteAttempt: false,
        readOnly: readOnly,
        review: review,
        continuingMessageId: continuation?.reply.id,
        view: validView,
        status: AiChatRunStatus.running,
        liveQueryContext: retainedQueryContext == null
            ? null
            : Map<String, dynamic>.from(retainedQueryContext),
        startedAt: startedAt,
      );

      final ctx = _LiveRunContext(
        runId: runId,
        ledgerId: ledgerId,
        conversationId: conversationId,
        sourceMessageId: sourceMessageId,
        userPrompt: trimmed,
        readOnly: readOnly,
        review: review,
        view: validView,
        continuation: continuation,
        retainedQueryContext: retainedQueryContext,
        retainedSteps: retainedSteps,
        l10n: l10n,
      );

      _runs[runId] = record;
      _activeRunByConversation[conversationId] = runId;
      _liveContexts[runId] = ctx;
      _invalidateSummaryAndNotify();
      unawaited(_persistSnapshot());

      unawaited(_executeRun(
        ctx: ctx,
        effectiveOptions: effectiveOptions,
        languageCode: languageCode,
        repeatQueries: repeatQueries,
      ));

      return record;
    } finally {
      _startingConversations.remove(conversationId);
    }
  }

  /// Resolves a pending tool authorization (`record_transaction_from_text`,
  /// `save_explicit_memory`, or `forget_memory`) without requiring a dialog.
  bool resolveAuthorization(
    String runId,
    AgentToolAuthorizationChoice choice, {
    int? currentLedgerId,
  }) {
    final record = _runs[runId];
    final pending = record?.pendingAuthorization;
    if (record == null || pending == null) return false;

    final ctx = _liveContexts[runId];
    // Prevent cross-ledger write approvals if caller supplies currentLedgerId.
    if (choice != AgentToolAuthorizationChoice.deny &&
        currentLedgerId != null &&
        pending.ledgerId != null &&
        pending.ledgerId != currentLedgerId) {
      return false;
    }

    final effectiveChoice = (ctx?.stopRequested == true || ctx?.discarded == true)
        ? AgentToolAuthorizationChoice.deny
        : choice;
    final declinedWrite = record.declinedWrite ||
        (pending.toolName == 'record_transaction_from_text' &&
            effectiveChoice == AgentToolAuthorizationChoice.deny);

    _runs[runId] = record.copyWith(
      clearPendingAuthorization: true,
      declinedWrite: declinedWrite,
      status: ctx?.stopRequested == true
          ? AiChatRunStatus.stopped
          : AiChatRunStatus.running,
    );
    _invalidateSummaryAndNotify();
    unawaited(_persistSnapshot());

    return _chatService.resolveToolAuthorization(
      pending.authorizationId,
      effectiveChoice,
    );
  }

  /// Explicitly stops an active run, preserves received streaming content (or
  /// any already-committed bill receipt), and drops all late stream chunks.
  Future<void> stopRun(String runId) async {
    final record = _runs[runId];
    final ctx = _liveContexts[runId];
    if (record == null || ctx == null || ctx.finalized) return;

    // Claim finalization synchronously to prevent races with stream events.
    ctx.stopRequested = true;
    ctx.finalized = true;
    ctx.snapshotTimer?.cancel();
    ctx.snapshotTimer = null;

    // Deny pending authorization if any.
    final pending = record.pendingAuthorization;
    if (pending != null) {
      _chatService.resolveToolAuthorization(
        pending.authorizationId,
        AgentToolAuthorizationChoice.deny,
      );
    }

    _chatService.cancelAgentRun(runId);

    final sub = ctx.subscription;
    ctx.subscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
    ctx.completeStreamDone();

    await _finalizeStoppedRun(ctx);
  }

  /// Manually retries a non-write terminal (`interrupted` / `failed` /
  /// `stopped`) run after verifying no bill receipt was committed.
  Future<AiChatRunRecord?> retryRun(
    String runId, {
    String? languageCode,
  }) async {
    final record = runById(runId);
    if (record == null || !record.canRetry) return null;
    if (activeRunForConversation(record.conversationId) != null) return null;

    // Never replay if a committed bill receipt already exists for this source.
    if (await _readCommittedReceipt(record.sourceMessageId) != null) {
      return null;
    }

    int? reusableSourceId;
    if (record.sourceMessageId != null) {
      final sourceMsg = await _repo.getMessageById(record.sourceMessageId!);
      if (sourceMsg != null &&
          sourceMsg.conversationId == record.conversationId &&
          sourceMsg.role == 'user') {
        reusableSourceId = sourceMsg.id;
      }
    }

    final started = await startRun(
      ledgerId: record.ledgerId,
      conversationId: record.conversationId,
      text: record.userPrompt,
      ledgerName: record.ledgerName,
      languageCode: languageCode,
      readOnly: true,
      review: record.review,
      view: record.view,
      existingSourceMessageId: reusableSourceId,
    );
    if (started != null) {
      _runs.remove(runId);
      _invalidateSummaryAndNotify();
      unawaited(_persistSnapshot());
    }
    return started;
  }

  /// Cancels and discards all runs for [conversationId] when the user clears
  /// or deletes the conversation, preventing any late SQLite writeback.
  Future<void> cancelRunsForConversation(int conversationId) async {
    final targetRunIds = <String>[
      for (final entry in _runs.entries)
        if (entry.value.conversationId == conversationId) entry.key,
    ];
    for (final runId in targetRunIds) {
      final ctx = _liveContexts.remove(runId);
      final record = _runs.remove(runId);
      if (ctx != null) {
        ctx.discarded = true;
        ctx.stopRequested = true;
        ctx.finalized = true;
        ctx.snapshotTimer?.cancel();
        ctx.snapshotTimer = null;
        final pending = record?.pendingAuthorization;
        if (pending != null) {
          _chatService.resolveToolAuthorization(
            pending.authorizationId,
            AgentToolAuthorizationChoice.deny,
          );
        }
        _chatService.cancelAgentRun(runId);
        final sub = ctx.subscription;
        ctx.subscription = null;
        if (sub != null) {
          unawaited(sub.cancel());
        }
        ctx.completeStreamDone();
        await _bgBridge.release('chat:$runId');
        await _markDbRunIfStillRunning(runId, status: 'cancelled');
      }
      _completeRunWaiter(runId, null);
    }

    _activeRunByConversation.remove(conversationId);
    _nextOverrides.remove(conversationId);
    _historyBoundaries.remove(conversationId);
    final prefs = await _getPreferences();
    await ChatSessionStore.clearHistoryBoundary(conversationId, prefs: prefs);
    _invalidateSummaryAndNotify();
    await _persistSnapshot();
  }

  /// Binds the initial resolved cloud user ID during app bootstrap without
  /// cancelling runs that already belong to the active session.
  void syncInitialUserId(String? userId) {
    if (_disposed || _hasActiveUserOverride) return;
    final normalized = _normalizeUserId(userId);
    final changed = normalized != currentUserId;
    _activeUserId = normalized;
    _hasActiveUserOverride = true;
    if (changed) {
      _invalidateSummaryAndNotify();
    }
  }

  /// Fully isolates AI Chat runtime state on account sign-out or account switch.
  ///
  /// Stops and cancels ALL active runs (including `isOnDevice == true`), clears
  /// every run not belonging to [nextUserId] (eliminating cross-account leakage
  /// of plaintext prompts, ledger names, live responses, and query contexts),
  /// clears drafts / one-off overrides / cached history boundaries, updates the
  /// active account binding, rewrites `ai_chat_active_runs_v1`, and notifies
  /// listeners.
  Future<void> handleAccountChanged(String? nextUserId) async {
    if (_disposed) return;
    final normalizedNext = _normalizeUserId(nextUserId);
    _accountEpoch++;
    _activeUserId = normalizedNext;
    _hasActiveUserOverride = true;

    final activeIds = <String>{
      for (final entry in _runs.entries)
        if (entry.value.isActive) entry.key,
      ..._liveContexts.keys,
    };

    for (final runId in activeIds) {
      final record = _runs[runId];
      final ctx = _liveContexts.remove(runId);
      if (ctx != null) {
        ctx.discarded = true;
        ctx.stopRequested = true;
        ctx.finalized = true;
        ctx.snapshotTimer?.cancel();
        ctx.snapshotTimer = null;
        final pending = record?.pendingAuthorization;
        if (pending != null) {
          _chatService.resolveToolAuthorization(
            pending.authorizationId,
            AgentToolAuthorizationChoice.deny,
          );
        }
        _chatService.cancelAgentRun(runId);
        final sub = ctx.subscription;
        ctx.subscription = null;
        if (sub != null) {
          unawaited(sub.cancel());
        }
        ctx.completeStreamDone();
      } else {
        final pending = record?.pendingAuthorization;
        if (pending != null) {
          _chatService.resolveToolAuthorization(
            pending.authorizationId,
            AgentToolAuthorizationChoice.deny,
          );
        }
        _chatService.cancelAgentRun(runId);
      }

      if (record != null &&
          _activeRunByConversation[record.conversationId] == runId) {
        _activeRunByConversation.remove(record.conversationId);
      }
      await _bgBridge.release('chat:$runId');
      await _markDbRunIfStillRunning(runId, status: 'cancelled');
      _runs.remove(runId);
      _completeRunWaiter(runId, null);
    }

    _activeRunByConversation.clear();
    _runs.removeWhere((_, run) => !_matchesUser(run.userId, normalizedNext));
    _drafts.clear();
    _nextOverrides.clear();
    _historyBoundaries.clear();

    _invalidateSummaryAndNotify();
    await _persistSnapshot();
  }

  /// Cancels all active cloud (non-on-device) runs on account sign-out or
  /// account switch while leaving on-device runs undisturbed.
  Future<void> cancelAllCloudRuns() async {
    final cloudActiveIds = <String>[
      for (final entry in _runs.entries)
        if (entry.value.isActive && !entry.value.isOnDevice) entry.key,
    ];
    if (cloudActiveIds.isEmpty) return;

    final now = _now();
    for (final runId in cloudActiveIds) {
      final record = _runs[runId];
      final ctx = _liveContexts.remove(runId);
      if (record == null) continue;
      if (ctx != null) {
        ctx.discarded = true;
        ctx.stopRequested = true;
        ctx.finalized = true;
        ctx.snapshotTimer?.cancel();
        ctx.snapshotTimer = null;
        final pending = record.pendingAuthorization;
        if (pending != null) {
          _chatService.resolveToolAuthorization(
            pending.authorizationId,
            AgentToolAuthorizationChoice.deny,
          );
        }
        _chatService.cancelAgentRun(runId);
        final sub = ctx.subscription;
        ctx.subscription = null;
        if (sub != null) {
          unawaited(sub.cancel());
        }
        ctx.completeStreamDone();
      }

      if (_activeRunByConversation[record.conversationId] == runId) {
        _activeRunByConversation.remove(record.conversationId);
      }

      final updated = record.copyWith(
        status: AiChatRunStatus.stopped,
        clearPendingAuthorization: true,
        clearModelPhase: true,
        finishedAt: now,
      );
      _runs[runId] = updated;
      await _bgBridge.release('chat:$runId');
      await _markDbRunIfStillRunning(runId, status: 'cancelled');
      _completeRunWaiter(runId, updated);
    }

    _pruneTerminalRuns();
    _invalidateSummaryAndNotify();
    await _persistSnapshot();
  }

  /// Startup crash / OS-kill recovery.
  ///
  /// Loads local snapshot (`ai_chat_active_runs_v1`), reconciles stale
  /// `agent_runs` rows in SQLite, checks `ChatReceiptStore` receipts so
  /// committed writes become `completed` instead of `interrupted`, preserves
  /// partial received content as an interrupted message, and NEVER auto-replays.
  Future<void> recoverInterruptedRuns() async {
    if (_disposed) return;
    if (_ensureCurrentUserResolved != null && !_hasActiveUserOverride) {
      try {
        await _ensureCurrentUserResolved();
      } catch (_) {}
      if (_disposed) return;
    }
    final prefs = await _getPreferences();
    if (_disposed) return;

    // Warm history boundaries cache from SharedPreferences.
    final boundaries =
        await ChatSessionStore.readAllHistoryBoundaries(prefs: prefs);
    _historyBoundaries
      ..clear()
      ..addAll(boundaries);

    final raw = prefs.getString(activeRunsPrefsKey);
    final now = _now();
    final l10n = _l10nResolver();
    final activeUserId = currentUserId;

    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded.whereType<Map>()) {
            final snapshot = AiChatRunRecord.fromSnapshotJson(
              Map<String, dynamic>.from(item),
            );
            if (snapshot == null) continue;
            if (!_matchesUser(snapshot.userId, activeUserId)) {
              continue;
            }
            if (_liveContexts.containsKey(snapshot.runId)) {
              continue;
            }
            if (snapshot.isTerminal) {
              final refTime = snapshot.finishedAt ?? snapshot.startedAt;
              if (now.difference(refTime) <= terminalRetention &&
                  !_runs.containsKey(snapshot.runId)) {
                _runs[snapshot.runId] = snapshot;
              }
              continue;
            }

            // Snapshot was active when the previous process died.
            final receipt = await _readCommittedReceipt(snapshot.sourceMessageId);
            if (receipt != null) {
              final replyId = (receipt['replyId'] as num?)?.toInt();
              final failedCount = (receipt['failedCount'] as num?)?.toInt() ?? 0;
              await _markDbRunIfStillRunning(
                snapshot.runId,
                status: failedCount > 0 ? 'partial' : 'completed',
              );
              _runs[snapshot.runId] = snapshot.copyWith(
                status: AiChatRunStatus.completed,
                persistedMessageId: replyId,
                clearPendingAuthorization: true,
                clearModelPhase: true,
                clearErrorMessage: true,
                unread: !isConversationAttached(snapshot.conversationId),
                finishedAt: now,
              );
              continue;
            }

            // Check if assistant reply was already written right before death.
            final existingReply = await _findPersistedAssistantForSource(
              conversationId: snapshot.conversationId,
              sourceMessageId: snapshot.sourceMessageId,
            );
            if (existingReply != null) {
              await _markDbRunIfStillRunning(
                snapshot.runId,
                status: existingReply.messageType == 'error'
                    ? 'failed'
                    : 'completed',
              );
              _runs[snapshot.runId] = snapshot.copyWith(
                status: existingReply.messageType == 'error'
                    ? AiChatRunStatus.failed
                    : AiChatRunStatus.completed,
                persistedMessageId: existingReply.id,
                clearPendingAuthorization: true,
                clearModelPhase: true,
                unread: !isConversationAttached(snapshot.conversationId),
                finishedAt: now,
              );
              continue;
            }

            // No receipt and no persisted reply -> mark interrupted & save
            // partial text bubble locally so the user can inspect or retry.
            await _markDbRunIfStillRunning(
              snapshot.runId,
              status: 'interrupted',
              errorMessage: 'process_interrupted',
            );

            int? interruptedMsgId;
            if (snapshot.sourceMessageId != null &&
                await _verifyWritebackTarget(
                  conversationId: snapshot.conversationId,
                  ledgerId: snapshot.ledgerId,
                  sourceMessageId: snapshot.sourceMessageId!,
                )) {
              final metadata = <String, Object?>{
                'contextLedgerId': snapshot.ledgerId,
                'analysisTemplatesAllowed': false,
                'sourceMessageId': snapshot.sourceMessageId,
                'replyStatus': 'interrupted',
                if (snapshot.isWriteAttempt) 'writeRequested': true,
                if (snapshot.streamingText.trim().isNotEmpty)
                  'partialText': snapshot.streamingText,
                ..._modelMetadataFields(snapshot),
              };
              interruptedMsgId = await _repo.createMessage(
                MessagesCompanion.insert(
                  conversationId: snapshot.conversationId,
                  role: 'assistant',
                  content: l10n.aiChatRunInterruptedNotice,
                  messageType: 'error',
                  metadata: d.Value(jsonEncode(metadata)),
                  createdAt: d.Value(now),
                ),
              );
            }

            _runs[snapshot.runId] = snapshot.copyWith(
              status: AiChatRunStatus.interrupted,
              persistedMessageId: interruptedMsgId,
              errorMessage: l10n.aiChatRunInterruptedNotice,
              clearPendingAuthorization: true,
              clearModelPhase: true,
              unread: !isConversationAttached(snapshot.conversationId),
              finishedAt: now,
            );
            logger.warning(
              _tag,
              '启动恢复发现中断聊天任务，已标记 interrupted: ${snapshot.runId}',
            );
          }
        }
      } catch (e, st) {
        logger.warning(_tag, '解析聊天进度快照失败(忽略并重置): $e', st);
      }
    }

    // Reconcile any stale `agent_runs` rows still marked `running` in SQLite.
    try {
      final staleDbRuns = await (_db.select(_db.agentRuns)
            ..where((r) => r.status.equals('running')))
          .get();
      for (final row in staleDbRuns) {
        if (_liveContexts.containsKey(row.runId)) continue;
        await _memoryRepository.finishRun(
          runId: row.runId,
          status: 'interrupted',
          errorMessage: 'process_interrupted',
        );
      }
    } catch (e, st) {
      logger.warning(_tag, '清理残留 agent_runs 失败(忽略): $e', st);
    }

    _recovered = true;
    _pruneTerminalRuns();
    _invalidateSummaryAndNotify();
    await _persistSnapshot();
  }

  /// Called when the app returns to foreground (`AppLifecycleState.resumed`).
  /// Verifies tracked active runs still have a live subscription; reconciles
  /// any orphaned entries without auto-replaying.
  void checkLiveRunsOnResume() {
    if (_disposed) return;
    if (!_recovered) {
      unawaited(recoverInterruptedRuns());
      return;
    }
    var changed = false;
    final now = _now();
    final l10n = _l10nResolver();
    for (final entry in _runs.entries.toList()) {
      final run = entry.value;
      if (!run.isActive) continue;
      final ctx = _liveContexts[run.runId];
      if (ctx == null || ctx.streamDone.isCompleted) {
        if (_activeRunByConversation[run.conversationId] == run.runId) {
          _activeRunByConversation.remove(run.conversationId);
        }
        _runs[run.runId] = run.copyWith(
          status: AiChatRunStatus.interrupted,
          errorMessage: l10n.aiChatRunInterruptedNotice,
          clearPendingAuthorization: true,
          clearModelPhase: true,
          finishedAt: now,
        );
        unawaited(_markDbRunIfStillRunning(
          run.runId,
          status: 'interrupted',
          errorMessage: 'stream_lost_in_background',
        ));
        unawaited(_bgBridge.release('chat:${run.runId}'));
        changed = true;
      }
    }
    if (changed) {
      _pruneTerminalRuns();
      _invalidateSummaryAndNotify();
      unawaited(_persistSnapshot());
    }
  }

  Future<void> dismissTerminalRun(String runId) async {
    final run = runById(runId);
    if (run == null || !run.isTerminal) return;
    _runs.remove(runId);
    _invalidateSummaryAndNotify();
    await _persistSnapshot();
  }

  Future<void> clearCompletedRuns() async {
    var removed = false;
    final activeUserId = currentUserId;
    _runs.removeWhere((_, run) {
      final drop = _matchesUser(run.userId, activeUserId) &&
          (run.status == AiChatRunStatus.completed ||
              run.status == AiChatRunStatus.stopped);
      if (drop) removed = true;
      return drop;
    });
    if (removed) {
      _invalidateSummaryAndNotify();
      await _persistSnapshot();
    }
  }

  // =========================================================================
  // Internal Execution & Persistence
  // =========================================================================

  Future<void> _executeRun({
    required _LiveRunContext ctx,
    required AiChatRequestOptions effectiveOptions,
    required String? languageCode,
    required List<Map<String, Object?>> repeatQueries,
  }) async {
    final runId = ctx.runId;
    final l10n = ctx.l10n ?? _l10nResolver();

    await _bgBridge.acquire(
      'chat:$runId',
      title: l10n.aiTaskBgServiceTitle,
      body: l10n.aiChatRunStatusRunning,
      pendingCount: 1,
    );

    try {
      final stream = _chatService.processMessageEvents(
        ctx.userPrompt,
        ledgerId: ctx.ledgerId,
        runId: runId,
        conversationId: ctx.conversationId,
        sourceMessageId: ctx.sourceMessageId,
        view: ctx.view,
        review: ctx.review,
        repeatQueries: repeatQueries,
        continueQueryContext: ctx.retainedQueryContext,
        isCancelled: () => ctx.stopRequested || ctx.discarded,
        languageCode: languageCode,
        l10n: l10n,
        readOnly: ctx.readOnly,
        requestOptions: effectiveOptions,
      );

      ctx.subscription = stream.listen(
        (event) => _handleRunEvent(ctx, event),
        onError: (Object error, StackTrace stackTrace) {
          logger.error(_tag, 'AI 聊天流异常: $runId', error, stackTrace);
          ctx.completedResponse ??=
              AIResponse.error((ctx.l10n ?? _l10nResolver()).agentRunFailed);
          ctx.completeStreamDone();
        },
        onDone: ctx.completeStreamDone,
        cancelOnError: true,
      );

      await ctx.streamDone.future;

      if (!ctx.finalized && !ctx.discarded) {
        ctx.finalized = true;
        await _finalizeCompletedRun(ctx);
      }
    } catch (e, st) {
      logger.error(_tag, 'AI 聊天执行失败: $runId', e, st);
      if (!ctx.finalized && !ctx.discarded) {
        ctx.finalized = true;
        ctx.completedResponse ??=
            AIResponse.error((ctx.l10n ?? _l10nResolver()).agentRunFailed);
        await _finalizeCompletedRun(ctx);
      }
    } finally {
      ctx.snapshotTimer?.cancel();
      ctx.snapshotTimer = null;
      final sub = ctx.subscription;
      ctx.subscription = null;
      if (sub != null) {
        unawaited(sub.cancel());
      }
      _liveContexts.remove(runId);
      await _bgBridge.release('chat:$runId');
    }
  }

  void _handleRunEvent(_LiveRunContext ctx, AgentRunEvent event) {
    if (ctx.stopRequested || ctx.discarded || ctx.finalized || _disposed) {
      return;
    }
    final record = _runs[ctx.runId];
    if (record == null) return;

    switch (event) {
      case AgentModelActivityEvent(:final phase):
        _runs[ctx.runId] = record.copyWith(modelPhase: phase);
        _invalidateSummaryAndNotify();

      case AgentTextDeltaEvent(:final text):
        final updatedText = '${record.streamingText}$text';
        _runs[ctx.runId] = record.copyWith(
          streamingText: updatedText,
          modelPhase: AgentNativeModelPhase.generating,
        );
        _invalidateSummaryAndNotify();
        _scheduleThrottledSnapshot(ctx, text.length);

      case AgentToolAuthorizationRequestedEvent(:final request):
        final steps = [
          ...record.executionSteps,
          AgentExecutionStep(
            toolName: request.toolName,
            arguments: request.arguments,
            status: AgentExecutionStepStatus.waiting,
          ),
        ];
        final isWrite = record.isWriteAttempt ||
            request.toolName == 'record_transaction_from_text';

        // Hard safety guard: deny immediately on stop/discard/ledger mismatch.
        if (ctx.stopRequested ||
            ctx.discarded ||
            (request.ledgerId != null && request.ledgerId != ctx.ledgerId)) {
          _runs[ctx.runId] = record.copyWith(
            executionSteps: steps,
            isWriteAttempt: isWrite,
            clearModelPhase: true,
          );
          _notifyIfAlive();
          _chatService.resolveToolAuthorization(
            request.authorizationId,
            AgentToolAuthorizationChoice.deny,
          );
          return;
        }

        // Hold authorization in app state (no modal on other screens!).
        final waitingRecord = record.copyWith(
          status: AiChatRunStatus.awaitingConfirmation,
          executionSteps: steps,
          isWriteAttempt: isWrite,
          pendingAuthorization: request,
          clearModelPhase: true,
        );
        _runs[ctx.runId] = waitingRecord;
        _cachedSummary = null;
        _cancelSnapshotTimer(ctx);
        unawaited(_persistSnapshot());

        if (!isConversationAttached(ctx.conversationId)) {
          _emitBackgroundAlert(waitingRecord);
        }
        _notifyIfAlive();

      case AgentToolStartedEvent(
          :final toolName,
          :final callId,
          :final arguments
        ):
        final steps = _updateExecutionStep(
          record.executionSteps,
          toolName: toolName,
          callId: callId,
          arguments: arguments,
          status: AgentExecutionStepStatus.running,
        );
        _runs[ctx.runId] = record.copyWith(
          status: AiChatRunStatus.running,
          isWriteAttempt:
              record.isWriteAttempt || toolName == 'record_transaction_from_text',
          executionSteps: steps,
          clearPendingAuthorization: true,
          clearModelPhase: true,
        );
        _invalidateSummaryAndNotify();

      case AgentToolCompletedEvent(
          :final toolName,
          :final callId,
          :final arguments,
          :final result,
          :final queryContext,
          :final error,
          :final succeeded
        ):
        final steps = _updateExecutionStep(
          record.executionSteps,
          toolName: toolName,
          callId: callId,
          arguments: arguments,
          status: succeeded
              ? AgentExecutionStepStatus.completed
              : AgentExecutionStepStatus.failed,
          result: result,
          error: error,
        );
        _runs[ctx.runId] = record.copyWith(
          executionSteps: steps,
          liveQueryContext: queryContext != null
              ? Map<String, dynamic>.from(queryContext)
              : record.liveQueryContext,
        );
        _notifyIfAlive();

      case AgentRunCompletedEvent(:final result):
        ctx.completedResponse = result.response;
    }
  }

  Future<void> _finalizeStoppedRun(_LiveRunContext ctx) async {
    final record = _runs[ctx.runId];
    if (record == null) {
      _completeRunWaiter(ctx.runId, null);
      return;
    }
    final l10n = ctx.l10n ?? _l10nResolver();
    final now = _now();

    // Check if a bill receipt was already committed before stop was pressed.
    final receipt = await _readCommittedReceipt(ctx.sourceMessageId);
    int? persistedId;
    if (receipt != null) {
      persistedId = (receipt['replyId'] as num?)?.toInt();
      final failedCount = (receipt['failedCount'] as num?)?.toInt() ?? 0;
      await _markDbRunIfStillRunning(
        ctx.runId,
        status: failedCount > 0 ? 'partial' : 'completed',
      );
    } else {
      await _markDbRunIfStillRunning(ctx.runId, status: 'cancelled');
      if (await _verifyWritebackTarget(
        conversationId: ctx.conversationId,
        ledgerId: ctx.ledgerId,
        sourceMessageId: ctx.sourceMessageId,
      )) {
        final stoppedResponse = AIResponse.stopped(l10n.agentRunCancelled);
        final queryContext = record.liveQueryContext ?? const <String, Object?>{};
        final effectiveStopped = queryContext.isNotEmpty
            ? stoppedResponse.withFollowUpSuggestions(
                const [],
                queryContext: Map<String, Object?>.from(queryContext),
              )
            : stoppedResponse;
        final reply = MessagesCompanion.insert(
          conversationId: ctx.conversationId,
          role: 'assistant',
          content: effectiveStopped.text,
          messageType: effectiveStopped.type,
          metadata: _buildResponseMetadata(
            response: effectiveStopped,
            record: record,
            sourceId: ctx.sourceMessageId,
            l10n: l10n,
            retainedSteps: ctx.retainedSteps,
            isContinuation: ctx.continuation != null,
          ),
          createdAt: d.Value(now),
        );
        persistedId = await _persistAssistantReply(
          ctx: ctx,
          response: effectiveStopped,
          reply: reply,
        );
      }
    }

    if (_activeRunByConversation[ctx.conversationId] == ctx.runId) {
      _activeRunByConversation.remove(ctx.conversationId);
    }

    final finalRecord = record.copyWith(
      status: AiChatRunStatus.stopped,
      persistedMessageId: persistedId,
      clearPendingAuthorization: true,
      clearModelPhase: true,
      unread: false,
      finishedAt: now,
    );
    _runs[ctx.runId] = finalRecord;
    _pruneTerminalRuns();
    _invalidateSummaryAndNotify();
    await _persistSnapshot();
    _completeRunWaiter(ctx.runId, finalRecord);
  }

  Future<void> _finalizeCompletedRun(_LiveRunContext ctx) async {
    final record = _runs[ctx.runId];
    if (record == null) {
      _completeRunWaiter(ctx.runId, null);
      return;
    }

    final l10n = ctx.l10n ?? _l10nResolver();
    final now = _now();
    var response = ctx.completedResponse ?? AIResponse.error(l10n.agentRunFailed);

    if (record.declinedWrite &&
        !ctx.stopRequested &&
        response.type != 'bill_card') {
      final read = record.executionSteps.any((step) =>
          step.status == AgentExecutionStepStatus.completed &&
          step.toolName != 'record_transaction_from_text' &&
          step.result?['error'] == null);
      response = read
          ? AIResponse(
              type: response.type,
              text: '${l10n.aiChatWriteCancelled}\n\n${response.text}',
              queryContext: response.queryContext,
              action: response.action,
            )
          : AIResponse.text(l10n.aiChatWriteCancelled);
    }

    // Verify conversation, ledger, and source message still exist before
    // writing back so cleared/deleted chats never receive orphaned replies.
    final canPersist = await _verifyWritebackTarget(
      conversationId: ctx.conversationId,
      ledgerId: ctx.ledgerId,
      sourceMessageId: ctx.sourceMessageId,
    );

    if (!canPersist || ctx.discarded) {
      if (_activeRunByConversation[ctx.conversationId] == ctx.runId) {
        _activeRunByConversation.remove(ctx.conversationId);
      }
      _runs.remove(ctx.runId);
      _invalidateSummaryAndNotify();
      await _persistSnapshot();
      _completeRunWaiter(ctx.runId, null);
      return;
    }

    final reply = MessagesCompanion.insert(
      conversationId: ctx.conversationId,
      role: 'assistant',
      content: response.text,
      messageType: response.type,
      metadata: _buildResponseMetadata(
        response: response,
        record: record,
        sourceId: ctx.sourceMessageId,
        l10n: l10n,
        retainedSteps: ctx.retainedSteps,
        isContinuation: ctx.continuation != null,
      ),
      transactionId: response.transactionId != null
          ? d.Value(response.transactionId)
          : const d.Value.absent(),
      createdAt: d.Value(now),
    );

    final assistantMessageId = await _persistAssistantReply(
      ctx: ctx,
      response: response,
      reply: reply,
    );

    if (response.type == 'bill_card' && response.transactionId != null) {
      final billLedgerId = response.billInfo?.ledgerId ?? ctx.ledgerId;
      try {
        await _onAfterBillPersisted?.call(billLedgerId);
      } catch (e, st) {
        logger.warning(_tag, '记账后处理回调异常(忽略): $e', st);
      }
    }

    final terminalStatus = response.wasStopped
        ? AiChatRunStatus.stopped
        : response.type == 'error'
            ? AiChatRunStatus.failed
            : AiChatRunStatus.completed;

    if (_activeRunByConversation[ctx.conversationId] == ctx.runId) {
      _activeRunByConversation.remove(ctx.conversationId);
    }

    final away = !isConversationAttached(ctx.conversationId);
    final finalRecord = record.copyWith(
      status: terminalStatus,
      isWriteAttempt:
          record.isWriteAttempt || response.type == 'bill_card',
      liveResponse: response,
      liveQueryContext: response.queryContext.isNotEmpty
          ? Map<String, dynamic>.from(response.queryContext)
          : record.liveQueryContext,
      persistedMessageId: assistantMessageId,
      errorMessage:
          terminalStatus == AiChatRunStatus.failed ? response.text : null,
      clearPendingAuthorization: true,
      clearModelPhase: true,
      unread: away && terminalStatus != AiChatRunStatus.stopped,
      finishedAt: now,
    );
    _runs[ctx.runId] = finalRecord;
    _pruneTerminalRuns();
    _invalidateSummaryAndNotify();
    await _persistSnapshot();

    if (away && terminalStatus != AiChatRunStatus.stopped) {
      _emitBackgroundAlert(finalRecord);
    }

    _completeRunWaiter(ctx.runId, finalRecord);
  }

  Future<int?> _persistAssistantReply({
    required _LiveRunContext ctx,
    required AIResponse response,
    required MessagesCompanion reply,
  }) async {
    final continuation = ctx.continuation;
    if (continuation != null) {
      final saved = await _repo.getMessageById(continuation.reply.id);
      if (saved == null ||
          saved.metadata != continuation.reply.metadata ||
          saved.content != continuation.reply.content) {
        return null;
      }
      await _repo.updateMessage(saved.copyWith(
        content: response.text,
        messageType: response.type,
        metadata: reply.metadata,
      ));
      return saved.id;
    }

    if (response.receiptMessageId case final int receiptId) {
      await ChatReceiptStore(_db).finish(receiptId, ctx.sourceMessageId, reply);
      return receiptId;
    }

    return _repo.createMessage(reply);
  }

  d.Value<String?> _buildResponseMetadata({
    required AIResponse response,
    required AiChatRunRecord record,
    required int sourceId,
    required AppLocalizations l10n,
    List<AgentActivityStep>? retainedSteps,
    bool isContinuation = false,
  }) {
    final steps = record.executionSteps;
    final metadata = <String, Object?>{
      'contextLedgerId': record.ledgerId,
      'analysisTemplatesAllowed': response.allowPromptSuggestions,
      'sourceMessageId': sourceId,
      if (isContinuation) 'continuedExplanation': true,
      if (record.isWriteAttempt ||
          steps.any((s) => s.toolName == 'record_transaction_from_text'))
        'writeRequested': true,
      if (response.wasStopped) 'replyStatus': 'stopped',
      if (steps.any((s) =>
          s.status == AgentExecutionStepStatus.failed &&
          P0AgentPolicy.readTools.contains(s.toolName)))
        'queryReadFailed': true,
      if ((response.wasStopped || response.type == 'error') &&
          record.streamingText.trim().isNotEmpty)
        'partialText': record.streamingText,
      if (response.queryContext.isNotEmpty)
        'queryContext': response.queryContext,
      if (response.supplementalText != null)
        'supplementalText': response.supplementalText,
      ..._modelMetadataFields(record),
    };
    metadata.addAll(AssistantExecutionMetadata.encode(
      retainedSteps ?? _safeProjectSteps(l10n, steps),
    ));
    if (response.bills.isNotEmpty) {
      metadata['bills'] =
          response.bills.map((BillInfo b) => b.toJson()).toList();
      metadata['txIds'] = response.transactionIds;
      metadata['undoneIds'] = const <int>[];
    }
    if (response.action != null) {
      metadata['action'] = response.action!.name;
    }
    if (response.followUpSuggestions.isNotEmpty) {
      metadata.addAll(AssistantFollowUpMetadata.encode(
        response.followUpSuggestions,
        ledgerId: record.ledgerId,
      ));
    }
    return metadata.isEmpty
        ? const d.Value.absent()
        : d.Value(jsonEncode(metadata));
  }

  Map<String, Object?> _modelMetadataFields(AiChatRunRecord record) => {
        if (record.modelLabel != null && record.modelLabel!.isNotEmpty)
          'modelLabel': record.modelLabel,
        if (record.providerId != null && record.providerId!.isNotEmpty)
          'providerId': record.providerId,
        if (record.modelId != null && record.modelId!.isNotEmpty)
          'modelId': record.modelId,
        'isOnDevice': record.isOnDevice,
        'thinkingMode': record.thinkingMode.name,
        if (record.thinkingMode == AgentThinkingMode.on)
          'thinkingEffort': record.thinkingEffort.name,
        if (record.isOneOff) 'isOneOff': true,
      };

  Future<bool> _verifyWritebackTarget({
    required int conversationId,
    required int ledgerId,
    required int sourceMessageId,
  }) async {
    final conv = await (_db.select(_db.conversations)
          ..where((c) => c.id.equals(conversationId)))
        .getSingleOrNull();
    if (conv == null) return false;
    if (conv.ledgerId != null && conv.ledgerId != ledgerId) return false;

    final ledger = await _repo.getLedgerById(ledgerId);
    if (ledger == null) return false;

    final source = await _repo.getMessageById(sourceMessageId);
    if (source == null || source.conversationId != conversationId) {
      return false;
    }
    return true;
  }

  Future<Map<String, dynamic>?> _readCommittedReceipt(int? sourceMessageId) async {
    if (sourceMessageId == null) return null;
    try {
      final msg = await _repo.getMessageById(sourceMessageId);
      if (msg == null || msg.metadata == null) return null;
      final decoded = jsonDecode(msg.metadata!);
      if (decoded is! Map) return null;
      final receipt = decoded['agentReceipt'];
      if (receipt is Map) {
        return Map<String, dynamic>.from(receipt);
      }
    } catch (_) {}
    return null;
  }

  Future<Message?> _findPersistedAssistantForSource({
    required int conversationId,
    required int? sourceMessageId,
  }) async {
    if (sourceMessageId == null) return null;
    try {
      final rows = await (_db.select(_db.messages)
            ..where((m) =>
                m.conversationId.equals(conversationId) &
                m.role.equals('assistant') &
                m.id.isBiggerThanValue(sourceMessageId))
            ..orderBy([(m) => d.OrderingTerm.desc(m.id)]))
          .get();
      for (final row in rows) {
        final data = _readMetadataMap(row.metadata);
        if (data['sourceMessageId'] == sourceMessageId ||
            data['receiptSourceId'] == sourceMessageId) {
          return row;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> _markDbRunIfStillRunning(
    String runId, {
    required String status,
    String? errorMessage,
  }) async {
    try {
      final row = await (_db.select(_db.agentRuns)
            ..where((r) => r.runId.equals(runId)))
          .getSingleOrNull();
      if (row != null && row.status == 'running') {
        await _memoryRepository.finishRun(
          runId: runId,
          status: status,
          errorMessage: errorMessage,
        );
      }
    } catch (_) {}
  }

  void _emitBackgroundAlert(AiChatRunRecord record) {
    final l10n = _l10nResolver();
    final privacy = _isPrivacyMode();
    final message = _backgroundMessage(l10n, record, privacy: privacy);

    if (!_toastController.isClosed && _isAppInForeground()) {
      _toastController.add(AiChatBackgroundToastEvent(
        runId: record.runId,
        conversationId: record.conversationId,
        ledgerId: record.ledgerId,
        status: record.status,
        message: message,
      ));
    }

    final notify = _onBackgroundNotify;
    if (!_isAppInForeground() && notify != null) {
      final title = privacy && record.ledgerName != null
          ? l10n.aiChatRunPrivacySummary(record.ledgerName!)
          : l10n.aiChatAssistantName;
      unawaited(notify(
        runId: record.runId,
        conversationId: record.conversationId,
        ledgerId: record.ledgerId,
        status: record.status,
        title: title,
        body: message,
      ));
    }
  }

  static String _backgroundMessage(
    AppLocalizations l10n,
    AiChatRunRecord record, {
    required bool privacy,
  }) {
    final statusText = switch (record.status) {
      AiChatRunStatus.awaitingConfirmation => l10n.aiChatRunStatusWait,
      AiChatRunStatus.completed => l10n.aiChatRunStatusDone,
      AiChatRunStatus.interrupted => l10n.aiChatRunStatusInterrupted,
      AiChatRunStatus.failed => l10n.aiChatRunStatusFailed,
      AiChatRunStatus.stopped => l10n.aiChatRunStatusStopped,
      AiChatRunStatus.running => l10n.aiChatRunStatusRunning,
    };
    if (privacy) {
      // Privacy mode strictly suppresses user prompts, bill amounts, and
      // provider-specific error details.
      return statusText;
    }
    return statusText;
  }

  void _handleIosBackgroundExpiring() {
    if (_disposed) return;
    if (_liveContexts.isEmpty) return;
    // Flush latest streaming progress immediately before iOS suspends process.
    unawaited(_persistSnapshot());
  }

  void _scheduleThrottledSnapshot(_LiveRunContext ctx, int addedChars) {
    ctx.charsSinceLastSnapshot += addedChars;
    if (ctx.charsSinceLastSnapshot >= _snapshotCharThreshold) {
      _cancelSnapshotTimer(ctx);
      ctx.charsSinceLastSnapshot = 0;
      unawaited(_persistSnapshot());
      return;
    }
    ctx.snapshotTimer ??= Timer(_snapshotThrottle, () {
      ctx.snapshotTimer = null;
      ctx.charsSinceLastSnapshot = 0;
      if (!_disposed) {
        unawaited(_persistSnapshot());
      }
    });
  }

  void _cancelSnapshotTimer(_LiveRunContext ctx) {
    ctx.snapshotTimer?.cancel();
    ctx.snapshotTimer = null;
  }

  Future<void> _persistSnapshot() {
    if (_disposed) return Future<void>.value();
    final activeUserId = currentUserId;
    final payload = jsonEncode(
      _runs.values
          .where((r) => _matchesUser(r.userId, activeUserId))
          .map((r) => r.toSnapshotJson())
          .toList(growable: false),
    );
    _snapshotWriteChain = _snapshotWriteChain.catchError((_) {}).then((_) async {
      if (_disposed) return;
      try {
        final prefs = await _getPreferences();
        await prefs.setString(activeRunsPrefsKey, payload);
      } catch (e) {
        logger.warning(_tag, '持久化聊天运行快照失败(忽略): $e');
      }
    });
    return _snapshotWriteChain;
  }

  void _pruneTerminalRuns() {
    final now = _now();
    final terminal = <AiChatRunRecord>[];
    for (final run in _runs.values.toList()) {
      if (!run.isTerminal) continue;
      final refTime = run.finishedAt ?? run.startedAt;
      if (now.difference(refTime) > terminalRetention) {
        _runs.remove(run.runId);
      } else {
        terminal.add(run);
      }
    }
    if (terminal.length > maxRetainedTerminalRuns) {
      terminal.sort((a, b) {
        final ta = a.finishedAt ?? a.startedAt;
        final tb = b.finishedAt ?? b.startedAt;
        return tb.compareTo(ta);
      });
      for (final drop in terminal.skip(maxRetainedTerminalRuns)) {
        _runs.remove(drop.runId);
      }
    }
  }

  void _completeRunWaiter(String runId, AiChatRunRecord? record) {
    final waiter = _runWaiters.remove(runId);
    if (waiter != null && !waiter.isCompleted) {
      waiter.complete(record);
    }
  }

  void _invalidateSummaryAndNotify() {
    _cachedSummary = null;
    _cachedSummaryUserId = null;
    _notifyIfAlive();
  }

  void _notifyIfAlive() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  static List<AgentActivityStep> _safeProjectSteps(
    AppLocalizations l10n,
    List<AgentExecutionStep> steps,
  ) {
    if (steps.isEmpty) return const <AgentActivityStep>[];
    try {
      return AgentExecutionTimeline.projectSteps(l10n, steps, finished: true);
    } catch (e) {
      logger.warning(_tag, '投影执行步骤展示失败，回退基础摘要: $e');
      return [
        for (final step in steps.take(24))
          AgentActivityStep(
            title: step.toolName,
            status: step.status == AgentExecutionStepStatus.completed
                ? AgentActivityStatus.completed
                : AgentActivityStatus.failed,
          ),
      ];
    }
  }

  static List<AgentExecutionStep> _updateExecutionStep(
    List<AgentExecutionStep> currentSteps, {
    required String toolName,
    required String callId,
    required Map<String, Object?> arguments,
    required AgentExecutionStepStatus status,
    Map<String, Object?>? result,
    String? error,
  }) {
    final steps = [...currentSteps];
    var index = -1;
    if (callId.isNotEmpty) {
      for (var i = steps.length - 1; i >= 0; i--) {
        if (steps[i].callId == callId) {
          index = i;
          break;
        }
      }
    }
    if (index < 0) {
      for (var i = steps.length - 1; i >= 0; i--) {
        final candidate = steps[i];
        if (candidate.toolName == toolName &&
            (candidate.status == AgentExecutionStepStatus.waiting ||
                candidate.status == AgentExecutionStepStatus.running)) {
          index = i;
          break;
        }
      }
    }

    final current = index >= 0 ? steps[index] : null;
    final next = AgentExecutionStep(
      toolName: toolName,
      arguments:
          arguments.isEmpty ? (current?.arguments ?? arguments) : arguments,
      callId: callId.isEmpty ? current?.callId : callId,
      status: status,
      result: result,
      error: error,
    );
    if (index >= 0) {
      steps[index] = next;
    } else {
      steps.add(next);
    }
    return steps;
  }

  static String? _formatModelLabel(ResolvedAIModelSelection? selection) {
    if (selection == null) return null;
    if (selection.isOnDevice) {
      final entryName = selection.modelEntry?.displayName.trim() ?? '';
      final modelName =
          entryName.isNotEmpty ? entryName : selection.modelId.trim();
      return stripLegacyLocalModelPrefix(modelName);
    }
    final name = selection.displayName.trim();
    final provider = selection.provider.name.trim();
    if (provider.isEmpty) return name.isEmpty ? null : name;
    if (name.isEmpty || name == provider) return provider;
    return '$provider · $name';
  }

  static Map<String, dynamic> _readMetadataMap(String? raw) {
    if (raw == null || raw.isEmpty) return const <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : const <String, dynamic>{};
    } on Object {
      return const <String, dynamic>{};
    }
  }

  static int? _urgencyRank(AiChatRunRecord run) => switch (run.status) {
        AiChatRunStatus.awaitingConfirmation => 0,
        AiChatRunStatus.running => 1,
        AiChatRunStatus.interrupted => 2,
        AiChatRunStatus.failed => 3,
        AiChatRunStatus.completed when run.unread => 4,
        _ => null,
      };

  static int _compareRunsForDisplay(AiChatRunRecord a, AiChatRunRecord b) {
    final ra = _urgencyRank(a) ?? 10;
    final rb = _urgencyRank(b) ?? 10;
    if (ra != rb) return ra.compareTo(rb);
    final ta = a.finishedAt ?? a.startedAt;
    final tb = b.finishedAt ?? b.startedAt;
    return tb.compareTo(ta);
  }

  @override
  void dispose() {
    _disposed = true;
    _bgBridge.removeIosExpiringListener(_handleIosBackgroundExpiring);
    for (final ctx in _liveContexts.values.toList()) {
      ctx.discarded = true;
      ctx.stopRequested = true;
      ctx.finalized = true;
      ctx.snapshotTimer?.cancel();
      ctx.snapshotTimer = null;
      final sub = ctx.subscription;
      ctx.subscription = null;
      if (sub != null) {
        unawaited(sub.cancel());
      }
      ctx.completeStreamDone();
      unawaited(_bgBridge.release('chat:${ctx.runId}'));
    }
    _liveContexts.clear();
    for (final completer in _runWaiters.values) {
      if (!completer.isCompleted) {
        completer.complete(null);
      }
    }
    _runWaiters.clear();
    unawaited(_toastController.close());
    super.dispose();
  }
}
