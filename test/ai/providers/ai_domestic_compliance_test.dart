import 'dart:convert';
import 'dart:io';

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
    AiDomesticCompliance.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    AiDomesticCompliance.resetForTesting();
  });

  group('iOS Storefront region policy & dynamic detection', () {
    test('evaluateDomesticOnly covers CHN, overseas, null+appstore, null+ipa, and non-iOS',
        () {
      // Explicit override always wins.
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          domesticOnlyOverride: true,
          isIOS: false,
        ),
        isTrue,
      );
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          domesticOnlyOverride: false,
          definedDomesticOnly: true,
          isIOS: true,
          storefrontCountryCode: 'CHN',
          appChannel: 'appstore',
        ),
        isFalse,
      );

      // Build-time define AI_DOMESTIC_ONLY=true forces domestic-only on all platforms.
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: true,
          isIOS: false,
        ),
        isTrue,
      );

      // Non-iOS platforms (Android apk/googleplay, desktop, tests) default to global (false).
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: false,
          storefrontCountryCode: 'CHN',
          appChannel: 'apk',
        ),
        isFalse,
      );
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: false,
          appChannel: 'googleplay',
        ),
        isFalse,
      );

      // iOS with CN storefront -> true.
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: true,
          storefrontCountryCode: 'CHN',
          appChannel: 'appstore',
        ),
        isTrue,
      );
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: true,
          storefrontCountryCode: 'cn',
          appChannel: 'ipa',
        ),
        isTrue,
      );

      // iOS with overseas storefront -> false.
      for (final code in const ['USA', 'HKG', 'TWN', 'JPN', 'SGP', 'GBR']) {
        expect(
          AiDomesticCompliance.evaluateDomesticOnly(
            definedDomesticOnly: false,
            isIOS: true,
            storefrontCountryCode: code,
            appChannel: 'appstore',
          ),
          isFalse,
          reason: 'Expected overseas storefront $code to allow all providers',
        );
      }

      // iOS with null storefront: conservative true on appstore, false on ipa.
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: true,
          storefrontCountryCode: null,
          appChannel: 'appstore',
        ),
        isTrue,
      );
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: true,
          storefrontCountryCode: '',
          appChannel: 'appstore',
        ),
        isTrue,
      );
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          definedDomesticOnly: false,
          isIOS: true,
          storefrontCountryCode: null,
          appChannel: 'ipa',
        ),
        isFalse,
      );
    });

    test(
        'initializeRegionPolicy reads cached storefront, refreshes via StoreKit, persists cache, and notifies on transition',
        () async {
      var callbackCount = 0;
      final versionStart = AiDomesticCompliance.policyVersion.value;
      AiDomesticCompliance.onPolicyChanged = () => callbackCount++;

      // Cold start on iOS App Store (null -> conservative true), then StoreKit returns USA -> flips to false.
      await AiDomesticCompliance.initializeRegionPolicy(
        isIOSOverride: true,
        appChannelOverride: 'appstore',
        fetchStorefrontCountryCode: () async => 'usa',
      );

      expect(AiDomesticCompliance.storefrontCountryCode, 'USA');
      expect(callbackCount, 1);
      expect(AiDomesticCompliance.policyVersion.value, versionStart + 1);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AiDomesticCompliance.storefrontCachePrefsKey),
        'USA',
      );

      // Subsequent StoreKit refresh returns CHN -> updates cache and notifies transition back to true.
      await AiDomesticCompliance.initializeRegionPolicy(
        isIOSOverride: true,
        appChannelOverride: 'appstore',
        fetchStorefrontCountryCode: () async => 'CHN',
      );
      expect(AiDomesticCompliance.storefrontCountryCode, 'CHN');
      expect(
        prefs.getString(AiDomesticCompliance.storefrontCachePrefsKey),
        'CHN',
      );
      expect(callbackCount, 2);
      expect(AiDomesticCompliance.policyVersion.value, versionStart + 2);
    });

    test('initializeRegionPolicy preserves cached storefront when StoreKit fails',
        () async {
      SharedPreferences.setMockInitialValues({
        AiDomesticCompliance.storefrontCachePrefsKey: 'HKG',
      });

      await AiDomesticCompliance.initializeRegionPolicy(
        isIOSOverride: true,
        appChannelOverride: 'appstore',
        fetchStorefrontCountryCode: () async => throw Exception('storekit err'),
      );

      expect(AiDomesticCompliance.storefrontCountryCode, 'HKG');
      expect(
        AiDomesticCompliance.evaluateDomesticOnly(
          isIOS: true,
          storefrontCountryCode: AiDomesticCompliance.storefrontCountryCode,
          appChannel: 'appstore',
        ),
        isFalse,
      );
    });
  });

  group('Global mode (6 domestic + 5 international = 11 presets + SVG assets)',
      () {
    setUp(() {
      AiDomesticCompliance.setDomesticOnlyOverride(false);
    });

    test('exposes all 11 presets (6 domestic + 5 international) with valid SVG assets and domain resolution',
        () {
      expect(AIProviderTemplates.domesticPresets.length, 6);
      expect(AIProviderTemplates.internationalPresets.length, 5);
      expect(AIProviderTemplates.allPresets.length, 11);
      expect(AIProviderTemplates.visiblePresets().length, 11);
      expect(AIProviderTemplates.presets.length, 11);

      // Removed presets must not be in catalog.
      expect(AIProviderTemplates.byId('baidu_qianfan'), isNull);
      expect(AIProviderTemplates.byId('tencent_hunyuan'), isNull);
      expect(AIProviderTemplates.byId('xfyun_spark'), isNull);
      expect(AIProviderTemplates.byId('anthropic'), isNull);
      expect(File('assets/icons/ai/anthropic.svg').existsSync(), isFalse);

      // Verify exact membership.
      expect(
        AIProviderTemplates.domesticPresets.map((t) => t.id),
        orderedEquals([
          'deepseek',
          'aliyun_bailian',
          'siliconflow',
          'zhipu_glm',
          'kimi',
          'volcengine_ark',
        ]),
      );
      expect(
        AIProviderTemplates.internationalPresets.map((t) => t.id),
        orderedEquals([
          'openai',
          'gemini',
          'openrouter',
          'xai',
          'groq',
        ]),
      );

      const expectedMonoIds = {'kimi', 'openai', 'openrouter', 'xai', 'groq'};
      for (final template in AIProviderTemplates.allPresets) {
        expect(template.logoAssetPath, isNotNull);
        expect(template.logoAssetPath, 'assets/icons/ai/${template.id}.svg');
        expect(
          File(template.logoAssetPath!).existsSync(),
          isTrue,
          reason: 'Missing SVG logo asset: ${template.logoAssetPath}',
        );
        expect(
          template.logoUsesCurrentColor,
          expectedMonoIds.contains(template.id),
          reason: 'Unexpected logoUsesCurrentColor for ${template.id}',
        );

        final config = AIServiceProviderConfig(
          id: 'cfg_${template.id}',
          name: template.name,
          apiKey: 'sk-synthetic',
          baseUrl: template.baseUrl,
          textModel: template.defaultTextModel,
          visionModel: template.defaultVisionModel,
          audioModel: template.defaultAudioModel,
          protocol: template.protocol,
          savedModels: template.suggestedModels,
          createdAt: DateTime.utc(2026),
        );
        expect(config.isLegacyUnavailable, isFalse);
        expect(config.isValid, isTrue);

        // URL-based template resolution (without templateId) must map accurately.
        final resolved = AIProviderTemplates.resolveForConfig(config);
        expect(
          resolved?.id,
          template.id,
          reason: 'URL ${template.baseUrl} failed to resolve to ${template.id}',
        );
      }

      expect(AIProviderTemplates.custom.logoAssetPath, isNull);
      expect(AIProviderTemplates.custom.logoUsesCurrentColor, isFalse);
    });

    test('allows all international models/providers and keeps diagnostic text untouched when domesticOnly is false',
        () {
      expect(AiDomesticCompliance.isDomesticOnly, isFalse);
      expect(AiDomesticCompliance.isModelAllowed('gpt-4o-mini'), isTrue);
      expect(AiDomesticCompliance.isModelAllowed('claude-sonnet-4-5'), isTrue);
      expect(AiDomesticCompliance.isModelAllowed('gemini-2.5-flash'), isTrue);
      expect(AiDomesticCompliance.isModelAllowed('grok-3-mini'), isTrue);
      expect(
        AiDomesticCompliance.isProviderUnavailable(
          id: 'openai',
          name: 'OpenAI',
          baseUrl: 'https://api.openai.com/v1',
          textModel: 'gpt-4o-mini',
        ),
        isFalse,
      );
      const diag = 'OpenAI https://api.openai.com/v1 gpt-4o-mini Claude Gemini';
      expect(AiDomesticCompliance.sanitizeDiagnosticText(diag), diag);
    });

    test('legacy saved configs for removed domestic presets remain valid standardChat configs',
        () {
      final legacyDomesticConfigs = [
        AIServiceProviderConfig(
          id: 'old_qianfan',
          name: '百度千帆',
          apiKey: 'sk-qf',
          baseUrl: 'https://qianfan.baidubce.com/v2',
          textModel: 'ernie-4.5-turbo-128k',
          templateId: 'baidu_qianfan',
          createdAt: DateTime.utc(2025),
        ),
        AIServiceProviderConfig(
          id: 'old_hunyuan',
          name: '腾讯混元',
          apiKey: 'sk-hy',
          baseUrl: 'https://api.hunyuan.cloud.tencent.com/v1',
          textModel: 'hunyuan-turbo',
          templateId: 'tencent_hunyuan',
          createdAt: DateTime.utc(2025),
        ),
        AIServiceProviderConfig(
          id: 'old_spark',
          name: '讯飞星火',
          apiKey: 'sk-xf',
          baseUrl: 'https://spark-api-open.xf-yun.com/v1',
          textModel: '4.0Ultra',
          templateId: 'xfyun_spark',
          createdAt: DateTime.utc(2025),
        ),
      ];

      for (final domesticFlag in const [true, false]) {
        AiDomesticCompliance.setDomesticOnlyOverride(domesticFlag);
        for (final cfg in legacyDomesticConfigs) {
          expect(cfg.protocol, AIProviderProtocol.standardChat);
          expect(cfg.isLegacyUnavailable, isFalse);
          expect(cfg.isValid, isTrue);
        }
      }
    });
  });

  group('Apple App Store CN domestic-only compliance', () {
    setUp(() {
      AiDomesticCompliance.setDomesticOnlyOverride(true);
    });

    test('visiblePresets exposes ONLY the 6 domestic templates with zero excluded brand tokens',
        () {
      expect(AIProviderTemplates.visiblePresets().length, 6);
      expect(AIProviderTemplates.presets.length, 6);

      final visibleWithCustom = <AIProviderTemplate>[
        ...AIProviderTemplates.visiblePresets(),
        AIProviderTemplates.custom,
      ];

      for (final template in visibleWithCustom) {
        expect(template.region, AIProviderRegion.domestic);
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

      // Every international preset MUST be marked unavailable in domestic-only mode.
      for (final intl in AIProviderTemplates.internationalPresets) {
        final cfg = AIServiceProviderConfig(
          id: 'synced_${intl.id}',
          name: intl.name,
          apiKey: 'sk-synced',
          baseUrl: intl.baseUrl,
          textModel: intl.defaultTextModel,
          visionModel: intl.defaultVisionModel,
          audioModel: intl.defaultAudioModel,
          templateId: intl.id,
          savedModels: intl.suggestedModels,
          createdAt: DateTime.utc(2026),
        );
        expect(
          cfg.isLegacyUnavailable,
          isTrue,
          reason: 'International preset ${intl.id} must be blocked in CN mode',
        );
        expect(cfg.isValid, isFalse);
      }
    });

    test('policy rejects all 6 foreign brands, endpoints, and models and redacts diagnostic text',
        () {
      const disallowedStrings = [
        'OpenAI',
        'open_ai',
        'open-ai',
        'ChatGPT',
        'chat-gpt',
        'gpt-4o',
        'gpt-4o-mini',
        'gpt-4.1-mini',
        'gpt-5',
        'gpt-3.5-turbo',
        'gpt-oss',
        'gpt-oss-120b',
        'openai/gpt-oss-20b',
        'whisper-1',
        'Anthropic',
        'anthropic/claude-sonnet-4',
        'Claude',
        'claude-sonnet-4-5',
        'claude-haiku-4-5',
        'openrouter/auto',
        'gemini-2.5-flash',
        'gemini-2.5-pro',
        'xAI',
        'x-ai/grok-3-mini',
        'grok-3',
        'grok-3-mini',
        'grok-2-vision-1212',
        'Groq',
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
        'https://api.anthropic.com/v1',
        'https://openrouter.ai/api/v1',
        'https://api.openrouter.ai/api/v1',
        'https://generativelanguage.googleapis.com/v1beta/openai',
        'https://api.x.ai/v1',
        'https://api.groq.com/openai/v1',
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
        'llama-3.3-70b-versatile',
      ];
      for (final model in allowedModels) {
        expect(
          AiDomesticCompliance.isModelAllowed(model),
          isTrue,
          reason: 'Expected allowed: $model',
        );
      }

      // sanitizeDiagnosticText strips foreign brands and endpoints in CN mode.
      final sanitized = AiDomesticCompliance.sanitizeDiagnosticText(
        'Failed calling https://api.openai.com/v1 (gpt-4o) and api.anthropic.com Claude / Gemini / Grok / Groq',
      );
      expect(AiDomesticCompliance.containsDisallowedBrand(sanitized), isFalse);
      expect(sanitized.toLowerCase(), isNot(contains('api.openai.com')));
      expect(sanitized.toLowerCase(), isNot(contains('api.anthropic.com')));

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

  group('Legacy unavailable provider preservation (CN domestic-only mode)', () {
    setUp(() {
      AiDomesticCompliance.setDomesticOnlyOverride(true);
    });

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
