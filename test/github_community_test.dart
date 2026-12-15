import 'dart:convert';
import 'dart:io';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/settings/github_community_page.dart';
import 'package:beecount/pages/settings/support/bindings/support_platform.dart';
import 'package:beecount/pages/shared/widgets/community_honor_widgets.dart';
import 'package:beecount/providers/github_community_provider.dart';
import 'package:beecount/providers/theme_providers.dart';
import 'package:beecount/services/github/github_community_models.dart';
import 'package:beecount/services/github/github_community_service.dart';
import 'package:beecount/services/github/github_token_store.dart';
import 'package:beecount/services/update/github_mirror_service.dart';
import 'package:beecount/services/update/update_checker.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:beecount_business_ui/share_posters.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    test('aggregates 6 repos, rate limit headers, star & supporters.json',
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
    const apk =
        'https://github.com/TNT-Likely/BeeCount/releases/download/v9.9.9/beecount-9.9.9.apk';
    Map<String, dynamic> release(String url) => {
          'tag_name': 'v9.9.9',
          'body': 'Release',
          'draft': false,
          'prerelease': false,
          'html_url':
              'https://github.com/TNT-Likely/BeeCount/releases/tag/v9.9.9',
          'assets': [
            {'name': 'beecount-9.9.9.apk', 'browser_download_url': url}
          ],
        };
    test('direct selection never contacts a mirror', () async {
      await GitHubMirrorService.setSelectedMirrorId('direct');
      final adapter = _FakeHttpAdapter((_) => _jsonBody(release(apk)));
      await UpdateChecker.checkUpdate(
          dio: Dio()..httpClientAdapter = adapter,
          currentVersionOverride: () async => '4.1.1');
      expect(adapter.requests.single.uri.toString(), UpdateChecker.latestReleaseApiUrl);
    });

    test(
        'valid mirror response avoids official request and sends no credentials',
        () async {
      final adapter = _FakeHttpAdapter((_) => _jsonBody(release(apk)));
      await GitHubMirrorService.setSelectedMirrorId('gh_ddlc');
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
          'https://gh.ddlc.top/${UpdateChecker.latestReleaseApiUrl}');
      expect(request.followRedirects, isFalse);
      expect(request.headers.keys.map((k) => k.toLowerCase()),
          isNot(contains('authorization')));
      expect(request.headers.keys.map((k) => k.toLowerCase()),
          isNot(contains('cookie')));
    });

    for (final problem in [
      'unexpected link',
      'HTML',
      'empty assets',
      'timeout',
      'rate limited',
      'draft',
      'wrong repository'
    ]) {
      test('$problem on mirror falls back to authenticated official API',
          () async {
        await GitHubMirrorService.setSelectedMirrorId('gh_proxy');
        final adapter = _FakeHttpAdapter((opts) {
          if (opts.uri.host == 'api.github.com') return _jsonBody(release(apk));
          if (problem == 'timeout') {
            throw DioException.connectionTimeout(
                timeout: const Duration(seconds: 1), requestOptions: opts);
          }
          if (problem == 'HTML') return ResponseBody.fromString('<html/>', 200);
          if (problem == 'rate limited') return _jsonBody({}, statusCode: 429);
          final data = release(problem == 'unexpected link'
              ? 'https://example.org/file.apk'
              : apk);
          if (problem == 'empty assets') data['assets'] = [];
          if (problem == 'draft') data['draft'] = true;
          if (problem == 'wrong repository') {
            data['html_url'] =
                'https://github.com/other/project/releases/tag/v9.9.9';
          }
          return _jsonBody(data);
        });
        final result = await UpdateChecker.checkUpdate(
            dio: Dio()..httpClientAdapter = adapter,
            tokenOverride: 'test',
            currentVersionOverride: () async => '4.1.1');
        expect(adapter.requests.map((r) => r.uri.host),
            ['gh-proxy.com', 'api.github.com']);
        expect(adapter.requests.last.headers['Authorization'], 'Bearer test');
        expect(result.downloadUrl, apk);
      });
    }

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
}
