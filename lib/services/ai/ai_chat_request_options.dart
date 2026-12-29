import '../../agent/runtime/agent_execution_settings.dart';
import '../../ai/providers/ai_provider_config.dart';

/// Immutable per-request execution snapshot for an AI Chat turn.
///
/// Locks model selection, thinking control, context window, history boundary,
/// and generation options for the entire lifecycle of one run (capability
/// check, tool calls, context summary, non-stream fallback) so no sub-step can
/// silently route to a different provider or model.
class AiChatRequestOptions {
  const AiChatRequestOptions({
    this.selection,
    this.routingSessionId,
    this.thinkingMode = AgentThinkingMode.followModel,
    this.thinkingEffort = AIThinkingEffort.high,
    this.contextWindowMode = AgentContextWindowMode.auto,
    this.generationOptions = const AgentGenerationOptions(),
    this.historyBoundaryMessageId,
    this.excludePriorHistory = false,
    this.isOneOff = false,
  });

  /// Explicit resolved provider + model for this chat request.
  /// When null, runtime resolves the current `AICapabilityType.chat` scene.
  final ResolvedAIModelSelection? selection;

  /// 仅供推理服务路由使用的会话标识，跟随本次请求快照，不持久化。
  final String? routingSessionId;

  /// Thinking mode applied to this request.
  final AgentThinkingMode thinkingMode;

  /// Thinking effort applied when [thinkingMode] is `on` and supported.
  final AIThinkingEffort thinkingEffort;

  /// Context window trimming mode for this request.
  final AgentContextWindowMode contextWindowMode;

  /// Streaming, max output tokens, and response timeout options.
  final AgentGenerationOptions generationOptions;

  /// When set, excludes all messages/summaries/memories prior to this message
  /// boundary (used when switching cloud recipients with "不带入旧对话").
  final int? historyBoundaryMessageId;

  /// When true, sends only the current user message without any prior
  /// conversation messages, summaries, memory snippets, or tool results.
  final bool excludePriorHistory;

  /// Whether this request originated from a next-message one-off override.
  final bool isOneOff;

  AiChatRequestOptions copyWith({
    ResolvedAIModelSelection? selection,
    String? routingSessionId,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    AgentContextWindowMode? contextWindowMode,
    AgentGenerationOptions? generationOptions,
    int? historyBoundaryMessageId,
    bool clearHistoryBoundary = false,
    bool? excludePriorHistory,
    bool? isOneOff,
  }) {
    return AiChatRequestOptions(
      selection: selection ?? this.selection,
      routingSessionId: routingSessionId ?? this.routingSessionId,
      thinkingMode: thinkingMode ?? this.thinkingMode,
      thinkingEffort: thinkingEffort ?? this.thinkingEffort,
      contextWindowMode: contextWindowMode ?? this.contextWindowMode,
      generationOptions: generationOptions ?? this.generationOptions,
      historyBoundaryMessageId: clearHistoryBoundary
          ? null
          : (historyBoundaryMessageId ?? this.historyBoundaryMessageId),
      excludePriorHistory: excludePriorHistory ?? this.excludePriorHistory,
      isOneOff: isOneOff ?? this.isOneOff,
    );
  }
}

/// Temporary one-off override for the next chat message only.
///
/// Consumed only when the message is successfully enqueued. Cleared on ledger
/// or conversation switch; never synced to cloud.
class AiChatNextMessageOverride {
  const AiChatNextMessageOverride({
    required this.selection,
    required this.thinkingMode,
    this.thinkingEffort = AIThinkingEffort.high,
    this.excludePriorHistory = false,
  });

  final ResolvedAIModelSelection selection;
  final AgentThinkingMode thinkingMode;
  final AIThinkingEffort thinkingEffort;
  final bool excludePriorHistory;

  AiChatNextMessageOverride copyWith({
    ResolvedAIModelSelection? selection,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    bool? excludePriorHistory,
  }) {
    return AiChatNextMessageOverride(
      selection: selection ?? this.selection,
      thinkingMode: thinkingMode ?? this.thinkingMode,
      thinkingEffort: thinkingEffort ?? this.thinkingEffort,
      excludePriorHistory: excludePriorHistory ?? this.excludePriorHistory,
    );
  }
}
