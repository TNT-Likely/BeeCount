import 'package:beecount/data/db.dart';
import 'package:beecount/data/recording_category_usage.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/utils/shared_ledger_picker_filter.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('当前账本和类型内累计笔数与账单日期，父分类汇总并保留并列顺序', () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement('''
      INSERT INTO categories (id, name, kind, sort_order, parent_id, level)
      VALUES (10, '交通', 'expense', 0, NULL, 1),
        (11, '旅行', 'expense', 1, NULL, 1),
        (12, '餐饮', 'expense', 2, NULL, 1),
        (13, '其他', 'expense', 3, NULL, 1),
        (14, '早餐', 'expense', 0, 12, 2),
        (15, '饮品', 'expense', 1, 12, 2),
        (16, '住宿', 'expense', 0, 11, 2)
    ''');
    await db.customStatement('''
      INSERT INTO transactions
        (ledger_id, type, amount, category_id, happened_at, exclude_from_stats)
      VALUES (7, 'expense', 1, 10, 1, 0),
        (7, 'expense', 1, 10, 2, 0),
        (7, 'expense', 1, 16, 90, 0),
        (7, 'expense', 1, 16, 89, 0),
        (7, 'expense', 1, 12, 5, 1),
        (7, 'expense', 1, 14, 9, 0),
        (7, 'expense', 1, 14, 11, 0),
        (7, 'expense', 1, 15, 30, 0),
        (8, 'expense', 1, 13, 99, 0),
        (7, 'income', 1, 13, 100, 0),
        (7, 'expense', 1, NULL, 101, 0)
    ''');
    final categories = await LocalRepository(db).getAllCategories();
    final usage =
        await db.loadRecordingCategoryUsage(ledgerId: 7, kind: 'expense');
    expect(usage.map((row) => row.categoryId),
        unorderedEquals([10, 12, 14, 15, 16]));
    expect(usage.singleWhere((row) => row.categoryId == 12).count, 1);

    List<int> ids(RecordingCategorySort sort, {int? parentId}) =>
        orderRecordingCategories(categories, usage, sort)
            .where((category) => category.parentId == parentId)
            .map((category) => category.id)
            .toList();
    expect(ids(RecordingCategorySort.custom), [10, 11, 12, 13]);
    expect(ids(RecordingCategorySort.count), [12, 10, 11, 13]);
    expect(ids(RecordingCategorySort.recent), [11, 12, 10, 13]);
    expect(ids(RecordingCategorySort.count, parentId: 12), [14, 15]);
    expect(ids(RecordingCategorySort.recent, parentId: 12), [15, 14]);
    expect(
      orderRecordingCategories(
          categories, const [], RecordingCategorySort.recent),
      same(categories),
    );
  });

  test('共享成员和所有者表示合并计数，显式共享引用优先', () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.customStatement('''
      INSERT INTO categories (id, name, kind, sync_id)
      VALUES (10, '旅行', 'expense', 'travel'),
        (11, '住宿', 'expense', 'hotel'),
        (12, '交通', 'expense', 'transport')
    ''');
    await db.customStatement('''
      INSERT INTO shared_ledger_categories
        (ledger_sync_id, sync_id, name, kind, level, parent_sync_id,
          sort_order, updated_at)
      VALUES ('qa-shared', 'unseen', '其他', 'expense', 1, NULL, 0, 0),
        ('qa-shared', 'transport', '交通', 'expense', 1, NULL, 1, 0),
        ('qa-shared', 'travel', '旅行', 'expense', 1, NULL, 2, 0),
        ('qa-shared', 'hotel', '住宿', 'expense', 2, 'travel', 0, 0)
    ''');
    await db.customStatement('''
      INSERT INTO transactions
        (ledger_id, type, amount, category_id, category_sync_id_override, happened_at)
      VALUES (7, 'expense', 1, NULL, 'travel', 10),
        (7, 'expense', 1, 11, NULL, 20),
        (7, 'expense', 1, 12, 'hotel', 30),
        (7, 'expense', 1, 12, '', 40),
        (8, 'expense', 1, NULL, 'unseen', 90)
    ''');
    final categories = await db.filterCategoriesForLedger(
      const [],
      const LedgerPickerContext(
        ledgerSyncId: 'qa-shared',
        isShared: true,
        myRole: 'editor',
      ),
      kind: 'expense',
      topLevelOnly: false,
    );
    final usage =
        await db.loadRecordingCategoryUsage(ledgerId: 7, kind: 'expense');
    List<String?> parents(RecordingCategorySort sort) =>
        orderRecordingCategories(categories, usage, sort)
            .where((category) => category.level == 1)
            .map((category) => category.syncId)
            .toList();
    expect(parents(RecordingCategorySort.count),
        ['travel', 'transport', 'unseen']);
    expect(parents(RecordingCategorySort.recent),
        ['transport', 'travel', 'unseen']);
    expect(usage.singleWhere((row) => row.latest == 30).categoryId, isNull);
  });
}
