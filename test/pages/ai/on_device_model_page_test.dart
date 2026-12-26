import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/local/on_device_model.dart';
import 'package:beecount/ai/local/on_device_text.dart';
import 'package:beecount/ai/local/on_device_vision.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/providers/on_device_model_page.dart';
import 'package:beecount/theme.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/local/fake_download_sites.dart';

void main() {
  late DownloadHarness h;
  late Uint8List speechBytes;
  late ModelFile speechFile;
  late OnDeviceModel base, projector, speech;

  setUp(() async {
    h = DownloadHarness();
    await h.setUp();
    speechBytes = noise(7, 40 * 1024);
    speechFile = modelFile('a.bin', speechBytes);
    Future<OnDeviceModel> installed(String name) async {
      final bytes = noise(name.length, 1024);
      final file = modelFile(name, bytes);
      await Directory(
              p.join(h.directory.path, OnDeviceModel.storageDirectoryName))
          .create(recursive: true);
      await h.stored(file).writeAsBytes(bytes);
      final model = h.model(testArtifact([file]));
      await model.refresh();
      return model;
    }

    base = await installed('base.bin');
    projector = await installed('vision.bin');
    speech = h.model(testArtifact([speechFile]));
    await speech.refresh();
  });
  tearDown(() => h.tearDown());

  Future<void> open(WidgetTester t,
      {Locale locale = const Locale('zh'),
      Size size = const Size(406.67, 904),
      Future<OnDeviceTextTestResult> Function()? testText,
      Future<OnDeviceVisionTestResult> Function({
        void Function(Uint8List pngBytes, int colorValue, String expected)?
            onSamplePrepared,
      })? testVision,
      Future<OnDeviceSpeechTestResult> Function()? testSpeech}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(
            theme: applyBeeCardTheme(BeeTheme.lightTheme()),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OnDeviceModelPage.forTesting(
                base: base,
                projector: projector,
                speech: speech,
                sources: h.sources,
                testText: testText,
                testVision: testVision,
                testSpeech: testSpeech))));
    await t.pumpAndSettle();
  }

  testWidgets('下载源一行显示当前方式，选完立即生效并保存', (t) async {
    await open(t);

    expect(find.text('下载源'), findsOneWidget);
    expect(find.text('自动 · 连不上时换下一个站点'), findsOneWidget);

    await t.tap(find.text('下载源'));
    await t.pumpAndSettle();

    expect(find.text('优先使用上次连通的站点'), findsOneWidget);
    expect(find.text('国内网络可以直接连接'), findsOneWidget);
    expect(find.text('模型原作者发布的站点'), findsOneWidget);

    await t.tap(find.text('魔搭 ModelScope'));
    await t.pumpAndSettle();

    expect(find.text('优先使用上次连通的站点'), findsNothing);
    expect(find.text('魔搭 ModelScope · 连不上时换下一个站点'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ModelDownloadSourceStore.choiceKey), 'modelScope');
  });

  for (final (locale, title, row, hint) in [
    (const Locale('zh', 'TW'), '下載源', '自動 · 連不上時換下一個站點', '優先使用上次連通的站點'),
    (
      const Locale('en'),
      'Download Source',
      'Automatic · switches to the next site if one is unreachable',
      'Uses the site that worked last time'
    ),
  ]) {
    testWidgets('$locale 的下载源文案在 320 宽屏幕上不溢出', (t) async {
      await open(t, locale: locale, size: const Size(320, 640));

      final entry = find.text(title);
      await t.scrollUntilVisible(entry, 120,
          scrollable: find.byType(Scrollable).first);
      await t.ensureVisible(entry);
      await t.pumpAndSettle();
      expect(entry, findsOneWidget);
      expect(find.text(row), findsOneWidget);
      expect(t.takeException(), isNull);

      await t.tap(entry);
      await t.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  // 点下载之后的读写文件和计时都要在真实时间里进行，所以整段放在 runAsync 里。
  Future<void> step(WidgetTester t, int milliseconds) async {
    await Future<void>.delayed(Duration(milliseconds: milliseconds));
    await t.pump();
  }

  // 等模型进入指定状态。只读状态，不替界面触发下载。
  Future<void> until(WidgetTester t, bool Function() done) async {
    for (var i = 0; !done() && i < 600; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  testWidgets('下载时先说正在连接，换源后显示实际使用的站点', (t) async {
    h.huggingFace(FakeSite({'a.bin': speechBytes})
      ..unreachable = true
      ..wait = const Duration(milliseconds: 200));
    h.mirror(
        0,
        FakeSite({'a.bin': speechBytes})
          ..hold = const Duration(milliseconds: 300)
          ..pace = const Duration(milliseconds: 20));
    await open(t);

    await t.runAsync(() async {
      await t.tap(find.text('下载语音模型'));
      await step(t, 20);
      expect(find.text('正在连接 Hugging Face…'), findsOneWidget);
      expect(find.text('暂停'), findsOneWidget);

      await step(t, 250);
      expect(find.text('正在连接 魔搭 ModelScope…'), findsOneWidget);
      expect(find.textContaining('Hugging Face'), findsNothing);

      await step(t, 280);
      expect(find.text('下载源: 魔搭 ModelScope'), findsOneWidget);

      await until(t, () => speech.phase == OnDeviceModelPhase.ready);
      await t.pump();
      // 读文件是真实 IO，必须留在 runAsync 里。
      expect(await h.stored(speechFile).readAsBytes(), equals(speechBytes));
    });

    expect(find.text('下载源: 魔搭 ModelScope'), findsNothing);
    expect(find.text('可使用'), findsNWidgets(3));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
  });

  testWidgets('暂停后不再显示站点，重新下载后重新显示', (t) async {
    h.huggingFace(FakeSite({'a.bin': speechBytes})
      ..unreachable = true
      ..wait = const Duration(milliseconds: 400));
    h.mirror(0, FakeSite({'a.bin': speechBytes}));
    await open(t);

    await t.runAsync(() async {
      await t.tap(find.text('下载语音模型'));
      await step(t, 20);
      expect(find.text('正在连接 Hugging Face…'), findsOneWidget);

      await t.tap(find.text('暂停'));
      await until(t, () => speech.phase == OnDeviceModelPhase.paused);
      await t.pump();
      expect(find.text('下载已暂停'), findsOneWidget);
      expect(find.textContaining('Hugging Face'), findsNothing);
      expect(h.sites.requests, ['a.bin huggingface']);

      // 一个字节都没下到时，按钮文案仍是「下载语音模型」。
      await t.tap(find.text('下载语音模型'));
      await step(t, 20);
      expect(find.text('正在连接 Hugging Face…'), findsOneWidget);
      await until(t, () => speech.phase == OnDeviceModelPhase.ready);
      await t.pump();
      expect(await h.stored(speechFile).readAsBytes(), equals(speechBytes));
    });

    expect(speech.phase, OnDeviceModelPhase.ready);
  });

  test('applyBeeCardTheme 与 beeTheme 进度条轨道使用 cards.soft 而非 M3 默认紫粉', () {
    for (final theme in [
      applyBeeCardTheme(BeeTheme.lightTheme()),
      applyBeeCardTheme(BeeTheme.darkTheme()),
      beeTheme(brightness: Brightness.light),
      beeTheme(brightness: Brightness.dark),
    ]) {
      final cards = BeeCardTheme.ofTheme(theme);
      expect(theme.progressIndicatorTheme.linearTrackColor, cards.soft);
      expect(theme.progressIndicatorTheme.color, theme.colorScheme.primary);
    }
  });

  testWidgets('下载时使用基础组件 BeeProgress，轨道背景色跟随主题 soft', (t) async {
    h.huggingFace(FakeSite({'a.bin': speechBytes})
      ..hold = const Duration(milliseconds: 300)
      ..pace = const Duration(milliseconds: 20));
    await open(t);

    await t.runAsync(() async {
      await t.tap(find.text('下载语音模型'));
      await step(t, 40);
      expect(find.byType(BeeProgress), findsOneWidget);
      final indicator =
          t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      final cards = BeeCardTheme.of(t.element(find.byType(BeeProgress)));
      expect(indicator.backgroundColor, cards.soft);

      await until(t, () => speech.phase == OnDeviceModelPhase.ready);
      await t.pump();
    });
  });

  testWidgets('本地文本/图片/语音自检展示完整测试输入与模型输出（含失败态）', (t) async {
    // 准备一个已安装的语音模型包，确保 3 张卡都处于 ready 状态可测试（文件 IO + SHA256 在 Isolate 中运行，须放 runAsync）。
    await t.runAsync(() async {
      await Directory(
              p.join(h.directory.path, OnDeviceModel.storageDirectoryName))
          .create(recursive: true);
      await h.stored(speechFile).writeAsBytes(speechBytes);
      await speech.refresh();
    });

    // 1x1 合法 PNG 字节，避免测试图片解码异常
    final samplePng = Uint8List.fromList(const [
      0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d,
      0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1f, 0x15, 0xc4, 0x89, 0x00, 0x00, 0x00,
      0x0d, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9c, 0x63, 0x60, 0xf8, 0xcf, 0xc0,
      0x00, 0x00, 0x03, 0x01, 0x01, 0x00, 0x18, 0xdd, 0x8d, 0xb0, 0x00, 0x00,
      0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82,
    ]);

    var failText = false;
    await open(
      t,
      testText: () async {
        if (failText) throw LocalInferenceError.timedOut;
        return const OnDeviceTextTestResult(
          prompt: OnDeviceText.testPrompt,
          output: 'beecount_test({"value":"ok"})',
          elapsedMs: 1200,
        );
      },
      testVision: ({onSamplePrepared}) async {
        onSamplePrepared?.call(samplePng, 0xff2f9e44, 'green');
        return OnDeviceVisionTestResult(
          prompt: OnDeviceVision.testPrompt,
          expected: 'green',
          output: 'green',
          imageBytes: samplePng,
          colorValue: 0xff2f9e44,
          elapsedMs: 15600,
        );
      },
      testSpeech: () async => const OnDeviceSpeechTestResult(
        sampleName: 'zh.wav',
        transcript: '开放时间早上九点至下午五点',
        elapsedMs: 4200,
        durationSeconds: 5.6,
      ),
    );

    // 文本模型自检
    await t.tap(find.text('测试模型'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('on-device-test-result-text')),
        findsOneWidget);
    expect(find.text(OnDeviceText.testPrompt), findsOneWidget);
    expect(find.text('beecount_test({"value":"ok"})'), findsOneWidget);
    expect(find.text('1.2s'), findsOneWidget);

    // 视觉模型自检
    await t.scrollUntilVisible(find.text('测试图片理解'), 160,
        scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('测试图片理解'));
    await t.pumpAndSettle();
    await t.tap(find.text('测试图片理解'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('on-device-test-result-vision')),
        findsOneWidget);
    expect(find.text('224×224 纯色测试图'), findsOneWidget);
    expect(find.text(OnDeviceVision.testPrompt), findsOneWidget);
    expect(find.text('预期：green'), findsOneWidget);
    expect(find.text('green'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    // 语音模型自检
    await t.scrollUntilVisible(find.text('测试语音转文字'), 160,
        scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('测试语音转文字'));
    await t.pumpAndSettle();
    await t.tap(find.text('测试语音转文字'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('on-device-test-result-speech')),
        findsOneWidget);
    expect(find.text('内置中文示例音频（zh.wav · 5.6s）'), findsOneWidget);
    expect(find.text('开放时间早上九点至下午五点'), findsOneWidget);

    // 失败态同样保留测试输入并展示失败原因
    failText = true;
    await t.scrollUntilVisible(find.text('测试模型'), -160,
        scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('测试模型'));
    await t.pumpAndSettle();
    await t.tap(find.text('测试模型'));
    await t.pumpAndSettle();
    expect(find.text('测试失败'), findsOneWidget);
    expect(find.text(OnDeviceText.testPrompt), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
