import 'package:agentcore/agentcore.dart' as core;

import '../../ai/providers/ai_provider_factory.dart';
import '../../ai/providers/ai_provider_manager.dart';
import '../../services/system/logger_service.dart';
import '../../utils/app_localizations_resolver.dart';
import 'agent_prompt_builder.dart';
import '../tools/local_agent_tool_catalog.dart';

// Keep the protocol types public from the App adapter so existing consumers do
// not need to know whether a model is provided by BeeCount or agentcore.
export 'package:agentcore/agentcore.dart'
    show
        AgentNativeEventSink,
        AgentNativeFinalTextResponse,
        AgentNativeModelActivity,
        AgentNativeModelPhase,
        AgentNativeModelResponse,
        AgentNativeProtocolException,
        AgentNativeStreamEvent,
        AgentNativeTextDelta,
        AgentNativeToolCall,
        AgentNativeToolCallsResponse,
        AgentNativeToolDefinition,
        AgentNativeToolRequest,
        AgentNativeToolResult,
        AgentNativeToolStream,
        AgentNativeToolTransport,
        AgentNativeToolTimeoutException,
        AgentNativeToolUnsupportedException,
        AgentRequestNativeStreaming;

/// BeeCount's OpenAI-compatible adapter: provider stream, local schemas,
/// localized prompt, and App logging are injected here; SSE aggregation lives
/// in the pure-Dart agentcore package.
final class OpenAiCompatibleNativeToolTransport
    implements core.AgentNativeToolTransport, core.AgentNativeToolRunFinalizer {
  OpenAiCompatibleNativeToolTransport({
    core.AgentNativeToolStream? toolStream,
    List<core.AgentNativeToolDefinition>? toolDefinitions,
    String? systemPrompt,
  }) : _delegate = core.OpenAiCompatibleNativeToolTransport(
          toolStream: toolStream ??
              ({required messages, required tools, logTag}) =>
                  AIProviderFactory.chatWithToolsStream(
                    messages: messages,
                    tools: tools,
                    logTag: logTag,
                    onDeviceSystemPrompt: systemPrompt ??
                        AgentPromptBuilder.nativeOnDeviceSystemPrompt,
                  ),
          toolDefinitions: toolDefinitions ?? LocalAgentToolCatalog.definitions,
          systemPrompt: systemPrompt ?? AgentPromptBuilder.nativeSystemPrompt,
          logSink: _log,
          isUnsupportedError: (error) =>
              error is AIException &&
              error.code == AIExceptionCode.nativeToolsUnsupported,
        );

  final core.OpenAiCompatibleNativeToolTransport _delegate;

  @override
  Future<core.AgentNativeModelResponse> complete(
    core.AgentNativeToolRequest request, {
    core.AgentNativeEventSink? onEvent,
  }) =>
      _delegate.complete(request, onEvent: onEvent);

  @override
  void disposeRun(String runId) => _delegate.disposeRun(runId);

  static void _log(String event, Map<String, Object?> data) {
    switch (event) {
      case 'turnStarted':
        logger.debug('AgentNativeTools', '模型回合开始', data);
      case 'finalText':
        logger.debug('AgentNativeTools', '模型返回最终文本', data);
      case 'toolCalls':
        logger.debug('AgentNativeTools', '模型请求工具', data);
      case 'turnFinished':
        logger.debug('AgentNativeTools', '模型回合结束', data);
      case 'turnFailed':
        logger.warning('AgentNativeTools', '模型回合失败', data);
    }
  }
}

/// BeeCount composition adapter for the generic stateful model.
final class NativeToolAgentModel
    implements core.AgentModel, core.AgentRunFinalizer {
  NativeToolAgentModel({
    required core.AgentNativeToolTransport transport,
    AgentPromptBuilder promptBuilder = const AgentPromptBuilder(),
    Duration toolTurnTimeout = const Duration(seconds: 45),
    String? emptyFinalText,
  }) : _delegate = core.NativeToolAgentModel(
          transport: transport,
          promptBuilder: (request) => AIProviderManager.isOnDeviceTextRequest()
              ? promptBuilder.buildOnDevice(request)
              : promptBuilder.buildNative(request),
          ledgerScopedToolNames: _ledgerScopedTools,
          toolTurnTimeout: toolTurnTimeout,
          // 缺省按语言解析(测试可经 localeTestValue 固定),不再硬编码中文。
          emptyFinalText: emptyFinalText ??
              resolveAppLocalizations(null).agentEmptyFinalReply,
        );

  final core.NativeToolAgentModel _delegate;

  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest request) async {
    if (!AIProviderManager.isOnDeviceTextRequest()) {
      return _delegate.nextTurn(request);
    }
    final clock = Stopwatch()..start();
    logger.onDeviceAi(OnDeviceAiLogEvent.inferenceStarted);
    try {
      final turn = await _delegate.nextTurn(request);
      logger.onDeviceAi(
        turn is core.AgentToolCallsTurn
            ? OnDeviceAiLogEvent.inferenceTools
            : OnDeviceAiLogEvent.inferenceText,
        elapsed: clock.elapsed,
      );
      if (turn is core.AgentToolCallsTurn) {
        return core.AgentTurn.toolCalls([
          for (final call in turn.calls)
            _restoreRecordSource(call, request.text),
        ]);
      }
      return turn;
    } catch (error) {
      final event = switch (error) {
        core.AgentNativeToolRunCancelledException() =>
          OnDeviceAiLogEvent.inferenceCancelled,
        core.AgentNativeToolTimeoutException() =>
          OnDeviceAiLogEvent.inferenceTimedOut,
        AIException(code: AIExceptionCode.localModelUnavailable) =>
          OnDeviceAiLogEvent.inferenceUnavailable,
        AIException(code: AIExceptionCode.localContextTooLong) =>
          OnDeviceAiLogEvent.inferenceContextTooLong,
        AIException(code: AIExceptionCode.localModelTimedOut) =>
          OnDeviceAiLogEvent.inferenceTimedOut,
        _ => OnDeviceAiLogEvent.inferenceFailed,
      };
      logger.onDeviceAi(event, elapsed: clock.elapsed);
      rethrow;
    }
  }

  static final _hanSpacing =
      RegExp(r'(?<=[\u3400-\u9fff])\s+|\s+(?=[\u3400-\u9fff])');

  // Small models sometimes insert spaces between Han characters and amounts.
  // Restore the original only if the echo still matches the current message.
  static core.AgentToolCall _restoreRecordSource(
      core.AgentToolCall call, String original) {
    if (call.name != 'record_transaction_from_text' ||
        call.arguments['sourceText'] is! String) {
      return call;
    }
    final echo = call.arguments['sourceText'] as String;
    if (echo == original ||
        echo.trim().replaceAll(_hanSpacing, '') !=
            original.trim().replaceAll(_hanSpacing, '')) {
      return call;
    }
    return core.AgentToolCall(
      id: call.id,
      name: call.name,
      arguments: {...call.arguments, 'sourceText': original},
    );
  }

  @override
  void disposeRun(String runId) => _delegate.disposeRun(runId);

  static const _ledgerScopedTools = <String>{
    'query_transactions',
    'get_period_overview',
    'get_spending_trend',
    'get_category_breakdown',
    'get_budget_status',
    'get_recurring_transactions',
  };
}
