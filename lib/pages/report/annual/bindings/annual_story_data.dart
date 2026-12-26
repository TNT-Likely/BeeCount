import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Variable;

import '../../../../data/db.dart';
import '../../../../utils/month_range.dart';

// Schema 1 mirrors BeeCount-Year/report.py. Treat dates as local calendar
// labels, so a DST change never adds or drops a day in the orbit.
DateTime _day(DateTime time) => DateTime.utc(time.year, time.month, time.day);
String _iso(DateTime time) => time.toIso8601String().split('T').first;

int _digits(String currency) {
  if (const {
    'BIF',
    'CLP',
    'DJF',
    'GNF',
    'ISK',
    'JPY',
    'KMF',
    'KRW',
    'PYG',
    'RWF',
    'UGX',
    'VND',
    'VUV',
    'XAF',
    'XOF',
    'XPF'
  }.contains(currency)) {
    return 0;
  }
  if (const {'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'}
      .contains(currency)) {
    return 3;
  }
  if (currency == 'CLF' || currency == 'UYW') return 4;
  return 2;
}

const _safeTotal = 1 << 52;
int _minor(double value, int digits) {
  if (!value.isFinite || value < 0 || value > 1e15) {
    throw const FormatException('Invalid transaction amount');
  }
  final result =
      Decimal.parse(value.toString()).shift(digits).round().toBigInt();
  if (result > BigInt.from(_safeTotal)) {
    throw const FormatException('Amount too large');
  }
  return result.toInt();
}

List<Map<String, Object>> _categories(Map<String, List<int>> groups) {
  final items = groups.entries.toList()
    ..sort((a, b) {
      final order = b.value[0].compareTo(a.value[0]);
      return order != 0 ? order : a.key.compareTo(b.key);
    });
  if (items.length > 5) {
    final rest = [0, 0];
    for (final item in items.skip(4)) {
      rest[0] += item.value[0];
      rest[1] += item.value[1];
    }
    items.replaceRange(4, items.length, [MapEntry('其余分类', rest)]);
  }
  return [
    for (final item in items)
      {
        'name': String.fromCharCodes(item.key.runes.take(16)),
        'minor': item.value[0].toString(),
        'count': item.value[1],
      }
  ];
}

// The ledger/time index supports bounded, keyset-paged reads. Category joins
// use primary keys, including the owner's mirror in a shared ledger. Never
// select transaction notes, account names, tags, attachments or remote tokens.
const _page = '''
 SELECT t.id, t.happened_at, t.type, t.amount, t.native_amount, t.currency_code,
   CASE WHEN t.category_sync_id_override IS NOT NULL
     THEN COALESCE(sp.name, sc.parent_name, sc.name)
     ELSE COALESCE(p.name, c.name) END AS label
 FROM transactions t
 LEFT JOIN categories c ON c.id = t.category_id
 LEFT JOIN categories p ON p.id = c.parent_id
 LEFT JOIN shared_ledger_categories sc ON sc.ledger_sync_id = ? AND sc.sync_id = t.category_sync_id_override
 LEFT JOIN shared_ledger_categories sp ON sp.ledger_sync_id = sc.ledger_sync_id AND sp.sync_id = sc.parent_sync_id
 WHERE t.ledger_id = ? AND t.type IN ('expense', 'income') AND t.exclude_from_stats = 0
   AND t.happened_at >= ? AND t.happened_at < ?
   AND (t.happened_at, t.id) > (?, ?)
 ORDER BY t.happened_at, t.id LIMIT 512
''';

