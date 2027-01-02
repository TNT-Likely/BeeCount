import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/pages/transaction/search/bindings/transaction_batch.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late int ledgerId;
  late Transaction original;

  Future<Transaction> seed(String? syncId) async {
    final id = await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: 'expense',
            amount: 15,
            happenedAt: Value(DateTime.utc(2026, 12, 1)),
            syncId: Value(syncId),
            note: const Value('before'),
            currencyCode: const Value('USD'),
            nativeAmount: const Value(107.25),
            excludeFromBudget: const Value(true),
            accountSyncIdOverride: const Value('owner-account'),
            categorySyncIdOverride: const Value('owner-category'),
          ),
        );
    return (await repo.getTransactionById(id))!;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    ledgerId = await db.into(db.ledgers).insert(
        LedgersCompanion.insert(name: 'A', syncId: const Value('ledger-a')));
    original = await seed('tx-a');
  });
  tearDown(() => db.close());

  // 只拒绝指定交易的待推登记，让前面的交易更新真实执行。
  Future<void> rejectChange(int id) => db.customStatement('''
    CREATE TRIGGER reject_tx_change BEFORE INSERT ON local_changes
    WHEN NEW.entity_type = 'transaction' AND NEW.entity_id = $id
    BEGIN SELECT RAISE(ABORT, 'transaction-outbox-rejected'); END
  ''');
  final rejected = throwsA(isA<SqliteException>()
      .having((e) => e.message, 'message', 'transaction-outbox-rejected'));

  Future<void> patch(Transaction tx) =>
      repo.updateTransactionFields(id: tx.id, writeNote: true, note: 'after');

  test('局部编辑只改备注，保留原币和折算快照，登记同账本的唯一更新', () async {
    await patch(original);
    expect(await repo.getTransactionById(original.id),
        original.copyWith(note: const Value('after')));
    final change = (await tracker.getUnpushedChanges()).single;
    expect(change.ledgerId, ledgerId);
    expect(change.entityType, 'transaction');
    expect(change.entityId, original.id);
    expect(change.entitySyncId, 'tx-a');
    expect(change.action, 'update');
  });

  test('直接局部编辑的待推登记失败时恢复原交易和已有队列，解除故障后可重试', () async {
    final other = await seed('tx-b');
    await patch(other);
    final pending = await tracker.getUnpushedChanges();
    expect(pending.single.entitySyncId, 'tx-b');
    await rejectChange(original.id);
    await expectLater(patch(original), rejected);
    expect(await tracker.getUnpushedChanges(), pending);
    expect(await repo.getTransactionById(original.id), original);

    await db.customStatement('DROP TRIGGER reject_tx_change');
    await patch(original);
    expect(await repo.getTransactionById(original.id),
        original.copyWith(note: const Value('after')));
    final changes = await tracker.getUnpushedChanges();
    expect(
        changes.map((c) => c.entitySyncId), unorderedEquals(['tx-a', 'tx-b']));
  });

  test('完整编辑遇到同一待推故障时回滚', () async {
    await rejectChange(original.id);
    await expectLater(
        repo.updateTransaction(
            id: original.id, type: 'expense', amount: 17, note: 'after'),
        rejected);
    expect(await repo.getTransactionById(original.id), original);
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });

  test('批量编辑第二笔待推登记失败时两笔交易和第一笔待推一起回滚', () async {
    final other = await seed('tx-b');
    await rejectChange(other.id);
    await expectLater(
        TransactionBatchBinding(repo).replaceNotes(
            ledgerId: ledgerId,
            transactionIds: [original.id, other.id],
            note: 'after'),
        rejected);
    expect(await repo.getTransactionById(original.id), original);
    expect(await repo.getTransactionById(other.id), other);
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });

  test('C05 更换本位币时，折算快照、账本和两类待推登记一起提交或回滚', () async {
    final before = await repo.getLedgerById(ledgerId);
    expect(before!.currency, 'CNY');
    Future<int> convert() =>
        repo.updateLedgerAndRecalculateAmounts(id: ledgerId, currency: 'USD');
    await rejectChange(original.id);
    await expectLater(convert(), rejected);
    expect(await repo.getLedgerById(ledgerId), before);
    expect(await repo.getTransactionById(original.id), original);
    expect(await tracker.getUnpushedChanges(), isEmpty);

    await db.customStatement('DROP TRIGGER reject_tx_change');
    expect(await convert(), 1);
    expect((await repo.getLedgerById(ledgerId))!.currency, 'USD');
    expect(await repo.getTransactionById(original.id),
        original.copyWith(nativeAmount: const Value(15)));
    final changes = await tracker.getUnpushedChanges();
    expect(
        changes.map((c) => (c.entityType, c.entitySyncId, c.action)),
        unorderedEquals([
          ('ledger', 'ledger-a', 'update'),
          ('transaction', 'tx-a', 'update')
        ]));
  });

  test('未启用变更追踪时仍可本地编辑', () async {
    repo = LocalRepository(db);
    await rejectChange(original.id);
    await patch(original);
    expect(await repo.getTransactionById(original.id),
        original.copyWith(note: const Value('after')));
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });

  test('缺少同步标识的旧交易继续仅保存本地修改', () async {
    final legacy = await seed(null);
    await patch(legacy);
    expect(await repo.getTransactionById(legacy.id),
        legacy.copyWith(note: const Value('after')));
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });
}
