import 'dart:convert';
import 'dart:io';

import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_model_discovery_service.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _MockResponder = Future<ResponseBody> Function(RequestOptions options);

class _FakeHttpClientAdapter implements HttpClientAdapter {
  _FakeHttpClientAdapter(this.responder);

  final _MockResponder responder;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(
  Object body, {
  int statusCode = 200,
}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const service = AIModelDiscoveryService();

  AIServiceProviderConfig sampleProvider({
    String id = 'sf_test',
    String apiKey = 'sk-secret-synthetic-123',
    String baseUrl = 'https://api.siliconflow.cn/v1/',
    String? templateId = AIProviderTemplates.siliconflowId,
  }) {
    return AIServiceProviderConfig(
      id: id,
      name: '硅基流动',
      apiKey: apiKey,
      baseUrl: baseUrl,
      templateId: templateId,
      protocol: AIProviderProtocol.standardChat,
      createdAt: DateTime.utc(2026),
    );
  }

  Dio makeDio(_FakeHttpClientAdapter adapter) {
    final dio = Dio();
    dio.httpClientAdapter = adapter;
    return dio;
  }

  setUp(() {
    AiDomesticCompliance.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AiDomesticCompliance.resetForTesting);

  test('OpenCode 模型发现带会话标识，标识不写入服务商或目录缓存', () async {
    final provider = sampleProvider(
      id: 'go',
      baseUrl: 'https://opencode.ai/zen/go/v1/',
      templateId: null,
    );
    final adapter = _FakeHttpClientAdapter((options) async => _jsonResponse({
          'data': [
            {'id': 'glm-4.7'}
          ]
        }));
    final dio = makeDio(adapter);
    addTearDown(() => dio.close(force: true));
    final result = await service.fetchModels(provider, dioOverride: dio);
    expect(result.models.single.id, 'glm-4.7');
    final session =
        adapter.requests.single.headers['x-opencode-session'] as String?;
    expect(session, isNotEmpty);
    expect(jsonEncode(provider.toJson()), isNot(contains(session!)));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AIModelDiscoveryService.catalogCachePrefsKey),
        isNot(contains(session)));
  });

