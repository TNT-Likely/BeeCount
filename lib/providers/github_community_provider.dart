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

bool _applyingGitHubFromServer = false;

/// 云端下行应用 `github_community` 期间为 `true`，用于抑制回推云端避免回环。
bool get isApplyingGitHubFromServer => _applyingGitHubFromServer;

/// 包裹云端下行写入，期间产生的状态变更不触发 [GitHubCommunityNotifier.onCommunityChanged]。
T runApplyingGitHubFromServer<T>(T Function() body) {
  final prev = _applyingGitHubFromServer;
  _applyingGitHubFromServer = true;
  try {
    return body();
  } finally {
    _applyingGitHubFromServer = prev;
  }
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

  /// 本地 GitHub 社区令牌、荣誉档案或展示偏好发生变更后的同步回推回调（参照 `AIProviderManager.onConfigChanged`）。
  /// [cleared] 为 `true` 表示主动解绑清空（推 `{}`）；为 `false` 表示推送最新快照。
  static void Function({required bool cleared})? onCommunityChanged;

  final Ref _ref;
  bool _disposed = false;
  int _stateVersion = 0;
  int _applyingFromServerDepth = 0;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeSet(GitHubCommunityState next) {
    if (!_disposed) state = next;
  }

  void _notifyCommunityChanged({bool cleared = false}) {
    if (_applyingGitHubFromServer || _applyingFromServerDepth > 0) return;
    try {
      onCommunityChanged?.call(cleared: cleared);
    } catch (e, st) {
      logger.warning(
        'GitHubCommunity',
        'onCommunityChanged failed (non-blocking): $e',
        st,
      );
    }
  }

  Future<void> _load() async {
    final loadVersion = _stateVersion;
    try {
      final results = await Future.wait<dynamic>([
        GitHubTokenStore.getToken(),
        GitHubTokenStore.getCachedProfile(),
        GitHubTokenStore.getRewardPreferences(),
        GitHubTokenStore.isTokenMarkedInvalid(),
      ]);
      if (_disposed || _stateVersion != loadVersion) return;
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

      // 冷启动阶段仅在本地已有明确 token 且明确知道资格（已失效或已加载档案）时才执行本地皮肤校正，
      // 且绝不推送到云端（pushToCloud: false），避免多设备冷启动尚未拉到 github_community 时
      // 把其他设备同步上云的社区皮肤误覆盖回 none。
      if (state.hasToken && (state.tokenInvalid || state.profile != null)) {
        _reconcileActiveCommunitySkin(pushToCloud: false);
      }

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
      if (!_disposed && _stateVersion == loadVersion) {
        _safeSet(state.copyWith(initialized: true));
      }
    }
  }

  /// 应用 BeeCount Cloud `/profile/me` 下行的 `github_community` 字段。
  ///
  /// - `remote` 非空且含有效 token：同步更新内存态（确保紧随其后的 `appearance.header_skin`
  ///   结算时社区皮肤解锁态已就绪），落盘并置 `hasSyncedWithCloud = true`，随后仅在明确无资格
  ///   且非过渡态时本地回退皮肤（不回推云端）。
  /// - `remote` 为 `null` 或空 map（或无有效 token）：仅当 `hasSyncedWithCloud() == true`
  ///   （曾与云端同步过、现对端主动解绑）才清空本机 token/profile 并将社区皮肤本地回退为 `none`
  ///   且恢复原主题色；若 `hasSyncedWithCloud() == false`，保留本机数据等待
  ///   `reconcileProfileToServer` 补推上云。
  Future<void> applyFromServer(Map<String, dynamic>? remote) async {
    _applyingFromServerDepth++;
    try {
      final parsed = GitHubTokenStore.parseRemotePayload(remote);
      if (parsed != null) {
        final version = ++_stateVersion;
        final nextPrefs = parsed.prefs ?? state.prefs;
        runApplyingGitHubFromServer(() {
          _safeSet(state.copyWith(
            initialized: true,
            token: parsed.token,
            profile: parsed.profile,
            clearProfile: parsed.profile == null,
            loading: false,
            tokenInvalid: parsed.tokenInvalid,
            clearError: true,
            prefs: nextPrefs,
          ));
        });

        await GitHubTokenStore.applyFromServer(remote);
        await GitHubTokenStore.setSyncedWithCloud(true);
        if (_disposed || _stateVersion != version) return;

        if (parsed.prefs == null) {
          final persistedPrefs = await GitHubTokenStore.getRewardPreferences();
          if (_disposed || _stateVersion != version) return;
          runApplyingGitHubFromServer(() {
            _safeSet(state.copyWith(prefs: persistedPrefs));
          });
        }

        if (parsed.tokenInvalid || parsed.profile != null) {
          _reconcileActiveCommunitySkin(pushToCloud: false);
        }
        return;
      }

      final startVersion = _stateVersion;
      final syncedBefore = await GitHubTokenStore.hasSyncedWithCloud();
      if (_disposed || _stateVersion != startVersion) return;
      if (!syncedBefore) {
        // 本机从未同步过云端：保留本机可能已有的 Token，等待 reconcileProfileToServer 补推上云。
        return;
      }

      final version = ++_stateVersion;
      await GitHubTokenStore.applyFromServer(remote);
      if (_disposed || _stateVersion != version) return;

      var nextPrefs = state.prefs;
      if (remote != null && remote['prefs'] is Map) {
        try {
          nextPrefs = GitHubRewardPreferences.fromJson(
            Map<String, dynamic>.from(remote['prefs'] as Map),
          );
        } catch (_) {}
      }
      runApplyingGitHubFromServer(() {
        _safeSet(state.copyWith(
          initialized: true,
          clearToken: true,
          clearProfile: true,
          loading: false,
          tokenInvalid: false,
          clearError: true,
          prefs: nextPrefs,
        ));
      });
      _reconcileActiveCommunitySkin(pushToCloud: false);
    } catch (e, st) {
      logger.warning(
        'GitHubCommunity',
        'Failed to apply github_community from server: $e',
        st,
      );
    } finally {
      _applyingFromServerDepth--;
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
      _stateVersion++;
      await GitHubTokenStore.saveToken(trimmed);
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.markTokenInvalid(false);
      // 新绑定的本机令牌尚未确认写入云端前先置 false，避免在云端暂不可达时
      // 被旧的远端 null 误清；推送成功后同步回调会重新置为 true。
      await GitHubTokenStore.setSyncedWithCloud(false);
      _safeSet(state.copyWith(
        initialized: true,
        token: trimmed,
        profile: profile,
        loading: false,
        tokenInvalid: false,
        clearError: true,
      ));
      _reconcileActiveCommunitySkin(pushToCloud: true);
      _notifyCommunityChanged(cleared: false);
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

  /// 重新拉取当前已保存 Token 的社区身份、核心 3 仓贡献与捐赠记录。
  Future<bool> refresh({bool silent = false}) async {
    final token = state.token ?? await GitHubTokenStore.getToken();
    if (token == null || token.isEmpty) return false;
    if (!silent) {
      _safeSet(state.copyWith(loading: true, clearError: true));
    }
    try {
      final service = _ref.read(githubCommunityServiceProvider);
      final profile = await service.verifyAndFetchProfile(token);
      _stateVersion++;
      await GitHubTokenStore.saveCachedProfile(profile);
      await GitHubTokenStore.markTokenInvalid(false);
      _safeSet(state.copyWith(
        initialized: true,
        token: token,
        profile: profile,
        loading: false,
        tokenInvalid: false,
        clearError: true,
      ));
      _reconcileActiveCommunitySkin(pushToCloud: true);
      _notifyCommunityChanged(cleared: false);
      return true;
    } on GitHubTokenInvalidException catch (e) {
      _stateVersion++;
      await GitHubTokenStore.markTokenInvalid(true);
      _safeSet(state.copyWith(
        loading: false,
        tokenInvalid: true,
        errorKind: GitHubCommunityErrorKind.invalidToken,
        errorDetail: e.message,
      ));
      _reconcileActiveCommunitySkin(pushToCloud: true);
      _notifyCommunityChanged(cleared: false);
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
    _stateVersion++;
    await GitHubTokenStore.markTokenInvalid(true);
    _safeSet(state.copyWith(
      tokenInvalid: true,
      errorKind: GitHubCommunityErrorKind.invalidToken,
    ));
    _reconcileActiveCommunitySkin(pushToCloud: true);
    _notifyCommunityChanged(cleared: false);
  }

  /// 清除已保存的 Token 并干净回退所有社区奖励装饰与社区皮肤。
  Future<void> clearToken() async {
    _stateVersion++;
    await GitHubTokenStore.clearTokenAndProfile();
    _safeSet(state.copyWith(
      initialized: true,
      clearToken: true,
      clearProfile: true,
      loading: false,
      tokenInvalid: false,
      clearError: true,
    ));
    _reconcileActiveCommunitySkin(pushToCloud: true);
    _notifyCommunityChanged(cleared: true);
  }

  Future<void> updatePreferences({
    bool? showHaloAndBadge,
    bool? showCustomGreeting,
    bool? showPosterStamp,
  }) async {
    _stateVersion++;
    final next = state.prefs.copyWith(
      showHaloAndBadge: showHaloAndBadge,
      showCustomGreeting: showCustomGreeting,
      showPosterStamp: showPosterStamp,
    );
    _safeSet(state.copyWith(prefs: next));
    await GitHubTokenStore.saveRewardPreferences(next);
    _notifyCommunityChanged(cleared: false);
  }

  /// 若当前正在使用社区典藏皮肤但已解绑/失效/明确无资格，自动回退为纯色并恢复用户自选主题色。
  ///
  /// [pushToCloud] 为 `false` 时包裹在 [runApplyingFromServer] 内仅做本地回退、不推云端，
  /// 防止冷启动尚未完成云同步或远端下行时把其他设备同步上云的社区皮肤静默覆盖回 `none`；
  /// 主动解绑 / 401 失效等本地确认变更时传 `true`，同步回退云端皮肤。
  void _reconcileActiveCommunitySkin({required bool pushToCloud}) {
    try {
      final activeId = _ref.read(headerSkinProvider);
      if (!kAllCommunitySkinIds.contains(activeId) ||
          state.isCommunitySkinUnlocked(activeId)) {
        return;
      }
      if (pushToCloud) {
        applyHeaderSkinWith(_ref.read, kHeaderSkinNone);
      } else {
        runApplyingFromServer(
          () => applyHeaderSkinWith(_ref.read, kHeaderSkinNone),
        );
      }
    } catch (_) {}
  }
}
