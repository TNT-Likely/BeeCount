import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;
import 'package:agentcore/agentcore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_ai_kit/flutter_ai_kit.dart';
import 'package:flutter_ai_kit_openai/flutter_ai_kit_openai.dart'
    show OpenAIException;
import 'package:flutter_ai_kit_zhipu/flutter_ai_kit_zhipu.dart';

import '../../agent/runtime/agent_execution_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../services/ai/ai_chat_request_options.dart';
import '../../services/system/logger_service.dart';
import '../../utils/app_localizations_resolver.dart';
import '../local/on_device_model.dart';
import '../local/on_device_text.dart';
import '../local/on_device_vision.dart';
import '../privacy/ai_privacy_consent.dart';
import 'ai_domestic_compliance.dart';
import 'ai_provider_config.dart';
import 'ai_provider_manager.dart';
import 'ai_provider_templates.dart';

/// User-facing error category for AI network, auth, quota, and capability failures.
///
/// Maps raw provider errors to safe localized categories so upstream server
/// bodies and excluded brand names are never exposed in UI copy.
enum AIErrorCategory {
  authFailed,
  quotaExceeded,
  rateLimited,
  networkTimeout,
  networkError,
  modelNotFound,
  serverError,
  listUnsupported,
  providerUnavailable,
  privacyConsentRequired,
  nativeToolsUnsupported,
  unknown,
}

/// Result of a single-model synthetic diagnostic probe (no ledger data).
class AIModelDiagnosticResult {
  const AIModelDiagnosticResult({
    this.textOk,
    this.streamOk,
    this.toolsOk,
    this.thinkingControl = AIModelThinkingControl.unknown,
    this.supportedEfforts = const <AIThinkingEffort>[],
    this.visionOk,
    this.speechOk,
    this.firstTokenLatencyMs,
    this.errorCategory,
    this.errorMessage,
  });

  final bool? textOk;
  final bool? streamOk;
  final bool? toolsOk;
  final AIModelThinkingControl thinkingControl;
  final List<AIThinkingEffort> supportedEfforts;
  final bool? visionOk;
  final bool? speechOk;
  final int? firstTokenLatencyMs;
  final AIErrorCategory? errorCategory;
  final String? errorMessage;

  bool get hasError => errorCategory != null;

  bool get overallOk =>
      !hasError && (textOk == true || visionOk == true || speechOk == true);
}

/// AI Provider 工厂类
///
/// 统一管理 AI 基础能力，屏蔽底层服务商差异。
/// 支持多服务商配置、按请求隔离的 HTTP 客户端、思考参数协议映射及本地化错误分类。
class AIProviderFactory {
  AIProviderFactory._();

  static const Duration _defaultConnectTimeout = Duration(seconds: 30);
  static const Duration _defaultReceiveTimeout = Duration(seconds: 60);
  static const Duration _defaultSendTimeout = Duration(seconds: 60);
  static const Duration _connectionTestTimeout = Duration(seconds: 15);

