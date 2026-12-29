import 'dart:async';
import 'dart:convert';
import 'dart:math' show max;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:flutter/foundation.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/db.dart';
import '../../../providers.dart';
import '../../../utils/month_range.dart';

final annualClockProvider =
    Provider<DateTime Function()>((ref) => DateTime.now);

int? invitationYear(DateTime now, int startDay) {
  final start = yearRangeFor(now.year, startDay).start;
  final end = DateTime(start.year, 1, start.day + 31);
  return !now.isBefore(start) && now.isBefore(end) ? now.year - 1 : null;
}

/// Whether the 3D annual story special event is featured prominently on page 1
/// (late December through the 31-day post-close invitation window). Outside
/// this window it tucks cleanly onto the final page and the preferences sheet.
bool isAnnualSpecialSeason(DateTime now, int startDay) =>
    invitationYear(now, startDay) != null || (now.month == 12 && now.day >= 15);

typedef AnnualPreview = ({int entries, int active});

/// The cover needs two counts only. SQLite uses the ledger/date index and the
/// same local, half-open range as the full report.
Future<AnnualPreview> annualPreview(
    BeeDatabase db, int ledgerId, int year, int startDay) async {
  final range = yearRangeFor(year, startDay);
  final row = await db.customSelect('''
    SELECT COUNT(*) AS entries,
           COUNT(DISTINCT date(happened_at, 'unixepoch', 'localtime')) AS active
    FROM transactions WHERE ledger_id = ? AND type IN ('expense','income')
      AND exclude_from_stats = 0 AND happened_at >= ? AND happened_at < ?
  ''', variables: [
    Variable.withInt(ledgerId),
    Variable.withDateTime(range.start),
    Variable.withDateTime(range.end),
  ]).getSingle();
  return (entries: row.read<int>('entries'), active: row.read<int>('active'));
}

class AnnualState {
  const AnnualState(
      {this.muted = false,
      this.shownYear = 0,
      this.shownAt = 0,
      this.hiddenYear = 0,
      this.viewedYear = 0});
  final bool muted;
  final int shownYear, shownAt, hiddenYear, viewedYear;

  factory AnnualState.fromJson(Map<String, dynamic> json) => AnnualState(
        muted: json['muted'] as bool,
        shownYear: json['shownYear'] as int,
        shownAt: json['shownAt'] as int,
        hiddenYear: json['hiddenYear'] as int,
        viewedYear: json['viewedYear'] as int,
      );

  Map<String, Object> toJson() => {
        'muted': muted,
        'shownYear': shownYear,
        'shownAt': shownAt,
        'hiddenYear': hiddenYear,
        'viewedYear': viewedYear
      };

  bool available(int year) => !muted && viewedYear < year && hiddenYear < year;
  bool canClaim(int year) => available(year) && shownYear < year;

  DateTime get barExpiry {
    final shown = DateTime.fromMillisecondsSinceEpoch(shownAt);
    return DateTime(shown.year, shown.month, shown.day + 7, shown.hour,
        shown.minute, shown.second, shown.millisecond);
  }

  bool showBar(int year, DateTime now) =>
      available(year) && shownYear == year && now.isBefore(barExpiry);

  AnnualState apply(String action, int year, DateTime now) => AnnualState(
        muted: switch (action) {
          'mute' => true,
          'enable' || 'undo' => false,
          _ => muted,
        },
        shownYear: action == 'claim' ? year : shownYear,
        shownAt: action == 'claim' ? now.millisecondsSinceEpoch : shownAt,
        hiddenYear: switch (action) {
          'hide' => max(hiddenYear, year),
          'enable' => max(hiddenYear, shownYear),
          _ => hiddenYear,
        },
        viewedYear: action == 'view' ? max(viewedYear, year) : viewedYear,
      );
}

typedef AnnualRequest = Future<Map<String, dynamic>> Function(
    String action, int year);

/// A preference change is visible and persisted locally before any network
/// work. Only explicit choices are replayable. Never enqueue a failed claim.
class AnnualReminder extends ValueNotifier<AnnualState> {
  AnnualReminder(this.prefs, this.scope, {this.request})
      : super(const AnnualState()) {
    final raw = prefs.getString(_key);
    if (raw != null) {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      value = AnnualState.fromJson(saved);
      _pending.addAll(Map<String, int>.from(saved['pending'] as Map));
    }
  }

