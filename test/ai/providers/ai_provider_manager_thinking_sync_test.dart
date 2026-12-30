import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AIProviderManager.onConfigChanged = null;
  });

  tearDown(() {
    AIProviderManager.onConfigChanged = null;
  });

  SharedPreferencesAgentExecutionSettingsStore createStore() =>
      SharedPreferencesAgentExecutionSettingsStore(
        getPreferences: SharedPreferences.getInstance,
      );

  group('AIProviderManager 思考设置同步', () {
    test('snapshotForSync 未设置思考 key 时不包含 thinking，避免回推覆盖 server',
        () async {
      final snapshot = await AIProviderManager.snapshotForSync();
      expect(snapshot.containsKey('thinking'), isFalse);
    });

    test('snapshotForSync 仅携带已设置的合法思考字段，且严格排除本机独有执行选项',
        () async {
      final store = createStore();
      await store.setThinkingMode(AgentThinkingMode.on);
      await store.setMaximumModelTurns(6);
      await store.setContextWindowMode(AgentContextWindowMode.last3Turns);
      await store.setGenerationOptions(const AgentGenerationOptions(
        streamEnabled: false,
        maxOutputTokens: 1024,
        responseTimeoutSeconds: 60,
      ));

      final partial = await AIProviderManager.snapshotForSync();
      expect(partial['thinking'], {'thinkingMode': 'on'});

      final encodedPartial = jsonEncode(partial);
      expect(encodedPartial, isNot(contains('agent_execution_depth_v1')));
      expect(encodedPartial, isNot(contains('maximumModelTurns')));
      expect(encodedPartial, isNot(contains('contextWindowMode')));
      expect(encodedPartial, isNot(contains('last3Turns')));
      expect(encodedPartial, isNot(contains('generationOptions')));
      expect(encodedPartial, isNot(contains('maxOutputTokens')));

      await store.setThinkingEffort(AIThinkingEffort.max);
      await store.setBookkeepingThinkingMode(AgentThinkingMode.followModel);

      final full = await AIProviderManager.snapshotForSync();
      expect(full['thinking'], {
        'thinkingMode': 'on',
        'thinkingEffort': 'max',
        'bookkeepingThinkingMode': 'followModel',
      });
    });

    test('snapshotForSync 忽略本地损坏的思考枚举值', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey: 'bogus',
        SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey: 'ultra',
        SharedPreferencesAgentExecutionSettingsStore.bookkeepingThinkingModeKey:
            'invalid',
      });

      final snapshot = await AIProviderManager.snapshotForSync();
      expect(snapshot.containsKey('thinking'), isFalse);
    });

    test('applyFromServer 落地合法思考字段且不触发 onConfigChanged', () async {
      var callbackCount = 0;
      AIProviderManager.onConfigChanged = () => callbackCount++;

      await AIProviderManager.applyFromServer({
        'thinking': {
          'thinkingMode': 'on',
          'thinkingEffort': 'low',
          'bookkeepingThinkingMode': 'followModel',
        },
      });

      expect(callbackCount, 0);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
        ),
        'on',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
        ),
        'low',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore
              .bookkeepingThinkingModeKey,
        ),
        'followModel',
      );

      final readBack = await createStore().read();
      expect(readBack.thinkingMode, AgentThinkingMode.on);
      expect(readBack.thinkingEffort, AIThinkingEffort.low);
      expect(readBack.bookkeepingThinkingMode, AgentThinkingMode.followModel);
    });

    test('applyFromServer 忽略非法思考枚举值与错误类型且不覆盖已有合法本地值',
        () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey: 'off',
        SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey: 'max',
        SharedPreferencesAgentExecutionSettingsStore.bookkeepingThinkingModeKey:
            'on',
      });

      await AIProviderManager.applyFromServer({
        'thinking': {
          'thinkingMode': 'invalid_mode',
          'thinkingEffort': 'medium',
          'bookkeepingThinkingMode': 123,
        },
      });

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
        ),
        'off',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
        ),
        'max',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore
              .bookkeepingThinkingModeKey,
        ),
        'on',
      );

      // 非法字段与合法字段混合时，合法字段仍正常应用
      await AIProviderManager.applyFromServer({
        'thinking': {
          'thinkingMode': 'followModel',
          'thinkingEffort': 'ultra',
          'bookkeepingThinkingMode': 'off',
        },
      });

      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
        ),
        'followModel',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
        ),
        'max',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore
              .bookkeepingThinkingModeKey,
        ),
        'off',
      );

      // 缺省 thinking 字段或非 Map 时保持本地值不变
      await AIProviderManager.applyFromServer({'strategy': 'cloud_first'});
      await AIProviderManager.applyFromServer({'thinking': 'not-a-map'});
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
        ),
        'followModel',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
        ),
        'max',
      );
      expect(
        prefs.getString(
          SharedPreferencesAgentExecutionSettingsStore
              .bookkeepingThinkingModeKey,
        ),
        'off',
      );
    });
  });

  group('SharedPreferencesAgentExecutionSettingsStore 同步触发边界', () {
    test('修改思考三项触发 onConfigChanged，相同值不重复触发，回调异常不阻断本地保存',
        () async {
      var callbackCount = 0;
      AIProviderManager.onConfigChanged = () => callbackCount++;
      final store = createStore();

      await store.setThinkingMode(AgentThinkingMode.on);
      expect(callbackCount, 1);
      // 相同值不重复触发
      await store.setThinkingMode(AgentThinkingMode.on);
      expect(callbackCount, 1);

      await store.setThinkingEffort(AIThinkingEffort.max);
      expect(callbackCount, 2);
      await store.setThinkingEffort(AIThinkingEffort.max);
      expect(callbackCount, 2);

      await store.setBookkeepingThinkingMode(AgentThinkingMode.followModel);
      expect(callbackCount, 3);
      await store.setBookkeepingThinkingMode(AgentThinkingMode.followModel);
      expect(callbackCount, 3);

      // onConfigChanged 抛错时本地仍写入成功
      AIProviderManager.onConfigChanged = () => throw StateError('sync error');
      await store.setThinkingMode(AgentThinkingMode.off);
      expect((await store.read()).thinkingMode, AgentThinkingMode.off);
    });

    test('修改本机独有执行选项不会触发 onConfigChanged', () async {
      var callbackCount = 0;
      AIProviderManager.onConfigChanged = () => callbackCount++;
      final store = createStore();

      await store.setMaximumModelTurns(6);
      await store.setMaximumModelTurns(AgentExecutionSettings.automaticChoice);
      await store.setContextWindowMode(AgentContextWindowMode.onlyCurrent);
      await store.setGenerationOptions(const AgentGenerationOptions(
        streamEnabled: false,
        maxOutputTokens: 512,
        responseTimeoutSeconds: 30,
      ));

      expect(callbackCount, 0);
    });
  });
}
