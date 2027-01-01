import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/speech_wav.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/services/ai/voice_transcript_preview.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LoopbackOnly extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..findProxy = (uri) {
          if (uri.host != InternetAddress.loopbackIPv4.address) {
            throw StateError('Unexpected endpoint');
          }
          return 'DIRECT';
        };
}

AIServiceProviderConfig _provider([int port = 12345]) =>
    AIServiceProviderConfig(
        id: 'custom_asr',
        name: 'ASR',
        baseUrl: 'http://127.0.0.1:$port/v1',
        apiKey: 'test',
        textModel: 'model',
        audioModel: 'whisper-1',
        createdAt: DateTime.utc(2026));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final local = AIServiceProviderConfig.onDevice('', audioModel: 'test');

  testWidgets('单次录音至多 12 次，停止及本机转写不再请求', (tester) async {
    var calls = 0;
    final texts = <String>[];
    for (final provider in [_provider(), local]) {
      final preview = VoiceTranscriptPreview(
        provider: provider,
        source: File('unused'),
        onText: texts.add,
        transcribe: (_, __, ___) async => '  ${++calls}  ',
      );
      preview.start();
      preview.start();
      await tester.pump(const Duration(milliseconds: 1199));
      expect(calls, provider.isOnDevice ? 12 : 0);
      await tester.pump(const Duration(milliseconds: 1));
      expect(calls, provider.isOnDevice ? 12 : 1);
      await tester.pump(const Duration(seconds: 100));
      preview.stop();
      expect(texts, List.generate(12, (i) => '${i + 1}'));
    }
    expect(calls, 12);
  });

  testWidgets('慢请求不重叠，四秒超时，迟到的结果无效且下次可恢复', (tester) async {
    final calls = <CancelToken>[];
    final delayed = Completer<String>();
    final texts = <String>[];
    final preview = VoiceTranscriptPreview(
      provider: _provider(),
      source: File('unused'),
      onText: texts.add,
      transcribe: (_, __, token) async {
        calls.add(token);
        return calls.length == 1 ? await delayed.future : '恢复';
      },
    );
    preview.start();
    await tester.pump(const Duration(milliseconds: 1200));
    expect(calls.single.isCancelled, isFalse);
    await tester.pump(const Duration(seconds: 4));
    expect(calls.single.isCancelled, isTrue);
    await tester.pump(const Duration(seconds: 5));
    expect(calls, hasLength(1));
    delayed.complete('迟到');
    await tester.pump();
    expect(texts, isEmpty);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(texts, ['恢复']);
    preview.stop();
    await tester.pump(const Duration(seconds: 5));
    expect(calls, hasLength(2));
  });

  group('录音快照', () {
    late Directory dir;
    late File file;
    const second = 32000;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      dir = await Directory.systemTemp.createTemp('voice_test_');
      file = File('${dir.path}/recording.wav');
    });
    tearDown(() => dir.delete(recursive: true));

    test('Android 未回写的 WAV 头，只取最近八秒并忽略末尾不完整采样', () async {
      final original = Uint8List(44 + 10 * second + 1)
        ..fillRange(44, 44 + 2 * second, 1)
        ..fillRange(44 + 2 * second, 44 + 10 * second, 2);
      await file.writeAsBytes(original);
      final clip = (await readPreviewWav(file))!;
      expect(clip, hasLength(44 + 8 * second));
      expect(clip.skip(44).every((b) => b == 2), isTrue);
      final header = ByteData.sublistView(clip);
      expect(header.getUint32(4, Endian.little), clip.length - 8);
      expect(header.getUint32(40, Endian.little), 8 * second);
      expect(header.getUint32(24, Endian.little), 16000);
      expect(header.getUint16(22, Endian.little), 1);
      expect(header.getUint16(34, Endian.little), 16);
      expect(await file.readAsBytes(), original);
    });

    test('兼容带填充块和临时长度的 RIFF，跳过立体声、损坏和过短录音', () async {
      await file
          .writeAsBytes(Uint8List(44 + second)..fillRange(44, 44 + second, 9));
      final wav = (await readPreviewWav(file))!;
      final padded = Uint8List.fromList([
        ...wav.take(36),
        ...'FLLR'.codeUnits,
        3,
        0,
        0,
        0,
        1,
        2,
        3,
        0,
        ...'data'.codeUnits,
        0,
        0,
        0,
        0,
        ...wav.skip(44)
      ]);
      await file.writeAsBytes(padded);
      expect(await readPreviewWav(file), wav);
      for (final invalid in [
        padded..[22] = 2,
        Uint8List(44 + second)..[2] = 1,
        Uint8List(second)
      ]) {
        await file.writeAsBytes(invalid);
        expect(await readPreviewWav(file), isNull);
      }
    });

    test('旧版智谱语音使用授权的地址和对话协议，改地址后必须重新授权', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final config = AIServiceProviderConfig.zhipuDefault.copyWith(
          apiKey: 'test',
          audioModel: 'glm-4-voice',
          baseUrl: 'http://127.0.0.1:${server.port}/api/paas/v4/',
        );
        await AiPrivacyConsentStore.acceptForScene(
            scene: AICapabilityType.speech,
            providerId: config.id,
            endpoint: config.baseUrl);
        final paths = <String>[];
        final wav = createSpeechWav(second);
        await file.writeAsBytes(wav);
        server.listen((req) async {
          paths.add(req.uri.path);
          final body = jsonDecode(await utf8.decoder.bind(req).join());
          expect(body['model'], 'glm-4-voice');
          final audio = body['messages'].last['content'].first['input_audio'];
          expect(base64Decode(audio['data']), wav);
          req.response
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({
              'choices': [
                {
                  'message': {'content': '午饭二十八块'}
                }
              ],
              'usage': {'total_tokens': 5}
            }));
          await req.response.close();
        });
        expect(await transcribeVoicePreview(file, config, CancelToken()),
            '午饭二十八块');
        await expectLater(
            transcribeVoicePreview(
                file,
                config.copyWith(baseUrl: '${config.baseUrl}other'),
                CancelToken()),
            throwsA(isA<AIException>().having(
                (e) => e.code, 'code', AIExceptionCode.cloudConsentRequired)));
        expect(paths, ['/api/paas/v4/chat/completions']);
        expect(dir.listSync().single.path, file.path);
      }, _LoopbackOnly());
    });

    test('整段录音只转写一次，先发布原文再请求文字记账', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final config = _provider(server.port);
        await AIProviderManager.addProviderWithConfig(config);
        for (final scene in [AICapabilityType.speech, AICapabilityType.text]) {
          await AIProviderManager.setSceneSelection(scene,
              providerId: config.id);
          await AiPrivacyConsentStore.acceptForScene(
              scene: scene, providerId: config.id, endpoint: config.baseUrl);
        }
        final events = <String>[];
        await file.writeAsBytes(createSpeechWav(second * 2));
        server.listen((request) async {
          events.add(request.uri.path);
          await request.drain<void>();
          request.response
            ..headers.contentType = ContentType.json
            ..write(jsonEncode(request.uri.path.endsWith('/transcriptions')
                ? {'text': '午饭二十八元'}
                : {
                    'choices': [
                      {
                        'message': {'role': 'assistant', 'content': '[]'}
                      }
                    ]
                  }));
          await request.response.close();
        });
        final result = await const DefaultAiExtractionEngine().extractFromAudio(
            file, AiExtractionContext.fallback,
            onTranscribed: (text) async => events.add(text));
        expect(result.recognizedText, '午饭二十八元');
        expect(events,
            ['/v1/audio/transcriptions', '午饭二十八元', '/v1/chat/completions']);
      }, _LoopbackOnly());
    });

    test('仅向已授权端点发临时 WAV，撤销、失败和取消均清理片段', () async {
      await HttpOverrides.runWithHttpOverrides(() async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        final config = _provider(server.port);
        final original = Uint8List(44 + second)..fillRange(44, 44 + second, 5);
        await file.writeAsBytes(original);
        final bodies = <String>[];
        final pending = Completer<void>();
        server.listen((req) async {
          bodies.add(await latin1.decoder.bind(req).join());
          if (bodies.length == 3) {
            pending.complete();
            return;
          }
          req.response
            ..statusCode = bodies.length == 2 ? 503 : 200
            ..headers.contentType = ContentType.json
            ..write(jsonEncode({'text': '午饭二十八块'}));
          await req.response.close();
        });
        Future<String?> send(AIServiceProviderConfig provider,
                [CancelToken? token]) =>
            transcribeVoicePreview(file, provider, token ?? CancelToken());
        final denied = throwsA(isA<AIException>().having(
            (e) => e.code, 'code', AIExceptionCode.cloudConsentRequired));
        expect(await send(local), isNull);
        await expectLater(send(config), denied);
        expect(bodies, isEmpty);
        await AiPrivacyConsentStore.acceptForScene(
            scene: AICapabilityType.speech,
            providerId: config.id,
            endpoint: config.baseUrl);
        expect(await send(config), '午饭二十八块');
        expect(bodies.single, contains('filename="preview.wav"'));
        expect(bodies.single,
            contains(latin1.decode((await readPreviewWav(file))!)));
        expect(dir.listSync().single.path, file.path);
        await expectLater(send(config), throwsA(isA<AIException>()));
        expect(dir.listSync().single.path, file.path);
        final token = CancelToken();
        final cancelled =
            expectLater(send(config, token), throwsA(isA<AIException>()));
        await pending.future.timeout(const Duration(seconds: 3));
        token.cancel();
        await cancelled.timeout(const Duration(seconds: 2));
        await AiPrivacyConsentStore.revokeForProvider(config.id);
        await expectLater(send(config), denied);
        expect(bodies, hasLength(3));
        expect(dir.listSync().single.path, file.path);
        expect(await file.readAsBytes(), original);
      }, _LoopbackOnly());
    });
  });
}
