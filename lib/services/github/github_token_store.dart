import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'github_community_models.dart';

/// 解析后的远端 `github_community` 同步载荷。
class ParsedGitHubCommunityPayload {
  const ParsedGitHubCommunityPayload({
    required this.token,
    required this.tokenInvalid,
    this.profile,
    this.prefs,
    this.updatedAt,
  });

  final String token;
  final bool tokenInvalid;
  final GitHubCommunityProfile? profile;
  final GitHubRewardPreferences? prefs;
  final int? updatedAt;
}

/// GitHub 只读 Token 与社区荣誉缓存本地存储。
///
/// 持久化于本机 SharedPreferences，并在开启 BeeCount Cloud 时随 `/profile/me`
/// 的 `github_community` 字段在个人账号多端同步；绝不参与配置导入导出与明文日志输出。
class GitHubTokenStore {
  GitHubTokenStore._();

  static const String _keyToken = 'github_community_pat_v1';
  static const String _keyProfile = 'github_community_profile_v1';
  static const String _keyPrefs = 'github_community_reward_prefs_v1';
  static const String _keyInvalid = 'github_community_token_invalid_v1';
  static const String _keySupportersJson = 'github_community_supporters_json_v1';
  static const String _keyCloudSynced = 'github_community_cloud_synced_v1';
  static const String _keyUpdatedAt = 'github_community_updated_at_v1';

  /// 缓存有效期：24 小时，期间可随时手动刷新。
  static const Duration cacheTtl = Duration(hours: 24);

