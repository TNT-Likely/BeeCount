import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('uses the standard depth until a valid local preference is saved',
      () async {
    final store = SharedPreferencesAgentExecutionSettingsStore(
      getPreferences: SharedPreferences.getInstance,
    );

    final initial = await store.read();
    expect(initial.automatic, isTrue);
    expect(initial.maximumModelTurns, 4);
    expect(initial.thinkingMode, AgentThinkingMode.followModel);
    expect(initial.thinkingEffort, AIThinkingEffort.high);
    expect(initial.bookkeepingThinkingMode, AgentThinkingMode.off);
    expect(initial.contextWindowMode, AgentContextWindowMode.auto);
    expect(initial.generationOptions.streamEnabled, isTrue);
    expect(initial.generationOptions.maxOutputTokens, isNull);
    expect(initial.generationOptions.responseTimeoutSeconds, isNull);

    await store.setMaximumModelTurns(6);

    final updated = await store.read();
    expect(updated.automatic, isFalse);
    expect(updated.maximumModelTurns, 6);
  });

  test('normalizes an unsafe persisted execution depth to the supported range',
      () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesAgentExecutionSettingsStore.key: 99,
    });
    final store = SharedPreferencesAgentExecutionSettingsStore(
      getPreferences: SharedPreferences.getInstance,
    );

    expect((await store.read()).maximumModelTurns, 8);
  });

  test('persists thinking mode, effort, bookkeeping mode, context and options',
      () async {
    final store = SharedPreferencesAgentExecutionSettingsStore(
      getPreferences: SharedPreferences.getInstance,
    );

    await store.setThinkingMode(AgentThinkingMode.on);
    await store.setThinkingEffort(AIThinkingEffort.max);
    await store.setBookkeepingThinkingMode(AgentThinkingMode.followModel);
    await store.setContextWindowMode(AgentContextWindowMode.last3Turns);
    await store.setGenerationOptions(const AgentGenerationOptions(
      streamEnabled: false,
      maxOutputTokens: 1024,
      responseTimeoutSeconds: 120,
    ));

    final readBack = await store.read();
    expect(readBack.thinkingMode, AgentThinkingMode.on);
    expect(readBack.thinkingEffort, AIThinkingEffort.max);
    expect(readBack.bookkeepingThinkingMode, AgentThinkingMode.followModel);
    expect(readBack.contextWindowMode, AgentContextWindowMode.last3Turns);
    expect(readBack.generationOptions.streamEnabled, isFalse);
    expect(readBack.generationOptions.maxOutputTokens, 1024);
    expect(readBack.generationOptions.responseTimeoutSeconds, 120);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey),
      'on',
    );
    expect(
      prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey),
      'max',
    );
    expect(
      prefs.getString(SharedPreferencesAgentExecutionSettingsStore
          .bookkeepingThinkingModeKey),
      'followModel',
    );
    expect(
      prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.contextWindowModeKey),
      'last3Turns',
    );

    // Switching back to off & low & onlyCurrent
    await store.setThinkingMode(AgentThinkingMode.off);
    await store.setThinkingEffort(AIThinkingEffort.low);
    await store.setBookkeepingThinkingMode(AgentThinkingMode.off);
    await store.setContextWindowMode(AgentContextWindowMode.onlyCurrent);
    await store.setGenerationOptions(const AgentGenerationOptions());

    final reset = await store.read();
    expect(reset.thinkingMode, AgentThinkingMode.off);
    expect(reset.thinkingEffort, AIThinkingEffort.low);
    expect(reset.bookkeepingThinkingMode, AgentThinkingMode.off);
    expect(reset.contextWindowMode, AgentContextWindowMode.onlyCurrent);
    expect(reset.generationOptions.streamEnabled, isTrue);
    expect(reset.generationOptions.maxOutputTokens, isNull);
    expect(reset.generationOptions.responseTimeoutSeconds, isNull);
  });

  test('falls back safely on corrupt or unknown persisted preference values',
      () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey: 'invalid',
      SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey: 'ultra',
      SharedPreferencesAgentExecutionSettingsStore.bookkeepingThinkingModeKey:
          'bogus',
      SharedPreferencesAgentExecutionSettingsStore.contextWindowModeKey: 'all',
      SharedPreferencesAgentExecutionSettingsStore.generationOptionsKey:
          '{not-valid-json',
    });
    final store = SharedPreferencesAgentExecutionSettingsStore(
      getPreferences: SharedPreferences.getInstance,
    );

    final settings = await store.read();
    expect(settings.thinkingMode, AgentThinkingMode.followModel);
    expect(settings.thinkingEffort, AIThinkingEffort.high);
    expect(settings.bookkeepingThinkingMode, AgentThinkingMode.off);
    expect(settings.contextWindowMode, AgentContextWindowMode.auto);
    expect(settings.generationOptions.streamEnabled, isTrue);
    expect(settings.generationOptions.maxOutputTokens, isNull);
    expect(settings.generationOptions.responseTimeoutSeconds, isNull);
  });
}
