import 'dart:async';
import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/cloud/sync/transaction_sync_payload.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

/// 模拟按操作 ID 去重的服务端。首次提交后丢失响应，重试需带回同一操作。
class _LostReplyCloud extends FakeBeeCountCloudProvider {
  final receipts = <String, int>{};

  @override
  Future<BeeCountCloudPushResult> pushChanges({
    required List<Map<String, dynamic>> changes,
  }) async {
    pushedBatches.add(changes);
    final row = changes.single;
    final id = receipts.putIfAbsent(
      row['operation_id'] as String,
      () => pushFakeChange(
        ledgerId: row['ledger_id'] as String,
        entitySyncId: row['entity_sync_id'] as String,
        entityType: row['entity_type'] as String,
        action: row['action'] as String,
        payload: row['payload'] as Map<String, dynamic>,
      ).changeId,
    );
    if (pushedBatches.length == 1) throw TimeoutException('lost reply');
    return BeeCountCloudPushResult([
      BeeCountCloudPushItem('accepted', changeId: id),
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late SyncEngine engine;
  late FakeBeeCountCloudProvider cloud;
  late int ledger;
  late int cash;

  void open() {
    db = BeeDatabase.forTesting(
        NativeDatabase(File('${directory.path}/ledger.sqlite')));
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    engine =
        SyncEngine(db: db, provider: cloud, changeTracker: tracker, repo: repo);
  }

  Future<void> close() async {
    await engine.dispose();
    await db.close();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('bee-replay-');
    cloud = _LostReplyCloud();
    open();
    ledger = await db.into(db.ledgers).insert(
        LedgersCompanion.insert(name: '个人', syncId: const Value('personal')));
    cash = await db.into(db.accounts).insert(AccountsCompanion.insert(
        ledgerId: ledger,
        name: '现金',
        initialBalance: const Value(100),
        syncId: const Value('my-cash')));
  });

  tearDown(() async {
    await close();
    await directory.delete(recursive: true);
  });

  test('D01/D04 离线记账重开后补推，丢失回执再重开仍重试原操作', () async {
    // 账户已同步。模拟本地新增一笔交易，不触发旧版账户的首次补登记。
    await tracker.recordPulledFromServer(
        entityType: 'account',
        entityId: cash,
        entitySyncId: 'my-cash',
        ledgerId: 0);
    final id = await repo.addTransaction(
        ledgerId: ledger,
        accountId: cash,
        type: 'expense',
        amount: 15,
        happenedAt: DateTime.utc(2026));
    final pending = (await tracker.getUnpushedChanges()).single;
    expect(pending.operationId, isNotEmpty);
    expect(pending.entitySyncId, isNotEmpty);
    expect(cloud.pushedBatches, isEmpty);

    await close();
    open();
    expect((await repo.getTransactionById(id))!.syncId, pending.entitySyncId);
    expect(await repo.getAccountBalance(cash), 85);
    await expectLater(engine.push('$ledger'), throwsA(isA<TimeoutException>()));
    final sent = cloud.pushedBatches.single.single;
    expect(sent['operation_id'], pending.operationId);
    expect((await cloud.pullChanges(since: 0)).changes.single.entitySyncId,
        pending.entitySyncId);

    await close();
    open();
    expect((await tracker.getUnpushedChanges()).single.operationId,
        pending.operationId);
    expect(await engine.push('$ledger'), 1);
    expect(await engine.push('$ledger'), 0);
    expect(cloud.pushedBatches, hasLength(2));
    expect(cloud.pushedBatches.last.single, sent);
    final remote = (await cloud.pullChanges(since: 0)).changes.single;
    expect(remote.ledgerId, 'personal');
    expect(remote.entityType, 'transaction');
    expect(remote.action, 'upsert');
    expect(remote.payload!['amount'], 15);
    expect((await db.select(db.transactions).getSingle()).syncId,
        pending.entitySyncId);
    expect(await repo.getAccountBalance(cash), 85);
    expect(await tracker.getUnpushedCount(), 0);
  });

  test('D03/D05 重放保留同额的独立交易，已删除交易不复活，不登记待推', () async {
    for (final id in ['first', 'second']) {
      cloud.pushFakeChange(ledgerId: 'personal', entitySyncId: id, payload: {
        'type': 'expense',
        'accountId': 'my-cash',
        'amount': 15,
        'happenedAt': '2026-01-01T01:00:00Z',
      });
    }
    Future<void> verify(List<String> ids, int balance) async {
      final rows = await repo.getTransactionsByLedger(ledger);
      expect(rows.map((tx) => tx.syncId), unorderedEquals(ids));
      expect(await repo.getAccountBalance(cash), balance);
      expect(await tracker.getUnpushedCount(), 0);
    }

    expect(await engine.pull(''), 2);
    await verify(['first', 'second'], 70);
    expect(await engine.replayAllChanges(), 2);
    await verify(['first', 'second'], 70);
    cloud.pushFakeChange(
        ledgerId: 'personal', entitySyncId: 'first', action: 'delete');
    expect(await engine.pull(''), 1);
    await verify(['second'], 85);
    expect(await engine.replayAllChanges(), 3);
    await verify(['second'], 85);
    expect(await engine.appCursor.read(), 3);
  });

  Future<int> addShared(String id, String role) => db.into(db.ledgers).insert(
        LedgersCompanion.insert(
          name: id,
          syncId: Value(id),
          isShared: const Value(true),
          myRole: Value(role),
        ),
      );

  Future<int> mirror(String book, String id, String name) => db
      .into(db.sharedLedgerAccounts)
      .insert(SharedLedgerAccountsCompanion.insert(
          ledgerSyncId: book,
          syncId: id,
          name: name,
          updatedAt: DateTime.utc(2026)));

  void send(String book, String id, Map<String, dynamic> fields) {
    cloud.pushFakeChange(ledgerId: book, entitySyncId: id, payload: {
      'type': 'expense',
      'amount': 15,
      'happenedAt': '2026-01-01T01:00:00Z',
      ...fields,
    });
  }

  test('D08 成员增量同步与转账更新按所有者账户身份入账，不绑定同名个人账户', () async {
    final shared = await addShared('shared', 'editor');
    await mirror('shared', 'owner-cash', '现金');
    send('shared', 'bill', {'accountId': 'owner-cash', 'accountName': '现金'});
    expect(await engine.pull(''), 1);
    final tx = await db.select(db.transactions).getSingle();
    expect(tx.ledgerId, shared);
    expect(tx.accountId, isNull);
    expect(tx.accountSyncIdOverride, 'owner-cash');

    // 转出镜像还未同步，转入账户同时在两本共享账的镜像中出现。
    await addShared('family', 'viewer');
    await mirror('family', 'owner-cash', '现金');
    send('shared', 'bill', {
      'type': 'transfer',
      'fromAccountId': 'owner-bank',
      'fromAccountName': '存款',
      'toAccountId': 'owner-cash',
      'toAccountName': '现金',
    });
    expect(await engine.pull(''), 1);
    final transfer = await db.select(db.transactions).getSingle();
    expect(transfer.id, tx.id);
    expect(transfer.type, 'transfer');
    expect(transfer.accountId, isNull);
    expect(transfer.accountSyncIdOverride, 'owner-bank');
    expect(transfer.toAccountId, isNull);
    expect(transfer.toAccountSyncIdOverride, 'owner-cash');
    expect(await repo.getAccountBalance(cash), 100);
    expect(await tracker.getUnpushedCount(), 0);
  });

  test('D08 旧版仅有名称时限定成员所在账本和唯一匹配，本人账本优先稳定身份', () async {
    await addShared('first', 'editor');
    await addShared('second', 'viewer');
    await addShared('owned', 'owner');
    await mirror('first', 'first-cash', '现金');
    await mirror('second', 'second-cash', '现金');
    await mirror('second', 'another-cash', '现金');
    await mirror('second', 'second-bank', '存款');
    final bank = await db.into(db.accounts).insert(AccountsCompanion.insert(
        ledgerId: ledger, name: '存款', syncId: const Value('my-bank')));

    send('first', 'unique', {'accountName': '现金'});
    send('first', 'other-book', {'accountName': '存款'});
    send('second', 'ambiguous', {'accountName': '现金'});
    send('owned', 'legacy', {'accountName': '存款'});
    send('personal', 'renamed', {'accountId': 'my-cash', 'accountName': '存款'});

    expect(await engine.pull(''), 5);
    final rows = await db.select(db.transactions).get();
    expect({
      for (final tx in rows) tx.syncId: (tx.accountId, tx.accountSyncIdOverride)
    }, {
      'unique': (null, 'first-cash'),
      'other-book': (null, null),
      'ambiguous': (null, null),
      'legacy': (bank, null),
      'renamed': (cash, null),
    });
    expect(await tracker.getUnpushedCount(), 0);
  });

  test('D08 共享镜像先于账本角色到达，首次增量保留账户身份，改备注后仍能回写', () async {
    cloud.pushFakeLedger(
        ledgerId: 'joined',
        ledgerName: '共同',
        role: 'editor',
        isShared: true,
        memberCount: 2);
    // 首次账本元数据尚无角色时，个人账户甚至可能与镜像同 ID。
    await db.into(db.accounts).insert(AccountsCompanion.insert(
        ledgerId: ledger, name: '个人存款', syncId: const Value('owner-bank')));
    engine.startListeningRealtime();
    final mirrored = engine.events
        .where((e) => e is SharedResourceChanged && e.ledgerId == 'joined')
        .first;
    cloud.emitRealtimeEvent(const BeeCountCloudRealtimeEvent(
        type: 'shared_resource_change',
        ledgerId: 'joined',
        rawData: {
          'action': 'upsert',
          'resourceType': 'account',
          'payload': {'syncId': 'owner-bank', 'name': '大家的存款'}
        }));
    await mirrored.timeout(const Duration(seconds: 5));
    cloud.pushFakeChange(
        entityType: 'ledger',
        ledgerId: 'joined',
        entitySyncId: 'joined',
        payload: {'ledgerName': '共同', 'currency': 'CNY'});
    send('joined', 'bill', {'accountId': 'owner-bank', 'accountName': '大家的存款'});
    final pulled = engine.events
        .where((e) => e is PullCompleted && e.ledgerId == 'joined')
        .first;
    cloud.emitRealtimeEvent(const BeeCountCloudRealtimeEvent(
        type: 'sync_change', ledgerId: 'joined'));
    await pulled.timeout(const Duration(seconds: 5));
    final tx = await db.select(db.transactions).getSingle();
    expect((await repo.getLedgerById(tx.ledgerId))!.myRole, 'editor');
    expect(tx.accountId, isNull);
    expect(tx.accountSyncIdOverride, 'owner-bank');
    expect(
        (await repo.watchTransactionsWithCategoryAll().first)
            .single
            .account
            ?.name,
        '大家的存款');
    await repo.updateTransactionFields(id: tx.id, writeNote: true, note: '修改');
    final wire = await serializeTransactionForSync(
        db, (await repo.getTransactionById(tx.id))!, 'joined');
    expect(wire['accountId'], 'owner-bank');
  });

  test('D08 转账空 accountId 不遮蔽有效 fromAccountId，同名旧镜像不能抢占', () async {
    await addShared('shared', 'editor');
    await mirror('shared', 'new-bank', '新名称');
    await mirror('shared', 'stale-bank', '银行');
    send('shared', 'bill', {
      'type': 'transfer',
      'accountId': '',
      'fromAccountId': 'new-bank',
      'fromAccountName': '银行',
      'toAccountId': 'to',
    });
    expect(await engine.pull(''), 1);
    final tx = await db.select(db.transactions).getSingle();
    expect(tx.accountSyncIdOverride, 'new-bank');
    final wire = await serializeTransactionForSync(db, tx, 'shared');
    expect(wire['accountId'], 'new-bank');
    expect(wire['fromAccountId'], 'new-bank');
    expect(wire['toAccountId'], 'to');
  });

  test('D08 转账两个转出账户身份冲突时回滚并保留游标', () async {
    await addShared('shared', 'editor');
    send('shared', 'bill', {
      'type': 'transfer',
      'accountId': 'first',
      'fromAccountId': 'other',
      'toAccountId': 'to',
    });
    expect(await engine.pull(''), 0);
    expect(await engine.appCursor.read(), 0);
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  test('D08 角色确认前跨两次拉取仍不能把镜像 ID 当作个人账户', () async {
    await mirror('joined', 'my-cash', '共享现金');
    cloud.pushFakeChange(
        entityType: 'ledger',
        ledgerId: 'joined',
        entitySyncId: 'joined',
        payload: {'ledgerName': '共同', 'currency': 'CNY'});
    expect(await engine.pull(''), 1);
    send('joined', 'next-page', {'accountId': 'my-cash'});
    expect(await engine.pull(''), 1);
    final tx = await db.select(db.transactions).getSingle();
    expect(tx.accountId, isNull);
    expect(tx.accountSyncIdOverride, 'my-cash');
  });

  test('D08 缺少账户字段保留转账两端，显式清空只影响目标端', () async {
    await addShared('shared', 'editor');
    send('shared', 'bill', {
      'type': 'transfer',
      'categoryId': 'food',
      'fromAccountId': 'from',
      'toAccountId': 'to',
    });
    expect(await engine.pull(''), 1);
    final before = await db.select(db.transactions).getSingle();
    cloud.pushFakeChange(
        ledgerId: 'shared', entitySyncId: 'bill', payload: {'amount': 45});
    expect(await engine.pull(''), 1);
    final tx = await db.select(db.transactions).getSingle();
    expect(tx.amount, 45);
    expect(tx.type, 'transfer');
    expect(tx.happenedAt, before.happenedAt);
    expect(tx.categorySyncIdOverride, 'food');
    expect(tx.accountSyncIdOverride, 'from');
    expect(tx.toAccountSyncIdOverride, 'to');
    send('shared', 'bill', {'type': 'transfer', 'toAccountId': ''});
    expect(await engine.pull(''), 1);
    final after = await db.select(db.transactions).getSingle();
    expect(after.accountSyncIdOverride, 'from');
    expect(after.toAccountSyncIdOverride, isNull);
  });

  test('D08 本人账户后到时按稳定身份关联两端，不误绑同名旧账户或其他成员账本', () async {
    await addShared('owned', 'owner');
    await addShared('shared', 'editor');
    // 已确认 owner 的账本即使有残留镜像仍使用本人账户。
    await mirror('owned', 'remote-cash', '已失效');
    send('personal', 'one', {
      'accountId': 'remote-cash',
      'accountName': '现金',
    });
    send('owned', 'two', {
      'type': 'transfer',
      'fromAccountId': 'my-cash',
      'toAccountId': 'remote-cash',
      'toAccountName': '现金',
    });
    send('shared', 'three', {'accountId': 'remote-cash'});
    expect(await engine.pull(''), 3);
    final first = (await repo.getTransactionsByLedger(ledger)).single;
    expect(first.accountId, isNull);
    expect(first.accountSyncIdOverride, 'remote-cash');
    expect(await repo.getAccountBalance(cash), 85);
    await close();
    open();
    cloud.pushFakeChange(
        ledgerId: '__user_global__',
        entityType: 'account',
        entitySyncId: 'remote-cash',
        payload: {'name': '现金', 'initialBalance': 200});
    expect(await engine.pull(''), 1);
    final remote = (await db.select(db.accounts).get())
        .singleWhere((a) => a.syncId == 'remote-cash');
    final rows = {
      for (final tx in await db.select(db.transactions).get()) tx.syncId: tx
    };
    expect(rows['one']!.accountId, remote.id);
    expect(rows['one']!.accountSyncIdOverride, isNull);
    expect(rows['two']!.accountId, cash);
    expect(rows['two']!.toAccountId, remote.id);
    expect(rows['two']!.toAccountSyncIdOverride, isNull);
    expect(rows['three']!.accountId, isNull);
    expect(rows['three']!.accountSyncIdOverride, 'remote-cash');
    expect(await repo.getAccountBalance(cash), 85);
    expect(await repo.getAccountBalance(remote.id), 200);
    expect(await tracker.getUnpushedCount(), 0);
  });
}
