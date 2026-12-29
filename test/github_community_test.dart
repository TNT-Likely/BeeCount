import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/pages/settings/github_community_page.dart';
import 'package:beecount/pages/settings/support/bindings/support_platform.dart';
import 'package:beecount/pages/shared/widgets/community_honor_widgets.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/providers/github_community_provider.dart';
import 'package:beecount/providers/sync_providers.dart';
import 'package:beecount/providers/theme_providers.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:beecount/services/github/github_community_models.dart';
import 'package:beecount/services/github/github_community_service.dart';
import 'package:beecount/services/github/github_token_store.dart';
import 'package:beecount/services/update/github_mirror_service.dart';
import 'package:beecount/services/update/update_checker.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:beecount_business_ui/share_posters.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _FakeSupportPlatform extends SupportPlatform {
  const _FakeSupportPlatform();

  @override
  bool get isIOS => false;

  @override
  bool get isGooglePlay => false;

  @override
  Future<bool> open(Uri url) async => true;
}

ResponseBody _jsonBody(
  Object data, {
  int statusCode = 200,
  Map<String, List<String>>? headers,
}) {
  return ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json; charset=utf-8'],
      ...?headers,
    },
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GitHubCommunityNotifier.onCommunityChanged = null;
  });

  tearDown(() {
    GitHubCommunityNotifier.onCommunityChanged = null;
  });

  group('supporters.json & README fallback parsing', () {
    test('parses real docs/donate/supporters.json with maintainer TNT-Likely',
        () {
      final raw = File('docs/donate/supporters.json').readAsStringSync();
      final registry = GitHubCommunityService.parseSupportersJson(raw);

      expect(registry.maintainers, contains('tnt-likely'));
      expect(registry.thresholds.supporter, 1);
      expect(registry.thresholds.goldPatron, 50);
      expect(registry.thresholds.hiveGuardian, 150);
      expect(registry.supportersByLogin['fishdivinity']?.amountCny, 150);
      expect(registry.supportersByLogin['howcanoewang']?.amountCny, 98);
      expect(registry.supportersByLogin['idedele']?.amountCny, 28.88);
    });

    test('parses real README.md supporters table as fallback', () {
      final raw = File('README.md').readAsStringSync();
      final registry = GitHubCommunityService.parseReadmeSupporters(raw);

      expect(registry.supportersByLogin['fishdivinity']?.amountCny, 150);
      expect(registry.supportersByLogin['howcanoewang']?.amountCny, 98);
      expect(registry.supportersByLogin['zifengfanzhuo']?.amountCny, 5);
    });
  });

  group('honor tier & reward unlock rules', () {
    test('maintainer TNT-Likely always receives highest Co-Creator tier & all 3 skins',
        () {
      final profile = GitHubCommunityProfile(
        login: 'TNT-Likely',
        isMaintainer: true,
        fetchedAt: DateTime(2026, 11, 29),
      );

      expect(profile.isCoCreator, isTrue);
      expect(profile.primaryTier, GitHubHonorTier.coCreator);
      expect(profile.hasPosterChopHonor, isTrue);
      expect(profile.unlockedCommunitySkinIds, equals(kAllCommunitySkinIds));
      for (final tier in GitHubHonorTier.values
          .where((t) => t != GitHubHonorTier.none)) {
        expect(profile.hasUnlockedTier(tier), isTrue);
      }
    });

    test('filing issues alone does NOT grant code contributor honor', () {
      final reporter = GitHubCommunityProfile(
        login: 'issue_reporter',
        starredMainRepo: true,
        contributions: const [
          GitHubRepoContribution(
              repo: 'BeeCount', commits: 0, mergedPrs: 0, issues: 12),
        ],
        fetchedAt: DateTime(2026, 11, 29),
      );
      expect(reporter.hasCodeHonor, isFalse);
      expect(reporter.codeTier, GitHubHonorTier.none);
      expect(reporter.primaryTier, GitHubHonorTier.stargazer);
      expect(reporter.unlockedCommunitySkinIds, isEmpty);
      expect(reporter.hasPosterChopHonor, isFalse);
    });

    test('code-only contributor unlocks Woodblock Lamp skin only', () {
      final builder = GitHubCommunityProfile(
        login: 'dev_maple',
        contributions: const [
          GitHubRepoContribution(repo: 'BeeCount', commits: 2, mergedPrs: 1),
        ],
        fetchedAt: DateTime(2026, 11, 29),
      );
      expect(builder.primaryTier, GitHubHonorTier.builder);
      expect(
          builder.unlockedCommunitySkinIds, {kCommunitySkinWoodblockLamp});
      expect(builder.hasPosterChopHonor, isTrue);

      final core = GitHubCommunityProfile(
        login: 'dev_core',
        contributions: const [
          GitHubRepoContribution(repo: 'BeeCount', commits: 12, mergedPrs: 3),
          GitHubRepoContribution(
              repo: 'BeeCount-Cloud', commits: 4, mergedPrs: 2),
        ],
        fetchedAt: DateTime(2026, 11, 29),
      );
      expect(core.primaryTier, GitHubHonorTier.coreContributor);
      expect(core.unlockedCommunitySkinIds, {kCommunitySkinWoodblockLamp});
    });

    test('donor-only unlocks Honey Jar skin only and scales tier by amount',
        () {
      GitHubCommunityProfile donor(double amount) => GitHubCommunityProfile(
            login: 'patron',
            donation: GitHubDonationInfo(amountCny: amount),
            fetchedAt: DateTime(2026, 11, 29),
          );

      expect(donor(10).primaryTier, GitHubHonorTier.supporter);
      expect(donor(50).primaryTier, GitHubHonorTier.goldPatron);
      expect(donor(150).primaryTier, GitHubHonorTier.hiveGuardian);
      expect(donor(10).unlockedCommunitySkinIds, {kCommunitySkinHoneyJar});
      expect(donor(10).hasPosterChopHonor, isTrue);
    });

    test('dual contributor + donor unlocks Co-Creator & all 3 skins', () {
      final dual = GitHubCommunityProfile(
        login: 'HowcanoeWang',
        contributions: const [
          GitHubRepoContribution(repo: 'BeeCount', commits: 3, mergedPrs: 1),
        ],
        donation: const GitHubDonationInfo(amountCny: 98),
        fetchedAt: DateTime(2026, 11, 29),
      );
      expect(dual.primaryTier, GitHubHonorTier.coCreator);
      expect(dual.unlockedCommunitySkinIds, equals(kAllCommunitySkinIds));
    });

    test('stargazer only gets stargazer tier with no community skins or chop',
        () {
      final star = GitHubCommunityProfile(
        login: 'fan',
        starredMainRepo: true,
        fetchedAt: DateTime(2026, 11, 29),
      );
      expect(star.primaryTier, GitHubHonorTier.stargazer);
      expect(star.unlockedCommunitySkinIds, isEmpty);
      expect(star.hasPosterChopHonor, isFalse);
    });
  });

  group('GitHubCommunityService mocked API', () {
    test(
        'kBeeCountEcosystemRepos only includes the 3 core repos and profile filters legacy non-core repos',
        () {
      expect(
        kBeeCountEcosystemRepos.map((r) => r.fullName),
        equals([
          'TNT-Likely/BeeCount',
          'TNT-Likely/BeeCount-Cloud',
          'TNT-Likely/BeeCount-Website',
        ]),
      );

      final parsed = GitHubCommunityProfile.fromJson({
        'login': 'legacy_user',
        'contributions': [
          {'repo': 'BeeCount', 'commits': 2, 'mergedPrs': 1, 'issues': 0},
          {'repo': 'BeeCount-Design', 'commits': 99, 'mergedPrs': 10, 'issues': 5},
          {'repo': 'beecount-openharmony', 'commits': 50, 'mergedPrs': 4, 'issues': 2},
          {'repo': 'honeycomb', 'commits': 30, 'mergedPrs': 3, 'issues': 1},
        ],
        'fetchedAt': DateTime(2026, 12, 29).millisecondsSinceEpoch,
      });
      expect(parsed.contributions.map((c) => c.repo), equals(['BeeCount']));
      expect(parsed.totalCommits, 2);
      expect(parsed.totalMergedPrs, 1);
      expect(parsed.totalIssues, 0);
      expect(parsed.primaryTier, GitHubHonorTier.builder);
    });

    test('aggregates 3 core repos, rate limit headers, star & supporters.json',
        () async {
      final supportersRaw = File('docs/donate/supporters.json').readAsStringSync();
      final supportersB64 = base64Encode(utf8.encode(supportersRaw));

      final adapter = _FakeHttpAdapter((options) {
        final path = options.uri.path;
        expect(options.headers['Authorization'], 'Bearer ghp_test_token_1234');
        if (path == '/user') {
          return _jsonBody(
            {'login': 'HowcanoeWang', 'name': '浩瀚猫'},
            headers: {
              'x-ratelimit-limit': ['5000'],
              'x-ratelimit-remaining': ['4988'],
            },
          );
        }
        if (path == '/search/issues') {
          final q = options.queryParameters['q']?.toString() ?? '';
          if (q.contains('type:pr')) {
            return _jsonBody({
              'total_count': 2,
              'items': [
                {
                  'repository_url':
                      'https://api.github.com/repos/TNT-Likely/BeeCount'
                },
                {
                  'repository_url':
                      'https://api.github.com/repos/TNT-Likely/BeeCount-Cloud'
                },
              ],
            });
          }
          return _jsonBody({
            'total_count': 1,
            'items': [
              {
                'repository_url':
                    'https://api.github.com/repos/TNT-Likely/BeeCount'
              },
            ],
          });
        }
        if (path == '/repos/TNT-Likely/BeeCount/commits') {
          return _jsonBody(
            [
              {'sha': 'abc'}
            ],
            headers: {
              'link': [
                '<https://api.github.com/repos/TNT-Likely/BeeCount/commits?per_page=1&page=14>; rel="last"'
              ],
            },
          );
        }
        if (path.endsWith('/commits')) {
          return _jsonBody([]);
        }
        if (path == '/user/starred/TNT-Likely/BeeCount') {
          return ResponseBody.fromString('', 204);
        }
        if (path ==
            '/repos/TNT-Likely/BeeCount/contents/docs/donate/supporters.json') {
          return _jsonBody({
            'encoding': 'base64',
            'content': supportersB64,
          });
        }
        return _jsonBody({}, statusCode: 404);
      });

      final dio = Dio(BaseOptions(validateStatus: (s) => s != null && s < 500))
        ..httpClientAdapter = adapter;
      final service = GitHubCommunityService(dio: dio);

      final profile = await service.verifyAndFetchProfile('ghp_test_token_1234');
      final commitPaths = adapter.requests
          .map((r) => r.uri.path)
          .where((p) => p.endsWith('/commits'))
          .toList();
      expect(commitPaths, hasLength(3));
      expect(profile.contributions, hasLength(3));
      expect(profile.login, 'HowcanoeWang');
      expect(profile.rateLimit?.limit, 5000);
      expect(profile.rateLimit?.remaining, 4988);
      expect(profile.starredMainRepo, isTrue);
      expect(profile.totalCommits, 14);
      expect(profile.totalMergedPrs, 2);
      expect(profile.totalIssues, 1);
      expect(profile.donation?.amountCny, 98);
      expect(profile.primaryTier, GitHubHonorTier.coCreator);
    });

    test('throws GitHubTokenInvalidException on HTTP 401', () async {
      final adapter = _FakeHttpAdapter(
        (_) => _jsonBody({'message': 'Bad credentials'}, statusCode: 401),
      );
      final dio = Dio(BaseOptions(validateStatus: (s) => s != null && s < 500))
        ..httpClientAdapter = adapter;
      final service = GitHubCommunityService(dio: dio);

      expect(
        () => service.verifyAndFetchProfile('ghp_bad'),
        throwsA(isA<GitHubTokenInvalidException>()),
      );
    });

    test('falls back to bundled supporters.json offline and dynamically updates cache when remote succeeds',
        () async {
      final bundledRaw = File('docs/donate/supporters.json').readAsStringSync();
      String? savedCache;

      // 1) Remote 404 -> falls back to bundled docs/donate/supporters.json
      final offlineAdapter = _FakeHttpAdapter((options) {
        final path = options.uri.path;
        if (path == '/user') {
          return _jsonBody({'login': 'fishdivinity', 'name': 'fishdivinity'});
        }
        if (path == '/search/issues') return _jsonBody({'total_count': 0, 'items': []});
        if (path.endsWith('/commits')) return _jsonBody([]);
        if (path == '/user/starred/TNT-Likely/BeeCount') {
          return ResponseBody.fromString('', 404);
        }
        return _jsonBody({}, statusCode: 404);
      });
      final offlineDio = Dio(BaseOptions(validateStatus: (s) => s != null && s < 500))
        ..httpClientAdapter = offlineAdapter;
      final offlineService = GitHubCommunityService(
        dio: offlineDio,
        bundledSupportersLoader: () async => bundledRaw,
        cachedSupportersLoader: () async => savedCache,
        cachedSupportersSaver: (raw) async => savedCache = raw,
      );

      final offlineProfile = await offlineService.verifyAndFetchProfile('ghp_ok');
      expect(offlineProfile.donation?.amountCny, 150);
      expect(offlineProfile.primaryTier, GitHubHonorTier.hiveGuardian);

      // 2) Remote returns dynamically updated supporters.json with a brand new donor
      final updatedJson = jsonEncode({
        'version': 1,
        'maintainers': ['TNT-Likely'],
        'tiers': {'supporter': 1, 'goldPatron': 50, 'hiveGuardian': 150},
        'supporters': [
          {'github': 'brand_new_donor', 'name': 'New Patron', 'amountCny': 88},
        ],
      });
      final onlineAdapter = _FakeHttpAdapter((options) {
        final path = options.uri.path;
        if (path == '/user') {
          return _jsonBody({'login': 'brand_new_donor', 'name': 'New Patron'});
        }
        if (path == '/search/issues') return _jsonBody({'total_count': 0, 'items': []});
        if (path.endsWith('/commits')) return _jsonBody([]);
        if (path == '/user/starred/TNT-Likely/BeeCount') {
          return ResponseBody.fromString('', 404);
        }
        if (path == '/repos/TNT-Likely/BeeCount/contents/docs/donate/supporters.json') {
          return _jsonBody({
            'encoding': 'base64',
            'content': base64Encode(utf8.encode(updatedJson)),
          });
        }
        return _jsonBody({}, statusCode: 404);
      });
      final onlineDio = Dio(BaseOptions(validateStatus: (s) => s != null && s < 500))
        ..httpClientAdapter = onlineAdapter;
      final onlineService = GitHubCommunityService(
        dio: onlineDio,
        bundledSupportersLoader: () async => bundledRaw,
        cachedSupportersLoader: () async => savedCache,
        cachedSupportersSaver: (raw) async => savedCache = raw,
      );

      final onlineProfile = await onlineService.verifyAndFetchProfile('ghp_ok');
      expect(onlineProfile.donation?.amountCny, 88);
      expect(onlineProfile.primaryTier, GitHubHonorTier.goldPatron);
      expect(savedCache, isNotNull);
    });
  });

  group('UpdateChecker with GitHub token & rate-limit handling', () {
    test('sends Bearer token when configured and detects update', () async {
      await GitHubTokenStore.saveToken('ghp_update_token_9999');
      final adapter = _FakeHttpAdapter((options) {
        return _jsonBody(
          {
            'tag_name': 'v9.9.9',
            'body': 'New release',
            'assets': [
              {
                'name': 'beecount-9.9.9.apk',
                'browser_download_url': 'https://example.com/beecount-9.9.9.apk',
              },
            ],
          },
          headers: {
            'x-ratelimit-limit': ['5000'],
            'x-ratelimit-remaining': ['4999'],
          },
        );
      });
      final dio = Dio()..httpClientAdapter = adapter;

      final result = await UpdateChecker.checkUpdate(
        dio: dio,
        currentVersionOverride: () async => '4.0.0',
      );
      expect(result.hasUpdate, isTrue);
      expect(result.version, '9.9.9');
      expect(
        adapter.requests.first.headers['Authorization'],
        'Bearer ghp_update_token_9999',
      );
    });

    test('falls back to anonymous on 401 and marks token invalid', () async {
      await GitHubTokenStore.saveToken('ghp_expired_token_1111');
      var callCount = 0;
      final adapter = _FakeHttpAdapter((options) {
        callCount++;
        if (callCount == 1) {
          return _jsonBody({'message': 'Bad credentials'}, statusCode: 401);
        }
        return _jsonBody({
          'tag_name': 'v4.0.0',
          'body': '',
          'assets': [],
        });
      });
      final dio = Dio()..httpClientAdapter = adapter;

      final result = await UpdateChecker.checkUpdate(
        dio: dio,
        currentVersionOverride: () async => '4.0.0',
      );
      expect(result.hasUpdate, isFalse);
      expect(result.message, '__UPDATE_ALREADY_LATEST_SIMPLE__');
      expect(callCount, 2);
      expect(adapter.requests[1].headers['Authorization'], isNull);
      expect(await GitHubTokenStore.isTokenMarkedInvalid(), isTrue);
    });

    test('returns dedicated rate-limit marker on HTTP 403 remaining=0',
        () async {
      final adapter = _FakeHttpAdapter(
        (_) => _jsonBody(
          {'message': 'API rate limit exceeded'},
          statusCode: 403,
          headers: {
            'x-ratelimit-limit': ['60'],
            'x-ratelimit-remaining': ['0'],
          },
        ),
      );
      final dio = Dio()..httpClientAdapter = adapter;

      final result = await UpdateChecker.checkUpdate(
        dio: dio,
        currentVersionOverride: () async => '4.0.0',
      );
      expect(result.hasUpdate, isFalse);
      expect(result.message, '__UPDATE_CHECK_RATE_LIMITED__');
      expect(adapter.requests.length, 1);
    });

    const apk =
        'https://github.com/TNT-Likely/BeeCount/releases/download/v9.9.9/beecount-9.9.9.apk';
    Map<String, dynamic> release() => {
          'tag_name': 'v9.9.9',
          'body': 'Release',
          'assets': [
            {'name': 'beecount-9.9.9.apk', 'browser_download_url': apk}
          ],
        };

    test('GitHub 直连时不请求镜像', () async {
      final adapter = _FakeHttpAdapter((_) => _jsonBody(release()));
      final result = await UpdateChecker.checkUpdate(
          dio: Dio()..httpClientAdapter = adapter,
          tokenOverride: 'test',
          currentVersionOverride: () async => '4.1.1');
      expect(adapter.requests.map((r) => r.uri.toString()),
          [UpdateChecker.latestReleaseApiUrl]);
      expect(result.downloadUrl, apk);
    });

    test('选了镜像时先经镜像取，镜像请求不带 Token 与 Cookie', () async {
      await GitHubMirrorService.setSelectedMirrorId('gh_proxy');
      final adapter = _FakeHttpAdapter((_) => _jsonBody(release()));
      final client = Dio(BaseOptions(
          headers: {'Authorization': 'sentinel', 'Cookie': 'secret'}))
        ..httpClientAdapter = adapter;
      final result = await UpdateChecker.checkUpdate(
          dio: client,
          tokenOverride: 'test-token',
          currentVersionOverride: () async => '4.1.1');
      expect(result.downloadUrl, apk);
      final request = adapter.requests.single;
      expect(request.uri.toString(),
          'https://gh-proxy.com/${UpdateChecker.latestReleaseApiUrl}');
      final headerNames =
          request.headers.keys.map((name) => name.toLowerCase());
      expect(headerNames, isNot(contains('authorization')));
      expect(headerNames, isNot(contains('cookie')));
    });

    for (final problem in ['超时', 'HTTP 错误', '返回 HTML', '发布信息残缺']) {
      test('镜像$problem时回退到带 Token 的 GitHub API', () async {
        await GitHubMirrorService.setSelectedMirrorId('gh_ddlc');
        final adapter = _FakeHttpAdapter((options) {
          if (options.uri.host == 'api.github.com') {
            return _jsonBody(release());
          }
          switch (problem) {
            case '超时':
              throw DioException.connectionTimeout(
                  timeout: const Duration(seconds: 1),
                  requestOptions: options);
            case 'HTTP 错误':
              return _jsonBody({}, statusCode: 403);
            case '返回 HTML':
              return ResponseBody.fromString('<html/>', 200, headers: {
                Headers.contentTypeHeader: ['text/html'],
              });
            default:
              return _jsonBody(
                  {'tag_name': 'v9.9.9', 'assets': 'not a list'});
          }
        });
        final result = await UpdateChecker.checkUpdate(
            dio: Dio()..httpClientAdapter = adapter,
            tokenOverride: 'test',
            currentVersionOverride: () async => '4.1.1');
        expect(adapter.requests.map((r) => r.uri.host),
            ['gh.ddlc.top', 'api.github.com']);
        expect(adapter.requests.last.headers['Authorization'], 'Bearer test');
        expect(result.downloadUrl, apk);
      });
    }
  });

  group('UI widgets & state cleanup', () {
    test('clearing token resets active community skin back to none', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      applyHeaderSkinWith(container.read, kCommunitySkinStarlitHive);
      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);

      await container.read(githubCommunityProvider.notifier).clearToken();
      expect(container.read(headerSkinProvider), kHeaderSkinNone);
    });

    testWidgets('GitHubCommunityPage renders bound TNT-Likely Co-Creator passport & Scheme A chop',
        (tester) async {
      final profile = GitHubCommunityProfile(
        login: 'TNT-Likely',
        displayName: 'TNT-Likely',
        isMaintainer: true,
        starredMainRepo: true,
        contributions: const [
          GitHubRepoContribution(
              repo: 'BeeCount', commits: 120, mergedPrs: 45, issues: 18),
        ],
        rateLimit: const GitHubRateLimit(limit: 5000, remaining: 4990),
        fetchedAt: DateTime.now(),
      );
      await GitHubTokenStore.saveToken('ghp_owner_test_token_1234');
      await GitHubTokenStore.saveCachedProfile(profile);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            supportPlatformProvider
                .overrideWithValue(const _FakeSupportPlatform()),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData.light(),
            home: const GitHubCommunityPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('github-passport-card')), findsOneWidget);
      expect(find.text('蜂巢共创者'), findsAtLeastNWidgets(1));
      expect(find.text('4990 / 5000'), findsOneWidget);
      expect(find.text('CO-CREATOR'), findsOneWidget);

      // Tap honor tiers entry -> opens 7-tier honor ladder highlighting Co-Creator as highest
      await tester.tap(find.byKey(const ValueKey('github-honor-tiers-btn')));
      await tester.pumpAndSettle();
      expect(find.text('社区荣誉等级体系'), findsOneWidget);
      expect(find.text('当前 · 最高等级'), findsOneWidget);
      expect(find.text('社区星友'), findsOneWidget);
      expect(find.text('筑巢者'), findsOneWidget);
    });

    testWidgets('BeeProfileSharePoster renders CommunityPosterChop cleanly',
        (tester) async {
      final profile = GitHubCommunityProfile(
        login: 'TNT-Likely',
        isMaintainer: true,
        fetchedAt: DateTime(2026, 11, 29),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FittedBox(
              child: BeeProfileSharePoster(
                header: const SizedBox(height: 40),
                footer: const SizedBox(height: 60),
                accent: const Color(0xFFF8C91C),
                title: '日常账本',
                eyebrow: '我的记账手记',
                avatar: const Icon(Icons.person),
                days: '326',
                daysCaption: '坚持记账天数',
                metrics: const [
                  BeePosterMetric('累计记账笔数', '1,482'),
                  BeePosterMetric('账本数量', '3'),
                ],
                journey: '记账已成为日常习惯',
                description: '始于 2025/12/08',
                communityMark: CommunityPosterChop(profile: profile),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('CO-CREATOR'), findsOneWidget);
      expect(find.text('@TNT-Likely'), findsOneWidget);
    });
  });

  group('GitHub Community BeeCount Cloud sync', () {
    setUp(() {
      for (final channel in [
        'dev.fluttercommunity.plus/connectivity',
        'dev.fluttercommunity.plus/connectivity_status',
      ]) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          MethodChannel(channel),
          (_) async => null,
        );
      }
    });

    tearDown(() {
      for (final channel in [
        'dev.fluttercommunity.plus/connectivity',
        'dev.fluttercommunity.plus/connectivity_status',
      ]) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(MethodChannel(channel), null);
      }
    });

    GitHubCommunityProfile buildMaintainerProfile() => GitHubCommunityProfile(
          login: 'TNT-Likely',
          displayName: 'TNT-Likely',
          isMaintainer: true,
          starredMainRepo: true,
          contributions: const [
            GitHubRepoContribution(
              repo: 'BeeCount',
              commits: 42,
              mergedPrs: 12,
              issues: 5,
            ),
          ],
          donation: const GitHubDonationInfo(amountCny: 199),
          fetchedAt: DateTime.fromMillisecondsSinceEpoch(1798550000000),
        );

    Future<void> waitUntil(FutureOr<bool> Function() predicate) async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (!await predicate()) {
        if (DateTime.now().isAfter(deadline)) {
          fail('Timed out waiting for async condition');
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    test('GitHubTokenStore snapshotForSync & applyFromServer round-trip & clear',
        () async {
      expect(await GitHubTokenStore.snapshotForSync(), isNull);
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isFalse);

      final profile = buildMaintainerProfile();
      await GitHubTokenStore.saveToken('github_pat_sync_roundtrip_1234');
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.saveRewardPreferences(
        const GitHubRewardPreferences(
          showHaloAndBadge: false,
          showCustomGreeting: true,
          showPosterStamp: false,
        ),
      );
      await GitHubTokenStore.setSyncedWithCloud(true);
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isTrue);

      final snapshot = await GitHubTokenStore.snapshotForSync();
      expect(snapshot, isNotNull);
      expect(snapshot!['version'], 1);
      expect(snapshot['token'], 'github_pat_sync_roundtrip_1234');
      expect(snapshot['tokenInvalid'], isFalse);
      expect(snapshot['updatedAt'], isA<int>());
      expect(snapshot['profile'], isA<Map<String, dynamic>>());
      expect(snapshot['prefs'], isA<Map<String, dynamic>>());

      // ConfigExportService must never export GitHub token
      final exportedYaml = await ConfigExportService.exportToYaml();
      expect(exportedYaml, isNot(contains('github_pat_sync_roundtrip_1234')));

      // Reset local store and apply snapshot on a clean device
      SharedPreferences.setMockInitialValues({});
      await GitHubTokenStore.applyFromServer(snapshot);

      expect(await GitHubTokenStore.getToken(), 'github_pat_sync_roundtrip_1234');
      expect(await GitHubTokenStore.isTokenMarkedInvalid(), isFalse);
      final restoredProfile = await GitHubTokenStore.getCachedProfile();
      expect(restoredProfile?.login, 'TNT-Likely');
      expect(restoredProfile?.isMaintainer, isTrue);
      expect(restoredProfile?.totalCommits, 42);
      final restoredPrefs = await GitHubTokenStore.getRewardPreferences();
      expect(restoredPrefs.showHaloAndBadge, isFalse);
      expect(restoredPrefs.showCustomGreeting, isTrue);
      expect(restoredPrefs.showPosterStamp, isFalse);

      // Applying null / empty map clears token, profile, invalid flag, preserves prefs
      await GitHubTokenStore.applyFromServer(const {});
      expect(await GitHubTokenStore.getToken(), isNull);
      expect(await GitHubTokenStore.getCachedProfile(), isNull);
      expect(await GitHubTokenStore.isTokenMarkedInvalid(), isFalse);
      final prefsAfterClear = await GitHubTokenStore.getRewardPreferences();
      expect(prefsAfterClear.showHaloAndBadge, isFalse);
      expect(prefsAfterClear.showPosterStamp, isFalse);
    });

    test('BeeCountCloudProfile.fromJson distinguishes legacy server vs unbound field',
        () {
      final legacy = BeeCountCloudProfile.fromJson({
        'user_id': 'u1',
        'display_name': 'Legacy',
      });
      expect(legacy.hasGitHubCommunityField, isFalse);
      expect(legacy.githubCommunity, isNull);

      final unboundNewServer = BeeCountCloudProfile.fromJson({
        'user_id': 'u1',
        'github_community': null,
      });
      expect(unboundNewServer.hasGitHubCommunityField, isTrue);
      expect(unboundNewServer.githubCommunity, isNull);

      final boundNewServer = BeeCountCloudProfile.fromJson({
        'user_id': 'u1',
        'github_community': {
          'version': 1,
          'token': 'github_pat_abc123',
          'tokenInvalid': false,
        },
      });
      expect(boundNewServer.hasGitHubCommunityField, isTrue);
      expect(boundNewServer.githubCommunity?['token'], 'github_pat_abc123');
    });

    test('legacy server missing github_community key never wipes local token',
        () async {
      final profile = buildMaintainerProfile();
      await GitHubTokenStore.saveToken('github_pat_keep_me_9999');
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.setSyncedWithCloud(true);

      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final cloud = _GitHubSyncFakeCloudProvider(
        hasGitHubCommunityField: false,
        remoteGitHubCommunity: null,
      );
      final engine = SyncEngine(
        db: db,
        provider: cloud,
        changeTracker: tracker,
        repo: repo,
      );
      final config = CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Legacy Cloud',
        beecountCloudBaseUrl: 'https://legacy.test',
      );
      final runtime = ActiveCloudRuntime(
        config: config,
        provider: cloud,
        auth: cloud.auth,
        syncService: engine,
        syncEngine: engine,
        identity: ActiveCloudRuntime.identityFor(config),
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerIdProvider.overrideWith((ref) => 0),
          activeCloudRuntimeProvider
              .overrideWith(() => _GitHubStaticRuntimeController(runtime)),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await runtime.close();
        await db.close();
      });

      await container.read(activeCloudRuntimeProvider.future);
      expect(container.read(syncServiceProvider), same(engine));

      final emittedFields = <ProfileField>[];
      final sub = engine.events.listen((e) {
        if (e is ProfileFieldApplied) emittedFields.add(e.field);
      });
      addTearDown(sub.cancel);

      await engine.syncMyProfile();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(emittedFields, isNot(contains(ProfileField.githubCommunity)));
      expect(await GitHubTokenStore.getToken(), 'github_pat_keep_me_9999');
      expect(cloud.pushedGitHubCommunities, isEmpty);
    });

    test(
        'syncMyProfile emits githubCommunity strictly before appearance and reconciles first-time local token to cloud',
        () async {
      final profile = buildMaintainerProfile();
      await GitHubTokenStore.saveToken('github_pat_first_push_1234');
      await GitHubTokenStore.saveCachedProfile(profile);
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isFalse);

      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final cloud = _GitHubSyncFakeCloudProvider(
        hasGitHubCommunityField: true,
        remoteGitHubCommunity: null,
        remoteAppearance: const {
          'header_decoration_style': 'icons',
          'compact_amount': false,
          'show_transaction_time': false,
          'header_skin': kCommunitySkinStarlitHive,
        },
      );
      final engine = SyncEngine(
        db: db,
        provider: cloud,
        changeTracker: tracker,
        repo: repo,
      );
      final config = CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Test Cloud',
        beecountCloudBaseUrl: 'https://cloud.test',
      );
      final runtime = ActiveCloudRuntime(
        config: config,
        provider: cloud,
        auth: cloud.auth,
        syncService: engine,
        syncEngine: engine,
        identity: ActiveCloudRuntime.identityFor(config),
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerIdProvider.overrideWith((ref) => 0),
          activeCloudRuntimeProvider
              .overrideWith(() => _GitHubStaticRuntimeController(runtime)),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await runtime.close();
        await db.close();
      });

      final emittedFields = <ProfileField>[];
      final sub = engine.events.listen((e) {
        if (e is ProfileFieldApplied) emittedFields.add(e.field);
      });
      addTearDown(sub.cancel);

      await container.read(activeCloudRuntimeProvider.future);
      expect(container.read(syncServiceProvider), same(engine));

      // Wait for bootstrap syncMyProfile + reconcileProfileToServer to push local token
      await waitUntil(
        () async =>
            cloud.pushedGitHubCommunities.isNotEmpty &&
            await GitHubTokenStore.hasSyncedWithCloud(),
      );

      expect(cloud.pushedGitHubCommunities, hasLength(1));
      expect(
        cloud.pushedGitHubCommunities.single['token'],
        'github_pat_first_push_1234',
      );
      expect(await GitHubTokenStore.getToken(), 'github_pat_first_push_1234');

      // Verify ProfileField.githubCommunity is emitted strictly BEFORE ProfileField.appearance
      final ghIndex = emittedFields.indexOf(ProfileField.githubCommunity);
      final appIndex = emittedFields.indexOf(ProfileField.appearance);
      expect(ghIndex, isNonNegative);
      expect(appIndex, greaterThan(ghIndex));
    });

    test(
        'cold start without local token does not wipe synced community skin or push none to cloud',
        () async {
      final cloud = _GitHubSyncFakeCloudProvider(
        hasGitHubCommunityField: true,
        remoteGitHubCommunity: null,
      );
      SharedPreferences.setMockInitialValues({
        'headerSkin': kCommunitySkinStarlitHive,
      });

      final container = ProviderContainer(
        overrides: [
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(container.dispose);

      await container.read(headerSkinInitProvider.future);
      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);

      // Instantiate githubCommunityProvider -> triggers _load() with no local token
      container.read(githubCommunityProvider);
      await waitUntil(() => container.read(githubCommunityProvider).initialized);

      // Must NOT clear the community skin or push 'none' to cloud!
      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);
      expect(cloud.pushedAppearances, isEmpty);
    });

    test(
        'remote bind unlocks skin without echo, remote unbind clears local & reverts skin/color without echo, and logout resets sync flag',
        () async {
      final maintainerProfile = buildMaintainerProfile();
      final remoteBoundPayload = <String, dynamic>{
        'version': 1,
        'token': 'github_pat_remote_bound_5678',
        'tokenInvalid': false,
        'updatedAt': 1798550001000,
        'profile': maintainerProfile.toJson(),
        'prefs': const GitHubRewardPreferences(
          showHaloAndBadge: true,
          showCustomGreeting: false,
          showPosterStamp: true,
        ).toJson(),
      };

      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final cloud = _GitHubSyncFakeCloudProvider(
        hasGitHubCommunityField: true,
        remoteGitHubCommunity: remoteBoundPayload,
        remoteAppearance: const {
          'header_decoration_style': 'icons',
          'compact_amount': false,
          'show_transaction_time': false,
          'header_skin': kCommunitySkinStarlitHive,
        },
      );
      final engine = SyncEngine(
        db: db,
        provider: cloud,
        changeTracker: tracker,
        repo: repo,
      );
      final config = CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Test Cloud',
        beecountCloudBaseUrl: 'https://cloud.test',
      );
      final runtime = ActiveCloudRuntime(
        config: config,
        provider: cloud,
        auth: cloud.auth,
        syncService: engine,
        syncEngine: engine,
        identity: ActiveCloudRuntime.identityFor(config),
      );

      const userColorHex = 0xFF009688;
      const userColor = Color(userColorHex);
      SharedPreferences.setMockInitialValues({
        'primaryColor': userColorHex,
        'userChosenPrimaryColor': userColorHex,
      });

      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerIdProvider.overrideWith((ref) => 0),
          activeCloudRuntimeProvider
              .overrideWith(() => _GitHubStaticRuntimeController(runtime)),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await runtime.close();
        await db.close();
      });

      await container.read(primaryColorInitProvider.future);
      await container.read(headerSkinInitProvider.future);
      await container.read(activeCloudRuntimeProvider.future);
      expect(container.read(syncServiceProvider), same(engine));

      // 1. Remote bind downlink updates state, unlocks community skin, sets synced flag, ZERO echo push
      await waitUntil(
        () async =>
            container.read(githubCommunityProvider).isBound &&
            container.read(headerSkinProvider) == kCommunitySkinStarlitHive &&
            await GitHubTokenStore.hasSyncedWithCloud(),
      );
      final boundState = container.read(githubCommunityProvider);
      expect(boundState.token, 'github_pat_remote_bound_5678');
      expect(boundState.prefs.showCustomGreeting, isFalse);
      expect(boundState.isCommunitySkinUnlocked(kCommunitySkinStarlitHive), isTrue);
      expect(cloud.pushedGitHubCommunities, isEmpty);
      expect(cloud.pushedAppearances, isEmpty);

      // 2. Manual reconcile after remote unbind (reconcile before syncMyProfile) does NOT resurrect old token
      cloud.remoteGitHubCommunity = null;
      await reconcileProfileToServer(
        cloudProviderFuture: Future.value(cloud),
        currentThemeColor: container.read(primaryColorProvider),
        currentIncomeIsRed: true,
        currentHeaderStyle: 'icons',
        currentCompactAmount: false,
        currentShowTransactionTime: false,
        currentDisplayName: 'Test User',
        currentHeaderSkin: container.read(headerSkinProvider),
        currentNoteDisplayMode: 'category',
        currentNoteHistoryScope: 'allCategories',
        currentNoteHistorySort: 'frequency',
        currentNoteHistoryLimit: 20,
      );
      expect(cloud.pushedGitHubCommunities, isEmpty);

      // 3. Remote unbind downlink clears local token/profile & reverts community skin + restores user primary color, ZERO echo push
      await engine.syncMyProfile();
      await waitUntil(
        () async =>
            !container.read(githubCommunityProvider).hasToken &&
            container.read(headerSkinProvider) == kHeaderSkinNone,
      );
      expect(await GitHubTokenStore.getToken(), isNull);
      expect(await GitHubTokenStore.getCachedProfile(), isNull);
      expect(container.read(primaryColorProvider), userColor);
      expect(cloud.pushedGitHubCommunities, isEmpty);
      expect(cloud.pushedAppearances, isEmpty);

      // Subsequent syncMyProfile with stale server appearance.header_skin must NOT re-apply locked community skin
      await engine.syncMyProfile();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(container.read(headerSkinProvider), kHeaderSkinNone);
      expect(
        container.read(primaryColorProvider),
        isNot(boundPrimaryOf(kCommunitySkinStarlitHive)),
      );
      expect(cloud.pushedAppearances, isEmpty);

      // 4. Logout resets hasSyncedWithCloud to false
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isTrue);
      cloud.testAuth.switchUser(null);
      await waitUntil(() async => !(await GitHubTokenStore.hasSyncedWithCloud()));
    });

    test(
        'local bind / preference change / 401 / clearToken push to cloud without echo loop',
        () async {
      final supportersRaw = File('docs/donate/supporters.json').readAsStringSync();
      final adapter = _FakeHttpAdapter((options) {
        final path = options.uri.path;
        if (path == '/user') {
          return _jsonBody({'login': 'TNT-Likely', 'name': 'TNT-Likely'});
        }
        if (path == '/search/issues') {
          return _jsonBody({'total_count': 0, 'items': []});
        }
        if (path.endsWith('/commits')) return _jsonBody([]);
        if (path == '/user/starred/TNT-Likely/BeeCount') {
          return ResponseBody.fromString('', 204);
        }
        return _jsonBody({}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(validateStatus: (s) => s != null && s < 500))
        ..httpClientAdapter = adapter;
      final fakeService = GitHubCommunityService(
        dio: dio,
        bundledSupportersLoader: () async => supportersRaw,
      );

      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final cloud = _GitHubSyncFakeCloudProvider(
        hasGitHubCommunityField: true,
        remoteGitHubCommunity: null,
      );
      final engine = SyncEngine(
        db: db,
        provider: cloud,
        changeTracker: tracker,
        repo: repo,
      );
      final config = CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Test Cloud',
        beecountCloudBaseUrl: 'https://cloud.test',
      );
      final runtime = ActiveCloudRuntime(
        config: config,
        provider: cloud,
        auth: cloud.auth,
        syncService: engine,
        syncEngine: engine,
        identity: ActiveCloudRuntime.identityFor(config),
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerIdProvider.overrideWith((ref) => 0),
          githubCommunityServiceProvider.overrideWithValue(fakeService),
          activeCloudRuntimeProvider
              .overrideWith(() => _GitHubStaticRuntimeController(runtime)),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await runtime.close();
        await db.close();
      });

      await container.read(activeCloudRuntimeProvider.future);
      expect(container.read(syncServiceProvider), same(engine));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final notifier = container.read(githubCommunityProvider.notifier);

      // 1. saveAndVerifyToken pushes snapshot & sets synced flag
      final ok = await notifier.saveAndVerifyToken('github_pat_local_bind_0001');
      expect(ok, isTrue);
      await waitUntil(() => cloud.pushedGitHubCommunities.length == 1);
      expect(
        cloud.pushedGitHubCommunities.last['token'],
        'github_pat_local_bind_0001',
      );
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isTrue);

      // Echo from server must NOT trigger another push
      await engine.syncMyProfile();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(cloud.pushedGitHubCommunities.length, 1);

      // 2. updatePreferences pushes updated prefs
      await notifier.updatePreferences(showPosterStamp: false);
      await waitUntil(() => cloud.pushedGitHubCommunities.length == 2);
      expect(
        (cloud.pushedGitHubCommunities.last['prefs']
            as Map<String, dynamic>)['showPosterStamp'],
        isFalse,
      );

      // 3. markTokenUnauthorized pushes tokenInvalid: true & reverts community skin
      applyHeaderSkinWith(container.read, kCommunitySkinStarlitHive);
      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);
      await notifier.markTokenUnauthorized();
      await waitUntil(() => cloud.pushedGitHubCommunities.length == 3);
      expect(cloud.pushedGitHubCommunities.last['tokenInvalid'], isTrue);
      expect(container.read(headerSkinProvider), kHeaderSkinNone);

      // 4. clearToken pushes empty map {} & sets synced flag
      await notifier.clearToken();
      await waitUntil(() => cloud.pushedGitHubCommunities.length == 4);
      expect(cloud.pushedGitHubCommunities.last, isEmpty);
      expect(await GitHubTokenStore.hasSyncedWithCloud(), isTrue);
    });

    test('transitional remote payload without profile does not prematurely revert community skin',
        () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      applyHeaderSkinWith(container.read, kCommunitySkinStarlitHive);
      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);

      await container.read(githubCommunityProvider.notifier).applyFromServer({
        'version': 1,
        'token': 'github_pat_transitional_1234',
        'tokenInvalid': false,
      });

      expect(container.read(headerSkinProvider), kCommunitySkinStarlitHive);
      expect(
        container.read(githubCommunityProvider).token,
        'github_pat_transitional_1234',
      );
    });

    test('localized GitHub token notes accurately describe BeeCount Cloud sync (zh / zh_TW / en)',
        () {
      final zh = AppLocalizationsZh();
      final zhTw = AppLocalizationsZhTw();
      final en = AppLocalizationsEn();

      expect(zh.githubTokenSecurityNote, contains('BeeCount Cloud'));
      expect(zh.githubTokenSecurityNote, contains('导出'));
      expect(zh.githubUnbindMessage, contains('云端'));
      expect(zh.githubCurrentTokenLabel, contains('云同步'));

      expect(zhTw.githubTokenSecurityNote, contains('BeeCount Cloud'));
      expect(zhTw.githubTokenSecurityNote, contains('匯出'));
      expect(zhTw.githubUnbindMessage, contains('雲端'));
      expect(zhTw.githubCurrentTokenLabel, contains('雲端同步'));

      expect(en.githubTokenSecurityNote, contains('BeeCount Cloud'));
      expect(en.githubTokenSecurityNote, contains('Never exported or logged'));
      expect(en.githubUnbindMessage, contains('BeeCount Cloud'));
      expect(en.githubCurrentTokenLabel, contains('Cloud Sync'));
    });
  });
}

