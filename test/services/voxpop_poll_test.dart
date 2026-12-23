import 'dart:convert';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/home/widgets/home_reminders.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/providers/github_star_provider.dart';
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

  @override
  Future<VoxPopPollFeed> fetchActivePolls({
    required String channel,
    required String lang,
  }) async {
    calls++;
    lastChannel = channel;
    lastLang = lang;
    if (throwError) {
      throw Exception('offline');
    }
    return VoxPopPollFeed(VoxPopPollClient.sortPollsByPriority(result));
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

    test('notifier throttles fetches to 3h and stays silent on error',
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

      // 1 hour later -> still throttled
      current = now.add(const Duration(hours: 1));
      await notifier.refreshIfNeeded(locale: const Locale('zh'));
      expect(client.calls, 1);

      // 2 hours 59 minutes later -> still throttled
      current = now.add(const Duration(hours: 2, minutes: 59));
      await notifier.refreshIfNeeded(locale: const Locale('zh'));
      expect(client.calls, 1);

      // 3 hours 5 minutes later with error -> fetches, fails silently, keeps cached polls
      current = now.add(const Duration(hours: 3, minutes: 5));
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

  group('VoxPopPollClient discovery request & legacy cleanup', () {
    test('fetchActivePolls only sends app, channel, and lang query parameters',
        () async {
      final httpClient = dio.Dio();
      addTearDown(httpClient.close);
      Map<String, String>? capturedQuery;
      httpClient.interceptors.add(dio.InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.path, '/api/app/polls');
          capturedQuery = request.uri.queryParameters;
          handler.resolve(dio.Response(
            requestOptions: request,
            statusCode: 200,
            data: {
              'polls': [
                {
                  'id': 'universal_exp',
                  'title': 'BeeCount Poll',
                  'url': 'https://voxpop.test/p/universal_exp',
                },
              ],
            },
          ));
        },
      ));
      final client =
          VoxPopPollClient(dio: httpClient, baseUrl: 'https://voxpop.test');
      final feed = await client.fetchActivePolls(
        channel: 'apk',
        lang: 'en',
      );
      expect(capturedQuery, {
        'app': 'beecount',
        'channel': 'apk',
        'lang': 'en',
      });
      expect(feed.polls.map((p) => p.id), ['universal_exp']);
    });

    test(
        'loadCached cleans legacy voxpop_activity keys without affecting cached polls',
        () async {
      const cachedPoll = VoxPopPoll(
        id: 'cached_poll',
        title: '缓存问卷',
        url: 'https://voxpop.test/p/cached_poll',
      );
      SharedPreferences.setMockInitialValues({
        VoxPopPollStore.cachedPollsKey: jsonEncode([cachedPoll.toJson()]),
        'voxpop_activity_v2:https://voxpop.beejz.com/beecount/appstore':
            '{"pending":{"2026-12-01":2}}',
        'voxpop_activity_v2:https://voxpop.test/beecount/apk':
            '{"pending":{"2026-12-02":1}}',
        'unrelated_pref_key': 'keep_me',
      });
      final notifier = VoxPopPollNotifier(
        client: _FakeVoxPopClient(),
        channel: 'appstore',
      );
      addTearDown(notifier.dispose);

      await notifier.loadCached();

      expect(notifier.state.loaded, isTrue);
      expect(notifier.state.polls.map((p) => p.id), ['cached_poll']);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('voxpop_activity_')),
        isEmpty,
      );
      expect(prefs.getString(VoxPopPollStore.cachedPollsKey), isNotNull);
      expect(prefs.getString('unrelated_pref_key'), 'keep_me');
    });
  });
}