  static const legacyKey = 'annual_report_reminder_dismissed';
  final SharedPreferences prefs;
  final String scope;
  final AnnualRequest? request;
  String get _key => 'annual.reminder.v1.$scope';
  final _pending = <String, int>{};
  Future<void> _tail = Future.value();
  bool _closed = false;
  bool get hasPending => _pending.isNotEmpty;
  bool dismissed(int year) =>
      prefs.getInt(legacyKey) == year &&
      (prefs.getString('$legacyKey.scope') ?? scope) == scope;

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }

  Future<bool> _save() => prefs.setString(
      _key,
      jsonEncode({
        ...value.toJson(),
        'pending': _pending,
      }));

  Future<void> change(String action, int year) async {
    if (_closed || action == 'view' && value.viewedYear >= year) return;
    if (request != null) {
      if (action == 'enable' || action == 'mute' || action == 'undo') {
        _pending.removeWhere(
            (key, _) => const {'enable', 'mute', 'undo'}.contains(key));
      }
      _pending[action] = max(year, _pending[action] ?? 0);
    }
    value = value.apply(action, year, DateTime.now());
    try {
      await _save();
    } catch (_) {
      // Keep the in-memory choice, including its retry, if disk is unavailable.
    }
    if (request != null) await refresh(year);
  }

  Future<bool> refresh(int year) => _sync('status', year);

  Future<bool> claim(int year, DateTime now) async {
    if (_closed || dismissed(year) || !value.canClaim(year)) return false;
    if (request != null) return _sync('claim', year);
    value = value.apply('claim', year, now);
    return _save();
  }

  Future<bool> _sync(String action, int year) {
    final send = request;
    if (send == null) return Future.value(true);
    final task = _tail.then((_) async {
      if (_closed) return false;
      try {
        Map<String, dynamic>? response;
        while (_pending.isNotEmpty) {
          final item = _pending.entries.first;
          response = await send(item.key, item.value);
          if (_closed) return false;
          if (_pending[item.key] == item.value) _pending.remove(item.key);
          await _save();
        }
        if (response == null || action == 'claim') {
          if (_closed) return false;
          response = await send(action, year);
        }
        if (_closed || hasPending) return false;
        value = AnnualState.fromJson(response);
        await _save();
        return action != 'claim' || response['granted'] == true;
      } catch (_) {
        // Older servers, expired sessions and offline devices keep manual access.
        return false;
      }
    });
    _tail = task.then((_) {});
    return task;
  }
}

final annualReminderProvider = FutureProvider<AnnualReminder?>((ref) async {
  final config = ref.watch(activeCloudConfigProvider);
  if (config.isLoading || !config.hasValue) return null;
  String scope = 'local';
  AnnualRequest? send;
  if (config.requireValue.type == CloudBackendType.beecountCloud) {
    final runtime = ref.watch(activeCloudRuntimeProvider);
    final cloud = runtime.valueOrNull?.provider;
    if (runtime.isLoading || cloud is! BeeCountCloudProvider) return null;
    final auth = cloud.auth;
    if (auth is! BeeCountCloudAuthService) return null;
    final id = auth.currentUserId;
    final subscription = auth.authStateChanges.listen((user) {
      if (user?.id != id) ref.invalidateSelf();
    });
    ref.onDispose(subscription.cancel);
    if (id == null) return null;
    scope = sha256
        .convert(utf8.encode('${cloud.baseUrl}|${auth.apiPrefix}|$id'))
        .toString();
    send = (action, year) {
      if (auth.currentUserId != id) throw StateError('Account changed');
      return cloud.annualReminder(action, year);
    };
  }
  var disposed = false;
  AnnualReminder? store;
  ref.onDispose(() {
    disposed = true;
    store?.dispose();
  });
  final prefs = await SharedPreferences.getInstance();
  if (disposed) return null;
  final reminder = store = AnnualReminder(prefs, scope, request: send);
  // Assign the old device-wide dismissal to just the account that upgraded.
  final legacy = prefs.getInt(AnnualReminder.legacyKey);
  if (legacy != null &&
      reminder.dismissed(legacy) &&
      reminder.value.hiddenYear < legacy) {
    await prefs.setString('${AnnualReminder.legacyKey}.scope', scope);
    if (!disposed) unawaited(reminder.change('hide', legacy));
  } else if (reminder.hasPending) {
    unawaited(reminder.refresh(DateTime.now().year - 1));
  }
  return reminder;
});
