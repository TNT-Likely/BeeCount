import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/report/annual/annual_reminder.dart';
import 'package:beecount/pages/report/annual/annual_story_page.dart';
import 'package:beecount/pages/report/annual/bindings/annual_story_poster_qr.dart';
import 'package:beecount/pages/report/annual_report_page.dart';
import 'package:beecount/pages/report/share/bindings/share_card_controls.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_business_ui/annual_report.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

Future<Uint8List> _solidPng(int width, int height, Color color) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
  );
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

class _FakeWebViewController extends PlatformWebViewController {
  _FakeWebViewController(super.params) : super.implementation();
  late JavaScriptChannelParams channel;
  final scripts = <String>[];

  void emit(String message) =>
      channel.onMessageReceived(JavaScriptMessage(message: message));

  @override
  Future<void> setBackgroundColor(Color color) async {}
  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}
  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      channel = params;
  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}
  @override
  Future<void> runJavaScript(String javaScript) async =>
      scripts.add(javaScript);
}

class _FakeDelegate extends PlatformNavigationDelegate {
  _FakeDelegate(super.params) : super.implementation();
  @override
  Future<void> setOnNavigationRequest(
      NavigationRequestCallback onNavigationRequest) async {}
  @override
  Future<void> setOnWebResourceError(
      WebResourceErrorCallback onWebResourceError) async {}
}

class _FakeWebViewWidget extends PlatformWebViewWidget {
  _FakeWebViewWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) =>
      const ColoredBox(color: Color(0xff02050c));
}