  group('AIModelDiscoveryService cache-first & domestic filtering', () {
    setUp(() {
      AiDomesticCompliance.setDomesticOnlyOverride(true);
    });

    test(
        'fetches models, filters disallowed brands & offline entries BEFORE caching, and never stores raw apiKey',
        () async {
      final config = sampleProvider();
      expect(await service.readCached(config), isNull);

      final adapter = _FakeHttpClientAdapter((options) async {
        expect(options.path, 'https://api.siliconflow.cn/v1/models');
        expect(
          options.headers['Authorization'],
          'Bearer sk-secret-synthetic-123',
        );
        return _jsonResponse({
          'data': [
            {
              'id': 'deepseek-chat',
              'display_name': 'DeepSeek Chat',
              'capabilities': {'function_calling': true, 'thinking': true},
            },
            {
              'id': 'deepseek-reasoner',
              'name': 'DeepSeek Reasoner',
            },
            {
              'id': 'qwen-vl-plus',
              'display_name': 'Qwen VL Plus',
            },
            {
              'id': 'FunAudioLLM/SenseVoiceSmall',
              'display_name': 'SenseVoice Small',
            },
            // Offline/deprecated models must be skipped.
            {
              'id': 'ernie-old',
              'status': 'offline',
            },
            {
              'id': 'qwen-deprecated',
              'deprecated': true,
            },
            // Disallowed brands/models MUST be filtered before caching.
            {'id': 'openai/gpt-4o', 'display_name': 'GPT-4o'},
            {'id': 'gpt-4o-mini'},
            {'id': 'chatgpt-4o-latest'},
            {'id': 'whisper-1'},
            {'id': 'anthropic/claude-sonnet-4'},
            {'id': 'gemini-2.5-pro'},
            {'id': 'openrouter/auto'},
            {'id': 'grok-3-mini'},
            {'id': 'groq/compound'},
          ],
        });
      });

      final result = await service.fetchModels(
        config,
        dioOverride: makeDio(adapter),
      );

      expect(result.isSuccess, isTrue);
      expect(result.fromCache, isFalse);
      expect(result.updatedAt, isNotNull);
      expect(
        result.models.map((m) => m.id).toList(),
        [
          'deepseek-chat',
          'deepseek-reasoner',
          'qwen-vl-plus',
          'FunAudioLLM/SenseVoiceSmall',
        ],
      );

      // Verify conservative capability enrichment & verified == false.
      final dsChat = result.models[0];
      expect(dsChat.supportsText, isTrue);
      expect(dsChat.supportsChatTools, isTrue);
      expect(dsChat.thinkingControl, AIModelThinkingControl.toggle);
      expect(dsChat.verified, isFalse);

      final dsReasoner = result.models[1];
      expect(dsReasoner.thinkingControl, AIModelThinkingControl.fixedOn);
      expect(dsReasoner.verified, isFalse);

      final vl = result.models[2];
      expect(vl.supportsVision, isTrue);
      expect(vl.verified, isFalse);

      final asr = result.models[3];
      expect(asr.supportsSpeech, isTrue);
      expect(asr.verified, isFalse);

      // Inspect raw SharedPreferences cache: ZERO disallowed tokens, ZERO raw API key.
      final prefs = await SharedPreferences.getInstance();
      final rawCache =
          prefs.getString(AIModelDiscoveryService.catalogCachePrefsKey) ?? '';
      expect(rawCache, isNotEmpty);
      expect(rawCache, isNot(contains('sk-secret-synthetic-123')));
      expect(rawCache.toLowerCase(), isNot(contains('openai')));
      expect(rawCache.toLowerCase(), isNot(contains('gpt-4')));
      expect(rawCache.toLowerCase(), isNot(contains('chatgpt')));
      expect(rawCache.toLowerCase(), isNot(contains('whisper-1')));
      expect(rawCache.toLowerCase(), isNot(contains('gemini')));
      expect(rawCache.toLowerCase(), isNot(contains('openrouter')));
      expect(rawCache.toLowerCase(), isNot(contains('claude')));
      expect(rawCache.toLowerCase(), isNot(contains('grok')));
      expect(rawCache.toLowerCase(), isNot(contains('groq')));
      expect(rawCache, isNot(contains('ernie-old')));
      expect(rawCache, isNot(contains('qwen-deprecated')));

      // Local cache-first read succeeds without network.
      final cached = await service.readCached(config);
      expect(cached, isNotNull);
      expect(cached!.fromCache, isTrue);
      expect(cached.models.length, 4);
      expect(cached.updatedAt, result.updatedAt);
    });

    test('readCached filters disallowed entries even from pre-existing cache',
        () async {
      final config = sampleProvider();
      final hash = AIModelDiscoveryService.credentialHashFor(config);
      SharedPreferences.setMockInitialValues({
        AIModelDiscoveryService.catalogCachePrefsKey: jsonEncode({
          config.id: {
            'providerId': config.id,
            'credentialHash': hash,
            'updatedAt': DateTime.utc(2026).toIso8601String(),
            'models': [
              {'id': 'qwen-plus', 'displayName': 'Qwen Plus'},
              {'id': 'openai/gpt-4o', 'displayName': 'GPT-4o'},
              {'id': 'whisper-1', 'displayName': 'Whisper'},
            ],
          },
        }),
      });

      final cached = await service.readCached(config);
      expect(cached, isNotNull);
      expect(cached!.models.map((m) => m.id).toList(), ['qwen-plus']);
    });

    test(
        'refuses HTTP call for legacy unavailable provider and returns providerUnavailable',
        () async {
      final legacy = AIServiceProviderConfig(
        id: 'legacy_oai',
        name: 'OpenAI',
        apiKey: 'sk-legacy',
        baseUrl: 'https://api.openai.com/v1',
        textModel: 'gpt-4o',
        createdAt: DateTime.utc(2025),
      );
      final adapter = _FakeHttpClientAdapter((options) async {
        fail('Must not make any HTTP call for legacy unavailable provider');
      });

      final result = await service.fetchModels(
        legacy,
        dioOverride: makeDio(adapter),
      );

      expect(adapter.requests, isEmpty);
      expect(result.errorKind, AIModelDiscoveryErrorKind.providerUnavailable);
      expect(result.models, isEmpty);
    });

    test('supports pagination via next_page_token and enforces 5-page safety cap',
        () async {
      final config = sampleProvider(
        id: 'bailian_paged',
        baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
        templateId: AIProviderTemplates.aliyunBailianId,
      );

      var pageCall = 0;
      final adapter = _FakeHttpClientAdapter((options) async {
        pageCall++;
        if (pageCall == 1) {
          expect(options.queryParameters, isEmpty);
          return _jsonResponse({
            'models': [
              {'id': 'qwen-flash'},
            ],
            'next_page_token': 'tok-2',
          });
        }
        expect(options.queryParameters['page_token'], 'tok-2');
        return _jsonResponse({
          'models': [
            {'id': 'qwen-plus'},
          ],
        });
      });

      final pagedResult = await service.fetchModels(
        config,
        dioOverride: makeDio(adapter),
      );
      expect(pagedResult.isSuccess, isTrue);
      expect(pagedResult.models.map((m) => m.id), ['qwen-flash', 'qwen-plus']);
      expect(adapter.requests.length, 2);

      // Infinite has_more cap test.
      var infiniteCount = 0;
      final cappedAdapter = _FakeHttpClientAdapter((options) async {
        infiniteCount++;
        return _jsonResponse({
          'data': [
            {'id': 'qwen-page-$infiniteCount'},
          ],
          'has_more': true,
          'last_id': 'qwen-page-$infiniteCount',
        });
      });

      final cappedResult = await service.fetchModels(
        config,
        dioOverride: makeDio(cappedAdapter),
      );
      expect(cappedResult.isSuccess, isTrue);
      expect(
          cappedAdapter.requests.length, AIModelDiscoveryService.maxDiscoveryPages);
      expect(cappedResult.models.length, 5);
    });
  });

