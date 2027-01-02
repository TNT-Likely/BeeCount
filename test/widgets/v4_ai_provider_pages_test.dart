import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_model_discovery_service.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/ai_provider_manage_page.dart';
import 'package:beecount/pages/ai/bindings/ai_scene_picker_sheet.dart';
import 'package:beecount/pages/ai/providers/ai_model_discovery_page.dart';
import 'package:beecount/pages/ai/providers/ai_provider_library_page.dart';
import 'package:beecount/pages/ai/providers/bindings/ai_provider_editor.dart';
import 'package:beecount/pages/ai/providers/controllers/ai_provider_editor_controller.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Tester implements AIProviderConnectionTester {
  Completer<(bool, String?)>? pending;
  @override
  Future<(bool, String?)> test(
          AIServiceProviderConfig config, ProviderTestCapability capability,
          {void Function(AgentModelCapabilities)? onCapabilities}) =>
      (pending = Completer<(bool, String?)>()).future;
}

class _FakeDiscoveryService extends AIModelDiscoveryService {
  _FakeDiscoveryService({
    this.cachedResult,
    this.fetchResult,
  });

  final AIModelDiscoveryResult? cachedResult;
  final AIModelDiscoveryResult? fetchResult;
  int fetchCalls = 0;

  @override
  Future<AIModelDiscoveryResult?> readCached(
      AIServiceProviderConfig config) async {
    return cachedResult;
  }

  @override
  Future<AIModelDiscoveryResult> fetchModels(
    AIServiceProviderConfig config, {
    Dio? dioOverride,
    Duration timeout = const Duration(seconds: 15),
    CancelToken? cancelToken,
  }) async {
    fetchCalls++;
    return fetchResult ??
        const AIModelDiscoveryResult(
          models: <AIModelEntry>[],
          fromCache: false,
          errorKind: AIModelDiscoveryErrorKind.networkError,
        );
  }
}

