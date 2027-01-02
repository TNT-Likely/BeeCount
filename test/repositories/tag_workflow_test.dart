import 'dart:convert';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/tag_library_sync.dart';
import 'package:beecount/cloud/transactions_json.dart';
import 'package:beecount/cloud/sync_diff_service.dart';
import 'package:beecount/services/data_import_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/data/tag_workflow.dart';
import 'package:beecount/pages/tag/manage/bindings/tag_library_data.dart';
import 'package:beecount/pages/transaction/search/bindings/transaction_batch.dart';
import 'package:beecount/pages/transaction/search/bindings/transaction_search.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late LocalRepository repo;
  late int a, b, c, one, two;
  Future<int> bill(int ledger, List<int> ids, int day) => repo.addTransaction(
      ledgerId: ledger,
      type: 'expense',
      amount: 31,
      happenedAt: DateTime(2026, 3, day),
      tagIds: ids);
  Future<Set<int>> tags(int id) async =>
      (await repo.getTagsForTransaction(id)).map((t) => t.id).toSet();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db, changeTracker: ChangeTracker(db));
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency,sync_id) VALUES(1,'A','CNY','a'),(2,'B','CNY','b')");
    a = await repo.createTag(name: '出差', syncId: 'id-a', sortOrder: 3);
    b = await repo.createTag(name: '差旅', syncId: 'id-b');
    c = await repo.createTag(name: '周一,上海', syncId: 'id-c');
    one = await bill(1, [a, b], 1);
    two = await bill(1, [b], 2);
  });
  tearDown(() async {
    await db.close();
  });
  test('批量追加只写变化的账单，携带独立的操作和原始ID', () async {
    final plan = TagBatchPlan(TagBatchAction.append, {
      one: {a, b},
      two: {b}
    }, {
      a
    });
    expect(plan.added, 1);
    expect(plan.removed, 0);
    expect(plan.changes.keys, [two]);
    expect(await TransactionBatchBinding(repo).applyTags(1, plan), 1);
    expect(await tags(one), {a, b});
    expect(await tags(two), {a, b});
    final change = (await db.select(db.localChanges).get()).last;
    expect(jsonDecode(change.payloadJson!)['tagEdit'], {
      'op': 'append',
      'base': ['id-b']
    });
    expect((await repo.getTransactionById(one))!.amount, 31);
  });
  test('空勾选和零变更不写，清空单独操作，移除保留无关项', () async {
    final before = {
      one: {a, b},
      two: {b}
    };
    expect(TagBatchPlan(TagBatchAction.replace, before, {}).changes, isEmpty);
    expect(TagBatchPlan(TagBatchAction.append, before, {b}).changes, isEmpty);
    expect(TagBatchPlan(TagBatchAction.remove, before, {b}).changes, {
      one: {a},
      two: <int>{}
    });
    expect(TagBatchPlan(TagBatchAction.clear, before, {}).removed, 3);
    expect(TagBatchPlan(TagBatchAction.replace, before, {c}).added, 2);
  });
  test('确认前另一端改动，整批回滚', () async {
    final plan = TagBatchPlan(TagBatchAction.clear, {
      one: {a, b},
      two: {b}
    }, {});
    await repo.addTagToTransaction(transactionId: two, tagId: c);
    await expectLater(
        TransactionBatchBinding(repo).applyTags(1, plan), throwsStateError);
    expect(await tags(one), {a, b});
    expect(await tags(two), {b, c});
  });
  test('跨账本合并交易和暂停中的规则，重复目标只保留一次', () async {
    final other = await bill(2, [a], 9);
    await db.customStatement(
        "INSERT INTO recurring_transactions(ledger_id,type,amount,frequency,start_date,enabled,tag_sync_ids_json) VALUES (2,'expense',20,'monthly',1,0,'[\"id-a\",\"id-b\"]')");
    final preview = await db.tagImpact(a, target: b);
    expect(preview.transactions.keys, {1, 2});
    expect(preview.duplicates, 2);
    expect(preview.rules.single.enabled, false);
    await db.applyTagImpact(preview);
    expect(await tags(one), {b});
    expect(await tags(other), {b});
    expect((await db.tagRules()).single.tagSyncIds, ['id-b']);
    expect(await repo.getTagById(a), isNull);
  });
  test('仅暂停规则引用也不能清理；旧预览的关联替换成等量账单也会过期', () async {
    await db.customStatement(
        "INSERT INTO recurring_transactions(ledger_id,type,amount,frequency,start_date,enabled,tag_sync_ids_json) VALUES (1,'expense',20,'monthly',1,0,'[\"id-c\"]')");
    final lib = TagLibraryData(repo);
    expect(await lib.unused(), isEmpty);
    expect(await lib.clearUnused([c]), 0);
    final plan = await db.tagImpact(a);
    await repo.removeTagFromTransaction(transactionId: one, tagId: a);
    await repo.addTagToTransaction(transactionId: two, tagId: a);
    await expectLater(db.applyTagImpact(plan), throwsStateError);
    expect(await tags(two), {a, b});
  });
  test('空配置、全同名和无效配置不清空库，配置无内部ID且保留顺序', () async {
    final lib = TagLibraryData(repo);
    final exported = await lib.export(1);
    expect(exported, contains('sortOrder: 3'));
    expect(exported, isNot(contains('id-a')));
    for (final yaml in [
      'tags:\n  items: []',
      'tags:\n  items:\n    - name: 差旅'
    ]) {
      await lib.importYaml(yaml, ledgerId: 1, overwrite: true);
    }
    await expectLater(
        lib.importYaml('tags:\n  items:\n    - name: "  "',
            ledgerId: 1, overwrite: true),
        throwsFormatException);
    expect(await repo.getAllTags(), hasLength(3));
  });
  test('覆盖导入在复核时新增项已经改变，保留原库且整笔回滚', () async {
    final before = await repo.getAllTags();
    final lib = TagLibraryData(repo);
    await expectLater(
        lib.importYaml('tags:\n  items:\n    - name: 新增',
            ledgerId: 1, overwrite: true, expectedAdd: {'曾确认的项目'}),
        throwsStateError);
    expect(await repo.getAllTags(), before);
  });

  test('仅当前账本最近使用，合并后跨账本查询不会重新引入旧标签', () async {
    await bill(2, [c], 10);
    expect((await db.recentTagsInLedger(1)).map((t) => t.id), [b, a]);
    expect((await db.recentTagsInLedger(2)).single.id, c);
  });
  test('多选匹配和无标签互斥', () {
    expect(TransactionSearchFilter(tagIds: {a, b}).matchesTags([a]), true);
    expect(
        TransactionSearchFilter(tagIds: {a, b}, tagMatch: TagMatch.all)
            .matchesTags([a]),
        false);
    expect(
        TransactionSearchFilter(tagIds: {a, b}, tagMatch: TagMatch.all)
            .matchesTags([b, a, c]),
        true);
    expect(
        const TransactionSearchFilter(tagMatch: TagMatch.untagged)
            .matchesTags([]),
        true);
  });
  test('文件内逗号标签依靠稳定ID和数组往返，旧文件有两种解释时拒绝猜测', () async {
    await bill(1, [c], 3);
    final payload = await exportTransactionsJson(db, 1);
    final data = parseJsonToImportData(payload);
    expect(data.transactions.last.tagNames, ['周一,上海']);
    expect(data.tags.singleWhere((t) => t.name == '出差').sortOrder, 3);
    expect(data.tags.singleWhere((t) => t.syncId == 'id-c').name, '周一,上海');
    expect(() => resolveLegacyTagNames('甲,乙', ['甲', '乙', '甲,乙']),
        throwsFormatException);
    expect(resolveLegacyTagNames('甲,乙', ['甲,乙']), ['甲,乙']);
    expect(
        () => parseJsonToImportData(
            payload.replaceFirst('"tagIds":["id-c"]', '"tagIds":["missing"]')),
        throwsFormatException);
  });
  test('文件恢复以 ID 关联已改名的标签，拒绝同名但身份不符的标签', () async {
    final byName = await dataImportService
        .importTags(repo, const [ImportTag(name: '出差旧名', syncId: 'id-a')]);
    expect(byName['出差旧名'], a);
    await expectLater(
        dataImportService.importTags(repo, const [
          ImportTag(name: '出差', syncId: 'different'),
        ]),
        throwsFormatException);
    expect(await repo.getAllTags(), hasLength(3));
    expect(await tags(one), {a, b});
  });

  test('文件同步缺字段保留关联，空数组明确清空', () async {
    final raw =
        jsonDecode(await exportTransactionsJson(db, 1)) as Map<String, dynamic>;
    final item = (raw['items'] as List)
        .firstWhere((e) => (e['tagIds'] as List).length == 2);
    item.remove('tagNames');
    item.remove('tags');
    item.remove('tagIds');
    item['amount'] = 37;
    Future<void> apply() async {
      final data = parseJsonToImportData(jsonEncode(raw));
      final preview = await syncDiffService.computeDiff(
          repo: repo, ledgerId: 1, cloudTransactions: data.transactions);
      expect(preview!.modifiedCount, 1);
      await syncDiffService.applySyncChanges(
          repo: repo,
          ledgerId: 1,
          selectedChanges: preview.changes,
          importData: data);
    }

    await apply();
    expect(await tags(one), {a, b});
    item['tagIds'] = <String>[];
    await apply();
    expect(await tags(one), isEmpty);
    expect(await tags(two), {b});
  });

  test('两次离线调整只保留最后顺序，并用首次调整前的版本核对', () async {
    final original = await repo.getAllTags();
    await db.saveTagOrder('A', original.reversed.toList(), push: true);
    final second = (await repo.getAllTags()).reversed.toList();
    await db.saveTagOrder('A', second, push: true);
    final op = (await db.readTagPreferences('A')).tasks['order']!;
    expect(op['ids'], second.map((t) => t.syncId).toList());
    expect(op['base'], {for (final t in original) t.syncId!: t.sortOrder});
    expect((await db.readTagPreferences('B')).tasks, isEmpty);
    await db.reviewTagOrder('A', op, {'id-b': 1, 'id-c': 0, 'id-a': 2},
        keepCloud: true);
    expect((await repo.getAllTags()).map((t) => t.id), [c, b, a]);
    expect((await db.readTagPreferences('A')).tasks, isEmpty);
  });

  test('不同用户的待办、星标相互隔离，合并后移除旧偏好', () async {
    await db.pinTag('A', 'id-a', true, push: true);
    await db.tagTask('A', 'op', {
      'action': 'delete',
      'ids': ['id-a']
    });
    expect((await db.readTagPreferences('A')).pins, {'id-a'});
    expect((await db.readTagPreferences('B')).pins, isEmpty);
    expect((await db.readTagPreferences('B')).tasks, isEmpty);
    await db.applyTagImpact(await db.tagImpact(a, target: b));
    expect((await db.readTagPreferences('A')).pins, isEmpty);
  });
  test('编辑成员不能写个人标签，读者不能清空', () async {
    await db.customStatement(
        "UPDATE ledgers SET is_shared=1,my_role='editor' WHERE id=1");
    await expectLater(
        repo.updateTransactionTags(transactionId: one, tagIds: [a]),
        throwsStateError);
    await db.customStatement("UPDATE ledgers SET my_role='viewer' WHERE id=1");
    await expectLater(repo.removeAllTagsFromTransaction(one), throwsStateError);
    expect(await tags(one), {a, b});
  });
}
