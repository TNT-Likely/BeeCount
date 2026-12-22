import 'dart:convert';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/home/widgets/home_reminders.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/providers/github_star_provider.dart';
import 'package:beecount/services/polls/voxpop_activity_store.dart';
import 'package:beecount/services/polls/voxpop_poll_service.dart';
import 'package:beecount/services/update/app_update_manifest.dart';
import 'package:beecount/services/update/app_update_service.dart';
import 'package:beecount/services/update/update_checker.dart';
import 'package:beecount/utils/app_version.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _release = 'https://github.com/TNT-Likely/BeeCount/releases/download';

/// 官网清单里每个安装包是 `{ "url", "size" }`；测试里用字符串简写。
Map<String, dynamic> _manifestJson({
  String version = '4.1.2',
  Map<String, dynamic> apk = const {
    'arm64-v8a': '$_release/4.1.2/beecount-4.1.2.apk',
    'universal': '$_release/4.1.2/beecount-4.1.2-universal.apk',
  },
}) =>
    {
      'version': version,
      'publishedAt': '2026-12-19T10:00:00Z',
      'notes': {
        'zh': '修复内置计算器问题',
        'en': 'Fix calculator and ledger export',
      },
      'apk': {
        for (final entry in apk.entries)
          entry.key: entry.value is Map
              ? entry.value
              : {'url': entry.value, 'size': 25531292},
      },
      'minSupportedVersion': '0.0.0',
      'force': false,
    };

class _FakeClient extends AppUpdateClient {
  _FakeClient({this.result})
      : super(
            dio: dio.Dio(), manifestUrl: 'https://latest.test/app-latest.json');

  AppUpdateManifest? result;
  bool throwError = false;
  int calls = 0;

  @override
  Future<AppUpdateManifest?> fetch() async {
    calls++;
    if (throwError) throw Exception('offline');
    return result;
  }
}

class _FakePollClient extends VoxPopPollClient {
  _FakePollClient(this.polls) : super(baseUrl: 'https://voxpop.test');

  final List<VoxPopPoll> polls;

  @override
  Future<VoxPopPollFeed> fetchActivePolls({
    required String channel,
    required String lang,
    VoxPopActivityBatch? activity,
  }) async =>
      VoxPopPollFeed(polls);
}

