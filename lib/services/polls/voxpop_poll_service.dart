import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_channel.dart';
import '../system/logger_service.dart';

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
  Uri buildEmbedUri({required bool dark, required String primaryHex}) {
    final raw = (embedUrl != null && embedUrl!.isNotEmpty) ? embedUrl! : url;
    final parsed = Uri.parse(raw);
    final params = Map<String, String>.from(parsed.queryParameters);
    params['theme'] = dark ? 'dark' : 'light';
    params['chrome'] = 'app';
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

/// 离线期间某历史自然日的补报条目（不含任何设备或用户标识）。
class VoxPopBackfillDay {
  const VoxPopBackfillDay({
    required this.day,
    required this.opens,
    required this.newDay,
  });

  final String day;
  final int opens;
  final bool newDay;

  String toWireToken() => '$day:${opens.clamp(0, 100)}:${newDay ? 1 : 0}';
}

/// 方案 B（零 ID）随投票发现接口顺路携带的匿名周期与打开次数快照。
class VoxPopActivityPayload {
  const VoxPopActivityPayload({
    required this.todayDay,
    required this.weekKey,
    required this.monthKey,
    required this.newDay,
    required this.newWeek,
    required this.newMonth,
    required this.opens,
    this.backfill = const [],
  });

  final String todayDay;
  final String weekKey;
  final String monthKey;
  final bool newDay;
  final bool newWeek;
  final bool newMonth;
  final int opens;
  final List<VoxPopBackfillDay> backfill;

  Map<String, String> toQueryParameters() => {
        'nd': newDay ? '1' : '0',
        'nw': newWeek ? '1' : '0',
        'nm': newMonth ? '1' : '0',
        'opens': opens.clamp(0, 100).toString(),
        if (backfill.isNotEmpty)
          'backfill': backfill.take(6).map((b) => b.toWireToken()).join(','),
      };
}

/// VoxPop App 发现接口客户端。
///
/// 仅调用只读的 `GET /api/app/polls`，不发送任何设备 ID 或独立统计接口。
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

  Future<List<VoxPopPoll>> fetchActivePolls({
    required String channel,
    required String lang,
    VoxPopActivityPayload? activity,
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
    if (data is! Map || data['polls'] is! List) return const [];
    final now = DateTime.now();
    final polls = <VoxPopPoll>[];
    for (final item in data['polls'] as List) {
      final poll = VoxPopPoll.fromJson(item);
      if (poll != null && !poll.isExpiredAt(now)) {
        polls.add(poll);
      }
    }
    return sortPollsByPriority(polls);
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
  static const String reportedDayKey = 'voxpop_activity_reported_day_v1';
  static const String reportedWeekKey = 'voxpop_activity_reported_week_v1';
  static const String reportedMonthKey = 'voxpop_activity_reported_month_v1';
  static const String pendingDaysKey = 'voxpop_activity_pending_days_v1';
  static const String lastOpenMsKey = 'voxpop_activity_last_open_ms_v1';

  /// 回前台拉取最小间隔（避免频繁切前后台刷请求）。
  static const Duration fetchThrottle = Duration(minutes: 30);

  /// 后台切回前台计入新一次「打开」的防抖间隔（冷启动始终计入）。
  static const Duration openDebounce = Duration(minutes: 5);

  /// 离线补报窗口（最多保留最近 7 天）。
  static const int maxBackfillDays = 7;

  /// 关闭或投完一份问卷后，首页横幅冷却 24 小时再轮换下一份，避免连续轰炸。
  static const Duration bannerCooldown = Duration(hours: 24);

  /// UTC 自然日键（YYYY-MM-DD），与服务端统计日界一致。
  static String utcDayKey(DateTime dt) {
    final u = dt.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// UTC ISO-8601 自然周键（YYYY-Www），与服务端 `isoWeekKey` 算法完全一致。
  static String utcWeekKey(DateTime dt) {
    final u = dt.toUtc();
    final dayStart = DateTime.utc(u.year, u.month, u.day);
    final thursday = dayStart.add(Duration(days: 4 - dayStart.weekday));
    final yearStart = DateTime.utc(thursday.year, 1, 1);
    final week = ((thursday.difference(yearStart).inDays) ~/ 7) + 1;
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  /// UTC 自然月键（YYYY-MM）。
  static String utcMonthKey(DateTime dt) {
    final u = dt.toUtc();
    return '${u.year.toString().padLeft(4, '0')}-${u.month.toString().padLeft(2, '0')}';
  }

  Map<String, _PendingActivityDay> _readPendingDays() {
    final raw = prefs.getString(pendingDaysKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      final out = <String, _PendingActivityDay>{};
      for (final entry in decoded.entries) {
        final key = entry.key.toString();
        if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) continue;
        final val = entry.value;
        if (val is Map) {
          final opens = val['o'] is num ? (val['o'] as num).toInt() : 0;
          final newDay = val['d'] == true;
          out[key] = _PendingActivityDay(
            opens: opens.clamp(0, 100),
            newDay: newDay,
          );
        }
      }
      return out;
    } catch (_) {
      return {};
    }
  }

  Future<void> _writePendingDays(Map<String, _PendingActivityDay> map) async {
    if (map.isEmpty) {
      await prefs.remove(pendingDaysKey);
      return;
    }
    final encoded = <String, Map<String, Object>>{};
    for (final e in map.entries) {
      encoded[e.key] = {'o': e.value.opens.clamp(0, 100), 'd': e.value.newDay};
    }
    await prefs.setString(pendingDaysKey, jsonEncode(encoded));
  }

  void _prunePendingDays(
      Map<String, _PendingActivityDay> map, DateTime nowUtc) {
    final todayStart = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    map.removeWhere((day, value) {
      final parsed = DateTime.tryParse('${day}T00:00:00Z');
      if (parsed == null) return true;
      final diff = todayStart.difference(parsed).inDays;
      return diff < 0 || diff > maxBackfillDays;
    });
  }

  /// 本地记录一次 App 打开（离线同样生效，无任何设备 ID）。
  ///
  /// - 冷启动（`isColdStart: true`）始终计 +1；
  /// - 后台切回前台仅在距上次计数满 5 分钟或跨 UTC 日界时计 +1，避免切微信/支付宝看账重复计数。
  Future<void> recordAppOpen(DateTime now, {required bool isColdStart}) async {
    final nowUtc = now.toUtc();
    final today = utcDayKey(nowUtc);
    final lastOpenMs = prefs.getInt(lastOpenMsKey);
    final lastOpenAt = lastOpenMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(lastOpenMs, isUtc: true);
    final shouldCountOpen = isColdStart ||
        lastOpenAt == null ||
        utcDayKey(lastOpenAt) != today ||
        nowUtc.difference(lastOpenAt) >= openDebounce;

    final pending = _readPendingDays();
    _prunePendingDays(pending, nowUtc);
    final existing = pending[today] ?? const _PendingActivityDay(opens: 0, newDay: false);
    final needsNewDay = existing.newDay || prefs.getString(reportedDayKey) != today;
    final nextOpens = shouldCountOpen
        ? (existing.opens + 1).clamp(0, 100)
        : existing.opens;
    pending[today] = _PendingActivityDay(opens: nextOpens, newDay: needsNewDay);
    await _writePendingDays(pending);
    if (shouldCountOpen) {
      await prefs.setInt(lastOpenMsKey, nowUtc.millisecondsSinceEpoch);
    }
  }

  /// 组装随 `GET /api/app/polls` 顺路发送的方案 B 匿名计数快照（不修改已上报标记）。
  VoxPopActivityPayload buildActivityPayload(DateTime now) {
    final nowUtc = now.toUtc();
    final today = utcDayKey(nowUtc);
    final week = utcWeekKey(nowUtc);
    final month = utcMonthKey(nowUtc);
    final pending = _readPendingDays();
    _prunePendingDays(pending, nowUtc);

    final todayEntry = pending[today];
    final reportedDay = prefs.getString(reportedDayKey);
    final reportedWeek = prefs.getString(reportedWeekKey);
    final reportedMonth = prefs.getString(reportedMonthKey);

    final backfill = <VoxPopBackfillDay>[];
    final pastDays = pending.keys.where((k) => k != today).toList()..sort();
    for (final day in pastDays) {
      final entry = pending[day]!;
      if (entry.opens <= 0 && !entry.newDay) continue;
      backfill.add(VoxPopBackfillDay(
        day: day,
        opens: entry.opens,
        newDay: entry.newDay,
      ));
    }

    return VoxPopActivityPayload(
      todayDay: today,
      weekKey: week,
      monthKey: month,
      newDay: reportedDay != today,
      newWeek: reportedWeek != week,
      newMonth: reportedMonth != month,
      opens: (todayEntry?.opens ?? 0).clamp(0, 100),
      backfill: backfill.length > 6 ? backfill.sublist(backfill.length - 6) : backfill,
    );
  }

  /// 仅在 `GET /api/app/polls` 返回 HTTP 200 后调用：确认已上报周期并扣减对应待发计数。
  Future<void> commitActivityPayload(VoxPopActivityPayload sent) async {
    await prefs.setString(reportedDayKey, sent.todayDay);
    await prefs.setString(reportedWeekKey, sent.weekKey);
    await prefs.setString(reportedMonthKey, sent.monthKey);

    final pending = _readPendingDays();
    final currentToday = pending[sent.todayDay];
    if (currentToday != null) {
      final remaining = (currentToday.opens - sent.opens).clamp(0, 100);
      if (remaining > 0) {
        pending[sent.todayDay] =
            _PendingActivityDay(opens: remaining, newDay: false);
      } else {
        pending.remove(sent.todayDay);
      }
    }
    for (final item in sent.backfill) {
      final existing = pending[item.day];
      if (existing == null) continue;
      final remaining = (existing.opens - item.opens).clamp(0, 100);
      if (remaining > 0) {
        pending[item.day] =
            _PendingActivityDay(opens: remaining, newDay: false);
      } else {
        pending.remove(item.day);
      }
    }
    await _writePendingDays(pending);
  }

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

class _PendingActivityDay {
  const _PendingActivityDay({required this.opens, required this.newDay});

  final int opens;
  final bool newDay;
}
