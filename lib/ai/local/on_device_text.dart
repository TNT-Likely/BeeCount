import 'dart:async';
import 'dart:convert';

import '../../services/system/logger_service.dart';
import 'on_device_model.dart';

typedef LocalGenerate = Future<LocalTextGeneration> Function({
  required String prompt,
  required String grammar,
  required int maxTokens,
  required int context,
  Duration timeout,
});

/// 本机文本模型自检结果（包含测试输入与实际模型输出）。
class OnDeviceTextTestResult {
  const OnDeviceTextTestResult({
    required this.prompt,
    required this.output,
    required this.elapsedMs,
  });

  final String prompt;
  final String output;
  final int elapsedMs;
}

/// Maps the existing Agent messages and tool schemas to Qwen's tool template
/// and returns the same deltas the Agent consumes from cloud providers.
class OnDeviceText {
  const OnDeviceText(this._generate);

  factory OnDeviceText.forModel(String modelId) =>
      OnDeviceText(OnDeviceModel.require(modelId).generate);

  final LocalGenerate _generate;

  Future<String> chat(
    String prompt,
    String? systemPrompt, {
    int maxTokens = 768,
    int? context,
    Duration timeout = const Duration(seconds: 40),
  }) async {
    final formatted = _chatTemplate([
      if (systemPrompt != null) ('system', _escape(systemPrompt)),
      ('user', _escape(prompt)),
    ]);
    final effectiveContext = context ?? (formatted.length > 1500 ? 4096 : 2048);
    final clock = Stopwatch()..start();
    logger.info('OnDeviceAI', '开始本机文本推理', {
      'promptChars': formatted.length,
      'context': effectiveContext,
      'maxTokens': maxTokens,
      'timeoutMs': timeout.inMilliseconds,
    });
    try {
      final generation = await _generate(
        prompt: formatted,
        grammar: '',
        maxTokens: maxTokens,
        context: effectiveContext,
        timeout: timeout,
      );
      final text = await generation.result;
      logger.info('OnDeviceAI', '本机文本推理完成', {
        'elapsedMs': clock.elapsedMilliseconds,
        'chars': text.length,
      });
      return text;
    } on LocalInferenceError catch (error) {
      logger.warning('OnDeviceAI', '本机文本推理失败', {
        'reason': error.name,
        'elapsedMs': clock.elapsedMilliseconds,
      });
      rethrow;
    }
  }

  static const testPrompt = '请调用 beecount_test，参数 value 必须是 ok。';

  Future<OnDeviceTextTestResult> test() async {
    final clock = Stopwatch()..start();
    final reply = await stream(
      messages: const [
        {
          'role': 'user',
          'content': testPrompt,
        },
      ],
      tools: const [
        {
          'type': 'function',
          'function': {
            'name': 'beecount_test',
            'description': '本机模型自检，不访问账本。',
            'parameters': {
              'type': 'object',
              'properties': {
                'value': {
                  'type': 'string',
                  'enum': ['ok'],
                },
              },
              'required': ['value'],
            },
          },
        },
      ],
    ).single;
    final delta = (reply['choices'] as List).single['delta'] as Map;
    final calls = delta['tool_calls'] as List?;
    if (calls == null || calls.length != 1) {
      throw LocalInferenceError.generationFailed;
    }
    final fn = calls.single['function'] as Map;
    final fnName = fn['name'] as String? ?? 'beecount_test';
    final rawArgs = fn['arguments'] as String? ?? '{}';
    if (jsonDecode(rawArgs)['value'] != 'ok') {
      throw LocalInferenceError.generationFailed;
    }
    return OnDeviceTextTestResult(
      prompt: testPrompt,
      output: '$fnName($rawArgs)',
      elapsedMs: clock.elapsedMilliseconds,
    );
  }

  Stream<Map<String, dynamic>> stream({
    required List<Map<String, dynamic>> messages,
    required List<Map<String, dynamic>> tools,
  }) {
    final definitions = <String, Map>{};
    for (final tool in tools) {
      final function = tool['function'];
      if (function is! Map) continue;
      if (function['name'] case final String name) definitions[name] = function;
    }
    var cancelled = false;
    LocalTextGeneration? active;
    final output = StreamController<Map<String, dynamic>>();
    output.onCancel = () {
      cancelled = true;
      active?.cancel();
    };
    output.onListen = () async {
      try {
        final generation = await _generate(
          prompt: _toolPrompt(messages, definitions.values),
          grammar: _toolGrammar(definitions.keys),
          maxTokens: 512,
          context: 8192,
        );
        active = generation;
        if (cancelled) generation.cancel();
        final text = await generation.result;
        logger.debug('OnDeviceAI', '本机模型原始输出', {
          'chars': text.length,
          'text': text.length > 1000 ? '${text.substring(0, 1000)}…' : text,
        });
        if (!cancelled) output.add(_decode(text, definitions));
      } on FormatException catch (error) {
        logger.warning('OnDeviceAI', '本机输出格式解析失败', {'error': error.toString()});
        if (!cancelled) output.addError(LocalInferenceError.generationFailed);
      } catch (error, stackTrace) {
        if (!cancelled) output.addError(error, stackTrace);
      } finally {
        unawaited(output.close());
      }
    };
    return output.stream;
  }