  group('Credential invalidation & diagnostics cache', () {
    test(
        'changing apiKey or baseUrl invalidates catalog and diagnostic caches automatically',
        () async {
      final config = sampleProvider();
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse({
          'data': [
            {'id': 'Qwen/Qwen3-8B'},
          ],
        }),
      );
      final fetched = await service.fetchModels(
        config,
        dioOverride: makeDio(adapter),
      );
      expect(fetched.isSuccess, isTrue);

      await service.saveDiagnostic(
        config,
        AIModelDiagnosticRecord(
          providerId: config.id,
          modelId: 'Qwen/Qwen3-8B',
          credentialHash: AIModelDiscoveryService.credentialHashFor(config),
          testedAt: DateTime.utc(2026),
          connectLatencyMs: 120,
          firstTokenLatencyMs: 380,
          toolRoundtripLatencyMs: 650,
          totalLatencyMs: 920,
          textPassed: true,
          streamingPassed: true,
          toolsPassed: true,
        ),
      );

      final diag = await service.readDiagnostic(config, 'Qwen/Qwen3-8B');
      expect(diag, isNotNull);
      expect(diag!.firstTokenLatencyMs, 380);
      expect(diag.toolsPassed, isTrue);

      // Rotate apiKey -> cache + diagnostics invalidated.
      final rotatedKey = config.copyWith(apiKey: 'sk-new-key');
      expect(await service.readCached(rotatedKey), isNull);
      expect(await service.readDiagnostic(rotatedKey, 'Qwen/Qwen3-8B'), isNull);

      // Re-populate with rotatedKey, then change baseUrl -> invalidated again.
      await service.fetchModels(rotatedKey, dioOverride: makeDio(adapter));
      expect(await service.readCached(rotatedKey), isNotNull);

      final movedUrl =
          rotatedKey.copyWith(baseUrl: 'https://alt.siliconflow.cn/v1');
      expect(await service.readCached(movedUrl), isNull);
    });

    test('clearCacheForProvider only clears the targeted provider', () async {
      final p1 = sampleProvider(id: 'p1');
      final p2 = sampleProvider(id: 'p2', baseUrl: 'https://api.deepseek.com');
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse({
          'data': [
            {'id': 'deepseek-chat'},
          ],
        }),
      );

      await service.fetchModels(p1, dioOverride: makeDio(adapter));
      await service.fetchModels(p2, dioOverride: makeDio(adapter));

      await AIModelDiscoveryService.clearCacheForProvider('p1');
      expect(await service.readCached(p1), isNull);
      expect(await service.readCached(p2), isNotNull);
    });
  });

  group('Typed error fallback preserving cached models', () {
    Future<void> seedCache(AIServiceProviderConfig config) async {
      final adapter = _FakeHttpClientAdapter(
        (_) async => _jsonResponse({
          'data': [
            {'id': 'deepseek-chat'},
            {'id': 'deepseek-reasoner'},
          ],
        }),
      );
      final seeded = await service.fetchModels(
        config,
        dioOverride: makeDio(adapter),
      );
      expect(seeded.isSuccess, isTrue);
      expect(seeded.models.length, 2);
    }

    test('401 / 403 maps to invalidAuth and preserves cached models', () async {
      final config = sampleProvider(
        id: 'ds_auth',
        baseUrl: 'https://api.deepseek.com',
      );
      await seedCache(config);

      for (final status in [401, 403]) {
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse(
            {'error': {'message': 'Invalid OpenAI-like key raw body'}},
            statusCode: status,
          ),
        );
        final res = await service.fetchModels(
          config,
          dioOverride: makeDio(adapter),
        );
        expect(res.errorKind, AIModelDiscoveryErrorKind.invalidAuth);
        expect(res.fromCache, isTrue);
        expect(res.models.map((m) => m.id), ['deepseek-chat', 'deepseek-reasoner']);
        // Raw upstream error body MUST NOT leak into errorDetail.
        expect(res.errorDetail ?? '', isNot(contains('OpenAI')));
      }
      expect((await service.readCached(config))?.models.length, 2);
    });

    test('402 / 429 maps to quotaExceeded and preserves cached models',
        () async {
      final config = sampleProvider(
        id: 'ds_quota',
        baseUrl: 'https://api.deepseek.com',
      );
      await seedCache(config);

      for (final status in [402, 429]) {
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse({'error': 'rate limit'}, statusCode: status),
        );
        final res = await service.fetchModels(
          config,
          dioOverride: makeDio(adapter),
        );
        expect(res.errorKind, AIModelDiscoveryErrorKind.quotaExceeded);
        expect(res.fromCache, isTrue);
        expect(res.models.length, 2);
      }
    });

    test('404 / 405 / 501 maps to listUnsupported and preserves cached models',
        () async {
      final config = sampleProvider(
        id: 'ark_1',
        baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
        templateId: AIProviderTemplates.volcengineArkId,
      );
      await seedCache(config);

      for (final status in [404, 405, 501]) {
        final adapter = _FakeHttpClientAdapter(
          (_) async => _jsonResponse({'error': 'not found'}, statusCode: status),
        );
        final res = await service.fetchModels(
          config,
          dioOverride: makeDio(adapter),
        );
        expect(res.errorKind, AIModelDiscoveryErrorKind.listUnsupported);
        expect(res.fromCache, isTrue);
        expect(res.models.length, 2);
      }
    });

    test('timeout and socket error map to networkError and preserve cache',
        () async {
      final config = sampleProvider(
        id: 'ds_net',
        baseUrl: 'https://api.deepseek.com',
      );
      await seedCache(config);

      final timeoutAdapter = _FakeHttpClientAdapter((options) async {
        throw DioException.receiveTimeout(
          timeout: const Duration(seconds: 15),
          requestOptions: options,
        );
      });
      final timeoutRes = await service.fetchModels(
        config,
        dioOverride: makeDio(timeoutAdapter),
      );
      expect(timeoutRes.errorKind, AIModelDiscoveryErrorKind.networkError);
      expect(timeoutRes.fromCache, isTrue);
      expect(timeoutRes.models.length, 2);

      final socketAdapter = _FakeHttpClientAdapter((options) async {
        throw const SocketException('Network unreachable');
      });
      final socketRes = await service.fetchModels(
        config,
        dioOverride: makeDio(socketAdapter),
      );
      expect(socketRes.errorKind, AIModelDiscoveryErrorKind.networkError);
      expect(socketRes.fromCache, isTrue);
      expect(socketRes.models.length, 2);
    });
  });
}