class _GitHubSyncTestAuthService extends FakeBeeCountCloudAuthService {
  _GitHubSyncTestAuthService({super.userId = 'user-gh'})
      : super(deviceId: 'dev-gh');

  final StreamController<CloudUser?> _controller =
      StreamController<CloudUser?>.broadcast();

  @override
  Stream<CloudUser?> get authStateChanges => _controller.stream;

  void switchUser(String? nextUserId) {
    setLoggedIn(userId: nextUserId, deviceId: currentDeviceId);
    _controller.add(
      nextUserId == null
          ? null
          : CloudUser(id: nextUserId, metadata: {'deviceId': currentDeviceId}),
    );
  }

  Future<void> closeStream() => _controller.close();
}

class _GitHubSyncFakeCloudProvider extends FakeBeeCountCloudProvider {
  _GitHubSyncFakeCloudProvider({
    super.userId = 'user-gh',
    required this.hasGitHubCommunityField,
    this.remoteGitHubCommunity,
    this.remoteAppearance = const {
      'header_decoration_style': 'icons',
      'compact_amount': false,
      'show_transaction_time': false,
    },
  }) : _testAuth = _GitHubSyncTestAuthService(userId: userId);

  final _GitHubSyncTestAuthService _testAuth;
  bool hasGitHubCommunityField;
  Map<String, dynamic>? remoteGitHubCommunity;
  Map<String, dynamic> remoteAppearance;
  final List<Map<String, dynamic>> pushedGitHubCommunities = [];
  final List<Map<String, dynamic>> pushedAppearances = [];

