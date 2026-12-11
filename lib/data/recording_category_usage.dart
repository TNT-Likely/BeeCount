import 'dart:math' as math;

import 'package:drift/drift.dart' show Variable;

import 'db.dart';

enum RecordingCategorySort {
  custom,
  count,
  recent;

  static RecordingCategorySort? fromName(Object? value) => switch (value) {
        'custom' => custom,
        'count' => count,
        'recent' => recent,
        _ => null,
      };
}

typedef RecordingCategoryUsage = ({
  int? categoryId,
  String? categorySyncId,
  int count,
  int latest,
});

const recordingCategoryUsageSql = '''
WITH usage AS (
  SELECT
    CASE WHEN NULLIF(category_sync_id_override, '') IS NULL
      THEN category_id END AS local_id,
    NULLIF(category_sync_id_override, '') AS override_id,
    COUNT(*) AS usage_count,
    MAX(happened_at) AS latest
  FROM transactions
  WHERE ledger_id = ? AND type = ?
    AND (category_id IS NOT NULL OR category_sync_id_override IS NOT NULL)
  GROUP BY local_id, override_id
)
SELECT local_id, COALESCE(override_id, categories.sync_id) AS sync_id,
  usage_count, latest
FROM usage
LEFT JOIN categories ON categories.id = usage.local_id
''';

extension RecordingCategoryUsageQuery on BeeDatabase {
  Future<List<RecordingCategoryUsage>> loadRecordingCategoryUsage({
    required int ledgerId,
    required String kind,
  }) async {
    final rows = await customSelect(
      recordingCategoryUsageSql,
      variables: [Variable.withInt(ledgerId), Variable.withString(kind)],
      readsFrom: {transactions, categories},
    ).get();
    return [
      for (final row in rows)
        (
          categoryId: row.readNullable<int>('local_id'),
          categorySyncId: row.readNullable<String>('sync_id'),
          count: row.read<int>('usage_count'),
          latest: row.read<int>('latest'),
        ),
    ];
  }
}

/// The input is in custom order. Consumers render each list of siblings in
/// the resulting order and use the same list in the grid and full picker.
List<Category> orderRecordingCategories(
  List<Category> categories,
  List<RecordingCategoryUsage> usage,
  RecordingCategorySort sort,
) {
  if (sort == RecordingCategorySort.custom || usage.isEmpty) return categories;
  final byId = {for (final category in categories) category.id: category};
  final bySyncId = {
    for (final category in categories)
      if (category.syncId case final String syncId) syncId: category,
  };
  final customPosition = {
    for (final (index, category) in categories.indexed) category.id: index,
  };
  final byCount = sort == RecordingCategorySort.count;
  final scores = <int, int>{};
  for (final item in usage) {
    // Owners and editors can see the same category through different IDs.
    final category = byId[item.categoryId] ?? bySyncId[item.categorySyncId];
    if (category == null) continue;
    final score = byCount ? item.count : item.latest;
    void addScore(int id) => scores.update(
          id,
          (previous) => byCount ? previous + score : math.max(previous, score),
          ifAbsent: () => score,
        );
    addScore(category.id);
    if (category.parentId case final int parentId) addScore(parentId);
  }

  return [...categories]..sort((a, b) {
      final scoreOrder = switch ((scores[a.id], scores[b.id])) {
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
        (final int left, final int right) => right.compareTo(left),
      };
      return scoreOrder != 0
          ? scoreOrder
          : customPosition[a.id]!.compareTo(customPosition[b.id]!);
    });
}
