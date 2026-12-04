import 'dart:io' show Platform;
import 'dart:ui' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/polls/voxpop_activity_store.dart';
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
    activityEnabled: AppChannelConfig.voxPopActivityEnabled &&
        (Platform.isIOS || Platform.isAndroid),
  ),
);

class VoxPopPollNotifier extends StateNotifier<VoxPopPollState> {
  VoxPopPollNotifier({
    required this.client,
    required this.channel,
    this.activityEnabled = false,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        super(const VoxPopPollState());

  final VoxPopPollClient client;
  final String channel;
  final bool activityEnabled;
  final DateTime Function() _clock;
  bool _fetching = false;

  Future<VoxPopPollStore> _store() async =>
      VoxPopPollStore(await SharedPreferences.getInstance());

  VoxPopActivityStore _activityStore(SharedPreferences prefs) =>
      VoxPopActivityStore(
        prefs,
        baseUrl: client.baseUrl,
        app: client.appSlug,
        channel: channel,
      );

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
    } catch (e) {
      logger.warning('VoxPop', '加载本地投票状态失败: $e');
    }
  }

  /// 本地记录一次 App 打开（离线也会计入，等下次拉取投票时顺路匿名汇总）。
  Future<void> recordAppOpen({required bool isColdStart}) async {
    if (!activityEnabled) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await _activityStore(prefs)
          .recordOpen(_clock(), isColdStart: isColdStart);
    } catch (e) {
      logger.warning('VoxPop', '记录本地打开次数失败: $e');
    }
  }

  /// 按节流策略向 VoxPop 拉取进行中投票；顺路携带方案 B 零 ID 周期与打开计数，断网静默。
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
      final activityStore =
          activityEnabled ? _activityStore(store.prefs) : null;
      VoxPopActivityBatch? activity;
      try {
        activity = await activityStore?.prepare(now);
      } catch (e) {
        logger.warning('VoxPop', '准备活动批次失败: $e');
      }
      final feed = await client.fetchActivePolls(
        channel: channel,
        lang: lang,
        activity: activity,
      );
      final ack = feed.activityAck;
      if (ack != null && ack == activity?.id) {
        try {
          await activityStore?.acknowledge(ack);
        } catch (e) {
          logger.warning('VoxPop', '保存活动批次确认失败: $e');
        }
      }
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
