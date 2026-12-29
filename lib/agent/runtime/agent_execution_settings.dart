import '../../ai/providers/ai_provider_config.dart';

/// User-controlled thinking mode for models that support reasoning control.
///
/// Separate from execution depth (which limits agent tool-calling turns).
enum AgentThinkingMode {
  /// Explicitly disable extra reasoning when supported (recommended for fast
  /// everyday ledger Q&A and bookkeeping).
  off,

  /// Let the provider/model decide (default for migrated existing users).
  followModel,

  /// Explicitly enable deeper reasoning when supported.
  on,
}

extension AgentThinkingModeX on AgentThinkingMode {
  static AgentThinkingMode fromName(String? value) => switch (value) {
        'off' => AgentThinkingMode.off,
        'on' => AgentThinkingMode.on,
        _ => AgentThinkingMode.followModel,
      };
}

/// Controls how much conversation history is sent with each chat prompt.
///
/// Trims the outbound context window only; never deletes local chat history.
enum AgentContextWindowMode {
  onlyCurrent,
  last3Turns,
  last6Turns,
  auto,
}

extension AgentContextWindowModeX on AgentContextWindowMode {
  /// Maximum number of recent user+assistant turn pairs to include, or `null`
  /// when using [auto] compression.
  int? get maxTurnPairs => switch (this) {
        AgentContextWindowMode.onlyCurrent => 0,
        AgentContextWindowMode.last3Turns => 3,
        AgentContextWindowMode.last6Turns => 6,
        AgentContextWindowMode.auto => null,
      };

  static AgentContextWindowMode fromName(String? value) => switch (value) {
        'onlyCurrent' => AgentContextWindowMode.onlyCurrent,
        'last3Turns' => AgentContextWindowMode.last3Turns,
        'last6Turns' => AgentContextWindowMode.last6Turns,
        _ => AgentContextWindowMode.auto,
      };
}

/// User-controlled response generation options for AI Chat.
///
/// Structured bill extraction and tool arguments are controlled separately so
/// output limits never truncate tool calls or JSON extraction payloads.
final class AgentGenerationOptions {
  const AgentGenerationOptions({
    this.streamEnabled = true,
    this.maxOutputTokens,
    this.responseTimeoutSeconds,
  });

  static const List<int?> allowedTokenLimits = <int?>[null, 512, 1024, 2048];
  static const List<int?> allowedTimeouts = <int?>[null, 30, 60, 120];

  /// Stream incremental tokens when supported by the model.
  final bool streamEnabled;

  /// Optional maximum token cap for the final assistant reply (`null` = auto).
  final int? maxOutputTokens;

  /// Optional per-turn response wait timeout in seconds (`null` = auto).
  final int? responseTimeoutSeconds;

  AgentGenerationOptions copyWith({
    bool? streamEnabled,
    int? maxOutputTokens,
    bool clearMaxOutputTokens = false,
    int? responseTimeoutSeconds,
    bool clearResponseTimeoutSeconds = false,
  }) {
    return AgentGenerationOptions(
      streamEnabled: streamEnabled ?? this.streamEnabled,
      maxOutputTokens: clearMaxOutputTokens
          ? null
          : (maxOutputTokens ?? this.maxOutputTokens),
      responseTimeoutSeconds: clearResponseTimeoutSeconds
          ? null
          : (responseTimeoutSeconds ?? this.responseTimeoutSeconds),
    );
  }

  factory AgentGenerationOptions.fromJson(Map<String, dynamic> json) {
    final rawTokens = json['maxOutputTokens'] as int?;
    final rawTimeout = json['responseTimeoutSeconds'] as int?;
    return AgentGenerationOptions(
      streamEnabled: json['streamEnabled'] as bool? ?? true,
      maxOutputTokens:
          allowedTokenLimits.contains(rawTokens) ? rawTokens : null,
      responseTimeoutSeconds:
          allowedTimeouts.contains(rawTimeout) ? rawTimeout : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streamEnabled': streamEnabled,
      if (maxOutputTokens != null) 'maxOutputTokens': maxOutputTokens,
      if (responseTimeoutSeconds != null)
        'responseTimeoutSeconds': responseTimeoutSeconds,
    };
  }
}

