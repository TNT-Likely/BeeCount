import 'dart:async';
import 'dart:convert';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/report/annual/annual_reminder.dart';
import 'package:beecount/pages/report/annual/annual_story_page.dart';
import 'package:beecount/providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

// Keep a white platform frame on screen until the test delivers the JS signal.
// Completing loadHtmlString alone does not mean the first frame has painted.
class _Player extends PlatformWebViewController {
  _Player(super.params) : super.implementation();

  final load = Completer<void>();
  final scripts = <String>[];
  Color? background;
  late JavaScriptChannelParams channel;

  void ready() =>
      channel.onMessageReceived(const JavaScriptMessage(message: 'ready'));

  @override
  Future<void> setBackgroundColor(Color color) async => background = color;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async =>
      channel = params;

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) => load.future;

  @override
  Future<void> runJavaScript(String javaScript) async =>
      scripts.add(javaScript);
}

class _Delegate extends PlatformNavigationDelegate {
  _Delegate(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(
      NavigationRequestCallback onNavigationRequest) async {}

  @override
  Future<void> setOnWebResourceError(
      WebResourceErrorCallback onWebResourceError) async {}
}

class _WhiteFrame extends PlatformWebViewWidget {
  _WhiteFrame(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(key: ValueKey('native-frame'), color: Colors.white);
}

class _Platform extends WebViewPlatform {
  late _Player current;

  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      current = _Player(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      _Delegate(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _WhiteFrame(params);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final frame = find.byKey(const ValueKey('native-frame'));
  late _Platform platform;
  late BeeDatabase db;
  late Ledger ledger;

  setUp(() async {
    WebViewPlatform.instance = platform = _Platform();
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    final repo = LocalRepository(db);
    final id = await repo.createLedger(name: 'Test', currency: 'CNY');
    ledger = (await repo.getLedgerById(id))!;
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        ledgerId: id,
        amount: 5,
        type: 'expense',
        happenedAt: Value(DateTime(2026, 1, 5))));
  });
  tearDown(() => db.close());

  Future<AppLocalizations> open(WidgetTester tester) async {
    // Keep asset decoding inside the test clock. The actual bundle and its
    // digest are covered by annual_story_test.dart.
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
    await tester.pumpWidget(ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          currentLedgerProvider.overrideWith((ref) => Stream.value(ledger)),
          currentLedgerIdProvider.overrideWith((ref) => ledger.id),
          annualReminderProvider.overrideWith((ref) async => null),
          annualClockProvider.overrideWithValue(() => DateTime(2027, 1, 1)),
        ],
        child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AnnualStoryPage(ledgerId: ledger.id, year: 2026))));
    await tester.pumpAndSettle();
    expect(frame, findsOneWidget);
    return AppLocalizations.of(tester.element(find.byType(AnnualStoryPage)));
  }

  testWidgets(
      'keep the white native frame covered until ready, then honor app visibility',
      (tester) async {
    final l = await open(tester);
    final player = platform.current;
    player.load.complete();
    await tester.pump(const Duration(seconds: 2));
    expect(player.background, const Color(0xff02050c));
    expect(find.text(l.annualInviteWait), findsOneWidget);
    expect(frame.hitTestable(), findsNothing);
    final cover = find
        .ancestor(
            of: find.text(l.annualInviteWait),
            matching: find.byType(ColoredBox))
        .first;
    expect(tester.widget<ColoredBox>(cover).color, player.background);
    expect(tester.getRect(cover), tester.getRect(frame));
    expect(player.scripts, isEmpty);
    player.ready();
    player.ready();
    await tester.pump();
    expect(frame.hitTestable(), findsOneWidget);
    expect(find.text(l.annualInviteWait), findsNothing);
    expect(player.scripts.single, contains('setAnnualActive(true)'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(player.scripts.last, contains('setAnnualActive(false)'));
    expect(frame.hitTestable(), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(player.scripts.last, contains('setAnnualActive(true)'));
    await tester.pumpWidget(const SizedBox());
    expect(player.scripts.last, contains('setAnnualActive(false)'));
  });

  testWidgets('ready in background waits for resume to start audio',
      (tester) async {
    await open(tester);
    final player = platform.current;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    player.load.complete();
    player.ready();
    await tester.pump();
    expect(frame.hitTestable(), findsNothing);
    expect(player.scripts.single, contains('setAnnualActive(false)'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(frame.hitTestable(), findsOneWidget);
    expect(player.scripts.last, contains('setAnnualActive(true)'));
  });

  testWidgets('late ready and load failure cannot reveal or cancel a retry',
      (tester) async {
    final l = await open(tester);
    final first = platform.current;
    await tester.pump(const Duration(seconds: 16));
    expect(find.text(l.annualInviteFailed), findsOneWidget);
    await tester.tap(find.text(l.annualInviteRetry));
    await tester.pumpAndSettle();
    final retry = platform.current;
    expect(retry, isNot(same(first)));
    first.ready();
    first.load.completeError(StateError('expired attempt'));
    await tester.pump();
    expect(first.scripts, isEmpty);
    expect(find.text(l.annualInviteWait), findsOneWidget);
    expect(frame.hitTestable(), findsNothing);
    retry.load.complete();
    retry.ready();
    await tester.pump(const Duration(seconds: 16));
    expect(frame.hitTestable(), findsOneWidget);
    expect(find.text(l.annualInviteFailed), findsNothing);
  });
}
