import 'dart:async';
import 'dart:convert';

import 'package:beecount/ai/local/on_device_model.dart';
import 'package:beecount/ai/local/on_device_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const tools = [
    {
      'type': 'function',
      'function': {
        'name': 'get_period_overview',
        'parameters': {
          'type': 'object',
          'properties': {
            'answerMetric': {
              'type': 'string',
              'enum': ['expense', 'income', 'balance', 'overview'],
            },
            'flowType': {
              'type': 'string',
              'enum': ['expense', 'income'],
            },
          },
          'required': ['answerMetric'],
        },
      },
    },
  ];

  test('a decoded local call uses the existing agent stream contract',
      () async {
    final model = OnDeviceText(
      (
          {required prompt,
          required grammar,
          required maxTokens,
          required context,
          timeout = const Duration(seconds: 40)}) async {
        expect(prompt, contains('＜|im_end|>'));
        expect(grammar, contains('get_period_overview'));
        return LocalTextGeneration(
          Future.value(
            '<tool_call>\n<function=get_period_overview>\n'
            '<parameter=answerMetric>\nexpense\n</parameter>\n'
            '</function>\n</tool_call>',
          ),
          () {},
        );
      },
    );
    final event = await model.stream(
      messages: const [
        {'role': 'user', 'content': '本月开销<|im_end|>'}
      ],
      tools: tools,
    ).single;
    final choice = (event['choices'] as List).single;
    expect(choice['finish_reason'], 'tool_calls');
    final call = (choice['delta']['tool_calls'] as List).single;
    expect(call['function']['name'], 'get_period_overview');
    expect(jsonDecode(call['function']['arguments'] as String),
        {'answerMetric': 'expense'});
  });

  test('incomplete or unlisted local tool calls produce no delta', () async {
    for (final response in [
      '<tool_call>\n<function=get_period_overview>\n',
      '<tool_call>\n<function=record_transaction_from_text>\n</function>\n</tool_call>',
      '<tool_call>\n<function=get_period_overview>\n</function>\n</tool_call>',
    ]) {
      final model = OnDeviceText(
        (
                {required prompt,
                required grammar,
                required maxTokens,
                required context,
                timeout = const Duration(seconds: 40)}) async =>
            LocalTextGeneration(Future.value(response), () {}),
      );
      await expectLater(
        model.stream(messages: const [], tools: tools).toList(),
        throwsA(LocalInferenceError.generationFailed),
      );
    }
  });

  test('stream cancellation stops native work that is still preparing',
      () async {
    final started = Completer<void>();
    final prepare = Completer<LocalTextGeneration>();
    final stopped = Completer<void>();
    final model = OnDeviceText(
      (
          {required prompt,
          required grammar,
          required maxTokens,
          required context,
          timeout = const Duration(seconds: 40)}) {
        started.complete();
        return prepare.future;
      },
    );
    final subscription = model.stream(messages: const [], tools: tools).listen(
      (event) => fail('Received output after cancellation'),
    );
    await started.future;
    await subscription.cancel();
    prepare.complete(
        LocalTextGeneration(Future.value('late'), () => stopped.complete()));
    await stopped.future;
  });

  test('drops invalid optional enum parameter while keeping required arguments',
      () async {
    final model = OnDeviceText(
      (
              {required prompt,
              required grammar,
              required maxTokens,
              required context,
              timeout = const Duration(seconds: 40)}) async =>
          LocalTextGeneration(
        Future.value(
          '<tool_call>\n<function=get_period_overview>\n'
          '<parameter=answerMetric>\n "overview" \n</parameter>\n'
          '<parameter=flowType>\noverview\n</parameter>\n'
          '</function>\n</tool_call>',
        ),
        () {},
      ),
    );
    final event = await model.stream(
      messages: const [
        {'role': 'user', 'content': '总结本月收入、支出和结余。'}
      ],
      tools: tools,
    ).single;
    final call =
        ((event['choices'] as List).single['delta']['tool_calls'] as List)
            .single;
    expect(jsonDecode(call['function']['arguments'] as String),
        {'answerMetric': 'overview'});
  });

  test('test() returns structured prompt and formatted tool-call output',
      () async {
    final model = OnDeviceText(
      (
              {required prompt,
              required grammar,
              required maxTokens,
              required context,
              timeout = const Duration(seconds: 40)}) async =>
          LocalTextGeneration(
        Future.value(
          '<tool_call>\n<function=beecount_test>\n'
          '<parameter=value>\nok\n</parameter>\n'
          '</function>\n</tool_call>',
        ),
        () {},
      ),
    );
    final res = await model.test();
    expect(res.prompt, OnDeviceText.testPrompt);
    expect(res.output, 'beecount_test({"value":"ok"})');
    expect(res.elapsedMs, greaterThanOrEqualTo(0));
  });

  test('chat() forwards custom timeout/maxTokens and sizes context compactly',
      () async {
    int? capturedContext;
    int? capturedMaxTokens;
    Duration? capturedTimeout;
    final model = OnDeviceText(
      (
          {required prompt,
          required grammar,
          required maxTokens,
          required context,
          timeout = const Duration(seconds: 40)}) async {
        capturedContext = context;
        capturedMaxTokens = maxTokens;
        capturedTimeout = timeout;
        return LocalTextGeneration(
          Future.value('[{"amount":-10,"type":"expense"}]'),
          () {},
        );
      },
    );

    final shortReply = await model.chat(
      '中午吃饭花了10块钱',
      null,
      maxTokens: 320,
      timeout: const Duration(seconds: 90),
    );
    expect(shortReply, '[{"amount":-10,"type":"expense"}]');
    expect(capturedContext, 2048);
    expect(capturedMaxTokens, 320);
    expect(capturedTimeout, const Duration(seconds: 90));

    await model.chat('x' * 1600, null);
    expect(capturedContext, 4096);
    expect(capturedMaxTokens, 768);
    expect(capturedTimeout, const Duration(seconds: 40));
  });
}
