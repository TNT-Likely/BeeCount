import 'dart:io';
import 'dart:typed_data';

import 'package:beecount/ai/local/on_device_model.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/providers/on_device_model_page.dart';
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
      Size size = const Size(406.67, 904)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(ProviderScope(
        child: MaterialApp(
            theme: beeTheme(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: OnDeviceModelPage.forTesting(
                base: base,
                projector: projector,
                speech: speech,
                sources: h.sources))));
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
}
