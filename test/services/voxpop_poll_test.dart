import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/home/widgets/home_reminders.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/providers/github_star_provider.dart';
import 'package:beecount/services/polls/voxpop_activity_store.dart';
import 'package:beecount/services/polls/voxpop_poll_service.dart';
import 'package:beecount/utils/app_channel.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeVoxPopClient extends VoxPopPollClient {
  _FakeVoxPopClient({this.result = const []})
      : super(baseUrl: 'https://voxpop.test', appSlug: 'beecount');

  List<VoxPopPoll> result;
  bool throwError = false;
  int calls = 0;
  String? lastChannel;
  String? lastLang;
  VoxPopActivityBatch? lastActivity;
  bool acknowledgeActivity = true;
  String? wrongAck;
  Future<void> Function()? beforeResponse;

  @override
  Future<VoxPopPollFeed> fetchActivePolls({
    required String channel,
    required String lang,
    VoxPopActivityBatch? activity,
  }) async {
    calls++;
    lastChannel = channel;
    lastLang = lang;
    lastActivity = activity;
    if (throwError) {
      throw Exception('offline');
    }
    await beforeResponse?.call();
    return VoxPopPollFeed(
      VoxPopPollClient.sortPollsByPriority(result),
      activityAck: acknowledgeActivity ? activity?.id : wrongAck,
    );
  }
}

