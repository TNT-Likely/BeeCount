import 'dart:async';
import 'dart:convert';

import 'native_tool_protocol.dart';

/// Stateful OpenAI-compatible transport. The host injects its actual HTTP/SSE
/// stream and tool schemas; this package only aggregates protocol fragments.
final class OpenAiCompatibleNativeToolTransport
    implements AgentNativeToolTransport, AgentNativeToolRunFinalizer {
  OpenAiCompatibleNativeToolTransport({
    required AgentNativeToolStream toolStream,
    required List<AgentNativeToolDefinition> toolDefinitions,
    required this.systemPrompt,
    this.logSink,
    this.isUnsupportedError,
  })  : _toolStream = toolStream,
        _toolDefinitions = List.unmodifiable(toolDefinitions);

  final AgentNativeToolStream _toolStream;
  final List<AgentNativeToolDefinition> _toolDefinitions;
  final String systemPrompt;
  final AgentNativeLogSink? logSink;
  final AgentNativeUnsupportedErrorClassifier? isUnsupportedError;
  final Map<String, List<Map<String, dynamic>>> _sessions = {};
  final Map<String, _ActiveNativeToolStream> _activeStreams = {};

  @override
  void disposeRun(String runId) {
    _sessions.remove(runId);
    final activeStream = _activeStreams.remove(runId);
    activeStream?.cancel();
  }

  @override
  Future<AgentNativeModelResponse> complete(
    AgentNativeToolRequest request, {
    AgentNativeEventSink? onEvent,
  }) async {
    final visibleDefinitions = _visibleDefinitions(request);
    logSink?.call('turnStarted', {
      'runId': request.runId,
      'toolResultCount': request.toolResults.length,
      'allowToolCalls': request.allowToolCalls,
      'toolDefinitions': visibleDefinitions
          .where((_) => request.allowToolCalls)
          .map(
            (definition) => {
              'name': definition.name,
              'description': definition.description,
              'parameters': definition.parameters,
            },
          )
          .toList(),
      if (request.toolResults.isNotEmpty)
        'toolResults': request.toolResults
            .map(
              (result) => {
                'toolCallId': result.toolCallId,
                'content': result.content,
              },
            )
            .toList(),
    });
    final messages = _sessions.putIfAbsent(
      request.runId,
      () => [
        {'role': 'system', 'content': systemPrompt},
        {'role': 'user', 'content': request.userPrompt},
      ],
    );
    for (final result in request.toolResults) {
      messages.add({
        'role': 'tool',
        'tool_call_id': result.toolCallId,
        'content': result.content,
      });
    }
    if (!request.allowToolCalls) {
      // Some providers (notably DeepSeek-compatible gateways) may emit their
      // proprietary textual tool markup when the catalog is absent. Make the
      // finalization contract explicit in the message stream so that the
      // provider returns a user-facing answer instead of raw DSML/XML tags.
      messages.add({
        'role': 'user',
        'content':
            '请基于以上工具结果直接给出当前用户的最终答复。此回合不允许调用工具，不得输出任何工具调用标记（包括 <｜DSML｜...> 等内部格式）。只输出自然语言答复，不要复述工具参数。',
      });
    }
    try {
      var response = await _completeStream(
        runId: request.runId,
        messages: messages,
        tools: request.allowToolCalls
            ? visibleDefinitions.map((item) => item.toOpenAiSchema()).toList()
            : const [],
        emitTextDeltas: request.allowToolCalls,
        logTag: 'AgentNativeTools',
        onEvent: onEvent,
        onProgress: request.onProgress,
      );
      if (!request.allowToolCalls &&
          response is AgentNativeFinalTextResponse &&
          _containsToolMarkup(response.text)) {
        logSink?.call('invalidFinalText', {
          'runId': request.runId,
          'reason': 'tool_markup_in_final_text',
          'textLength': response.text.length,
        });
        // A few gateways ignore tool_choice=none after a tool turn and emit
        // their internal DSML syntax as ordinary content. Retry once with a
        // stronger instruction; never stream the malformed text to the UI.
        messages.add({
          'role': 'user',
          'content':
              '上一条输出违反协议。请不要调用工具，也不要输出任何 XML、DSML 或工具标记；只根据已有工具结果返回简短的自然语言答复。',
        });
        response = await _completeStream(
          runId: request.runId,
          messages: messages,
          tools: const [],
          emitTextDeltas: false,
          logTag: 'AgentNativeTools',
          onEvent: onEvent,
          onProgress: request.onProgress,
        );
        if (response is AgentNativeFinalTextResponse &&
            _containsToolMarkup(response.text)) {
          logSink?.call('invalidFinalText', {
            'runId': request.runId,
            'reason': 'tool_markup_in_final_text_after_retry',
            'textLength': response.text.length,
          });
          response = const AgentNativeFinalTextResponse('');
        }
      }
      if (response is AgentNativeFinalTextResponse) {
        logSink?.call('finalText', {
          'runId': request.runId,
          'textLength': response.text.length,
          'text': response.text,
        });
        if (identical(_sessions[request.runId], messages)) {
          _sessions.remove(request.runId);
        }
      } else if (response is AgentNativeToolCallsResponse) {
        logSink?.call('toolCalls', {
          'runId': request.runId,
          'toolCount': response.calls.length,
          'toolCalls': response.calls
              .map(
                (call) => {
                  'id': call.id,
                  'name': call.name,
                  'arguments': call.arguments,
                },
              )
              .toList(),
        });
      }
      logSink?.call('turnFinished', {
        'runId': request.runId,
        'responseType': response.runtimeType.toString(),
      });
      return response;
    } on Object catch (error) {
      if (identical(_sessions[request.runId], messages)) {
        _sessions.remove(request.runId);
      }
      logSink?.call('turnFailed', {
        'runId': request.runId,
        'error': error.toString(),
      });
      if (isUnsupportedError?.call(error) ?? false) {
        throw const AgentNativeToolUnsupportedException();
      }
      rethrow;
    }
  }

  List<AgentNativeToolDefinition> _visibleDefinitions(
    AgentNativeToolRequest request,
  ) {
    if (!request.allowToolCalls) return const [];
    final available = request.availableToolNames;
    if (available == null) return _toolDefinitions;
    return [
      for (final definition in _toolDefinitions)
        if (available.contains(definition.name)) definition,
    ];
  }

  Future<AgentNativeModelResponse> _completeStream({
    required String runId,
    required List<Map<String, dynamic>> messages,
    required List<Map<String, dynamic>> tools,
    required bool emitTextDeltas,
    required String logTag,
    AgentNativeEventSink? onEvent,
    void Function()? onProgress,
  }) {
    final text = StringBuffer();
    final reasoningContent = StringBuffer();
    final calls = <int, _StreamToolCall>{};
    final response = Completer<AgentNativeModelResponse>();
    StreamSubscription<Map<String, dynamic>>? subscription;
    var reportedThinking = false;
    var reportedGenerating = false;

    AgentNativeModelResponse buildResponse() {
      if (calls.isNotEmpty) {
        final toolCalls = calls.entries.toList()
          ..sort((left, right) => left.key.compareTo(right.key));
        final rawCalls = toolCalls.map((entry) => entry.value.toRaw()).toList();
        final capturedReasoning = reasoningContent.toString();
        messages.add({
          'role': 'assistant',
          'content': null,
          // DeepSeek-compatible thinking + multi-turn tool protocols require
          // echoing reasoning_content back on in-flight assistant tool-call
          // turns within the same run. It lives strictly in memory in
          // `_sessions[runId]` and is never emitted to UI or persisted.
          if (capturedReasoning.trim().isNotEmpty)
            'reasoning_content': capturedReasoning,
          'tool_calls': rawCalls,
        });
        return AgentNativeModelResponse.toolCalls(
          rawCalls.map(_toToolCall).toList(),
        );
      }
      return AgentNativeModelResponse.finalText(text.toString());
    }

    void stopListening() {
      if (identical(_activeStreams[runId]?.response, response)) {
        _activeStreams.remove(runId);
      }
      final activeSubscription = subscription;
      if (activeSubscription != null) {
        unawaited(activeSubscription.cancel());
      }
    }

    void fail(Object error, StackTrace stackTrace) {
      if (response.isCompleted) return;
      stopListening();
      response.completeError(error, stackTrace);
    }

    void finish() {
      if (response.isCompleted) return;
      try {
        final value = buildResponse();
        stopListening();
        response.complete(value);
      } on Object catch (error, stackTrace) {
        fail(error, stackTrace);
      }
    }

    void consume(Map<String, dynamic> chunk) {
      if (response.isCompleted) return;
      final choices = chunk['choices'];
      if (choices is! List || choices.isEmpty || choices.first is! Map) {
        return;
      }
      final choice = choices.first as Map;
      final delta = choice['delta'];
      if (delta is Map) {
        // Only report observed provider activity to the host, never forward or
        // persist private reasoning. Retain `reasoning_content` strictly in
        // memory for the current run's assistant tool-call message history.
        final rawReasoningContent = delta['reasoning_content'];
        final rawReasoning = delta['reasoning'];
        if (rawReasoningContent is String && rawReasoningContent.isNotEmpty) {
          reasoningContent.write(rawReasoningContent);
        }
        final hasReasoning = [rawReasoningContent, rawReasoning]
            .any((value) => value is String && value.trim().isNotEmpty);
        var hasProgress = hasReasoning;
        if (!reportedThinking && !reportedGenerating && hasReasoning) {
          reportedThinking = true;
          onEvent?.call(
              const AgentNativeModelActivity(AgentNativeModelPhase.thinking));
        }
        final content = delta['content'];
        if (content is String && content.isNotEmpty) {
          hasProgress |= content.trim().isNotEmpty;
          if (!reportedGenerating) {
            reportedGenerating = true;
            onEvent?.call(const AgentNativeModelActivity(
                AgentNativeModelPhase.generating));
          }
          text.write(content);
          if (emitTextDeltas) onEvent?.call(AgentNativeTextDelta(content));
        }
        final rawCalls = delta['tool_calls'];
        if (rawCalls is List) {
          for (final raw in rawCalls.whereType<Map>()) {
            final index =
                raw['index'] is num ? (raw['index'] as num).toInt() : 0;
            final call = calls.putIfAbsent(index, _StreamToolCall.new);
            if (raw['id'] case final String id when id.isNotEmpty) {
              hasProgress |= call.id != id;
              call.id = id;
            }
            final function = raw['function'];
            if (function is Map) {
              if (function['name'] case final String name
                  when name.isNotEmpty) {
                hasProgress |= call.name != name;
                call.name = name;
              }
              if (function['arguments'] case final String arguments) {
                hasProgress |= arguments.trim().isNotEmpty;
                call.arguments.write(arguments);
              }
            }
          }
        }
        if (hasProgress) onProgress?.call();
      }
      // Some OpenAI-compatible providers send a terminal choice but keep the
      // HTTP stream open (or omit [DONE]). The response is complete once the
      // non-null finish_reason arrives, so do not turn an already-rendered
      // response into a false timeout while waiting for connection teardown.
      final finishReason = choice['finish_reason'];
      if (finishReason is String && finishReason.isNotEmpty) finish();
    }

    onEvent?.call(
        const AgentNativeModelActivity(AgentNativeModelPhase.awaitingResponse));
    if (!identical(_sessions[runId], messages)) {
      throw const AgentNativeToolRunCancelledException();
    }
    subscription = _toolStream(
      messages: messages,
      tools: tools,
      logTag: logTag,
    ).listen(
      (chunk) {
        try {
          consume(chunk);
        } on Object catch (error, stackTrace) {
          fail(error, stackTrace);
        }
      },
      onError: (Object error, StackTrace stackTrace) => fail(error, stackTrace),
      onDone: finish,
      cancelOnError: true,
    );
    if (response.isCompleted) {
      unawaited(subscription.cancel());
    } else {
      final active = _ActiveNativeToolStream(
        subscription: subscription,
        response: response,
      );
      if (identical(_sessions[runId], messages)) {
        _activeStreams[runId] = active;
      } else {
        active.cancel();
      }
    }
    return response.future;
  }

  bool _containsToolMarkup(String text) =>
      text.contains('<｜DSML｜tool_calls>') ||
      text.contains('<｜DSML｜invoke') ||
      text.contains('<|DSML|tool_calls>') ||
      text.contains('<|DSML|invoke');

  AgentNativeToolCall _toToolCall(Map raw) {
    final function = Map<String, dynamic>.from(raw['function'] as Map);
    final rawArguments = function['arguments'] as String? ?? '{}';
    final decoded = jsonDecode(rawArguments);
    if (decoded is! Map) {
      throw const AgentNativeProtocolException('tool_arguments_must_be_object');
    }
    return AgentNativeToolCall(
      id: raw['id'] as String,
      name: function['name'] as String,
      arguments: Map<String, Object?>.from(decoded),
    );
  }
}

final class _ActiveNativeToolStream {
  const _ActiveNativeToolStream({
    required this.subscription,
    required this.response,
  });

  final StreamSubscription<Map<String, dynamic>> subscription;
  final Completer<AgentNativeModelResponse> response;

  void cancel() {
    unawaited(subscription.cancel());
    if (!response.isCompleted) {
      response.completeError(const AgentNativeToolRunCancelledException());
    }
  }
}

final class _StreamToolCall {
  String? id;
  String? name;
  final StringBuffer arguments = StringBuffer();

  Map<String, dynamic> toRaw() {
    if (id == null || name == null) {
      throw const AgentNativeProtocolException('incomplete_tool_call');
    }
    return {
      'id': id,
      'type': 'function',
      'function': {'name': name, 'arguments': arguments.toString()},
    };
  }
}
