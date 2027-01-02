import 'dart:convert';
import 'dart:io';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/recording_category_usage.dart';
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _queryIndexes = {
  'idx_transaction_tags_pair',
  'idx_transaction_tags_transaction',
  'idx_transaction_tags_tag',
  'idx_attachments_transaction',
  'idx_transactions_sync_id',
  'idx_accounts_sync_id',
  'idx_categories_sync_id',
  'idx_tags_sync_id',
  'idx_ledgers_sync_id',
  'idx_budgets_sync_id',
  'idx_budgets_ledger',
  'idx_budgets_category',
  'idx_budgets_ledger_type',
  'idx_transactions_ledger_happened_at',
  'idx_transactions_ledger_type',
  'idx_transactions_category_id',
  'idx_transactions_account_id',
  'idx_transactions_to_account_id',
  'idx_transactions_recurring_id',
  'idx_transactions_category_sync_override',
  'idx_transactions_account_sync_override',
  'idx_transactions_to_account_sync_override',
  'idx_categories_parent_id',
  'idx_local_changes_pending',
  'idx_attachments_file_name',
  'idx_messages_conversation_created_at',
  'idx_conversations_ledger_id',
  'idx_recurring_transactions_ledger_id',
  'idx_tx_tag_overrides_tag_sync_id',
};

Future<Map<String, String>> _indexes(BeeDatabase db) async => {
      for (final row in await db
          .customSelect(
              "SELECT name, sql FROM sqlite_master WHERE type='index' "
              "AND name LIKE 'idx_%'")
          .get())
        row.read<String>('name'): row.read<String>('sql'),
    };

Future<Map<String, List<String>>> _values(BeeDatabase db) async {
  final tables = await db
      .customSelect("SELECT name FROM sqlite_master "
          "WHERE type='table' AND name NOT LIKE 'sqlite_%'")
      .get();
  return {
    for (final table in tables)
      table.read<String>('name'): (await db
              .customSelect('SELECT * FROM "${table.read<String>('name')}"')
              .get())
          .map((row) => jsonEncode(row.data))
          .toList()
        ..sort(),
  };
}

Future<void> _seed(BeeDatabase db) async {
  await db.customStatement(
      "INSERT INTO ledgers(id,name,currency) VALUES(7,'索引修复原账本','CNY')");
  await db.customStatement("INSERT INTO accounts(id,ledger_id,name,currency) "
      "VALUES(8,0,'原外币账户','USD')");
  await db.customStatement("INSERT INTO categories(id,name,kind) "
      "VALUES(9,'原分类','expense')");
  await db.customStatement("INSERT INTO tags(id,name) VALUES(10,'原标签')");
  await db.customStatement('INSERT INTO transactions '
      '(id,ledger_id,type,amount,account_id,category_id,happened_at,note,'
      'currency_code,native_amount,exclude_from_stats,exclude_from_budget) '
      "VALUES(11,7,'expense',12.345,8,9,1792972800,"
      "'原备注🧋,保留全部字段','USD',87.6495,1,1)");
  await db.customStatement('INSERT INTO transaction_tags '
      '(id,transaction_id,tag_id) VALUES(12,11,10)');
  await db.customStatement('INSERT INTO transaction_attachments '
      '(id,transaction_id,file_name,sort_order) '
      "VALUES(13,11,'owned-original.png',0)");
}

