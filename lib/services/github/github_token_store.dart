import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'github_community_models.dart';

/// 本机专用 GitHub Token 与社区缓存存储。
///
/// 严格仅存于本机 SharedPreferences，不参与云同步、配置导入导出与日志输出。
class GitHubTokenStore {
  GitHubTokenStore._();

  static const String _keyToken = 'github_community_pat_v1';
  static const String _keyProfile = 'github_community_profile_v1';
  static const String _keyPrefs = 'github_community_reward_prefs_v1';
  static const String _keyInvalid = 'github_community_token_invalid_v1';
  static const String _keySupportersJson = 'github_community_supporters_json_v1';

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
  }

  static Future<bool> isTokenMarkedInvalid() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyInvalid) ?? false;
  }

  static Future<void> markTokenInvalid(bool invalid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyInvalid, invalid);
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
  }

  /// 更新缓存中的速率配额（供检查更新等请求顺带刷新配额展示）。
  static Future<void> updateCachedRateLimit(GitHubRateLimit rateLimit) async {
    final cached = await getCachedProfile();
    if (cached == null) return;
    await saveCachedProfile(cached.copyWith(rateLimit: rateLimit));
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
  }
}
