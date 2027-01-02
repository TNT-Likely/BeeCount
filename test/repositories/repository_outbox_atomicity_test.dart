import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,sync_id) VALUES (1,'日常','ledger')");
  });
  tearDown(() => db.close());

  // 直接调用公开仓储。测试若自己包事务，会掩盖先写数据、后登记失败的问题。
  Future<void> reject(String entity, Future<void> Function() write) async {
    await db.customStatement('''
      CREATE TRIGGER reject_change BEFORE INSERT ON local_changes
      WHEN NEW.entity_type = '$entity'
      BEGIN SELECT RAISE(ABORT, 'outbox rejected'); END
    ''');
    await expectLater(
        write(),
        throwsA(isA<Exception>()
            .having((e) => e.toString(), '原因', contains('outbox rejected'))));
    await db.customStatement('DROP TRIGGER reject_change');
    expect(await tracker.getUnpushedChanges(), isEmpty);
  }

  for (final action in ['create', 'update', 'delete']) {
    test('总预算 $action 登记失败恢复原状，重试只登记一次', () async {
      if (action != 'create') {
        await db.customStatement(
            "INSERT INTO budgets(id,ledger_id,type,amount,sync_id) VALUES (2,1,'total',100,'total')");
      }
      final before = await db.select(db.budgets).get();
      Future<void> write() async {
        switch (action) {
          case 'create':
            await repo.createBudget(ledgerId: 1, type: 'total', amount: 200);
          case 'update':
            await repo.updateBudget(2, amount: 200);
          case 'delete':
            await repo.deleteBudget(2);
        }
      }

      await reject('budget', write);
      expect(await db.select(db.budgets).get(), before);
      await write();
      final rows = await db.select(db.budgets).get();
      expect(rows.map((b) => b.amount), action == 'delete' ? [] : [200]);
      final pending = (await tracker.getUnpushedChanges()).single;
      expect((pending.entityType, pending.action, pending.ledgerId),
          ('budget', action, 1));
      expect(pending.entitySyncId,
          action == 'create' ? rows.single.syncId : 'total');
    });
  }

  for (final restore in [false, true]) {
    test('分类预算${restore ? "恢复" : "创建"}失败不残留，重试保留同步身份与动作', () async {
      await db.customStatement(
          "INSERT INTO categories(id,name,kind) VALUES (3,'餐饮','expense')");
      if (restore) {
        await db.customStatement(
            "INSERT INTO budgets(id,ledger_id,type,category_id,amount,enabled,sync_id) VALUES (2,1,'category',3,50,0,'old')");
      }
      final before = await db.select(db.budgets).get();
      Future<void> write() async {
        await repo.createBudget(
            ledgerId: 1, type: 'category', categoryId: 3, amount: 120);
      }

      await reject('budget', write);
      expect(await db.select(db.budgets).get(), before);
      await write();
      final budget = await db.select(db.budgets).getSingle();
      expect(
          (budget.amount, budget.enabled, budget.categoryId), (120, true, 3));
      if (restore) expect((budget.id, budget.syncId), (2, 'old'));
      final pending = (await tracker.getUnpushedChanges()).single;
      expect((
        pending.entityId,
        pending.entitySyncId,
        pending.action,
        pending.ledgerId
      ), (
        budget.id,
        budget.syncId,
        restore ? 'update' : 'create',
        1
      ));
    });
  }

  for (final action in ['create', 'update', 'delete']) {
    test('手动汇率 $action 与用户级待推共同回滚，重试仅登记一次', () async {
      if (action != 'create') {
        await LocalRepository(db)
            .setOverride(base: 'CNY', quote: 'USD', rate: '0.14');
      }
      final before = await repo.getOverrides('CNY');
      Future<void> write() => action == 'delete'
          ? repo.removeOverride(base: 'CNY', quote: 'usd')
          : repo.setOverride(base: 'cny', quote: 'USD', rate: '0.15');

      await reject('exchange_rate_override', write);
      expect(await repo.getOverrides('CNY'), before);
      await write();
      final rows = await repo.getOverrides('CNY');
      expect(rows.map((r) => r.rate), action == 'delete' ? [] : ['0.15']);
      final original = action == 'create' ? rows.single : before.single;
      if (action == 'update') expect(rows.single.syncId, original.syncId);
      final pending = (await tracker.getUnpushedChanges()).single;
      expect((
        pending.entityType,
        pending.entitySyncId,
        pending.action,
        pending.ledgerId
      ), (
        'exchange_rate_override',
        original.syncId,
        action,
        0
      ));
    });
  }

  test('转账分类合并在第二条登记失败时保留全部引用，重试按原有顺序登记', () async {
    await db.customStatement(
        "INSERT INTO categories(id,name,kind,sync_id) VALUES (17,'A','transfer','a'),(18,'B','transfer','b')");
    await db.customStatement(
        "INSERT INTO transactions(ledger_id,type,amount,category_id,sync_id) VALUES (1,'transfer',9,18,'tx')");
    await db.customStatement(
        "INSERT INTO budgets(ledger_id,type,category_id,amount) VALUES (1,'category',18,100)");
    await db.customStatement(
        "INSERT INTO recurring_transactions(ledger_id,type,amount,category_id,frequency,start_date) VALUES (1,'transfer',9,18,'monthly',1)");

    Future<void> checkReferences(int id) async {
      expect((await db.select(db.transactions).getSingle()).categoryId, id);
      expect((await db.select(db.budgets).getSingle()).categoryId, id);
      expect((await db.select(db.recurringTransactions).getSingle()).categoryId,
          id);
    }

    await reject('category', () async {
      await repo.getTransferCategory();
    });
    expect((await db.select(db.categories).get()).map((row) => row.id),
        unorderedEquals([17, 18]));
    await checkReferences(18);
    expect((await repo.getTransferCategory()).id, 17);
    expect((await db.select(db.categories).getSingle()).id, 17);
    await checkReferences(17);
    expect((await repo.getTransferCategory()).id, 17);
    final pending = await tracker.getUnpushedChanges();
    expect(
        pending
            .map((c) => (c.entityType, c.entitySyncId, c.ledgerId, c.action)),
        [
          ('transaction', 'tx', 1, 'update'),
          ('category', 'b', 0, 'delete'),
        ]);
  });
}
