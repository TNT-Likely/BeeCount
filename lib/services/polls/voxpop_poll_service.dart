import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_channel.dart';
import '../system/logger_service.dart';
import 'voxpop_activity_store.dart';

/// VoxPop 发现接口返回的进行中问卷条目。
class VoxPopPoll {
  const VoxPopPoll({
    required this.id,
    required this.title,
    this.description = '',
    required this.url,
    this.embedUrl,
    this.targeted = false,
    this.closeAt,
    this.accent,
  });

  final String id;
  final String title;
  final String description;
  final String url;
  final String? embedUrl;
  final bool targeted;
  final int? closeAt;
  final String? accent;

  bool isExpiredAt(DateTime now) {
    final deadline = closeAt;
    if (deadline == null) return false;
    return deadline <= now.millisecondsSinceEpoch ~/ 1000;
  }

  /// 生成内嵌 WebView 使用的 URL（始终同步 App 深浅模式、当前主题色和 app_chrome）。
  Uri buildEmbedUri({
    required bool dark,
    required String primaryHex,
    bool transparentBackground = false,
  }) {
    final raw = (embedUrl != null && embedUrl!.isNotEmpty) ? embedUrl! : url;
    final parsed = Uri.parse(raw);
    final params = Map<String, String>.from(parsed.queryParameters);
    params['theme'] = dark ? 'dark' : 'light';
    params['chrome'] = 'app';
    if (transparentBackground) params['background'] = 'transparent';
    final cleanHex = primaryHex.replaceFirst('#', '').trim();
    if (cleanHex.isNotEmpty) {
      params['accent'] = cleanHex;
    }
    return parsed.replace(queryParameters: params);
  }

  /// 生成外部浏览器兜底打开的标准问卷 URL。
  Uri buildBrowserUri() => Uri.parse(url);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'url': url,
        if (embedUrl != null) 'embedUrl': embedUrl,
        'targeted': targeted,
        if (closeAt != null) 'closeAt': closeAt,
        if (accent != null) 'accent': accent,
      };

  static VoxPopPoll? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString().trim() ?? '';
    final title = raw['title']?.toString().trim() ?? '';
    final url = raw['url']?.toString().trim() ?? '';
    if (id.isEmpty || title.isEmpty || url.isEmpty) return null;
    final parsedUrl = Uri.tryParse(url);
    if (parsedUrl == null || !parsedUrl.hasScheme) return null;
    final rawEmbed = raw['embedUrl']?.toString().trim();
    final validEmbed = (rawEmbed != null &&
            rawEmbed.isNotEmpty &&
            Uri.tryParse(rawEmbed)?.hasScheme == true)
        ? rawEmbed
        : null;
    final rawClose = raw['closeAt'];
    final closeAt = rawClose is num ? rawClose.toInt() : null;
    final accent = raw['accent']?.toString().trim();
    return VoxPopPoll(
      id: id,
      title: title,
      description: raw['description']?.toString().trim() ?? '',
      url: url,
      embedUrl: validEmbed,
      targeted: raw['targeted'] == true,
      closeAt: closeAt,
      accent: (accent != null && accent.isNotEmpty) ? accent : null,
    );
  }
}

class VoxPopPollFeed {
  const VoxPopPollFeed(this.polls, {this.activityAck});

  final List<VoxPopPoll> polls;
  final String? activityAck;
}

/// 投票发现接口客户端，可随请求提交匿名活动批次。
class VoxPopPollClient {
  VoxPopPollClient({
    Dio? dio,
    String? baseUrl,
    String? appSlug,
  })  : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 8),
            )),
        baseUrl = (baseUrl ?? AppChannelConfig.voxPopBaseUrl)
            .replaceFirst(RegExp(r'/+$'), ''),
        appSlug = appSlug ?? AppChannelConfig.voxPopAppSlug;

  final Dio _dio;
  final String baseUrl;
  final String appSlug;

  Future<VoxPopPollFeed> fetchActivePolls({
    required String channel,
    required String lang,
    VoxPopActivityBatch? activity,
  }) async {
    final normalizedLang = lang.toLowerCase().startsWith('en') ? 'en' : 'zh';
    final query = <String, String>{
      'app': appSlug,
      'channel': channel,
      'lang': normalizedLang,
      if (activity != null) ...activity.toQueryParameters(),
    };
    final uri =
        Uri.parse('$baseUrl/api/app/polls').replace(queryParameters: query);
    final response = await _dio.getUri<Object>(
      uri,
      options: Options(
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
        },
        responseType: ResponseType.json,
      ),
    );
    if (response.statusCode != 200) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Unexpected VoxPop status: ${response.statusCode}',
      );
    }
    final data = response.data is String
        ? jsonDecode(response.data as String)
        : response.data;
    if (data is! Map || data['polls'] is! List) return const VoxPopPollFeed([]);
    final now = DateTime.now();
    final polls = <VoxPopPoll>[];
    for (final item in data['polls'] as List) {
      final poll = VoxPopPoll.fromJson(item);
      if (poll != null && !poll.isExpiredAt(now)) {
        polls.add(poll);
      }
    }
    final ack = data['activityAck'];
    return VoxPopPollFeed(
      sortPollsByPriority(polls),
      activityAck: ack is String ? ack : null,
    );
  }

  /// 渠道定向问卷排在通用问卷之前，同级保持服务端时间顺序。
  static List<VoxPopPoll> sortPollsByPriority(List<VoxPopPoll> polls) {
    final targeted = <VoxPopPoll>[];
    final general = <VoxPopPoll>[];
    for (final poll in polls) {
      if (poll.targeted) {
        targeted.add(poll);
      } else {
        general.add(poll);
      }
    }
    return [...targeted, ...general];
  }
}

