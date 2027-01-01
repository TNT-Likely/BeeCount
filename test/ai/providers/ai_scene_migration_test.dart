import 'dart:convert';

import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/ai/local/on_device_model.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_model_discovery_service.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/services/ai/ai_chat_request_options.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AIServiceProviderConfig deepseekConfig() => AIServiceProviderConfig(
        id: 'deepseek_1',
        name: 'DeepSeek',
        apiKey: 'sk-synthetic-deepseek',
        baseUrl: 'https://api.deepseek.com',
        textModel: 'deepseek-chat',
        templateId: AIProviderTemplates.deepseekId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: AIProviderTemplates.deepseek.suggestedModels,
        createdAt: DateTime.utc(2026, 1, 1),
      );

  AIServiceProviderConfig aliyunConfig() => AIServiceProviderConfig(
        id: 'aliyun_1',
        name: '阿里云百炼',
        apiKey: 'sk-synthetic-aliyun',
        baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
        textModel: 'qwen-plus',
        visionModel: 'qwen-vl-plus',
        templateId: AIProviderTemplates.aliyunBailianId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: AIProviderTemplates.aliyunBailian.suggestedModels,
        createdAt: DateTime.utc(2026, 1, 2),
      );

  AIServiceProviderConfig siliconflowConfig() => AIServiceProviderConfig(
        id: 'sf_1',
        name: '硅基流动',
        apiKey: 'sk-synthetic-sf',
        baseUrl: 'https://api.siliconflow.cn/v1',
        textModel: 'Qwen/Qwen3-8B',
        visionModel: 'Qwen/Qwen2.5-VL-7B-Instruct',
        audioModel: 'FunAudioLLM/SenseVoiceSmall',
        templateId: AIProviderTemplates.siliconflowId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: AIProviderTemplates.siliconflow.suggestedModels,
        createdAt: DateTime.utc(2026, 1, 3),
      );

  setUp(() {
    AIProviderManager.onConfigChanged = null;
    SharedPreferences.setMockInitialValues({});
  });

  group('3-capability to 4-scene upgrade migration', () {
    test(
        'copies effective on-device text binding to chat, then allows switching only chat to cloud',
        () async {
      final ds = deepseekConfig();
      var syncPushes = 0;
      AIProviderManager.onConfigChanged = () => syncPushes++;

      SharedPreferences.setMockInitialValues({
        'ai_text_on_device_v1': true,
        'ai_vision_on_device_v1': true,
        'ai_speech_on_device_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          textProviderId: 'zhipu_glm',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      // First read triggers idempotent migration without noisy sync push.
      final effectiveBefore =
          await AIProviderManager.getEffectiveCapabilityBinding();
      expect(syncPushes, 0);
      expect(effectiveBefore.chatProviderId, AIServiceProviderConfig.onDeviceId);
      expect(effectiveBefore.textProviderId, AIServiceProviderConfig.onDeviceId);
      expect(
          effectiveBefore.visionProviderId, AIServiceProviderConfig.onDeviceId);
      expect(
          effectiveBefore.speechProviderId, AIServiceProviderConfig.onDeviceId);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('ai_chat_route_migrated_v1'), isTrue);
      expect(prefs.getBool('ai_chat_on_device_v1'), isTrue);

      // Now explicitly switch ONLY chat to DeepSeek cloud.
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: ds.id,
        modelId: 'deepseek-chat',
      );
      expect(syncPushes, 1);

      final chatSelection =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      final textSelection =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.text);
      final visionSelection = await AIProviderManager.resolveSceneSelection(
          AICapabilityType.vision);
      final speechSelection = await AIProviderManager.resolveSceneSelection(
          AICapabilityType.speech);

      expect(chatSelection!.isOnDevice, isFalse);
      expect(chatSelection.provider.id, ds.id);
      expect(chatSelection.modelId, 'deepseek-chat');

      // Text, vision, speech MUST all stay on-device!
      expect(textSelection!.isOnDevice, isTrue);
      expect(visionSelection!.isOnDevice, isTrue);
      expect(speechSelection!.isOnDevice, isTrue);
      expect(await AIProviderManager.isOnDeviceChatSelected(), isFalse);
      expect(await AIProviderManager.isOnDeviceTextSelected(), isTrue);
      expect(await AIProviderManager.hasOnDeviceBinding(), isTrue);

      // Subsequent migration calls must NOT revert chat back to on-device.
      await AIProviderManager.ensureChatSceneMigrated();
      final chatSelectionAgain =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      expect(chatSelectionAgain!.provider.id, ds.id);
      expect(chatSelectionAgain.isOnDevice, isFalse);
    });

    test(
        'switching chat to cloud before first read still migrates safely without reverting later',
        () async {
      final ds = deepseekConfig();
      SharedPreferences.setMockInitialValues({
        'ai_text_on_device_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          textProviderId: 'zhipu_glm',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: ds.id,
        modelId: 'deepseek-reasoner',
      );

      final chat =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      final text =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.text);
      expect(chat!.provider.id, ds.id);
      expect(chat.modelId, 'deepseek-reasoner');
      expect(text!.isOnDevice, isTrue);
    });

    test('copies cloud text provider and model into chat on upgrade', () async {
      final aliyun = aliyunConfig();
      SharedPreferences.setMockInitialValues({
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          aliyun.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          textProviderId: 'aliyun_1',
          textModelId: 'qwen-flash',
          visionProviderId: 'aliyun_1',
          visionModelId: 'qwen-vl-plus',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final chat =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      expect(chat!.provider.id, 'aliyun_1');
      expect(chat.modelId, 'qwen-flash');

      // Changing chat model does not affect text model.
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: 'aliyun_1',
        modelId: 'qwen-plus',
      );
      expect(
        (await AIProviderManager.resolveSceneSelection(AICapabilityType.chat))!
            .modelId,
        'qwen-plus',
      );
      expect(
        (await AIProviderManager.resolveSceneSelection(AICapabilityType.text))!
            .modelId,
        'qwen-flash',
      );
    });
  });

  group('Multi-model selection, speech pipeline & Zone isolation', () {
    test('withChatRequest locks chat and nested text calls inside Zone',
        () async {
      final ds = deepseekConfig();
      final aliyun = aliyunConfig();
      SharedPreferences.setMockInitialValues({
        'ai_text_on_device_v1': true,
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
          aliyun.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'deepseek_1',
          chatModelId: 'deepseek-chat',
          textProviderId: 'zhipu_glm',
          visionProviderId: 'aliyun_1',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final lockedSelection = ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-reasoner',
        modelEntry: ds.findSavedModel('deepseek-reasoner'),
      );
      final options = AiChatRequestOptions(
        selection: lockedSelection,
        thinkingMode: AgentThinkingMode.on,
        isOneOff: true,
      );

      expect(AIProviderManager.currentChatRequestOptions, isNull);

      await AIProviderManager.withChatRequest(options, () async {
        expect(AIProviderManager.currentChatRequestOptions, same(options));
        expect(AIProviderManager.isOnDeviceTextRequest(), isFalse);

        // Even if user changes global chat setting mid-turn...
        await AIProviderManager.setSceneSelection(
          AICapabilityType.chat,
          providerId: aliyun.id,
          modelId: 'qwen-plus',
        );

        // Both chat AND nested text (e.g. context summary) stay locked!
        final chatInZone = await AIProviderManager.resolveSceneSelection(
          AICapabilityType.chat,
        );
        final textInZone = await AIProviderManager.resolveSceneSelection(
          AICapabilityType.text,
        );
        final legacyProviderInZone =
            await AIProviderManager.getProviderForCapability(
          AICapabilityType.text,
        );

        expect(chatInZone!.provider.id, ds.id);
        expect(chatInZone.modelId, 'deepseek-reasoner');
        expect(textInZone!.provider.id, ds.id);
        expect(textInZone.modelId, 'deepseek-reasoner');
        expect(legacyProviderInZone!.id, ds.id);
        expect(legacyProviderInZone.textModel, 'deepseek-reasoner');

        // Nested withTextProvider must also remain pinned to the chat selection.
        await AIProviderManager.withTextProvider(() async {
          expect(
            (await AIProviderManager.getProviderForCapability(
                    AICapabilityType.text))!
                .id,
            ds.id,
          );
          expect(AIProviderManager.isOnDeviceTextRequest(), isFalse);
        });
      });

      // Outside Zone, normal bindings resume.
      expect(AIProviderManager.currentChatRequestOptions, isNull);
      expect(AIProviderManager.isOnDeviceTextRequest(), isFalse);
      expect(
        (await AIProviderManager.resolveSceneSelection(AICapabilityType.chat))!
            .provider
            .id,
        aliyun.id,
      );
      expect(
        (await AIProviderManager.resolveSceneSelection(AICapabilityType.text))!
            .isOnDevice,
        isTrue,
      );

      // Verify on-device selection inside withChatRequest reflects in isOnDeviceTextRequest.
      final onDeviceSelection = ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: AIProviderManager.onDeviceConfig,
        modelId: AIProviderManager.onDeviceConfig.textModel,
      );
      await AIProviderManager.withChatRequest(
        AiChatRequestOptions(selection: onDeviceSelection),
        () async {
          expect(AIProviderManager.isOnDeviceTextRequest(), isTrue);
          expect(
            (await AIProviderManager.resolveSceneSelection(
                    AICapabilityType.text))!
                .isOnDevice,
            isTrue,
          );
        },
      );
    });

    test('resolveSpeechPipeline reports both speech and text stages accurately',
        () async {
      final sf = siliconflowConfig();
      SharedPreferences.setMockInitialValues({
        'ai_text_on_device_v1': true,
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          sf.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'sf_1',
          textProviderId: 'sf_1',
          visionProviderId: 'sf_1',
          speechProviderId: 'sf_1',
          speechModelId: 'FunAudioLLM/SenseVoiceSmall',
        ).toJson()),
      });

      final pipeline = await AIProviderManager.resolveSpeechPipeline();
      expect(pipeline, isNotNull);
      expect(pipeline!.speech.provider.id, 'sf_1');
      expect(pipeline.speech.modelId, 'FunAudioLLM/SenseVoiceSmall');
      expect(pipeline.textExtraction.isOnDevice, isTrue);
      expect(pipeline.allOnDevice, isFalse);
    });

    test('scenesUsingProvider filters by providerId and optional modelId',
        () async {
      final aliyun = aliyunConfig();
      SharedPreferences.setMockInitialValues({
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          aliyun.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'aliyun_1',
          chatModelId: 'qwen-plus',
          textProviderId: 'aliyun_1',
          textModelId: 'qwen-flash',
          visionProviderId: 'aliyun_1',
          visionModelId: 'qwen-vl-plus',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      expect(
        await AIProviderManager.scenesUsingProvider('aliyun_1'),
        [
          AICapabilityType.chat,
          AICapabilityType.text,
          AICapabilityType.vision,
        ],
      );
      expect(
        await AIProviderManager.scenesUsingProvider(
          'aliyun_1',
          modelId: 'qwen-flash',
        ),
        [AICapabilityType.text],
      );
      expect(
        await AIProviderManager.scenesUsingProvider(
          'aliyun_1',
          modelId: 'qwen-turbo',
        ),
        isEmpty,
      );
    });

    test(
        'effectiveModels preserves explicit savedModels capabilities without resurrecting chatTools while remaining legacy-compatible',
        () {
      // Explicit savedModels entry with toolsOk=false (chatTools removed) must NOT regain chatTools.
      final verifiedNoTools = AIServiceProviderConfig(
        id: 'ds_1',
        name: 'DeepSeek',
        apiKey: 'sk-ds',
        baseUrl: 'https://api.deepseek.com',
        textModel: 'plain-chat',
        savedModels: const [
          AIModelEntry(
            id: 'plain-chat',
            capabilities: {AIModelCapability.text},
            verified: true,
          ),
        ],
        createdAt: DateTime.utc(2026),
      );
      final resolved = verifiedNoTools.findSavedModel('plain-chat')!;
      expect(resolved.supportsText, isTrue);
      expect(resolved.supportsChatTools, isFalse);

      // Unverified manual model must also keep its explicit capabilities without fake chatTools.
      final manualUnverified = verifiedNoTools.copyWith(
        savedModels: const [
          AIModelEntry(
            id: 'plain-chat',
            capabilities: {AIModelCapability.text, AIModelCapability.thinking},
            thinkingControl: AIModelThinkingControl.toggle,
            verified: false,
          ),
        ],
      );
      final resolvedManual = manualUnverified.findSavedModel('plain-chat')!;
      expect(resolvedManual.supportsChatTools, isFalse);
      expect(resolvedManual.supportsThinking, isTrue);

      // Pure legacy config (savedModels empty) with shared text/vision model merges both capabilities.
      final legacyOnly = AIServiceProviderConfig(
        id: 'legacy_1',
        name: 'Legacy',
        apiKey: 'sk-legacy',
        baseUrl: 'https://self-hosted.invalid/v1',
        textModel: 'multi-model',
        visionModel: 'multi-model',
        audioModel: 'asr-model',
        savedModels: const [],
        createdAt: DateTime.utc(2025),
      );
      final multi = legacyOnly.findSavedModel('multi-model')!;
      expect(multi.supportsText, isTrue);
      expect(multi.supportsChatTools, isTrue);
      expect(multi.supportsVision, isTrue);
      expect(legacyOnly.findSavedModel('asr-model')!.supportsSpeech, isTrue);
    });

    test(
        'scenesUsingProvider ignores unconfigured providers on model removal and allows replacing implicit default models via draftProvider',
        () async {
      // Fresh install: zhipu_glm has empty API key (!isValid), defaultBinding points all 4 scenes to zhipu_glm.
      SharedPreferences.setMockInitialValues({
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(
          AICapabilityBinding.defaultBinding.toJson(),
        ),
      });

      expect(
        await AIProviderManager.scenesUsingProvider(
          'zhipu_glm',
          modelId: 'glm-4-flash',
        ),
        isEmpty,
      );
      expect(
        await AIProviderManager.scenesUsingProvider(
          'zhipu_glm',
          modelId: 'glm-4v-flash',
        ),
        isEmpty,
      );
      // Deleting whole provider still reports bound scenes unless ignoreUnconfigured is true.
      expect(
        await AIProviderManager.scenesUsingProvider('zhipu_glm'),
        AICapabilityType.values,
      );

      // Configured zhipu_glm with implicit binding (no explicit *ModelId).
      final configuredZhipu = AIServiceProviderConfig.zhipuDefault.copyWith(
        apiKey: 'sk-zhipu-valid',
      );
      await AIProviderManager.updateProvider(configuredZhipu);

      // Draft has replacement glm-4.5-flash alongside glm-4-flash -> removing glm-4-flash is allowed.
      final draftWithReplacement = configuredZhipu.copyWith(
        savedModels: const [
          AIModelEntry(
            id: 'glm-4-flash',
            capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
          ),
          AIModelEntry(
            id: 'glm-4.5-flash',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
          ),
        ],
      );
      expect(
        await AIProviderManager.scenesUsingProvider(
          'zhipu_glm',
          modelId: 'glm-4-flash',
          draftProvider: draftWithReplacement,
          ignoreUnconfigured: true,
        ),
        isEmpty,
      );

      // Draft has ONLY glm-4.5-flash -> removing it leaves chat/text with no model, so blocked.
      final draftOnlyOne = configuredZhipu.copyWith(
        textModel: 'glm-4.5-flash',
        savedModels: const [
          AIModelEntry(
            id: 'glm-4.5-flash',
            capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
          ),
        ],
      );
      expect(
        await AIProviderManager.scenesUsingProvider(
          'zhipu_glm',
          modelId: 'glm-4.5-flash',
          draftProvider: draftOnlyOne,
          ignoreUnconfigured: true,
        ),
        [AICapabilityType.chat, AICapabilityType.text],
      );
    });

    test('updateProvider clears stale explicit *ModelId bindings when removed or unsupported',
        () async {
      final aliyun = aliyunConfig();
      await AIProviderManager.addProviderWithConfig(aliyun);
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: aliyun.id,
        modelId: 'qwen-flash',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.text,
        providerId: aliyun.id,
        modelId: 'qwen-plus',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.vision,
        providerId: aliyun.id,
        modelId: 'qwen-vl-plus',
      );

      // Update provider removing qwen-flash and stripping vision capability from qwen-vl-plus.
      await AIProviderManager.updateProvider(
        aliyun.copyWith(
          textModel: 'qwen-plus',
          visionModel: '',
          savedModels: const [
            AIModelEntry(
              id: 'qwen-plus',
              capabilities: {
                AIModelCapability.text,
                AIModelCapability.chatTools,
              },
            ),
            AIModelEntry(
              id: 'qwen-vl-plus',
              capabilities: {AIModelCapability.text},
            ),
          ],
        ),
      );

      final binding = await AIProviderManager.getCapabilityBinding();
      expect(binding.chatProviderId, aliyun.id);
      expect(binding.chatModelId, isNull);
      expect(binding.textProviderId, aliyun.id);
      expect(binding.textModelId, 'qwen-plus');
      expect(binding.visionProviderId, aliyun.id);
      expect(binding.visionModelId, isNull);
    });
  });

  group('Credential change, delete safety & sync boundaries', () {
    test(
        'updateProvider clears caches on credential/model change and revokes consent on baseUrl change',
        () async {
      final ds = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(ds);

      const discovery = AIModelDiscoveryService();
      await discovery.saveDiagnostic(
        ds,
        AIModelDiagnosticRecord(
          providerId: ds.id,
          modelId: 'deepseek-chat',
          credentialHash: AIModelDiscoveryService.credentialHashFor(ds),
          testedAt: DateTime.utc(2026),
          firstTokenLatencyMs: 420,
          textPassed: true,
        ),
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: ds.id,
        endpoint: ds.baseUrl,
      );

      expect(
        await discovery.readDiagnostic(ds, 'deepseek-chat'),
        isNotNull,
      );
      expect(
        await AiPrivacyConsentStore.hasSceneGrant(
          scene: AICapabilityType.chat,
          providerId: ds.id,
          endpoint: ds.baseUrl,
        ),
        isTrue,
      );

      // Change apiKey only -> diagnostic cache cleared, endpoint consent stays.
      final rotatedKey = ds.copyWith(apiKey: 'sk-rotated');
      await AIProviderManager.updateProvider(rotatedKey);
      expect(
        await discovery.readDiagnostic(rotatedKey, 'deepseek-chat'),
        isNull,
      );
      expect(
        await AiPrivacyConsentStore.hasSceneGrant(
          scene: AICapabilityType.chat,
          providerId: ds.id,
          endpoint: ds.baseUrl,
        ),
        isTrue,
      );

      // Change baseUrl -> per-scene consent for provider revoked.
      final movedHost = rotatedKey.copyWith(
        baseUrl: 'https://api.deepseek.com/v1',
      );
      await AIProviderManager.updateProvider(movedHost);
      expect(
        await AiPrivacyConsentStore.hasSceneGrant(
          scene: AICapabilityType.chat,
          providerId: ds.id,
          endpoint: ds.baseUrl,
        ),
        isFalse,
      );
    });

    test(
        'deleteProvider clears chat/text bindings, discovery cache, and consent, while protecting built-in',
        () async {
      final ds = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(ds);
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: ds.id,
        modelId: 'deepseek-chat',
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: ds.id,
        endpoint: ds.baseUrl,
      );
      const discovery = AIModelDiscoveryService();
      await discovery.saveDiagnostic(
        ds,
        AIModelDiagnosticRecord(
          providerId: ds.id,
          modelId: 'deepseek-chat',
          credentialHash: AIModelDiscoveryService.credentialHashFor(ds),
          testedAt: DateTime.utc(2026),
        ),
      );

      // Built-in zhipu cannot be deleted.
      expect(await AIProviderManager.deleteProvider('zhipu_glm'), isFalse);

      // Custom/template provider can be deleted.
      expect(await AIProviderManager.deleteProvider(ds.id), isTrue);
      expect(await AIProviderManager.getProvider(ds.id), isNull);

      final binding = await AIProviderManager.getCapabilityBinding();
      expect(binding.chatProviderId, isNot(ds.id));
      expect(binding.chatModelId, isNull);

      expect(
        await AiPrivacyConsentStore.hasSceneGrant(
          scene: AICapabilityType.chat,
          providerId: ds.id,
          endpoint: ds.baseUrl,
        ),
        isFalse,
      );
      expect(await discovery.readDiagnostic(ds, 'deepseek-chat'), isNull);
    });

    test(
        'snapshotForSync strictly excludes model cache, diagnostics, on-device flags, and privacy consent',
        () async {
      final ds = deepseekConfig();
      SharedPreferences.setMockInitialValues({
        'ai_chat_on_device_v1': true,
        'ai_text_on_device_v1': true,
        'ai_vision_on_device_v1': true,
        'ai_speech_on_device_v1': true,
        'ai_chat_route_migrated_v1': true,
        AiPrivacyConsentStore.prefsKey: 1,
        AiPrivacyConsentStore.sceneGrantsPrefsKey: jsonEncode({
          'chat|deepseek_1|https://api.deepseek.com': {
            'scene': 'chat',
            'providerId': 'deepseek_1',
            'endpoint': 'https://api.deepseek.com',
            'grantedAt': '2026-01-01T00:00:00.000Z',
          },
        }),
        AIModelDiscoveryService.catalogCachePrefsKey: jsonEncode({
          'deepseek_1': {
            'providerId': 'deepseek_1',
            'credentialHash': 'abc',
            'updatedAt': '2026-01-01T00:00:00.000Z',
            'models': [],
          },
        }),
        AIModelDiscoveryService.diagnosticsCachePrefsKey: jsonEncode({
          'deepseek_1': {'deepseek-chat': {'firstTokenLatencyMs': 350}},
        }),
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'deepseek_1',
          chatModelId: 'deepseek-chat',
          textProviderId: 'zhipu_glm',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final snapshot = await AIProviderManager.snapshotForSync();
      final encoded = jsonEncode(snapshot);

      expect(snapshot['binding']['chatProviderId'], 'deepseek_1');
      expect(snapshot['binding']['chatModelId'], 'deepseek-chat');

      // Device-local keys & values MUST NEVER appear in sync snapshot.
      expect(encoded, isNot(contains(AIServiceProviderConfig.onDeviceId)));
      expect(encoded, isNot(contains('ai_chat_on_device_v1')));
      expect(encoded, isNot(contains('ai_text_on_device_v1')));
      expect(encoded, isNot(contains('ai_privacy_consent')));
      expect(encoded, isNot(contains('ai_model_catalog_cache_v1')));
      expect(encoded, isNot(contains('ai_model_diagnostics_cache_v1')));
      expect(encoded, isNot(contains('firstTokenLatencyMs')));
      expect(encoded, isNot(contains('ai_chat_route_migrated_v1')));
    });

    test(
        'setSceneSelection for chat on-device throws LocalInferenceError when not ready, and chat on-device override survives applyFromServer',
        () async {
      final ds = deepseekConfig();
      final aliyun = aliyunConfig();
      SharedPreferences.setMockInitialValues({
        'ai_chat_on_device_v1': true,
        'ai_text_on_device_v1': true,
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
          aliyun.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'deepseek_1',
          chatModelId: 'deepseek-chat',
          textProviderId: 'deepseek_1',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      // Selecting on-device chat when model weights are not ready throws.
      await expectLater(
        AIProviderManager.setSceneSelection(
          AICapabilityType.chat,
          providerId: AIServiceProviderConfig.onDeviceId,
        ),
        throwsA(LocalInferenceError.modelUnavailable),
      );

      // Syncing a new cloud chat binding from server preserves local on-device override.
      await AIProviderManager.applyFromServer({
        'binding': const AICapabilityBinding(
          chatProviderId: 'aliyun_1',
          chatModelId: 'qwen-plus',
          textProviderId: 'aliyun_1',
          visionProviderId: 'aliyun_1',
          speechProviderId: 'zhipu_glm',
        ).toJson(),
      });

      final effective =
          await AIProviderManager.getEffectiveCapabilityBinding();
      expect(effective.chatProviderId, AIServiceProviderConfig.onDeviceId);
      expect(effective.textProviderId, AIServiceProviderConfig.onDeviceId);
      expect(effective.visionProviderId, 'aliyun_1');

      final snapshot = await AIProviderManager.snapshotForSync();
      expect(snapshot['binding']['chatProviderId'], 'aliyun_1');
      expect(snapshot['binding']['chatModelId'], 'qwen-plus');
      expect(
        jsonEncode(snapshot),
        isNot(contains(AIServiceProviderConfig.onDeviceId)),
      );
    });

    test('applyFromServer invalidates cache & consent when provider baseUrl changes',
        () async {
      final ds = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(ds);
      const discovery = AIModelDiscoveryService();
      await discovery.saveDiagnostic(
        ds,
        AIModelDiagnosticRecord(
          providerId: ds.id,
          modelId: 'deepseek-chat',
          credentialHash: AIModelDiscoveryService.credentialHashFor(ds),
          testedAt: DateTime.utc(2026),
        ),
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: ds.id,
        endpoint: ds.baseUrl,
      );

      final moved = ds.copyWith(baseUrl: 'https://proxy.deepseek.com/v1');
      await AIProviderManager.applyFromServer({
        'providers': [
          AIServiceProviderConfig.zhipuDefault.toJson(),
          moved.toJson(),
        ],
      });

      expect(await discovery.readDiagnostic(ds, 'deepseek-chat'), isNull);
      expect(
        await AiPrivacyConsentStore.hasSceneGrant(
          scene: AICapabilityType.chat,
          providerId: ds.id,
          endpoint: ds.baseUrl,
        ),
        isFalse,
      );
    });
  });

  group('Riverpod AI config providers', () {
    test(
        'aiResolvedSceneSelectionProvider, aiSpeechPipelineInfoProvider, and aiLegacyUnavailableProvidersProvider resolve reactively',
        () async {
      AiDomesticCompliance.setDomesticOnlyOverride(true);
      addTearDown(AiDomesticCompliance.resetForTesting);
      final ds = deepseekConfig();
      final legacy = AIServiceProviderConfig(
        id: 'legacy_1',
        name: 'Legacy OpenAI',
        apiKey: 'sk-old',
        baseUrl: 'https://api.openai.com/v1',
        textModel: 'gpt-4o',
        createdAt: DateTime.utc(2025),
      );
      SharedPreferences.setMockInitialValues({
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
          legacy.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'deepseek_1',
          chatModelId: 'deepseek-chat',
          textProviderId: 'deepseek_1',
          textModelId: 'deepseek-chat',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(aiModelDiscoveryServiceProvider),
        isA<AIModelDiscoveryService>(),
      );

      final chatSel = await container
          .read(aiResolvedSceneSelectionProvider(AICapabilityType.chat).future);
      expect(chatSel?.provider.id, 'deepseek_1');
      expect(chatSel?.modelId, 'deepseek-chat');

      final pipeline =
          await container.read(aiSpeechPipelineInfoProvider.future);
      expect(pipeline?.speech.provider.id, 'zhipu_glm');
      expect(pipeline?.textExtraction.provider.id, 'deepseek_1');

      final unavailable =
          await container.read(aiLegacyUnavailableProvidersProvider.future);
      expect(unavailable.map((p) => p.id), ['legacy_1']);

      // Update selection and bump refresh provider -> reactive update.
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: 'deepseek_1',
        modelId: 'deepseek-reasoner',
      );
      container.read(aiCapabilityBindingRefreshProvider.notifier).state++;

      final updatedChatSel = await container
          .read(aiResolvedSceneSelectionProvider(AICapabilityType.chat).future);
      expect(updatedChatSel?.modelId, 'deepseek-reasoner');
    });
  });
}
