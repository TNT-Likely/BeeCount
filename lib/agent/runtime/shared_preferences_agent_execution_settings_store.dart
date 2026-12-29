import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/providers/ai_provider_config.dart';
import '../../ai/providers/ai_provider_manager.dart';
import 'agent_execution_settings.dart';

final class SharedPreferencesAgentExecutionSettingsStore
    implements AgentExecutionSettingsStore {
  SharedPreferencesAgentExecutionSettingsStore({
    required Future<SharedPreferences> Function() getPreferences,
  }) : _getPreferences = getPreferences;

  static const String key = 'agent_execution_depth_v1';
  static const String thinkingModeKey = 'agent_thinking_mode_v1';
  static const String thinkingEffortKey = 'agent_thinking_effort_v1';
  static const String bookkeepingThinkingModeKey =
      'agent_bookkeeping_thinking_mode_v1';
  static const String contextWindowModeKey = 'agent_context_window_mode_v1';
  static const String generationOptionsKey = 'agent_generation_options_v1';

  final Future<SharedPreferences> Function() _getPreferences;

  @override
  Future<AgentExecutionSettings> read() async {
    final prefs = await _getPreferences();
    final value = prefs.getInt(key);
    final thinkingMode = _parseThinkingMode(
      prefs.getString(thinkingModeKey),
      fallback: AgentThinkingMode.followModel,
    );
    final thinkingEffort =
        AIThinkingEffortX.fromWire(prefs.getString(thinkingEffortKey));
    final bookkeepingThinkingMode = _parseThinkingMode(
      prefs.getString(bookkeepingThinkingModeKey),
      fallback: AgentThinkingMode.off,
    );
    final contextWindowMode =
        AgentContextWindowModeX.fromName(prefs.getString(contextWindowModeKey));
    final generationOptions =
        _parseGenerationOptions(prefs.getString(generationOptionsKey));

    return AgentExecutionSettings(
      maximumModelTurns: value,
      thinkingMode: thinkingMode,
      thinkingEffort: thinkingEffort,
      bookkeepingThinkingMode: bookkeepingThinkingMode,
      contextWindowMode: contextWindowMode,
      generationOptions: generationOptions,
    );
  }

  @override
  Future<void> setMaximumModelTurns(int value) async {
    final prefs = await _getPreferences();
    if (value == AgentExecutionSettings.automaticChoice) {
      if (!await prefs.remove(key)) {
        throw StateError('无法保存 AI 助手执行深度设置。');
      }
      return;
    }
    final normalized =
        AgentExecutionSettings(maximumModelTurns: value).maximumModelTurns;
    final written = await prefs.setInt(key, normalized);
    if (!written) {
      throw StateError('无法保存 AI 助手执行深度设置。');
    }
  }

  @override
  Future<void> setThinkingMode(AgentThinkingMode mode) async {
    final prefs = await _getPreferences();
    final previous = prefs.getString(thinkingModeKey);
    if (!await prefs.setString(thinkingModeKey, mode.name)) {
      throw StateError('无法保存 AI 助手思考模式设置。');
    }
    if (previous != mode.name) {
      _notifyConfigChanged();
    }
  }

  @override
  Future<void> setThinkingEffort(AIThinkingEffort effort) async {
    final prefs = await _getPreferences();
    final previous = prefs.getString(thinkingEffortKey);
    if (!await prefs.setString(thinkingEffortKey, effort.name)) {
      throw StateError('无法保存 AI 助手思考强度设置。');
    }
    if (previous != effort.name) {
      _notifyConfigChanged();
    }
  }

  @override
  Future<void> setBookkeepingThinkingMode(AgentThinkingMode mode) async {
    final prefs = await _getPreferences();
    final previous = prefs.getString(bookkeepingThinkingModeKey);
    if (!await prefs.setString(bookkeepingThinkingModeKey, mode.name)) {
      throw StateError('无法保存记账思考模式设置。');
    }
    if (previous != mode.name) {
      _notifyConfigChanged();
    }
  }

  void _notifyConfigChanged() {
    try {
      AIProviderManager.onConfigChanged?.call();
    } catch (_) {}
  }

  @override
  Future<void> setContextWindowMode(AgentContextWindowMode mode) async {
    final prefs = await _getPreferences();
    if (!await prefs.setString(contextWindowModeKey, mode.name)) {
      throw StateError('无法保存历史对话窗口设置。');
    }
  }

  @override
  Future<void> setGenerationOptions(AgentGenerationOptions options) async {
    final prefs = await _getPreferences();
    final normalized = AgentGenerationOptions.fromJson(options.toJson());
    final encoded = jsonEncode(normalized.toJson());
    if (!await prefs.setString(generationOptionsKey, encoded)) {
      throw StateError('无法保存 AI 助手生成选项设置。');
    }
  }

  static AgentThinkingMode _parseThinkingMode(
    String? raw, {
    required AgentThinkingMode fallback,
  }) =>
      switch (raw) {
        'off' => AgentThinkingMode.off,
        'followModel' => AgentThinkingMode.followModel,
        'on' => AgentThinkingMode.on,
        _ => fallback,
      };

  static AgentGenerationOptions _parseGenerationOptions(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const AgentGenerationOptions();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return AgentGenerationOptions.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
    } on Object {
      // Ignore corrupt device-local preference and fall back to safe defaults.
    }
    return const AgentGenerationOptions();
  }
}
