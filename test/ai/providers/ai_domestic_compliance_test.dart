import 'dart:convert';

import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AIProviderManager.onConfigChanged = null;
    SharedPreferences.setMockInitialValues({});
  });

  group('Domestic template catalog compliance', () {
    test('all 9 domestic templates + custom contain zero excluded brand tokens',
        () {
      expect(AIProviderTemplates.presets.length, 9);
      final allTemplates = <AIProviderTemplate>[
        ...AIProviderTemplates.presets,
        AIProviderTemplates.custom,
      ];

      for (final template in allTemplates) {
        expect(
          AiDomesticCompliance.containsDisallowedBrand(template.id),
          isFalse,
          reason: 'template id disallowed: ${template.id}',
        );
        expect(
          AiDomesticCompliance.containsDisallowedBrand(template.name),
          isFalse,
          reason: 'template name disallowed: ${template.name}',
        );
        expect(
          AiDomesticCompliance.containsDisallowedBrand(template.subtitle),
          isFalse,
          reason: 'template subtitle disallowed: ${template.subtitle}',
        );
        expect(
          AiDomesticCompliance.isDisallowedEndpoint(template.baseUrl),
          isFalse,
          reason: 'template baseUrl disallowed: ${template.baseUrl}',
        );
        expect(
          AiDomesticCompliance.isModelAllowed(template.defaultTextModel),
          isTrue,
          reason: 'defaultTextModel disallowed: ${template.defaultTextModel}',
        );
        expect(
          AiDomesticCompliance.isModelAllowed(template.defaultVisionModel),
          isTrue,
          reason:
              'defaultVisionModel disallowed: ${template.defaultVisionModel}',
        );
        expect(
          AiDomesticCompliance.isModelAllowed(template.defaultAudioModel),
          isTrue,
          reason: 'defaultAudioModel disallowed: ${template.defaultAudioModel}',
        );

        for (final kw in template.searchKeywords) {
          expect(
            AiDomesticCompliance.containsDisallowedBrand(kw),
            isFalse,
            reason: 'searchKeyword disallowed in ${template.id}: $kw',
          );
        }

        for (final model in template.suggestedModels) {
          expect(
            AiDomesticCompliance.isModelAllowed(
              model.id,
              displayName: model.displayName,
            ),
            isTrue,
            reason: 'suggested model disallowed in ${template.id}: ${model.id}',
          );
        }

        final config = AIServiceProviderConfig(
          id: 'test_${template.id}',
          name: template.name,
          apiKey: 'synthetic-key',
          baseUrl: template.baseUrl,
          textModel: template.defaultTextModel,
          visionModel: template.defaultVisionModel,
          audioModel: template.defaultAudioModel,
          templateId: template.id,
          protocol: template.protocol,
          savedModels: template.suggestedModels,
          createdAt: DateTime.utc(2026),
        );
        expect(config.isLegacyUnavailable, isFalse);
        expect(config.isValid, isTrue);
      }
    });

    test('policy rejects excluded brands, endpoints, and models in CN catalog',
        () {
      const disallowedStrings = [
        'OpenAI',
        'open_ai',
        'open-ai',
        'ChatGPT',
        'chat-gpt',
        'gpt-4o',
        'gpt-4o-mini',
        'gpt-3.5-turbo',
        'gpt-oss',
        'gpt-oss-120b',
        'openai/gpt-oss-20b',
        'whisper-1',
        'openrouter/auto',
        'gemini-2.5-pro',
      ];
      for (final token in disallowedStrings) {
        expect(
          AiDomesticCompliance.isModelAllowed(token),
          isFalse,
          reason: 'Expected disallowed: $token',
        );
      }

      const disallowedUrls = [
        'https://api.openai.com/v1',
        'https://proxy.openai.com/v1',
        'https://openrouter.ai/api/v1',
        'https://api.openrouter.ai/v1',
        'https://generativelanguage.googleapis.com/v1beta',
      ];
      for (final url in disallowedUrls) {
        expect(
          AiDomesticCompliance.isDisallowedEndpoint(url),
          isTrue,
          reason: 'Expected disallowed endpoint: $url',
        );
      }

      const allowedModels = [
        'deepseek-chat',
        'deepseek-reasoner',
        'qwen-plus',
        'qwen-vl-plus',
        'glm-4-flash',
        'kimi-k2.5',
        'ernie-4.5-turbo-128k',
        'hunyuan-turbo',
        '4.0Ultra',
        'FunAudioLLM/SenseVoiceSmall',
      ];
      for (final model in allowedModels) {
        expect(
          AiDomesticCompliance.isModelAllowed(model),
          isTrue,
          reason: 'Expected allowed: $model',
        );
      }

      expect(
        AiDomesticCompliance.isModelAllowed('gpt-4o', domesticOverride: false),
        isTrue,
      );
      expect(
        AiDomesticCompliance.isProviderUnavailable(
          id: AIServiceProviderConfig.onDeviceId,
          name: 'BeeCount',
          baseUrl: '',
        ),
        isFalse,
      );

      // Provider with clean model IDs but disallowed savedModel displayName must be unavailable.
      final disguisedConfig = AIServiceProviderConfig(
        id: 'custom_alias',
        name: '自建通道',
        apiKey: 'sk-custom',
        baseUrl: 'https://self-hosted.invalid/v1',
        textModel: 'ep-2026-01',
        savedModels: const [
          AIModelEntry(
            id: 'ep-2026-01',
            displayName: 'GPT-OSS 120B',
            capabilities: {AIModelCapability.text},
          ),
        ],
        createdAt: DateTime.utc(2026),
      );
      expect(disguisedConfig.isLegacyUnavailable, isTrue);
      expect(disguisedConfig.isValid, isFalse);
    });
  });

  group('Legacy unavailable provider preservation', () {
    AIServiceProviderConfig legacyProvider() => AIServiceProviderConfig(
          id: 'legacy_custom_1',
          name: 'OpenAI Legacy',
          apiKey: 'sk-synthetic-legacy',
          baseUrl: 'https://api.openai.com/v1',
          textModel: 'gpt-4o',
          visionModel: 'gpt-4o',
          audioModel: 'whisper-1',
          createdAt: DateTime.utc(2025, 6, 1),
        );

    AIServiceProviderConfig domesticProvider() => AIServiceProviderConfig(
          id: 'deepseek_1',
          name: 'DeepSeek',
          apiKey: 'sk-synthetic-ds',
          baseUrl: 'https://api.deepseek.com',
          textModel: 'deepseek-chat',
          templateId: AIProviderTemplates.deepseekId,
          protocol: AIProviderProtocol.standardChat,
          savedModels: AIProviderTemplates.deepseek.suggestedModels,
          createdAt: DateTime.utc(2026, 1, 1),
        );

    test(
        'loading a legacy unavailable provider preserves it without silently switching',
        () async {
      final legacy = legacyProvider();
      final domestic = domesticProvider();

      SharedPreferences.setMockInitialValues({
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault
              .copyWith(apiKey: 'sk-zhipu')
              .toJson(),
          domestic.toJson(),
          legacy.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
          chatProviderId: 'legacy_custom_1',
          chatModelId: 'gpt-4o',
          textProviderId: 'legacy_custom_1',
          textModelId: 'gpt-4o',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final providers = await AIProviderManager.getProviders();
      expect(providers.any((p) => p.id == legacy.id), isTrue);

      final storedLegacy = await AIProviderManager.getProvider(legacy.id);
      expect(storedLegacy, isNotNull);
      expect(storedLegacy!.baseUrl, 'https://api.openai.com/v1');
      expect(storedLegacy.apiKey, 'sk-synthetic-legacy');
      expect(storedLegacy.textModel, 'gpt-4o');
      expect(storedLegacy.isLegacyUnavailable, isTrue);
      expect(storedLegacy.isValid, isFalse);

      final unavailable =
          await AIProviderManager.getLegacyUnavailableProviders();
      expect(unavailable.map((p) => p.id), [legacy.id]);

      final chatSelection =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      expect(chatSelection, isNotNull);
      expect(chatSelection!.provider.id, legacy.id);
      expect(chatSelection.isLegacyUnavailable, isTrue);
      expect(chatSelection.isValid, isFalse);

      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.chat),
        isFalse,
      );
      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.text),
        isFalse,
      );
      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.vision),
        isTrue,
      );
    });

    test('applyFromServer preserves legacy unavailable configs intact',
        () async {
      final legacy = legacyProvider();

      await AIProviderManager.applyFromServer({
        'providers': [
          AIServiceProviderConfig.zhipuDefault.toJson(),
          legacy.toJson(),
        ],
        'binding': const AICapabilityBinding(
          chatProviderId: 'legacy_custom_1',
          chatModelId: 'gpt-4o',
          textProviderId: 'legacy_custom_1',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson(),
      });

      final loaded = await AIProviderManager.getProvider(legacy.id);
      expect(loaded, isNotNull);
      expect(loaded!.baseUrl, legacy.baseUrl);
      expect(loaded.isLegacyUnavailable, isTrue);

      final selection =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      expect(selection!.provider.id, legacy.id);
      expect(selection.isLegacyUnavailable, isTrue);
      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.chat),
        isFalse,
      );
    });

    test(
        'ConfigExportService round-trips 4-scene binding, templateId, protocol, savedModels and strips ai in portable export',
        () async {
      final aliyun = AIServiceProviderConfig(
        id: 'aliyun_1',
        name: '阿里云百炼',
        apiKey: 'sk-synthetic-aliyun',
        baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
        textModel: 'qwen-plus',
        visionModel: 'qwen-vl-plus',
        templateId: AIProviderTemplates.aliyunBailianId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: AIProviderTemplates.aliyunBailian.suggestedModels,
        createdAt: DateTime.utc(2026, 2, 1),
      );

      await AIProviderManager.addProviderWithConfig(aliyun);
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: aliyun.id,
        modelId: 'qwen-plus',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.text,
        providerId: aliyun.id,
        modelId: 'qwen-flash',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.vision,
        providerId: aliyun.id,
        modelId: 'qwen-vl-plus',
      );

      final exportedYaml = await ConfigExportService.exportToYaml(
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: false,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: true,
        ),
      );

      final portableYaml = await ConfigExportService.exportToYaml(
        portable: true,
        options: ExportOptions.all,
      );
      expect(ConfigExportService.detectContent(portableYaml).hasAi, isFalse);

      // Reset prefs and re-import.
      SharedPreferences.setMockInitialValues({});
      await AiPrivacyConsentStore.accept();
      await ConfigExportService.importFromYaml(
        exportedYaml,
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: false,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: true,
        ),
      );

      final restored = await AIProviderManager.getProvider(aliyun.id);
      expect(restored, isNotNull);
      expect(restored!.templateId, AIProviderTemplates.aliyunBailianId);
      expect(restored.protocol, AIProviderProtocol.standardChat);
      expect(
        restored.savedModels.map((m) => m.id),
        containsAll(['qwen-flash', 'qwen-plus', 'qwen-vl-plus']),
      );

      final chatSel =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      final textSel =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.text);
      final visionSel = await AIProviderManager.resolveSceneSelection(
          AICapabilityType.vision);
      expect(chatSel?.provider.id, aliyun.id);
      expect(chatSel?.modelId, 'qwen-plus');
      expect(textSel?.provider.id, aliyun.id);
      expect(textSel?.modelId, 'qwen-flash');
      expect(visionSel?.provider.id, aliyun.id);
      expect(visionSel?.modelId, 'qwen-vl-plus');
    });

    test(
        'ConfigExportService importing legacy unavailable YAML keeps config intact without activating or auto-switching',
        () async {
      await AiPrivacyConsentStore.accept();
      const legacyYaml = '''
ai:
  ai_bill_extraction_enabled: true
  providers:
    - id: "zhipu_glm"
      name: "智谱GLM"
      isBuiltIn: true
      apiKey: "sk-zhipu-valid"
      baseUrl: "https://open.bigmodel.cn/api/paas/v4"
      textModel: "glm-4-flash"
    - id: "legacy_oai"
      name: "OpenAI"
      isBuiltIn: false
      apiKey: "sk-legacy"
      baseUrl: "https://api.openai.com/v1"
      textModel: "gpt-4o"
  capability_binding:
    chatProviderId: "legacy_oai"
    chatModelId: "gpt-4o"
    textProviderId: "legacy_oai"
    textModelId: "gpt-4o"
    visionProviderId: "zhipu_glm"
    speechProviderId: "zhipu_glm"
''';

      await ConfigExportService.importFromYaml(
        legacyYaml,
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: false,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: true,
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      // Must NOT activate bill extraction when bound to a legacy unavailable provider.
      expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isFalse);

      // Legacy config and binding remain stored intact (not deleted or auto-switched).
      final imported = await AIProviderManager.getProvider('legacy_oai');
      expect(imported, isNotNull);
      expect(imported!.isLegacyUnavailable, isTrue);

      final chatSel =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
      final textSel =
          await AIProviderManager.resolveSceneSelection(AICapabilityType.text);
      expect(chatSel!.provider.id, 'legacy_oai');
      expect(chatSel.isLegacyUnavailable, isTrue);
      expect(textSel!.provider.id, 'legacy_oai');
      expect(textSel.isLegacyUnavailable, isTrue);
      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.chat),
        isFalse,
      );
      expect(
        await AIProviderManager.isSceneConfigured(AICapabilityType.text),
        isFalse,
      );
    });
  });
}
