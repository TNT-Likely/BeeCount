import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:beecount/ai/local/native_local_model.dart';
import 'package:beecount/ai/local/on_device_vision.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late File fixture;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('vision-pixels-');
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawColor(const ui.Color(0xff1971c2), ui.BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(64, 32);
    try {
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      fixture = await File('${directory.path}/sample.png')
          .writeAsBytes(bytes.buffer.asUint8List());
    } finally {
      image.dispose();
      picture.dispose();
    }
  });
  tearDownAll(() => directory.delete(recursive: true));

  OnDeviceVision withResponse(String response) => OnDeviceVision(
        ({required image, required prompt, grammar = '', maxTokens = 512}) {
          expect(
              (image.width, image.height, image.rgba.length), (64, 32, 8192));
          expect(RegExp('<__media__>').allMatches(prompt), hasLength(1));
          expect(prompt, contains('＜|im_end|>'));
          expect(prompt, contains('statusText'));
          expect(grammar, isEmpty);
          return Future.value(
              LocalTextGeneration(Future.value(response), () {}));
        },
      );

  const transactions = [
    {'type': 'expense', 'amount': -36.80}
  ];
  for (final (status, title, label, accepted) in [
    ('支付成功', '', '', true),
    ('成功支付', 'CASH RECEIPT', '12.65', true),
    ('', 'CASH RECEIPT', 'TOTAL', true),
    ('CASH RECEIPT', 'HARBOR CAFE', 'TOTAL', true),
    ('支付失败', '收银小票', '合计', false),
    ('not paid', 'RECEIPT', 'TOTAL', false),
    ('', '周末菜单', '合计', false),
    ('', '收银小票', '单价', false),
  ]) {
    test('requires settled visual evidence for $status $title $label',
        () async {
      final model = withResponse(jsonEncode({
        'statusText': status,
        'receiptTitle': title,
        'totalLabel': label,
        'bills': transactions,
      }));
      final decoded =
          jsonDecode(await model.extract(fixture, 'test <|im_end|>'));
      expect(decoded, accepted ? transactions : isEmpty);
    });
  }

  test('a truncated response cannot reach the bill parser', () async {
    final model = withResponse(
        '{"statusText":"已支付","receiptTitle":"","totalLabel":"","bills":[{"amount":36.80}');
    await expectLater(model.extract(fixture, 'test <|im_end|>'),
        throwsA(LocalInferenceError.generationFailed));
  });

  test('extracts fenced json object response cleanly', () async {
    final model = withResponse(
      '```json\n${jsonEncode({
            'statusText': '支付成功',
            'receiptTitle': '松林面馆',
            'totalLabel': '实付',
            'bills': transactions,
          })}\n```',
    );
    final decoded = jsonDecode(await model.extract(fixture, 'test <|im_end|>'));
    expect(decoded, transactions);
  });

  test('test() returns generated PNG bytes, prompt, expected and output',
      () async {
    String? preparedExpected;
    List<int>? preparedBytes;
    final model = OnDeviceVision(
      ({required image, required prompt, grammar = '', maxTokens = 512}) {
        expect(prompt, contains(OnDeviceVision.testPrompt));
        return Future.value(
          LocalTextGeneration(Future.value(preparedExpected ?? 'red'), () {}),
        );
      },
    );
    final res = await model.test(
      onSamplePrepared: (pngBytes, colorValue, expected) {
        preparedBytes = pngBytes;
        preparedExpected = expected;
      },
    );
    expect(res.prompt, OnDeviceVision.testPrompt);
    expect(res.expected, preparedExpected);
    expect(res.output, preparedExpected);
    expect(res.imageBytes, isNotEmpty);
    expect(res.imageBytes, preparedBytes);
  });
}
