import 'dart:convert';
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/agent_assistant_settings_page.dart';
import 'package:beecount/pages/ai/ai_settings_page.dart';
import 'package:beecount/pages/ai/settings/bindings/ai_settings_controls.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/services/ai/ai_chat_run_manager.dart';
import 'package:beecount/services/ai/task_center/ai_task_models.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ProviderContainer container;
  late SharedPreferences prefs;
  late BeeDatabase db;

  Future<void> initialize({
    bool enabled = false,
    bool onDevice = false,
    bool onDeviceChat = false,
    bool onDeviceVision = false,
    bool onDeviceSpeech = false,
    AICapabilityBinding? binding,
    AgentThinkingMode? thinkingMode,
    List<Override> overrides = const [],
  }) async {
    SharedPreferences.setMockInitialValues({
      AIConstants.keyAiBillExtractionEnabled: enabled,
      if (onDeviceChat) 'ai_chat_on_device_v1': true,
      if (onDevice) 'ai_text_on_device_v1': true,
      if (onDeviceVision) 'ai_vision_on_device_v1': true,
      if (onDeviceSpeech) 'ai_speech_on_device_v1': true,
      if (binding != null)
        'ai_capability_binding_v2': jsonEncode(binding.toJson()),
      if (thinkingMode != null)
        SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey:
            thinkingMode.name,
      'ai_providers_v2': jsonEncode([
        AIServiceProviderConfig.zhipuDefault.toJson(),
        AIServiceProviderConfig(
                id: 'qa-text',
                name: '仅文本测试服务',
                apiKey: 'sk-qa-text',
                baseUrl: 'https://api.deepseek.com',
                textModel: 'deepseek-chat',
                createdAt: DateTime(2026))
            .toJson(),
        AIServiceProviderConfig(
                id: 'qa-vision',
                name: '仅图片测试服务',
                apiKey: 'sk-qa-vision',
                baseUrl: 'https://api.example.com/v1',
                visionModel: 'test-vision',
                createdAt: DateTime(2026))
            .toJson(),
      ]),
    });
    prefs = await SharedPreferences.getInstance();
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        ...overrides,
      ],
    );
    await container.read(aiConfigProvider.notifier).ensureLoaded();
  }

  tearDown(() async {
    container.dispose();
    await db.close();
    AIProviderManager.onConfigChanged = null;
  });

  Future<void> open(WidgetTester t, {bool narrow = false}) async {
    t.view.physicalSize = narrow ? const Size(320, 568) : const Size(398, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(
                brightness: narrow ? Brightness.dark : Brightness.light),
            locale: narrow ? const Locale('en') : const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(narrow ? 1.4 : 1)),
                child: child!),
            home: const AISettingsPage())));
    await t.pumpAndSettle();
  }

  AppLocalizations l(WidgetTester t) =>
      AppLocalizations.of(t.element(find.byType(AISettingsPage)));

  Future<void> tapFinder(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String text) =>
      tapFinder(t, find.text(text).last);

  testWidgets('原授权完整弹窗取消不启用/同意落库及重新加载', (t) async {
    await initialize();
    await open(t);
    final s = l(t);
    await tap(t, s.aiEnableTitle);
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(find.text(s.aiConsentBody), findsOneWidget);
    await tap(t, s.commonCancel);
    expect(container.read(aiConfigProvider).enabled, isFalse);
    expect(await AiPrivacyConsentStore.isConsented(), isFalse);
    await tap(t, s.aiEnableTitle);
    await tap(t, s.aiConsentAgree);
    expect(await AiPrivacyConsentStore.isConsented(), isTrue);
    expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isTrue);
    await tap(t, s.aiEnableTitle);
    final reopened = ProviderContainer();
    await reopened.read(aiConfigProvider.notifier).ensureLoaded();
    expect(reopened.read(aiConfigProvider).enabled, isFalse);
    reopened.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets('升级前已开启而未授权仍补弹，拒绝关闭', (t) async {
    await initialize(enabled: true);
    await open(t);
    final s = l(t);
    expect(find.text(s.aiConsentBody), findsOneWidget);
    await tap(t, s.commonCancel);
    expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isFalse);
  });

  testWidgets('仅图片理解选用本机时，重开设置保留 AI 开关', (t) async {
    await initialize(enabled: true, onDeviceVision: true);
    await open(t);
    expect(find.text(l(t).aiConsentBody), findsNothing);
    expect(container.read(aiConfigProvider).enabled, isTrue);
    expect(await AiPrivacyConsentStore.isConsented(), isFalse);
  });

  testWidgets('仅语音转文字选用本机时，重开显示语音模型并保留 AI 开关', (t) async {
    await initialize(enabled: true, onDeviceSpeech: true);
    await open(t);
    final s = l(t);
    expect(find.text(s.aiConsentBody), findsNothing);
    expect(container.read(aiConfigProvider).enabled, isTrue);
    expect(await AiPrivacyConsentStore.isConsented(), isFalse);
    expect(
      find.descendant(
        of: find.byKey(const Key('ai-scene-row-speech')),
        matching: find.text('SenseVoice Small · ${s.aiOnDeviceUnsupported}'),
      ),
      findsOneWidget,
    );
    expect(await AIProviderManager.isOnDeviceSelected(AICapabilityType.speech),
        isTrue);
  });

  testWidgets('四场景按场景选择模型、过滤候选、单场景授权与取消保存原绑定', (t) async {
    await initialize();
    await open(t);
    final s = l(t);

    // 服务商摘要统计已配置的有效云端服务商数量（排除未配 API Key 的智谱默认与本机）
    expect(find.text(s.aiSettingsProviderManageSubtitle), findsOneWidget);
    expect(find.text(s.aiSettingsProviderConfiguredCount(2)), findsOneWidget);

    // 4 场景标题与分组标题
    expect(find.text(s.aiSceneSectionTitle), findsOneWidget);
    expect(find.byKey(const Key('ai-scene-row-chat')), findsOneWidget);
    expect(find.byKey(const Key('ai-scene-row-text')), findsOneWidget);
    expect(find.byKey(const Key('ai-scene-row-vision')), findsOneWidget);
    expect(find.byKey(const Key('ai-scene-row-speech')), findsOneWidget);

    // 文字记账：仅列出支持文本的有效云端模型
    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    expect(find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('scene-model-qa-vision-test-vision')),
        findsNothing);
    await tapFinder(
        t, find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')));
    expect(find.text(s.aiSceneConsentTextBody), findsOneWidget);
    await tapFinder(t, find.byKey(const ValueKey('ai-scene-consent-cancel')));
    expect((await AIProviderManager.getCapabilityBinding()).textProviderId,
        'zhipu_glm');

    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    await tapFinder(
        t, find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')));
    await tapFinder(t, find.byKey(const ValueKey('ai-scene-consent-agree')));
    final textBinding = await AIProviderManager.getCapabilityBinding();
    expect(textBinding.textProviderId, 'qa-text');
    expect(textBinding.textModelId, 'deepseek-chat');

    // 图片记账：仅列出支持视觉的有效云端模型
    await tapFinder(t, find.byKey(const Key('ai-scene-row-vision')));
    expect(find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')),
        findsNothing);
    expect(find.byKey(const ValueKey('scene-model-qa-vision-test-vision')),
        findsOneWidget);
    await tapFinder(
        t, find.byKey(const ValueKey('scene-model-qa-vision-test-vision')));
    expect(find.text(s.aiSceneConsentVisionBody), findsOneWidget);
    await tapFinder(t, find.byKey(const ValueKey('ai-scene-consent-agree')));
    final visionBinding = await AIProviderManager.getCapabilityBinding();
    expect(visionBinding.visionProviderId, 'qa-vision');
    expect(visionBinding.visionModelId, 'test-vision');

    // 语音转文字：无可用语音云端模型，关闭后原绑定不变
    final before = prefs.getString('ai_capability_binding_v2');
    await tapFinder(t, find.byKey(const Key('ai-scene-row-speech')));
    expect(find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')),
        findsNothing);
    expect(find.byKey(const ValueKey('scene-model-qa-vision-test-vision')),
        findsNothing);
    expect(find.text(s.aiProviderEmpty), findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(prefs.getString('ai_capability_binding_v2'), before);

    // AI 聊天行点击进入聊天设置页
    await tapFinder(t, find.byKey(const Key('ai-scene-row-chat')));
    expect(find.byType(AgentAssistantSettingsPage), findsOneWidget);
    await t.tap(find.byType(BeeBackButton));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('AI 聊天行展示模型思考简标且语音流水线透明说明区分全本机与混合', (t) async {
    await initialize(
      enabled: true,
      onDeviceSpeech: true,
      binding: const AICapabilityBinding(
        chatProviderId: 'qa-text',
        chatModelId: 'deepseek-chat',
        textProviderId: 'qa-text',
        textModelId: 'deepseek-chat',
        visionProviderId: 'qa-vision',
        visionModelId: 'test-vision',
        speechProviderId: 'zhipu_glm',
      ),
      thinkingMode: AgentThinkingMode.off,
    );
    await open(t);
    final s = l(t);

    expect(
      find.descendant(
        of: find.byKey(const Key('ai-scene-row-chat')),
        matching: find.text('deepseek-chat · ${s.aiThinkingFastLabel}'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('ai-speech-pipeline-note')),
        matching:
            find.text(s.aiSpeechPipelineMixedNote(s.aiRouteLocalTag, '仅文本测试服务')),
      ),
      findsOneWidget,
    );

    // 切到全本机后显示全本机说明
    await prefs.setBool('ai_text_on_device_v1', true);
    container.read(aiCapabilityBindingRefreshProvider.notifier).state++;
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('ai-speech-pipeline-note')),
        matching: find.text(s.aiSpeechPipelineAllLocalNote),
      ),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('任务中心入口显示活跃对话数，高级设置折叠提示词且保留旧策略', (t) async {
    await initialize(
      overrides: [
        aiAttentionSummaryProvider.overrideWithValue(
          const AiAttentionSummary(
            taskSummary: AiTaskSummaryCounts.empty,
            chatSummary: AiChatRunsSummary(runningCount: 2),
          ),
        ),
      ],
    );
    await prefs.setString(AIConstants.keyAiStrategy, 'cloud_only');
    await open(t);
    final s = l(t);

    expect(find.byKey(const Key('ai-settings-task-center-row')), findsOneWidget);
    expect(find.text(s.aiSettingsTaskCenterTitle), findsOneWidget);
    expect(find.text(s.aiSettingsTaskCenterActiveCount(2)), findsOneWidget);

    expect(find.byType(AISettingsAdvancedCard), findsOneWidget);
    await tap(t, s.aiPromptAdvancedSettings);
    expect(find.text(s.aiStrategyTitle), findsNothing);
    expect(find.byType(BeeRadioTile<AIStrategy>), findsNothing);
    expect(prefs.getString(AIConstants.keyAiStrategy), 'cloud_only');
    expect(find.text(s.aiPromptEditEntry), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('320英文深色140%授权与长场景标签和流水线说明不溢出', (t) async {
    await initialize(
      binding: const AICapabilityBinding(
        chatProviderId: 'qa-text',
        chatModelId: 'deepseek-chat',
        textProviderId: 'qa-text',
        textModelId: 'deepseek-chat',
        visionProviderId: 'qa-vision',
        visionModelId: 'test-vision',
        speechProviderId: 'zhipu_glm',
      ),
      thinkingMode: AgentThinkingMode.on,
    );
    await open(t, narrow: true);
    final s = l(t);
    await tap(t, s.aiEnableTitle);
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(t.takeException(), isNull);
    await tap(t, s.commonCancel);
    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    expect(t.takeException(), isNull);
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await tap(t, s.aiPromptAdvancedSettings);
    expect(t.takeException(), isNull);
  });

  testWidgets('本机模型不可用仍显示原绑定，可以显式切换云端', (t) async {
    await initialize(enabled: true, onDevice: true);
    await open(t);
    final s = l(t);
    expect(find.byType(BeeDialog), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('ai-scene-row-text')),
        matching: find.text('Qwen3.5 2B · ${s.aiOnDeviceUnsupported}'),
      ),
      findsOneWidget,
    );
    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    if (const String.fromEnvironment('BEECOUNT_LOCAL_AI_MODEL') != '0.8b') {
      const mini = 'MiniCPM-V 4.7 1B';
      final miniRow =
          find.byKey(const ValueKey('scene-model-beecount_on_device-$mini'));
      expect(
          find.descendant(
              of: miniRow,
              matching: find
                  .text('${s.aiRouteLocalTag} · ${s.aiOnDeviceUnsupported}')),
          findsOneWidget);
      await tapFinder(t, miniRow);
      expect(find.text(mini), findsOneWidget);
      expect(find.text('Qwen3.5 2B'), findsNothing);
      await t.tap(find.byType(BeeBackButton));
      await t.pumpAndSettle();
      expect(
          (await AIProviderManager.resolveSceneSelection(AICapabilityType.text))
              ?.modelId,
          'Qwen3.5 2B');
      await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    }
    await tapFinder(
        t,
        find.byKey(
            const ValueKey('scene-model-beecount_on_device-Qwen3.5 2B')));
    expect(find.text(s.aiOnDeviceUnsupported), findsOneWidget);
    await t.tap(find.byType(BeeBackButton));
    await t.pumpAndSettle();
    expect(await AIProviderManager.isOnDeviceTextSelected(), isTrue);

    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    await tapFinder(
        t, find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')));
    await tapFinder(t, find.byKey(const ValueKey('ai-scene-consent-cancel')));
    expect(await AIProviderManager.isOnDeviceTextSelected(), isTrue);

    await tapFinder(t, find.byKey(const Key('ai-scene-row-text')));
    await tapFinder(
        t, find.byKey(const ValueKey('scene-model-qa-text-deepseek-chat')));
    await tapFinder(t, find.byKey(const ValueKey('ai-scene-consent-agree')));
    expect(await AIProviderManager.isOnDeviceTextSelected(), isFalse);
    expect((await AIProviderManager.getCapabilityBinding()).textProviderId,
        'qa-text');
  });
}