void main() {
  late _Tester tester;
  late ProviderContainer container;

  setUp(() {
    AiDomesticCompliance.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'ai_providers_v2':
          jsonEncode([AIServiceProviderConfig.zhipuDefault.toJson()])
    });
    tester = _Tester();
    container = ProviderContainer(overrides: [
      aiProviderConnectionTesterProvider.overrideWithValue(tester),
    ]);
  });

  tearDown(() {
    AiDomesticCompliance.resetForTesting();
    container.dispose();
  });

  Future<void> open(
    WidgetTester t, {
    bool narrow = false,
    Widget? home,
    ProviderContainer? customContainer,
  }) async {
    t.view.physicalSize = narrow ? const Size(320, 568) : const Size(398, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: customContainer ?? container,
        child: MaterialApp(
          theme: beeTheme(
            brightness: narrow ? Brightness.dark : Brightness.light,
          ),
          locale: narrow ? const Locale('en') : const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx).copyWith(
              textScaler: TextScaler.linear(narrow ? 1.4 : 1),
            ),
            child: child!,
          ),
          home: home ?? const AIProviderManagePage(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  AppLocalizations l(WidgetTester t, [Type anchor = AIProviderManagePage]) =>
      AppLocalizations.of(t.element(find.byType(anchor)));

  Future<void> tap(WidgetTester t, Finder f) async {
    await Scrollable.ensureVisible(
      t.element(f),
      alignment: 0.5,
      duration: Duration.zero,
    );
    await t.pump(const Duration(milliseconds: 200));
    await t.tap(f);
    await t.pump(const Duration(milliseconds: 300));
  }

  Finder field(String label) =>
      find.byWidgetPredicate((w) => w is BeeField && w.label == label);

  Future<void> input(WidgetTester t, String label, String value) async {
    final f =
        find.descendant(of: field(label), matching: find.byType(TextField));
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.enterText(f, value);
    await t.pumpAndSettle();
  }

  Future<void> drain(WidgetTester t) async {
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  }

  Finder aiLogoSvgFinder([String? id]) => find.byWidgetPredicate((w) {
        if (w is! SvgPicture) return false;
        final loader = w.bytesLoader;
        if (loader is! SvgAssetLoader) return false;
        if (id != null) return loader.assetName == 'assets/icons/ai/$id.svg';
        return loader.assetName.startsWith('assets/icons/ai/');
      });

  testWidgets('国区 App Store 隔离模式：加号仅展示 6 家国内模板（零国际分组与海外品牌）与自定义新增',
      (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    await open(t);
    final s = l(t);

    // Open template library from header '+'
    await tap(t, find.byTooltip(s.aiProviderAdd));
    await t.pumpAndSettle();
    expect(find.byType(AIProviderLibraryPage), findsOneWidget);
    expect(find.text(s.aiProviderPresetSection(6)), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-library-section-international')),
      findsNothing,
    );
    expect(find.text('DeepSeek'), findsOneWidget);
    expect(find.text('阿里云百炼'), findsOneWidget);
    expect(find.text('硅基流动'), findsOneWidget);
    expect(find.text('Kimi'), findsOneWidget);
    expect(find.text('OpenAI'), findsNothing);
    expect(find.text('Gemini'), findsNothing);
    expect(find.text('OpenRouter'), findsNothing);
    expect(find.text('xAI'), findsNothing);
    expect(find.text('Groq'), findsNothing);
    expect(aiLogoSvgFinder(), findsNWidgets(6));

    // Search "千问" -> matches 阿里云百炼
    await input(t, s.aiProviderLibrarySearchHint, '千问');
    expect(find.text(s.aiProviderPresetSection(1)), findsOneWidget);
    expect(find.text('阿里云百炼'), findsOneWidget);
    expect(find.text('Kimi'), findsNothing);

    // Search no match -> empty state
    await input(t, s.aiProviderLibrarySearchHint, '完全不存在的服务');
    expect(find.text(s.aiProviderNoMatchTitle), findsOneWidget);

    // Tap custom provider card
    await tap(t, find.byKey(const ValueKey('ai-library-custom')));
    await t.pumpAndSettle();
    expect(find.byType(AIProviderConfigPage), findsOneWidget);

    // Validation & duplicate tap prevention
    await tap(t, find.text(s.commonSave));
    expect(find.text(s.aiProviderNameRequired), findsOneWidget);
    await drain(t);
    await input(t, s.aiProviderName, ' QA服务 ');
    await tap(t, find.text(s.commonSave));
    expect(find.text(s.aiProviderBaseUrlRequired), findsOneWidget);
    await drain(t);
    await input(t, 'Base URL', ' https://qa.invalid/v1 ');

    final button = find.widgetWithText(FilledButton, s.commonSave);
    await t.ensureVisible(button);
    await t.pumpAndSettle();
    final point = t.getCenter(button);
    await t.tapAt(point);
    await t.tapAt(point);
    await t.pumpAndSettle();
    await drain(t);

    final ps = await AIProviderManager.getProviders();
    expect(ps.length, 2);
    expect(ps.last.name, 'QA服务');
    expect(ps.last.apiKey, '');
    expect(ps.last.baseUrl, 'https://qa.invalid/v1');

    // Editing and navigating back without saving keeps stored data unchanged
    final prefs = await SharedPreferences.getInstance();
    final before = prefs.getString('ai_providers_v2');
    await tap(t, find.text('QA服务'));
    await t.pumpAndSettle();
    await input(t, s.aiProviderName, '不应保存');
    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();
    expect(prefs.getString('ai_providers_v2'), before);
    expect(t.takeException(), isNull);
  });

  testWidgets('全球模式：模板库分组展示 6 国内 + 5 国际、按语言排序、官方 SVG Logo 与搜索跨组生效',
      (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(false);
    await open(t, home: const AIProviderLibraryPage());
    final s = l(t, AIProviderLibraryPage);

    final domesticHeader =
        find.byKey(const ValueKey('ai-library-section-domestic'));
    final intlHeader =
        find.byKey(const ValueKey('ai-library-section-international'));
    expect(domesticHeader, findsOneWidget);
    expect(intlHeader, findsOneWidget);
    expect(find.text('${s.aiProviderSectionDomestic} · 6'), findsOneWidget);
    expect(find.text('${s.aiProviderSectionInternational} · 5'), findsOneWidget);

    // Chinese locale orders Domestic before International.
    expect(
      t.getTopLeft(domesticHeader).dy,
      lessThan(t.getTopLeft(intlHeader).dy),
    );

    // All 11 presets render with official SvgPicture logos (anthropic excluded).
    for (final template in AIProviderTemplates.allPresets) {
      expect(
        find.byKey(ValueKey('ai-library-preset-${template.id}')),
        findsOneWidget,
      );
    }
    expect(find.byKey(const ValueKey('ai-library-preset-anthropic')), findsNothing);
    expect(aiLogoSvgFinder(), findsNWidgets(11));

    // Search filters across international templates too.
    await input(t, s.aiProviderLibrarySearchHint, 'grok');
    expect(find.byKey(const ValueKey('ai-library-preset-xai')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-library-section-domestic')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('ai-library-section-international')),
      findsOneWidget,
    );

    // English locale orders International before Domestic.
    await open(
      t,
      narrow: true,
      home: const AIProviderLibraryPage(key: ValueKey('en-library')),
    );
    expect(
      t.getTopLeft(intlHeader).dy,
      lessThan(t.getTopLeft(domesticHeader).dy),
    );

    // Runtime region policy flip (e.g. async iOS StoreKit resolution) reactively updates library.
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    await t.pumpAndSettle();
    expect(intlHeader, findsNothing);
    expect(aiLogoSvgFinder(), findsNWidgets(6));
    expect(t.takeException(), isNull);
  });

  testWidgets('AIProviderGlyph 与场景选择器：官方 SVG Logo、不可用历史中性图标与自定义首字母徽标',
      (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(false);
    final openai = await AIProviderManager.addProvider(
      name: 'OpenAI',
      apiKey: 'sk-oai',
      baseUrl: AIProviderTemplates.openai.baseUrl,
      textModel: 'gpt-4o-mini',
      templateId: AIProviderTemplates.openaiId,
      savedModels: AIProviderTemplates.openai.suggestedModels,
    );
    final custom = await AIProviderManager.addProvider(
      name: '我的网关',
      apiKey: 'sk-my',
      baseUrl: 'https://my-gateway.invalid/v1',
      textModel: 'my-model',
    );

    await open(
      t,
      home: Builder(
        builder: (context) => Consumer(
          builder: (context, ref, _) {
            ref.watch(aiDomesticOnlyProvider);
            return Scaffold(
              body: Column(
                children: [
                  AIProviderGlyph(config: openai, size: 32),
                  AIProviderGlyph(config: custom, size: 32),
                  TextButton(
                    onPressed: () => showAiSceneModelPicker(
                      context,
                      ref,
                      scene: AICapabilityType.chat,
                    ),
                    child: const Text('打开选择器'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    // OpenAI renders official SVG logo; custom renders initial character '我'.
    expect(aiLogoSvgFinder('openai'), findsOneWidget);
    expect(find.text('我'), findsOneWidget);

    // Scene picker renders AIProviderGlyph (with official SVG for OpenAI).
    await tap(t, find.text('打开选择器'));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BeeSheet),
        matching: find.byType(AIProviderGlyph),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(BeeSheet),
        matching: aiLogoSvgFinder('openai'),
      ),
      findsWidgets,
    );
    await tap(t, find.byType(CloseButton));
    await t.pumpAndSettle();

    // Switching to domestic-only mode renders neutral CircleAlert icon instead of OpenAI SVG.
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    await t.pumpAndSettle();
    expect(aiLogoSvgFinder(), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SvgPicture &&
            w.bytesLoader is SvgAssetLoader &&
            (w.bytesLoader as SvgAssetLoader).assetName ==
                'assets/icons/CircleAlert.svg',
      ),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('内置智谱编辑：名称URL禁用/密钥显隐/测试阻断保存/无旧三模型表单/内置帮助弹窗替换外链',
      (t) async {
    Completer<({bool ok, AIErrorCategory? errorCategory, String? message})>?
        pendingReach;
    final reachContainer = ProviderContainer(overrides: [
      aiProviderConnectionTesterProvider.overrideWithValue(tester),
      aiProviderReachabilityTesterProvider.overrideWithValue(
        (cfg, {localeCode}) => (pendingReach = Completer<
                ({bool ok, AIErrorCategory? errorCategory, String? message})>())
            .future,
      ),
    ]);
    addTearDown(reachContainer.dispose);

    await open(t, customContainer: reachContainer);
    final s = l(t);

    await tap(t, find.text('智谱GLM'));
    await t.pumpAndSettle();
    expect(t.widget<BeeField>(field(s.aiProviderName)).enabled, isFalse);
    expect(t.widget<BeeField>(field('Base URL')).enabled, isFalse);

    // Legacy 3-field manual model inputs & old test-all button are removed.
    expect(field(s.aiTextModelTitle), findsNothing);
    expect(field(s.aiVisionModelTitle), findsNothing);
    expect(field(s.aiAudioModelTitle), findsNothing);
    expect(find.text(s.aiProviderTestAll), findsNothing);

    // Tap built-in tutorial button -> opens in-app 4-step help sheet
    await tap(t, find.text(s.aiCloudApiTutorial));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderHelpTitle), findsOneWidget);
    expect(find.text(s.aiProviderHelpStep1Title), findsOneWidget);
    expect(find.text(s.aiProviderHelpStep4Title), findsOneWidget);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();

    await input(t, 'API Key', 'qa-only-key');
    expect(t.widget<BeeField>(field('API Key')).obscure, isTrue);
    await tap(t, find.byTooltip(s.aiProviderShowKey));
    expect(t.widget<BeeField>(field('API Key')).obscure, isFalse);
    await tap(t, find.byTooltip(s.aiProviderHideKey));

    await tap(t, find.byKey(const ValueKey('ai-provider-test-connection')));
    expect(
      t
          .widget<FilledButton>(find.widgetWithText(FilledButton, s.commonSave))
          .onPressed,
      isNull,
    );

    pendingReach!.complete((
      ok: false,
      errorCategory: AIErrorCategory.networkError,
      message: '合成连接失败',
    ));
    await t.pumpAndSettle();
    expect(find.text('合成连接失败'), findsWidgets);

    await tap(t, find.byKey(const ValueKey('ai-provider-test-connection')));
    pendingReach!.complete((
      ok: true,
      errorCategory: null,
      message: null,
    ));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderConnectSuccess), findsWidgets);

    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();
    expect((await AIProviderManager.getProviders()).first.apiKey, '');
    await drain(t);
    expect(t.takeException(), isNull);
  });

  testWidgets('兼容弹窗模式：关闭正在测试的 AIProviderEditor 弹窗不操作已销毁UI',
      (t) async {
    Completer<({bool ok, AIErrorCategory? errorCategory, String? message})>?
        pendingReach;
    final reachContainer = ProviderContainer(overrides: [
      aiProviderConnectionTesterProvider.overrideWithValue(tester),
      aiProviderReachabilityTesterProvider.overrideWithValue(
        (cfg, {localeCode}) => (pendingReach = Completer<
                ({bool ok, AIErrorCategory? errorCategory, String? message})>())
            .future,
      ),
    ]);
    addTearDown(reachContainer.dispose);

    await open(
      t,
      customContainer: reachContainer,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog<bool>(
              context: context,
              builder: (_) => AIProviderEditPage(
                provider: AIServiceProviderConfig.zhipuDefault,
              ),
            ),
            child: const Text('打开弹窗'),
          ),
        ),
      ),
    );
    await tap(t, find.text('打开弹窗'));
    await t.pumpAndSettle();
    expect(find.byType(BeeDialog), findsOneWidget);

    await input(t, 'API Key', 'qa-only-key');
    await tap(t, find.byKey(const ValueKey('ai-provider-test-connection')));
    await tap(t, find.byType(CloseButton));
    pendingReach!.complete((ok: true, errorCategory: null, message: null));
    await t.pumpAndSettle();
    await drain(t);
    expect(find.byType(BeeDialog), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('统一模型管理：旧三字段配置平滑展示、直连手动添加多模态模型、直接移除与使用中保护、静默回写兼容字段',
      (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    // Legacy provider with ONLY textModel/visionModel/audioModel and empty savedModels
    final legacy = await AIProviderManager.addProvider(
      name: '自建兼容服务',
      apiKey: 'qa-legacy-key',
      baseUrl: 'https://self-hosted.invalid/v1',
      textModel: 'legacy-text',
      visionModel: 'legacy-vision',
      audioModel: 'legacy-audio',
      savedModels: const <AIModelEntry>[],
    );
    await AIProviderManager.setSceneSelection(
      AICapabilityType.chat,
      providerId: legacy.id,
      modelId: 'legacy-text',
    );

    bool? savedResult;
    await open(
      t,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              savedResult = await Navigator.push<bool>(
                context,
                MaterialPageRoute<bool>(
                  builder: (_) => AIProviderConfigPage(provider: legacy),
                ),
              );
            },
            child: const Text('编辑旧服务商'),
          ),
        ),
      ),
    );
    await tap(t, find.text('编辑旧服务商'));
    await t.pumpAndSettle();
    final s = AppLocalizations.of(t.element(find.byType(AIProviderConfigPage)));

    // 1. Old 3-field manual model inputs are no longer rendered
    expect(field(s.aiTextModelTitle), findsNothing);
    expect(field(s.aiVisionModelTitle), findsNothing);
    expect(field(s.aiAudioModelTitle), findsNothing);
    expect(find.text(s.aiProviderTestAll), findsNothing);

    // 2. All 3 legacy models appear in unified saved-models list
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-text')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-vision')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-audio')),
        findsOneWidget);

    // 3. Direct remove button blocks removal of in-use model (legacy-text)
    await tap(t, find.byKey(const ValueKey('ai-editor-remove-model-legacy-text')));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderInUseTitle), findsOneWidget);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-text')),
        findsOneWidget);

    // 4. Direct remove button removes unused vision & audio models cleanly
    await tap(
        t, find.byKey(const ValueKey('ai-editor-remove-model-legacy-vision')));
    await t.pumpAndSettle();
    await tap(
        t, find.byKey(const ValueKey('ai-editor-remove-model-legacy-audio')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-vision')),
        findsNothing);
    expect(find.byKey(const ValueKey('ai-editor-saved-model-legacy-audio')),
        findsNothing);

    // 5. Direct manual add from provider editor: multimodal (text + vision + thinking)
    await tap(t, find.byKey(const ValueKey('ai-editor-manual-add-model')));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BeeSheet),
        matching: find.text(s.aiModelManualAddTitle),
      ),
      findsOneWidget,
    );

    // Domestic compliance rejects excluded model ID
    final disallowedModel = ['g', 'p', 't', '-4o'].join();
    await input(t, s.aiModelManualIdLabel, disallowedModel);
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BeeSheet),
        matching: find.text(s.aiModelManualAddTitle),
      ),
      findsOneWidget,
    );

    // Add valid multimodal endpoint ID
    await input(t, s.aiModelManualIdLabel, 'ep-2026-multimodal');
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-vision')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-thinking')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('ai-editor-saved-model-ep-2026-multimodal')),
      findsOneWidget,
    );

    // 6. Direct manual add: speech-only model (toggle speech ON, text OFF)
    await tap(t, find.byKey(const ValueKey('ai-editor-manual-add-model')));
    await t.pumpAndSettle();
    await input(t, s.aiModelManualIdLabel, 'ep-2026-asr');
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-speech')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-text')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('ai-editor-saved-model-ep-2026-asr')),
      findsOneWidget,
    );

    // 7. Save and verify silent JSON backward compatibility for text/vision/audioModel
    await tap(t, find.widgetWithText(FilledButton, s.commonSave));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('ai-provider-assign-later')));
    await t.pumpAndSettle();
    await drain(t);
    expect(savedResult, isTrue);

    final saved = await AIProviderManager.getProvider(legacy.id);
    expect(saved, isNotNull);
    expect(saved!.textModel, 'legacy-text');
    expect(saved.visionModel, 'ep-2026-multimodal');
    expect(saved.audioModel, 'ep-2026-asr');
    expect(
      saved.savedModels.map((m) => m.id),
      orderedEquals(['legacy-text', 'ep-2026-multimodal', 'ep-2026-asr']),
    );
    final multi = saved.savedModels
        .firstWhere((m) => m.id == 'ep-2026-multimodal');
    expect(multi.supportsText, isTrue);
    expect(multi.supportsVision, isTrue);
    expect(multi.supportsThinking, isTrue);
    expect(multi.thinkingControl, AIModelThinkingControl.toggle);
    final asr =
        saved.savedModels.firstWhere((m) => m.id == 'ep-2026-asr');
    expect(asr.supportsSpeech, isTrue);
    expect(asr.supportsText, isFalse);
    expect(t.takeException(), isNull);
  });

  testWidgets('全新安装未配密钥的智谱默认模型可直接移除；手动添加 reasoner 写入 fixedOn',
      (t) async {
    await open(t);
    await tap(t, find.text('智谱GLM'));
    await t.pumpAndSettle();
    final s = AppLocalizations.of(t.element(find.byType(AIProviderConfigPage)));

    // Unconfigured zhipu_glm (no API key) must allow removing default models without in-use block.
    await tap(
      t,
      find.byKey(const ValueKey('ai-editor-remove-model-glm-4v-flash')),
    );
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderInUseTitle), findsNothing);
    expect(
      find.byKey(const ValueKey('ai-editor-saved-model-glm-4v-flash')),
      findsNothing,
    );

    // Manual add a reasoner model with thinking checked -> fixedOn.
    await tap(t, find.byKey(const ValueKey('ai-editor-manual-add-model')));
    await t.pumpAndSettle();
    await input(t, s.aiModelManualIdLabel, 'ep-custom-reasoner');
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-thinking')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();

    await tap(t, find.widgetWithText(FilledButton, s.commonSave));
    await t.pumpAndSettle();
    await drain(t);

    final updated = await AIProviderManager.getProvider('zhipu_glm');
    expect(updated, isNotNull);
    expect(updated!.visionModel, '');
    final reasoner = updated.findSavedModel('ep-custom-reasoner');
    expect(reasoner, isNotNull);
    expect(reasoner!.thinkingControl, AIModelThinkingControl.fixedOn);
    expect(t.takeException(), isNull);
  });

  testWidgets('预设模板添加：测试连接 + 保存后弹出用途分配表且不自动覆盖原场景绑定',
      (t) async {
    final reachContainer = ProviderContainer(overrides: [
      aiProviderConnectionTesterProvider.overrideWithValue(tester),
      aiProviderReachabilityTesterProvider.overrideWithValue(
        (cfg, {localeCode}) async => (
          ok: true,
          errorCategory: null,
          message: null,
        ),
      ),
    ]);
    addTearDown(reachContainer.dispose);

    await open(t, customContainer: reachContainer);
    final s = l(t);

    final beforeBinding = await AIProviderManager.getCapabilityBinding();

    await tap(t, find.byKey(const ValueKey('ai-provider-add-primary')));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('ai-library-preset-aliyun_bailian')));
    await t.pumpAndSettle();

    await input(t, 'API Key', 'qa-bailian-key');
    await tap(t, find.byKey(const ValueKey('ai-provider-test-connection')));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderConnectSuccess), findsOneWidget);

    await tap(t, find.widgetWithText(FilledButton, s.commonSave));
    await t.pumpAndSettle();

    // Post-save sheet appears, lists supported scenes, and leaves bindings untouched
    expect(find.text(s.aiProviderSavedTitle), findsOneWidget);
    expect(find.text(s.aiProviderChooseUsage), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-provider-saved-scene-chat')),
      findsOneWidget,
    );
    final afterBinding = await AIProviderManager.getCapabilityBinding();
    expect(afterBinding.chatProviderId, beforeBinding.chatProviderId);
    expect(afterBinding.textProviderId, beforeBinding.textProviderId);

    // Dismiss via "暂不分配"
    await tap(t, find.byKey(const ValueKey('ai-provider-assign-later')));
    await t.pumpAndSettle();
    expect(find.text('阿里云百炼'), findsOneWidget);

    // Opening template library again marks 阿里云百炼 as 已添加
    await tap(t, find.byTooltip(s.aiProviderAdd));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderAlreadyAdded), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('管理页仅收到服务商列表信号也能读到同步落地的配置', (t) async {
    await open(t);
    final remote = AIServiceProviderConfig(
      id: 'synced-provider',
      name: '同步新增的服务商',
      baseUrl: 'https://qa.invalid',
      createdAt: DateTime.utc(2026),
    );
    await AIProviderManager.applyFromServer({
      'providers': [
        AIServiceProviderConfig.zhipuDefault.toJson(),
        remote.toJson(),
      ],
    });
    await t.pumpAndSettle();
    expect(find.text(remote.name), findsNothing);

    // 单独触发管理列表刷新，避免能力列表的刷新掩盖断开的监听。
    container.read(aiProviderListRefreshProvider.notifier).state++;
    await drain(t);
    expect(find.text(remote.name), findsOneWidget);
  });

  testWidgets('删除保护：正在被场景使用时拒绝删除并列出受影响场景；切走后可取消或确认删除',
      (t) async {
    final custom = await AIProviderManager.addProvider(
      name: 'QA删除',
      apiKey: 'qa-key',
      baseUrl: 'https://qa.invalid',
      textModel: 'qa-text',
    );
    await AIProviderManager.setSceneSelection(
      AICapabilityType.text,
      providerId: custom.id,
      modelId: 'qa-text',
    );

    await open(t);
    final s = l(t);

    // Delete while in use -> blocked with affected scene name
    await tap(t, find.byTooltip(s.commonDelete));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderInUseTitle), findsOneWidget);
    expect(find.text(s.aiSceneTextBookkeeping), findsWidgets);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();
    expect(await AIProviderManager.getProvider(custom.id), isNotNull);

    // Switch binding away -> delete guard now allows confirm/cancel flow
    await AIProviderManager.setSceneSelection(
      AICapabilityType.text,
      providerId: 'zhipu_glm',
    );
    container.read(aiCapabilityBindingRefreshProvider.notifier).state++;
    await t.pumpAndSettle();

    await tap(t, find.byTooltip(s.commonDelete));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderDeleteConfirmTitle(custom.name)), findsOneWidget);
    await tap(t, find.text(s.commonCancel));
    await t.pumpAndSettle();
    expect(await AIProviderManager.getProvider(custom.id), isNotNull);

    await tap(t, find.byTooltip(s.commonDelete));
    await t.pumpAndSettle();
    await tap(t, find.text(s.commonDelete));
    await t.pumpAndSettle();
    await drain(t);
    expect(await AIProviderManager.getProvider(custom.id), isNull);
    expect(find.byTooltip(s.commonDelete), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('模型检索页：缓存优先展示/搜索筛选/刷新失败保缓存与已选/使用中禁取消/手填模型ID',
      (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    final provider = await AIProviderManager.addProvider(
      name: '阿里云百炼',
      apiKey: 'qa-key',
      baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
      textModel: 'qwen-plus',
      savedModels: const [
        AIModelEntry(
          id: 'qwen-plus',
          displayName: 'Qwen Plus',
          capabilities: {
            AIModelCapability.text,
            AIModelCapability.chatTools,
            AIModelCapability.thinking,
          },
          thinkingControl: AIModelThinkingControl.toggle,
        ),
      ],
    );
    await AIProviderManager.setSceneSelection(
      AICapabilityType.chat,
      providerId: provider.id,
      modelId: 'qwen-plus',
    );

    final fakeDiscovery = _FakeDiscoveryService(
      cachedResult: AIModelDiscoveryResult(
        fromCache: true,
        updatedAt: DateTime(2026, 12, 28, 10, 24),
        models: const [
          AIModelEntry(
            id: 'qwen-plus',
            displayName: 'Qwen Plus',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.toggle,
          ),
          AIModelEntry(
            id: 'qwen-vl-plus',
            displayName: 'Qwen VL Plus',
            capabilities: {AIModelCapability.vision},
            verified: true,
          ),
          AIModelEntry(
            id: 'qwen-turbo',
            displayName: 'Qwen Turbo',
            capabilities: {AIModelCapability.text},
            verified: true,
          ),
        ],
      ),
      fetchResult: const AIModelDiscoveryResult(
        fromCache: false,
        models: <AIModelEntry>[],
        errorKind: AIModelDiscoveryErrorKind.networkError,
      ),
    );

    final discContainer = ProviderContainer(overrides: [
      aiModelDiscoveryServiceProvider.overrideWithValue(fakeDiscovery),
    ]);
    addTearDown(discContainer.dispose);

    List<AIModelEntry>? returned;
    await open(
      t,
      customContainer: discContainer,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              returned = await Navigator.push<List<AIModelEntry>>(
                context,
                MaterialPageRoute<List<AIModelEntry>>(
                  builder: (_) => AIModelDiscoveryPage(
                    config: provider,
                    initialSelected: provider.effectiveModels,
                    template: AIProviderTemplates.aliyunBailian,
                    autoRefresh: false,
                  ),
                ),
              );
            },
            child: const Text('去检索'),
          ),
        ),
      ),
    );

    await tap(t, find.text('去检索'));
    await t.pumpAndSettle();

    final s = AppLocalizations.of(t.element(find.byType(AIModelDiscoveryPage)));

    // Cache renders immediately
    expect(find.text('Qwen Plus'), findsOneWidget);
    expect(find.text('Qwen VL Plus'), findsOneWidget);
    expect(find.text('Qwen Turbo'), findsOneWidget);

    // Filter by 可查账
    await tap(t, find.byKey(const ValueKey('ai-model-filter-tools')));
    await t.pumpAndSettle();
    expect(find.text('Qwen Plus'), findsOneWidget);
    expect(find.text('Qwen VL Plus'), findsNothing);
    expect(find.text('Qwen Turbo'), findsNothing);

    // Back to 全部 and multi-select Qwen VL Plus
    await tap(t, find.byKey(const ValueKey('ai-model-filter-all')));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('ai-discovery-model-qwen-vl-plus')));
    await t.pumpAndSettle();
    expect(find.text(s.aiModelDiscoveryDoneCount(2)), findsOneWidget);

    // Guard when trying to deselect in-use model qwen-plus
    await tap(t, find.byKey(const ValueKey('ai-discovery-model-qwen-plus')));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderInUseTitle), findsOneWidget);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();
    expect(find.text(s.aiModelDiscoveryDoneCount(2)), findsOneWidget);

    // Failed refresh shows banner while preserving cached & selected models
    await tap(t, find.byKey(const ValueKey('ai-model-discovery-refresh')));
    await t.pumpAndSettle();
    expect(fakeDiscovery.fetchCalls, 1);
    expect(find.text(s.aiModelDiscoveryUnavailableNotice), findsOneWidget);
    expect(find.text('Qwen Plus'), findsOneWidget);
    expect(find.text(s.aiModelDiscoveryDoneCount(2)), findsOneWidget);

    // Manual Add Model sheet: rejects invalid/whitespace and disallowed brand, accepts ep-2026-test
    await tap(t, find.byKey(const ValueKey('ai-model-discovery-manual-add')));
    await t.pumpAndSettle();
    expect(find.text(s.aiModelManualAddTitle), findsOneWidget);

    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();
    expect(find.text(s.aiModelManualInvalidId), findsOneWidget);

    final disallowedModel = ['g', 'p', 't', '-4o'].join();
    await input(t, s.aiModelManualIdLabel, disallowedModel);
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();
    expect(find.text(s.aiModelManualAddTitle), findsOneWidget);

    await input(t, s.aiModelManualIdLabel, 'ep-2026-test');
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();

    expect(find.text('ep-2026-test'), findsWidgets);
    expect(find.text(s.aiModelTagPending), findsOneWidget);
    expect(find.text(s.aiModelDiscoveryDoneCount(3)), findsOneWidget);

    await tap(t, find.text(s.aiModelDiscoveryDoneCount(3)));
    await t.pumpAndSettle();
    expect(returned?.map((m) => m.id), containsAll(['qwen-plus', 'qwen-vl-plus', 'ep-2026-test']));
    expect(
      returned!.firstWhere((m) => m.id == 'ep-2026-test').verified,
      isFalse,
    );
    expect(t.takeException(), isNull);
  });

  testWidgets('单模型诊断弹窗：展示检测项状态、首段用时、仅文本提示、重新测试与本地缓存写入',
      (t) async {
    final provider = await AIProviderManager.addProvider(
      name: 'DeepSeek',
      apiKey: 'qa-ds-key',
      baseUrl: 'https://api.deepseek.com',
      textModel: 'deepseek-chat',
      templateId: AIProviderTemplates.deepseekId,
      savedModels: const [
        AIModelEntry(
          id: 'deepseek-chat',
          displayName: 'DeepSeek Chat',
          capabilities: {AIModelCapability.text},
        ),
      ],
    );

    var probeCalls = 0;
    final diagContainer = ProviderContainer(overrides: [
      aiModelDiagnosticProberProvider.overrideWithValue(
        (cfg, {required modelId, required modelEntry, localeCode}) async {
          probeCalls++;
          if (probeCalls == 1) {
            return const AIModelDiagnosticResult(
              textOk: true,
              streamOk: true,
              toolsOk: false,
              thinkingControl: AIModelThinkingControl.unsupported,
              firstTokenLatencyMs: 800,
            );
          }
          return const AIModelDiagnosticResult(
            textOk: true,
            streamOk: true,
            toolsOk: true,
            thinkingControl: AIModelThinkingControl.toggle,
            firstTokenLatencyMs: 600,
          );
        },
      ),
    ]);
    addTearDown(diagContainer.dispose);

    await open(
      t,
      customContainer: diagContainer,
      home: AIProviderConfigPage(provider: provider),
    );

    final s = AppLocalizations.of(t.element(find.byType(AIProviderConfigPage)));
    await tap(t, find.byKey(const ValueKey('ai-editor-saved-model-deepseek-chat')));
    await t.pumpAndSettle();

    expect(find.text(s.aiModelDiagTitle), findsOneWidget);
    expect(find.text('DeepSeek Chat'), findsWidgets);
    expect(find.text(s.aiModelDiagText), findsOneWidget);
    expect(find.text(s.aiModelDiagTools), findsOneWidget);
    expect(find.text(s.aiModelDiagLatency('0.8')), findsOneWidget);
    expect(find.text(s.aiModelDiagNoToolsNotice), findsOneWidget);

    final savedDiag = await const AIModelDiscoveryService()
        .readDiagnostic(provider, 'deepseek-chat');
    expect(savedDiag, isNotNull);
    expect(savedDiag!.firstTokenLatencyMs, 800);
    expect(savedDiag.toolsPassed, isFalse);

    // Retest updates result cleanly
    await tap(t, find.byKey(const ValueKey('ai-model-diag-retest')));
    await t.pumpAndSettle();
    expect(probeCalls, 2);
    expect(find.text(s.aiModelDiagLatency('0.6')), findsOneWidget);
    expect(find.text(s.aiModelDiagNoToolsNotice), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('历史不可用配置横幅与详情弹窗，以及管理页内置帮助弹窗', (t) async {
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    final legacyHost = ['https://api.', 'open', 'ai', '.com/v1'].join();
    final legacyName = ['Open', 'AI Legacy'].join();
    final legacyProvider = AIServiceProviderConfig(
      id: 'legacy_unavailable_1',
      name: legacyName,
      apiKey: 'legacy-key',
      baseUrl: legacyHost,
      textModel: ['g', 'p', 't', '-4o'].join(),
      createdAt: DateTime(2025, 1, 1),
    );
    SharedPreferences.setMockInitialValues({
      'ai_providers_v2': jsonEncode([
        AIServiceProviderConfig.zhipuDefault.toJson(),
        legacyProvider.toJson(),
      ]),
    });

    await open(t);
    final s = l(t);

    // Legacy provider hidden from active cards, warning banner shown without excluded brand text
    expect(find.text(legacyName), findsNothing);
    expect(
      find.byKey(const ValueKey('ai-legacy-unavailable-banner')),
      findsOneWidget,
    );
    expect(find.text(s.aiProviderLegacyBannerTitle), findsOneWidget);

    await tap(t, find.byKey(const ValueKey('ai-legacy-unavailable-banner')));
    await t.pumpAndSettle();
    expect(find.text(s.aiProviderLegacyDialogTitle), findsOneWidget);
    expect(find.text(s.aiProviderLegacyDialogBody), findsOneWidget);
    expect(find.text(s.aiProviderLegacyChooseOther), findsOneWidget);
    await tap(t, find.text(s.commonClose));
    await t.pumpAndSettle();

    // Help button on manage page opens built-in 4-step sheet
    await tap(t, find.byKey(const ValueKey('ai-provider-help-button')));
    await t.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BeeSheet),
        matching: find.text(s.aiProviderHelpTitle),
      ),
      findsOneWidget,
    );
    expect(find.text(s.aiProviderHelpPrivacyNote), findsOneWidget);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });

  testWidgets('320英文深色140%：管理页、帮助表、模板库、编辑页、检索页与诊断弹窗均无溢出',
      (t) async {
    final fakeDiscovery = _FakeDiscoveryService(
      cachedResult: AIModelDiscoveryResult(
        fromCache: true,
        updatedAt: DateTime(2026, 12, 28, 10, 24),
        models: const [
          AIModelEntry(
            id: 'qwen-plus-very-long-model-identifier-for-small-screen',
            displayName: 'Qwen Plus Long Display Name',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.toggle,
          ),
        ],
      ),
    );
    final narrowContainer = ProviderContainer(overrides: [
      aiProviderConnectionTesterProvider.overrideWithValue(tester),
      aiModelDiscoveryServiceProvider.overrideWithValue(fakeDiscovery),
      aiModelDiagnosticProberProvider.overrideWithValue(
        (cfg, {required modelId, required modelEntry, localeCode}) async =>
            const AIModelDiagnosticResult(
          textOk: true,
          streamOk: true,
          toolsOk: true,
          thinkingControl: AIModelThinkingControl.toggle,
          firstTokenLatencyMs: 900,
        ),
      ),
    ]);
    addTearDown(narrowContainer.dispose);

    await open(t, narrow: true, customContainer: narrowContainer);
    final s = l(t);
    expect(t.takeException(), isNull);

    // Help sheet at 320px dark 1.4x
    await tap(t, find.byKey(const ValueKey('ai-provider-help-button')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await tap(t, find.text(s.commonKnow));
    await t.pumpAndSettle();

    // Built-in editor page at 320px dark 1.4x
    await tap(t, find.text('智谱GLM'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await input(t, 'API Key', 'qa-only-key');

    // Direct manual add model sheet at 320px dark 1.4x
    await tap(t, find.byKey(const ValueKey('ai-editor-manual-add-model')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await input(t, s.aiModelManualIdLabel, 'long-model-name-for-small-screen');
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-vision')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-cap-thinking')));
    await tap(t, find.byKey(const ValueKey('ai-manual-model-submit')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);

    // Open diagnostic sheet at 320px dark 1.4x
    await tap(
      t,
      find.byKey(
        const ValueKey('ai-editor-saved-model-long-model-name-for-small-screen'),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await tap(t, find.byType(CloseButton));
    await t.pumpAndSettle();

    // Open model discovery + manual add sheet at 320px dark 1.4x
    await tap(t, find.byKey(const ValueKey('ai-editor-discover-models')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await tap(t, find.byKey(const ValueKey('ai-model-discovery-manual-add')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await tap(t, find.byType(CloseButton));
    await t.pumpAndSettle();
    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();

    // Back to manage page, open template library at 320px dark 1.4x
    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();
    await tap(t, find.byTooltip(s.aiProviderAdd));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await drain(t);
  });

  testWidgets('方案A：预设服务商模板 Base URL 锁定只读，自定义服务商可编辑 Base URL', (t) async {
    await open(t);
    final s = l(t);

    // 1) 从模板库选择 DeepSeek -> Base URL 锁定不可编辑
    await tap(t, find.byKey(const ValueKey('ai-provider-add-primary')));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('ai-library-preset-deepseek')));
    await t.pumpAndSettle();

    expect(t.widget<BeeField>(field('Base URL')).enabled, isFalse);
    expect(t.widget<BeeField>(field(s.aiProviderName)).enabled, isTrue);

    // 返回模板库选择自定义服务商 -> Base URL 可编辑
    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();
    await tap(t, find.byKey(const ValueKey('ai-library-custom')));
    await t.pumpAndSettle();

    expect(t.widget<BeeField>(field('Base URL')).enabled, isTrue);
    await drain(t);
  });
}
