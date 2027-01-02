import 'dart:io';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late File file;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final dir = await Directory.systemTemp.createTemp('beecount-financial-');
    addTearDown(() => dir.delete(recursive: true));
    file = File('${dir.path}/v39.sqlite');
  });

  // 逐行保留两个账本的身份、交易原币和折算快照、待推操作及游标。
  const tables = ['ledgers', 'transactions', 'local_changes', 'sync_state'];
  Future<Map<String, Object>> unchangedRows(BeeDatabase db) async => {
        for (final table in tables)
          table: [
            for (final row in await db
                .customSelect('SELECT * FROM $table ORDER BY id')
                .get())
              row.data
          ],
      };

  Future<Map<String, Object>> buildV39(List<String> inserts) async {
    final db = BeeDatabase.forTesting(NativeDatabase(file));
    try {
      // 对照 927c8735 的 v39，移除 v40 新增的表、列和打开时自动补齐的结构。
      for (final statement in [
        'DROP TABLE legacy_valuation_notices',
        'ALTER TABLE accounts DROP COLUMN exclude_from_total',
        'ALTER TABLE shared_ledger_accounts DROP COLUMN hidden',
        'ALTER TABLE shared_ledger_accounts DROP COLUMN exclude_from_total',
        'DROP TABLE pending_tag_links',
        'DROP TABLE tag_preferences',
        'DROP TABLE tag_tasks',
        'DROP INDEX idx_transaction_tags_pair',
        'DROP INDEX idx_transactions_account_happened_at',
        'DROP INDEX idx_transactions_to_account_happened_at',
        "INSERT INTO ledgers(id, name, sync_id) VALUES (7, '个人', 'mine')",
        ...inserts,
        'PRAGMA user_version = 39',
      ]) {
        await db.customStatement(statement);
      }
      return await unchangedRows(db);
    } finally {
      await db.close();
    }
  }

  test('v39 共享账本升级后再重开，保留同名账户身份、原币、折算、待推和游标', () async {
    final before = await buildV39([
      '''INSERT INTO ledgers(id, name, sync_id, type, is_shared, my_role)
          VALUES (8, '合作', 'joined', 'shared', 1, 'editor')''',
      '''INSERT INTO accounts(id, ledger_id, sync_id, name, type, currency, initial_balance, hidden)
          VALUES (11, 7, 'mine-usd', '美元', 'investment', 'USD', 100, 1)''',
      '''INSERT INTO shared_ledger_accounts(ledger_sync_id, sync_id, name, currency, updated_at)
          VALUES ('joined', 'owner-usd', '美元', 'USD', 1780000000)''',
      '''INSERT INTO transactions(id, ledger_id, sync_id, type, amount, currency_code, native_amount,
                                  account_id, account_sync_id_override, note, exclude_from_budget)
          VALUES (31, 7, 'tx-a', 'expense', 15, 'USD', 107.25, 11, NULL, '个人', 1),
                 (32, 8, 'tx-b', 'expense', 20, 'USD', 143, NULL, 'owner-usd', '合作', 0)''',
      '''INSERT INTO local_changes(entity_type, entity_id, entity_sync_id, ledger_id, action,
                                   payload_json, operation_id, write_micros)
          VALUES ('transaction', 32, 'tx-b', 8, 'update', '{"note":"合作"}', 'edit-32', 1780000000000000)''',
      "INSERT INTO sync_state(device_id, server_cursor) VALUES ('device-a', 42)",
    ]);

    for (final version in [39, 40]) {
      final db = BeeDatabase.forTesting(NativeDatabase(file, setup: (raw) {
        expect(raw.userVersion, version);
      }));
      try {
        expect(await unchangedRows(db), before);
        final mine = await db.select(db.accounts).getSingle();
        expect(mine.syncId, 'mine-usd');
        expect(mine.hidden, isTrue);
        expect(mine.excludeFromTotal, isFalse);
        expect(mine.initialBalance, 100);
        final shared = await db.select(db.sharedLedgerAccounts).getSingle();
        expect(shared.ledgerSyncId, 'joined');
        expect(shared.syncId, 'owner-usd');
        expect(shared.hidden, isFalse);
        expect(shared.excludeFromTotal, isFalse);
        final notice = await db.select(db.legacyValuationNotices).getSingle();
        expect(notice.accountId, mine.id);
        expect(notice.preUpgradeInitialBalance, 100);
        expect(notice.legacyFlowDelta, -15);
        expect(notice.legacyTxCount, 1);
      } finally {
        await db.close();
      }
    }
  });

  const index = 'idx_transactions_account_happened_at';
  for (final duringUpgrade in [true, false]) {
    final step = duringUpgrade ? '校准第二个估值账户' : 'beforeOpen 补索引';
    test('v39 $step失败后重开，每个账户的余额只校准一次', () async {
      final before = await buildV39([
        '''INSERT INTO accounts(id, ledger_id, name, type, initial_balance)
            VALUES (1, 7, '甲', 'investment', 100), (2, 7, '乙', 'investment', 100)''',
        '''INSERT INTO transactions(ledger_id, type, amount, account_id)
            VALUES (7, 'income', 10, 1), (7, 'income', 20, 2)''',
        if (duringUpgrade)
          '''CREATE TRIGGER fail_second BEFORE UPDATE OF initial_balance ON accounts
              WHEN EXISTS (SELECT 1 FROM accounts WHERE initial_balance != 100)
              BEGIN SELECT RAISE(ABORT, 'second-balance-rejected'); END'''
        else
          // 让 beforeOpen 的 CREATE INDEX 在校准完成后因同名表失败。
          'CREATE TABLE $index(x)',
      ]);
      final first = BeeDatabase.forTesting(NativeDatabase(file));
      try {
        final message = duringUpgrade ? 'second-balance-rejected' : index;
        await expectLater(
            first.select(first.accounts).get(),
            throwsA(isA<SqliteException>()
                .having((e) => e.message, 'message', contains(message))));
      } finally {
        await first.close();
      }
      late (int, num, num) state;
      final db = BeeDatabase.forTesting(NativeDatabase(file, setup: (raw) {
        // 在 Drift 重试之前读取磁盘，区分回滚和已完整提交的迁移。
        final balances =
            raw.select('SELECT initial_balance FROM accounts ORDER BY id');
        state = (
          raw.userVersion,
          balances[0]['initial_balance'] as num,
          balances[1]['initial_balance'] as num
        );
        expect(
            raw.select("SELECT name FROM sqlite_master "
                "WHERE type='table' AND name='legacy_valuation_notices'"),
            duringUpgrade ? isEmpty : hasLength(1));
        final columns = raw.select('PRAGMA table_info(accounts)');
        expect(columns.any((row) => row['name'] == 'exclude_from_total'),
            !duringUpgrade);
        raw.execute(
            duringUpgrade ? 'DROP TRIGGER fail_second' : 'DROP TABLE $index');
      }));
      addTearDown(db.close);
      final repo = LocalRepository(db);
      final restored =
          (await repo.getAccountBalance(1), await repo.getAccountBalance(2));
      expect((state, restored),
          (duringUpgrade ? (39, 100, 100) : (40, 90, 80), (100, 100)));
      expect(await unchangedRows(db), before);
      expect(
          await db
              .customSelect(
                  "SELECT name FROM sqlite_master WHERE type='index' AND name='$index'")
              .get(),
          hasLength(1));
    });
  }
}