  /// Creates an isolated per-request [Dio] client for [config].
  ///
  /// Never reuses or mutates a shared static client so concurrent requests to
  /// different providers cannot clobber each other's base URL or auth headers.
  @visibleForTesting
  static Dio createDio(
    AIServiceProviderConfig config, {
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
  }) {
    final effectiveReceive = receiveTimeout ?? _defaultReceiveTimeout;
    final effectiveConnect = connectTimeout ??
        (effectiveReceive < _defaultConnectTimeout
            ? effectiveReceive
            : _defaultConnectTimeout);
    final effectiveSend = sendTimeout ?? _defaultSendTimeout;
    final baseUrl = _effectiveBaseUrl(config);
    final apiKey = config.apiKey.trim();
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: effectiveConnect,
        receiveTimeout: effectiveReceive,
        sendTimeout: effectiveSend,
        headers: {
          if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  static String _effectiveBaseUrl(AIServiceProviderConfig config) {
    var raw = config.baseUrl.trim();
    if (raw.isEmpty && config.protocol == AIProviderProtocol.zhipu) {
      raw = AIProviderTemplates.zhipu.baseUrl;
    }
    while (raw.endsWith('/')) {
      raw = raw.substring(0, raw.length - 1);
    }
    return raw;
  }

  static Duration? _receiveTimeoutFor(AgentGenerationOptions? options) {
    final seconds = options?.responseTimeoutSeconds;
    if (seconds == null || seconds <= 0) return null;
    return Duration(seconds: seconds);
  }

  // ============================================================
  // 思考参数协议映射
  // ============================================================

  /// Builds wire-level thinking control parameters for [config] and [modelId].
  ///
  /// - On-device models and [AgentThinkingMode.followModel] emit no parameters.
  /// - Fixed-on reasoning models never emit disable/toggle parameters.
  /// - Known non-custom presets omit thinking parameters for unsupported models.
  /// - Custom/unknown models emit parameters according to the provider wire style
  ///   and rely on [rejectedChatParam] to safely strip rejected optional fields.
  static Map<String, dynamic> buildThinkingParams(
    AIServiceProviderConfig config, {
    required String modelId,
    required AgentThinkingMode mode,
    AIThinkingEffort effort = AIThinkingEffort.high,
  }) {
    if (config.isOnDevice || mode == AgentThinkingMode.followModel) {
      return const <String, dynamic>{};
    }

    final inferred = AIProviderTemplates.inferThinkingControl(config, modelId);
    final control = inferred.control;
    if (control == AIModelThinkingControl.fixedOn) {
      return const <String, dynamic>{};
    }

    final resolvedTemplate = AIProviderTemplates.resolveForConfig(config);
    final isKnownPreset = resolvedTemplate != null && !resolvedTemplate.isCustom;
    final savedEntry = config.findSavedModel(modelId);
    final explicitlyUnsupported =
        savedEntry?.thinkingControl == AIModelThinkingControl.unsupported;

    if (control == AIModelThinkingControl.unsupported) {
      if (isKnownPreset || explicitlyUnsupported) {
        return const <String, dynamic>{};
      }
    }

    final wireStyle = AIProviderTemplates.thinkingWireStyleFor(config);
    switch (wireStyle) {
      case AIThinkingWireStyle.none:
        return const <String, dynamic>{};
      case AIThinkingWireStyle.thinkingObject:
        final params = <String, dynamic>{
          'thinking': {
            'type': mode == AgentThinkingMode.on ? 'enabled' : 'disabled',
          },
        };
        if (mode == AgentThinkingMode.on &&
            control == AIModelThinkingControl.effortLevels) {
          params['reasoning_effort'] = effort.wireValue;
        }
        return params;
      case AIThinkingWireStyle.enableThinkingBool:
        return <String, dynamic>{
          'enable_thinking': mode == AgentThinkingMode.on,
        };
      case AIThinkingWireStyle.reasoningEffort:
        if (mode == AgentThinkingMode.on) {
          return <String, dynamic>{
            'reasoning_effort': effort.wireValue,
          };
        }
        return const <String, dynamic>{
          'reasoning_effort': 'none',
        };
    }
  }

  // ============================================================
  // 基础能力接口
  // ============================================================

  /// 文本对话
  ///
  /// [prompt] 用户输入
  /// [systemPrompt] 系统提示（可选）
  /// [temperature] 温度（可选，默认0.7）
  /// 返回 AI 响应文本
  static Future<String> chat(
    String prompt, {
    String? systemPrompt,
    String? onDevicePrompt,
    int? onDeviceMaxTokens,
    Duration? onDeviceTimeout,
    double temperature = 0.7,
    String? logTag,
    AICapabilityType scene = AICapabilityType.text,
    AIServiceProviderConfig? configOverride,
    AiChatRequestOptions? requestOptions,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    AgentGenerationOptions? generationOptions,
    Dio? dioOverride,
  }) async {
    final tag = logTag ?? 'AIFactory';
    final zoneChatOptions = AIProviderManager.currentChatRequestOptions;
    final effectiveOptions = requestOptions ??
        (scene == AICapabilityType.chat ? zoneChatOptions : null);
    final inheritedChatSelection = configOverride == null &&
        requestOptions == null &&
        scene == AICapabilityType.text &&
        zoneChatOptions?.selection != null;

    // 解析本次请求的实际服务商与模型
    final config = configOverride ??
        effectiveOptions?.selection?.pinnedConfig ??
        await AIProviderManager.getProviderForCapability(scene);

    if (config?.isOnDevice == true) {
      try {
        return await OnDeviceText.forModel(config!.textModel).chat(
          onDevicePrompt ?? prompt,
          systemPrompt,
          maxTokens: onDeviceMaxTokens ?? 768,
          timeout: onDeviceTimeout ?? const Duration(seconds: 40),
        );
      } on LocalInferenceError catch (error) {
        throw _localException(error, capability: scene);
      }
    }
    if (config == null) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredText);
    }
    if (config.isLegacyUnavailable) {
      throw _unavailableProviderException();
    }
    if (!config.isValid) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredText);
    }
    if (!config.supportsText) {
      throw AIException(resolveAppLocalizations(null)
          .aiProviderMissingTextModelFor(config.name));
    }

    final consentScene = requestOptions?.selection?.scene ??
        (inheritedChatSelection ? zoneChatOptions!.selection!.scene : scene);
    final isOneOff = requestOptions?.isOneOff ??
        effectiveOptions?.isOneOff ??
        (inheritedChatSelection ? zoneChatOptions!.isOneOff : false);
    await _requireCloudConsent(
      scene: consentScene,
      config: config,
      isOneOff: isOneOff,
    );

    final effectiveThinkingMode = thinkingMode ??
        effectiveOptions?.thinkingMode ??
        AgentThinkingMode.followModel;
    final effectiveThinkingEffort = thinkingEffort ??
        effectiveOptions?.thinkingEffort ??
        AIThinkingEffort.high;
    final effectiveGenOptions =
        generationOptions ?? effectiveOptions?.generationOptions;
    final modelId = config.modelIdForScene(scene);

    logger.debug(tag, '发起文本对话 (${config.name}, 模型: $modelId)');

    return _chatStandard(
      config,
      prompt,
      systemPrompt,
      temperature,
      modelId: modelId,
      thinkingMode: effectiveThinkingMode,
      thinkingEffort: effectiveThinkingEffort,
      // Only cap max_tokens for chat replies; structured bookkeeping extraction
      // (AICapabilityType.text) must never be truncated.
      maxOutputTokens: scene == AICapabilityType.chat
          ? effectiveGenOptions?.maxOutputTokens
          : null,
      receiveTimeout: _receiveTimeoutFor(effectiveGenOptions),
      dioOverride: dioOverride,
    );
  }

  /// Real Server-Sent Events from an OpenAI-compatible tool-call endpoint.
  /// Each yielded map is one parsed `data:` payload; callers aggregate content
  /// and fragmented tool-call arguments while presenting updates immediately.
  static Stream<Map<String, dynamic>> chatWithToolsStream({
    required List<Map<String, dynamic>> messages,
    required List<Map<String, dynamic>> tools,
    String? logTag,
    String? onDeviceSystemPrompt,
    AICapabilityType scene = AICapabilityType.chat,
    AIServiceProviderConfig? configOverride,
    AiChatRequestOptions? requestOptions,
    AgentThinkingMode? thinkingMode,
    AIThinkingEffort? thinkingEffort,
    AgentGenerationOptions? generationOptions,
    Dio? dioOverride,
  }) async* {
    final effectiveOptions =
        requestOptions ?? AIProviderManager.currentChatRequestOptions;
    final config = configOverride ??
        effectiveOptions?.selection?.pinnedConfig ??
        await AIProviderManager.getProviderForCapability(scene);

    if (config == null) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredTextUsable);
    }
    if (config.isLegacyUnavailable) {
      throw _unavailableProviderException();
    }
    if ((!config.isValid && !config.isOnDevice) || !config.supportsText) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredTextUsable);
    }
    if (!config.isOnDevice) {
      await _requireCloudConsent(
        scene: effectiveOptions?.selection?.scene ?? scene,
        config: config,
        isOneOff: effectiveOptions?.isOneOff ?? false,
      );
    }

    final effectiveThinkingMode = thinkingMode ??
        effectiveOptions?.thinkingMode ??
        AgentThinkingMode.followModel;
    final effectiveThinkingEffort = thinkingEffort ??
        effectiveOptions?.thinkingEffort ??
        AIThinkingEffort.high;
    final effectiveGenOptions =
        generationOptions ?? effectiveOptions?.generationOptions;

    logger.debug(
      logTag ?? 'AgentNativeTools',
      '发起原生工具流式对话 (${config.name}, 模型: ${config.modelIdForScene(scene)})',
    );
    yield* chatWithToolsStreamForConfig(
      config: config,
      messages: config.isOnDevice && onDeviceSystemPrompt != null
          ? [
              for (final message in messages)
                message['role'] == 'system'
                    ? {...message, 'content': onDeviceSystemPrompt}
                    : message,
            ]
          : messages,
      tools: tools,
      logTag: logTag,
      dioOverride: dioOverride,
      thinkingMode: effectiveThinkingMode,
      thinkingEffort: effectiveThinkingEffort,
      generationOptions: effectiveGenOptions,
    );
  }

  @visibleForTesting
  static Stream<Map<String, dynamic>> chatWithToolsStreamForConfig({
    required AIServiceProviderConfig config,
    required List<Map<String, dynamic>> messages,
    required List<Map<String, dynamic>> tools,
    String? logTag,
    Dio? client,
    Dio? dioOverride,
    AgentThinkingMode thinkingMode = AgentThinkingMode.followModel,
    AIThinkingEffort thinkingEffort = AIThinkingEffort.high,
    AgentGenerationOptions? generationOptions,
  }) {
    if (config.isLegacyUnavailable) {
      return Stream<Map<String, dynamic>>.error(
          _unavailableProviderException());
    }
    if (config.isOnDevice) {
      return _localToolStream(config.textModel, messages, tools);
    }

    final injectedClient = dioOverride ?? client;
    final receiveTimeout = _receiveTimeoutFor(generationOptions);
    final streamEnabled = generationOptions?.streamEnabled ?? true;
    final cancelToken = CancelToken();
    final output = StreamController<Map<String, dynamic>>(sync: true);
    StreamSubscription<Map<String, dynamic>>? subscription;
    output.onListen = () {
      final ownsDio = injectedClient == null;
      final dio = injectedClient ??
          createDio(
            config,
            receiveTimeout: receiveTimeout,
          );
      final payload = _toolCompletionPayload(
        config: config,
        messages: messages,
        tools: tools,
        stream: streamEnabled,
        thinkingMode: thinkingMode,
        thinkingEffort: thinkingEffort,
        generationOptions: generationOptions,
      );
      subscription = _readToolCompletion(
        dio,
        payload,
        cancelToken,
        logTag,
        ownsDio: ownsDio,
        receiveTimeout: receiveTimeout,
      ).listen(output.add, onError: output.addError, onDone: output.close);
    };
    output.onPause = () => subscription?.pause();
    output.onResume = () => subscription?.resume();
    // Dio can keep its underlying HTTP body paused after the parsed SSE
    // stream ends. Abort only this request, including while waiting for data.
    output.onCancel = () {
      cancelToken.cancel();
      return subscription?.cancel();
    };
    return output.stream;
  }

  static Stream<Map<String, dynamic>> _localToolStream(
    String modelId,
    List<Map<String, dynamic>> messages,
    List<Map<String, dynamic>> tools,
  ) {
    final model = OnDeviceModel.find(modelId);
    if (model == null) {
      return Stream.error(_localException(LocalInferenceError.modelUnavailable,
          capability: AICapabilityType.chat));
    }
    return OnDeviceText(model.generate)
        .stream(messages: messages, tools: tools)
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stack, sink) => sink.addError(
              error is LocalInferenceError
                  ? _localException(error, capability: AICapabilityType.chat)
                  : error,
              stack,
            ),
          ),
        );
  }

  static Future<void> _requireCloudConsent({
    AICapabilityType? scene,
    AIServiceProviderConfig? config,
    bool isOneOff = false,
  }) async {
    final consented = (scene != null && config != null && !isOneOff)
        ? await AiPrivacyConsentStore.hasEffectiveSceneConsent(
            scene: scene,
            provider: config,
          )
        : await AiPrivacyConsentStore.isConsented();
    if (!consented) {
      throw AIException(
        resolveAppLocalizations(null).aiCloudConsentRequired,
        code: AIExceptionCode.cloudConsentRequired,
      );
    }
  }

  static AIException _unavailableProviderException({String? localeCode}) =>
      AIException(
        localizedErrorMessage(
          AIErrorCategory.providerUnavailable,
          localeCode: localeCode,
        ),
        code: AIExceptionCode.providerUnavailable,
      );

  static AIException _localException(
    LocalInferenceError error, {
    AICapabilityType capability = AICapabilityType.text,
  }) =>
      AIException(
        localInferenceMessage(
          resolveAppLocalizations(null),
          error,
          capability: capability,
        ),
        code: switch (error) {
          LocalInferenceError.modelUnavailable =>
            AIExceptionCode.localModelUnavailable,
          LocalInferenceError.contextTooLong =>
            AIExceptionCode.localContextTooLong,
          LocalInferenceError.timedOut => AIExceptionCode.localModelTimedOut,
          _ => AIExceptionCode.localModelFailed,
        },
      );

  static String localInferenceMessage(
    AppLocalizations l,
    LocalInferenceError error, {
    AICapabilityType capability = AICapabilityType.text,
  }) =>
      switch (error) {
        LocalInferenceError.modelUnavailable => switch (capability) {
            AICapabilityType.chat ||
            AICapabilityType.text =>
              l.aiOnDeviceRecovery,
            AICapabilityType.vision => l.aiOnDeviceVisionRecovery,
            AICapabilityType.speech => l.aiOnDeviceSpeechRecovery,
          },
        LocalInferenceError.contextTooLong =>
          (capability == AICapabilityType.chat ||
                  capability == AICapabilityType.text)
              ? l.aiOnDeviceContextTooLong
              : l.aiOnDeviceFailed,
        LocalInferenceError.timedOut => l.aiOnDeviceTimedOut,
        LocalInferenceError.cancelled => l.agentRunCancelled,
        LocalInferenceError.generationFailed => l.aiOnDeviceFailed,
        LocalInferenceError.invalidImage => l.aiOnDeviceInvalidImage,
        LocalInferenceError.invalidAudio => l.aiOnDeviceInvalidAudio,
      };

  static Stream<Map<String, dynamic>> _readToolCompletion(
    Dio dio,
    Map<String, Object?> payload,
    CancelToken cancelToken,
    String? logTag, {
    required bool ownsDio,
    Duration? receiveTimeout,
  }) async* {
    try {
      if (payload['stream'] == false) {
        try {
          final response = await _postToolCompletion(
            dio,
            payload,
            cancelToken: cancelToken,
            receiveTimeout: receiveTimeout,
          );
          yield _normalizeCompletion(response);
        } on DioException catch (error) {
          if (cancelToken.isCancelled) return;
          throw _toolRequestException(error);
        } on FormatException catch (_) {
          throw AIException(
            '服务商返回了无法解析的非流式工具调用响应',
            code: AIExceptionCode.invalidResponse,
          );
        }
        return;
      }

      try {
        await for (final chunk in _streamToolCompletion(
          dio,
          payload,
          cancelToken,
          receiveTimeout: receiveTimeout,
        )) {
          yield chunk;
        }
      } on DioException catch (error) {
        if (cancelToken.isCancelled) return;
        if (!_mayRejectStreaming(error)) {
          throw _toolRequestException(error);
        }
        logger.info(logTag ?? 'AgentNativeTools', '服务商拒绝流式工具请求，自动降级为非流式');
        try {
          final response = await _postToolCompletion(
            dio,
            {...payload, 'stream': false},
            cancelToken: cancelToken,
            receiveTimeout: receiveTimeout,
          );
          yield _normalizeCompletion(response);
        } on DioException catch (fallbackError) {
          if (cancelToken.isCancelled) return;
          throw _toolRequestException(fallbackError);
        } on FormatException catch (_) {
          throw AIException(
            '服务商返回了无法解析的非流式工具调用响应',
            code: AIExceptionCode.invalidResponse,
          );
        }
      } on FormatException catch (_) {
        throw AIException(
          '服务商返回了无法解析的工具调用响应',
          code: AIExceptionCode.invalidResponse,
        );
      }
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Map<String, Object?> _toolCompletionPayload({
    required AIServiceProviderConfig config,
    required List<Map<String, dynamic>> messages,
    required List<Map<String, dynamic>> tools,
    required bool stream,
    AgentThinkingMode thinkingMode = AgentThinkingMode.followModel,
    AIThinkingEffort thinkingEffort = AIThinkingEffort.high,
    AgentGenerationOptions? generationOptions,
  }) {
    final modelId = config.modelIdForScene(AICapabilityType.chat);
    final payload = <String, Object?>{
      'model': modelId,
      'messages': messages,
      'temperature': 0.1,
      'stream': stream,
    };

    final thinkingParams = buildThinkingParams(
      config,
      modelId: modelId,
      mode: thinkingMode,
      effort: thinkingEffort,
    );
    if (thinkingParams.isNotEmpty) {
      payload.addAll(thinkingParams);
    }

    // Apply max_tokens ONLY on the final reply phase (when tools is empty) so
    // tool call arguments and structured payloads are never truncated.
    if (tools.isEmpty && generationOptions?.maxOutputTokens != null) {
      payload['max_tokens'] = generationOptions!.maxOutputTokens;
    }

    // Keep an explicit no-tool choice during finalization. DeepSeek-compatible
    // gateways may otherwise emit textual DSML markup after a tool turn.
    if (tools.isNotEmpty) {
      payload['tools'] = tools;
      payload['tool_choice'] = 'auto';
    } else {
      payload['tool_choice'] = 'none';
    }
    return payload;
  }

  static Stream<Map<String, dynamic>> _streamToolCompletion(
    Dio dio,
    Map<String, Object?> payload,
    CancelToken cancelToken, {
    int strippedParameterCount = 0,
    Duration? receiveTimeout,
  }) async* {
    final Response<ResponseBody> response;
    try {
      response = await dio.post<ResponseBody>(
        '/chat/completions',
        data: payload,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: receiveTimeout,
        ),
      );
    } on DioException catch (error) {
      await OpenAIException.decodeStreamErrorResponse(error);
      final rejected = rejectedChatParam(
        Map<String, dynamic>.from(payload),
        error.response?.statusCode,
        error.response?.data?.toString() ?? '',
      );
      // Retry optional parameter incompatibilities in SSE mode first. Never
      // strip the tool catalog or stream flag; genuine stream rejection still
      // follows the existing bounded non-streaming fallback in the caller.
      if ((error.response?.statusCode == 400 ||
              error.response?.statusCode == 422) &&
          rejected != null &&
          rejected != 'tools' &&
          rejected != 'stream' &&
          strippedParameterCount < _maxParamStrips) {
        logger.info('AgentNativeTools', '服务商不接受 $rejected，保留流式并移除参数重试');
        yield* _streamToolCompletion(
          dio,
          Map<String, Object?>.of(payload)..remove(rejected),
          cancelToken,
          strippedParameterCount: strippedParameterCount + 1,
          receiveTimeout: receiveTimeout,
        );
        return;
      }
      rethrow;
    }
    final body = response.data;
    if (body == null) {
      throw AIException(
        '服务商未返回工具调用响应',
        code: AIExceptionCode.invalidResponse,
      );
    }
    final contentType = response.headers.value(Headers.contentTypeHeader) ?? '';
    if (!contentType.toLowerCase().contains('text/event-stream')) {
      final bytes = await body.stream
          .map<List<int>>(List<int>.from)
          .fold<List<int>>(<int>[], (buffer, chunk) => buffer..addAll(chunk));
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map) throw const FormatException();
      yield _normalizeCompletion(Map<String, dynamic>.from(decoded));
      return;
    }
    await for (final line in body.stream
        .map<List<int>>(List<int>.from)
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data == '[DONE]') return;
      if (data.isEmpty) continue;
      final decoded = jsonDecode(data);
      if (decoded is Map) {
        final mapped = Map<String, dynamic>.from(decoded);
        _throwEmbeddedToolError(mapped);
        yield mapped;
      }
    }
  }

  static Future<Map<String, dynamic>> _postToolCompletion(
    Dio dio,
    Map<String, Object?> payload, {
    bool retryWithoutToolChoice = true,
    int strippedParameterCount = 0,
    CancelToken? cancelToken,
    Duration? receiveTimeout,
  }) async {
    try {
      final response = await dio.post<dynamic>(
        '/chat/completions',
        data: payload,
        cancelToken: cancelToken,
        options: receiveTimeout != null
            ? Options(receiveTimeout: receiveTimeout)
            : null,
      );
      final data = response.data;
      if (data is! Map) throw const FormatException();
      final mapped = Map<String, dynamic>.from(data);
      _throwEmbeddedToolError(mapped);
      return mapped;
    } on DioException catch (error) {
      _logDioError(error, logTag: 'AgentNativeTools');
      final rejected = rejectedChatParam(
        Map<String, dynamic>.from(payload),
        error.response?.statusCode,
        error.response?.data?.toString() ?? '',
      );
      final mayStrip = rejected != null &&
          rejected != 'tools' &&
          (rejected != 'tool_choice' || retryWithoutToolChoice) &&
          strippedParameterCount < _maxParamStrips;
      if (mayStrip) {
        logger.info('AgentNativeTools', '服务商不接受 $rejected，移除后重试');
        return _postToolCompletion(
          dio,
          Map<String, Object?>.of(payload)..remove(rejected),
          retryWithoutToolChoice: retryWithoutToolChoice,
          strippedParameterCount: strippedParameterCount + 1,
          cancelToken: cancelToken,
          receiveTimeout: receiveTimeout,
        );
      }
      rethrow;
    }
  }

  static Map<String, dynamic> _normalizeCompletion(
    Map<String, dynamic> completion,
  ) {
    _throwEmbeddedToolError(completion);
    final choices = completion['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      throw const FormatException();
    }
    final choice = Map<String, dynamic>.from(choices.first as Map);
    final message = choice['message'];
    if (message is! Map) throw const FormatException();
    final delta = <String, Object?>{};
    if (message['reasoning_content'] case final String reasoning
        when reasoning.isNotEmpty) {
      delta['reasoning_content'] = reasoning;
    }
    if (message['content'] case final String content when content.isNotEmpty) {
      delta['content'] = content;
    }
    if (message['tool_calls'] case final List calls) {
      delta['tool_calls'] = [
        for (var index = 0; index < calls.length; index++)
          if (calls[index] is Map)
            _normalizeToolCall(calls[index] as Map, index),
      ];
    }
    return {
      'choices': [
        {
          'delta': delta,
          'finish_reason': choice['finish_reason'] ??
              (delta.containsKey('tool_calls') ? 'tool_calls' : 'stop'),
        },
      ],
    };
  }

  static Map<String, dynamic> _normalizeToolCall(Map raw, int index) {
    final call = Map<String, dynamic>.from(raw);
    final rawFunction = call['function'];
    if (rawFunction is Map) {
      final function = Map<String, dynamic>.from(rawFunction);
      final arguments = function['arguments'];
      if (arguments != null && arguments is! String) {
        function['arguments'] = jsonEncode(arguments);
      }
      call['function'] = function;
    }
    return {'index': index, ...call};
  }

  static void _throwEmbeddedToolError(Map<String, dynamic> response) {
    final error = response['error'];
    if (error == null) return;
    logger.warning('AgentNativeTools', '响应包含内嵌错误字段');
    final code = classifyProviderError(null, error, toolRequest: true);
    final category = _categoryForExceptionCode(code);
    throw AIException(
      localizedErrorMessage(category),
      code: code,
    );
  }

  static bool _mayRejectStreaming(DioException error) {
    final status = error.response?.statusCode;
    if (status == 400 || status == 405 || status == 415 || status == 422) {
      return true;
    }
    return classifyProviderError(status, error.response?.data) ==
        AIExceptionCode.streamingUnsupported;
  }

  static AIException _toolRequestException(DioException error) =>
      _dioToAIException(error, logTag: 'AgentNativeTools', toolRequest: true);

  // ============================================================
  // 本地化错误分类（绝不透传原始服务端正文或排除品牌词）
  // ============================================================

  /// Classifies any thrown provider/network/runtime error into a stable
  /// [AIErrorCategory].
  static AIErrorCategory classifyErrorCategory(Object error) {
    if (error is AIException) {
      return _categoryForExceptionCode(error.code);
    }
    if (error is AgentNativeToolUnsupportedException) {
      return AIErrorCategory.nativeToolsUnsupported;
    }
    if (error is AgentNativeToolTimeoutException || error is TimeoutException) {
      return AIErrorCategory.networkTimeout;
    }
    if (error is SocketException ||
        error is HandshakeException ||
        error is HttpException) {
      return AIErrorCategory.networkError;
    }
    if (error is DioException) {
      if (_isDioTimeout(error)) return AIErrorCategory.networkTimeout;
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.badCertificate) {
        return AIErrorCategory.networkError;
      }
      if (error.response != null) {
        final code = classifyProviderError(
          error.response?.statusCode,
          error.response?.data,
        );
        return _categoryForExceptionCode(code);
      }
      if (error.error is TimeoutException) {
        return AIErrorCategory.networkTimeout;
      }
      if (error.error is SocketException ||
          error.error is HandshakeException ||
          error.error is HttpException ||
          error.type == DioExceptionType.unknown) {
        return AIErrorCategory.networkError;
      }
      return AIErrorCategory.unknown;
    }
    if (error is OpenAIException) {
      final codeStr = (error.code ?? '').toLowerCase();
      if (codeStr == 'timeout') return AIErrorCategory.networkTimeout;
      if (codeStr == 'network_error') return AIErrorCategory.networkError;
      final code = classifyProviderError(
        error.statusCode,
        {'code': error.code, 'message': error.message},
      );
      return _categoryForExceptionCode(code);
    }
    return AIErrorCategory.unknown;
  }

  static AIErrorCategory _categoryForExceptionCode(AIExceptionCode code) =>
      switch (code) {
        AIExceptionCode.unauthorized ||
        AIExceptionCode.authFailed =>
          AIErrorCategory.authFailed,
        AIExceptionCode.quotaExceeded => AIErrorCategory.quotaExceeded,
        AIExceptionCode.rateLimited => AIErrorCategory.rateLimited,
        AIExceptionCode.networkTimeout ||
        AIExceptionCode.localModelTimedOut =>
          AIErrorCategory.networkTimeout,
        AIExceptionCode.networkError => AIErrorCategory.networkError,
        AIExceptionCode.modelNotFound => AIErrorCategory.modelNotFound,
        AIExceptionCode.serverError => AIErrorCategory.serverError,
        AIExceptionCode.modelListUnsupported => AIErrorCategory.listUnsupported,
        AIExceptionCode.providerUnavailable =>
          AIErrorCategory.providerUnavailable,
        AIExceptionCode.cloudConsentRequired =>
          AIErrorCategory.privacyConsentRequired,
        AIExceptionCode.nativeToolsUnsupported =>
          AIErrorCategory.nativeToolsUnsupported,
        AIExceptionCode.unknown ||
        AIExceptionCode.streamingUnsupported ||
        AIExceptionCode.invalidResponse ||
        AIExceptionCode.localModelUnavailable ||
        AIExceptionCode.localContextTooLong ||
        AIExceptionCode.localModelFailed =>
          AIErrorCategory.unknown,
      };

  static bool _isDioTimeout(DioException error) =>
      error.type.name == 'transformTimeout' ||
      error.type == DioExceptionType.connectionTimeout ||
      error.type == DioExceptionType.sendTimeout ||
      error.type == DioExceptionType.receiveTimeout;

  /// Returns concise, safe, localized error guidance for [category] in
  /// Simplified Chinese (`zh`), Traditional Chinese (`zh_TW`), or English (`en`).
  static String localizedErrorMessage(
    AIErrorCategory category, {
    String? localeCode,
  }) {
    final normalized = _normalizeLocaleCode(localeCode);
    final isZhTw = _isTraditionalChinese(normalized);
    final isZh = _isChinese(normalized);

    if (isZhTw) {
      return switch (category) {
        AIErrorCategory.authFailed => 'API Key 無效或無權限，請檢查金鑰設定後重試。',
        AIErrorCategory.quotaExceeded => '服務商帳戶餘額或額度不足，請檢查額度後重試。',
        AIErrorCategory.rateLimited => '請求過於頻繁或觸發限流，請稍後重試。',
        AIErrorCategory.networkTimeout => '請求逾時，請檢查網路或在聊天設定中調整逾時時間。',
        AIErrorCategory.networkError => '網路連線失敗，請檢查網路與介面位址後重試。',
        AIErrorCategory.modelNotFound => '模型不存在或介面位址有誤，請檢查模型 ID 與介面位址。',
        AIErrorCategory.serverError => '服務商暫時無法使用，請稍後重試。',
        AIErrorCategory.listUnsupported => '此服務商不支援自動取得模型清單，請手動新增模型 ID。',
        AIErrorCategory.providerUnavailable => '此服務在目前版本中無法使用，請重新選擇其他服務商。',
        AIErrorCategory.privacyConsentRequired => '請在 AI 設定中同意雲端資料共享後再使用。',
        AIErrorCategory.nativeToolsUnsupported =>
          '此模型僅支援一般對話，不支援查帳與記帳工具，請切換支援工具呼叫的模型。',
        AIErrorCategory.unknown => '服務商請求失敗，請檢查模型設定與介面相容性後重試。',
      };
    }

    if (isZh) {
      return switch (category) {
        AIErrorCategory.authFailed => 'API Key 无效或无权限，请检查密钥配置后重试。',
        AIErrorCategory.quotaExceeded => '服务商账户余额或额度不足，请检查额度后重试。',
        AIErrorCategory.rateLimited => '请求过于频繁或触发限流，请稍后重试。',
        AIErrorCategory.networkTimeout => '请求超时，请检查网络或在聊天设置中调整超时时间。',
        AIErrorCategory.networkError => '网络连接失败，请检查网络和接口地址后重试。',
        AIErrorCategory.modelNotFound => '模型不存在或接口地址有误，请检查模型 ID 和接口地址。',
        AIErrorCategory.serverError => '服务商暂时不可用，请稍后重试。',
        AIErrorCategory.listUnsupported => '该服务商不支持自动拉取模型列表，请手动添加模型 ID。',
        AIErrorCategory.providerUnavailable => '此服务在当前版本中不可用，请重新选择其他服务商。',
        AIErrorCategory.privacyConsentRequired => '请在 AI 设置中同意云端数据共享后再使用。',
        AIErrorCategory.nativeToolsUnsupported =>
          '该模型仅支持普通对话，不支持查账和记账工具，请切换支持工具调用的模型。',
        AIErrorCategory.unknown => '服务商请求失败，请检查模型配置和接口兼容性后重试。',
      };
    }

    return switch (category) {
      AIErrorCategory.authFailed =>
        'Invalid API key or insufficient permission. Check your API key and try again.',
      AIErrorCategory.quotaExceeded =>
        'Provider account balance or quota is insufficient. Check your quota and try again.',
      AIErrorCategory.rateLimited =>
        'Too many requests or rate limit reached. Please try again later.',
      AIErrorCategory.networkTimeout =>
        'Request timed out. Check your network or adjust the timeout in Chat Settings.',
      AIErrorCategory.networkError =>
        'Network connection failed. Check your network and endpoint URL, then try again.',
      AIErrorCategory.modelNotFound =>
        'Model not found or invalid endpoint URL. Check the model ID and endpoint URL.',
      AIErrorCategory.serverError =>
        'The provider service is temporarily unavailable. Please try again later.',
      AIErrorCategory.listUnsupported =>
        'This provider does not support listing models automatically. Add the model ID manually.',
      AIErrorCategory.providerUnavailable =>
        'This service is unavailable in this edition. Please choose another provider.',
      AIErrorCategory.privacyConsentRequired =>
        'Please review and accept cloud data sharing in AI Settings before continuing.',
      AIErrorCategory.nativeToolsUnsupported =>
        'This model only supports plain chat and does not support ledger tool calls. Switch to a tool-capable model.',
      AIErrorCategory.unknown =>
        'Provider request failed. Check your model configuration and endpoint compatibility, then try again.',
    };
  }

  /// Converts any underlying exception to a safe, concise, localized error
  /// message with next-step guidance.
  ///
  /// NEVER exposes raw upstream server bodies, Dio/Dart stack details, or
  /// excluded brand tokens.
  static String userFacingError(
    Object error, {
    String? prefix,
    String? localeCode,
  }) {
    final normalized = _normalizeLocaleCode(localeCode);
    final isZhTw = _isTraditionalChinese(normalized);
    final isZh = _isChinese(normalized);

    String detail;
    if (error is AIException) {
      switch (error.code) {
        case AIExceptionCode.localModelUnavailable:
          detail = resolveAppLocalizations(_parseLocaleCode(localeCode))
              .aiOnDeviceRecovery;
        case AIExceptionCode.localContextTooLong:
          detail = resolveAppLocalizations(_parseLocaleCode(localeCode))
              .aiOnDeviceContextTooLong;
        case AIExceptionCode.localModelTimedOut:
          detail = resolveAppLocalizations(_parseLocaleCode(localeCode))
              .aiOnDeviceTimedOut;
        case AIExceptionCode.localModelFailed:
          detail = resolveAppLocalizations(_parseLocaleCode(localeCode))
              .aiOnDeviceFailed;
        case AIExceptionCode.invalidResponse:
          detail = isZhTw
              ? '服務商回傳了無法解析的回應，請檢查模型設定與介面相容性。'
              : (isZh
                  ? '服务商返回了无法解析的响应，请检查模型配置和接口兼容性。'
                  : 'The provider returned an unrecognized response. Check your model configuration and endpoint compatibility.');
        case AIExceptionCode.streamingUnsupported:
          detail = isZhTw
              ? '此服務商不支援串流輸出，請在聊天設定中關閉串流輸出後重試。'
              : (isZh
                  ? '该服务商不支持流式输出，请在聊天设置中关闭流式输出后重试。'
                  : 'This provider does not support streaming output. Turn off streaming in Chat Settings and try again.');
        default:
          detail = localizedErrorMessage(
            classifyErrorCategory(error),
            localeCode: localeCode,
          );
      }
    } else {
      detail = localizedErrorMessage(
        classifyErrorCategory(error),
        localeCode: localeCode,
      );
    }

    if (prefix == null || prefix.trim().isEmpty) {
      return detail;
    }
    return isZh ? '${prefix.trim()}：$detail' : '${prefix.trim()}: $detail';
  }

  static Locale? _parseLocaleCode(String? localeCode) {
    final trimmed = localeCode?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final parts = trimmed.replaceAll('-', '_').split('_');
    if (parts.isEmpty || parts.first.isEmpty) return null;
    final languageCode = parts.first.toLowerCase();
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      final second = parts[1];
      if (languageCode == 'zh' &&
          (second.toLowerCase() == 'hant' ||
              second.toUpperCase() == 'TW' ||
              second.toUpperCase() == 'HK' ||
              second.toUpperCase() == 'MO')) {
        return const Locale('zh', 'TW');
      }
      if (parts.length >= 3 && parts[2].isNotEmpty) {
        return Locale(languageCode, parts[2].toUpperCase());
      }
      return Locale(languageCode, second.toUpperCase());
    }
    return Locale(languageCode);
  }

  static String _normalizeLocaleCode(String? localeCode) {
    final raw = (localeCode != null && localeCode.trim().isNotEmpty)
        ? localeCode.trim()
        : resolveAppLocalizations(null).localeName;
    return raw.toLowerCase().replaceAll('-', '_');
  }

  static bool _isTraditionalChinese(String normalizedLocale) =>
      normalizedLocale == 'zh_tw' ||
      normalizedLocale == 'zh_hk' ||
      normalizedLocale == 'zh_mo' ||
      normalizedLocale.contains('hant');

  static bool _isChinese(String normalizedLocale) =>
      normalizedLocale == 'zh' || normalizedLocale.startsWith('zh_');

  /// Classifies only explicit provider signals; a generic occurrence of the
  /// word "tool" is not enough to label a model as incompatible.
  @visibleForTesting
  static AIExceptionCode classifyProviderError(
    int? statusCode,
    Object? responseData, {
    bool toolRequest = false,
  }) {
    final normalized = _normalizeResponseText(responseData);

    if (statusCode == 401 || statusCode == 403) {
      return AIExceptionCode.unauthorized;
    }
    if (statusCode == 402) {
      return AIExceptionCode.quotaExceeded;
    }
    if (statusCode == 429) {
      if (_containsQuotaSignal(normalized)) {
        return AIExceptionCode.quotaExceeded;
      }
      return AIExceptionCode.rateLimited;
    }

    const nativeToolSignals = <String>[
      'does not support tools',
      'tools are not supported',
      'tool calls are not supported',
      'function calling is not supported',
      'function_call is not supported',
      'unsupported parameter: tools',
      'unsupported field: tools',
      'unknown field: tools',
      'unrecognized request argument supplied: tools',
      '不支持原生工具',
      '不支持工具调用',
      '不支持 function calling',
    ];
    if (nativeToolSignals.any(normalized.contains)) {
      return AIExceptionCode.nativeToolsUnsupported;
    }

    const streamingSignals = <String>[
      'stream is not supported',
      'streaming is not supported',
      'unsupported parameter: stream',
      '不支持流式',
    ];
    if (streamingSignals.any(normalized.contains)) {
      return AIExceptionCode.streamingUnsupported;
    }

    if (toolRequest &&
        (statusCode == 404 || statusCode == 405) &&
        (normalized.contains('function calling') ||
            normalized.contains('tool calls'))) {
      return AIExceptionCode.nativeToolsUnsupported;
    }

    if (statusCode == 404) {
      return AIExceptionCode.modelNotFound;
    }
    if (statusCode != null && statusCode >= 500) {
      return AIExceptionCode.serverError;
    }

    // Embedded error payloads (e.g. HTTP 200 with {"error": ...} or status null).
    if (_containsAuthSignal(normalized)) {
      return AIExceptionCode.unauthorized;
    }
    if (_containsQuotaSignal(normalized)) {
      return AIExceptionCode.quotaExceeded;
    }
    if (_containsRateLimitSignal(normalized)) {
      return AIExceptionCode.rateLimited;
    }
    if (_containsModelNotFoundSignal(normalized)) {
      return AIExceptionCode.modelNotFound;
    }
    if (_containsServerSignal(normalized)) {
      return AIExceptionCode.serverError;
    }

    return AIExceptionCode.unknown;
  }

  static String _normalizeResponseText(Object? responseData) {
    if (responseData == null) return '';
    if (responseData is String) return responseData.toLowerCase();
    try {
      return jsonEncode(responseData).toLowerCase();
    } on Object {
      return responseData.toString().toLowerCase();
    }
  }

  static bool _containsAuthSignal(String text) {
    if (text.isEmpty) return false;
    const signals = <String>[
      'invalid_api_key',
      'invalid_key',
      'invalid api key',
      'unauthorized',
      'authentication_error',
      'authentication failed',
      'access_denied',
      'access denied',
      'permission denied',
      'api key 无效',
      '密钥无效',
      '鉴权失败',
    ];
    return signals.any(text.contains);
  }

  static bool _containsQuotaSignal(String text) {
    if (text.isEmpty) return false;
    const signals = <String>[
      'insufficient_quota',
      'insufficient_balance',
      'quota_exceeded',
      'quota exceeded',
      'out of quota',
      'billing',
      'arrears',
      'account balance',
      'balance is insufficient',
      '余额不足',
      '额度不足',
      '欠费',
    ];
    return signals.any(text.contains);
  }

  static bool _containsRateLimitSignal(String text) {
    if (text.isEmpty) return false;
    const signals = <String>[
      'rate_limit',
      'rate limit',
      'too many requests',
      'throttl',
      '限流',
      '请求过于频繁',
      '并发超限',
    ];
    return signals.any(text.contains);
  }

  static bool _containsModelNotFoundSignal(String text) {
    if (text.isEmpty) return false;
    const signals = <String>[
      'model_not_found',
      'model not found',
      'model_unavailable',
      'model is unavailable',
      'does not exist',
      'no such model',
      '模型不存在',
    ];
    return signals.any(text.contains);
  }

  static bool _containsServerSignal(String text) {
    if (text.isEmpty) return false;
    const signals = <String>[
      'internal_server_error',
      'internal error',
      'service_unavailable',
      'service unavailable',
      'bad_gateway',
      'overloaded',
      'server_error',
    ];
    return signals.any(text.contains);
  }

  // ============================================================
  // 视觉与语音基础能力
  // ============================================================

  /// 图片理解
  ///
  /// [image] 图片文件
  /// [prompt] 提示词
  /// 返回 AI 对图片的理解/描述
  static Future<String> vision(
    File image,
    String prompt, {
    String? onDevicePrompt,
    String? logTag,
    AIServiceProviderConfig? configOverride,
    Dio? dioOverride,
  }) async {
    final tag = logTag ?? 'AIFactory';

    final config = configOverride ??
        await AIProviderManager.getProviderForCapability(
          AICapabilityType.vision,
        );

    if (config?.isOnDevice == true) {
      try {
        final model = OnDeviceModel.require(config!.visionModel);
        if (!await model.visionReady()) {
          throw LocalInferenceError.modelUnavailable;
        }
        return await OnDeviceVision.forModel(model).extract(
          image,
          onDevicePrompt ?? prompt,
        );
      } on LocalInferenceError catch (error) {
        throw _localException(error, capability: AICapabilityType.vision);
      }
    }
    if (config == null) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredVision);
    }
    if (config.isLegacyUnavailable) {
      throw _unavailableProviderException();
    }
    if (!config.isValid) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredVision);
    }
    if (!config.supportsVision) {
      throw AIException('服务商 ${config.name} 未配置视觉模型');
    }

    await _requireCloudConsent(
      scene: AICapabilityType.vision,
      config: config,
    );
    final modelId = config.modelIdForScene(AICapabilityType.vision);
    logger.debug(tag, '发起图片理解 (${config.name}, 模型: $modelId)');

    if (config.protocol == AIProviderProtocol.zhipu && dioOverride == null) {
      return _visionZhipu(config.copyWith(visionModel: modelId), image, prompt);
    }
    return _visionStandard(
      config.copyWith(visionModel: modelId),
      image,
      prompt,
      dioOverride: dioOverride,
    );
  }

  /// 语音转文字
  ///
  /// [audio] 音频文件
  /// 返回识别的文字
  static Future<String> speechToText(
    File audio, {
    String? logTag,
    AIServiceProviderConfig? configOverride,
    Dio? dioOverride,
  }) async =>
      (await recognizeSpeech(
        audio,
        logTag: logTag,
        configOverride: configOverride,
        dioOverride: dioOverride,
      ))
          .text;

  static Future<({String text, bool onDevice})> recognizeSpeech(
    File audio, {
    String? logTag,
    AIServiceProviderConfig? configOverride,
    Dio? dioOverride,
  }) async {
    final tag = logTag ?? 'AIFactory';

    final config = configOverride ??
        await AIProviderManager.getProviderForCapability(
          AICapabilityType.speech,
        );

    if (config?.isOnDevice == true) {
      try {
        return (
          text: await OnDeviceModel.transcribeSpeech(audio),
          onDevice: true
        );
      } on LocalInferenceError catch (error) {
        throw _localException(error, capability: AICapabilityType.speech);
      }
    }
    if (config == null) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredSpeech);
    }
    if (config.isLegacyUnavailable) {
      throw _unavailableProviderException();
    }
    if (!config.isValid) {
      throw AIException(
          resolveAppLocalizations(null).aiProviderNotConfiguredSpeech);
    }
    if (!config.supportsSpeech) {
      throw AIException('服务商 ${config.name} 未配置语音模型');
    }

    await _requireCloudConsent(
      scene: AICapabilityType.speech,
      config: config,
    );
    final modelId = config.modelIdForScene(AICapabilityType.speech);
    logger.debug(tag, '发起语音转文字 (${config.name}, 模型: $modelId)');

    final pinned = config.copyWith(audioModel: modelId);
    final text =
        (pinned.protocol == AIProviderProtocol.zhipu && dioOverride == null)
            ? await _speechToTextZhipu(pinned, audio)
            : await _speechToTextStandard(
                pinned,
                audio,
                dioOverride: dioOverride,
              );
    return (text: text, onDevice: false);
  }

  // ============================================================
  // 连接测试与单模型综合诊断
  // ============================================================

  /// Tests endpoint reachability and authentication without probing individual
  /// model capabilities (timeout: 15s).
  static Future<({bool ok, AIErrorCategory? errorCategory, String? message})>
      testProviderConnection(
    AIServiceProviderConfig config, {
    Dio? dioOverride,
    String? localeCode,
  }) async {
    if (config.isOnDevice) {
      final ready = await AIProviderManager.isOnDeviceReady(
          AICapabilityType.text,
          modelId: config.textModel);
      return ready
          ? (ok: true, errorCategory: null, message: null)
          : (
              ok: false,
              errorCategory: AIErrorCategory.unknown,
              message: resolveAppLocalizations(_parseLocaleCode(localeCode))
                  .aiOnDeviceRecovery,
            );
    }

    if (config.isLegacyUnavailable) {
      const category = AIErrorCategory.providerUnavailable;
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    }

    if (config.apiKey.trim().isEmpty) {
      const category = AIErrorCategory.authFailed;
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    }

    if (_effectiveBaseUrl(config).isEmpty) {
      const category = AIErrorCategory.networkError;
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    }

    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        createDio(
          config,
          connectTimeout: _connectionTestTimeout,
          receiveTimeout: _connectionTestTimeout,
          sendTimeout: _connectionTestTimeout,
        );
    final template = AIProviderTemplates.resolveForConfig(config);

    try {
      final response = await dio.get<dynamic>(
        '/models',
        options: Options(receiveTimeout: _connectionTestTimeout),
      );
      final data = response.data;
      if (data is Map && data['error'] != null) {
        final code = classifyProviderError(response.statusCode, data);
        final category = _categoryForExceptionCode(code);
        return (
          ok: false,
          errorCategory: category,
          message: localizedErrorMessage(category, localeCode: localeCode),
        );
      }
      return (ok: true, errorCategory: null, message: null);
    } on DioException catch (error) {
      _logDioError(error, logTag: 'AIConnectionTest');
      final status = error.response?.statusCode;
      final isListEndpointMissing = status == 405 ||
          status == 501 ||
          (status == 404 &&
              template?.discoveryStyle ==
                  AIModelDiscoveryStyle.endpointIdOrModels);
      if (isListEndpointMissing) {
        if (config.supportsText) {
          return _testChatEndpointFallback(
            dio,
            config,
            localeCode: localeCode,
          );
        }
        const category = AIErrorCategory.listUnsupported;
        return (
          ok: false,
          errorCategory: category,
          message: localizedErrorMessage(category, localeCode: localeCode),
        );
      }
      final category = classifyErrorCategory(error);
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    } catch (error) {
      final category = classifyErrorCategory(error);
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Future<({bool ok, AIErrorCategory? errorCategory, String? message})>
      _testChatEndpointFallback(
    Dio dio,
    AIServiceProviderConfig config, {
    String? localeCode,
  }) async {
    final modelId = config.modelIdForScene(AICapabilityType.chat);
    try {
      final response = await _postChatCompletions(
        dio,
        {
          'model': modelId,
          'messages': const [
            {'role': 'user', 'content': 'hi'},
          ],
          'max_tokens': 1,
          'stream': false,
        },
        receiveTimeout: _connectionTestTimeout,
      );
      final data = response.data;
      if (data is Map && data['error'] != null) {
        final code = classifyProviderError(response.statusCode, data);
        final category = _categoryForExceptionCode(code);
        return (
          ok: false,
          errorCategory: category,
          message: localizedErrorMessage(category, localeCode: localeCode),
        );
      }
      return (ok: true, errorCategory: null, message: null);
    } on DioException catch (error) {
      _logDioError(error, logTag: 'AIConnectionTest');
      final category = classifyErrorCategory(error);
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    } catch (error) {
      final category = classifyErrorCategory(error);
      return (
        ok: false,
        errorCategory: category,
        message: localizedErrorMessage(category, localeCode: localeCode),
      );
    }
  }

  /// Runs a synthetic (zero ledger data) diagnostic probe for a single model,
  /// measuring first-token latency and checking applicable modalities.
  static Future<AIModelDiagnosticResult> probeModelDiagnostics(
    AIServiceProviderConfig config, {
    required String modelId,
    required AIModelEntry modelEntry,
    Dio? dioOverride,
    String? localeCode,
  }) async {
    final normalizedModelId = modelId.trim();
    if (config.isLegacyUnavailable ||
        !AiDomesticCompliance.isModelAllowed(normalizedModelId)) {
      const category = AIErrorCategory.providerUnavailable;
      return AIModelDiagnosticResult(
        errorCategory: category,
        errorMessage: localizedErrorMessage(category, localeCode: localeCode),
      );
    }

    final testText = modelEntry.supportsText ||
        (!modelEntry.supportsVision && !modelEntry.supportsSpeech);
    final testVision = modelEntry.supportsVision;
    final testSpeech = modelEntry.supportsSpeech;

    if (config.isOnDevice) {
      final stopwatch = Stopwatch()..start();
      bool? textOk;
      bool? streamOk;
      bool? toolsOk;
      bool? visionOk;
      bool? speechOk;
      try {
        if (testText) {
          await OnDeviceText.forModel(normalizedModelId).test();
          textOk = true;
          streamOk = true;
          toolsOk = true;
        }
        if (testVision) {
          await OnDeviceVision.forModel(
                  OnDeviceModel.require(normalizedModelId))
              .test();
          visionOk = true;
        }
        if (testSpeech) {
          await OnDeviceModel.testSpeech();
          speechOk = true;
        }
        stopwatch.stop();
        return AIModelDiagnosticResult(
          textOk: textOk,
          streamOk: streamOk,
          toolsOk: toolsOk,
          thinkingControl: AIModelThinkingControl.unsupported,
          visionOk: visionOk,
          speechOk: speechOk,
          firstTokenLatencyMs: stopwatch.elapsedMilliseconds,
        );
      } on LocalInferenceError catch (error) {
        return AIModelDiagnosticResult(
          textOk: testText ? (textOk ?? false) : null,
          streamOk: testText ? (streamOk ?? false) : null,
          toolsOk: testText ? (toolsOk ?? false) : null,
          thinkingControl: AIModelThinkingControl.unsupported,
          visionOk: testVision ? (visionOk ?? false) : null,
          speechOk: testSpeech ? (speechOk ?? false) : null,
          errorCategory: error == LocalInferenceError.timedOut
              ? AIErrorCategory.networkTimeout
              : AIErrorCategory.unknown,
          errorMessage: _localException(error).message,
        );
      }
    }

    if (!config.isValid || normalizedModelId.isEmpty) {
      final category = config.apiKey.trim().isEmpty
          ? AIErrorCategory.authFailed
          : AIErrorCategory.modelNotFound;
      return AIModelDiagnosticResult(
        errorCategory: category,
        errorMessage: localizedErrorMessage(category, localeCode: localeCode),
      );
    }

    AIModelEntry? explicitSaved;
    for (final entry in config.savedModels) {
      if (entry.id.trim() == normalizedModelId) {
        explicitSaved = entry;
        break;
      }
    }
    final effectiveEntry = AIModelEntry(
      id: normalizedModelId,
      displayName: modelEntry.displayName,
      capabilities: {
        ...?explicitSaved?.capabilities,
        ...modelEntry.capabilities,
      },
      thinkingControl:
          modelEntry.thinkingControl != AIModelThinkingControl.unknown
              ? modelEntry.thinkingControl
              : (explicitSaved?.thinkingControl ??
                  AIModelThinkingControl.unknown),
      supportedEfforts: modelEntry.supportedEfforts.isNotEmpty
          ? modelEntry.supportedEfforts
          : (explicitSaved?.supportedEfforts ?? const <AIThinkingEffort>[]),
      verified: modelEntry.verified,
      verifiedAt: modelEntry.verifiedAt,
    );
    final updatedSavedModels = <AIModelEntry>[
      for (final entry in config.savedModels)
        if (entry.id.trim() != normalizedModelId) entry,
      effectiveEntry,
    ];

    final pinned = config.copyWith(
      textModel: testText ? normalizedModelId : config.textModel,
      visionModel: testVision ? normalizedModelId : config.visionModel,
      audioModel: testSpeech ? normalizedModelId : config.audioModel,
      savedModels: updatedSavedModels,
    );

    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        createDio(
          pinned,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        );

    bool? textOk;
    bool? streamOk;
    bool? toolsOk;
    bool? visionOk;
    bool? speechOk;
    int? firstTokenLatencyMs;
    AIErrorCategory? errorCategory;
    String? errorMessage;

    final inferred =
        AIProviderTemplates.inferThinkingControl(pinned, normalizedModelId);
    var thinkingControl = inferred.control;
    var supportedEfforts = List<AIThinkingEffort>.of(inferred.efforts);

    try {
      if (testText) {
        final textProbe = await _probeSyntheticTextAndLatency(
          dio,
          modelId: normalizedModelId,
          localeCode: localeCode,
        );
        textOk = textProbe.textOk;
        streamOk = textProbe.streamOk;
        firstTokenLatencyMs = textProbe.firstTokenLatencyMs;
        if (!textProbe.textOk) {
          errorCategory = textProbe.errorCategory ?? AIErrorCategory.unknown;
          errorMessage = textProbe.errorMessage ??
              localizedErrorMessage(errorCategory, localeCode: localeCode);
          return AIModelDiagnosticResult(
            textOk: false,
            streamOk: false,
            toolsOk: false,
            thinkingControl: thinkingControl,
            supportedEfforts: supportedEfforts,
            firstTokenLatencyMs: firstTokenLatencyMs,
            errorCategory: errorCategory,
            errorMessage: errorMessage,
          );
        }

        final capabilities = await probeAgentCapabilities(
          pinned,
          probeStreaming: false,
          client: dio,
        );
        toolsOk = capabilities.canRunNativeToolAgent;

        // Verify toggleable thinking parameter acceptance on synthetic request.
        if (thinkingControl == AIModelThinkingControl.toggle ||
            thinkingControl == AIModelThinkingControl.effortLevels) {
          final thinkingParams = buildThinkingParams(
            pinned,
            modelId: normalizedModelId,
            mode: AgentThinkingMode.off,
          );
          if (thinkingParams.isNotEmpty) {
            final accepted = await _probeThinkingParamAcceptance(
              dio,
              modelId: normalizedModelId,
              thinkingParams: thinkingParams,
            );
            if (accepted == false) {
              thinkingControl = AIModelThinkingControl.unsupported;
              supportedEfforts = const <AIThinkingEffort>[];
            }
          }
        }
      }

      if (testVision) {
        final stopwatch = Stopwatch()..start();
        final tempFile = await _createTempFile(
          'bee_probe_img',
          'jpg',
          _createTestImage(),
        );
        try {
          final reply =
              (pinned.protocol == AIProviderProtocol.zhipu && dioOverride == null)
                  ? await _visionZhipu(pinned, tempFile, 'hi')
                  : await _visionStandard(
                      pinned,
                      tempFile,
                      'hi',
                      dioOverride: dio,
                    );
          stopwatch.stop();
          visionOk = reply.isNotEmpty;
          firstTokenLatencyMs ??= stopwatch.elapsedMilliseconds;
        } catch (error) {
          visionOk = false;
          errorCategory = classifyErrorCategory(error);
          errorMessage = userFacingError(error, localeCode: localeCode);
        } finally {
          await _safeDelete(tempFile);
        }
      }

      if (testSpeech) {
        final stopwatch = Stopwatch()..start();
        final tempFile = await _createTempFile(
          'bee_probe_audio',
          'wav',
          _createMinimalWav(),
        );
        try {
          if (pinned.protocol == AIProviderProtocol.zhipu &&
              dioOverride == null) {
            await _speechToTextZhipu(pinned, tempFile);
          } else {
            await _speechToTextStandard(pinned, tempFile, dioOverride: dio);
          }
          stopwatch.stop();
          speechOk = true;
          firstTokenLatencyMs ??= stopwatch.elapsedMilliseconds;
        } catch (error) {
          speechOk = false;
          if (errorCategory == null) {
            errorCategory = classifyErrorCategory(error);
            errorMessage =
                userFacingError(error, localeCode: localeCode);
          }
        } finally {
          await _safeDelete(tempFile);
        }
      }

      return AIModelDiagnosticResult(
        textOk: textOk,
        streamOk: streamOk,
        toolsOk: toolsOk,
        thinkingControl: thinkingControl,
        supportedEfforts: supportedEfforts,
        visionOk: visionOk,
        speechOk: speechOk,
        firstTokenLatencyMs: firstTokenLatencyMs,
        errorCategory: errorCategory,
        errorMessage: errorMessage,
      );
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Future<
      ({
        bool textOk,
        bool streamOk,
        int? firstTokenLatencyMs,
        AIErrorCategory? errorCategory,
        String? errorMessage,
      })> _probeSyntheticTextAndLatency(
    Dio dio, {
    required String modelId,
    String? localeCode,
  }) async {
    final stopwatch = Stopwatch()..start();
    final basePayload = <String, Object?>{
      'model': modelId,
      'messages': const [
        {'role': 'user', 'content': 'hi'},
      ],
      'max_tokens': 16,
      'stream': true,
    };

    try {
      final response = await dio.post<ResponseBody>(
        '/chat/completions',
        data: basePayload,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      final body = response.data;
      if (body == null) {
        return (
          textOk: false,
          streamOk: false,
          firstTokenLatencyMs: null,
          errorCategory: AIErrorCategory.unknown,
          errorMessage: localizedErrorMessage(
            AIErrorCategory.unknown,
            localeCode: localeCode,
          ),
        );
      }

      final contentType =
          response.headers.value(Headers.contentTypeHeader)?.toLowerCase() ??
              '';
      if (!contentType.contains('text/event-stream')) {
        final bytes = await body.stream
            .map<List<int>>(List<int>.from)
            .fold<List<int>>(<int>[], (buffer, chunk) => buffer..addAll(chunk));
        stopwatch.stop();
        final decoded = jsonDecode(utf8.decode(bytes));
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          if (map['error'] != null) {
            final code = classifyProviderError(response.statusCode, map);
            final category = _categoryForExceptionCode(code);
            return (
              textOk: false,
              streamOk: false,
              firstTokenLatencyMs: null,
              errorCategory: category,
              errorMessage:
                  localizedErrorMessage(category, localeCode: localeCode),
            );
          }
          final choices = map['choices'];
          final hasChoice = choices is List && choices.isNotEmpty;
          return (
            textOk: hasChoice,
            streamOk: false,
            firstTokenLatencyMs:
                hasChoice ? stopwatch.elapsedMilliseconds : null,
            errorCategory: hasChoice ? null : AIErrorCategory.unknown,
            errorMessage: hasChoice
                ? null
                : localizedErrorMessage(
                    AIErrorCategory.unknown,
                    localeCode: localeCode,
                  ),
          );
        }
        return (
          textOk: false,
          streamOk: false,
          firstTokenLatencyMs: null,
          errorCategory: AIErrorCategory.unknown,
          errorMessage: localizedErrorMessage(
            AIErrorCategory.unknown,
            localeCode: localeCode,
          ),
        );
      }

      int? firstTokenMs;
      var sawValidChunk = false;
      await for (final line in body.stream
          .map<List<int>>(List<int>.from)
          .transform(utf8.decoder)
          .transform(const LineSplitter())) {
        if (!line.startsWith('data:')) continue;
        final data = line.substring(5).trim();
        if (data == '[DONE]') break;
        if (data.isEmpty) continue;
        final decoded = jsonDecode(data);
        if (decoded is Map) {
          final map = Map<String, dynamic>.from(decoded);
          if (map['error'] != null) {
            final code = classifyProviderError(null, map['error']);
            final category = _categoryForExceptionCode(code);
            return (
              textOk: false,
              streamOk: false,
              firstTokenLatencyMs: null,
              errorCategory: category,
              errorMessage:
                  localizedErrorMessage(category, localeCode: localeCode),
            );
          }
          final choices = map['choices'];
          if (choices is List && choices.isNotEmpty && choices.first is Map) {
            sawValidChunk = true;
            final delta = (choices.first as Map)['delta'];
            if (delta is Map) {
              final hasToken =
                  (delta['content'] is String &&
                          (delta['content'] as String).isNotEmpty) ||
                      (delta['reasoning_content'] is String &&
                          (delta['reasoning_content'] as String).isNotEmpty);
              if (hasToken && firstTokenMs == null) {
                stopwatch.stop();
                firstTokenMs = stopwatch.elapsedMilliseconds;
              }
            }
          }
        }
      }
      if (stopwatch.isRunning) {
        stopwatch.stop();
      }
      return (
        textOk: sawValidChunk,
        streamOk: sawValidChunk,
        firstTokenLatencyMs:
            sawValidChunk ? (firstTokenMs ?? stopwatch.elapsedMilliseconds) : null,
        errorCategory: sawValidChunk ? null : AIErrorCategory.unknown,
        errorMessage: sawValidChunk
            ? null
            : localizedErrorMessage(
                AIErrorCategory.unknown,
                localeCode: localeCode,
              ),
      );
    } on DioException catch (error) {
      await OpenAIException.decodeStreamErrorResponse(error);
      if (_mayRejectStreaming(error)) {
        // Fallback to non-streaming synthetic probe.
        final fallbackWatch = Stopwatch()..start();
        try {
          final response = await _postChatCompletions(
            dio,
            {...basePayload, 'stream': false},
            receiveTimeout: const Duration(seconds: 30),
          );
          fallbackWatch.stop();
          final content = _extractChatContent(response, capability: '文本');
          return (
            textOk: content.isNotEmpty,
            streamOk: false,
            firstTokenLatencyMs: fallbackWatch.elapsedMilliseconds,
            errorCategory: content.isNotEmpty ? null : AIErrorCategory.unknown,
            errorMessage: content.isNotEmpty
                ? null
                : localizedErrorMessage(
                    AIErrorCategory.unknown,
                    localeCode: localeCode,
                  ),
          );
        } catch (fallbackError) {
          final category = classifyErrorCategory(fallbackError);
          return (
            textOk: false,
            streamOk: false,
            firstTokenLatencyMs: null,
            errorCategory: category,
            errorMessage:
                userFacingError(fallbackError, localeCode: localeCode),
          );
        }
      }
      final category = classifyErrorCategory(error);
      return (
        textOk: false,
        streamOk: false,
        firstTokenLatencyMs: null,
        errorCategory: category,
        errorMessage: localizedErrorMessage(category, localeCode: localeCode),
      );
    } catch (error) {
      final category = classifyErrorCategory(error);
      return (
        textOk: false,
        streamOk: false,
        firstTokenLatencyMs: null,
        errorCategory: category,
        errorMessage: userFacingError(error, localeCode: localeCode),
      );
    }
  }

  /// Returns `true` if the model accepts [thinkingParams], `false` if explicitly
  /// rejected as an unsupported parameter (400/422), or `null` if inconclusive.
  static Future<bool?> _probeThinkingParamAcceptance(
    Dio dio, {
    required String modelId,
    required Map<String, dynamic> thinkingParams,
  }) async {
    final payload = <String, dynamic>{
      'model': modelId,
      'messages': const [
        {'role': 'user', 'content': 'hi'},
      ],
      'max_tokens': 8,
      'stream': false,
      ...thinkingParams,
    };
    try {
      await dio.post<dynamic>(
        '/chat/completions',
        data: payload,
        options: Options(receiveTimeout: const Duration(seconds: 20)),
      );
      return true;
    } on DioException catch (error) {
      final rejected = rejectedChatParam(
        payload,
        error.response?.statusCode,
        error.response?.data?.toString() ?? '',
      );
      if (rejected != null && thinkingParams.containsKey(rejected)) {
        return false;
      }
      return null;
    } on Object {
      return null;
    }
  }

  // ============================================================
  // 兼容旧版验证方法
  // ============================================================

  /// 验证当前文本服务商配置是否可用
  static Future<(bool success, String? error)> validateConfig({
    String? logTag,
  }) async {
    final config = await AIProviderManager.getProviderForCapability(
      AICapabilityType.text,
    );

    if (config == null) {
      return (false, '未配置文本对话服务商');
    }

    return validateProvider(config, logTag: logTag);
  }

  /// 验证指定服务商配置是否可用（兼容旧接口）
  static Future<(bool success, String? error)> validateProvider(
    AIServiceProviderConfig config, {
    String? logTag,
  }) async {
    return validateTextCapability(config, logTag: logTag);
  }

  /// 验证文本对话能力
  static Future<(bool success, String? error)> validateTextCapability(
    AIServiceProviderConfig config, {
    String? logTag,
    void Function(AgentModelCapabilities capabilities)? onCapabilities,
    @visibleForTesting Dio? client,
    Dio? dioOverride,
  }) async {
    if (config.isOnDevice) {
      try {
        await OnDeviceText.forModel(config.textModel).test();
        onCapabilities?.call(await probeAgentCapabilities(config));
        return (true, null);
      } on LocalInferenceError catch (error) {
        return (false, _localException(error).message);
      }
    }
    if (config.isLegacyUnavailable) {
      return (false, _unavailableProviderException().message);
    }

    final tag = logTag ?? 'AIFactory';
    logger.info(tag, '验证文本能力: ${config.name}');
    logger.debug(tag, '  Base URL: ${config.baseUrl}');
    logger.debug(tag, '  模型: ${config.textModel}');

    if (!config.isValid) {
      return (false, resolveAppLocalizations(null).aiProviderNoApiKey);
    }

    if (!config.supportsText) {
      return (false, '未配置文本模型');
    }

    final effectiveClient = dioOverride ?? client;

    try {
      final response = await _chatStandard(
        config,
        'hi',
        null,
        0.7,
        dioOverride: effectiveClient,
      );

      if (response.isNotEmpty) {
        final capabilities = await probeAgentCapabilities(
          config,
          probeStreaming: true,
          logTag: tag,
          client: effectiveClient,
        );
        onCapabilities?.call(capabilities);
        if (!capabilities.canRunNativeToolAgent) {
          return (
            false,
            capabilities.detail ??
                '普通文本对话可用，但该模型未返回原生工具调用，无法用于账本 Agent。请切换支持 function calling/tool calls 的模型。',
          );
        }
        logger.info(tag, '文本与 Agent 工具能力验证成功: ${config.name}');
        return (true, capabilities.detail);
      } else {
        return (false, resolveAppLocalizations(null).aiProviderEmptyResponse);
      }
    } on AIException catch (e) {
      logger.warning(tag, '文本能力验证失败: ${e.code.name}');
      return (false, e.message);
    } catch (e, st) {
      logger.error(tag, '文本能力验证异常', e, st);
      return (false, userFacingError(e));
    }
  }

  /// Probes native function calling with synthetic data only.
  ///
  /// Forced tool choice is attempted first, then `auto`. A model is considered
  /// Agent-capable only when it returns a structured `tool_calls` entry; plain
  /// text claiming that it called a tool does not pass the probe.
  static Future<AgentModelCapabilities> probeAgentCapabilities(
    AIServiceProviderConfig config, {
    bool probeStreaming = false,
    String? logTag,
    @visibleForTesting Dio? client,
    Dio? dioOverride,
  }) async {
    if (config.isLegacyUnavailable) {
      return AgentModelCapabilities(
        text: AgentCapabilitySupport.unsupported,
        nativeToolCalls: AgentCapabilitySupport.unsupported,
        detail: _unavailableProviderException().message,
      );
    }
    if (config.isOnDevice) {
      final ready = await AIProviderManager.isOnDeviceReady(
          AICapabilityType.text,
          modelId: config.textModel);
      final support = ready
          ? AgentCapabilitySupport.supported
          : AgentCapabilitySupport.unknown;
      return AgentModelCapabilities(
        text: support,
        nativeToolCalls: support,
        streaming: support,
      );
    }
    if (!config.isValid || !config.supportsText) {
      return AgentModelCapabilities(
        text: config.supportsText
            ? AgentCapabilitySupport.unknown
            : AgentCapabilitySupport.unsupported,
        nativeToolCalls: AgentCapabilitySupport.unsupported,
        detail: config.isValid ? '未配置文本模型' : '未配置 API Key',
      );
    }

    final injectedClient = dioOverride ?? client;
    final ownsDio = injectedClient == null;
    final dio = injectedClient ?? createDio(config);
    final modelId = config.modelIdForScene(AICapabilityType.chat);

    const probeName = 'beecount_agent_capability_probe';
    const tools = <Map<String, Object?>>[
      {
        'type': 'function',
        'function': {
          'name': probeName,
          'description': '用于检查模型是否支持结构化原生工具调用，不访问任何用户数据。',
          'parameters': {
            'type': 'object',
            'properties': {
              'value': {
                'type': 'string',
                'enum': ['ok']
              },
            },
            'required': ['value'],
            'additionalProperties': false,
          },
        },
      },
    ];
    const messages = <Map<String, Object?>>[
      {
        'role': 'user',
        'content':
            '请调用 beecount_agent_capability_probe，参数 value 必须是 ok。不要输出普通文本。',
      },
    ];
    final base = <String, Object?>{
      'model': modelId,
      'messages': messages,
      'tools': tools,
      'temperature': 0,
      'stream': false,
    };

    try {
      var forced = AgentCapabilitySupport.unknown;
      Map<String, dynamic>? response;
      Object? forcedError;
      try {
        response = await _postToolCompletion(
          dio,
          {
            ...base,
            'tool_choice': {
              'type': 'function',
              'function': {'name': probeName},
            },
          },
          retryWithoutToolChoice: false,
        );
        forced = _hasToolCall(response, probeName)
            ? AgentCapabilitySupport.supported
            : AgentCapabilitySupport.unknown;
      } on Object catch (error) {
        forcedError = error;
        forced = AgentCapabilitySupport.unsupported;
      }

      if (response == null || !_hasToolCall(response, probeName)) {
        try {
          response = await _postToolCompletion(
            dio,
            {...base, 'tool_choice': 'auto'},
          );
        } on DioException catch (error) {
          final exception = _toolRequestException(error);
          final support = exception.code == AIExceptionCode.nativeToolsUnsupported
              ? AgentCapabilitySupport.unsupported
              : AgentCapabilitySupport.unknown;
          logger.warning(logTag ?? 'AgentCapability', '原生工具能力探测失败', {
            'provider': config.name,
            'model': modelId,
            'code': exception.code.name,
          });
          return AgentModelCapabilities(
            text: AgentCapabilitySupport.supported,
            nativeToolCalls: support,
            forcedToolChoice: forced,
            detail: support == AgentCapabilitySupport.unsupported
                ? '普通文本对话可用，但模型或接口不支持原生工具调用（tool calls/function calling）。'
                : '普通文本对话可用，但暂时无法确认原生工具能力：${exception.message}',
          );
        } on Object catch (error) {
          return AgentModelCapabilities(
            text: AgentCapabilitySupport.supported,
            nativeToolCalls: AgentCapabilitySupport.unknown,
            forcedToolChoice: forced,
            detail: '普通文本对话可用，但${userFacingError(error, prefix: '工具能力探测失败')}',
          );
        }
      }

      if (!_hasToolCall(response, probeName)) {
        return AgentModelCapabilities(
          text: AgentCapabilitySupport.supported,
          nativeToolCalls: AgentCapabilitySupport.unsupported,
          forcedToolChoice: forced,
          detail: '普通文本对话可用，但模型没有返回结构化 tool_calls，无法可靠读取或操作账本。',
          metadata: {
            if (forcedError != null) 'forcedToolChoiceError': 'unsupported',
          },
        );
      }

      var streaming = AgentCapabilitySupport.unknown;
      if (probeStreaming) {
        final streamingPayload = <String, Object?>{
          ...base,
          'stream': true,
          'tool_choice': 'auto',
        }..remove('temperature');
        streaming = await _probeToolStreaming(dio, streamingPayload);
      }
      final detail = streaming == AgentCapabilitySupport.unsupported
          ? '原生工具调用可用；服务商不支持 SSE 工具流，运行时会自动使用非流式兼容模式。'
          : '原生工具调用可用。';
      return AgentModelCapabilities(
        text: AgentCapabilitySupport.supported,
        nativeToolCalls: AgentCapabilitySupport.supported,
        streaming: streaming,
        forcedToolChoice: forced,
        detail: detail,
      );
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static bool _hasToolCall(Map<String, dynamic>? response, String name) {
    final choices = response?['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      return false;
    }
    final message = (choices.first as Map)['message'];
    if (message is! Map || message['tool_calls'] is! List) return false;
    for (final call in (message['tool_calls'] as List).whereType<Map>()) {
      final function = call['function'];
      if (function is Map && function['name'] == name) return true;
    }
    return false;
  }

  static Future<AgentCapabilitySupport> _probeToolStreaming(
    Dio dio,
    Map<String, Object?> payload,
  ) async {
    try {
      final response = await dio.post<ResponseBody>(
        '/chat/completions',
        data: payload,
        options: Options(responseType: ResponseType.stream),
      );
      final body = response.data;
      if (body == null) return AgentCapabilitySupport.unknown;
      final contentType =
          response.headers.value(Headers.contentTypeHeader)?.toLowerCase() ??
              '';
      // Drain the small synthetic response so the connection can be reused.
      await body.stream.drain<void>();
      return contentType.contains('text/event-stream')
          ? AgentCapabilitySupport.supported
          : AgentCapabilitySupport.unsupported;
    } on DioException catch (error) {
      await OpenAIException.decodeStreamErrorResponse(error);
      return _mayRejectStreaming(error)
          ? AgentCapabilitySupport.unsupported
          : AgentCapabilitySupport.unknown;
    }
  }

  /// 验证图片理解能力
  static Future<(bool success, String? error)> validateVisionCapability(
    AIServiceProviderConfig config, {
    String? logTag,
    Dio? dioOverride,
  }) async {
    if (config.isOnDevice) {
      try {
        await OnDeviceVision.forModel(OnDeviceModel.require(config.visionModel))
            .test();
        return (true, null);
      } on LocalInferenceError catch (error) {
        return (
          false,
          _localException(error, capability: AICapabilityType.vision).message
        );
      }
    }
    if (config.isLegacyUnavailable) {
      return (false, _unavailableProviderException().message);
    }

    final tag = logTag ?? 'AIFactory';
    logger.info(tag, '验证视觉能力: ${config.name}');
    logger.debug(tag, '  Base URL: ${config.baseUrl}');
    logger.debug(tag, '  模型: ${config.visionModel}');

    if (!config.isValid) {
      return (false, resolveAppLocalizations(null).aiProviderNoApiKey);
    }

    if (!config.supportsVision) {
      return (false, resolveAppLocalizations(null).aiProviderNoVisionModel);
    }

    try {
      final testImage = await _createTempFile(
        'bee_test_image',
        'jpg',
        _createTestImage(),
      );

      try {
        final String response;
        if (config.protocol == AIProviderProtocol.zhipu && dioOverride == null) {
          response = await _visionZhipu(config, testImage, '描述这张图片');
        } else {
          response = await _visionStandard(
            config,
            testImage,
            '描述这张图片',
            dioOverride: dioOverride,
          );
        }

        if (response.isNotEmpty) {
          logger.info(tag, '视觉能力验证成功: ${config.name}');
          return (true, null);
        } else {
          return (false, resolveAppLocalizations(null).aiProviderEmptyResponse);
        }
      } finally {
        await _safeDelete(testImage);
      }
    } on AIException catch (e) {
      logger.warning(tag, '视觉能力验证失败: ${e.code.name}');
      return (false, e.message);
    } catch (e, st) {
      logger.error(tag, '视觉能力验证异常', e, st);
      return (false, userFacingError(e));
    }
  }

  /// 验证语音转文字能力
  static Future<(bool success, String? error)> validateSpeechCapability(
    AIServiceProviderConfig config, {
    String? logTag,
    Dio? dioOverride,
  }) async {
    if (config.isOnDevice) {
      try {
        await OnDeviceModel.testSpeech();
        return (true, null);
      } on LocalInferenceError catch (error) {
        return (
          false,
          _localException(error, capability: AICapabilityType.speech).message
        );
      }
    }
    if (config.isLegacyUnavailable) {
      return (false, _unavailableProviderException().message);
    }

    final tag = logTag ?? 'AIFactory';
    logger.info(tag, '验证语音能力: ${config.name}');
    logger.debug(tag, '  Base URL: ${config.baseUrl}');
    logger.debug(tag, '  模型: ${config.audioModel}');

    if (!config.isValid) {
      return (false, resolveAppLocalizations(null).aiProviderNoApiKey);
    }

    if (!config.supportsSpeech) {
      return (false, resolveAppLocalizations(null).aiProviderNoSpeechModel);
    }

    try {
      final testAudio = await _createTempFile(
        'bee_test_audio',
        'wav',
        _createMinimalWav(),
      );

      try {
        if (config.protocol == AIProviderProtocol.zhipu && dioOverride == null) {
          await _speechToTextZhipu(config, testAudio);
        } else {
          await _speechToTextStandard(
            config,
            testAudio,
            dioOverride: dioOverride,
          );
        }

        // 静音音频返回空字符串也算成功
        logger.info(tag, '语音能力验证成功: ${config.name}');
        return (true, null);
      } finally {
        await _safeDelete(testAudio);
      }
    } on AIException catch (e) {
      logger.warning(tag, '语音能力验证失败: ${e.code.name}');
      return (false, e.message);
    } catch (e, st) {
      logger.error(tag, '语音能力验证异常', e, st);
      return (false, userFacingError(e));
    }
  }

  static Future<File> _createTempFile(
    String prefix,
    String extension,
    List<int> bytes,
  ) async {
    final tempDir = Directory.systemTemp;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final file = File('${tempDir.path}/${prefix}_$stamp.$extension');
    await file.writeAsBytes(bytes);
    return file;
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on Object {
      // Best-effort cleanup of synthetic temp files.
    }
  }

  /// 创建测试用的 JPEG 图片（64x64 像素红色方块）
  /// 这是一个有效的 JPEG 文件，base64 解码后可直接使用
  /// GLM VL 模型要求图片尺寸至少 28x28 像素
  static List<int> _createTestImage() {
    const base64Jpeg =
        '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAUDBAQEAwUEBAQFBQUGBwwIBwcHBw8LCwkM'
        'EQ8SEhEPERETFhwXExQaFRERGCEYGh0dHx8fExciJCIeJBweHx7/2wBDAQUFBQcGBw4I'
        'CA4eFBEUHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4e'
        'Hh4eHh7/wAARCABAAEADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQF'
        'BgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEI'
        'I0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNk'
        'ZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLD'
        'xMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEB'
        'AQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJB'
        'UQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZH'
        'SElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaan'
        'qKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oA'
        'DAMBAAIRAxEAPwDyyiiivzo/ssKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiig'
        'AooooAKKKKACiiigAooooAKKKKACiiigAooooA//2Q==';
    return base64Decode(base64Jpeg);
  }

  /// 创建最小的 WAV 音频（1秒静音）
  static List<int> _createMinimalWav() {
    const sampleRate = 8000;
    const numSamples = sampleRate; // 1秒
    const dataSize = numSamples * 2; // 16-bit = 2 bytes per sample
    const fileSize = 36 + dataSize;

    final buffer = <int>[];

    // RIFF header
    buffer.addAll([0x52, 0x49, 0x46, 0x46]); // "RIFF"
    buffer.addAll(_intToBytes(fileSize, 4)); // file size - 8
    buffer.addAll([0x57, 0x41, 0x56, 0x45]); // "WAVE"

    // fmt chunk
    buffer.addAll([0x66, 0x6D, 0x74, 0x20]); // "fmt "
    buffer.addAll(_intToBytes(16, 4)); // chunk size
    buffer.addAll(_intToBytes(1, 2)); // audio format (PCM)
    buffer.addAll(_intToBytes(1, 2)); // num channels
    buffer.addAll(_intToBytes(sampleRate, 4)); // sample rate
    buffer.addAll(_intToBytes(sampleRate * 2, 4)); // byte rate
    buffer.addAll(_intToBytes(2, 2)); // block align
    buffer.addAll(_intToBytes(16, 2)); // bits per sample

    // data chunk
    buffer.addAll([0x64, 0x61, 0x74, 0x61]); // "data"
    buffer.addAll(_intToBytes(dataSize, 4)); // data size

    for (var i = 0; i < numSamples; i++) {
      buffer.addAll([0x00, 0x00]); // 16-bit silence
    }

    return buffer;
  }

  /// 整数转字节数组（小端序）
  static List<int> _intToBytes(int value, int length) {
    final result = <int>[];
    for (var i = 0; i < length; i++) {
      result.add((value >> (i * 8)) & 0xFF);
    }
    return result;
  }

  // ============================================================
  // 智谱 GLM 专有视觉/语音实现（仅按 protocol == AIProviderProtocol.zhipu 分派）
  // ============================================================

  static Future<String> _visionZhipu(
    AIServiceProviderConfig config,
    File image,
    String prompt,
  ) async {
    final provider = ZhipuGLMProvider(
      apiKey: config.apiKey,
      model: config.visionModel,
      imageFile: image,
      temperature: 0.3,
      // 视觉模型处理大图更慢，给 120s 避免误超时
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 120),
    );

    final task = _SimpleTask(prompt);
    final result = await provider.execute(task);

    if (!result.success) {
      logger.warning('AIFactory', '智谱GLM视觉调用失败: ${result.error}');
      final code = classifyProviderError(null, result.error);
      throw AIException(
        localizedErrorMessage(_categoryForExceptionCode(code)),
        code: code,
      );
    }

    return result.data!;
  }

  static Future<String> _speechToTextZhipu(
    AIServiceProviderConfig config,
    File audio,
  ) async {
    final provider = ZhipuGLMProvider(
      apiKey: config.apiKey,
      model: config.audioModel,
      audioFile: audio,
      // 语音需上传音频文件，给更长的发送和接收超时
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 120),
    );

    final task = _SimpleTask('请将语音内容转换为文字，只返回识别的文字内容，不要添加任何解释或标点修饰。');
    final result = await provider.execute(task);

    if (!result.success) {
      logger.warning('AIFactory', '智谱GLM语音识别失败: ${result.error}');
      final code = classifyProviderError(null, result.error);
      throw AIException(
        localizedErrorMessage(_categoryForExceptionCode(code)),
        code: code,
      );
    }

    return result.data!.trim();
  }

  // ============================================================
  // 标准聊天 / 视觉 / 语音 HTTP 实现
  // ============================================================

  // 结构上必须保留的键;其余可选键(temperature / thinking / enable_thinking /
  // reasoning_effort / max_tokens / tool_choice 等)被上游 400/422 拒绝时可摘掉重发。
  static const _requiredChatKeys = {'model', 'messages', 'stream'};
  static const _maxParamStrips = 4;

  /// 上游因「参数不合法」报 400/422 时,返回它点名的那个可丢键(候选只来自我们发出去的键)。
  ///
  /// 推理模型锁 temperature 或不接受思考控制参数(`thinking` / `enable_thinking` /
  /// `reasoning_effort`)时，可自动摘除对应可选键并重试。
  @visibleForTesting
  static String? rejectedChatParam(
    Map<String, dynamic> payload,
    int? statusCode,
    String errorBody,
  ) {
    if (statusCode != 400 && statusCode != 422) return null;
    final low = errorBody.toLowerCase();
    // Sort longer keys first so `enable_thinking` and `reasoning_effort` match
    // before shorter substrings like `thinking`.
    final candidateKeys = payload.keys
        .where((key) => !_requiredChatKeys.contains(key))
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final key in candidateKeys) {
      if (low.contains(key.toLowerCase())) {
        return key;
      }
    }

    // Fallback aliases for thinking/reasoning control parameters when providers
    // phrase the rejection in human text instead of echoing exact snake_case.
    if (payload.containsKey('reasoning_effort') &&
        low.contains('reasoning effort')) {
      return 'reasoning_effort';
    }
    if (payload.containsKey('enable_thinking') &&
        (low.contains('enable thinking') || low.contains('thinking'))) {
      return 'enable_thinking';
    }
    if (payload.containsKey('thinking') &&
        (low.contains('thinking') || low.contains('reasoning'))) {
      return 'thinking';
    }
    return null;
  }

  /// POST /chat/completions;被某个可选参数拒就摘掉重发,最多 [_maxParamStrips] 次。
  static Future<Response<dynamic>> _postChatCompletions(
    Dio dio,
    Map<String, dynamic> body, {
    Duration? receiveTimeout,
  }) async {
    var payload = Map<String, dynamic>.of(body);
    for (var attempt = 0;; attempt++) {
      try {
        return await dio.post(
          '/chat/completions',
          data: payload,
          options: receiveTimeout != null
              ? Options(receiveTimeout: receiveTimeout)
              : null,
        );
      } on DioException catch (e) {
        final param = rejectedChatParam(
          payload,
          e.response?.statusCode,
          e.response?.data?.toString() ?? '',
        );
        if (param == null || param == 'tools' || attempt >= _maxParamStrips) {
          rethrow;
        }
        logger.warning('AIFactory', '上游拒绝参数 $param，去掉重发');
        payload = Map<String, dynamic>.of(payload)..remove(param);
      }
    }
  }

  static Future<String> _chatStandard(
    AIServiceProviderConfig config,
    String prompt,
    String? systemPrompt,
    double temperature, {
    String? modelId,
    AgentThinkingMode thinkingMode = AgentThinkingMode.followModel,
    AIThinkingEffort thinkingEffort = AIThinkingEffort.high,
    int? maxOutputTokens,
    Duration? receiveTimeout,
    Dio? dioOverride,
  }) async {
    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        createDio(
          config,
          receiveTimeout: receiveTimeout,
        );
    final effectiveModel =
        (modelId != null && modelId.trim().isNotEmpty)
            ? modelId.trim()
            : config.modelIdForScene(AICapabilityType.text);

    final messages = <Map<String, dynamic>>[];
    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({'role': 'system', 'content': systemPrompt});
    }
    messages.add({'role': 'user', 'content': prompt});

    final payload = <String, dynamic>{
      'model': effectiveModel,
      'messages': messages,
      'temperature': temperature,
      if (maxOutputTokens != null) 'max_tokens': maxOutputTokens,
      ...buildThinkingParams(
        config,
        modelId: effectiveModel,
        mode: thinkingMode,
        effort: thinkingEffort,
      ),
    };

    logger.debug('AIFactory', '请求: ${_effectiveBaseUrl(config)}/chat/completions');

    try {
      final response = await _postChatCompletions(
        dio,
        payload,
        receiveTimeout: receiveTimeout,
      );
      return _extractChatContent(response, capability: '文本');
    } on DioException catch (e) {
      throw _dioToAIException(e);
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Future<String> _visionStandard(
    AIServiceProviderConfig config,
    File image,
    String prompt, {
    Dio? dioOverride,
  }) async {
    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        createDio(
          config,
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
        );

    final imageBytes = await image.readAsBytes();
    final base64Image = base64Encode(imageBytes);

    logger.debug('AIFactory', '请求: ${_effectiveBaseUrl(config)}/chat/completions');

    try {
      final response = await dio.post(
        '/chat/completions',
        data: {
          'model': config.visionModel,
          'messages': [
            {
              'role': 'user',
              'content': [
                {'type': 'text', 'text': prompt},
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/jpeg;base64,$base64Image',
                  },
                },
              ],
            },
          ],
        },
      );

      return _extractChatContent(response, capability: '视觉');
    } on DioException catch (e) {
      throw _dioToAIException(e);
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Future<String> _speechToTextStandard(
    AIServiceProviderConfig config,
    File audio, {
    Dio? dioOverride,
  }) async {
    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        createDio(
          config,
          receiveTimeout: const Duration(seconds: 120),
          sendTimeout: const Duration(seconds: 120),
        );

    logger.debug(
        'AIFactory', '请求: ${_effectiveBaseUrl(config)}/audio/transcriptions');

    // 只发送必需参数，兼容硅基流动等服务商
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        audio.path,
        filename: audio.path.split('/').last,
      ),
      'model': config.audioModel,
    });

    try {
      final response = await dio.post(
        '/audio/transcriptions',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      final data = _responseData(response, capability: '语音');
      final text = data['text'];
      if (text is! String) {
        throw AIException(
          '服务商返回了无法识别的语音响应（缺少 text）',
          code: AIExceptionCode.invalidResponse,
        );
      }
      return text.trim();
    } on DioException catch (e) {
      throw _dioToAIException(e);
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  static Map<String, dynamic> _responseData(
    Response<dynamic> response, {
    required String capability,
  }) {
    final rawData = response.data;
    if (rawData is! Map) {
      throw AIException(
        '服务商返回了无法识别的$capability响应（不是 JSON 对象）',
        code: AIExceptionCode.invalidResponse,
      );
    }
    final data = Map<String, dynamic>.from(rawData);
    if (data['error'] != null) {
      logger.warning(
        'AIFactory',
        'HTTP ${response.statusCode} 响应内嵌错误 ($capability)',
      );
      final code = classifyProviderError(response.statusCode, data);
      final category = _categoryForExceptionCode(code);
      throw AIException(
        localizedErrorMessage(category),
        code: code,
      );
    }
    return data;
  }

  static String _extractChatContent(
    Response<dynamic> response, {
    required String capability,
  }) {
    final data = _responseData(response, capability: capability);
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty || choices.first is! Map) {
      throw AIException(
        '服务商返回了无法识别的$capability响应（缺少 choices）',
        code: AIExceptionCode.invalidResponse,
      );
    }
    final message = (choices.first as Map)['message'];
    if (message is! Map || message['content'] is! String) {
      throw AIException(
        '服务商返回了无法识别的$capability响应（缺少消息内容）',
        code: AIExceptionCode.invalidResponse,
      );
    }
    return message['content'] as String;
  }

  static void _logDioError(DioException e, {String? logTag}) {
    final tag = logTag ?? 'AIFactory';
    final statusCode = e.response?.statusCode;
    final uri = e.requestOptions.uri;
    logger.warning(
      tag,
      'HTTP错误: status=$statusCode, type=${e.type.name}, host=${uri.host}, path=${uri.path}',
    );
  }

  static AIException _dioToAIException(
    DioException e, {
    String? logTag,
    bool toolRequest = false,
  }) {
    _logDioError(e, logTag: logTag);

    if (_isDioTimeout(e) || e.error is TimeoutException) {
      return AIException(
        localizedErrorMessage(AIErrorCategory.networkTimeout),
        code: AIExceptionCode.networkTimeout,
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.badCertificate) {
      return AIException(
        localizedErrorMessage(AIErrorCategory.networkError),
        code: AIExceptionCode.networkError,
      );
    }
    if (e.response != null) {
      final code = classifyProviderError(
        e.response?.statusCode,
        e.response?.data,
        toolRequest: toolRequest,
      );
      final category = _categoryForExceptionCode(code);
      return AIException(
        localizedErrorMessage(category),
        code: code,
      );
    }
    return AIException(
      localizedErrorMessage(AIErrorCategory.networkError),
      code: AIExceptionCode.networkError,
    );
  }
}

enum AIExceptionCode {
  unknown,
  nativeToolsUnsupported,
  streamingUnsupported,
  invalidResponse,
  unauthorized,
  authFailed,
  quotaExceeded,
  rateLimited,
  networkTimeout,
  networkError,
  modelNotFound,
  serverError,
  modelListUnsupported,
  providerUnavailable,
  cloudConsentRequired,
  localModelUnavailable,
  localContextTooLong,
  localModelTimedOut,
  localModelFailed,
}

/// AI 异常
class AIException implements Exception {
  final String message;
  final AIExceptionCode code;

  AIException(this.message, {this.code = AIExceptionCode.unknown});

  @override
  String toString() => message;
}

/// 简单任务
class _SimpleTask extends AITask<String, String> {
  final String prompt;

  _SimpleTask(this.prompt);

  @override
  String get taskType => 'chat';

  @override
  String get input => prompt;

  @override
  Map<String, dynamic> toJson() => {
        'task_type': taskType,
        'prompt': prompt,
      };
}
