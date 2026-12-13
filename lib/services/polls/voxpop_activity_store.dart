import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// 一次匿名上报。随机批次编号只用于确认与重试，不跨批次复用。
class VoxPopActivityBatch {
  VoxPopActivityBatch._(this.id, this._days);

  final String id;
  final List<_ActivityDay> _days;

  Map<String, String> toQueryParameters() => {
        'activity_id': id,
        'activity_days': _days.map((day) => day.toWireToken()).join(','),
      };
}

/// 待发计数、发送中的批次和打开时间一起保存，确认时只删除对应批次。
class VoxPopActivityStore {
  VoxPopActivityStore(
    this._prefs, {
    required String baseUrl,
    required String app,
    required String channel,
  }) : _key = 'voxpop_activity_v2:$baseUrl/$app/$channel';

  final SharedPreferences _prefs;
  final String _key;

  static const _openDebounce = Duration(minutes: 5);
  static const _backfillWindow = Duration(days: 7);

  static String _dayKey(DateTime utc) => utc.toIso8601String().substring(0, 10);

  static DateTime _weekStart(DateTime utc) =>
      DateTime.utc(utc.year, utc.month, utc.day - utc.weekday + 1);

  Future<void> recordOpen(DateTime now, {required bool isColdStart}) async {
    final utc = now.toUtc();
    final day = _dayKey(utc);
    final state = _read();
    final last = state.lastOpen;
    final sameDay = last != null && _dayKey(last) == day;
    if (!isColdStart && sameDay && utc.difference(last) < _openDebounce) {
      return;
    }

    _prunePending(state, utc);
    state.pending[day] = ((state.pending[day] ?? 0) + 1).clamp(1, 100);
    state.lastOpen = utc;
    await _save(state);
  }

  Future<VoxPopActivityBatch?> prepare(DateTime now) async {
    final utc = now.toUtc();
    final state = _read();
    final inFlight = state.inFlight;
    if (inFlight != null && _inWindow(inFlight._days.last.day, utc)) {
      // SharedPreferences may cache a failed write. Persist the same batch before sending.
      await _save(state);
      return inFlight;
    }

    final pendingCount = state.pending.length;
    _prunePending(state, utc);
    if (state.pending.isEmpty) {
      if (inFlight != null || pendingCount > 0) {
        state.inFlight = null;
        await _save(state);
      }
      return null;
    }

    final dates = state.pending.keys.toList()..sort();
    var previous = state.lastBatchDay;
    final days = <_ActivityDay>[];
    for (final day in dates) {
      final date = DateTime.parse('${day}T00:00:00Z');
      days.add(_ActivityDay(
        day: day,
        opens: state.pending[day]!,
        newDay: date != previous,
        newWeek: previous == null || _weekStart(date) != _weekStart(previous),
        newMonth: previous == null ||
            date.year != previous.year ||
            date.month != previous.month,
      ));
      previous = date;
    }
    final batch = VoxPopActivityBatch._(const Uuid().v4(), days);
    state.inFlight = batch;
    // An expired batch may already have been counted before its acknowledgment was lost.
    state.lastBatchDay = previous;
    state.pending.clear();
    await _save(state);
    return batch;
  }

  Future<void> acknowledge(String id) async {
    final state = _read();
    if (state.inFlight?.id != id) return;
    state.inFlight = null;
    await _save(state);
  }

  bool _inWindow(String day, DateTime utc) =>
      day.compareTo(_dayKey(utc.subtract(_backfillWindow))) >= 0 &&
      day.compareTo(_dayKey(utc)) <= 0;

  void _prunePending(_ActivityState state, DateTime utc) {
    state.pending.removeWhere((day, _) => !_inWindow(day, utc));
  }

  _ActivityState _read() {
    final raw = _prefs.getString(_key);
    if (raw == null) return _ActivityState();
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final lastOpen = data['lastOpen'] as int?;
      final lastBatchDay = data['lastBatchDay'] as String?;
      final batch = data['inFlight'] as Map<String, dynamic>?;
      final days = _ActivityDay.readList(batch?['days']);
      return _ActivityState()
        ..lastOpen = lastOpen == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(lastOpen, isUtc: true)
        ..lastBatchDay =
            lastBatchDay == null ? null : DateTime.parse(lastBatchDay)
        ..pending.addAll(
            (data['pending'] as Map<String, dynamic>).cast<String, int>())
        ..inFlight = batch != null && days.isNotEmpty
            ? VoxPopActivityBatch._(batch['id'] as String, days)
            : null;
    } on FormatException {
      return _ActivityState();
    } on TypeError {
      return _ActivityState();
    }
  }

  Future<void> _save(_ActivityState state) async {
    final inFlight = state.inFlight;
    final saved = await _prefs.setString(
      _key,
      jsonEncode({
        'lastOpen': state.lastOpen?.millisecondsSinceEpoch,
        'lastBatchDay': state.lastBatchDay?.toIso8601String(),
        'pending': state.pending,
        if (inFlight != null)
          'inFlight': {
            'id': inFlight.id,
            'days': inFlight._days.map((day) => day.toJson()).toList(),
          },
      }),
    );
    if (!saved) throw StateError('Could not save VoxPop activity');
  }
}

class _ActivityState {
  DateTime? lastOpen;
  DateTime? lastBatchDay;
  final pending = <String, int>{};
  VoxPopActivityBatch? inFlight;
}

class _ActivityDay {
  const _ActivityDay({
    required this.day,
    required this.opens,
    required this.newDay,
    required this.newWeek,
    required this.newMonth,
  });

  final String day;
  final int opens;
  final bool newDay;
  final bool newWeek;
  final bool newMonth;

  String toWireToken() => '$day:$opens:${newDay ? 1 : 0}'
      '${newWeek ? 1 : 0}${newMonth ? 1 : 0}';

  Map<String, Object> toJson() => {
        'day': day,
        'opens': opens,
        'newDay': newDay,
        'newWeek': newWeek,
        'newMonth': newMonth,
      };

  static List<_ActivityDay> readList(Object? value) => value is! List
      ? []
      : [
          for (final item in value.cast<Map<String, dynamic>>())
            _ActivityDay(
              day: item['day'] as String,
              opens: item['opens'] as int,
              newDay: item['newDay'] as bool,
              newWeek: item['newWeek'] as bool,
              newMonth: item['newMonth'] as bool,
            ),
        ];
}