Future<void> _expectIndexedPlans(BeeDatabase db) async {
  Future<String> plan(String sql) async =>
      (await db.customSelect('EXPLAIN QUERY PLAN $sql').get())
          .map((r) => r.read<String>('detail'))
          .join('\n');
  // 两个索引均以 transaction_id 开头，SQLite 可以优先选择覆盖索引。
  final tags =
      await plan('SELECT tt.transaction_id,t.* FROM transaction_tags tt '
          'JOIN tags t ON t.id=tt.tag_id WHERE tt.transaction_id IN (11,14)');
  expect(tags, contains('SEARCH tt USING'));
  expect(
      tags,
      anyOf(contains('idx_transaction_tags_transaction '),
          contains('idx_transaction_tags_pair ')));
  expect(
      await plan('SELECT transaction_id FROM transaction_tags WHERE tag_id=10'),
      contains('idx_transaction_tags_tag'));
  expect(
      await plan('SELECT transaction_id,COUNT(*) FROM transaction_attachments '
          'WHERE transaction_id IN (11,14) GROUP BY transaction_id'),
      contains('idx_attachments_transaction'));
  final home = await plan(
      'SELECT * FROM transactions WHERE ledger_id=7 ORDER BY happened_at DESC');
  expect(home, contains('idx_transactions_ledger_happened_at'));
  expect(home, isNot(contains('TEMP B-TREE')));
  final categoryUsage = await db.customSelect(
    'EXPLAIN QUERY PLAN $recordingCategoryUsageSql',
    variables: [Variable.withInt(7), Variable.withString('expense')],
  ).get();
  expect(
    categoryUsage.map((row) => row.read<String>('detail')).join('\n'),
    contains('idx_transactions_ledger_type (ledger_id=? AND type=?)'),
  );
  expect(
      await plan('SELECT COUNT(*) FROM transactions WHERE category_id=9'),
      contains('idx_transactions_category_id'));
  expect(
      await plan('SELECT COUNT(*) FROM transactions WHERE account_id=8'),
      contains('idx_transactions_account_id'));
  for (final column in ['account', 'to_account']) {
    final link = await plan('UPDATE transactions SET ${column}_id=8, '
        "${column}_sync_id_override=NULL WHERE ${column}_sync_id_override='late' "
        "AND ${column}_id IS NULL AND ledger_id IN (SELECT id FROM ledgers "
        "WHERE my_role='owner' AND (is_shared=1 OR NOT EXISTS (SELECT sync_id FROM shared_ledger_accounts "
        'WHERE ledger_sync_id=ledgers.sync_id)))');
    expect(link, contains('idx_transactions_${column}_sync_override'));
    expect(link, isNot(contains('SCAN shared_ledger_accounts')));
  }
  expect(
      await plan('SELECT * FROM categories WHERE parent_id=9'),
      contains('idx_categories_parent_id'));
  final messages = await plan(
      'SELECT * FROM messages WHERE conversation_id=1 ORDER BY created_at');
  expect(messages, contains('idx_messages_conversation_created_at'));
  expect(messages, isNot(contains('TEMP B-TREE')));
  expect(
      await plan('SELECT id FROM conversations WHERE ledger_id=7'),
      contains('idx_conversations_ledger_id'));
  expect(
      await plan('SELECT * FROM recurring_transactions WHERE ledger_id=7'),
      contains('idx_recurring_transactions_ledger_id'));
  expect(
      await plan('SELECT * FROM transaction_tag_overrides '
          "WHERE tag_sync_id='tag-sync-1'"),
      contains('idx_tx_tag_overrides_tag_sync_id'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
      'fresh database has query indexes and avoids relation scans and home sort',
      () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final indexes = await _indexes(db);
    expect(indexes.keys, containsAll(_queryIndexes));
    expect(
        _queryIndexes
            .every((name) => !indexes[name]!.toUpperCase().contains('UNIQUE')),
        isTrue);
    expect(
        (await db.customSelect('PRAGMA user_version').getSingle())
            .read<int>('user_version'),
        db.schemaVersion);
    await _seed(db);
    await _expectIndexedPlans(db);
  });

  test(
      'existing database missing indexes repairs all rows and repeated opens are '
      'idempotent', () async {
    final dir = await Directory.systemTemp.createTemp('beecount-indexes-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/owned.sqlite');
    var db = BeeDatabase.forTesting(NativeDatabase(file));
    await _seed(db);
    for (final name in _queryIndexes) {
      await db.customStatement('DROP INDEX "$name"');
    }
    final original = await _values(db);
    expect(
        original.keys,
        containsAll(
            ['transactions', 'local_changes', 'pending_transaction_moves']));
    expect(
        (await _indexes(db)).keys.toSet().intersection(_queryIndexes), isEmpty);
    await db.close();

    Map<String, String>? firstIndexes;
    for (var open = 0; open < 3; open++) {
      db = BeeDatabase.forTesting(NativeDatabase(file));
      try {
        expect(await _values(db), original);
        expect(
            (await db.customSelect('PRAGMA user_version').getSingle())
                .read<int>('user_version'),
            db.schemaVersion);
        final indexes = await _indexes(db);
        expect(indexes.keys, containsAll(_queryIndexes));
        if (firstIndexes != null) expect(indexes, firstIndexes);
        firstIndexes = indexes;
        await _expectIndexedPlans(db);
      } finally {
        await db.close();
      }
    }
  });

  test('real v32 upgrade with historical indexes remains compatible', () async {
    final dir =
        await Directory.systemTemp.createTemp('beecount-index-upgrade-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/owned-v32.sqlite');
    var db = BeeDatabase.forTesting(NativeDatabase(file));
    await _seed(db);
    final original = await _values(db);
    final oldIndexes = await _indexes(db);
    await db.customStatement('DROP INDEX idx_transactions_ledger_happened_at');
    await db.customStatement('DROP INDEX idx_transactions_ledger_type');
    await db.customStatement('DROP INDEX idx_transactions_category_id');
    await db.customStatement('DROP INDEX idx_transactions_account_id');
    await db.customStatement('DROP INDEX idx_transactions_to_account_id');
    await db.customStatement('DROP INDEX idx_transactions_recurring_id');
    await db.customStatement('DROP INDEX idx_transactions_category_sync_override');
    await db.customStatement('DROP INDEX idx_transactions_account_sync_override');
    await db.customStatement('DROP INDEX idx_transactions_to_account_sync_override');
    await db.customStatement('DROP INDEX idx_categories_parent_id');
    await db.customStatement('DROP INDEX idx_local_changes_pending');
    await db.customStatement('DROP INDEX idx_attachments_file_name');
    await db.customStatement('DROP INDEX idx_messages_conversation_created_at');
    await db.customStatement('DROP INDEX idx_conversations_ledger_id');
    await db.customStatement('DROP INDEX idx_recurring_transactions_ledger_id');
    await db.customStatement('DROP INDEX idx_tx_tag_overrides_tag_sync_id');
    await db.customStatement('DROP INDEX idx_local_changes_entity');
    for (final column in [
      'operation_id',
      'write_micros',
      'wire_json',
      'deferred_json',
      'confirmed_change_id',
      'receipt_scope'
    ]) {
      await db.customStatement('ALTER TABLE local_changes DROP COLUMN $column');
    }
    for (final column in [
      'cloud_handoff_key',
      'cloud_handoff_scope',
      'cloud_rule_id',
      'cloud_handoff_issue'
    ]) {
      await db.customStatement(
          'ALTER TABLE recurring_transactions DROP COLUMN $column');
    }
    await db.customStatement('DROP TABLE pending_transaction_moves');
    await db.customStatement('DROP TABLE agent_memory_fts');
    for (final table in [
      'agent_tool_calls',
      'agent_runs',
      'agent_conversation_summaries',
      'agent_memories',
    ]) {
      await db.customStatement('DROP TABLE $table');
    }
    await db.customStatement('PRAGMA user_version=32');
    await db.close();

    db = BeeDatabase.forTesting(NativeDatabase(file));
    try {
      expect(await _values(db), original);
      expect(await _indexes(db), oldIndexes);
      expect(
          (await db.customSelect('PRAGMA user_version').getSingle())
              .read<int>('user_version'),
          db.schemaVersion);
      await _expectIndexedPlans(db);
    } finally {
      await db.close();
    }
  });
}