  static String _toolPrompt(
    List<Map<String, dynamic>> messages,
    Iterable<Map> definitions,
  ) {
    final system = [
      if (definitions.isNotEmpty) ...[
        '# Tools\n\n<tools>',
        for (final tool in definitions)
          _escape(jsonEncode({
            'type': 'function',
            'function': {
              'name': tool['name'],
              'description':
                  (tool['description'] as String? ?? '').split('。').first,
              'parameters': _compactSchema(tool['parameters']),
            },
          })),
        '</tools>\n',
        _toolFormat,
      ],
      for (final message in messages)
        if (message['role'] == 'system')
          _escape(message['content'] as String? ?? ''),
    ].join('\n');
    return _chatTemplate([
      if (system.isNotEmpty) ('system', system),
      for (final message in messages)
        switch (message['role']) {
          'user' => ('user', _escape(message['content'] as String? ?? '')),
          'assistant' => ('assistant', _assistantTurn(message)),
          'tool' => (
              'user',
              '<tool_response>\n${_escape(message['content'] as String? ?? '')}\n</tool_response>',
            ),
          _ => ('', ''),
        },
    ]);
  }

  static const _toolFormat = '''
If you need a tool, reply with the tool call only:
<tool_call>
<function=example_function_name>
<parameter=example_parameter>
value
</parameter>
</function>
</tool_call>
Include the required parameters. Repeat the full block for independent calls.
If no tool is needed, reply to the user in plain text.
''';

  static Object? _compactSchema(Object? schema) {
    if (schema is! Map) return schema;
    return {
      for (final entry in schema.entries)
        if (entry.key != 'description') entry.key: _compactSchema(entry.value),
    };
  }

  static String _assistantTurn(Map<String, dynamic> message) {
    final calls = message['tool_calls'];
    if (calls is! List) return _escape(message['content'] as String? ?? '');
    final buffer = StringBuffer('<think>\n\n</think>\n\n');
    for (final call in calls) {
      final function = call['function'] as Map;
      final arguments = jsonDecode(function['arguments'] as String) as Map;
      buffer.writeln('<tool_call>\n<function=${function['name']}>');
      for (final argument in arguments.entries) {
        final value = argument.value;
        buffer
          ..writeln('<parameter=${argument.key}>')
          ..writeln(_escape(value is String ? value : jsonEncode(value)))
          ..writeln('</parameter>');
      }
      buffer.writeln('</function>\n</tool_call>');
    }
    return buffer.toString().trimRight();
  }

  static String _chatTemplate(List<(String, String)> messages) => [
        for (final (role, content) in messages)
          if (role.isNotEmpty) '<|im_start|>$role\n$content<|im_end|>\n',
        '<|im_start|>assistant\n<think>\n\n</think>\n\n',
      ].join();

  static String _escape(String content) => content.replaceAllMapped(
        RegExp(
            r'<\||</?think>|</?(tool_call|tool_response|tools)>|</?(function|parameter)[=>]'),
        (match) => '＜${match[0]!.substring(1)}',
      );

  static String _toolGrammar(Iterable<String> names) {
    final branches = names.isEmpty ? 'answer' : 'calls | answer';
    return '''
root ::= $branches
$_answerGrammar
${names.isEmpty ? '' : '''
$_callGrammar
name ::= ${names.map(jsonEncode).join(' | ')}
'''}
''';
  }

  static const _answerGrammar = r'answer ::= [^<\x00-\x08\x0b-\x1f]+';

  static const _callGrammar = r'''
calls ::= call ("\n" call)*
call ::= "<tool_call>\n<function=" name ">\n" parameter* "</function>\n</tool_call>"
parameter ::= "<parameter=" [a-zA-Z_][a-zA-Z_0-9]* ">\n" [^<\x00-\x08\x0b-\x1f]* "\n</parameter>\n"
''';

  static final _call = RegExp(
    r'<tool_call>\n<function=(\w+)>\n(.*?)</function>\n</tool_call>',
    dotAll: true,
  );
  static final _parameter = RegExp(
    r'<parameter=(\w+)>\n(.*?)\n</parameter>\n',
    dotAll: true,
  );