void main() {
  group('AppChannelConfig.resolve', () {
    test('uses valid explicit override channel', () {
      expect(AppChannelConfig.resolve(overrideChannel: 'appstore'), 'appstore');
      expect(AppChannelConfig.resolve(overrideChannel: 'IPA'), 'ipa');
      expect(AppChannelConfig.resolve(overrideChannel: 'googleplay'),
          'googleplay');
    });

    test('falls back cleanly when override is empty or invalid', () {
      expect(
        AppChannelConfig.resolve(
          overrideChannel: '',
          isIOS: false,
          isGooglePlay: true,
        ),
        'googleplay',
      );
      expect(
        AppChannelConfig.resolve(
          overrideChannel: 'bad channel!',
          isIOS: true,
          isGooglePlay: false,
        ),
        'ipa',
      );
      expect(
        AppChannelConfig.resolve(
          overrideChannel: '',
          isIOS: false,
          isGooglePlay: false,
        ),
        'apk',
      );
    });
  });

  group('VoxPopPoll & VoxPopPollStore', () {
    final now = DateTime.utc(2026, 12, 1, 12, 0);
    final iosPoll = VoxPopPoll(
      id: 'ios_price',
      title: '关于 BeeCount 未来付费方式的意见调研',
      description: '纯匿名调研',
      url:
          'https://voxpop.beejz.com/p/ios_price?src=app&app=beecount&channel=appstore',
      embedUrl:
          'https://voxpop.beejz.com/embed/ios_price?src=app&chrome=app&app=beecount&channel=appstore',
      targeted: true,
      closeAt: DateTime.utc(2026, 12, 31).millisecondsSinceEpoch ~/ 1000,
    );
    final universalPoll = VoxPopPoll(
      id: 'universal_exp',
      title: 'BeeCount 使用体验打分与意见征集',
      url:
          'https://voxpop.beejz.com/p/universal_exp?src=app&app=beecount&channel=appstore',
      embedUrl:
          'https://voxpop.beejz.com/embed/universal_exp?src=app&chrome=app&app=beecount&channel=appstore',
      targeted: false,
    );
    final expiredPoll = VoxPopPoll(
      id: 'expired_poll',
      title: '已截止问卷',
      url: 'https://voxpop.beejz.com/p/expired_poll',
      closeAt: DateTime.utc(2026, 11, 1).millisecondsSinceEpoch ~/ 1000,
    );

    test('buildEmbedUri always overrides accent with app primary color', () {
      final coloredPoll = VoxPopPoll(
        id: 'ios_price',
        title: iosPoll.title,
        url: iosPoll.url,
        embedUrl: '${iosPoll.embedUrl}&accent=f8c91c',
        accent: '#f8c91c',
        targeted: true,
      );
      final uri = coloredPoll.buildEmbedUri(dark: true, primaryHex: '3b82f6');
      expect(uri.path, '/embed/ios_price');
      expect(uri.queryParameters['theme'], 'dark');
      expect(uri.queryParameters['chrome'], 'app');
      expect(uri.queryParameters['accent'], '3b82f6');
      expect(uri.queryParameters['channel'], 'appstore');
      expect(uri.queryParameters.containsKey('background'), isFalse);
    });

    test('requests a transparent background only for a skinned app embed', () {
      final uri = universalPoll.buildEmbedUri(
        dark: true,
        primaryHex: '3b82f6',
        transparentBackground: true,
      );
      expect(uri.queryParameters['background'], 'transparent');
      expect(uri.queryParameters['chrome'], 'app');
      expect(uri.queryParameters['channel'], 'appstore');
      expect(universalPoll.buildBrowserUri().queryParameters['background'],
          isNull);
    });

    test('prioritizes targeted poll and enforces 24h banner cooldown',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = VoxPopPollStore(prefs);
      final polls = [universalPoll, expiredPoll, iosPoll];

      // Targeted poll wins over untargeted universal poll
      final first = VoxPopPollStore.selectHomeBannerPoll(
        polls: polls,
        dismissedIds: const {},
        votedIds: const {},
        bannerCooldownAt: null,
        now: now,
      );
      expect(first?.id, 'ios_price');

      // Dismissing poll #1 starts 24h cooldown -> poll #2 does NOT immediately pop
      final dismissed = await store.recordDismissed('ios_price', now);
      final duringCooldown = VoxPopPollStore.selectHomeBannerPoll(
        polls: polls,
        dismissedIds: dismissed,
        votedIds: const {},
        bannerCooldownAt: store.readBannerCooldownAt(),
        now: now.add(const Duration(hours: 12)),
      );
      expect(duringCooldown, isNull);

      // After 24h cooldown, universal poll becomes eligible
      final afterCooldown = VoxPopPollStore.selectHomeBannerPoll(
        polls: polls,
        dismissedIds: dismissed,
        votedIds: const {},
        bannerCooldownAt: store.readBannerCooldownAt(),
        now: now.add(const Duration(hours: 25)),
      );
      expect(afterCooldown?.id, 'universal_exp');
    });

    test('notifier throttles fetches to 30m and stays silent on error',
        () async {
      SharedPreferences.setMockInitialValues({});
      var current = now;
      final client = _FakeVoxPopClient(result: [universalPoll, iosPoll]);
      final notifier = VoxPopPollNotifier(
        client: client,
        channel: 'appstore',
        clock: () => current,
      );

      await notifier.refreshIfNeeded(locale: const Locale('zh'));
      expect(client.calls, 1);
      expect(client.lastChannel, 'appstore');
      expect(client.lastLang, 'zh');
      expect(notifier.state.polls.first.id, 'ios_price');

      // 10 minutes later -> throttled
      current = current.add(const Duration(minutes: 10));
      await notifier.refreshIfNeeded(locale: const Locale('zh'));
      expect(client.calls, 1);

      // 35 minutes later with error -> fails silently, keeps cached polls
      current = current.add(const Duration(minutes: 35));
      client.throwError = true;
      await notifier.refreshIfNeeded(locale: const Locale('en'));
      expect(client.calls, 2);
      expect(client.lastLang, 'en');
      expect(notifier.state.polls.length, 2);
    });
  });

  group('Poll UI integration (HomeReminders & MinePage)', () {
    final now = DateTime.utc(2026, 12, 10, 12, 0);
    final iosPoll = VoxPopPoll(
      id: 'ios_price',
      title: '关于 BeeCount 未来付费方式的意见调研',
      description: '纯匿名调研',
      url:
          'https://voxpop.beejz.com/p/ios_price?src=app&app=beecount&channel=appstore',
      embedUrl:
          'https://voxpop.beejz.com/embed/ios_price?src=app&chrome=app&app=beecount&channel=appstore',
      targeted: true,
    );
    final universalPoll = VoxPopPoll(
      id: 'universal_exp',
      title: 'BeeCount 使用体验打分与意见征集',
      description: '长期开放',
      url:
          'https://voxpop.beejz.com/p/universal_exp?src=app&app=beecount&channel=appstore',
      embedUrl:
          'https://voxpop.beejz.com/embed/universal_exp?src=app&chrome=app&app=beecount&channel=appstore',
      targeted: false,
    );

    Widget wrapApp(
      Widget child, {
      required List<Override> overrides,
      Locale locale = const Locale('zh'),
      Key? scopeKey,
    }) {
      return ProviderScope(
        key: scopeKey,
        overrides: overrides,
        child: MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: beeTheme(),
          home: Scaffold(body: child),
        ),
      );
    }

    testWidgets(
        'HomeReminders shows single targeted poll and cools down on dismiss',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        HomeReminderPolicy.budgetKey: true,
      });
      final fakeClient = _FakeVoxPopClient(result: [universalPoll, iosPoll]);
      final notifier = VoxPopPollNotifier(
        client: fakeClient,
        channel: 'appstore',
        clock: () => now,
      );
      await notifier.refreshIfNeeded(locale: const Locale('zh'), force: true);

      VoxPopPoll? tapped;
      await tester.pumpWidget(wrapApp(
        HomeReminders(
          now: now,
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onPoll: (p) => tapped = p,
        ),
        overrides: [
          voxPopPollStateProvider.overrideWith((_) => notifier),
          budgetOverviewProvider.overrideWith((_) async => null),
        ],
      ));
      await tester.pumpAndSettle();

      // Only the targeted iOS poll banner is shown, with multi-poll hint
      expect(find.byKey(const ValueKey('home-poll-banner-ios_price')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('home-poll-banner-universal_exp')),
          findsNothing);
      expect(find.text('官方投票 · 共 2 份进行中'), findsOneWidget);

      // Tap vote action
      await tester.tap(find.text('去投票'));
      await tester.pump();
      expect(tapped?.id, 'ios_price');

      // Dismiss banner -> enters 24h cooldown, universal poll does NOT pop up immediately
      final closeTooltip = MaterialLocalizations.of(
        tester.element(find.byType(HomeReminders)),
      ).closeButtonTooltip;
      await tester.tap(find.byTooltip(closeTooltip));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-poll-banner-ios_price')),
          findsNothing);
      expect(find.byKey(const ValueKey('home-poll-banner-universal_exp')),
          findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
        'MinePage hides entry when empty and opens multi-poll sheet when 2 polls exist',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final emptyNotifier = VoxPopPollNotifier(
        client: _FakeVoxPopClient(result: const []),
        channel: 'apk',
        clock: () => now,
      );

      await tester.pumpWidget(wrapApp(
        const MinePage(),
        overrides: [
          voxPopPollStateProvider.overrideWith((_) => emptyNotifier),
          githubStarCountProvider.overrideWith((_) async => 100),
        ],
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mine-voxpop-polls')), findsNothing);

      // Now load 2 active polls on iOS App Store
      final multiNotifier = VoxPopPollNotifier(
        client: _FakeVoxPopClient(result: [universalPoll, iosPoll]),
        channel: 'appstore',
        clock: () => now,
      );
      await multiNotifier.refreshIfNeeded(
          locale: const Locale('zh'), force: true);

      await tester.pumpWidget(wrapApp(
        const MinePage(),
        scopeKey: const ValueKey('mine-multi'),
        overrides: [
          voxPopPollStateProvider.overrideWith((_) => multiNotifier),
          githubStarCountProvider.overrideWith((_) async => 100),
        ],
      ));
      await tester.pumpAndSettle();

      final rowFinder = find.byKey(const ValueKey('mine-voxpop-polls'));
      await tester.scrollUntilVisible(rowFinder, 200);
      expect(rowFinder, findsOneWidget);
      expect(find.text('产品投票'), findsOneWidget);
      expect(find.text('2 项待参与'), findsOneWidget);

      // Tap opens multi-poll bottom sheet listing both polls
      await tester.tap(rowFinder);
      await tester.pumpAndSettle();
      expect(find.text('进行中的投票 (2)'), findsOneWidget);
      expect(find.byKey(const ValueKey('poll-sheet-item-ios_price')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('poll-sheet-item-universal_exp')),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('Localizations render correctly in zh_TW and en',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final notifier = VoxPopPollNotifier(
        client: _FakeVoxPopClient(result: [universalPoll, iosPoll]),
        channel: 'appstore',
        clock: () => now,
      );
      await notifier.refreshIfNeeded(locale: const Locale('en'), force: true);

      for (final (locale, expectedTitle, expectedBadge) in [
        (const Locale('zh', 'TW'), '產品投票', '2 項待參與'),
        (const Locale('en'), 'Product Polls', '2 to vote'),
      ]) {
        await tester.pumpWidget(wrapApp(
          const MinePage(),
          locale: locale,
          overrides: [
            voxPopPollStateProvider.overrideWith((_) => notifier),
            githubStarCountProvider.overrideWith((_) async => 100),
          ],
        ));
        await tester.pumpAndSettle();
        final rowFinder = find.byKey(const ValueKey('mine-voxpop-polls'));
        await tester.scrollUntilVisible(rowFinder, 200);
        expect(find.text(expectedTitle), findsOneWidget);
        expect(find.text(expectedBadge), findsOneWidget);
      }
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('Anonymous activity batches', () {
    const locale = Locale('zh');

    test('poll discovery works when activity is disabled', () async {
      SharedPreferences.setMockInitialValues({});
      final client = _FakeVoxPopClient();
      final notifier = VoxPopPollNotifier(client: client, channel: 'appstore');
      addTearDown(notifier.dispose);

      await notifier.recordAppOpen(isColdStart: true);
      await notifier.refreshIfNeeded(locale: locale);

      expect(client.calls, 1);
      expect(client.lastActivity, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().where((key) => key.startsWith('voxpop_activity')),
          isEmpty);
    });

    test(
        'retries identical persisted data until acknowledged and keeps new opens',
        () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime.utc(2026, 12, 1, 9);
      final client = _FakeVoxPopClient(result: const [
        VoxPopPoll(
            id: 'test', title: 'Poll', url: 'https://voxpop.test/p/test'),
      ]);
      VoxPopPollNotifier openNotifier() => VoxPopPollNotifier(
            client: client,
            channel: 'appstore',
            activityEnabled: true,
            clock: () => now,
          );

      final notifier = openNotifier();
      await notifier.recordAppOpen(isColdStart: true);
      now = now.add(const Duration(minutes: 2));
      await notifier.recordAppOpen(isColdStart: false);
      now = now.add(const Duration(minutes: 10));
      await notifier.recordAppOpen(isColdStart: false);

      client.throwError = true;
      await notifier.refreshIfNeeded(locale: locale);
      final first = client.lastActivity!;
      expect(first.toQueryParameters()['activity_days'], '2026-12-01:2:111');
      notifier.dispose();

      // Restore persisted state after the sender goes away.
      await (await SharedPreferences.getInstance()).reload();
      final restarted = openNotifier();
      addTearDown(restarted.dispose);
      client.throwError = false;
      client.acknowledgeActivity = false;
      await restarted.refreshIfNeeded(locale: locale);
      expect(
          client.lastActivity!.toQueryParameters(), first.toQueryParameters());
      expect(restarted.state.activePolls(now).single.id, 'test');

      client.wrongAck = 'unexpected-batch';
      now = now.add(const Duration(minutes: 30));
      await restarted.refreshIfNeeded(locale: locale);
      expect(
          client.lastActivity!.toQueryParameters(), first.toQueryParameters());

      client.acknowledgeActivity = true;
      client.beforeResponse = () => restarted.recordAppOpen(isColdStart: false);
      now = now.add(const Duration(minutes: 30));
      await restarted.refreshIfNeeded(locale: locale);
      expect(
          client.lastActivity!.toQueryParameters(), first.toQueryParameters());

      client.beforeResponse = null;
      now = now.add(const Duration(minutes: 30));
      await restarted.refreshIfNeeded(locale: locale);
      final next = client.lastActivity!;
      expect(next.id, isNot(first.id));
      expect(next.toQueryParameters()['activity_days'], '2026-12-01:1:000');

      await restarted.refreshIfNeeded(locale: locale, force: true);
      expect(client.lastActivity, isNull);
    });

    test('includes offline days with their own UTC week and month flags',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = VoxPopActivityStore(
        prefs,
        baseUrl: 'https://voxpop.test',
        app: 'beecount',
        channel: 'apk',
      );
      await store.recordOpen(DateTime.utc(2026, 12, 20), isColdStart: true);
      await store.recordOpen(DateTime.utc(2026, 12, 31, 23, 59),
          isColdStart: true);
      await store.recordOpen(DateTime.utc(2027, 1, 1), isColdStart: false);
      await store.recordOpen(DateTime.utc(2027, 1, 4), isColdStart: true);
      final batch = (await store.prepare(DateTime.utc(2027, 1, 4)))!;
      expect(
        batch.toQueryParameters()['activity_days'],
        '2026-12-31:1:111,2027-01-01:1:101,2027-01-04:1:110',
      );

      final otherServer = VoxPopActivityStore(
        prefs,
        baseUrl: 'https://other.test',
        app: 'beecount',
        channel: 'apk',
      );
      expect(await otherServer.prepare(DateTime.utc(2027, 1, 4)), isNull);
      expect(await store.prepare(DateTime.utc(2027, 1, 12)), isNull);
    });

    test(
        'sends the saved batch and reads the discovery response acknowledgment',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = VoxPopActivityStore(
        prefs,
        baseUrl: 'https://voxpop.test',
        app: 'beecount',
        channel: 'apk',
      );
      final now = DateTime.utc(2026, 12, 4);
      await store.recordOpen(now, isColdStart: true);
      final batch = (await store.prepare(now))!;
      final httpClient = dio.Dio();
      addTearDown(httpClient.close);
      httpClient.interceptors.add(dio.InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, '/api/app/polls');
          expect(request.uri.queryParameters, {
            'app': 'beecount',
            'channel': 'apk',
            'lang': 'en',
            'activity_id': batch.id,
            'activity_days': '2026-12-04:1:111',
          });
          handler.resolve(dio.Response(
            requestOptions: request,
            statusCode: 200,
            data: {'polls': [], 'activityAck': batch.id},
          ));
        },
      ));
      final client =
          VoxPopPollClient(dio: httpClient, baseUrl: 'https://voxpop.test');
      final feed = await client.fetchActivePolls(
        channel: 'apk',
        lang: 'en',
        activity: batch,
      );
      expect(feed.activityAck, batch.id);
    });
  });
}
