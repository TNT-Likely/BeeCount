import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/services/ai/ai_chat_request_options.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AIServiceProviderConfig deepseekConfig({
    String id = 'deepseek_1',
    String baseUrl = 'https://api.deepseek.com',
  }) =>
      AIServiceProviderConfig(
        id: id,
        name: 'DeepSeek',
        apiKey: 'sk-synthetic-ds',
        baseUrl: baseUrl,
        textModel: 'deepseek-chat',
        visionModel: 'deepseek-vl',
        audioModel: 'deepseek-asr',
        templateId: AIProviderTemplates.deepseekId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: const [
          AIModelEntry(
            id: 'deepseek-chat',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
            },
          ),
          AIModelEntry(
            id: 'deepseek-vl',
            capabilities: {AIModelCapability.vision},
          ),
          AIModelEntry(
            id: 'deepseek-asr',
            capabilities: {AIModelCapability.speech},
          ),
        ],
        createdAt: DateTime.utc(2026, 1, 1),
      );

  AIServiceProviderConfig bailianConfig({
    String id = 'aliyun_1',
    String baseUrl = 'https://dashscope.aliyuncs.com/compatible-mode/v1',
  }) =>
      AIServiceProviderConfig(
        id: id,
        name: '阿里云百炼',
        apiKey: 'sk-synthetic-qwen',
        baseUrl: baseUrl,
        textModel: 'qwen-plus',
        templateId: AIProviderTemplates.aliyunBailianId,
        protocol: AIProviderProtocol.standardChat,
        savedModels: AIProviderTemplates.aliyunBailian.suggestedModels,
        createdAt: DateTime.utc(2026, 1, 2),
      );

  ({Dio dio, int Function() callCount}) makeMockDio(String baseUrl) {
    var calls = 0;
    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = _StubHttpAdapter((options) async {
        calls++;
        if (options.path.contains('/audio/transcriptions')) {
          return ResponseBody.fromString(
            jsonEncode({'text': '午饭 35 元'}),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        }
        final data = options.data;
        if (data is Map && data['stream'] == true) {
          return ResponseBody.fromString(
            'data: ${jsonEncode({
                  'choices': [
                    {
                      'delta': {'content': 'ok-stream'},
                      'finish_reason': 'stop',
                    }
                  ]
                })}\n\n'
            'data: [DONE]\n\n',
            200,
            headers: {
              Headers.contentTypeHeader: ['text/event-stream']
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'ok-reply'}
              }
            ]
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      });
    return (dio: dio, callCount: () => calls);
  }

  setUp(() {
    AIProviderManager.onConfigChanged = null;
    SharedPreferences.setMockInitialValues({});
  });

  group('Per-scene/endpoint consent enforcement at outbound gates', () {
    test(
        'changing baseUrl locally revokes consent and blocks outbound calls until re-accepted for new URL',
        () async {
      final ds = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(ds);
      await AIProviderManager.setSceneSelection(
        AICapabilityType.chat,
        providerId: ds.id,
        modelId: 'deepseek-chat',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.text,
        providerId: ds.id,
        modelId: 'deepseek-chat',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.vision,
        providerId: ds.id,
        modelId: 'deepseek-vl',
      );
      await AIProviderManager.setSceneSelection(
        AICapabilityType.speech,
        providerId: ds.id,
        modelId: 'deepseek-asr',
      );

      // Initially legacy global consent was granted.
      await AiPrivacyConsentStore.accept();
      expect((await AIChatService.validateTextService()).isValid, isTrue);

      // Change baseUrl -> revokeForProvider must force reconfirmation.
      final moved = ds.copyWith(baseUrl: 'https://proxy.deepseek.invalid/v1');
      await AIProviderManager.updateProvider(moved);

      final mock = makeMockDio(moved.baseUrl);
      addTearDown(() => mock.dio.close(force: true));

      final validationBefore = await AIChatService.validateTextService();
      expect(validationBefore.isValid, isFalse);

      await expectLater(
        AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          configOverride: moved,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      await expectLater(
        AIProviderFactory.chatWithToolsStream(
          messages: const [
            {'role': 'user', 'content': 'hi'}
          ],
          tools: const [],
          configOverride: moved,
          dioOverride: mock.dio,
        ).toList(),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );

      final tmpFile = File(
        '${Directory.systemTemp.path}/bee_consent_test_${DateTime.now().microsecondsSinceEpoch}.bin',
      )..writeAsBytesSync(const [1, 2, 3, 4]);
      addTearDown(() async {
        if (await tmpFile.exists()) await tmpFile.delete();
      });

      await expectLater(
        AIProviderFactory.vision(
          tmpFile,
          'desc',
          configOverride: moved,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      await expectLater(
        AIProviderFactory.recognizeSpeech(
          tmpFile,
          configOverride: moved,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      // Zero network calls leaked while unconfirmed.
      expect(mock.callCount(), 0);

      // Re-accept ONLY for chat at the new endpoint.
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: moved.id,
        endpoint: moved.baseUrl,
      );

      expect((await AIChatService.validateTextService()).isValid, isTrue);
      final chatReply = await AIProviderFactory.chat(
        'hi',
        scene: AICapabilityType.chat,
        configOverride: moved,
        dioOverride: mock.dio,
      );
      expect(chatReply, 'ok-reply');
      expect(mock.callCount(), 1);

      final streamChunks = await AIProviderFactory.chatWithToolsStream(
        messages: const [
          {'role': 'user', 'content': 'hi'}
        ],
        tools: const [],
        configOverride: moved,
        dioOverride: mock.dio,
      ).toList();
      expect(streamChunks, hasLength(1));
      expect(mock.callCount(), 2);

      // Unconsented scene (text) on the same provider MUST still be blocked!
      await expectLater(
        AIProviderFactory.chat(
          '午饭 35',
          scene: AICapabilityType.text,
          configOverride: moved,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      expect(mock.callCount(), 2);
    });

    test(
        'applyFromServer syncing a NEW provider blocks outbound requests until local acceptForScene',
        () async {
      // Legacy device already accepted global privacy version.
      await AiPrivacyConsentStore.accept();
      final existingDs = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(existingDs);

      final syncedBailian = bailianConfig();
      await AIProviderManager.applyFromServer({
        'providers': [
          AIServiceProviderConfig.zhipuDefault.toJson(),
          existingDs.toJson(),
          syncedBailian.toJson(),
        ],
        'binding': AICapabilityBinding(
          chatProviderId: syncedBailian.id,
          chatModelId: 'qwen-plus',
          textProviderId: syncedBailian.id,
          textModelId: 'qwen-plus',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson(),
      });

      final mock = makeMockDio(syncedBailian.baseUrl);
      addTearDown(() => mock.dio.close(force: true));

      // Outbound calls and chat validation MUST be blocked before local confirmation.
      expect((await AIChatService.validateTextService()).isValid, isFalse);
      await expectLater(
        AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      await expectLater(
        AIProviderFactory.chatWithToolsStream(
          messages: const [
            {'role': 'user', 'content': 'hi'}
          ],
          tools: const [],
          dioOverride: mock.dio,
        ).toList(),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      expect(mock.callCount(), 0);

      // Local reconfirm flag must never leak into sync snapshot.
      final snapshotEncoded = jsonEncode(await AIProviderManager.snapshotForSync());
      expect(snapshotEncoded, isNot(contains('ai_privacy_consent')));

      // After explicit device-local acceptForScene -> allowed!
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: syncedBailian.id,
        endpoint: syncedBailian.baseUrl,
      );
      expect((await AIChatService.validateTextService()).isValid, isTrue);
      final reply = await AIProviderFactory.chat(
        'hi',
        scene: AICapabilityType.chat,
        dioOverride: mock.dio,
      );
      expect(reply, 'ok-reply');
      expect(mock.callCount(), 1);

      // Granular consent is now active -> unconsented provider (existingDs) is blocked.
      await expectLater(
        AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          configOverride: existingDs,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      expect(mock.callCount(), 1);
    });

    test(
        'applyFromServer changing existing provider baseUrl blocks requests until re-accepted',
        () async {
      final ds = deepseekConfig();
      await AIProviderManager.addProviderWithConfig(ds);
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: ds.id,
        endpoint: ds.baseUrl,
      );

      final moved = ds.copyWith(baseUrl: 'https://alt-endpoint.deepseek.invalid');
      await AIProviderManager.applyFromServer({
        'providers': [
          AIServiceProviderConfig.zhipuDefault.toJson(),
          moved.toJson(),
        ],
        'binding': AICapabilityBinding(
          chatProviderId: moved.id,
          chatModelId: 'deepseek-chat',
          textProviderId: moved.id,
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson(),
      });

      final mock = makeMockDio(moved.baseUrl);
      addTearDown(() => mock.dio.close(force: true));

      expect((await AIChatService.validateTextService()).isValid, isFalse);
      await expectLater(
        AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          dioOverride: mock.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      expect(mock.callCount(), 0);

      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: moved.id,
        endpoint: moved.baseUrl,
      );
      expect(
        await AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          dioOverride: mock.dio,
        ),
        'ok-reply',
      );
      expect(mock.callCount(), 1);
    });

    test(
        'legacy upgraded device with only global consent version and unchanged baseUrl stays compatible',
        () async {
      final ds = deepseekConfig();
      SharedPreferences.setMockInitialValues({
        AiPrivacyConsentStore.prefsKey: kAiPrivacyConsentVersion,
        'ai_chat_route_migrated_v1': true,
        'ai_providers_v2': jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          ds.toJson(),
        ]),
        'ai_capability_binding_v2': jsonEncode(AICapabilityBinding(
          chatProviderId: ds.id,
          chatModelId: 'deepseek-chat',
          textProviderId: ds.id,
          textModelId: 'deepseek-chat',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ).toJson()),
      });

      final mock = makeMockDio(ds.baseUrl);
      addTearDown(() => mock.dio.close(force: true));

      expect(
        await AiPrivacyConsentStore.hasEffectiveSceneConsent(
          scene: AICapabilityType.chat,
          provider: ds,
        ),
        isTrue,
      );
      expect((await AIChatService.validateTextService()).isValid, isTrue);
      expect(
        await AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          dioOverride: mock.dio,
        ),
        'ok-reply',
      );
      expect(mock.callCount(), 1);
    });

    test(
        'withChatRequest inherits chat scene consent for nested summaries and respects one-off approval',
        () async {
      final ds = deepseekConfig();
      final bailian = bailianConfig();
      await AIProviderManager.addProviderWithConfig(ds);
      await AIProviderManager.addProviderWithConfig(bailian);
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: ds.id,
        endpoint: ds.baseUrl,
      );

      final mockDs = makeMockDio(ds.baseUrl);
      final mockBailian = makeMockDio(bailian.baseUrl);
      addTearDown(() {
        mockDs.dio.close(force: true);
        mockBailian.dio.close(force: true);
      });

      // Inside chat request Zone for ds (consented ONLY for chat, NOT text),
      // a nested summary call using default scene=text still honors chat grant.
      await AIProviderManager.withChatRequest(
        AiChatRequestOptions(
          selection: ResolvedAIModelSelection(
            scene: AICapabilityType.chat,
            provider: ds,
            modelId: 'deepseek-chat',
          ),
        ),
        () async {
          final summary = await AIProviderFactory.chat(
            'summarize',
            dioOverride: mockDs.dio,
          );
          expect(summary, 'ok-reply');
        },
      );
      expect(mockDs.callCount(), 1);

      // A one-off chat override for bailian (approved once without permanent grant)
      // passes within the one-off request, while permanent calls remain blocked.
      await AIProviderManager.withChatRequest(
        AiChatRequestOptions(
          selection: ResolvedAIModelSelection(
            scene: AICapabilityType.chat,
            provider: bailian,
            modelId: 'qwen-plus',
          ),
          isOneOff: true,
        ),
        () async {
          final chunks = await AIProviderFactory.chatWithToolsStream(
            messages: const [
              {'role': 'user', 'content': 'hi'}
            ],
            tools: const [],
            dioOverride: mockBailian.dio,
          ).toList();
          expect(chunks, hasLength(1));
        },
      );
      expect(mockBailian.callCount(), 1);

      await expectLater(
        AIProviderFactory.chat(
          'hi',
          scene: AICapabilityType.chat,
          configOverride: bailian,
          dioOverride: mockBailian.dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.cloudConsentRequired,
        )),
      );
      expect(mockBailian.callCount(), 1);
    });
  });
}

final class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      _handler(options);

  @override
  void close({bool force = false}) {}
}