  static Map<String, dynamic> _decode(
      String raw, Map<String, Map> definitions) {
    final text = raw.trim();
    final Map<String, dynamic> delta;
    final String finishReason;
    if (text.startsWith('<tool_call>')) {
      final matches = _call.allMatches(text).toList();
      final unmatched = text.replaceAll(_call, '').trim();
      if (matches.isEmpty || matches.length > 8 || unmatched.isNotEmpty) {
        logger.warning('OnDeviceAI', '本机工具调用块不完整或超出数量上限', {
          'matchCount': matches.length,
          'unmatchedChars': unmatched.length,
          'unmatchedPreview': unmatched.length > 200
              ? '${unmatched.substring(0, 200)}…'
              : unmatched,
        });
        throw LocalInferenceError.generationFailed;
      }
      final turnId = DateTime.now().microsecondsSinceEpoch;
      delta = {
        'tool_calls': [
          for (final (index, match) in matches.indexed)
            _decodeCall(match, definitions, index, turnId),
        ],
      };
      finishReason = 'tool_calls';
    } else if (text.isNotEmpty && !text.contains('<tool_call>')) {
      delta = {'content': text};
      finishReason = 'stop';
    } else {
      logger.warning('OnDeviceAI', '本机输出为空或混杂未闭合工具标签', {
        'chars': text.length,
      });
      throw LocalInferenceError.generationFailed;
    }
    return {
      'choices': [
        {'delta': delta, 'finish_reason': finishReason},
      ],
    };
  }

  static Map<String, Object> _decodeCall(
    RegExpMatch call,
    Map<String, Map> definitions,
    int index,
    int turnId,
  ) {
    final name = call[1]!;
    final definition = definitions[name];
    if (definition == null) {
      logger.warning('OnDeviceAI', '本机请求了未知工具', {'tool': name});
      throw LocalInferenceError.generationFailed;
    }
    final schema = definition['parameters'] as Map? ?? const {};
    final properties = schema['properties'] as Map? ?? const {};
    final required = schema['required'] as List? ?? const [];
    final source = call[2]!;
    final parameters = _parameter.allMatches(source).toList();
    if (source.replaceAll(_parameter, '').trim().isNotEmpty) {
      logger.warning('OnDeviceAI', '本机工具参数标签格式异常', {
        'tool': name,
        'source': source.length > 300 ? '${source.substring(0, 300)}…' : source,
      });
      throw LocalInferenceError.generationFailed;
    }
    final arguments = <String, Object?>{};
    for (final parameter in parameters) {
      final key = parameter[1]!;
      final property = properties[key];
      if (property is! Map || arguments.containsKey(key)) {
        logger.warning('OnDeviceAI', '本机工具参数不在白名单或重复', {
          'tool': name,
          'parameter': key,
        });
        throw LocalInferenceError.generationFailed;
      }
      final rawValue = parameter[2]!;
      final isRequired = required.contains(key);
      final parsed = _tryParameterValue(property, rawValue);
      if (parsed == null) {
        if (isRequired) {
          logger.warning('OnDeviceAI', '本机工具必填参数值无效', {
            'tool': name,
            'parameter': key,
            'raw': rawValue,
          });
          throw LocalInferenceError.generationFailed;
        }
        logger.warning('OnDeviceAI', '已忽略无效的可选工具参数', {
          'tool': name,
          'parameter': key,
          'raw': rawValue,
        });
        continue;
      }
      arguments[key] = parsed.value;
    }
    if (!required.every(arguments.containsKey)) {
      logger.warning('OnDeviceAI', '本机工具缺少必填参数', {
        'tool': name,
        'required': required,
        'actual': arguments.keys.toList(),
      });
      throw LocalInferenceError.generationFailed;
    }
    return {
      'index': index,
      'id': 'local_${turnId}_$index',
      'type': 'function',
      'function': {'name': name, 'arguments': jsonEncode(arguments)},
    };
  }

  static ({Object? value})? _tryParameterValue(Map schema, String raw) {
    final trimmed = raw.trim();
    Object? value;
    try {
      value = switch (schema['type']) {
        'string' => schema['enum'] is List ? _unquoteString(trimmed) : raw,
        'boolean' => jsonDecode(trimmed.toLowerCase()),
        _ => jsonDecode(trimmed),
      };
    } on FormatException {
      return null;
    }
    final valid = switch (schema['type']) {
      'string' => value is String,
      'boolean' => value is bool,
      'number' => value is num && value.isFinite,
      'integer' => value is int,
      'object' => value is Map,
      'array' => value is List,
      _ => false,
    };
    if (!valid) return null;
    if (schema['enum'] case final List allowed when !allowed.contains(value)) {
      return null;
    }
    return (value: value);
  }

  static String _unquoteString(String value) {
    if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is String) return decoded;
      } on FormatException {
        return value;
      }
    }
    return value;
  }
}
