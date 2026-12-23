import 'dart:ui' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/polls/voxpop_poll_service.dart';
import '../services/system/logger_service.dart';
import '../utils/app_channel.dart';

class VoxPopPollState {
  const VoxPopPollState({
    this.polls = const [],
    this.dismissedIds = const {},
    this.votedIds = const {},
    this.bannerCooldownAt,
    this.loaded = false,
  });

  final List<VoxPopPoll> polls;
  final Set<String> dismissedIds;
  final Set<String> votedIds;
  final DateTime? bannerCooldownAt;
  final bool loaded;

  /// 当前未过期的全部进行中问卷（定向优先）。
  List<VoxPopPoll> activePolls([DateTime? now]) {
    final current = now ?? DateTime.now();
    return VoxPopPollClient.sortPollsByPriority(
      polls.where((p) => !p.isExpiredAt(current)).toList(),
    );
  }

  /// 尚未参与的进行中问卷。
  List<VoxPopPoll> pendingPolls([DateTime? now]) =>
      activePolls(now).where((p) => !votedIds.contains(p.id)).toList();

  /// 首页当前最多展示的 1 条横幅投票（遵守 24 小时冷却与定向优先）。
  VoxPopPoll? homeBannerPoll([DateTime? now]) =>
      VoxPopPollStore.selectHomeBannerPoll(
        polls: polls,
        dismissedIds: dismissedIds,
        votedIds: votedIds,
        bannerCooldownAt: bannerCooldownAt,
        now: now ?? DateTime.now(),
      );

  bool isVoted(String pollId) => votedIds.contains(pollId);

  VoxPopPollState copyWith({
    List<VoxPopPoll>? polls,
    Set<String>? dismissedIds,
    Set<String>? votedIds,
    DateTime? bannerCooldownAt,
    bool clearCooldown = false,
    bool? loaded,
  }) =>
      VoxPopPollState(
        polls: polls ?? this.polls,
        dismissedIds: dismissedIds ?? this.dismissedIds,
        votedIds: votedIds ?? this.votedIds,
        bannerCooldownAt:
            clearCooldown ? null : (bannerCooldownAt ?? this.bannerCooldownAt),
        loaded: loaded ?? this.loaded,
      );
}

final voxPopPollClientProvider =
    Provider<VoxPopPollClient>((ref) => VoxPopPollClient());

final voxPopAppChannelProvider =
    Provider<String>((ref) => AppChannelConfig.resolve());

final voxPopPollStateProvider =
    StateNotifierProvider<VoxPopPollNotifier, VoxPopPollState>(
  (ref) => VoxPopPollNotifier(
    client: ref.read(voxPopPollClientProvider),
    channel: ref.read(voxPopAppChannelProvider),
  ),
);

class VoxPopPollNotifier extends StateNotifier<VoxPopPollState> {
  VoxPopPollNotifier({
    required this.client,
    required this.channel,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const VoxPopPollState());

  static const String _legacyActivityKeyPrefix = 'voxpop_activity_';

  final VoxPopPollClient client;
  final String channel;
  final DateTime Function() _clock;
  bool _fetching = false;

  Future<VoxPopPollStore> _store() async =>
      VoxPopPollStore(await SharedPreferences.getInstance());

  /// 立即从本地缓存恢复投票状态，不发起网络请求。
  Future<void> loadCached() async {
    try {
      final store = await _store();
      if (!mounted) return;
      state = state.copyWith(
        polls: store.readCachedPolls(),
        dismissedIds: store.readDismissedIds(),
        votedIds: store.readVotedIds(),
        bannerCooldownAt: store.readBannerCooldownAt(),
        loaded: true,
      );
      await _cleanupLegacyActivityKeys(store.prefs);
    } catch (e) {
      logger.warning('VoxPop', '加载本地投票状态失败: $e');
    }
  }

  Future<void> _cleanupLegacyActivityKeys(SharedPreferences prefs) async {
    try {
      final legacyKeys = prefs
          .getKeys()
          .where((key) => key.startsWith(_legacyActivityKeyPrefix))
          .toList();
      for (final key in legacyKeys) {
        await prefs.remove(key);
      }
    } catch (_) {
      // 静默忽略旧版本遗留键清理异常，不影响缓存恢复
    }
  }

  /// 按 3 小时节流策略向 VoxPop 拉取进行中投票，断网静默。
  Future<void> refreshIfNeeded({
    required Locale locale,
    bool force = false,
  }) async {
    if (_fetching) return;
    _fetching = true;
    try {
      final store = await _store();
      if (!state.loaded && mounted) {
        state = state.copyWith(
          polls: store.readCachedPolls(),
          dismissedIds: store.readDismissedIds(),
          votedIds: store.readVotedIds(),
          bannerCooldownAt: store.readBannerCooldownAt(),
          loaded: true,
        );
      }
      final now = _clock();
      if (!store.shouldFetch(now, force: force)) return;
      final lang = locale.languageCode == 'en' ? 'en' : 'zh';
      final feed = await client.fetchActivePolls(
        channel: channel,
        lang: lang,
      );
      final polls = feed.polls;
      await store.writeCachedPolls(polls, now);
      if (!mounted) return;
      state = state.copyWith(
        polls: polls,
        dismissedIds: store.readDismissedIds(),
        votedIds: store.readVotedIds(),
        bannerCooldownAt: store.readBannerCooldownAt(),
        loaded: true,
      );
    } catch (e) {
      logger.info('VoxPop', '静默跳过投票检查: $e');
    } finally {
      _fetching = false;
    }
  }

  Future<void> dismissBanner(String pollId) async {
    final now = _clock();
    final store = await _store();
    final dismissed = await store.recordDismissed(pollId, now);
    if (!mounted) return;
    state = state.copyWith(
      dismissedIds: dismissed,
      bannerCooldownAt: now,
    );
  }

  Future<void> markVoted(String pollId) async {
    final now = _clock();
    final store = await _store();
    final voted = await store.recordVoted(pollId, now);
    if (!mounted) return;
    state = state.copyWith(
      votedIds: voted,
      bannerCooldownAt: now,
    );
  }
}
