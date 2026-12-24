import 'dart:convert';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/entity_serializer.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers/credit_card_statement_providers.dart';
import 'package:beecount/utils/credit_card_statement.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

class _FlakyPushProvider extends FakeBeeCountCloudProvider {
  int failPushCount = 0;

  @override
  Future<BeeCountCloudPushResult> pushChanges({
    required List<Map<String, dynamic>> changes,
  }) async {
    if (failPushCount > 0) {
      failPushCount--;
      throw CloudStorageException('network unavailable');
    }
    return super.pushChanges(changes: changes);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late _FlakyPushProvider provider;
  late SyncEngine engine;
  late int ledgerId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    provider = _FlakyPushProvider();
    engine = SyncEngine(
      db: db,
      repo: repo,
      changeTracker: tracker,
      provider: provider,
    );
    ledgerId = await db.into(db.ledgers).insert(
          LedgersCompanion.insert(
            name: '测试账本',
            syncId: const Value('ledger-bdr-1'),
          ),
        );
  });

  tearDown(() async {
    await engine.dispose();
    await db.close();
  });

  group('EntitySerializer.serializeAccount billingDayRule 契约', () {
    Account makeAccount({required String type}) => Account(
          id: 1,
          ledgerId: ledgerId,
          name: '测试卡',
          type: type,
          currency: 'CNY',
          initialBalance: 0,
          sortOrder: 0,
          billingDay: 5,
          paymentDueDay: 23,
          syncId: 'acc-1',
          hidden: false,
          excludeFromTotal: false,
        );

    test('信用卡传入合法枚举时写入 billingDayRule，null/非法值或非信用卡省略', () {
      final cc = makeAccount(type: 'credit_card');
      expect(
        EntitySerializer.serializeAccount(cc, billingDayRule: 'current_cycle')
            ['billingDayRule'],
        'current_cycle',
      );
      expect(
        EntitySerializer.serializeAccount(cc, billingDayRule: 'next_cycle')
            ['billingDayRule'],
        'next_cycle',
      );
      expect(
        EntitySerializer.serializeAccount(cc).containsKey('billingDayRule'),
        isFalse,
      );
      expect(
        EntitySerializer.serializeAccount(cc, billingDayRule: 'bogus_mode')
            .containsKey('billingDayRule'),
        isFalse,
      );

      final bank = makeAccount(type: 'bank_card');
      expect(
        EntitySerializer.serializeAccount(
          bank,
          billingDayRule: 'current_cycle',
        ).containsKey('billingDayRule'),
        isFalse,
      );
    });
  });

  group('多账户维度上传（增量 push 与全量 snapshot）', () {
    test('按账户维度独立读取并上传 billingDayRule，反向切换不串卡', () async {
      final cardA = await repo.createAccount(
        ledgerId: ledgerId,
        name: '招行白金',
        type: 'credit_card',
        billingDay: 5,
        paymentDueDay: 23,
        syncId: 'cc-a',
      );
      final cardB = await repo.createAccount(
        ledgerId: ledgerId,
        name: '交行标准',
        type: 'credit_card',
        billingDay: 10,
        paymentDueDay: 28,
        syncId: 'cc-b',
      );
      final cardUnset = await repo.createAccount(
        ledgerId: ledgerId,
        name: '未配规则卡',
        type: 'credit_card',
        billingDay: 15,
        paymentDueDay: 5,
        syncId: 'cc-unset',
      );
      await repo.createAccount(
        ledgerId: ledgerId,
        name: '储蓄卡',
        type: 'bank_card',
        syncId: 'bank-d',
      );

      await CreditCardBillingRuleStore.save(
        cardA,
        CreditBillingDayRule.currentCycle,
      );
      await CreditCardBillingRuleStore.save(
        cardB,
        CreditBillingDayRule.nextCycle,
      );
      expect(await CreditCardBillingRuleStore.loadStored(cardUnset), isNull);

      await engine.pushUserGlobalEntities();

      final pushedAccounts = <String, Map<String, dynamic>>{
        for (final c in provider.pushedBatches.expand((b) => b))
          if (c['entity_type'] == 'account')
            c['entity_sync_id'] as String:
                Map<String, dynamic>.from(c['payload'] as Map),
      };
      expect(pushedAccounts['cc-a']!['billingDayRule'], 'current_cycle');
      expect(pushedAccounts['cc-b']!['billingDayRule'], 'next_cycle');
      expect(pushedAccounts['cc-unset']!.containsKey('billingDayRule'), isFalse);
      expect(pushedAccounts['bank-d']!.containsKey('billingDayRule'), isFalse);

      // 反向切换 cardA 为 next_cycle 并触发更新同步，cardB 保持不变
      provider.pushedBatches.clear();
      await CreditCardBillingRuleStore.save(
        cardA,
        CreditBillingDayRule.nextCycle,
      );
      await repo.updateAccount(cardA, name: '招行白金');
      await engine.pushUserGlobalEntities();

      final updateChanges = provider.pushedBatches
          .expand((b) => b)
          .where((c) => c['entity_sync_id'] == 'cc-a')
          .toList();
      expect(updateChanges, hasLength(1));
      expect(updateChanges.single['payload']['billingDayRule'], 'next_cycle');
      expect(
        await CreditCardBillingRuleStore.loadStored(cardB),
        CreditBillingDayRule.nextCycle,
      );
    });

    test('fullPush 全量 snapshot 批量导出各卡独立 billingDayRule', () async {
      final cardA = await repo.createAccount(
        ledgerId: ledgerId,
        name: '招行白金',
        type: 'credit_card',
        billingDay: 5,
        paymentDueDay: 23,
        syncId: 'snap-cc-a',
      );
      final cardB = await repo.createAccount(
        ledgerId: ledgerId,
        name: '广发卡',
        type: 'credit_card',
        billingDay: 8,
        paymentDueDay: 26,
        syncId: 'snap-cc-b',
      );
      await CreditCardBillingRuleStore.save(
        cardA,
        CreditBillingDayRule.currentCycle,
      );
      expect(await CreditCardBillingRuleStore.loadStored(cardB), isNull);

      await engine.fullPush(ledgerId: ledgerId);

      final raw = await provider.storage.download(path: 'ledger-bdr-1');
      expect(raw, isNotNull);
      final snapshot = jsonDecode(raw!) as Map<String, dynamic>;
      final accounts = (snapshot['accounts'] as List)
          .cast<Map<String, dynamic>>();
      final byId = {for (final a in accounts) a['syncId'] as String: a};

      expect(byId['snap-cc-a']!['billingDayRule'], 'current_cycle');
      expect(byId['snap-cc-b']!.containsKey('billingDayRule'), isFalse);
    });
  });

  group('远端拉取 apply 与缺键保护', () {
    test('pull upsert 写入偏好、缺键 partial update 保留本地、显式 null 与删卡清理', () async {
      // 1. 远端推送带 billingDayRule=current_cycle 的新信用卡
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'remote-cc-1',
        ledgerId: 'ledger-bdr-1',
        updatedByDeviceId: 'web-console',
        payload: {
          'syncId': 'remote-cc-1',
          'name': '云端招行卡',
          'type': 'credit_card',
          'currency': 'CNY',
          'billingDay': 5,
          'paymentDueDay': 23,
          'billingDayRule': 'current_cycle',
        },
      );
      await engine.pull('$ledgerId');

      final local = await (db.select(db.accounts)
            ..where((a) => a.syncId.equals('remote-cc-1')))
          .getSingle();
      expect(
        await CreditCardBillingRuleStore.loadStored(local.id),
        CreditBillingDayRule.currentCycle,
      );

      // 2. 旧客户端 partial update（只改名、不含 billingDayRule 键）必须保留本地 current_cycle
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'remote-cc-1',
        ledgerId: 'ledger-bdr-1',
        updatedByDeviceId: 'legacy-phone',
        payload: {
          'syncId': 'remote-cc-1',
          'name': '云端招行白金卡',
          'type': 'credit_card',
          'currency': 'CNY',
          'billingDay': 5,
          'paymentDueDay': 23,
        },
      );
      await engine.pull('$ledgerId');
      expect(
        await CreditCardBillingRuleStore.loadStored(local.id),
        CreditBillingDayRule.currentCycle,
      );

      // 3. 远端显式切换为 next_cycle
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'remote-cc-1',
        ledgerId: 'ledger-bdr-1',
        updatedByDeviceId: 'web-console',
        payload: {
          'syncId': 'remote-cc-1',
          'name': '云端招行白金卡',
          'type': 'credit_card',
          'currency': 'CNY',
          'billingDay': 5,
          'paymentDueDay': 23,
          'billingDayRule': 'next_cycle',
        },
      );
      await engine.pull('$ledgerId');
      expect(
        await CreditCardBillingRuleStore.loadStored(local.id),
        CreditBillingDayRule.nextCycle,
      );

      // 4. 远端显式传 null 清空偏好
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'remote-cc-1',
        ledgerId: 'ledger-bdr-1',
        updatedByDeviceId: 'web-console',
        payload: {
          'syncId': 'remote-cc-1',
          'name': '云端招行白金卡',
          'type': 'credit_card',
          'currency': 'CNY',
          'billingDay': 5,
          'paymentDueDay': 23,
          'billingDayRule': null,
        },
      );
      await engine.pull('$ledgerId');
      expect(await CreditCardBillingRuleStore.loadStored(local.id), isNull);

      // 5. 再次设置后远端删除该账户 → 清理本地 SharedPreferences
      await CreditCardBillingRuleStore.save(
        local.id,
        CreditBillingDayRule.currentCycle,
      );
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'remote-cc-1',
        ledgerId: 'ledger-bdr-1',
        action: 'delete',
        updatedByDeviceId: 'web-console',
        payload: null,
      );
      await engine.pull('$ledgerId');
      expect(await CreditCardBillingRuleStore.loadStored(local.id), isNull);
    });

    test('远端将信用卡改为非信用卡类型时清理本地 billingDayRule', () async {
      final id = await repo.createAccount(
        ledgerId: ledgerId,
        name: '转换卡',
        type: 'credit_card',
        billingDay: 5,
        paymentDueDay: 23,
        syncId: 'cc-convert',
      );
      await CreditCardBillingRuleStore.save(
        id,
        CreditBillingDayRule.currentCycle,
      );
      await engine.pushUserGlobalEntities();

      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'cc-convert',
        ledgerId: 'ledger-bdr-1',
        updatedByDeviceId: 'web-console',
        payload: {
          'syncId': 'cc-convert',
          'name': '转换卡',
          'type': 'bank_card',
          'currency': 'CNY',
        },
      );
      await engine.pull('$ledgerId');
      expect(await CreditCardBillingRuleStore.loadStored(id), isNull);
    });
  });

  group('失败路径与周期兜底重试', () {
    test('首次即时上传失败时保留未推记录，后续同步周期重传携带 billingDayRule', () async {
      final cardId = await repo.createAccount(
        ledgerId: ledgerId,
        name: '容错卡',
        type: 'credit_card',
        billingDay: 5,
        paymentDueDay: 23,
        syncId: 'cc-retry',
      );
      await CreditCardBillingRuleStore.save(
        cardId,
        CreditBillingDayRule.currentCycle,
      );

      // 模拟首次即时上传网络失败
      provider.failPushCount = 1;
      await expectLater(
        engine.pushUserGlobalEntities(),
        throwsA(isA<CloudStorageException>()),
      );

      final unpushed = await tracker.getUnpushedChangesForLedger(0);
      expect(
        unpushed.any((c) => c.entitySyncId == 'cc-retry'),
        isTrue,
      );

      // 下一同步周期网络恢复 → 成功补传
      final pushed = await engine.pushUserGlobalEntities();
      expect(pushed, greaterThanOrEqualTo(1));
      final delivered = provider.pushedBatches
          .expand((b) => b)
          .where((c) => c['entity_sync_id'] == 'cc-retry')
          .toList();
      expect(delivered, hasLength(1));
      expect(delivered.single['payload']['billingDayRule'], 'current_cycle');
      expect(await tracker.getUnpushedChangesForLedger(0), isEmpty);
    });
  });
}