  @override
  CloudAuthService get auth => _testAuth;

  _GitHubSyncTestAuthService get testAuth => _testAuth;

  @override
  Future<BeeCountCloudProfile> getMyProfile() async {
    return BeeCountCloudProfile(
      userId: _testAuth.currentUserId ?? '',
      themePrimaryColor: '#F5B800',
      incomeIsRed: true,
      displayName: 'Test User',
      appearance: Map<String, dynamic>.from(remoteAppearance),
      githubCommunity: remoteGitHubCommunity == null
          ? null
          : Map<String, dynamic>.from(remoteGitHubCommunity!),
      hasGitHubCommunityField: hasGitHubCommunityField,
    );
  }

  @override
  Future<BeeCountCloudProfile> updateMyProfileGitHubCommunity({
    required Map<String, dynamic> githubCommunity,
  }) async {
    pushedGitHubCommunities.add(Map<String, dynamic>.from(githubCommunity));
    remoteGitHubCommunity = githubCommunity.isEmpty
        ? null
        : Map<String, dynamic>.from(githubCommunity);
    return getMyProfile();
  }

  @override
  Future<BeeCountCloudProfile> updateMyProfileAppearance({
    required Map<String, dynamic> appearance,
  }) async {
    pushedAppearances.add(Map<String, dynamic>.from(appearance));
    remoteAppearance = Map<String, dynamic>.from(appearance);
    return getMyProfile();
  }

  @override
  Future<BeeCountCloudProfile> updateMyProfileThemeColor({
    required String hex,
  }) async {
    return getMyProfile();
  }

  @override
  Future<void> dispose() async {
    await _testAuth.closeStream();
  }
}

class _GitHubStaticRuntimeController extends ActiveCloudRuntimeController {
  _GitHubStaticRuntimeController(this.runtime);

  final ActiveCloudRuntime runtime;

  @override
  Future<ActiveCloudRuntime?> build() async => runtime;
}
