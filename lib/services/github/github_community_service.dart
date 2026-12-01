import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show rootBundle;
import '../system/logger_service.dart';
import 'github_community_models.dart';
import 'github_token_store.dart';

class GitHubTokenInvalidException implements Exception {
  const GitHubTokenInvalidException([this.message = 'Unauthorized']);
  final String message;
  @override
  String toString() => 'GitHubTokenInvalidException: $message';
}

class GitHubRateLimitExceededException implements Exception {
  const GitHubRateLimitExceededException([this.message = 'Rate limit exceeded']);
  final String message;
  @override
  String toString() => 'GitHubRateLimitExceededException: $message';
}

/// 解析后的支持者清单（含维护者特判名单、档位阈值与支持者记录）。
class ParsedSupportersRegistry {
  const ParsedSupportersRegistry({
    this.maintainers = const {},
    this.thresholds = const GitHubDonationThresholds(),
    this.supportersByLogin = const {},
  });

  final Set<String> maintainers;
  final GitHubDonationThresholds thresholds;
  final Map<String, GitHubDonationInfo> supportersByLogin;
}

/// GitHub 社区身份核验、跨 6 仓贡献汇总与捐赠名单匹配服务。
class GitHubCommunityService {
  GitHubCommunityService({
    Dio? dio,
    Future<String?> Function()? bundledSupportersLoader,
    Future<String?> Function()? cachedSupportersLoader,
    Future<void> Function(String rawJson)? cachedSupportersSaver,
  })  : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 25),
              sendTimeout: const Duration(seconds: 20),
              validateStatus: (status) => status != null && status < 500,
            )),
        _bundledSupportersLoader =
            bundledSupportersLoader ?? _defaultBundledSupportersLoader,
        _cachedSupportersLoader =
            cachedSupportersLoader ?? GitHubTokenStore.getCachedSupportersJson,
        _cachedSupportersSaver =
            cachedSupportersSaver ?? GitHubTokenStore.saveCachedSupportersJson;

  final Dio _dio;
  final Future<String?> Function() _bundledSupportersLoader;
  final Future<String?> Function() _cachedSupportersLoader;
  final Future<void> Function(String rawJson) _cachedSupportersSaver;

  static const String _apiBase = 'https://api.github.com';
  static const String bundledSupportersAssetPath =
      'docs/donate/supporters.json';

  static Future<String?> _defaultBundledSupportersLoader() async {
    try {
      return await rootBundle.loadString(bundledSupportersAssetPath);
    } catch (_) {
      return null;
    }
  }

  /// 使用用户填写的只读 PAT 校验身份并聚合 6 个关联项目贡献与捐赠记录。
  Future<GitHubCommunityProfile> verifyAndFetchProfile(String rawToken) async {
    final token = rawToken.trim();
    if (token.isEmpty) {
      throw const GitHubTokenInvalidException('Token is empty');
    }
    final headers = GitHubTokenStore.buildHeaders(token: token);
    final options = Options(headers: headers);

    // 1. 校验 Token 并获取用户身份与实时速率配额
    final userResp = await _dio.get<dynamic>('$_apiBase/user', options: options);
    final userRateLimit =
        GitHubTokenStore.parseRateLimitHeaders(userResp.headers.map);
    if (userResp.statusCode == 401) {
      throw const GitHubTokenInvalidException('HTTP 401');
    }
    if (userResp.statusCode == 403 || userResp.statusCode == 429) {
      if (userRateLimit != null && userRateLimit.remaining == 0) {
        throw const GitHubRateLimitExceededException();
      }
      throw const GitHubTokenInvalidException('HTTP 403');
    }
    if (userResp.statusCode != 200 || userResp.data is! Map) {
      throw Exception('GitHub /user failed: HTTP ${userResp.statusCode}');
    }

    final userMap = Map<String, dynamic>.from(userResp.data as Map);
    final login = userMap['login']?.toString().trim() ?? '';
    if (login.isEmpty) {
      throw const GitHubTokenInvalidException('Missing login');
    }
    final displayName = userMap['name']?.toString().trim();
    final avatarUrl = userMap['avatar_url']?.toString().trim();

    // 2. 并行拉取：已合并 PR、Issue、各仓 Commit 数、Star 状态与支持者清单
    final prFuture = _fetchSearchRepoCounts(
      query: _buildRepoSearchQuery(login: login, type: 'pr', mergedOnly: true),
      options: options,
    );
    final issueFuture = _fetchSearchRepoCounts(
      query: _buildRepoSearchQuery(login: login, type: 'issue', mergedOnly: false),
      options: options,
    );
    final commitFutures = [
      for (final repo in kBeeCountEcosystemRepos)
        _fetchRepoCommitCount(repo: repo, login: login, options: options)
    ];
    final starFuture = _fetchStarredMainRepo(options: options);
    final supportersFuture = _fetchSupportersRegistry(options: options);

    final results = await Future.wait<dynamic>([
      prFuture,
      issueFuture,
      Future.wait<int>(commitFutures),
      starFuture,
      supportersFuture,
    ]);

    final prByRepo = results[0] as Map<String, int>;
    final issueByRepo = results[1] as Map<String, int>;
    final commitCounts = results[2] as List<int>;
    final starred = results[3] as bool;
    final registry = results[4] as ParsedSupportersRegistry;

    final contributions = <GitHubRepoContribution>[];
    for (var i = 0; i < kBeeCountEcosystemRepos.length; i++) {
      final repo = kBeeCountEcosystemRepos[i];
      final key = repo.fullName.toLowerCase();
      contributions.add(GitHubRepoContribution(
        repo: repo.name,
        commits: commitCounts[i],
        mergedPrs: prByRepo[key] ?? 0,
        issues: issueByRepo[key] ?? 0,
      ));
    }

    final loginLower = login.toLowerCase();
    final isMaintainer = kBuiltInMaintainerLogins.contains(loginLower) ||
        registry.maintainers.contains(loginLower);
    final donation = registry.supportersByLogin[loginLower];

    return GitHubCommunityProfile(
      login: login,
      displayName: (displayName == null || displayName.isEmpty) ? null : displayName,
      avatarUrl: (avatarUrl == null || avatarUrl.isEmpty) ? null : avatarUrl,
      isMaintainer: isMaintainer,
      starredMainRepo: starred,
      contributions: contributions,
      donation: donation,
      donationThresholds: registry.thresholds,
      rateLimit: userRateLimit,
      fetchedAt: DateTime.now(),
    );
  }

  String _buildRepoSearchQuery({
    required String login,
    required String type,
    required bool mergedOnly,
  }) {
    final repoClause =
        kBeeCountEcosystemRepos.map((r) => 'repo:${r.fullName}').join(' ');
    final merged = mergedOnly ? ' is:merged' : '';
    return 'type:$type$merged author:$login $repoClause';
  }

  /// 通过 GitHub Search API 一次性按仓库聚合 PR 或 Issue 数量。
  Future<Map<String, int>> _fetchSearchRepoCounts({
    required String query,
    required Options options,
  }) async {
    final counts = <String, int>{};
    try {
      final resp = await _dio.get<dynamic>(
        '$_apiBase/search/issues',
        queryParameters: {'q': query, 'per_page': 100},
        options: options,
      );
      if (resp.statusCode != 200 || resp.data is! Map) return counts;
      final items = resp.data['items'] as List? ?? const [];
      for (final item in items) {
        if (item is! Map) continue;
        final repoUrl = item['repository_url']?.toString() ?? '';
        final match = RegExp(r'/repos/([^/]+/[^/]+)$').firstMatch(repoUrl);
        if (match != null) {
          final fullName = match.group(1)!.toLowerCase();
          counts[fullName] = (counts[fullName] ?? 0) + 1;
        }
      }
    } catch (e) {
      logger.warning('GitHubCommunity', 'Search API query failed: $e');
    }
    return counts;
  }

  /// 查询单仓 Commit 数量：使用 per_page=1 + Link 头 rel="last" 页码，极轻量。
  Future<int> _fetchRepoCommitCount({
    required GitHubEcosystemRepo repo,
    required String login,
    required Options options,
  }) async {
    try {
      final resp = await _dio.get<dynamic>(
        '$_apiBase/repos/${repo.fullName}/commits',
        queryParameters: {'author': login, 'per_page': 1},
        options: options,
      );
      if (resp.statusCode != 200) return 0;
      final data = resp.data;
      if (data is! List || data.isEmpty) return 0;
      final link = resp.headers.value('link');
      final lastPage = parseLastPageFromLinkHeader(link);
      return lastPage ?? data.length;
    } catch (e) {
      logger.warning(
          'GitHubCommunity', 'Commit count query failed (${repo.name}): $e');
      return 0;
    }
  }

  /// 检查是否已 Star 主仓库。
  Future<bool> _fetchStarredMainRepo({required Options options}) async {
    try {
      final resp = await _dio.get<dynamic>(
        '$_apiBase/user/starred/TNT-Likely/BeeCount',
        options: options,
      );
      return resp.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  /// 三级策略加载支持者清单：
  /// 1. 优先联网动态拉取 GitHub main 分支最新 `docs/donate/supporters.json` 并刷新本地动态缓存（无需发版即可生效）；
  /// 2. 远端不可用时回退到本地动态缓存（若有）；
  /// 3. 若远端 `supporters.json` 尚未合入但 `README.md` 可达，解析 `README.md` 并与随包打包的基线配置合并；
  /// 4. 最终兜底读取随包打包的本地 `docs/donate/supporters.json`。
  Future<ParsedSupportersRegistry> _fetchSupportersRegistry({
    required Options options,
  }) async {
    ParsedSupportersRegistry? bundled;
    try {
      final rawBundled = await _bundledSupportersLoader();
      if (rawBundled != null && rawBundled.trim().isNotEmpty) {
        bundled = parseSupportersJson(rawBundled);
      }
    } catch (e) {
      logger.warning(
          'GitHubCommunity', 'Bundled supporters.json load failed: $e');
    }

    // 1. 动态拉取远端最新版 docs/donate/supporters.json
    try {
      final resp = await _dio.get<dynamic>(
        '$_apiBase/repos/TNT-Likely/BeeCount/contents/docs/donate/supporters.json',
        options: options,
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final decoded = _decodeGitHubFileContent(resp.data as Map);
        if (decoded != null && decoded.trim().isNotEmpty) {
          final parsed = parseSupportersJson(decoded);
          try {
            await _cachedSupportersSaver(decoded);
          } catch (_) {}
          return _mergeWithBundledBaseline(parsed, bundled);
        }
      }
    } catch (e) {
      logger.warning('GitHubCommunity', 'supporters.json fetch failed: $e');
    }

    // 2. 优先使用本机之前动态更新缓存过的最新版 JSON
    try {
      final cachedRaw = await _cachedSupportersLoader();
      if (cachedRaw != null && cachedRaw.trim().isNotEmpty) {
        return _mergeWithBundledBaseline(
          parseSupportersJson(cachedRaw),
          bundled,
        );
      }
    } catch (e) {
      logger.warning('GitHubCommunity', 'Cached supporters.json load failed: $e');
    }

    // 3. 回退解析远端 README.md 中的「感谢支持者」表格（并与本地打包基线合并）
    try {
      final resp = await _dio.get<dynamic>(
        '$_apiBase/repos/TNT-Likely/BeeCount/contents/README.md',
        options: options,
      );
      if (resp.statusCode == 200 && resp.data is Map) {
        final decoded = _decodeGitHubFileContent(resp.data as Map);
        if (decoded != null && decoded.isNotEmpty) {
          final fromReadme = parseReadmeSupporters(decoded);
          if (fromReadme.supportersByLogin.isNotEmpty) {
            return _mergeWithBundledBaseline(fromReadme, bundled);
          }
        }
      }
    } catch (e) {
      logger.warning('GitHubCommunity', 'README.md fallback fetch failed: $e');
    }

    // 4. 离线 / 兜底：返回随包打包的本地 docs/donate/supporters.json
    return bundled ?? const ParsedSupportersRegistry();
  }

  static ParsedSupportersRegistry _mergeWithBundledBaseline(
    ParsedSupportersRegistry primary,
    ParsedSupportersRegistry? baseline,
  ) {
    if (baseline == null) return primary;
    final mergedMaintainers = <String>{
      ...baseline.maintainers,
      ...primary.maintainers,
    };
    final mergedSupporters = <String, GitHubDonationInfo>{
      ...baseline.supportersByLogin,
      ...primary.supportersByLogin,
    };
    return ParsedSupportersRegistry(
      maintainers: mergedMaintainers,
      thresholds: primary.supportersByLogin.isNotEmpty ||
              primary.maintainers.isNotEmpty
          ? primary.thresholds
          : baseline.thresholds,
      supportersByLogin: mergedSupporters,
    );
  }

  static String? _decodeGitHubFileContent(Map<dynamic, dynamic> body) {
    final content = body['content']?.toString();
    if (content == null || content.isEmpty) return null;
    final encoding = body['encoding']?.toString();
    if (encoding == 'base64') {
      final normalized = content.replaceAll(RegExp(r'\s+'), '');
      return utf8.decode(base64Decode(normalized), allowMalformed: true);
    }
    return content;
  }

  /// 解析 Link 响应头中 `rel="last"` 的页码。
  @visibleForTesting
  static int? parseLastPageFromLinkHeader(String? linkHeader) {
    if (linkHeader == null || linkHeader.isEmpty) return null;
    final match =
        RegExp(r'[?&]page=(\d+)[^>]*>;\s*rel="last"').firstMatch(linkHeader);
    if (match == null) return null;
    return int.tryParse(match.group(1) ?? '');
  }

  /// 解析结构化 `docs/donate/supporters.json`。
  @visibleForTesting
  static ParsedSupportersRegistry parseSupportersJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) return const ParsedSupportersRegistry();
    final map = Map<String, dynamic>.from(decoded);

    final maintainers = <String>{};
    final rawMaintainers = map['maintainers'] as List? ?? const [];
    for (final m in rawMaintainers) {
      final login = m?.toString().trim().toLowerCase();
      if (login != null && login.isNotEmpty) maintainers.add(login);
    }

    final thresholds = map['tiers'] is Map
        ? GitHubDonationThresholds.fromJson(
            Map<String, dynamic>.from(map['tiers'] as Map))
        : const GitHubDonationThresholds();

    final supporters = <String, GitHubDonationInfo>{};
    final rawList = map['supporters'] as List? ?? const [];
    for (final entry in rawList) {
      if (entry is! Map) continue;
      final github = entry['github']?.toString().trim().toLowerCase();
      if (github == null || github.isEmpty) continue;
      final amount = (entry['amountCny'] as num?)?.toDouble() ?? 0;
      if (amount <= 0) continue;
      final existing = supporters[github];
      supporters[github] = GitHubDonationInfo(
        amountCny: (existing?.amountCny ?? 0) + amount,
        displayName: entry['name']?.toString().trim() ?? existing?.displayName,
        since: entry['since']?.toString().trim() ?? existing?.since,
      );
    }

    return ParsedSupportersRegistry(
      maintainers: maintainers,
      thresholds: thresholds,
      supportersByLogin: supporters,
    );
  }

  /// 兼容回退：从 README.md 的「感谢支持者」HTML 表格中提取带 GitHub 链接的支持者与金额。
  @visibleForTesting
  static ParsedSupportersRegistry parseReadmeSupporters(String markdown) {
    final supporters = <String, GitHubDonationInfo>{};
    final pattern = RegExp(
      r'href="https://github\.com/([A-Za-z0-9-]+)"[^>]*>.*?alt="([^"]*)"[^>]*>.*?</a><br\s*/?>\s*[¥￥]([0-9]+(?:\.[0-9]+)?)',
      caseSensitive: false,
      dotAll: true,
    );
    for (final match in pattern.allMatches(markdown)) {
      final login = match.group(1)?.trim().toLowerCase();
      final name = match.group(2)?.trim();
      final amount = double.tryParse(match.group(3) ?? '');
      if (login == null || login.isEmpty || amount == null || amount <= 0) {
        continue;
      }
      final existing = supporters[login];
      supporters[login] = GitHubDonationInfo(
        amountCny: (existing?.amountCny ?? 0) + amount,
        displayName: (name != null && name.isNotEmpty)
            ? name
            : existing?.displayName,
      );
    }
    return ParsedSupportersRegistry(supportersByLogin: supporters);
  }
}