class _FakeWebViewPlatform extends WebViewPlatform {
  late _FakeWebViewController current;
  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      current = _FakeWebViewController(params);
  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      _FakeDelegate(params);
  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _FakeWebViewWidget(params);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());

  group('3D 星图微码合成', () {
    test('保留原图主体画面并沿中轴对称延展底部绘制香槟金二维码模块', () async {
      final base = await _solidPng(1440, 1920, const Color(0xff020711));
      final stamped = await stampAnnualStoryPosterQr(base);
      expect(stamped.length, greaterThan(base.length));

      final codec = await ui.instantiateImageCodec(stamped);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      try {
        expect(img.width, 1440);
        expect(img.height, 2064);
        final rgba =
            (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;

        int pixel(int x, int y) => rgba.getUint32((y * 1440 + x) * 4);
        // Center star-bee region remains 100% untouched.
        expect(pixel(720, 916), 0x020711ff);

        // Centered symmetrical QR region (x: 648..793, y: 1858..2003) has
        // crisp champagne-gold modules on dark sky, while left/right margins
        // stay pure dark sky for symmetrical balance.
        expect(pixel(250, 1930), 0x020711ff);
        expect(pixel(1190, 1930), 0x020711ff);

        var goldPixels = 0;
        var darkPixels = 0;
        for (var y = 1858; y < 2003; y++) {
          for (var x = 648; x < 793; x++) {
            final p = pixel(x, y);
            final r = (p >> 24) & 0xff;
            if (r > 150) {
              goldPixels++;
            } else if (r < 20) {
              darkPixels++;
            }
          }
        }
        expect(goldPixels, greaterThan(3000));
        expect(darkPixels, greaterThan(3000));
      } finally {
        img.dispose();
        codec.dispose();
      }
    });

    test('异常输入字节安全回退原数据而不抛错', () async {
      final invalid = Uint8List.fromList([1, 2, 3, 4]);
      expect(await stampAnnualStoryPosterQr(invalid), invalid);
    });
  });

  group('分享弹窗满宽大视口与双击缩放', () {
    testWidgets('年度长图预览 InteractiveViewer 铺满弹窗全宽，且支持双击放大/还原',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(MaterialApp(
        theme: beeTheme(),
        home: Scaffold(
          body: BeeAnnualPosterPreview(
            title: '年度账单',
            closeLabel: '关闭',
            privacyLabel: '隐藏收入',
            saveLabel: '保存到相册',
            shareLabel: '分享',
            // Extreme 1:4.8 long poster ratio that previously shrank the
            // InteractiveViewer clipping slit to ~108px width.
            preview: const AspectRatio(
              aspectRatio: 750 / 3600,
              child: ColoredBox(color: Colors.amber),
            ),
            onPrivacy: () {},
            onSave: () {},
            onShare: () {},
            onClose: () {},
          ),
        ),
      ));
      await tester.pumpAndSettle();

      final viewerFinder = find.byKey(const ValueKey('annual-poster-viewer'));
      expect(viewerFinder, findsOneWidget);
      final viewerSize = tester.getSize(viewerFinder);
      // Dialog width on 390px screen with 10px horizontal inset is 370px.
      expect(viewerSize.width, greaterThanOrEqualTo(360));
      expect(viewerSize.height, greaterThan(580));

      final viewer = tester.widget<InteractiveViewer>(viewerFinder);
      expect(viewer.maxScale, 6.0);
      final controller = viewer.transformationController!;
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1.0, 0.01));

      // Double-tap zooms in smoothly; second double-tap resets back to 1.0x.
      final center = tester.getCenter(viewerFinder);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), greaterThan(2.0));

      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), closeTo(1.0, 0.01));
    });

    testWidgets('通用 ShareCardDialog InteractiveViewer 铺满弹窗全宽并支持双击缩放',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final png = await tester
          .runAsync(() => _solidPng(300, 900, const Color(0xfffffefa)));

      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ShareCardDialog(imageBytes: png)),
        ),
      ));
      await tester.pumpAndSettle();

      final viewerFinder = find.byType(InteractiveViewer);
      expect(viewerFinder, findsOneWidget);
      final viewerSize = tester.getSize(viewerFinder);
      expect(viewerSize.width, greaterThanOrEqualTo(360));
      expect(viewerSize.height, greaterThan(580));

      final viewer = tester.widget<InteractiveViewer>(viewerFinder);
      expect(viewer.maxScale, 6.0);
      final controller = viewer.transformationController!;
      final center = tester.getCenter(viewerFinder);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(center);
      await tester.pumpAndSettle();
      expect(controller.value.getMaxScaleOnAxis(), greaterThan(2.0));
    });
  });

  group('常规年报特别企划共存交互与偏好收拢', () {
    const sampleData = AnnualReportData(
      year: 2026,
      currencyCode: 'CNY',
      totalDays: 273,
      totalRecords: 999,
      totalIncome: 193200,
      totalExpense: 86420.5,
      netSavings: 106779.5,
      topExpenseCategories: [],
      monthlyData: [(month: 1, income: 16200, expense: 5980)],
      maxConsecutiveDays: 28,
    );

    test('isAnnualSpecialSeason 覆盖年末跨年季与结账后 31 天，日常期返回 false', () {
      expect(isAnnualSpecialSeason(DateTime(2026, 12, 14), 1), isFalse);
      expect(isAnnualSpecialSeason(DateTime(2026, 12, 29), 1), isTrue);
      expect(isAnnualSpecialSeason(DateTime(2027, 1, 15), 1), isTrue);
      expect(isAnnualSpecialSeason(DateTime(2027, 2, 1), 1), isFalse);
      expect(isAnnualSpecialSeason(DateTime(2026, 7, 15), 1), isFalse);
      expect(isAnnualSpecialSeason(DateTime(2027, 2, 5), 10), isTrue);
    });

    for (final locale in [
      const Locale('zh'),
      const Locale('zh', 'TW'),
      const Locale('en'),
    ]) {
      testWidgets('跨年季首屏显示特别企划卡，提醒开关收进 ⋯ 菜单 ($locale)', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final reminder = AnnualReminder(prefs, 'local');
        addTearDown(reminder.dispose);

        await tester.pumpWidget(ProviderScope(
          overrides: [
            annualClockProvider.overrideWithValue(() => DateTime(2026, 12, 29)),
            currentMonthStartDayProvider.overrideWithValue(1),
            annualReminderProvider.overrideWith((ref) async => reminder),
            annualReportDataProvider(2026)
                .overrideWith((ref) async => sampleData),
          ],
          child: MaterialApp(
            theme: beeTheme(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AnnualReportPage(initialYear: 2026),
          ),
        ));
        await tester.pumpAndSettle();

        final l = AppLocalizations.of(
            tester.element(find.byType(AnnualReportPage)));
        // Reminder switch is no longer permanently exposed above the report.
        expect(find.byKey(const ValueKey('annual-reminder-switch')),
            findsNothing);
        // Special event card sits on page 1 in festive season.
        expect(find.byKey(const ValueKey('annual-story')), findsOneWidget);
        expect(find.text(l.annualSpecialBadge), findsOneWidget);

        // Open ⋯ preferences sheet to toggle the cross-year reminder.
        await tester.tap(find.byKey(const ValueKey('annual-more')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('annual-reminder-switch')),
            findsOneWidget);
        expect(reminder.value.muted, isFalse);
        await tester.tap(find.byKey(const ValueKey('annual-reminder-switch')));
        await tester.pumpAndSettle();
        expect(reminder.value.muted, isTrue);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('日常期首屏保持纯粹常规总览，特别企划自动收至第 7 页尾', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          annualClockProvider.overrideWithValue(() => DateTime(2026, 7, 15)),
          currentMonthStartDayProvider.overrideWithValue(1),
          annualReminderProvider.overrideWith((ref) async => null),
          annualReportDataProvider(2026)
              .overrideWith((ref) async => sampleData),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AnnualReportPage(initialYear: 2026),
        ),
      ));
      await tester.pumpAndSettle();

      // Page 1 has no special event card in off-season.
      expect(find.byKey(const ValueKey('annual-story')), findsNothing);

      // Jump to page 7 (index 6) via dot indicator.
      await tester.tap(find.bySemanticsLabel('7 / 7'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('annual-story')), findsOneWidget);
      expect(find.text('3D 星轨回放'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('3D 星图分享弹出大视口预览弹窗', () {
    testWidgets('WebView 发出 1440×1920 星图后弹出深色预览框含保存和分享按钮',
        (tester) async {
      final platform = _FakeWebViewPlatform();
      WebViewPlatform.instance = platform;
      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = LocalRepository(db);
      final ledgerId = await repo.createLedger(name: 'Test', currency: 'CNY');
      final ledger = (await repo.getLedgerById(ledgerId))!;
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          ledgerId: ledgerId,
          amount: 12,
          type: 'expense',
          happenedAt: Value(DateTime(2026, 5, 1))));

      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (data) async {
        if (data == null ||
            utf8.decode(data.buffer
                    .asUint8List(data.offsetInBytes, data.lengthInBytes)) !=
                annualStoryAsset) {
          return messenger.delegate.send('flutter/assets', data);
        }
        return ByteData.sublistView(
            utf8.encode('<script id="story">@DATA@</script>'));
      });
      addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));

      final rawStarPng = await tester
          .runAsync(() => _solidPng(1440, 1920, const Color(0xff020711)));
      final dataUrl = 'data:image/png;base64,${base64Encode(rawStarPng!)}';

      await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentLedgerProvider.overrideWith((ref) => Stream.value(ledger)),
          currentLedgerIdProvider.overrideWith((ref) => ledgerId),
          annualReminderProvider.overrideWith((ref) async => null),
          annualClockProvider.overrideWithValue(() => DateTime(2027, 1, 1)),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AnnualStoryPage(year: 2026, ledgerId: ledgerId),
        ),
      ));
      await tester.pumpAndSettle();

      platform.current.emit('ready');
      await tester.pump();
      // App mode reveals amounts by default and bypasses the WebView keepsake
      // modal so "Preview star map" opens our single dark preview directly.
      expect(platform.current.scripts.single,
          contains('applySecret(false)'));
      expect(platform.current.scripts.single,
          contains('closePoster'));
      expect(platform.current.scripts.single,
          contains('setAnnualActive(true)'));
      // Backgrounding must NOT force-click #hide to re-mask amounts.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(platform.current.scripts.last,
          isNot(contains("getElementById('hide').click()")));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(platform.current.scripts.last,
          contains('__beeAppSyncSecret'));

      platform.current.emit(dataUrl);
      for (var i = 0;
          i < 80 && find.byType(BeeAnnualPosterPreview).evaluate().isEmpty;
          i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();

      expect(find.byType(BeeAnnualPosterPreview), findsOneWidget);
      expect(find.byKey(const ValueKey('annual-poster-save')), findsOneWidget);
      expect(find.byKey(const ValueKey('annual-poster-share')), findsOneWidget);
      expect(find.byKey(const ValueKey('annual-poster-privacy')), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });
}
