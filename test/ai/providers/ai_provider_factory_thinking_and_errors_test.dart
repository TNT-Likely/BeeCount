import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:agentcore/agentcore.dart' as core;
import 'package:beecount/agent/model/agent_model_capability_service.dart';
import 'package:beecount/agent/model/native_tool_agent_model.dart' as app_model;
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/services/ai/ai_chat_request_options.dart';
import 'package:dio/dio.dart';
import 'package:flutter_ai_kit_openai/flutter_ai_kit_openai.dart'
    show OpenAIException;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    AiDomesticCompliance.resetForTesting();
    SharedPreferences.setMockInitialValues({
      AiPrivacyConsentStore.prefsKey: kAiPrivacyConsentVersion,
    });
  });

  tearDown(AiDomesticCompliance.resetForTesting);

  group('AIProviderFactory.buildThinkingParams', () {
    AIServiceProviderConfig fromTemplate(
      AIProviderTemplate template, {
      String? textModel,
      List<AIModelEntry> savedModels = const <AIModelEntry>[],
    }) =>
        AIServiceProviderConfig(
          id: template.id,
          name: template.name,
          apiKey: 'sk-test',
          baseUrl: template.baseUrl,
          templateId: template.id,
          protocol: template.protocol,
          textModel: textModel ?? template.defaultTextModel,
          savedModels: savedModels,
          createdAt: DateTime.utc(2026),
        );

    test('DeepSeek maps toggle models and protects fixedOn reasoner', () {
      final config = fromTemplate(AIProviderTemplates.deepseek);

      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-chat',
          mode: AgentThinkingMode.off,
        ),
        {'thinking': {'type': 'disabled'}},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-chat',
          mode: AgentThinkingMode.on,
        ),
        {'thinking': {'type': 'enabled'}},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-chat',
          mode: AgentThinkingMode.followModel,
        ),
        isEmpty,
      );
      // Fixed-on reasoning model must never receive disable/toggle params.
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-reasoner',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-reasoner',
          mode: AgentThinkingMode.on,
        ),
        isEmpty,
      );
    });

    test('Aliyun Bailian maps enable_thinking bool and skips unsupported/fixedOn',
        () {
      final config = fromTemplate(AIProviderTemplates.aliyunBailian);

      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'qwen-plus',
          mode: AgentThinkingMode.off,
        ),
        {'enable_thinking': false},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'qwen-flash',
          mode: AgentThinkingMode.on,
        ),
        {'enable_thinking': true},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'qwen-plus',
          mode: AgentThinkingMode.followModel,
        ),
        isEmpty,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'qwen-turbo',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'qwq-plus',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
    });

    test('SiliconFlow maps Qwen3 bool and skips DeepSeek-R1 fixedOn', () {
      final config = fromTemplate(AIProviderTemplates.siliconflow);

      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'Qwen/Qwen3-8B',
          mode: AgentThinkingMode.off,
        ),
        {'enable_thinking': false},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'Qwen/Qwen3-8B',
          mode: AgentThinkingMode.on,
        ),
        {'enable_thinking': true},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'deepseek-ai/DeepSeek-R1',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
    });

    test('Zhipu maps glm-4.5 toggle and omits params for glm-4-flash', () {
      final config = fromTemplate(AIProviderTemplates.zhipu);

      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'glm-4.5-flash',
          mode: AgentThinkingMode.off,
        ),
        {'thinking': {'type': 'disabled'}},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'glm-4.5-flash',
          mode: AgentThinkingMode.on,
        ),
        {'thinking': {'type': 'enabled'}},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          config,
          modelId: 'glm-4-flash',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
    });

    test('Kimi, Ark (incl. effortLevels), Qianfan, Hunyuan, Spark map cleanly',
        () {
      final kimi = fromTemplate(AIProviderTemplates.kimi);
      expect(
        AIProviderFactory.buildThinkingParams(
          kimi,
          modelId: 'kimi-k2.5',
          mode: AgentThinkingMode.off,
        ),
        {'thinking': {'type': 'disabled'}},
      );

      final ark = fromTemplate(
        AIProviderTemplates.volcengineArk,
        savedModels: const [
          AIModelEntry(
            id: 'ep-effort-model',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.effortLevels,
            supportedEfforts: [AIThinkingEffort.low, AIThinkingEffort.high],
          ),
        ],
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          ark,
          modelId: 'doubao-seed-1-6',
          mode: AgentThinkingMode.on,
        ),
        {'thinking': {'type': 'enabled'}},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          ark,
          modelId: 'ep-effort-model',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.low,
        ),
        {
          'thinking': {'type': 'enabled'},
          'reasoning_effort': 'low',
        },
      );
      // Effort must NOT be sent when mode is off.
      expect(
        AIProviderFactory.buildThinkingParams(
          ark,
          modelId: 'ep-effort-model',
          mode: AgentThinkingMode.off,
          effort: AIThinkingEffort.high,
        ),
        {'thinking': {'type': 'disabled'}},
      );

      // Legacy configs for removed domestic presets (Qianfan / Hunyuan / Spark)
      // still work cleanly via standardChat without errors.
      final qianfan = AIServiceProviderConfig(
        id: 'legacy_qianfan',
        name: '百度千帆',
        apiKey: 'sk-test',
        baseUrl: 'https://qianfan.baidubce.com/v2',
        templateId: 'baidu_qianfan',
        textModel: 'ernie-4.5-turbo-128k',
        createdAt: DateTime.utc(2025),
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          qianfan,
          modelId: 'ernie-x1',
          mode: AgentThinkingMode.on,
        ),
        {'enable_thinking': true},
      );

      final hunyuan = AIServiceProviderConfig(
        id: 'legacy_hunyuan',
        name: '腾讯混元',
        apiKey: 'sk-test',
        baseUrl: 'https://api.hunyuan.cloud.tencent.com/v1',
        templateId: 'tencent_hunyuan',
        textModel: 'hunyuan-turbo',
        createdAt: DateTime.utc(2025),
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          hunyuan,
          modelId: 'hunyuan-t1',
          mode: AgentThinkingMode.off,
        ),
        {'enable_thinking': false},
      );
    });

    test(
        'International presets (OpenAI, Gemini, OpenRouter, xAI, Groq) map reasoning_effort and infer effortLevels',
        () {
      AiDomesticCompliance.setDomesticOnlyOverride(false);

      final openai = fromTemplate(
        AIProviderTemplates.openai,
        savedModels: AIProviderTemplates.openai.suggestedModels,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'o4-mini',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.low,
        ),
        {'reasoning_effort': 'low'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'o4-mini',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.high,
        ),
        {'reasoning_effort': 'high'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'o4-mini',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.max,
        ),
        {'reasoning_effort': 'high'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'o4-mini',
          mode: AgentThinkingMode.off,
        ),
        {'reasoning_effort': 'none'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'o4-mini',
          mode: AgentThinkingMode.followModel,
        ),
        isEmpty,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openai,
          modelId: 'gpt-4o-mini',
          mode: AgentThinkingMode.on,
        ),
        isEmpty,
      );

      final gemini = fromTemplate(
        AIProviderTemplates.gemini,
        savedModels: AIProviderTemplates.gemini.suggestedModels,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          gemini,
          modelId: 'gemini-2.5-flash',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.low,
        ),
        {'reasoning_effort': 'low'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          gemini,
          modelId: 'gemini-2.5-flash',
          mode: AgentThinkingMode.off,
        ),
        {'reasoning_effort': 'none'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          gemini,
          modelId: 'gemini-2.5-pro',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.high,
        ),
        {'reasoning_effort': 'high'},
      );

      final openrouter = fromTemplate(
        AIProviderTemplates.openrouter,
        savedModels: AIProviderTemplates.openrouter.suggestedModels,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openrouter,
          modelId: 'anthropic/claude-sonnet-4',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.low,
        ),
        {'reasoning_effort': 'low'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openrouter,
          modelId: 'anthropic/claude-sonnet-4',
          mode: AgentThinkingMode.off,
        ),
        {'reasoning_effort': 'none'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          openrouter,
          modelId: 'openai/gpt-4o-mini',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );

      final xai = fromTemplate(
        AIProviderTemplates.xai,
        savedModels: AIProviderTemplates.xai.suggestedModels,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          xai,
          modelId: 'grok-3-mini',
          mode: AgentThinkingMode.on,
          effort: AIThinkingEffort.low,
        ),
        {'reasoning_effort': 'low'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          xai,
          modelId: 'grok-3-mini',
          mode: AgentThinkingMode.off,
        ),
        {'reasoning_effort': 'none'},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          xai,
          modelId: 'grok-3',
          mode: AgentThinkingMode.on,
        ),
        isEmpty,
      );

      final groq = fromTemplate(
        AIProviderTemplates.groq,
        savedModels: AIProviderTemplates.groq.suggestedModels,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          groq,
          modelId: 'llama-3.3-70b-versatile',
          mode: AgentThinkingMode.on,
        ),
        isEmpty,
      );

      // Heuristic inference for international reasoning families without savedModels.
      final blankOpenAi = fromTemplate(AIProviderTemplates.openai);
      for (final modelId in const [
        'o1',
        'o1-mini',
        'o3',
        'o3-mini',
        'o4-mini',
        'openai/o4-mini',
        'gpt-5',
        'gpt-5-mini',
        'gemini-2.5-flash',
        'gemini-2.5-pro',
        'claude-3-7-sonnet',
        'claude-sonnet-4-5',
        'claude-opus-4',
        'grok-3-mini',
      ]) {
        final inferred =
            AIProviderTemplates.inferThinkingControl(blankOpenAi, modelId);
        expect(
          inferred.control,
          AIModelThinkingControl.effortLevels,
          reason: 'Expected effortLevels for $modelId',
        );
        expect(
          inferred.efforts,
          orderedEquals([
            AIThinkingEffort.low,
            AIThinkingEffort.high,
            AIThinkingEffort.max,
          ]),
        );
      }

      // Non-reasoning models must not false-match o1/o3/o4-mini/gpt-5.
      for (final modelId in const [
        'gpt-4o-mini',
        'gpt-4.1-mini',
        'grok-3',
        'llama-3.3-70b-versatile',
      ]) {
        final inferred =
            AIProviderTemplates.inferThinkingControl(blankOpenAi, modelId);
        expect(
          inferred.control,
          AIModelThinkingControl.unsupported,
          reason: 'Unexpected thinking inference for $modelId',
        );
      }
    });

    test('Custom provider allows unknown models and respects explicit unsupported',
        () {
      final custom = AIServiceProviderConfig(
        id: 'custom_1',
        name: '自建网关',
        apiKey: 'sk-custom',
        baseUrl: 'https://my-gateway.internal/v1',
        templateId: AIProviderTemplates.customId,
        textModel: 'my-model',
        savedModels: const [
          AIModelEntry(
            id: 'probed-no-think',
            thinkingControl: AIModelThinkingControl.unsupported,
          ),
        ],
        createdAt: DateTime.utc(2026),
      );

      expect(
        AIProviderFactory.buildThinkingParams(
          custom,
          modelId: 'my-model',
          mode: AgentThinkingMode.off,
        ),
        {'enable_thinking': false},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          custom,
          modelId: 'my-model',
          mode: AgentThinkingMode.on,
        ),
        {'enable_thinking': true},
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          custom,
          modelId: 'probed-no-think',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          custom,
          modelId: 'deepseek-reasoner',
          mode: AgentThinkingMode.off,
        ),
        isEmpty,
      );
    });

    test('On-device always omits thinking parameters', () {
      final local = AIServiceProviderConfig.onDevice('qwen3-local');
      for (final mode in AgentThinkingMode.values) {
        expect(
          AIProviderFactory.buildThinkingParams(
            local,
            modelId: 'qwen3-local',
            mode: mode,
          ),
          isEmpty,
        );
      }
    });
  });

  group('AIProviderFactory.rejectedChatParam (thinking params)', () {
    test('recognizes thinking, enable_thinking, and reasoning_effort on 400/422',
        () {
      expect(
        AIProviderFactory.rejectedChatParam(
          {
            'model': 'm',
            'messages': const [],
            'thinking': {'type': 'disabled'},
          },
          400,
          '{"error":"Extra inputs are not permitted: thinking"}',
        ),
        'thinking',
      );
      expect(
        AIProviderFactory.rejectedChatParam(
          {
            'model': 'm',
            'messages': const [],
            'enable_thinking': false,
          },
          422,
          '{"error":"Unsupported parameter: enable_thinking"}',
        ),
        'enable_thinking',
      );
      expect(
        AIProviderFactory.rejectedChatParam(
          {
            'model': 'm',
            'messages': const [],
            'thinking': {'type': 'enabled'},
            'reasoning_effort': 'high',
          },
          400,
          '{"error":"Unknown field reasoning_effort"}',
        ),
        'reasoning_effort',
      );
      expect(
        AIProviderFactory.rejectedChatParam(
          {
            'model': 'm',
            'messages': const [],
            'reasoning_effort': 'low',
          },
          400,
          '{"error":"reasoning effort is not supported for this model"}',
        ),
        'reasoning_effort',
      );
    });

    test('does not strip thinking params on 404 model-not-found errors', () {
      expect(
        AIProviderFactory.rejectedChatParam(
          {
            'model': 'my-thinking-model',
            'messages': const [],
            'thinking': {'type': 'disabled'},
          },
          404,
          '{"error":"model my-thinking-model not found"}',
        ),
        isNull,
      );
    });

    test('chatWithToolsStreamForConfig strips rejected enable_thinking and succeeds',
        () async {
      final seenPayloads = <Map<String, Object?>>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://my-gateway.internal/v1'))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          final payload = Map<String, Object?>.from(options.data as Map);
          seenPayloads.add(payload);
          if (payload.containsKey('enable_thinking')) {
            return ResponseBody.fromString(
              jsonEncode({'error': 'Unsupported parameter: enable_thinking'}),
              400,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          return ResponseBody.fromString(
            'data: ${jsonEncode({
                  'choices': [
                    {
                      'delta': {'content': 'ok'},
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
        });
      addTearDown(() => dio.close(force: true));

      final config = AIServiceProviderConfig(
        id: 'custom_strip',
        name: 'Custom',
        apiKey: 'sk-custom',
        baseUrl: 'https://my-gateway.internal/v1',
        templateId: AIProviderTemplates.customId,
        textModel: 'custom-v1',
        createdAt: DateTime.utc(2026),
      );

      final chunks = await AIProviderFactory.chatWithToolsStreamForConfig(
        config: config,
        messages: const [
          {'role': 'user', 'content': 'hi'}
        ],
        tools: const [],
        thinkingMode: AgentThinkingMode.off,
        dioOverride: dio,
      ).toList();

      expect(chunks, hasLength(1));
      expect(seenPayloads, hasLength(2));
      expect(seenPayloads.first['enable_thinking'], isFalse);
      expect(seenPayloads.last.containsKey('enable_thinking'), isFalse);
    });
  });

  group('AIProviderFactory.userFacingError & classifyErrorCategory', () {
    DioException dioStatus(int statusCode, String rawBody) {
      final requestOptions = RequestOptions(path: '/chat/completions');
      return DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: requestOptions,
          statusCode: statusCode,
          data: {'error': {'message': rawBody}},
        ),
      );
    }

    test('maps every status/exception accurately with zero raw leaks or brands',
        () {
      const poisonedUpstream =
          'RAW_UPSTREAM_LEAK OpenAI ChatGPT gpt-4o whisper-1 OpenRouter Gemini stacktrace';

      final cases = <(Object error, AIErrorCategory expected)>[
        (dioStatus(401, poisonedUpstream), AIErrorCategory.authFailed),
        (dioStatus(403, poisonedUpstream), AIErrorCategory.authFailed),
        (dioStatus(402, poisonedUpstream), AIErrorCategory.quotaExceeded),
        (dioStatus(429, poisonedUpstream), AIErrorCategory.rateLimited),
        (dioStatus(404, poisonedUpstream), AIErrorCategory.modelNotFound),
        (dioStatus(500, poisonedUpstream), AIErrorCategory.serverError),
        (dioStatus(503, poisonedUpstream), AIErrorCategory.serverError),
        (
          DioException(
            requestOptions: RequestOptions(path: '/chat/completions'),
            type: DioExceptionType.receiveTimeout,
            message: poisonedUpstream,
          ),
          AIErrorCategory.networkTimeout,
        ),
        (
          DioException(
            requestOptions: RequestOptions(path: '/chat/completions'),
            type: DioExceptionType.connectionError,
            error: const SocketException(poisonedUpstream),
          ),
          AIErrorCategory.networkError,
        ),
        (
          const SocketException(poisonedUpstream),
          AIErrorCategory.networkError,
        ),
        (
          AIException(
            poisonedUpstream,
            code: AIExceptionCode.providerUnavailable,
          ),
          AIErrorCategory.providerUnavailable,
        ),
        (
          AIException(
            poisonedUpstream,
            code: AIExceptionCode.modelListUnsupported,
          ),
          AIErrorCategory.listUnsupported,
        ),
        (
          AIException(
            poisonedUpstream,
            code: AIExceptionCode.cloudConsentRequired,
          ),
          AIErrorCategory.privacyConsentRequired,
        ),
        (
          AIException(
            poisonedUpstream,
            code: AIExceptionCode.nativeToolsUnsupported,
          ),
          AIErrorCategory.nativeToolsUnsupported,
        ),
        (
          OpenAIException(
            message: poisonedUpstream,
            statusCode: 401,
            code: 'invalid_api_key',
          ),
          AIErrorCategory.authFailed,
        ),
      ];

      for (final (error, expectedCategory) in cases) {
        expect(AIProviderFactory.classifyErrorCategory(error), expectedCategory);
        for (final locale in const ['zh', 'zh_TW', 'en']) {
          final msg = AIProviderFactory.userFacingError(
            error,
            localeCode: locale,
          );
          expect(msg, isNotEmpty);
          expect(msg, isNot(contains('RAW_UPSTREAM_LEAK')));
          expect(msg, isNot(contains('DioException')));
          expect(
            AiDomesticCompliance.containsDisallowedBrand(
              msg,
              domesticOverride: true,
            ),
            isFalse,
            reason: 'Disallowed brand leaked in $locale for $expectedCategory: $msg',
          );
        }
      }

      // Spot-check key Simplified Chinese guidance strings
      expect(
        AIProviderFactory.userFacingError(
          dioStatus(401, poisonedUpstream),
          localeCode: 'zh',
        ),
        'API Key 无效或无权限，请检查密钥配置后重试。',
      );
      expect(
        AIProviderFactory.userFacingError(
          dioStatus(402, poisonedUpstream),
          localeCode: 'zh',
        ),
        '服务商账户余额或额度不足，请检查额度后重试。',
      );
      expect(
        AIProviderFactory.userFacingError(
          dioStatus(429, poisonedUpstream),
          localeCode: 'zh',
        ),
        '请求过于频繁或触发限流，请稍后重试。',
      );
      expect(
        AIProviderFactory.userFacingError(
          dioStatus(404, poisonedUpstream),
          localeCode: 'zh',
        ),
        '模型不存在或接口地址有误，请检查模型 ID 和接口地址。',
      );
      expect(
        AIProviderFactory.userFacingError(
          AIException('raw', code: AIExceptionCode.providerUnavailable),
          localeCode: 'zh',
        ),
        '此服务在当前版本中不可用，请重新选择其他服务商。',
      );
    });

    test('forwards localeCode for all 4 local on-device error codes', () {
      const localCodes = [
        AIExceptionCode.localModelUnavailable,
        AIExceptionCode.localContextTooLong,
        AIExceptionCode.localModelTimedOut,
        AIExceptionCode.localModelFailed,
      ];

      for (final code in localCodes) {
        final err = AIException('raw', code: code);
        final enMsg =
            AIProviderFactory.userFacingError(err, localeCode: 'en');
        final zhMsg =
            AIProviderFactory.userFacingError(err, localeCode: 'zh');
        final twMsg =
            AIProviderFactory.userFacingError(err, localeCode: 'zh_TW');

        expect(enMsg, isNotEmpty);
        expect(zhMsg, isNotEmpty);
        expect(twMsg, isNotEmpty);
        expect(enMsg, isNot(equals(zhMsg)));
        // English output must not contain CJK characters.
        expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(enMsg), isFalse,
            reason: 'Expected English for $code, got: $enMsg');
        // Chinese outputs must contain CJK characters.
        expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(zhMsg), isTrue,
            reason: 'Expected Simplified Chinese for $code, got: $zhMsg');
        expect(RegExp(r'[\u4e00-\u9fff]').hasMatch(twMsg), isTrue,
            reason: 'Expected Traditional Chinese for $code, got: $twMsg');
      }
    });
  });

  group('Domestic compliance gate & protocol decoupling', () {
    final legacyBlockedConfig = AIServiceProviderConfig(
      id: 'legacy_excluded',
      name: 'OpenAI Legacy',
      apiKey: 'sk-legacy',
      baseUrl: 'https://api.openai.com/v1',
      textModel: 'gpt-4o-mini',
      createdAt: DateTime.utc(2025),
    );

    test('isLegacyUnavailable blocks ALL network calls before HTTP I/O in domestic-only mode',
        () async {
      AiDomesticCompliance.setDomesticOnlyOverride(true);
      var networkCalls = 0;
      final dio = Dio(BaseOptions(baseUrl: legacyBlockedConfig.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          networkCalls++;
          throw StateError('Network I/O must never happen for blocked provider');
        });
      addTearDown(() => dio.close(force: true));

      expect(legacyBlockedConfig.isLegacyUnavailable, isTrue);

      await expectLater(
        AIProviderFactory.chat(
          'hi',
          configOverride: legacyBlockedConfig,
          dioOverride: dio,
        ),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.providerUnavailable,
        )),
      );

      await expectLater(
        AIProviderFactory.chatWithToolsStreamForConfig(
          config: legacyBlockedConfig,
          messages: const [],
          tools: const [],
          dioOverride: dio,
        ).toList(),
        throwsA(isA<AIException>().having(
          (e) => e.code,
          'code',
          AIExceptionCode.providerUnavailable,
        )),
      );

      final conn = await AIProviderFactory.testProviderConnection(
        legacyBlockedConfig,
        dioOverride: dio,
      );
      expect(conn.ok, isFalse);
      expect(conn.errorCategory, AIErrorCategory.providerUnavailable);

      final diag = await AIProviderFactory.probeModelDiagnostics(
        legacyBlockedConfig,
        modelId: 'gpt-4o-mini',
        modelEntry: const AIModelEntry(id: 'gpt-4o-mini'),
        dioOverride: dio,
      );
      expect(diag.overallOk, isFalse);
      expect(diag.errorCategory, AIErrorCategory.providerUnavailable);

      final validated = await AIProviderFactory.validateTextCapability(
        legacyBlockedConfig,
        dioOverride: dio,
      );
      expect(validated.$1, isFalse);

      expect(networkCalls, 0);
    });

    test('international providers dispatch normally in global mode and strip unsupported reasoning_effort',
        () async {
      AiDomesticCompliance.setDomesticOnlyOverride(false);
      final seenPayloads = <Map<String, Object?>>[];
      final dio = Dio(BaseOptions(baseUrl: AIProviderTemplates.openai.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          final payload = Map<String, Object?>.from(options.data as Map);
          seenPayloads.add(payload);
          if (payload['reasoning_effort'] == 'none') {
            return ResponseBody.fromString(
              jsonEncode({
                'error': {
                  'message': 'Unsupported value for reasoning_effort: none',
                },
              }),
              400,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'openai-ok'}
                }
              ]
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => dio.close(force: true));

      final openaiConfig = AIServiceProviderConfig(
        id: 'openai_1',
        name: 'OpenAI',
        apiKey: 'sk-openai-test',
        baseUrl: AIProviderTemplates.openai.baseUrl,
        templateId: AIProviderTemplates.openaiId,
        protocol: AIProviderProtocol.standardChat,
        textModel: 'o4-mini',
        savedModels: AIProviderTemplates.openai.suggestedModels,
        createdAt: DateTime.utc(2026),
      );
      expect(openaiConfig.isLegacyUnavailable, isFalse);
      expect(openaiConfig.isValid, isTrue);

      final reply = await AIProviderFactory.chat(
        'hi',
        configOverride: openaiConfig,
        thinkingMode: AgentThinkingMode.off,
        dioOverride: dio,
      );
      expect(reply, 'openai-ok');
      expect(seenPayloads, hasLength(2));
      expect(seenPayloads.first['reasoning_effort'], 'none');
      expect(seenPayloads.last.containsKey('reasoning_effort'), isFalse);
    });

    test('non-Zhipu preset dispatches via standardChat even if isBuiltIn=true',
        () async {
      Map<String, Object?>? capturedPayload;
      final dio = Dio(BaseOptions(baseUrl: AIProviderTemplates.deepseek.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          capturedPayload = Map<String, Object?>.from(options.data as Map);
          return ResponseBody.fromString(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'standard-reply'}
                }
              ]
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => dio.close(force: true));

      final deepseekBuiltIn = AIServiceProviderConfig(
        id: 'deepseek',
        name: 'DeepSeek',
        isBuiltIn: true,
        apiKey: 'sk-ds',
        baseUrl: AIProviderTemplates.deepseek.baseUrl,
        templateId: AIProviderTemplates.deepseekId,
        protocol: AIProviderProtocol.standardChat,
        textModel: 'deepseek-chat',
        createdAt: DateTime.utc(2026),
      );

      final reply = await AIProviderFactory.chat(
        '今天花了35元',
        systemPrompt: '你是记账助手',
        configOverride: deepseekBuiltIn,
        thinkingMode: AgentThinkingMode.off,
        dioOverride: dio,
      );

      expect(reply, 'standard-reply');
      expect(capturedPayload, isNotNull);
      expect(capturedPayload!['model'], 'deepseek-chat');
      expect(capturedPayload!['thinking'], {'type': 'disabled'});
      final messages = capturedPayload!['messages'] as List;
      expect((messages.first as Map)['role'], 'system');
    });
  });

  group('Per-request Dio isolation & generation options', () {
    test('OpenCode 官方网关的独立请求各带自己的会话标识，其他地址不带', () {
      String? session(String url) {
        final client = AIProviderFactory.createDio(AIServiceProviderConfig(
          id: 'custom',
          name: 'OpenCode',
          baseUrl: url,
          createdAt: DateTime.utc(2026),
        ));
        addTearDown(() => client.close(force: true));
        return client.options.headers['x-opencode-session'] as String?;
      }

      for (final path in [
        'zen/go/v1/',
        'zen/v1',
        'inference/go/openai/v1',
        'inference/openai/v1',
      ]) {
        final endpoint = 'https://opencode.ai/$path';
        final first = session(endpoint);
        expect(first, isNotEmpty, reason: path);
        expect(session(endpoint), isNot(first));
      }
      for (final other in [
        'https://api.example.com/zen/go/v1',
        'https://opencode.ai.example.com/zen/go/v1',
        'https://opencode.ai/zenith/v1',
        'http://opencode.ai/zen/go/v1',
        'https://opencode.ai:8443/inference/go/v1',
      ]) {
        expect(session(other), isNull, reason: other);
      }
    });

    test('concurrent requests to different providers keep independent baseUrl and headers',
        () async {
      final configA = AIServiceProviderConfig(
        id: 'prov_a',
        name: 'DeepSeek',
        apiKey: 'key-alpha',
        baseUrl: 'https://api.deepseek.com/',
        templateId: AIProviderTemplates.deepseekId,
        textModel: 'deepseek-chat',
        createdAt: DateTime.utc(2026),
      );
      final configB = AIServiceProviderConfig(
        id: 'prov_b',
        name: 'Bailian',
        apiKey: 'key-beta',
        baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1/',
        templateId: AIProviderTemplates.aliyunBailianId,
        textModel: 'qwen-plus',
        createdAt: DateTime.utc(2026),
      );

      final dioA = AIProviderFactory.createDio(
        configA,
        receiveTimeout: const Duration(seconds: 30),
      );
      final dioB = AIProviderFactory.createDio(
        configB,
        receiveTimeout: const Duration(seconds: 120),
      );
      addTearDown(() {
        dioA.close(force: true);
        dioB.close(force: true);
      });

      expect(identical(dioA, dioB), isFalse);
      expect(dioA.options.baseUrl, 'https://api.deepseek.com');
      expect(dioB.options.baseUrl,
          'https://dashscope.aliyuncs.com/compatible-mode/v1');
      expect(dioA.options.headers['Authorization'], 'Bearer key-alpha');
      expect(dioB.options.headers['Authorization'], 'Bearer key-beta');
      expect(dioA.options.receiveTimeout, const Duration(seconds: 30));
      expect(dioB.options.receiveTimeout, const Duration(seconds: 120));

      final capturedHeaders = <String, String>{};
      final gateA = Completer<void>();
      final gateB = Completer<void>();

      dioA.httpClientAdapter = _CallbackAdapter((options) async {
        gateA.complete();
        await gateB.future;
        capturedHeaders['A'] =
            '${options.baseUrl}|${options.headers['Authorization']}';
        return ResponseBody.fromString(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'from-A'}
              }
            ]
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      });

      dioB.httpClientAdapter = _CallbackAdapter((options) async {
        gateB.complete();
        await gateA.future;
        capturedHeaders['B'] =
            '${options.baseUrl}|${options.headers['Authorization']}';
        return ResponseBody.fromString(
          jsonEncode({
            'choices': [
              {
                'message': {'content': 'from-B'}
              }
            ]
          }),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json']
          },
        );
      });

      final results = await Future.wait([
        AIProviderFactory.chat('hi A', configOverride: configA, dioOverride: dioA),
        AIProviderFactory.chat('hi B', configOverride: configB, dioOverride: dioB),
      ]);

      expect(results, ['from-A', 'from-B']);
      expect(capturedHeaders['A'], 'https://api.deepseek.com|Bearer key-alpha');
      expect(
        capturedHeaders['B'],
        'https://dashscope.aliyuncs.com/compatible-mode/v1|Bearer key-beta',
      );
    });

    test('generationOptions honors streamEnabled=false, maxOutputTokens only on final reply, and timeout',
        () async {
      final requests = <RequestOptions>[];
      final dio = Dio(BaseOptions(baseUrl: 'https://api.deepseek.com'))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          requests.add(options);
          return ResponseBody.fromString(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'final-text'},
                  'finish_reason': 'stop',
                }
              ]
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => dio.close(force: true));

      final config = AIServiceProviderConfig(
        id: 'ds',
        name: 'DeepSeek',
        apiKey: 'sk-ds',
        baseUrl: 'https://api.deepseek.com',
        templateId: AIProviderTemplates.deepseekId,
        textModel: 'deepseek-chat',
        createdAt: DateTime.utc(2026),
      );
      const genOptions = AgentGenerationOptions(
        streamEnabled: false,
        maxOutputTokens: 1024,
        responseTimeoutSeconds: 120,
      );

      // With tools: max_tokens must NOT be sent so tool calls are never truncated.
      await AIProviderFactory.chatWithToolsStreamForConfig(
        config: config,
        messages: const [
          {'role': 'user', 'content': '查账'}
        ],
        tools: const [
          {
            'type': 'function',
            'function': {
              'name': 'query_transactions',
              'parameters': {'type': 'object'},
            },
          }
        ],
        generationOptions: genOptions,
        dioOverride: dio,
      ).toList();

      // Without tools (final reply): max_tokens MUST be sent.
      await AIProviderFactory.chatWithToolsStreamForConfig(
        config: config,
        messages: const [
          {'role': 'user', 'content': '总结'}
        ],
        tools: const [],
        generationOptions: genOptions,
        dioOverride: dio,
      ).toList();

      expect(requests, hasLength(2));
      final withToolsBody = requests[0].data as Map;
      final finalBody = requests[1].data as Map;
      expect(withToolsBody['stream'], isFalse);
      expect(withToolsBody.containsKey('max_tokens'), isFalse);
      expect(requests[0].receiveTimeout, const Duration(seconds: 120));

      expect(finalBody['stream'], isFalse);
      expect(finalBody['max_tokens'], 1024);
      expect(requests[1].receiveTimeout, const Duration(seconds: 120));
    });
  });

  group('Connection reachability & single-model diagnostics', () {
    final config = AIServiceProviderConfig(
      id: 'bailian',
      name: '阿里云百炼',
      apiKey: 'sk-bailian',
      baseUrl: AIProviderTemplates.aliyunBailian.baseUrl,
      templateId: AIProviderTemplates.aliyunBailianId,
      textModel: 'qwen-plus',
      createdAt: DateTime.utc(2026),
    );

    test('testProviderConnection succeeds on 200 /models and classifies 401',
        () async {
      final okDio = Dio(BaseOptions(baseUrl: config.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          expect(options.path, '/models');
          return ResponseBody.fromString(
            jsonEncode({'data': <Object>[]}),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => okDio.close(force: true));

      final okRes = await AIProviderFactory.testProviderConnection(
        config,
        dioOverride: okDio,
      );
      expect(okRes.ok, isTrue);
      expect(okRes.errorCategory, isNull);

      final failDio = Dio(BaseOptions(baseUrl: config.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({'error': {'message': 'Secret internal 401 reason'}}),
            401,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => failDio.close(force: true));

      final failRes = await AIProviderFactory.testProviderConnection(
        config,
        dioOverride: failDio,
        localeCode: 'zh',
      );
      expect(failRes.ok, isFalse);
      expect(failRes.errorCategory, AIErrorCategory.authFailed);
      expect(failRes.message, isNot(contains('Secret internal 401 reason')));
    });

    test('probeModelDiagnostics checks stream/tools/latency and downgrades rejected thinking',
        () async {
      final dio = Dio(BaseOptions(baseUrl: config.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          final payload = Map<String, Object?>.from(options.data as Map);
          // 1. Streaming synthetic probe
          if (payload['stream'] == true) {
            return ResponseBody.fromString(
              'data: ${jsonEncode({
                    'choices': [
                      {
                        'delta': {'content': 'hello'},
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
          // 2. Native tools synthetic probe
          if (payload.containsKey('tools')) {
            return ResponseBody.fromString(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': null,
                      'tool_calls': [
                        {
                          'id': 'probe-1',
                          'type': 'function',
                          'function': {
                            'name': 'beecount_agent_capability_probe',
                            'arguments': '{"value":"ok"}',
                          },
                        }
                      ],
                    },
                    'finish_reason': 'tool_calls',
                  }
                ]
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          // 3. Thinking param probe -> reject enable_thinking
          if (payload.containsKey('enable_thinking')) {
            return ResponseBody.fromString(
              jsonEncode({'error': 'Unsupported parameter: enable_thinking'}),
              400,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'ok'}
                }
              ]
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => dio.close(force: true));

      final result = await AIProviderFactory.probeModelDiagnostics(
        config,
        modelId: 'qwen-plus',
        modelEntry: const AIModelEntry(
          id: 'qwen-plus',
          capabilities: {
            AIModelCapability.text,
            AIModelCapability.chatTools,
            AIModelCapability.thinking,
          },
          thinkingControl: AIModelThinkingControl.toggle,
        ),
        dioOverride: dio,
      );

      expect(result.overallOk, isTrue);
      expect(result.textOk, isTrue);
      expect(result.streamOk, isTrue);
      expect(result.toolsOk, isTrue);
      expect(result.firstTokenLatencyMs, isNotNull);
      expect(result.firstTokenLatencyMs, greaterThanOrEqualTo(0));
      // Downgraded from toggle to unsupported when enable_thinking was rejected.
      expect(result.thinkingControl, AIModelThinkingControl.unsupported);
    });

    test(
        'inferThinkingControl and probeModelDiagnostics honor manually marked thinking on ep-... endpoints',
        () async {
      final arkConfig = AIServiceProviderConfig(
        id: 'ark_1',
        name: '火山方舟',
        apiKey: 'sk-ark',
        baseUrl: AIProviderTemplates.volcengineArk.baseUrl,
        templateId: AIProviderTemplates.volcengineArkId,
        textModel: 'ep-2026-think',
        savedModels: const [
          AIModelEntry(
            id: 'ep-2026-think',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.unknown,
          ),
          AIModelEntry(
            id: 'ep-custom-reasoner',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.unknown,
          ),
        ],
        createdAt: DateTime.utc(2026),
      );

      // inferThinkingControl falls back to toggle for unknown+thinking, and fixedOn for reasoner names.
      expect(
        AIProviderTemplates.inferThinkingControl(arkConfig, 'ep-2026-think')
            .control,
        AIModelThinkingControl.toggle,
      );
      expect(
        AIProviderTemplates.inferThinkingControl(
                arkConfig, 'ep-custom-reasoner')
            .control,
        AIModelThinkingControl.fixedOn,
      );
      expect(
        AIProviderFactory.buildThinkingParams(
          arkConfig,
          modelId: 'ep-2026-think',
          mode: AgentThinkingMode.on,
        ),
        {'thinking': {'type': 'enabled'}},
      );

      var sawThinkingProbe = false;
      final dio = Dio(BaseOptions(baseUrl: arkConfig.baseUrl))
        ..httpClientAdapter = _CallbackAdapter((options) async {
          final payload = Map<String, Object?>.from(options.data as Map);
          if (payload['stream'] == true) {
            return ResponseBody.fromString(
              'data: ${jsonEncode({
                    'choices': [
                      {
                        'delta': {'content': 'hello'},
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
          if (payload.containsKey('tools')) {
            return ResponseBody.fromString(
              jsonEncode({
                'choices': [
                  {
                    'message': {
                      'content': null,
                      'tool_calls': [
                        {
                          'id': 'probe-1',
                          'type': 'function',
                          'function': {
                            'name': 'beecount_agent_capability_probe',
                            'arguments': '{"value":"ok"}',
                          },
                        }
                      ],
                    },
                    'finish_reason': 'tool_calls',
                  }
                ]
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          if (payload.containsKey('thinking')) {
            sawThinkingProbe = true;
            return ResponseBody.fromString(
              jsonEncode({
                'choices': [
                  {
                    'message': {'content': 'ok'}
                  }
                ]
              }),
              200,
              headers: {
                Headers.contentTypeHeader: ['application/json']
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'ok'}
                }
              ]
            }),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json']
            },
          );
        });
      addTearDown(() => dio.close(force: true));

      final diag = await AIProviderFactory.probeModelDiagnostics(
        arkConfig,
        modelId: 'ep-2026-think',
        modelEntry: arkConfig.savedModels.first,
        dioOverride: dio,
      );

      expect(sawThinkingProbe, isTrue);
      expect(diag.overallOk, isTrue);
      expect(diag.thinkingControl, AIModelThinkingControl.toggle);
    });
  });

  group('AgentCore transport reasoning_content & authorization timeout', () {
    test('echoes reasoning_content on assistant tool-call turns without emitting text deltas',
        () async {
      final recordedMessages = <List<Map<String, dynamic>>>[];
      final events = <core.AgentNativeStreamEvent>[];
      var turn = 0;

      final transport = core.OpenAiCompatibleNativeToolTransport(
        systemPrompt: 'sys',
        toolDefinitions: const [
          core.AgentNativeToolDefinition(
            name: 'query_transactions',
            description: 'Query bills',
            parameters: {'type': 'object'},
          ),
        ],
        toolStream: ({required messages, required tools, logTag}) {
          recordedMessages.add(
            messages.map((m) => Map<String, dynamic>.from(m)).toList(),
          );
          turn++;
          if (turn == 1) {
            return Stream<Map<String, dynamic>>.fromIterable([
              {
                'choices': [
                  {
                    'delta': {'reasoning_content': 'step 1: '},
                  }
                ]
              },
              {
                'choices': [
                  {
                    'delta': {'reasoning_content': 'check bills'},
                  }
                ]
              },
              {
                'choices': [
                  {
                    'delta': {
                      'tool_calls': [
                        {
                          'index': 0,
                          'id': 'call_1',
                          'function': {
                            'name': 'query_transactions',
                            'arguments': '{}',
                          },
                        }
                      ]
                    },
                    'finish_reason': 'tool_calls',
                  }
                ]
              },
            ]);
          }
          return Stream<Map<String, dynamic>>.fromIterable([
            {
              'choices': [
                {
                  'delta': {'reasoning_content': 'final internal thought'},
                }
              ]
            },
            {
              'choices': [
                {
                  'delta': {'content': '本月共支出 100 元。'},
                  'finish_reason': 'stop',
                }
              ]
            },
          ]);
        },
      );

      final first = await transport.complete(
        core.AgentNativeToolRequest(
          runId: 'run-think',
          userPrompt: '本月花了多少',
          toolResults: const [],
        ),
        onEvent: events.add,
      );
      expect(first, isA<core.AgentNativeToolCallsResponse>());
      expect(events.whereType<core.AgentNativeTextDelta>(), isEmpty);
      expect(
        events.whereType<core.AgentNativeModelActivity>().map((e) => e.phase),
        [
          core.AgentNativeModelPhase.awaitingResponse,
          core.AgentNativeModelPhase.thinking,
        ],
      );

      events.clear();
      final second = await transport.complete(
        core.AgentNativeToolRequest(
          runId: 'run-think',
          userPrompt: '本月花了多少',
          toolResults: const [
            core.AgentNativeToolResult(
                toolCallId: 'call_1', content: '{"total":100}'),
          ],
        ),
        onEvent: events.add,
      );

      // Turn 2 must receive the assistant tool-call message with reasoning_content echoed!
      expect(recordedMessages, hasLength(2));
      final assistantTurn = recordedMessages[1].firstWhere(
        (m) => m['role'] == 'assistant',
      );
      expect(assistantTurn['reasoning_content'], 'step 1: check bills');
      expect(assistantTurn['tool_calls'], isNotEmpty);

      // Final reply must NOT contain internal reasoning text.
      expect((second as core.AgentNativeFinalTextResponse).text, '本月共支出 100 元。');
      expect(
        events.whereType<core.AgentNativeTextDelta>().map((e) => e.text).join(),
        '本月共支出 100 元。',
      );
    });

    test('AgentToolAuthorizationBroker defaults to 10 minutes and honors custom timeout',
        () async {
      final defaultBroker = core.AgentToolAuthorizationBroker(onRequest: (_) {});
      expect(defaultBroker.timeout, const Duration(minutes: 10));

      final shortBroker = core.AgentToolAuthorizationBroker(
        onRequest: (_) {},
        timeout: const Duration(milliseconds: 30),
      );
      final choice = await shortBroker.request(
        runId: 'run-timeout',
        ledgerId: 1,
        toolName: 'record_transaction_from_text',
        arguments: const {'sourceText': '午饭 35'},
      );
      expect(choice, core.AgentToolAuthorizationChoice.deny);
    });

    testWidgets(
        'NativeToolAgentModel honors responseTimeoutSeconds from active chat request options',
        (tester) async {
      final controller = StreamController<Map<String, dynamic>>(sync: true);
      addTearDown(() => controller.close());

      final model = app_model.NativeToolAgentModel(
        transport: app_model.OpenAiCompatibleNativeToolTransport(
          toolStream: ({required messages, required tools, logTag}) =>
              controller.stream,
        ),
      );

      const options = AiChatRequestOptions(
        generationOptions: AgentGenerationOptions(responseTimeoutSeconds: 30),
      );

      await AIProviderManager.withChatRequest(options, () async {
        final timedOut = expectLater(
          model.nextTurn(
            core.AgentRequest(
              text: '查账',
              scope: const core.AgentScope(id: 'run-custom-timeout'),
            ),
          ),
          throwsA(isA<core.AgentNativeToolTimeoutException>()),
        );
        // Should still be alive at 29s, then time out at 30s (instead of default 45s).
        await tester.pump(const Duration(seconds: 29));
        expect(controller.hasListener, isTrue);
        await tester.pump(const Duration(seconds: 1));
        await timedOut;
        expect(controller.hasListener, isFalse);
        // Flush LoggerService's 2s debounce timer before widget test teardown.
        await tester.pump(const Duration(seconds: 3));
      });
    });
  });

  group('AgentModelCapabilityService protocol fingerprint & invalidation', () {
    test('includes protocol in fingerprint and supports invalidate helpers',
        () async {
      final configStd = AIServiceProviderConfig(
        id: 'prov',
        name: 'Prov',
        apiKey: 'key-1',
        baseUrl: 'https://api.example.com/v1',
        protocol: AIProviderProtocol.standardChat,
        textModel: 'model-x',
        createdAt: DateTime.utc(2026),
      );
      final configZhipu = configStd.copyWith(protocol: AIProviderProtocol.zhipu);

      expect(
        AgentModelCapabilityService.fingerprint(configStd),
        isNot(AgentModelCapabilityService.fingerprint(configZhipu)),
      );

      var probes = 0;
      final store = SharedPreferencesAgentModelCapabilityStore(
        getPreferences: SharedPreferences.getInstance,
      );
      final service = AgentModelCapabilityService(
        store: store,
        loadConfig: () async => configStd,
        probe: (_) async {
          probes++;
          return core.AgentModelCapabilities(
            text: core.AgentCapabilitySupport.supported,
            nativeToolCalls: core.AgentCapabilitySupport.supported,
          );
        },
      );

      await service.resolve();
      await service.resolve();
      expect(probes, 1);

      await service.invalidate(configStd);
      await service.resolve();
      expect(probes, 2);

      await service.invalidateAllForProvider('https://api.example.com/v1/');
      await service.resolve();
      expect(probes, 3);
    });
  });
}

final class _CallbackAdapter implements HttpClientAdapter {
  _CallbackAdapter(this._handler);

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