/// 投票本地缓存、收敛状态与首页 24 小时防打扰冷却策略。
class VoxPopPollStore {
  VoxPopPollStore(this.prefs);

  final SharedPreferences prefs;

  static const String cachedPollsKey = 'voxpop_cached_polls_v1';
  static const String lastFetchMsKey = 'voxpop_last_fetch_ms_v1';
  static const String dismissedIdsKey = 'voxpop_dismissed_ids_v1';
  static const String votedIdsKey = 'voxpop_voted_ids_v1';
  static const String bannerCooldownMsKey = 'voxpop_banner_cooldown_ms_v1';

  /// 回前台拉取最小间隔（避免频繁切前后台刷请求）。
  static const Duration fetchThrottle = Duration(minutes: 30);

  /// 关闭或投完一份问卷后，首页横幅冷却 24 小时再轮换下一份，避免连续轰炸。
  static const Duration bannerCooldown = Duration(hours: 24);

  List<VoxPopPoll> readCachedPolls() {
    final raw = prefs.getString(cachedPollsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final list = <VoxPopPoll>[];
      for (final item in decoded) {
        final poll = VoxPopPoll.fromJson(item);
        if (poll != null) list.add(poll);
      }
      return VoxPopPollClient.sortPollsByPriority(list);
    } catch (e) {
      logger.warning('VoxPop', '读取本地投票缓存失败: $e');
      return const [];
    }
  }

  Future<void> writeCachedPolls(List<VoxPopPoll> polls, DateTime now) async {
    await prefs.setString(
      cachedPollsKey,
      jsonEncode(polls.map((p) => p.toJson()).toList()),
    );
    await prefs.setInt(lastFetchMsKey, now.millisecondsSinceEpoch);
  }

  DateTime? readLastFetchAt() {
    final ms = prefs.getInt(lastFetchMsKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  bool shouldFetch(DateTime now, {bool force = false}) {
    if (force) return true;
    final last = readLastFetchAt();
    if (last == null) return true;
    return now.difference(last) >= fetchThrottle;
  }

  Set<String> readDismissedIds() =>
      (prefs.getStringList(dismissedIdsKey) ?? const []).toSet();

  Set<String> readVotedIds() =>
      (prefs.getStringList(votedIdsKey) ?? const []).toSet();

  DateTime? readBannerCooldownAt() {
    final ms = prefs.getInt(bannerCooldownMsKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<Set<String>> recordDismissed(String pollId, DateTime now) async {
    final next = readDismissedIds()..add(pollId);
    await prefs.setStringList(dismissedIdsKey, next.toList());
    await prefs.setInt(bannerCooldownMsKey, now.millisecondsSinceEpoch);
    return next;
  }

  Future<Set<String>> recordVoted(String pollId, DateTime now) async {
    final next = readVotedIds()..add(pollId);
    await prefs.setStringList(votedIdsKey, next.toList());
    await prefs.setInt(bannerCooldownMsKey, now.millisecondsSinceEpoch);
    return next;
  }

  /// 选出首页横幅当前应展示的唯一一份投票（无合适项或处于冷却期返回 null）。
  static VoxPopPoll? selectHomeBannerPoll({
    required List<VoxPopPoll> polls,
    required Set<String> dismissedIds,
    required Set<String> votedIds,
    required DateTime? bannerCooldownAt,
    required DateTime now,
  }) {
    if (bannerCooldownAt != null &&
        now.difference(bannerCooldownAt) < bannerCooldown) {
      return null;
    }
    final ordered = VoxPopPollClient.sortPollsByPriority(polls);
    for (final poll in ordered) {
      if (poll.isExpiredAt(now)) continue;
      if (dismissedIds.contains(poll.id) || votedIds.contains(poll.id)) {
        continue;
      }
      return poll;
    }
    return null;
  }
}
