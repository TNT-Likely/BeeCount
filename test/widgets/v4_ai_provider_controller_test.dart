import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/providers/controllers/ai_provider_editor_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Tester implements AIProviderConnectionTester {
  final pending = <ProviderTestCapability, Completer<(bool, String?)>>{};
  final calls = <ProviderTestCapability>[];
  @override
  Future<(bool, String?)> test(
      AIServiceProviderConfig config, ProviderTestCapability capability,
      {void Function(AgentModelCapabilities)? onCapabilities}) {
    calls.add(capability);
    return (pending[capability] = Completer<(bool, String?)>()).future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l = lookupAppLocalizations(const Locale('zh'));

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ai_providers_v2':
          jsonEncode([AIServiceProviderConfig.zhipuDefault.toJson()])
    });
  });

  AIProviderEditorController create({
    _Tester? tester,
    AIServiceProviderConfig? original,
    AIProviderTemplate? template,
    AIProviderReachabilityTester? reachabilityTester,
    Future<void> Function(AIServiceProviderConfig)? onInvalidateCapabilities,
  }) =>
      AIProviderEditorController(
        l: l,
        original: original,
        template: template,
        tester: tester ?? _Tester(),
        reachabilityTester: reachabilityTester,
        onInvalidateCapabilities: onInvalidateCapabilities,
      );

  void fill(AIProviderEditorController c) {
    c.name.text = ' QA服务商 ';
    c.url.text = ' https://qa.invalid/v1 ';
    c.key.text = ' qa-only-key ';
    c.text.text = ' qa-text ';
    c.vision.text = ' qa-vision ';
  }

  test('缺名称/URL拒绝，不要求密钥或全部模型，也不写配置', () async {
    final c = create();
    expect((await c.save()).$2, l.aiProviderNameRequired);
    c.name.text = 'QA';
    expect((await c.save()).$2, l.aiProviderBaseUrlRequired);
    expect((await AIProviderManager.getProviders()).length, 1);
    c.dispose();
  });

  test('新增编辑保留身份/创建时间，原精简模型及空密钥允许保存', () async {
    final c = create();
    fill(c);
    expect((await c.save()).$1, isTrue);
    final p = (await AIProviderManager.getProviders()).last;
    expect(p.name, 'QA服务商');
    expect(p.baseUrl, 'https://qa.invalid/v1');
    expect(p.apiKey, 'qa-only-key');
    expect(p.audioModel, '');
    c.dispose();
    final edit = create(original: p);
    edit.name.text = '改名';
    edit.key.clear();
    expect((await edit.save()).$1, isTrue);
    final updated = (await AIProviderManager.getProviders()).last;
    expect(updated.id, p.id);
    expect(updated.createdAt, p.createdAt);
    expect(updated.apiKey, '');
    expect(updated.visionModel, p.visionModel);
    edit.dispose();
  });

  test('内置服务商身份/名称/URL保持原值，只保存允许修改的字段', () async {
    final p = AIServiceProviderConfig.zhipuDefault,
        c = create(original: AIServiceProviderConfig.zhipuDefault);
    c.name.text = '不应覆盖';
    c.url.text = 'https://invalid.example';
    c.text.text = ' QA模型 ';
    expect((await c.save()).$1, isTrue);
    final saved = (await AIProviderManager.getProviders()).first;
    expect(saved.id, p.id);
    expect(saved.name, p.name);
    expect(saved.baseUrl, p.baseUrl);
    expect(saved.createdAt, p.createdAt);
    expect(saved.textModel, 'QA模型');
    c.dispose();
  });

  test('真实请求边界在App，测试中阻止保存/重复提交并呈现成功失败', () async {
    final tester = _Tester(), c = create(tester: tester);
    fill(c);
    final future = c.test(ProviderTestCapability.text);
    expect(c.busy, isTrue);
    expect(c.statuses[ProviderTestCapability.text], TestStatus.testing);
    expect((await c.save()).$1, isFalse);
    expect((await AIProviderManager.getProviders()).length, 1);
    tester.pending[ProviderTestCapability.text]!.complete((true, '工具调用兼容'));
    await future;
    expect(c.statuses[ProviderTestCapability.text], TestStatus.success);
    expect(c.details[ProviderTestCapability.text], '工具调用兼容');
    final failing = c.test(ProviderTestCapability.vision);
    tester.pending[ProviderTestCapability.vision]!.complete((false, '合成失败'));
    await failing;
    expect(c.statuses[ProviderTestCapability.vision], TestStatus.failed);
    expect(c.details[ProviderTestCapability.vision], '合成失败');
    c.dispose();
  });

  test('三能力原并行一键测试，以及关闭后完成不通知已销毁控制器', () async {
    final tester = _Tester(), c = create(tester: tester);
    fill(c);
    c.speech.text = 'qa-audio';
    final all = c.testAll();
    expect(tester.calls.toSet(), ProviderTestCapability.values.toSet());
    for (final pending in tester.pending.values) {
      pending.complete((true, null));
    }
    await all;
    expect(c.statuses.values.every((s) => s == TestStatus.success), isTrue);
    final pending = c.test(ProviderTestCapability.text);
    c.dispose();
    tester.pending[ProviderTestCapability.text]!.complete((true, null));
    await pending;
  });

  test('中性国内模型提示词不含排除品牌', () {
    final c = create();
    expect(c.modelHint(ProviderTestCapability.text), l.aiProviderTextModelHint);
    expect(
      c.modelHint(ProviderTestCapability.vision),
      l.aiProviderVisionModelHint,
    );
    expect(
      c.modelHint(ProviderTestCapability.speech),
      l.aiProviderSpeechModelHint,
    );
    for (final cap in ProviderTestCapability.values) {
      expect(
        AiDomesticCompliance.containsDisallowedBrand(c.modelHint(cap)),
        isFalse,
      );
    }
    c.dispose();
  });

  test('模板预填连接信息且新增预设不置为 isBuiltIn', () async {
    final c = create(template: AIProviderTemplates.aliyunBailian);
    expect(c.builtIn, isFalse);
    expect(c.name.text, AIProviderTemplates.aliyunBailian.name);
    expect(c.url.text, AIProviderTemplates.aliyunBailian.baseUrl);
    expect(c.protocol, AIProviderProtocol.standardChat);
    expect(c.templateId, AIProviderTemplates.aliyunBailianId);
    expect(c.savedModels.map((m) => m.id), containsAll(['qwen-plus', 'qwen-vl-plus']));

    c.key.text = 'qa-bailian-key';
    expect((await c.save()).$1, isTrue);
    final saved = c.lastSavedProvider!;
    expect(saved.isBuiltIn, isFalse);
    expect(saved.templateId, AIProviderTemplates.aliyunBailianId);
    expect(saved.protocol, AIProviderProtocol.standardChat);
    expect(saved.savedModels.length, 2);
    c.dispose();
  });

  test('savedModels 与文本/视觉/语音字段双向同步', () {
    final c = create(template: AIProviderTemplates.custom);
    expect(c.savedModels, isEmpty);

    c.setSavedModels(const [
      AIModelEntry(
        id: 'qwen-flash',
        displayName: 'Qwen Flash',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
      ),
      AIModelEntry(
        id: 'qwen-plus',
        displayName: 'Qwen Plus',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
      ),
      AIModelEntry(
        id: 'qwen-vl-plus',
        displayName: 'Qwen VL Plus',
        capabilities: {AIModelCapability.vision},
      ),
      AIModelEntry(
        id: 'sensevoice-small',
        displayName: 'SenseVoice Small',
        capabilities: {AIModelCapability.speech},
      ),
    ]);

    expect(c.text.text, 'qwen-flash');
    expect(c.vision.text, 'qwen-vl-plus');
    expect(c.speech.text, 'sensevoice-small');
    expect(c.savedModels.length, 4);

    // Updating a single model preserves all other entries.
    c.updateSavedModel(
      const AIModelEntry(
        id: 'qwen-plus',
        displayName: 'Qwen Plus',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
        verified: true,
      ),
    );
    expect(
      c.savedModels.firstWhere((m) => m.id == 'qwen-plus').verified,
      isTrue,
    );

    // Clearing all saved models clears legacy fields.
    c.setSavedModels(const []);
    expect(c.text.text, '');
    expect(c.vision.text, '');
    expect(c.speech.text, '');
    c.dispose();
  });

  test('addManualModel / removeSavedModel 维护 savedModels 并静默同步兼容主模型字段',
      () async {
    final c = create(template: AIProviderTemplates.custom);
    c.name.text = '火山方舟';
    c.url.text = 'https://ark.cn-beijing.volces.com/api/v3';
    c.key.text = 'qa-ark-key';

    // Adding first multimodal model populates both text & vision primary fields.
    c.addManualModel(
      const AIModelEntry(
        id: 'ep-primary',
        displayName: 'ep-primary',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.vision,
          AIModelCapability.thinking,
        },
      ),
    );
    expect(c.text.text, 'ep-primary');
    expect(c.vision.text, 'ep-primary');
    expect(c.speech.text, '');

    // Adding second text model preserves existing text primary.
    c.addManualModel(
      const AIModelEntry(
        id: 'ep-secondary',
        displayName: 'ep-secondary',
        capabilities: {AIModelCapability.text},
      ),
    );
    expect(c.text.text, 'ep-primary');

    // Re-adding existing ID merges extra capabilities without duplicating.
    c.addManualModel(
      const AIModelEntry(
        id: 'ep-secondary',
        displayName: 'ep-secondary',
        capabilities: {AIModelCapability.speech},
      ),
    );
    expect(c.savedModels.length, 2);
    expect(c.speech.text, 'ep-secondary');

    // Removing primary falls back text -> ep-secondary and clears vision.
    expect(c.removeSavedModel('ep-primary'), isTrue);
    expect(c.removeSavedModel('non-existent'), isFalse);
    expect(c.text.text, 'ep-secondary');
    expect(c.vision.text, '');
    expect(c.speech.text, 'ep-secondary');

    // Save persists backward-compatible legacy fields alongside savedModels.
    expect((await c.save()).$1, isTrue);
    final saved = c.lastSavedProvider!;
    expect(saved.textModel, 'ep-secondary');
    expect(saved.visionModel, '');
    expect(saved.audioModel, 'ep-secondary');
    expect(saved.savedModels.map((m) => m.id), ['ep-secondary']);
    c.dispose();
  });

  test('测试连接状态流转、阻断保存与变更凭据自动重置', () async {
    final pending = Completer<
        ({bool ok, AIErrorCategory? errorCategory, String? message})>();
    final c = create(
      template: AIProviderTemplates.deepseek,
      reachabilityTester: (cfg, {localeCode}) => pending.future,
    );
    c.key.text = 'qa-ds-key';

    final future = c.testConnection();
    expect(c.connectionStatus, TestStatus.testing);
    expect(c.busy, isTrue);
    expect((await c.save()).$1, isFalse);

    pending.complete((ok: true, errorCategory: null, message: null));
    final result = await future;
    expect(result.$1, isTrue);
    expect(c.connectionStatus, TestStatus.success);
    expect(c.connectionMessage, l.aiProviderConnectSuccess);

    // Editing key resets stale reachability status.
    c.key.text = 'qa-ds-key-rotated';
    expect(c.connectionStatus, TestStatus.idle);
    expect(c.connectionMessage, isNull);
    c.dispose();
  });

  test('国内版合规校验拦截受限地址或模型ID并拒绝保存', () async {
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    addTearDown(AiDomesticCompliance.resetForTesting);
    final blockedHost = ['https://api.', 'open', 'ai', '.com/v1'].join();
    final blockedModel = ['g', 'p', 't', '-4o-mini'].join();

    final c = create();
    c.name.text = '自定义通道';
    c.url.text = blockedHost;
    final resHost = await c.save();
    expect(resHost.$1, isFalse);
    expect(resHost.$2, isNotNull);

    c.url.text = 'https://self-hosted.example/v1';
    c.text.text = blockedModel;
    final resModel = await c.save();
    expect(resModel.$1, isFalse);
    expect(resModel.$2, isNotNull);
    expect((await AIProviderManager.getProviders()).length, 1);
    c.dispose();
  });

  test('修改地址/密钥/模型保存时触发能力缓存失效回调', () async {
    final added = await AIProviderManager.addProvider(
      name: '百炼测试',
      apiKey: 'old-key',
      baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
      textModel: 'qwen-plus',
    );
    final invalidated = <AIServiceProviderConfig>[];
    final c = create(
      original: added,
      onInvalidateCapabilities: (cfg) async => invalidated.add(cfg),
    );
    c.key.text = 'new-key';
    expect((await c.save()).$1, isTrue);
    expect(invalidated.length, 2);
    expect(invalidated.first.apiKey, 'old-key');
    expect(invalidated.last.apiKey, 'new-key');
    c.dispose();
  });

  test('预设服务商模板默认锁定官方 Base URL；自定义服务商与已改非官方地址的历史配置可编辑', () async {
    // 1) 从官方预设新建 -> 锁定官方地址，即使改动 url.text 保存仍使用官方地址
    final presetNew = create(template: AIProviderTemplates.deepseek);
    expect(presetNew.baseUrlLocked, isTrue);
    presetNew.key.text = 'sk-deepseek-lock';
    presetNew.url.text = 'https://proxy.example.invalid/v1';
    expect((await presetNew.save()).$1, isTrue);
    expect(presetNew.lastSavedProvider!.baseUrl, AIProviderTemplates.deepseek.baseUrl);
    presetNew.dispose();

    // 2) 编辑已保存且使用官方地址的预设 -> 保持锁定
    final presetEdit = create(original: presetNew.lastSavedProvider);
    expect(presetEdit.baseUrlLocked, isTrue);
    presetEdit.dispose();

    // 3) 编辑历史上已改成非官方地址的预设配置 -> 保留可编辑不锁死
    final legacyCustomUrl = await AIProviderManager.addProvider(
      name: 'DeepSeek 代理',
      apiKey: 'sk-proxy',
      baseUrl: 'https://my-proxy.example.invalid/v1',
      templateId: 'deepseek',
      textModel: 'deepseek-chat',
    );
    final legacyEdit = create(original: legacyCustomUrl);
    expect(legacyEdit.baseUrlLocked, isFalse);
    legacyEdit.dispose();

    // 4) 自定义服务商新建 -> 可编辑
    final customNew = create(template: AIProviderTemplates.custom);
    expect(customNew.baseUrlLocked, isFalse);
    customNew.dispose();
  });
}
