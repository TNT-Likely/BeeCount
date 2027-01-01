import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 不注入 Dio，走与真实调用相同的协议分支。即使回归到固定云端地址也禁止出网。
class _LoopbackOnly extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..findProxy = (uri) {
          if (uri.host != InternetAddress.loopbackIPv4.address) {
            throw StateError('Unexpected speech endpoint: ${uri.path}');
          }
          return 'DIRECT';
        };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const asr = AIModelEntry(
    id: 'glm-asr-2512',
    capabilities: {AIModelCapability.speech},
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('智谱预设默认使用转写模型，设备已选的语音模型按原值读取', () async {
    final config = AIServiceProviderConfig.zhipuDefault;
    expect(config.audioModel, asr.id);
    expect(AIProviderTemplates.zhipu.defaultAudioModel, asr.id);
    expect(
        AIProviderTemplates.zhipu.suggestedModels
            .singleWhere((model) => model.id == asr.id)
            .supportsSpeech,
        isTrue);
    SharedPreferences.setMockInitialValues({
      AIConstants.keyGlmAudioModel: 'glm-4-voice',
    });
    await AIProviderManager.migrateFromOldConfig();
    expect((await AIProviderManager.getProvider(config.id))?.audioModel,
        'glm-4-voice');
  });

  test('旧版没有指定音频模型时使用 ASR，已有配置不随默认值变化', () async {
    SharedPreferences.setMockInitialValues(
        {AIConstants.keyGlmModel: 'glm-4-flash'});
    await AIProviderManager.migrateFromOldConfig();
    final config =
        await AIProviderManager.getProvider(AIProviderTemplates.zhipuId);
    expect(config?.audioModel, asr.id);
    await AIProviderManager.updateProvider(
        config!.copyWith(audioModel: 'glm-4-voice'));
    await AIProviderManager.migrateFromOldConfig();
    expect((await AIProviderManager.getProvider(config.id))?.audioModel,
        'glm-4-voice');
  });

  test('智谱 ASR 在能力测试、单模型诊断和语音记账中统一上传单声道 WAV', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requests = <String>[];
    var reply = <String, String>{'text': ''};
    server.listen((request) async {
      final body = await latin1.decoder.bind(request).join();
      requests.add(body);
      request.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await request.response.close();
      expect(request.method, 'POST');
      expect(request.uri.path, '/api/paas/v4/audio/transcriptions');
      expect(request.headers.contentType?.mimeType, 'multipart/form-data');
      expect(body.contains('name="model"\r\n\r\n${asr.id}\r\n'), isTrue);
      expect(body.contains('name="file"; filename="'), isTrue);
    });

    final config = AIServiceProviderConfig.zhipuDefault.copyWith(
      apiKey: 'test',
      baseUrl: 'http://127.0.0.1:${server.port}/api/paas/v4/',
      audioModel: asr.id,
    );
    await HttpOverrides.runWithHttpOverrides(() async {
      final check = await AIProviderFactory.validateSpeechCapability(config);
      expect(check.$1, isTrue, reason: check.$2);
      final diagnostic = await AIProviderFactory.probeModelDiagnostics(
        config.copyWith(audioModel: 'glm-4-voice'),
        modelId: asr.id,
        modelEntry: asr,
      );
      expect(diagnostic.speechOk, isTrue, reason: diagnostic.errorMessage);
      expect(requests, hasLength(2));

      // 复用实际发出的诊断 WAV，校验头部以及临时文件回收。
      for (final body in requests) {
        final filename =
            RegExp(r'filename="([^"]+\.wav)"').firstMatch(body)![1]!;
        expect(await File('${Directory.systemTemp.path}/$filename').exists(),
            isFalse);
        final header = ByteData.sublistView(
          latin1.encode(body.substring(body.indexOf('RIFF'))),
        );
        expect(header.getUint16(22, Endian.little), 1);
        expect(header.getUint32(24, Endian.little), 16000);
        expect(header.getUint16(34, Endian.little), 16);
      }
      final scratch = await Directory.systemTemp.createTemp('asr_');
      addTearDown(() => scratch.delete(recursive: true));
      final body = requests.first;
      final start = body.indexOf('RIFF');
      const size = 44 + 16000 * 2; // WAV 头和一秒单声道 16 位 PCM。
      final wav = latin1.encode(body.substring(start, start + size));
      final audio = await File('${scratch.path}/input.wav').writeAsBytes(wav);
      await AIProviderManager.updateProvider(config);
      await AIProviderManager.setSceneSelection(AICapabilityType.speech,
          providerId: config.id, modelId: asr.id);
      await expectLater(
        AIProviderFactory.recognizeSpeech(audio),
        throwsA(isA<AIException>().having(
            (e) => e.code, 'code', AIExceptionCode.cloudConsentRequired)),
      );
      expect(requests, hasLength(2));
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.speech,
        providerId: config.id,
        endpoint: config.baseUrl,
      );
      reply = {'text': '  午饭二十八元  '};
      final result = await AIProviderFactory.recognizeSpeech(audio);
      expect(result.text, '午饭二十八元');
      expect(result.onDevice, isFalse);
      expect(requests, hasLength(3));
      expect(requests.last.contains('filename="input.wav"'), isTrue);
      expect(requests.last.contains(latin1.decode(wav)), isTrue);

      reply = {'message': 'missing text'};
      await expectLater(
          AIProviderFactory.recognizeSpeech(audio),
          throwsA(isA<AIException>()
              .having((e) => e.code, 'code', AIExceptionCode.invalidResponse)));
      expect(requests, hasLength(4));
    }, _LoopbackOnly());
  });
}