/// A consistent snapshot of one local ledger. No networking or persistent cache.
Future<Map<String, Object?>?> loadAnnualStory(
        BeeDatabase db, int ledgerId, int year,
        {DateTime? now}) =>
    db.transaction(() async {
      final ledger = await (db.select(db.ledgers)
            ..where((l) => l.id.equals(ledgerId)))
          .getSingleOrNull();
      if (ledger == null) return null;
      final currency = ledger.currency.toUpperCase();
      if (!RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
        throw const FormatException('Invalid currency');
      }
      final digits = _digits(currency);
      final first = ledger.monthStartDay.clamp(1, 28);
      final range = yearRangeFor(year, first);
      final clock = (now ?? DateTime.now()).toLocal();
      final cutoff = clock.isBefore(range.end) ? clock : range.end;
      if (!cutoff.isAfter(range.start)) return null;
      final previousStart = DateTime(year - 1, 1, first);
      final previousEnd = DateTime(
          cutoff.year - 1,
          cutoff.month,
          math.min(
              cutoff.day, DateTime(cutoff.year - 1, cutoff.month + 1, 0).day),
          cutoff.hour,
          cutoff.minute,
          cutoff.second,
          cutoff.millisecond,
          cutoff.microsecond);
      final days =
          List.filled(_day(range.end).difference(_day(range.start)).inDays, 0);
      final monthlyDays = List.filled(12, 0);
      final hours = List.filled(24, 0);
      final months = List.generate(12, (_) => [0, 0]);
      final prior = [0, 0], totals = [0, 0], counts = [0, 0];
      final groups = <String, List<int>>{};
      var hasPrior = false, missingPrior = false, missing = 0, active = 0;
      var cursor = previousStart, lastId = 0;
      // Drift stores second-resolution timestamps. Round the SQL upper bound up
      // and apply the precise exclusive cutoff on the returned dates.
      final upper = cutoff.add(const Duration(seconds: 1));
      while (true) {
        final rows = await db.customSelect(_page, variables: [
          Variable.withString(ledger.syncId ?? ''),
          Variable.withInt(ledgerId),
          Variable.withDateTime(previousStart),
          Variable.withDateTime(upper),
          Variable.withDateTime(cursor),
          Variable.withInt(lastId),
        ]).get();
        for (final row in rows) {
          cursor = row.read<DateTime>('happened_at').toLocal();
          lastId = row.read<int>('id');
          final earlier = cursor.isBefore(range.start);
          if (!cursor.isBefore(earlier ? previousEnd : cutoff)) continue;
          final k = row.read<String>('type') == 'expense' ? 1 : 0;
          final native = row.readNullable<double>('native_amount');
          final code = row.readNullable<String>('currency_code')?.toUpperCase();
          final missingRate = native == null &&
              code != null &&
              code.isNotEmpty &&
              code != currency;
          final minor = missingRate
              ? 0
              : _minor(native ?? row.read<double>('amount'), digits);
          final sums = earlier ? prior : totals;
          sums[k] += minor;
          if (sums[k] > _safeTotal) {
            throw const FormatException('Total too large');
          }
          if (earlier) {
            hasPrior = true;
            missingPrior |= missingRate;
            continue;
          }
          if (missingRate) missing++;
          final day = _day(cursor).difference(_day(range.start)).inDays;
          final m = labelForDate(cursor, first).month - 1;
          if (days[day]++ == 0) {
            monthlyDays[m]++;
            active++;
          }
          counts[k]++;
          months[m][k] += minor;
          if (k == 1) {
            hours[cursor.hour]++;
            final label = (row.readNullable<String>('label') ?? '')
                .replaceAll(
                    RegExp(r'[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]'),
                    '')
                .trim();
            final group =
                groups.putIfAbsent(label.isEmpty ? '未分类' : label, () => [0, 0]);
            group[0] += minor;
            group[1]++;
          }
        }
        if (rows.length < 512) break;
      }
      if (active == 0) return null;
      List<String> amounts(List<int> pair) =>
          [for (final v in pair) v.toString()];
      return <String, Object?>{
        'schema': 1,
        'source': 'app',
        'year': year,
        'currency': currency,
        'digits': digits,
        'zone': clock.timeZoneName,
        'firstDay': first,
        'start': _iso(range.start),
        'through': _iso(cutoff.subtract(const Duration(microseconds: 1))),
        'fullYear': cutoff == range.end,
        'missing': missing,
        'days': days,
        'hours': hours,
        'entries': counts[0] + counts[1],
        'active': active,
        'incomeCount': counts[0],
        'expenseCount': counts[1],
        'monthlyDays': monthlyDays,
        'monthCount': months
            .asMap()
            .keys
            .where((i) => DateTime(year, i + 1, first).isBefore(cutoff))
            .length,
        'months': missing > 0 ? null : months.map(amounts).toList(),
        'totals': missing > 0 ? null : amounts(totals),
        'categories': missing > 0 ? [] : _categories(groups),
        'previous':
            hasPrior && !missingPrior && missing == 0 ? amounts(prior) : null,
      };
    });
