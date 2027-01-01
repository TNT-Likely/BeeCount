import 'dart:convert';
import 'dart:io';

import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
