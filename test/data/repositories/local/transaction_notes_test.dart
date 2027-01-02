import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/data/repositories/local/local_transaction_repository.dart';
import 'package:beecount/data/repositories/sqlite_batch.dart';
import 'package:beecount/data/repositories/transaction_repository.dart';
import 'package:drift/drift.dart' as d;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SqlProbe extends d.QueryInterceptor {
  int reads = 0, updates = 0, transactions = 0, savepoints = 0, maxBindings = 0;
  final batchSizes = <int>[];
  void Function()? afterUpdate;

  void reset() {
    reads = updates = transactions = savepoints = maxBindings = 0;
    batchSizes.clear();
  }

  @override
  Future<void> runBatched(
      d.QueryExecutor executor, d.BatchedStatements statements) {
    batchSizes.add(statements.arguments.length);
    return executor.runBatched(statements);
  }

  @override
  d.TransactionExecutor beginTransaction(d.QueryExecutor parent) {
    if (parent is d.TransactionExecutor) {
      savepoints++;
    } else {
      transactions++;
    }
    return parent.beginTransaction();
  }

  @override
  Future<List<Map<String, Object?>>> runSelect(
      d.QueryExecutor executor, String statement, List<Object?> args) {
    reads++;
    if (args.length > maxBindings) maxBindings = args.length;
    return executor.runSelect(statement, args);
  }

  @override
  Future<int> runUpdate(
      d.QueryExecutor executor, String statement, List<Object?> args) async {
    updates++;
    if (args.length > maxBindings) maxBindings = args.length;
    final result = await executor.runUpdate(statement, args);
    afterUpdate?.call();
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late _SqlProbe probe;

  void open(d.QueryExecutor executor) {
    db = BeeDatabase.forTesting(executor);
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
  }

  Future<void> seed(d.QueryExecutor executor) async {
    SharedPreferences.setMockInitialValues({});
    open(executor);
    addTearDown(() => db.close());
    await db.customStatement('''
      INSERT INTO ledgers(id, name, sync_id)
      VALUES (1, '日常', 'ledger-a'), (2, '旅行', 'ledger-b')
    ''');
    await db.customStatement('''
      INSERT INTO transactions(id, ledger_id, type, amount, note, sync_id,
        currency_code, native_amount, account_sync_id_override,
        to_account_sync_id_override, exclude_from_stats, exclude_from_budget)
      VALUES (1, 1, 'expense', 9, '原备注', 'one', 'CNY', 9, NULL, NULL, 0, 0),
             (2, 1, 'transfer', 12, '转账', 'two', 'USD', 85.5, 'a', 'b', 1, 1)
    ''');
  }

  Future<List<Transaction>> rows() =>
      (db.select(db.transactions)..orderBy([(t) => d.OrderingTerm.asc(t.id)]))
          .get();

  Future<Set<int>> largeSelection() async {
    await db.customStatement('''
      WITH RECURSIVE n(i) AS (SELECT 3 UNION ALL SELECT i+1 FROM n WHERE i < 1001)
      INSERT INTO transactions(id, ledger_id, type, amount, sync_id)
      SELECT i, 1, 'expense', 7, 'tx-' || i FROM n
    ''');
    return {for (int id = 1001; id >= 1; id--) id};
  }

  // 刻意与主键顺序相反，待推记录须遵循选择顺序。
  Future<int> write([Set<int>? ids]) => repo.replaceNotesAtomically(
      ledgerId: 1, transactionIds: ids ?? {2, 1}, note: '新备注');

  Future<void> expectRejected([Set<int>? ids]) async {
    final before = await rows();
    await expectLater(write(ids), throwsStateError);
    expect(await rows(), before);
    expect(await tracker.getUnpushedChanges(), isEmpty);
  }

  group('批量改备注', () {
    setUp(() {
      probe = _SqlProbe();
      return seed(NativeDatabase.memory().interceptWith(probe));
    });

    test('公开交易契约保证新增与改备注分别登记，原始 SQL 子仓储不能替代', () async {
      final TransactionRepository transactions = repo;
      expect(
          LocalTransactionRepository(db), isNot(isA<TransactionRepository>()));
      final id = await transactions.addTransaction(
          ledgerId: 1, type: 'expense', amount: 7, happenedAt: DateTime(2026));
      await transactions.replaceNotesAtomically(
          ledgerId: 1, transactionIds: {id}, note: '已核对');
      final saved = (await repo.getTransactionById(id))!;
      expect(saved.note, '已核对');
      expect(saved.syncId, isNotEmpty);
      final changes = await tracker.getUnpushedChanges();
      expect(changes.map((c) => (c.entityType, c.entitySyncId, c.action)), [
        ('transaction', saved.syncId, 'create'),
        ('transaction', saved.syncId, 'update'),
      ]);
    });

    for (final (reason, sql) in [
      ('账本已删除', 'DELETE FROM ledgers WHERE id = 1'),
      (
        '共享编辑权已撤销',
        "UPDATE ledgers SET is_shared = 1, my_role = 'viewer' WHERE id = 1"
      ),
      ('交易已删除', 'DELETE FROM transactions WHERE id = 1'),
      ('交易已移到其他账本', 'UPDATE transactions SET ledger_id = 2 WHERE id = 1'),
      (
        '共享账本缺同步身份',
        'UPDATE ledgers SET is_shared = 1, sync_id = NULL WHERE id = 1'
      ),
      ('交易缺同步身份', 'UPDATE transactions SET sync_id = NULL WHERE id = 1'),
      ('交易同步身份为空白', "UPDATE transactions SET sync_id = ' ' WHERE id = 1"),
      ('交易同步身份重复', "UPDATE transactions SET sync_id = 'two' WHERE id = 1"),
    ]) {
      test('$reason，写入前拒绝整批', () async {
        await db.customStatement(sql);
        probe.reset();
        await expectRejected();
        expect(probe.updates, 0);
      });
    }

    test('首次同步前的个人账本仍可按本地账本 ID 登记待推', () async {
      await db
          .customStatement('UPDATE ledgers SET sync_id = NULL WHERE id = 1');
      expect(await write(), 2);
      expect(
          (await tracker.getUnpushedChangesForLedger(1)).map((c) => c.entityId),
          [2, 1]);
    });

    test('追踪器误指向其他数据库，两边均不写入', () async {
      final other = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(other.close);
      repo.changeTracker = ChangeTracker(other);
      await expectRejected();
      expect(await repo.changeTracker!.getUnpushedChanges(), isEmpty);
    });

    test('写入期间追踪策略改变，撤销已执行的更新', () async {
      probe.afterUpdate = () => repo.changeTracker = null;
      await expectRejected();
      expect(repo.changeTracker, isNull);
    });

    test('SQLite 静默跳过一笔更新，不能按选择数量报告成功', () async {
      await db.customStatement('''
        CREATE TRIGGER skip_note BEFORE UPDATE OF note ON transactions
        WHEN OLD.id = 2 BEGIN SELECT RAISE(IGNORE); END
      ''');
      await expectRejected();
    });

    test('SQLite 静默跳过最后一笔待推，前面各分块的备注及待推一起回滚', () async {
      final ids = await largeSelection();
      await db.customStatement('''
        CREATE TRIGGER skip_change BEFORE INSERT ON local_changes
        WHEN NEW.entity_sync_id = 'one' BEGIN SELECT RAISE(IGNORE); END
      ''');
      await expectRejected(ids);
    });

    test('第二笔待推登记失败，恢复原交易及已有待推，解除故障后可重试', () async {
      await tracker.recordUserGlobalChange(
          entityType: 'tag',
          entityId: 3,
          entitySyncId: 'tag',
          action: 'update');
      final pending = await tracker.getUnpushedChanges();
      final before = await rows();
      await db.customStatement('''
        CREATE TRIGGER reject_second BEFORE INSERT ON local_changes
        WHEN NEW.entity_sync_id = 'one' AND EXISTS (
          SELECT 1 FROM local_changes WHERE entity_sync_id = 'two'
        ) BEGIN SELECT RAISE(ABORT, 'second-outbox-failed'); END
      ''');
      await expectLater(
          write(),
          throwsA(isA<SqliteException>()
              .having((e) => e.message, 'message', 'second-outbox-failed')));
      expect(await rows(), before);
      expect(await tracker.getUnpushedChanges(), pending);
      await db.customStatement('DROP TRIGGER reject_second');
      expect(await write(), 2);
      expect((await tracker.getUnpushedChanges()).map((c) => c.entitySyncId),
          ['tag', 'two', 'one']);
    });

    test('调用时以当前追踪策略为准，纯本地可清空缺同步身份的旧交易', () async {
      final TransactionRepository writer = repo;
      repo.changeTracker = null;
      await db.customStatement('UPDATE transactions SET sync_id = NULL');
      expect(
          await writer.replaceNotesAtomically(
              ledgerId: 1, transactionIds: {1, 2}, note: null),
          2);
      expect((await rows()).map((t) => t.note), [null, null]);
      expect(await tracker.getUnpushedChanges(), isEmpty);
      repo.changeTracker = tracker;
      await expectLater(
          writer.replaceNotesAtomically(
              ledgerId: 1, transactionIds: {1, 2}, note: '恢复追踪'),
          throwsStateError);
      expect((await rows()).map((t) => t.note), [null, null]);
      expect(await tracker.getUnpushedChanges(), isEmpty);
    });

    for (final sizes in [
      [sqliteWriteBatchSize],
      [sqliteWriteBatchSize, 1],
    ]) {
      final count = sizes.reduce((a, b) => a + b);
      test('选中 $count 笔时，交易更新和待推登记按相同边界分块', () async {
        final ids = (await largeSelection()).take(count).toSet();
        probe.reset();
        expect(await write(ids), ids.length);
        expect(probe.transactions, 1);
        expect(probe.updates, sizes.length);
        expect(probe.batchSizes, sizes);
        expect((await tracker.getUnpushedChanges()).map((c) => c.entityId),
            orderedEquals(ids));
      });
    }

    test('千笔跨分块仍只开启一次事务，交易和待推都不逐笔查询', () async {
      final ids = await largeSelection();
      probe.reset();
      expect(await write(ids), ids.length);
      // 同步登记可有自己的嵌套保护，但不能逐笔开 savepoint。
      expect(probe.transactions, 1);
      expect(probe.savepoints, lessThanOrEqualTo(1));
      // 包含账本、交易和待推历史读取，留出分块尺寸调整空间。
      expect(probe.reads, inInclusiveRange(1, 20));
      expect(probe.updates, inInclusiveRange(1, 10));
      expect(probe.maxBindings, lessThanOrEqualTo(999));
      expect((await rows()).map((t) => t.note), everyElement('新备注'));
      final pending = await tracker.getUnpushedChanges();
      expect(pending.map((c) => c.entityId), orderedEquals(ids));
      expect(pending.map((c) => c.operationId), everyElement(isNotEmpty));
      expect(pending.map((c) => c.operationId).toSet(), hasLength(ids.length));
    });
  });

  test('共享编辑者离线提交后重开，外币快照、操作顺序和同步身份完整', () async {
    final dir = await Directory.systemTemp.createTemp('bee-notes-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/notes.sqlite');
    await seed(NativeDatabase(file));
    await db.customStatement(
        "UPDATE ledgers SET is_shared = 1, my_role = 'editor' WHERE id = 1");
    // 设备时钟回拨时，已推送的同一实体仍要约束本次写入时间。
    const future = 4102444800000000;
    await db.customStatement('''
      INSERT INTO local_changes(entity_type, entity_id, entity_sync_id,
        ledger_id, action, write_micros, pushed_at)
      VALUES ('transaction', 2, 'two', 1, 'update', ?, 1)
    ''', [future]);
    final before = await rows();
    expect(await write(), 2);
    final pending = await tracker.getUnpushedChanges();
    expect(
        pending.map((c) => (
              c.entityType,
              c.entityId,
              c.entitySyncId,
              c.ledgerId,
              c.action,
              c.payloadJson
            )),
        [
          ('transaction', 2, 'two', 1, 'update', null),
          ('transaction', 1, 'one', 1, 'update', null),
        ]);
    expect(pending.first.writeMicros, greaterThan(future));
    expect(pending.last.writeMicros, inExclusiveRange(0, future));
    expect(pending.map((c) => c.operationId), everyElement(isNotEmpty));

    await db.close();
    open(NativeDatabase(file));
    expect(await rows(),
        before.map((t) => t.copyWith(note: const d.Value('新备注'))));
    expect(await tracker.getUnpushedChangesForLedger(1), pending);
  });
}
