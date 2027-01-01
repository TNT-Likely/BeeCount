import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/cloud_version_policy.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

class _BudgetProvider extends FakeBeeCountCloudProvider {
  @override
  Future<BeeCountCloudLedgerStats> readLedgerStats(
          {required String ledgerId}) async =>
      BeeCountCloudLedgerStats.fromJson({'budget_count': 0, 'budget_total': 0});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const ledger1SyncId = 'ledger-1';
  late BeeDatabase db;
  late ChangeTracker tracker;
  late _BudgetProvider provider;
  late SyncEngine engine;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    provider = _BudgetProvider();
    engine = SyncEngine(
      db: db,
      repo: LocalRepository(db, changeTracker: tracker),
      changeTracker: tracker,
      provider: provider,
    );
    for (final id in [1, 2]) {
      await db.into(db.ledgers).insert(LedgersCompanion.insert(
          id: Value(id), name: 'L$id', syncId: Value('ledger-$id')));
    }
  });
  tearDown(() => db.close());

  Future<void> addBudget(String? syncId, double amount,
      {int ledgerId = 1, int? categoryId}) async {
    await db.into(db.budgets).insert(BudgetsCompanion.insert(
          ledgerId: ledgerId,
          syncId: Value(syncId),
          type: Value(categoryId == null ? 'total' : 'category'),
          categoryId: Value(categoryId),
          amount: amount,
          period: const Value('weekly'),
          startDay: const Value(3),
          enabled: const Value(false),
        ));
  }

  // 无同步 ID 的本地分类不参与分类补登，避免干扰预算计数。
  Future<int> addTotalAndCategory({String? categorySyncId}) async {
    final categoryId = await db.into(db.categories).insert(
        CategoriesCompanion.insert(
            name: '餐饮', kind: 'expense', syncId: Value(categorySyncId)));
    await addBudget('b-total', 1000);
    await addBudget('b-category', 200, categoryId: categoryId);
    return categoryId;
  }

  Future<List<LocalChange>> budgetChanges() =>
      (db.select(db.localChanges)..where((c) => c.entityType.equals('budget')))
          .get();

  Future<Directory> useTempAttachmentsDir() async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final dir = await Directory.systemTemp.createTemp('beecount-backfill-att-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => dir.path);
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    return dir;
  }

  void pushTxWithAttachment({
    required String txSyncId,
    required String fileName,
    required String cloudFileId,
    required String cloudSha256,
  }) {
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'transaction',
      entitySyncId: txSyncId,
      payload: {
        'type': 'expense',
        'amount': 18.5,
        'happenedAt': '2026-10-20T08:00:00Z',
        'attachments': [
          {
            'fileName': fileName,
            'cloudFileId': cloudFileId,
            'cloudSha256': cloudSha256,
          },
        ],
      },
    );
  }

  test('本账本总预算和分类预算多于远端且无待推变更时需要补登', () async {
    await addTotalAndCategory();
    final report = await engine.checkSyncHealth(ledgerId: 1);
    expect(report.unpushedChanges, 0);
    expect(report.ledgerBudgets.local, 2);
    expect(report.ledgerBudgets.remote, 0);
    expect(report.needsBackfill, isTrue);
    expect(report.hasDiff, isTrue);
  });

  test('本账本缺 ID 的预算和其他账本预算不会触发补登', () async {
    await addBudget(null, 300);
    await addBudget('', 350);
    await addBudget('b-other', 400, ledgerId: 2);
    final report = await engine.checkSyncHealth(ledgerId: 1);
    expect(report.ledgerBudgets.local, 0);
    expect(report.ledgerBudgets.remote, 0);
    expect(report.totalBudgets.local, 1);
    expect(report.totalBudgets.remote, 0);
    expect(report.needsBackfill, isFalse);
  });

  test('补登只修复本账本预算 ID，推送前后重复调用均不新增变更', () async {
    await addTotalAndCategory();
    await addBudget(null, 300);
    await addBudget('', 350);
    await addBudget('b-other', 400, ledgerId: 2);

    expect(await engine.backfillUntrackedEntities(ledgerId: 1), 4);
    final budgets =
        await (db.select(db.budgets)..where((b) => b.ledgerId.equals(1))).get();
    final ids = budgets.map((b) => b.syncId).toSet();
    expect(ids, hasLength(4));
    expect(ids, everyElement(isNotEmpty));
    expect(ids, containsAll(['b-total', 'b-category']));
    final changes = await budgetChanges();
    expect(changes.map((c) => c.entitySyncId), unorderedEquals(ids));
    for (final change in changes) {
      expect(change.ledgerId, 1);
      expect(change.action, 'create');
      expect(change.pushedAt, isNull);
      expect(budgets.singleWhere((b) => b.id == change.entityId).syncId,
          change.entitySyncId);
    }

    expect(await engine.backfillUntrackedEntities(ledgerId: 1), 0);
    expect(await budgetChanges(), hasLength(4));
    await tracker.markPushed(changes.map((c) => c.id).toList());
    expect(await engine.backfillUntrackedEntities(ledgerId: 1), 0);
    expect(await budgetChanges(), hasLength(4));
  });

  test('补登按落库时的角色检查，共享成员不补号、不入队，所有者可补登', () async {
    await addBudget('b-old', 1000);
    await addBudget(null, 300);
    final report = await engine.checkSyncHealth(ledgerId: 1);
    expect(report.needsBackfill, isTrue);
    expect(await engine.pullBeforeBackfill(ledgerId: 1), 0);
    for (final role in ['editor', 'viewer', 'owner']) {
      await (db.update(db.ledgers)..where((l) => l.id.equals(1))).write(
          LedgersCompanion(isShared: const Value(true), myRole: Value(role)));
      final refreshed = await engine.checkSyncHealth(ledgerId: 1);
      expect(refreshed.hasDiff, isTrue);
      expect(refreshed.needsBackfill, role == 'owner');
      expect(refreshed.needsBudgetBackfill, role == 'owner');
      expect(refreshed.needsGlobalBackfill, isFalse);
      // 旧报告仍可能允许补登，写入时必须重新检查角色。
      final count = await engine.backfillUntrackedEntities(
          ledgerId: 1,
          includeGlobalEntities: report.needsGlobalBackfill,
          includeBudgets: report.needsBudgetBackfill);
      expect(count, role == 'owner' ? 2 : 0);
      expect(await budgetChanges(), hasLength(count));
      final missing =
          await (db.select(db.budgets)..where((b) => b.syncId.isNull())).get();
      expect(missing, hasLength(role == 'owner' ? 0 : 1));
    }
  });

  test('补登和全量上传都不为同分类旧副本生成可能抢占生效金额的 ID', () async {
    final category = await db.into(db.categories).insert(
        CategoriesCompanion.insert(
            name: '餐饮', kind: 'expense', syncId: const Value('cat-food')));
    await addBudget(null, 100, categoryId: category);
    await addBudget('00000000-0000-4000-8000-000000000001', 200,
        categoryId: category);
    expect(
        await engine.backfillUntrackedEntities(
            ledgerId: 1, includeGlobalEntities: false),
        1);
    expect((await budgetChanges()).single.entitySyncId,
        '00000000-0000-4000-8000-000000000001');
    await engine.fullPush(ledgerId: 1);
    final snapshot =
        jsonDecode((await provider.storage.download(path: ledger1SyncId))!);
    expect((snapshot['budgets'] as List).single['amount'], 200);
    final local = await db.select(db.budgets).get();
    expect(local, hasLength(2));
    expect(local.singleWhere((b) => b.amount == 100).syncId, isNull);
  });

  test('补登前拉取远端删除，移除本地预算并通知账本刷新', () async {
    await addBudget('b-remote', 500);
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-remote',
      action: 'delete',
    );
    final events = <SyncEvent>[];
    final subscription = engine.events.listen(events.add);
    addTearDown(subscription.cancel);

    expect(await engine.pullBeforeBackfill(ledgerId: 1), 1);
    expect(await db.select(db.budgets).get(), isEmpty);
    final event = events.whereType<PullCompleted>().single;
    expect(event.ledgerId, ledger1SyncId);
    expect(event.applied, 1);
    expect(await engine.pullBeforeBackfill(ledgerId: 1), 0);
    expect(events.whereType<PullCompleted>(), hasLength(1));
  });

  test('版本阻塞时补登前拉取返回 null，普通拉取仍返回 0', () async {
    engine.versionGuard = () async => const CloudVersionCompatibility(
          status: CloudVersionMatchStatus.upgradeCloudRequired,
          appVersion: '4.1.0',
          serverVersion: '1.9.0',
          targetVersion: '1.10.0',
        );
    expect(await engine.pullBeforeBackfill(ledgerId: 1), isNull);
    expect(await engine.pull('1'), 0);
    expect(provider.pullCalls, isEmpty);
  });

  test('补登前整页应用失败返回 null，回滚同页预算删除且不推进游标', () async {
    await addBudget('b-remote', 500);
    final original = await db.select(db.budgets).getSingle();
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-remote',
      action: 'delete',
    );
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-invalid',
      payload: {'ledgerSyncId': ledger1SyncId, 'amount': 'invalid'},
    );

    expect(await engine.pullBeforeBackfill(ledgerId: 1), isNull);
    expect(await db.select(db.budgets).getSingle(), original);
    expect(await budgetChanges(), isEmpty);
    expect(await engine.appCursor.read(), 0);
    final errors = await engine.pullErrors.watchUnresolved().first;
    expect(errors.single.entitySyncId, 'b-invalid');
  });

  test('补登前拉取有变更时在发出刷新事件前下载附件，且后续重复下载跳过已有原图', () async {
    final tempDir = await useTempAttachmentsDir();
    final attBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);
    final attFile = File('${tempDir.path}/attachments/receipt-1.png');
    provider.downloadableAttachments['cloud-att-1'] = attBytes;

    await addBudget('b-remote', 500);
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-remote',
      action: 'delete',
    );
    pushTxWithAttachment(
      txSyncId: 'tx-att-1',
      fileName: 'receipt-1.png',
      cloudFileId: 'cloud-att-1',
      cloudSha256: 'sha-att-1',
    );

    bool? fileReadyOnEvent;
    final events = <SyncEvent>[];
    final subscription = engine.events.listen((event) {
      events.add(event);
      if (event is PullCompleted) {
        fileReadyOnEvent = attFile.existsSync();
      }
    });
    addTearDown(subscription.cancel);

    expect(await engine.pullBeforeBackfill(ledgerId: 1), 2);
    expect(await db.select(db.budgets).get(), isEmpty);
    expect(provider.downloadAttachmentCalls, ['cloud-att-1']);
    expect(attFile.existsSync(), isTrue);
    expect(attFile.readAsBytesSync(), attBytes);
    expect(fileReadyOnEvent, isTrue);
    final event = events.whereType<PullCompleted>().single;
    expect(event.ledgerId, ledger1SyncId);
    expect(event.applied, 2);

    // 后续若进入 sync() 再调 downloadAttachments，已有原图不会重复请求下载。
    expect(await engine.downloadAttachments(ledgerId: 1), 0);
    expect(provider.downloadAttachmentCalls, ['cloud-att-1']);
  });

  test('补登前多页拉取后页阻塞时仍下载前页交易附件并返回 null', () async {
    final tempDir = await useTempAttachmentsDir();
    final attBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 4, 5, 6]);
    final attFile = File('${tempDir.path}/attachments/page1-att.png');
    provider.downloadableAttachments['cloud-att-page1'] = attBytes;

    pushTxWithAttachment(
      txSyncId: 'tx-page1-att',
      fileName: 'page1-att.png',
      cloudFileId: 'cloud-att-page1',
      cloudSha256: 'sha-att-page1',
    );
    for (var i = 2; i <= 500; i++) {
      provider.pushFakeChange(
        ledgerId: ledger1SyncId,
        entityType: 'transaction',
        entitySyncId: 'tx-page1-$i',
        payload: {
          'type': 'expense',
          'amount': 1,
          'happenedAt': '2026-10-20T08:00:00Z',
        },
      );
    }
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-page2-invalid',
      payload: {'ledgerSyncId': ledger1SyncId, 'amount': 'invalid'},
    );

    final events = <SyncEvent>[];
    final subscription = engine.events.listen(events.add);
    addTearDown(subscription.cancel);

    expect(await engine.pullBeforeBackfill(ledgerId: 1), isNull);
    expect(provider.pullCalls, hasLength(2));
    expect(await engine.appCursor.read(), 500);
    expect(await db.select(db.transactions).get(), hasLength(500));
    expect(provider.downloadAttachmentCalls, ['cloud-att-page1']);
    expect(attFile.existsSync(), isTrue);
    expect(attFile.readAsBytesSync(), attBytes);
    final event = events.whereType<PullCompleted>().single;
    expect(event.ledgerId, ledger1SyncId);
    expect(event.applied, 500);
    final errors = await engine.pullErrors.watchUnresolved().first;
    expect(errors.single.entitySyncId, 'b-page2-invalid');
  });

  test('补登前附件下载失败仅记日志，不阻塞拉取返回与后续补登记', () async {
    final tempDir = await useTempAttachmentsDir();
    final attFile = File('${tempDir.path}/attachments/missing.png');
    await addBudget('b-local-only', 600);
    pushTxWithAttachment(
      txSyncId: 'tx-att-missing',
      fileName: 'missing.png',
      cloudFileId: 'cloud-att-missing',
      cloudSha256: 'sha-att-missing',
    );

    final events = <SyncEvent>[];
    final subscription = engine.events.listen(events.add);
    addTearDown(subscription.cancel);

    expect(await engine.pullBeforeBackfill(ledgerId: 1), 1);
    expect(provider.downloadAttachmentCalls, isNotEmpty);
    expect(attFile.existsSync(), isFalse);
    expect(events.whereType<PullCompleted>().single.applied, 1);
    expect(
      await engine.backfillUntrackedEntities(
        ledgerId: 1,
        includeGlobalEntities: false,
        includeBudgets: true,
      ),
      1,
    );
    expect((await budgetChanges()).single.entitySyncId, 'b-local-only');
  });

  test('仅补登预算不登记用户级实体，默认补登也跳过已拉取的用户级实体', () async {
    final ids = {
      'account': await db.into(db.accounts).insert(AccountsCompanion.insert(
          ledgerId: 1, name: '现金', syncId: const Value('account-1'))),
      'category': await db.into(db.categories).insert(
          CategoriesCompanion.insert(
              name: '餐饮', kind: 'expense', syncId: const Value('category-1'))),
      'tag': await db.into(db.tags).insert(
          TagsCompanion.insert(name: '早餐', syncId: const Value('tag-1'))),
    };
    await addBudget('b-total', 1000);
    final count = await engine.backfillUntrackedEntities(
      ledgerId: 1,
      includeGlobalEntities: false,
      includeBudgets: true,
    );
    expect(count, 1);
    expect(
        (await db.select(db.localChanges).getSingle()).entitySyncId, 'b-total');

    for (final entry in ids.entries) {
      await tracker.recordPulledFromServer(
        entityType: entry.key,
        entityId: entry.value,
        entitySyncId: '${entry.key}-1',
        ledgerId: 0,
      );
    }
    final markers = await (db.select(db.localChanges)
          ..where((c) => c.ledgerId.equals(0)))
        .get();
    expect(markers, hasLength(3));
    expect(markers.map((c) => c.pushedAt), everyElement(isNotNull));
    expect(await engine.backfillUntrackedEntities(ledgerId: 1), 0);
    expect(await db.select(db.localChanges).get(), hasLength(4));
  });

  test('已拉取的预算在对端删除后不会被补登并推回复活', () async {
    provider.pushFakeLedgerSnapshot(ledgerId: ledger1SyncId);
    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-remote',
      payload: {'ledgerSyncId': ledger1SyncId, 'amount': 500},
    );
    expect(await engine.pull('1'), 1);
    final marker = (await budgetChanges()).single;
    expect(marker.entitySyncId, 'b-remote');
    expect(marker.entityId, (await db.select(db.budgets).getSingle()).id);
    expect(marker.ledgerId, 1);
    expect(marker.pushedAt, isNotNull);

    provider.pushFakeChange(
      ledgerId: ledger1SyncId,
      entityType: 'budget',
      entitySyncId: 'b-remote',
      action: 'delete',
    );
    expect((await engine.checkSyncHealth(ledgerId: 1)).needsBackfill, isTrue);
    expect(await engine.backfillUntrackedEntities(ledgerId: 1), 0);
    expect(await budgetChanges(), [marker]);
    final result = await engine.sync(ledgerId: '1');
    expect(result.hasError, isFalse, reason: result.error);
    expect(
        provider.pushedBatches
            .expand((batch) => batch)
            .map((c) => c['entity_sync_id']),
        isNot(contains('b-remote')));
    expect(await db.select(db.budgets).get(), isEmpty);
  });

  test('v6 整本快照与个体推送共用预算 ID，正式水合还原分类外键且不影响其他账本', () async {
    final categoryId = await addTotalAndCategory(categorySyncId: 'cat-food');
    await addBudget(null, 300);
    await addBudget('', 350);
    await addBudget('b-other', 400, ledgerId: 2);
    final other = await (db.select(db.budgets)
          ..where((b) => b.ledgerId.equals(2)))
        .getSingle();

    await engine.fullPush(ledgerId: 1);
    final data = await provider.storage.download(path: ledger1SyncId);
    final snapshot = jsonDecode(data!) as Map<String, dynamic>;
    expect(snapshot['version'], 6);
    expect(snapshot.containsKey('ledgerSyncId'), isFalse);
    final items = (snapshot['budgets'] as List).cast<Map<String, dynamic>>();
    final rows =
        await (db.select(db.budgets)..where((b) => b.ledgerId.equals(1))).get();
    final ids = {for (final b in rows) b.amount: b.syncId};
    expect(ids.values.toSet(), hasLength(4));
    expect(ids.values, everyElement(isNotEmpty));
    expect(ids[1000], 'b-total');
    expect(ids[200], 'b-category');
    expect(items.map((item) => item['amount']), [1000, 200, 300, 350]);
    for (final item in items) {
      final isCategory = item['amount'] == 200;
      expect(item['syncId'], ids[item['amount']]);
      expect(item['ledgerSyncId'], ledger1SyncId);
      expect(item['type'], isCategory ? 'category' : 'total');
      expect(item.containsKey('categoryId'), isCategory);
      if (isCategory) expect(item['categoryId'], 'cat-food');
      expect(item['period'], 'weekly');
      expect(item['startDay'], 3);
      expect(item['enabled'], isFalse);
    }
    final pushed = provider.pushedBatches
        .expand((batch) => batch)
        .where((c) => c['entity_type'] == 'budget');
    expect(pushed.map((c) => c['payload']), unorderedEquals(items));
    for (final change in pushed) {
      expect(change['entity_sync_id'], ids[change['payload']['amount']]);
    }

    await (db.delete(db.budgets)..where((b) => b.ledgerId.equals(1))).go();
    await provider.storage.upload(
        path: ledger1SyncId,
        data: jsonEncode({
          'ledgerSyncId': ledger1SyncId,
          'count': 0,
          'items': [],
          'categories': snapshot['categories'],
          'budgets': items,
        }));
    expect(await engine.hydrateLedgerFromServer(ledger1SyncId), 4);
    final restored = await db.select(db.budgets).get();
    expect(restored.where((b) => b.ledgerId == 2), [other]);
    final local = restored.where((b) => b.ledgerId == 1);
    expect(local.map((b) => b.syncId), unorderedEquals(ids.values));
    for (final b in local) {
      expect(b.syncId, ids[b.amount]);
      expect(b.categoryId, b.type == 'category' ? categoryId : null);
      expect(b.type, b.amount == 200 ? 'category' : 'total');
      expect(b.period, 'weekly');
      expect(b.startDay, 3);
      expect(b.enabled, isFalse);
    }
  });
}