  /// 脱敏展示 Token，例如 `ghp_12••••cdef`。
  static String maskToken(String token) {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.length <= 8) return '••••••••';
    final prefixLen = trimmed.startsWith('github_pat_') ? 11 : 6;
    final safePrefix =
        trimmed.length > prefixLen + 4 ? trimmed.substring(0, prefixLen) : trimmed.substring(0, 4);
    final suffix = trimmed.substring(trimmed.length - 4);
    return '$safePrefix••••••$suffix';
  }

  /// 构造统一的 GitHub REST API 请求头。
  static Map<String, String> buildHeaders({
    String? token,
    String? userAgent,
  }) {
    final headers = <String, String>{
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      'User-Agent': userAgent ?? 'BeeCount-App',
    };
    final trimmed = token?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      headers['Authorization'] = 'Bearer $trimmed';
    }
    return headers;
  }

  /// 从响应头解析 X-RateLimit-*。
  static GitHubRateLimit? parseRateLimitHeaders(Map<String, dynamic> headers) {
    String? first(String name) {
      for (final entry in headers.entries) {
        if (entry.key.toLowerCase() == name.toLowerCase()) {
          final v = entry.value;
          if (v is List && v.isNotEmpty) return v.first?.toString();
          return v?.toString();
        }
      }
      return null;
    }

    final limit = int.tryParse(first('x-ratelimit-limit') ?? '');
    final remaining = int.tryParse(first('x-ratelimit-remaining') ?? '');
    if (limit == null || remaining == null) return null;
    final resetSec = int.tryParse(first('x-ratelimit-reset') ?? '');
    return GitHubRateLimit(
      limit: limit,
      remaining: remaining,
      resetAt: resetSec != null
          ? DateTime.fromMillisecondsSinceEpoch(resetSec * 1000)
          : null,
    );
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_keyToken)?.trim();
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(_keyToken);
    } else {
      await prefs.setString(_keyToken, trimmed);
    }
    await prefs.setBool(_keyInvalid, false);
    await prefs.setInt(_keyUpdatedAt, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<bool> isTokenMarkedInvalid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyInvalid) ?? false;
  }

  static Future<void> markTokenInvalid(bool invalid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyInvalid, invalid);
    await prefs.setInt(_keyUpdatedAt, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<GitHubCommunityProfile?> getCachedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return GitHubCommunityProfile.fromJson(decoded);
      }
      if (decoded is Map) {
        return GitHubCommunityProfile.fromJson(
            Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return null;
  }

  static Future<void> saveCachedProfile(GitHubCommunityProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyProfile, jsonEncode(profile.toJson()));
    await prefs.setInt(_keyUpdatedAt, DateTime.now().millisecondsSinceEpoch);
  }

  /// 更新缓存中的速率配额（供检查更新等请求顺带刷新配额展示）。
  static Future<void> updateCachedRateLimit(GitHubRateLimit rateLimit) async {
    final cached = await getCachedProfile();
    if (cached == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _keyProfile, jsonEncode(cached.copyWith(rateLimit: rateLimit).toJson()));
  }

  static Future<GitHubRewardPreferences> getRewardPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyPrefs);
    if (raw == null || raw.isEmpty) return const GitHubRewardPreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return GitHubRewardPreferences.fromJson(
            Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return const GitHubRewardPreferences();
  }

  static Future<void> saveRewardPreferences(
      GitHubRewardPreferences rewardPrefs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyPrefs, jsonEncode(rewardPrefs.toJson()));
    await prefs.setInt(_keyUpdatedAt, DateTime.now().millisecondsSinceEpoch);
  }

  /// 读取本机动态缓存的最新版 supporters.json。
  static Future<String?> getCachedSupportersJson() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keySupportersJson);
    if (raw == null || raw.trim().isEmpty) return null;
    return raw;
  }

  /// 保存从远端动态拉取的最新 supporters.json（不发版也能实时更新支持者名单）。
  static Future<void> saveCachedSupportersJson(String rawJson) async {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySupportersJson, trimmed);
  }

  /// 彻底清除 Token 与社区身份缓存（保留用户偏好开关）。
  static Future<void> clearTokenAndProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyProfile);
    await prefs.remove(_keyInvalid);
    await prefs.remove(_keyUpdatedAt);
  }

  /// 本机 GitHub 社区配置是否已与当前 BeeCount Cloud 账号同步过。
  /// 用于区分「老版本本机已有 token 但从未推过云」与「已同步过云、对端刚刚解绑清空」。
  static Future<bool> hasSyncedWithCloud() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyCloudSynced) ?? false;
  }

  /// 更新本机云同步标记（退出/切换账号/关闭 BeeCount Cloud 时重置为 `false`）。
  static Future<void> setSyncedWithCloud(bool synced) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCloudSynced, synced);
  }

  /// 构造用于同步到 BeeCount Cloud `/profile/me` (`github_community`) 的完整快照。
  /// 若本机未保存 Token 返回 `null`；若已保存 Token，返回符合共享契约的完整 map。
  static Future<Map<String, dynamic>?> snapshotForSync() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final tokenInvalid = prefs.getBool(_keyInvalid) ?? false;
    final profile = await getCachedProfile();
    final rewardPrefs = await getRewardPreferences();
    final updatedAt = prefs.getInt(_keyUpdatedAt) ??
        DateTime.now().millisecondsSinceEpoch;
    return <String, dynamic>{
      'version': 1,
      'token': token,
      'tokenInvalid': tokenInvalid,
      'updatedAt': updatedAt,
      'profile': profile?.toJson(),
      'prefs': rewardPrefs.toJson(),
    };
  }

  /// 解析服务端返回的 `github_community` dict；若为 `null`、空 map 或缺少有效 token，返回 `null`。
  static ParsedGitHubCommunityPayload? parseRemotePayload(
    Map<String, dynamic>? remote,
  ) {
    if (remote == null || remote.isEmpty) return null;
    final rawToken = remote['token']?.toString().trim();
    if (rawToken == null || rawToken.isEmpty) return null;
    final tokenInvalid = remote['tokenInvalid'] == true;

    GitHubCommunityProfile? profile;
    final rawProfile = remote['profile'];
    if (rawProfile is Map) {
      try {
        final parsed = GitHubCommunityProfile.fromJson(
          Map<String, dynamic>.from(rawProfile),
        );
        if (parsed.login.trim().isNotEmpty) {
          profile = parsed;
        }
      } catch (_) {}
    }

    GitHubRewardPreferences? rewardPrefs;
    final rawPrefs = remote['prefs'];
    if (rawPrefs is Map) {
      try {
        rewardPrefs = GitHubRewardPreferences.fromJson(
          Map<String, dynamic>.from(rawPrefs),
        );
      } catch (_) {}
    }

    final rawUpdatedAt = remote['updatedAt'];
    final updatedAt = rawUpdatedAt is num ? rawUpdatedAt.toInt() : null;

    return ParsedGitHubCommunityPayload(
      token: rawToken,
      tokenInvalid: tokenInvalid,
      profile: profile,
      prefs: rewardPrefs,
      updatedAt: updatedAt,
    );
  }

  /// 将 BeeCount Cloud `/profile/me` 返回的 `github_community` 落盘到本地 SharedPreferences。
  ///
  /// - 当 `remote == null || remote.isEmpty`（或不含有效 token）：清空本机 token、profile、
  ///   invalid 标记与 updatedAt（默认保留本机 prefs；若 remote 携带 prefs 则按需更新）。
  /// - 当 `remote` 非空且含有效 token：比对并写入 token、tokenInvalid、profile、prefs 与 updatedAt。
  /// - 严禁打印 Token 明文。
  static Future<void> applyFromServer(Map<String, dynamic>? remote) async {
    final prefs = await SharedPreferences.getInstance();
    final parsed = parseRemotePayload(remote);
    if (parsed == null) {
      await prefs.remove(_keyToken);
      await prefs.remove(_keyProfile);
      await prefs.remove(_keyInvalid);
      await prefs.remove(_keyUpdatedAt);
      if (remote != null && remote['prefs'] is Map) {
        try {
          final rewardPrefs = GitHubRewardPreferences.fromJson(
            Map<String, dynamic>.from(remote['prefs'] as Map),
          );
          final nextPrefsJson = jsonEncode(rewardPrefs.toJson());
          if (prefs.getString(_keyPrefs) != nextPrefsJson) {
            await prefs.setString(_keyPrefs, nextPrefsJson);
          }
        } catch (_) {}
      }
      return;
    }

    if (prefs.getString(_keyToken) != parsed.token) {
      await prefs.setString(_keyToken, parsed.token);
    }
    if (!prefs.containsKey(_keyInvalid) ||
        prefs.getBool(_keyInvalid) != parsed.tokenInvalid) {
      await prefs.setBool(_keyInvalid, parsed.tokenInvalid);
    }
    if (parsed.profile != null) {
      final nextProfileJson = jsonEncode(parsed.profile!.toJson());
      if (prefs.getString(_keyProfile) != nextProfileJson) {
        await prefs.setString(_keyProfile, nextProfileJson);
      }
    } else if (prefs.containsKey(_keyProfile)) {
      await prefs.remove(_keyProfile);
    }
    if (parsed.prefs != null) {
      final nextPrefsJson = jsonEncode(parsed.prefs!.toJson());
      if (prefs.getString(_keyPrefs) != nextPrefsJson) {
        await prefs.setString(_keyPrefs, nextPrefsJson);
      }
    }
    if (parsed.updatedAt != null &&
        prefs.getInt(_keyUpdatedAt) != parsed.updatedAt) {
      await prefs.setInt(_keyUpdatedAt, parsed.updatedAt!);
    }
  }
}