void main() {
  final now = DateTime.utc(2026, 12, 19, 12, 0);
  final poll = VoxPopPoll(
    id: 'universal_exp',
    title: 'BeeCount 使用体验打分与意见征集',
    url: 'https://voxpop.beejz.com/p/universal_exp',
  );

  group('app version helpers', () {
    test('delegates to the shared comparison and keeps v/dev- prefixes', () {
      int? compare(String a, String b) =>
          UpdateChecker.compareVersionNames(a, b);
      expect(compare('4.1.2', 'v4.1.1'), greaterThan(0));
      expect(compare('4.1.2', 'dev-4.1.2'), 0);
      expect(compare('manual-abc1234', '4.1.1'), isNull);
      expect(
          compareAppVersionNames('4.1.0-beta.2', '4.1.0-beta.10'), lessThan(0));
      expect(normalizeAppVersion('v4.1.1'), '4.1.1');
      expect(normalizeAppVersion('dev-0.0.1'), '0.0.1');
    });
  });

  group('AppUpdateManifest', () {
    test('parses the published website manifest shape verbatim', () {
      // Same structure as BeeCount-Website static/app-latest.json.
      const published = '''
{
  "version": "4.1.1",
  "publishedAt": "2026-12-04T13:00:10Z",
  "notes": {
    "zh": "洞察页新增自定义时间洞察",
    "zh-TW": "洞察頁新增自訂時間洞察",
    "en": "Custom time insights"
  },
  "apk": {
    "arm64-v8a": {"url": "$_release/4.1.1/beecount-4.1.1.apk", "size": 25531292},
    "armeabi-v7a": {"url": "$_release/4.1.1/beecount-4.1.1-armeabi-v7a.apk", "size": 26003074},
    "x86_64": {"url": "$_release/4.1.1/beecount-4.1.1-x86_64.apk", "size": 25693671},
    "universal": {"url": "$_release/4.1.1/beecount-4.1.1-universal.apk", "size": 55649061}
  },
  "minSupportedVersion": "0.0.0",
  "force": false
}
''';
      final manifest = AppUpdateManifest.tryParse(jsonDecode(published))!;
      expect(manifest.version, '4.1.1');
      expect(manifest.publishedAt, '2026-12-04T13:00:10Z');
      expect(manifest.apkFor(['arm64-v8a', 'armeabi-v7a']).toString(),
          '$_release/4.1.1/beecount-4.1.1.apk');
      expect(manifest.apkFor(['x86_64', 'arm64-v8a']).toString(),
          '$_release/4.1.1/beecount-4.1.1-x86_64.apk');
      expect(manifest.apkFor(['riscv64']).toString(),
          '$_release/4.1.1/beecount-4.1.1-universal.apk');
      expect(manifest.noteFor('zh', 'TW'), '洞察頁新增自訂時間洞察');
      expect(manifest.noteFor('zh'), '洞察页新增自定义时间洞察');
      expect(manifest.noteFor('en'), 'Custom time insights');
    });

    test('ignores package entries that are not { url } objects', () {
      expect(
        AppUpdateManifest.tryParse({
          ..._manifestJson(),
          'apk': {'arm64-v8a': '$_release/4.1.2/beecount-4.1.2.apk'},
        }),
        isNull,
      );
      expect(
        AppUpdateManifest.tryParse({
          ..._manifestJson(),
          'apk': {
            'arm64-v8a': {'size': 25531292},
          },
        }),
        isNull,
      );
    });

    test('parses notes and picks the package by device ABI order', () {
      final manifest = AppUpdateManifest.tryParse(_manifestJson(apk: {
        'arm64-v8a': '$_release/4.1.2/beecount-4.1.2.apk',
        'armeabi-v7a': '$_release/4.1.2/beecount-4.1.2-armeabi-v7a.apk',
        'universal': '$_release/4.1.2/beecount-4.1.2-universal.apk',
      }))!;
      expect(manifest.version, '4.1.2');
      expect(manifest.publishedAt, '2026-12-19T10:00:00Z');
      expect(
        manifest.apkFor(['arm64-v8a', 'armeabi-v7a']).toString(),
        '$_release/4.1.2/beecount-4.1.2.apk',
      );
      expect(
        manifest.apkFor(['armeabi-v7a', 'arm64-v8a']).toString(),
        '$_release/4.1.2/beecount-4.1.2-armeabi-v7a.apk',
      );
      // x86_64 has no dedicated package: fall back to universal
      expect(
        manifest.apkFor(['x86_64']).toString(),
        '$_release/4.1.2/beecount-4.1.2-universal.apk',
      );
    });

    test('resolves Traditional Chinese, Simplified Chinese and other locales',
        () {
      final manifest = AppUpdateManifest.tryParse({
        ..._manifestJson(),
        'notes': {'zh': '简中摘要', 'zh-TW': '繁中摘要', 'en': 'English summary'},
      })!;
      expect(manifest.noteFor('zh'), '简中摘要');
      expect(manifest.noteFor('zh', 'CN'), '简中摘要');
      expect(manifest.noteFor('zh', 'TW'), '繁中摘要');
      expect(manifest.noteFor('zh', 'HK'), '繁中摘要');
      expect(manifest.noteFor('en', 'US'), 'English summary');
      // Korean and Russian fall back to English, then Chinese
      expect(manifest.noteFor('ko'), 'English summary');
      final zhOnly = AppUpdateManifest.tryParse({
        ..._manifestJson(),
        'notes': {'zh': '仅简中'},
      })!;
      expect(zhOnly.noteFor('zh', 'TW'), '仅简中');
      expect(zhOnly.noteFor('en'), '仅简中');
      expect(
        AppUpdateManifest.tryParse({..._manifestJson(), 'notes': {}})
            ?.noteFor('zh'),
        isNull,
      );
    });

    test('rejects a missing or malformed version and a missing apk map', () {
      expect(AppUpdateManifest.tryParse('not a map'), isNull);
      expect(AppUpdateManifest.tryParse({..._manifestJson(), 'version': ''}),
          isNull);
      expect(
          AppUpdateManifest.tryParse({..._manifestJson(), 'version': 'latest'}),
          isNull);
      expect(AppUpdateManifest.tryParse({..._manifestJson(), 'version': 4}),
          isNull);
      expect(
          AppUpdateManifest.tryParse({..._manifestJson(), 'apk': 'x'}), isNull);
    });

    test('only trusts GitHub Release download URLs', () {
      final manifest = AppUpdateManifest.tryParse(_manifestJson(apk: {
        'arm64-v8a': '$_release/4.1.2/beecount-4.1.2.apk',
        'armeabi-v7a': 'https://evil.example/beecount-4.1.2.apk',
        'x86_64':
            'http://github.com/TNT-Likely/BeeCount/releases/download/4.1.2/a.apk',
        'universal':
            'https://github.com.evil.example/TNT-Likely/BeeCount/releases/download/4.1.2/a.apk',
        'other': 'https://github.com/Other/Other/releases/download/1.0.0/a.apk',
        'user':
            'https://x@github.com/TNT-Likely/BeeCount/releases/download/4.1.2/a.apk',
      }))!;
      expect(manifest.apks.keys, ['arm64-v8a']);
      // Every entry untrusted -> no usable manifest
      expect(
        AppUpdateManifest.tryParse({
          ..._manifestJson(),
          'apk': {'arm64-v8a': 'https://evil.example/a.apk'},
        }),
        isNull,
      );
      // A build that overrides the manifest URL also owns its download host.
      expect(
        AppUpdateManifest.tryParse(
          _manifestJson(apk: {'arm64-v8a': 'http://10.0.2.2:8765/a.apk'}),
          trustDownloadHost: true,
        )?.apks.keys,
        ['arm64-v8a'],
      );
      expect(
        AppUpdateManifest.tryParse(
          _manifestJson(apk: {'arm64-v8a': 'file:///data/a.apk'}),
          trustDownloadHost: true,
        ),
        isNull,
      );
    });

    test('round-trips through JSON for the local cache', () {
      final manifest = AppUpdateManifest.tryParse(_manifestJson())!;
      final restored = AppUpdateManifest.tryParse(
          jsonDecode(jsonEncode(manifest.toJson())))!;
      expect(restored.version, manifest.version);
      expect(restored.publishedAt, manifest.publishedAt);
      expect(restored.notes, manifest.notes);
      expect(restored.apks.toString(), manifest.apks.toString());
    });
  });

  group('AppUpdateClient', () {
    test('requests the manifest without identifiers and parses it', () async {
      final httpClient = dio.Dio();
      addTearDown(httpClient.close);
      httpClient.interceptors.add(dio.InterceptorsWrapper(
        onRequest: (request, handler) {
          expect(request.uri.toString(), 'https://latest.test/app-latest.json');
          expect(request.queryParameters, isEmpty);
          expect(request.headers['accept'], 'application/json');
          expect(request.headers['cache-control'], 'no-cache');
          handler.resolve(dio.Response(
            requestOptions: request,
            statusCode: 200,
            data: jsonEncode(_manifestJson()),
          ));
        },
      ));
      final client = AppUpdateClient(
          dio: httpClient, manifestUrl: 'https://latest.test/app-latest.json');
      final manifest = await client.fetch();
      expect(manifest?.version, '4.1.2');
      expect(
        manifest?.apks['arm64-v8a'].toString(),
        '$_release/4.1.2/beecount-4.1.2.apk',
      );
    });

    test('throws on non-200 and returns null for an unusable manifest',
        () async {
      final httpClient = dio.Dio();
      addTearDown(httpClient.close);
      var status = 404;
      var body = jsonEncode(_manifestJson());
      httpClient.interceptors.add(dio.InterceptorsWrapper(
        onRequest: (request, handler) => handler.resolve(dio.Response(
          requestOptions: request,
          statusCode: status,
          data: body,
        )),
      ));
      final client = AppUpdateClient(
          dio: httpClient, manifestUrl: 'https://latest.test/app-latest.json');
      await expectLater(client.fetch(), throwsA(isA<dio.DioException>()));

      status = 200;
      body = jsonEncode({'version': '4.1.2'});
      expect(await client.fetch(), isNull);
    });
  });

  group('AppUpdateStore', () {
    test('throttles by the last attempt and keeps snooze per version',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = AppUpdateStore(prefs);
      expect(store.shouldCheck(now), isTrue);
      await store.recordCheck(now);
      expect(store.shouldCheck(now.add(const Duration(hours: 5))), isFalse);
      expect(store.shouldCheck(now.add(const Duration(hours: 6))), isTrue);

      final until = now.add(AppUpdateStore.snoozeFor);
      await store.writeSnooze('4.1.2', until);
      expect(store.readSnoozedUntil('4.1.2')?.isAtSameMomentAs(until), isTrue);
      // A leftover snooze never applies to another version or corrupt data.
      expect(store.readSnoozedUntil('4.1.3'), isNull);
      await prefs.setString(AppUpdateStore.snoozeKey, '{broken');
      expect(store.readSnoozedUntil('4.1.2'), isNull);
    });
  });

  group('AppUpdateNotifier', () {
    AppUpdateNotifier build(_FakeClient client, {DateTime Function()? clock}) =>
        AppUpdateNotifier(
          client: client,
          supportedAbis: () async => ['arm64-v8a'],
          installedVersion: () async => '4.1.1',
          clock: clock ?? () => now,
        );

    test('a disabled build never reads or requests anything', () async {
      SharedPreferences.setMockInitialValues({});
      final client =
          _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson()));
      final notifier = AppUpdateNotifier(client: client, enabled: false);
      addTearDown(notifier.dispose);

      await notifier.loadCached();
      await notifier.refreshIfEligible();
      expect(client.calls, 0);
      expect(notifier.state.loaded, isTrue);
      expect(notifier.state.available, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getKeys().where((key) => key.startsWith('app_update')),
          isEmpty);
    });

    test('stores a newer release and offers it until it is snoozed', () async {
      SharedPreferences.setMockInitialValues({});
      var current = now;
      final client =
          _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson()));
      final notifier = build(client, clock: () => current);
      addTearDown(notifier.dispose);

      await notifier.refreshIfEligible();
      expect(client.calls, 1);
      final state = notifier.state;
      expect(state.loaded, isTrue);
      expect(state.available?.version, '4.1.2');
      expect(
        state.downloadUrl.toString(),
        '$_release/4.1.2/beecount-4.1.2.apk',
      );
      final offer = state.offer(const Locale('zh'), current)!;
      expect(offer.notes, '修复内置计算器问题');
      expect(
        state.offer(const Locale('en'), current)?.notes,
        'Fix calculator and ledger export',
      );

      final prefs = await SharedPreferences.getInstance();
      expect(
          jsonDecode(prefs.getString(AppUpdateStore.availableKey)!)['version'],
          '4.1.2');

      // Close the reminder: hidden for 7 days for this version only.
      await notifier.snooze();
      expect(notifier.state.shouldRemind(current), isFalse);
      expect(notifier.state.available?.version, '4.1.2');
      expect(notifier.state.shouldRemind(current.add(const Duration(days: 6))),
          isFalse);
      expect(notifier.state.shouldRemind(current.add(const Duration(days: 7))),
          isTrue);

      // A fresh notifier restores both the cached release and the snooze offline.
      final restarted = build(_FakeClient());
      addTearDown(restarted.dispose);
      await restarted.loadCached();
      expect(restarted.state.loaded, isTrue);
      expect(restarted.state.available?.version, '4.1.2');
      expect(restarted.state.shouldRemind(current), isFalse);

      // A newer release resets the snooze of the previous version.
      client.result =
          AppUpdateManifest.tryParse(_manifestJson(version: '4.1.3'));
      current = current.add(const Duration(hours: 7));
      await notifier.refreshIfEligible();
      expect(notifier.state.available?.version, '4.1.3');
      expect(notifier.state.shouldRemind(current), isTrue);
    });

    test('keeps the snooze of a version that returns after a newer one',
        () async {
      SharedPreferences.setMockInitialValues({});
      final client =
          _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson()));
      final notifier = build(client);
      addTearDown(notifier.dispose);

      await notifier.refreshIfEligible(force: true);
      await notifier.snooze();
      expect(notifier.state.shouldRemind(now), isFalse);

      // A newer release replaces the snoozed one and is shown at once.
      client.result =
          AppUpdateManifest.tryParse(_manifestJson(version: '4.1.3'));
      await notifier.refreshIfEligible(force: true);
      expect(notifier.state.available?.version, '4.1.3');
      expect(notifier.state.shouldRemind(now), isTrue);

      // The manifest rolls back to 4.1.2: its earlier snooze applies again...
      client.result = AppUpdateManifest.tryParse(_manifestJson());
      await notifier.refreshIfEligible(force: true);
      expect(notifier.state.available?.version, '4.1.2');
      expect(notifier.state.shouldRemind(now), isFalse);
      // ...until the seven days are over.
      expect(notifier.state.shouldRemind(now.add(AppUpdateStore.snoozeFor)),
          isTrue);

      // Another version that was never snoozed is still shown.
      client.result =
          AppUpdateManifest.tryParse(_manifestJson(version: '4.1.4'));
      await notifier.refreshIfEligible(force: true);
      expect(notifier.state.available?.version, '4.1.4');
      expect(notifier.state.shouldRemind(now), isTrue);
    });

    test('throttles to one attempt per 6 hours and counts failures', () async {
      SharedPreferences.setMockInitialValues({});
      var current = now;
      final client =
          _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson()));
      final notifier = build(client, clock: () => current);
      addTearDown(notifier.dispose);

      await notifier.refreshIfEligible();
      expect(client.calls, 1);

      // Back to foreground a few minutes later: no second request.
      current = current.add(const Duration(minutes: 10));
      await notifier.refreshIfEligible();
      expect(client.calls, 1);

      // Offline after the interval: silent, keeps the cached release, and the
      // failed attempt is throttled too.
      current = current.add(const Duration(hours: 6));
      client.throwError = true;
      await notifier.refreshIfEligible();
      expect(client.calls, 2);
      expect(notifier.state.available?.version, '4.1.2');
      await notifier.refreshIfEligible();
      expect(client.calls, 2);

      // An unusable manifest is ignored rather than clearing the reminder.
      current = current.add(const Duration(hours: 6));
      client.throwError = false;
      client.result = null;
      await notifier.refreshIfEligible();
      expect(notifier.state.available?.version, '4.1.2');
    });

    test('clears the reminder once the installed version catches up', () async {
      SharedPreferences.setMockInitialValues({
        AppUpdateStore.availableKey: jsonEncode(
            AppUpdateManifest.tryParse(_manifestJson(version: '4.1.0'))!
                .toJson()),
        AppUpdateStore.lastCheckKey: now.millisecondsSinceEpoch -
            const Duration(hours: 1).inMilliseconds,
      });
      final client = _FakeClient();
      final notifier = AppUpdateNotifier(
        client: client,
        supportedAbis: () async => ['arm64-v8a'],
        installedVersion: () async => '4.1.1',
        clock: () => now,
      );
      addTearDown(notifier.dispose);

      // The cached release is older than the installed app: no reminder, and
      // no network request is needed to hide it.
      await notifier.loadCached();
      expect(notifier.state.available, isNull);
      await notifier.refreshIfEligible();
      expect(client.calls, 0);

      // An equal version clears a previously stored release as well.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppUpdateStore.availableKey,
          jsonEncode(AppUpdateManifest.tryParse(_manifestJson())!.toJson()));
      client.result =
          AppUpdateManifest.tryParse(_manifestJson(version: '4.1.1'));
      await notifier.refreshIfEligible(force: true);
      expect(notifier.state.available, isNull);
      expect(prefs.getString(AppUpdateStore.availableKey), isNull);
    });

    test('does not remind when no package matches the device', () async {
      SharedPreferences.setMockInitialValues({});
      final client = _FakeClient(
          result: AppUpdateManifest.tryParse(_manifestJson(
        apk: {'armeabi-v7a': '$_release/4.1.2/beecount-4.1.2-armeabi-v7a.apk'},
      )));
      final notifier = AppUpdateNotifier(
        client: client,
        supportedAbis: () async => ['x86_64'],
        installedVersion: () async => '4.1.1',
        clock: () => now,
      );
      addTearDown(notifier.dispose);

      await notifier.refreshIfEligible();
      expect(notifier.state.available, isNull);
      expect(notifier.state.shouldRemind(now), isFalse);
    });
  });

  group('Reminder UI (HomeReminders & MinePage)', () {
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

    AppUpdateNotifier updateNotifier(_FakeClient client) => AppUpdateNotifier(
          client: client,
          supportedAbis: () async => ['arm64-v8a'],
          installedVersion: () async => '4.1.1',
          clock: () => now,
        );

    testWidgets(
        'HomeReminders shows the update banner instead of the poll banner, '
        'and hides it for 7 days on dismiss', (tester) async {
      SharedPreferences.setMockInitialValues({
        HomeReminderPolicy.budgetKey: true,
      });
      final client =
          _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson()));
      final notifier = updateNotifier(client);
      await notifier.refreshIfEligible();
      final pollNotifier = VoxPopPollNotifier(
        client: _FakePollClient([poll]),
        channel: 'apk',
        clock: () => now,
      );
      await pollNotifier.refreshIfNeeded(
          locale: const Locale('zh'), force: true);

      AppUpdateOffer? tapped;
      await tester.pumpWidget(wrapApp(
        HomeReminders(
          now: now,
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onPoll: (_) => fail('poll banner must yield to the update banner'),
          onUpdate: (offer) => tapped = offer,
        ),
        overrides: [
          appUpdateStateProvider.overrideWith((_) => notifier),
          voxPopPollStateProvider.overrideWith((_) => pollNotifier),
          budgetOverviewProvider.overrideWith((_) async => null),
        ],
      ));
      await tester.pumpAndSettle();

      final banner = find.byKey(const ValueKey('home-update-banner'));
      expect(banner, findsOneWidget);
      expect(find.text('发现新版本 4.1.2'), findsOneWidget);
      expect(find.text('修复内置计算器问题'), findsOneWidget);
      expect(find.text('去更新'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-poll-banner-universal_exp')),
          findsNothing);
      // The summary is capped at one line with an ellipsis; the title is not.
      final summary = tester.widget<Text>(find.text('修复内置计算器问题'));
      expect(summary.maxLines, 1);
      expect(summary.overflow, TextOverflow.ellipsis);
      final title = tester.widget<Text>(find.text('发现新版本 4.1.2'));
      expect(title.maxLines, isNull);

      await tester.tap(find.text('去更新'));
      await tester.pump();
      expect(tapped?.manifest.version, '4.1.2');
      expect(
        tapped?.downloadUrl.toString(),
        '$_release/4.1.2/beecount-4.1.2.apk',
      );
      expect(tapped?.notes, '修复内置计算器问题');

      final closeTooltip = MaterialLocalizations.of(
        tester.element(find.byType(HomeReminders)),
      ).closeButtonTooltip;
      await tester.tap(
          find.descendant(of: banner, matching: find.byTooltip(closeTooltip)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-update-banner')), findsNothing);

      final prefs = await SharedPreferences.getInstance();
      final snooze = jsonDecode(prefs.getString(AppUpdateStore.snoozeKey)!);
      expect(snooze['version'], '4.1.2');
      expect(
        DateTime.fromMillisecondsSinceEpoch(snooze['until'] as int,
            isUtc: true),
        now.add(AppUpdateStore.snoozeFor),
      );
      // Once the update banner is gone the poll banner takes its slot back.
      expect(find.byKey(const ValueKey('home-poll-banner-universal_exp')),
          findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('update summary stays on one line on a narrow screen',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        HomeReminderPolicy.budgetKey: true,
      });
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      const summary = '修复内置计算器切换运算符归零的问题，并支持按账本和时间范围导出账单，另有多项体验优化';
      final notifier = updateNotifier(_FakeClient(
        result: AppUpdateManifest.tryParse({
          ..._manifestJson(),
          'notes': {'zh': summary},
        }),
      ));
      await notifier.refreshIfEligible();

      await tester.pumpWidget(wrapApp(
        HomeReminders(
          now: now,
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onUpdate: (_) {},
        ),
        overrides: [
          appUpdateStateProvider.overrideWith((_) => notifier),
          budgetOverviewProvider.overrideWith((_) async => null),
        ],
      ));
      await tester.pumpAndSettle();

      RenderParagraph paragraph(String text) =>
          tester.renderObject<RenderParagraph>(find.descendant(
              of: find.text(text), matching: find.byType(RichText)));
      int lines(RenderParagraph p, String text) => p
          .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: text.length))
          .map((box) => box.top)
          .toSet()
          .length;
      // A long summary is ellipsized on one line instead of wrapping.
      expect(lines(paragraph(summary), summary), 1);
      expect(paragraph(summary).didExceedMaxLines, isTrue);
      // The title is not capped and keeps its full text.
      final title = paragraph('发现新版本 4.1.2');
      expect(title.didExceedMaxLines, isFalse);
      expect(tester.widget<Text>(find.text('发现新版本 4.1.2')).maxLines, isNull);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
        'HomeReminders restores a cached update before any network request',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        HomeReminderPolicy.budgetKey: true,
        AppUpdateStore.availableKey:
            jsonEncode(AppUpdateManifest.tryParse(_manifestJson())!.toJson()),
      });
      final client = _FakeClient();
      final notifier = updateNotifier(client);
      await notifier.loadCached();
      expect(client.calls, 0);

      await tester.pumpWidget(wrapApp(
        HomeReminders(
          now: now,
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onUpdate: (_) {},
        ),
        overrides: [
          appUpdateStateProvider.overrideWith((_) => notifier),
          budgetOverviewProvider.overrideWith((_) async => null),
        ],
      ));
      // HomeReminders restores its local policy one frame after mounting; the
      // cached update banner arrives in that same frame, not after a network
      // round trip.
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('home-update-banner')), findsOneWidget);
      expect(find.text('发现新版本 4.1.2'), findsOneWidget);
      expect(client.calls, 0);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-update-banner')), findsOneWidget);

      // A cached release that is not newer than the installed app is dropped
      // without waiting for a network check.
      SharedPreferences.setMockInitialValues({
        HomeReminderPolicy.budgetKey: true,
        AppUpdateStore.availableKey: jsonEncode(
            AppUpdateManifest.tryParse(_manifestJson(version: '4.1.0'))!
                .toJson()),
      });
      final current = updateNotifier(_FakeClient());
      await current.loadCached();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(AppUpdateStore.availableKey), isNull);
      await tester.pumpWidget(wrapApp(
        HomeReminders(
          now: now,
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onUpdate: (_) {},
        ),
        scopeKey: const ValueKey('home-update-current'),
        overrides: [
          appUpdateStateProvider.overrideWith((_) => current),
          budgetOverviewProvider.overrideWith((_) async => null),
        ],
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-update-banner')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('MinePage marks About only while an update is available',
        (tester) async {
      for (final (locale, pill) in [
        (const Locale('zh'), '新版本 4.1.2'),
        (const Locale('zh', 'TW'), '新版本 4.1.2'),
        (const Locale('en'), 'New 4.1.2'),
      ]) {
        SharedPreferences.setMockInitialValues({});
        final notifier = updateNotifier(
            _FakeClient(result: AppUpdateManifest.tryParse(_manifestJson())));
        await notifier.refreshIfEligible();
        await notifier.snooze();

        await tester.pumpWidget(wrapApp(
          const MinePage(),
          locale: locale,
          scopeKey:
              ValueKey('mine-${locale.languageCode}-${locale.countryCode}'),
          overrides: [
            appUpdateStateProvider.overrideWith((_) => notifier),
            githubStarCountProvider.overrideWith((_) async => 100),
          ],
        ));
        await tester.pumpAndSettle();

        final marker = find.byKey(const ValueKey('mine-about-update'));
        await tester.scrollUntilVisible(marker, 150, maxScrolls: 40);
        expect(marker, findsOneWidget);
        expect(find.text(pill), findsOneWidget);
        // The reminder is snoozed, yet the quiet entry stays available.
        expect(notifier.state.shouldRemind(now), isFalse);
      }

      SharedPreferences.setMockInitialValues({});
      final none = updateNotifier(_FakeClient());
      await none.loadCached();
      await tester.pumpWidget(wrapApp(
        const MinePage(),
        scopeKey: const ValueKey('mine-no-update'),
        overrides: [
          appUpdateStateProvider.overrideWith((_) => none),
          githubStarCountProvider.overrideWith((_) async => 100),
        ],
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mine-about-update')), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });
  });
}
