import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/github/github_community_models.dart';
import '../services/github/github_community_service.dart';
import '../services/github/github_token_store.dart';
import '../services/system/logger_service.dart';
import '../styles/header_skins.dart';
import 'theme_providers.dart';

enum GitHubCommunityErrorKind {
  none,
  invalidToken,
  rateLimited,
  network,
}

class GitHubCommunityState {
  const GitHubCommunityState({
    this.initialized = false,
    this.token,
    this.profile,
    this.loading = false,
    this.tokenInvalid = false,
    this.errorKind = GitHubCommunityErrorKind.none,
    this.errorDetail,
    this.prefs = const GitHubRewardPreferences(),
  });

  final bool initialized;
  final String? token;
  final GitHubCommunityProfile? profile;
  final bool loading;
  final bool tokenInvalid;
  final GitHubCommunityErrorKind errorKind;
  final String? errorDetail;
  final GitHubRewardPreferences prefs;

  bool get hasToken => token != null && token!.trim().isNotEmpty;
  bool get isBound => hasToken && !tokenInvalid && profile != null;

  String get maskedToken =>
      token == null ? '' : GitHubTokenStore.maskToken(token!);

  GitHubHonorTier get activeTier =>
      isBound ? profile!.primaryTier : GitHubHonorTier.none;

  Set<String> get unlockedCommunitySkinIds =>
      isBound ? profile!.unlockedCommunitySkinIds : const <String>{};

  bool isCommunitySkinUnlocked(String skinId) =>
      unlockedCommunitySkinIds.contains(skinId);

  GitHubCommunityState copyWith({
    bool? initialized,
    String? token,
    bool clearToken = false,
    GitHubCommunityProfile? profile,
    bool clearProfile = false,
    bool? loading,
    bool? tokenInvalid,
    GitHubCommunityErrorKind? errorKind,
    String? errorDetail,
    bool clearError = false,
    GitHubRewardPreferences? prefs,
  }) =>
      GitHubCommunityState(
        initialized: initialized ?? this.initialized,
        token: clearToken ? null : (token ?? this.token),
        profile: clearProfile ? null : (profile ?? this.profile),
        loading: loading ?? this.loading,
        tokenInvalid: tokenInvalid ?? this.tokenInvalid,
        errorKind: clearError
            ? GitHubCommunityErrorKind.none
            : (errorKind ?? this.errorKind),
        errorDetail: clearError ? null : (errorDetail ?? this.errorDetail),
        prefs: prefs ?? this.prefs,
      );
}

final githubCommunityServiceProvider =
    Provider<GitHubCommunityService>((ref) => GitHubCommunityService());

final githubCommunityProvider =
    StateNotifierProvider<GitHubCommunityNotifier, GitHubCommunityState>(
  (ref) => GitHubCommunityNotifier(ref),
);

class GitHubCommunityNotifier extends StateNotifier<GitHubCommunityState> {
  GitHubCommunityNotifier(this._ref) : super(const GitHubCommunityState()) {
    unawaited(_load());
  }

