import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/local/native_local_model.dart';
import 'package:beecount/ai/local/on_device_model.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../local/fake_download_sites.dart';

class _RecordingRuntime extends FakeRuntime {
  @override
  bool get supportsVision => true;

  @override
  LocalTextGeneration generate({
    required String model,
    required String prompt,
    String grammar = '',
    int context = 4096,
    int maxTokens = 384,
    Duration timeout = const Duration(seconds: 40),
    ({String projector, LocalImagePixels image})? vision,
  }) {
    final files = [
      File(model).uri.pathSegments.last,
      if (vision != null) File(vision.projector).uri.pathSegments.last,
    ];
    return LocalTextGeneration(Future.value(files.join('+')), () {});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const text = AICapabilityType.text;
  const vision = AICapabilityType.vision;
  const speech = AICapabilityType.speech;
  const local = AIServiceProviderConfig.onDeviceId;
  AIServiceProviderConfig cloud(String id) => AIServiceProviderConfig(
        id: id,
        name: id,
        apiKey: 'synthetic',
        baseUrl: 'https://offline.invalid',
        textModel: 'synthetic',
        visionModel: 'synthetic-vision',
        audioModel: 'synthetic-stt',
        createdAt: DateTime.utc(2026),
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ai_text_on_device_v1': true,
      'ai_providers_v2': jsonEncode([
        AIServiceProviderConfig.zhipuDefault.toJson(),
        cloud('cloud-old').toJson(),
        cloud('cloud-new').toJson(),
      ]),
      'ai_capability_binding_v2': jsonEncode(const AICapabilityBinding(
        textProviderId: 'cloud-old',
        visionProviderId: 'cloud-old',
        speechProviderId: 'cloud-old',
      ).toJson()),
      'ai_strategy': 'cloud_only',
    });
  });

  test('device override stays private while cloud settings sync', () async {
    expect((await AIProviderManager.getProviderForCapability(text))?.id, local);
    expect((await AIProviderManager.getProviderForCapability(vision))?.id,
        'cloud-old');
    expect((await AIProviderManager.getProviderForCapability(speech))?.id,
        'cloud-old');

    await AIProviderManager.applyFromServer({
      'binding': const AICapabilityBinding(
        textProviderId: 'cloud-new',
        visionProviderId: 'cloud-new',
        speechProviderId: 'cloud-old',
      ).toJson(),
      'strategy': 'local_first',
    });
    final snapshot = await AIProviderManager.snapshotForSync();
    expect(snapshot['binding']['textProviderId'], 'cloud-new');
    expect(snapshot['strategy'], 'local_first');
    expect(jsonEncode(snapshot), isNot(contains(local)));
    expect(
        (await AIProviderManager.getEffectiveCapabilityBinding())
            .textProviderId,
        local);
    expect((await AIProviderManager.getProviderForCapability(vision))?.id,
        'cloud-new');
  });

  test('本机按场景绑定基础模型与对应视觉扩展，切换或移除时不串用权重', () async {
    final directory = await Directory.systemTemp.createTemp('local-models-');
    addTearDown(() => directory.delete(recursive: true));
    final runtime = _RecordingRuntime();
    final catalog = OnDeviceModel.createCatalog(
      runtime: runtime,
      cacheDirectory: () async => directory,
    );
    if (const String.fromEnvironment('BEECOUNT_LOCAL_AI_MODEL') == '0.8b') {
      expect(catalog.single.name, 'Qwen3.5 0.8B');
      expect(catalog.single.projector, isNull);
      return;
    }
    const qwen = 'Qwen3.5 2B';
    const mini = 'MiniCPM-V 4.7 1B';
    const qwenFile = 'Qwen3.5-2B-f6d5376.gguf';
    const miniFile = 'MiniCPM-V-4_7-1B-Q4_K_M-e81247f.gguf';
    const miniVision = 'MiniCPM-V-4_7-1B-mmproj-F16-4x-e81247f.gguf';
    final cache = await Directory('${directory.path}/local-ai').create();
    // Sparse files exercise the install checks without fetching any weights.
    Future<void> install(String name, int bytes) async {
      final file = await File('${cache.path}/$name').open(mode: FileMode.write);
      try {
        await file.truncate(bytes);
      } finally {
        await file.close();
      }
    }

    await OnDeviceModel.withModels(catalog, () async {
      final config = AIProviderManager.onDeviceConfig;
      for (final scene in [AICapabilityType.chat, text, vision]) {
        expect(config.modelsForScene(scene).map((m) => m.id), [qwen, mini]);
      }
      expect(catalog.last.sizeLabel, '672 MB');
      expect(catalog.last.projector!.sizeLabel, '901 MB');
      await install(qwenFile, 1280835840);
      await install('Qwen3.5-2B-mmproj-F16-f6d5376.gguf', 668227264);
      await install(miniFile, 672003680);
      expect(await AIProviderFactory.chat('legacy'), qwenFile);
      await AIProviderManager.setSceneSelection(text,
          providerId: local, modelId: mini);
      expect(await AIProviderFactory.chat('text'), miniFile);
      expect(await AIProviderFactory.chat('chat', scene: AICapabilityType.chat),
          qwenFile);
      await expectLater(
        AIProviderManager.setSceneSelection(vision,
            providerId: local, modelId: mini),
        throwsA(LocalInferenceError.modelUnavailable),
      );
      expect(await AIProviderManager.isOnDeviceSelected(vision), isFalse);
      await install(miniVision, 901033888);
      await AIProviderManager.setSceneSelection(vision,
          providerId: local, modelId: mini);
      final selection = await AIProviderManager.getEffectiveCapabilityBinding();
      expect(selection.visionModelId, mini);
      expect(selection.textModelId, mini);
      expect(selection.chatModelId, qwen);
      expect(jsonEncode(await AIProviderManager.snapshotForSync()),
          isNot(contains(mini)));
      final response = await catalog.last.generateVision(
          image: (rgba: Uint8List(4), width: 1, height: 1), prompt: 'image');
      expect(await response.result, '$miniFile+$miniVision');
      await AIProviderManager.withTextProvider(() async {
        await AIProviderManager.setSceneSelection(text,
            providerId: local, modelId: qwen);
        expect(await AIProviderFactory.chat('pinned'), miniFile);
      });
      expect(await AIProviderFactory.chat('next'), qwenFile);
      await catalog.last.remove();
      expect(await catalog.first.visionReady(), isTrue);
      expect(await catalog.last.projector!.ready(), isTrue);
      expect(await AIProviderManager.isSceneConfigured(vision), isFalse);
      expect((await AIProviderManager.resolveSceneSelection(vision))?.modelId,
          mini);
      await expectLater(
        AIProviderFactory.vision(File('unused.png'), 'image'),
        throwsA(isA<AIException>().having(
            (e) => e.code, 'code', AIExceptionCode.localModelUnavailable)),
      );
    });
  });

  test('an unavailable device model stays selected and never reaches cloud',
      () async {
    expect((await AIChatService.validateTextService()).isValid, isFalse);
    final missing = isA<AIException>().having(
      (error) => error.code,
      'code',
      AIExceptionCode.localModelUnavailable,
    );
    await expectLater(AIProviderFactory.chat('synthetic'), throwsA(missing));
    await expectLater(
      AIProviderFactory.chatWithToolsStream(messages: const [], tools: const [])
          .toList(),
      throwsA(missing),
    );
    expect(await AIProviderManager.isOnDeviceTextSelected(), isTrue);
  });

  test('a request retains its binding through a manual switch', () async {
    await AIProviderManager.withTextProvider(() async {
      expect(
          (await AIProviderManager.getProviderForCapability(text))?.id, local);
      await AIProviderManager.setCapabilityProvider(text, 'cloud-new');
      expect(
          (await AIProviderManager.getProviderForCapability(text))?.id, local);
      expect(AIProviderManager.isOnDeviceTextRequest(), isTrue);
    });
    expect(AIProviderManager.isOnDeviceTextRequest(), isFalse);
    expect((await AIProviderManager.getProviderForCapability(text))?.id,
        'cloud-new');
    await expectLater(
      AIProviderFactory.chat('synthetic'),
      throwsA(isA<AIException>().having(
          (error) => error.code, 'code', AIExceptionCode.cloudConsentRequired)),
    );
  });

  test('vision override is stored on this device and survives missing weights',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ai_vision_on_device_v1', true);
    expect(
        (await AIProviderManager.getEffectiveCapabilityBinding())
            .visionProviderId,
        local);

    await AIProviderManager.applyFromServer({
      'binding': const AICapabilityBinding(
        textProviderId: 'cloud-new',
        visionProviderId: 'cloud-new',
        speechProviderId: 'cloud-old',
      ).toJson(),
    });
    final snapshot = await AIProviderManager.snapshotForSync();
    expect(snapshot['binding']['visionProviderId'], 'cloud-new');
    expect(jsonEncode(snapshot), isNot(contains(local)));
    expect(await AIProviderManager.isCapabilityConfigured(vision), isFalse);
    await expectLater(
      AIProviderFactory.vision(File('unused-in-recovery.png'), 'synthetic'),
      throwsA(isA<AIException>().having((error) => error.code, 'code',
          AIExceptionCode.localModelUnavailable)),
    );
    expect(await AIProviderManager.isOnDeviceSelected(vision), isTrue);

    await AIProviderManager.setCapabilityProvider(vision, 'cloud-new');
    expect((await AIProviderManager.getProviderForCapability(vision))?.id,
        'cloud-new');
    expect((await AIProviderManager.getProviderForCapability(text))?.id, local);
    expect((await AIProviderManager.getProviderForCapability(speech))?.id,
        'cloud-old');
  });

  test('speech uses its own device binding even after a cloud sync', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ai_speech_on_device_v1', true);

    await AIProviderManager.applyFromServer({
      'binding': const AICapabilityBinding(
        textProviderId: 'cloud-new',
        visionProviderId: 'cloud-old',
        speechProviderId: 'cloud-new',
      ).toJson(),
    });
    final snapshot = await AIProviderManager.snapshotForSync();
    expect(snapshot['binding']['speechProviderId'], 'cloud-new');
    expect(jsonEncode(snapshot), isNot(contains(local)));
    expect(
        (await AIProviderManager.getEffectiveCapabilityBinding())
            .speechProviderId,
        local);
    expect(await AIProviderManager.isCapabilityConfigured(speech), isFalse);
    await expectLater(
      AIProviderFactory.speechToText(File('unused-in-recovery.wav')),
      throwsA(isA<AIException>().having((error) => error.code, 'code',
          AIExceptionCode.localModelUnavailable)),
    );
    expect(await AIProviderManager.isOnDeviceSelected(speech), isTrue);

    await AIProviderManager.setCapabilityProvider(speech, 'cloud-new');
    expect((await AIProviderManager.getProviderForCapability(speech))?.id,
        'cloud-new');
    expect((await AIProviderManager.getProviderForCapability(text))?.id, local);
    expect((await AIProviderManager.getProviderForCapability(vision))?.id,
        'cloud-old');
  });
}