/// User-controlled execution depth & chat preferences for foreground/background
/// Agent requests.
///
/// Execution depth intentionally exposes model turns only; tool-call limits
/// remain a runtime safety boundary. Model thinking mode/effort is kept
/// strictly separate from execution depth.
final class AgentExecutionSettings {
  AgentExecutionSettings({
    int? maximumModelTurns,
    this.thinkingMode = AgentThinkingMode.followModel,
    this.thinkingEffort = AIThinkingEffort.high,
    this.bookkeepingThinkingMode = AgentThinkingMode.off,
    this.contextWindowMode = AgentContextWindowMode.auto,
    this.generationOptions = const AgentGenerationOptions(),
  })  : automatic = maximumModelTurns == null,
        maximumModelTurns = _normalize(maximumModelTurns ?? standardTurns);

  static const int minimumTurns = 2;
  static const int standardTurns = 4;
  static const int maximumTurns = 8;

  final int maximumModelTurns;
  final bool automatic;
  static const automaticChoice = 0;

  /// Default thinking mode for AI Chat.
  final AgentThinkingMode thinkingMode;

  /// Thinking effort level when [thinkingMode] is [AgentThinkingMode.on] and
  /// the selected model supports discrete effort levels.
  final AIThinkingEffort thinkingEffort;

  /// Thinking mode for non-chat structured bookkeeping extraction (defaults to
  /// `off` when supported so quick billing stays responsive).
  final AgentThinkingMode bookkeepingThinkingMode;

  /// Conversation history window sent to the model.
  final AgentContextWindowMode contextWindowMode;

  /// Streaming, final reply token limit, and response wait timeout options.
  final AgentGenerationOptions generationOptions;

  /// Keeps the number of local actions bounded without exposing a second,
  /// harder-to-understand safety setting in the UI.
  int get maximumToolCalls => maximumModelTurns + 2;

  ({int turns, int calls}) budgetFor(String text, {bool review = false}) {
    if (!automatic) return (turns: maximumModelTurns, calls: maximumToolCalls);
    // This only sets the initial allowance. Every permitted read is available
    // for other phrasings, and actual query progress can extend the allowance.
    final comprehensive = review ||
        RegExp(
          r'复盘|復盤|月度小结|月度小結|月度分析|综合分析|綜合分析|monthly review|comprehensive|month.in.review',
          caseSensitive: false,
        ).hasMatch(text);
    return comprehensive ? (turns: 6, calls: 8) : (turns: 4, calls: 6);
  }

  AgentExecutionSettings copyWith({
    int? maximumModelTurns,
    bool setAutomatic = false,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    AgentThinkingMode? bookkeepingThinkingMode,
    AgentContextWindowMode? contextWindowMode,
    AgentGenerationOptions? generationOptions,
  }) {
    final resolvedTurns = setAutomatic
        ? null
        : (maximumModelTurns ?? (automatic ? null : this.maximumModelTurns));
    return AgentExecutionSettings(
      maximumModelTurns: resolvedTurns,
      thinkingMode: thinkingMode ?? this.thinkingMode,
      thinkingEffort: thinkingEffort ?? this.thinkingEffort,
      bookkeepingThinkingMode:
          bookkeepingThinkingMode ?? this.bookkeepingThinkingMode,
      contextWindowMode: contextWindowMode ?? this.contextWindowMode,
      generationOptions: generationOptions ?? this.generationOptions,
    );
  }

  static int _normalize(int value) => value.clamp(minimumTurns, maximumTurns);
}

abstract interface class AgentExecutionSettingsStore {
  Future<AgentExecutionSettings> read();

  Future<void> setMaximumModelTurns(int value);

  Future<void> setThinkingMode(AgentThinkingMode mode) async {}

  Future<void> setThinkingEffort(AIThinkingEffort effort) async {}

  Future<void> setBookkeepingThinkingMode(AgentThinkingMode mode) async {}

  Future<void> setContextWindowMode(AgentContextWindowMode mode) async {}

  Future<void> setGenerationOptions(AgentGenerationOptions options) async {}
}