  final Ref _ref;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeSet(GitHubCommunityState next) {
    if (!_disposed) state = next;
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait<dynamic>([
        GitHubTokenStore.getToken(),
        GitHubTokenStore.getCachedProfile(),
        GitHubTokenStore.getRewardPreferences(),
        GitHubTokenStore.isTokenMarkedInvalid(),
      ]);
      final token = results[0] as String?;
      final cached = results[1] as GitHubCommunityProfile?;
      final prefs = results[2] as GitHubRewardPreferences;
      final invalid = results[3] as bool;

      _safeSet(state.copyWith(
        initialized: true,
        token: token,
        clearToken: token == null,
        profile: cached,
        clearProfile: cached == null,
        tokenInvalid: invalid,
        prefs: prefs,
      ));

      _reconcileActiveCommunitySkin();

      // 缓存超过 24 小时且 Token 有效时静默刷新
      if (token != null && !invalid) {
        final stale = cached == null ||
            DateTime.now().difference(cached.fetchedAt) >
                GitHubTokenStore.cacheTtl;
        if (stale) {
          unawaited(refresh(silent: true));
        }
      }
    } catch (e) {
      logger.warning('GitHubCommunity', 'Failed to load state: $e');
      _safeSet(state.copyWith(initialized: true));
    }
  }

  /// 验证并保存用户输入的 GitHub PAT，成功后拉取完整社区身份与跨项目贡献。
  Future<bool> saveAndVerifyToken(String rawToken) async {
    final trimmed = rawToken.trim();
    if (trimmed.isEmpty) return false;
    _safeSet(state.copyWith(loading: true, clearError: true));
    try {
      final service = _ref.read(githubCommunityServiceProvider);
      final profile = await service.verifyAndFetchProfile(trimmed);
      await GitHubTokenStore.saveToken(trimmed);
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.markTokenInvalid(false);
      _safeSet(state.copyWith(
        initialized: true,
        token: trimmed,
        profile: profile,
        loading: false,
        tokenInvalid: false,
        clearError: true,
      ));
      _reconcileActiveCommunitySkin();
      return true;
    } on GitHubTokenInvalidException catch (e) {
      _safeSet(state.copyWith(
        loading: false,
        errorKind: GitHubCommunityErrorKind.invalidToken,
        errorDetail: e.message,
      ));
      return false;
    } on GitHubRateLimitExceededException catch (e) {
      _safeSet(state.copyWith(
        loading: false,
        errorKind: GitHubCommunityErrorKind.rateLimited,
        errorDetail: e.message,
      ));
      return false;
    } catch (e) {
      logger.warning('GitHubCommunity', 'Verify token failed: $e');
      _safeSet(state.copyWith(
        loading: false,
        errorKind: GitHubCommunityErrorKind.network,
        errorDetail: e.toString(),
      ));
      return false;
    }
  }

  /// 重新拉取当前已保存 Token 的社区身份、6 仓贡献与捐赠记录。
  Future<bool> refresh({bool silent = false}) async {
    final token = state.token ?? await GitHubTokenStore.getToken();
    if (token == null || token.isEmpty) return false;
    if (!silent) {
      _safeSet(state.copyWith(loading: true, clearError: true));
    }
    try {
      final service = _ref.read(githubCommunityServiceProvider);
      final profile = await service.verifyAndFetchProfile(token);
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.markTokenInvalid(false);
      _safeSet(state.copyWith(
        token: token,
        profile: profile,
        loading: false,
        tokenInvalid: false,
        clearError: true,
      ));
      _reconcileActiveCommunitySkin();
      return true;
    } on GitHubTokenInvalidException catch (e) {
      await GitHubTokenStore.markTokenInvalid(true);
      _safeSet(state.copyWith(
        loading: false,
        tokenInvalid: true,
        errorKind: GitHubCommunityErrorKind.invalidToken,
        errorDetail: e.message,
      ));
      _reconcileActiveCommunitySkin();
      return false;
    } on GitHubRateLimitExceededException catch (e) {
      if (!silent) {
        _safeSet(state.copyWith(
          loading: false,
          errorKind: GitHubCommunityErrorKind.rateLimited,
          errorDetail: e.message,
        ));
      }
      return false;
    } catch (e) {
      logger.warning('GitHubCommunity', 'Refresh failed: $e');
      if (!silent) {
        _safeSet(state.copyWith(
          loading: false,
          errorKind: GitHubCommunityErrorKind.network,
          errorDetail: e.toString(),
        ));
      }
      return false;
    }
  }

  /// 更新缓存中的速率配额（供检查更新等请求顺带同步）。
  void updateRateLimit(GitHubRateLimit rateLimit) {
    final current = state.profile;
    if (current == null) return;
    final updated = current.copyWith(rateLimit: rateLimit);
    _safeSet(state.copyWith(profile: updated));
    unawaited(GitHubTokenStore.saveCachedProfile(updated));
  }

  /// 外部请求（如检查更新）遇到 HTTP 401 时调用，将 Token 标记为失效并回退社区皮肤。
  Future<void> markTokenUnauthorized() async {
    if (!state.hasToken) return;
    await GitHubTokenStore.markTokenInvalid(true);
    _safeSet(state.copyWith(
      tokenInvalid: true,
      errorKind: GitHubCommunityErrorKind.invalidToken,
    ));
    _reconcileActiveCommunitySkin();
  }

  /// 清除已保存的 Token 并干净回退所有社区奖励装饰与社区皮肤。
  Future<void> clearToken() async {
    await GitHubTokenStore.clearTokenAndProfile();
    _safeSet(state.copyWith(
      clearToken: true,
      clearProfile: true,
      loading: false,
      tokenInvalid: false,
      clearError: true,
    ));
    _reconcileActiveCommunitySkin();
  }

  Future<void> updatePreferences({
    bool? showHaloAndBadge,
    bool? showCustomGreeting,
    bool? showPosterStamp,
  }) async {
    final next = state.prefs.copyWith(
      showHaloAndBadge: showHaloAndBadge,
      showCustomGreeting: showCustomGreeting,
      showPosterStamp: showPosterStamp,
    );
    _safeSet(state.copyWith(prefs: next));
    await GitHubTokenStore.saveRewardPreferences(next);
  }

  /// 若当前正在使用社区典藏皮肤但已解绑/失效，自动回退为纯色并恢复用户自选主题色。
  void _reconcileActiveCommunitySkin() {
    try {
      final activeId = _ref.read(headerSkinProvider);
      if (kAllCommunitySkinIds.contains(activeId) &&
          !state.isCommunitySkinUnlocked(activeId)) {
        applyHeaderSkinWith(_ref.read, kHeaderSkinNone);
      }
    } catch (_) {}
  }
}
