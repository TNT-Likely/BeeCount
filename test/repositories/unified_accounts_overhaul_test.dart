// 统一账户体系大改造（Iter 1）数据层 / 同步 / 共享账本 / AI 匹配综合单测：
// 1. 全 14 类账户统一流水余额、每日余额曲线、单 SQL GROUP BY 批量查询（零 N+1）
// 2. 贷款溢缴（balance > 0）按正资产计入，不冲抵其他负债
// 3. setAccountBalance（excludeFromStats/Budget、外币、自定义分类、默认 balance 图标、本地化清洁备注）
//    及 resolveDefaultReconcileLedgerId 4 级安全优先级
// 4. 账户写入与 local_changes 同事务原子性（含 updateAccountValuation）
// 5. v40 迁移平滑升级：纯本地自动校准 vs Cloud 多设备 LegacyValuationNotices & 跨端自动消散
// 6. SharedLedgerPickerFilter 屏蔽 Owner hidden / excludeFromTotal 私人资产户，保留历史回显
// 7. BillCreationService 日常消费分层模糊匹配 vs 转账全账户与关键词映射
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:beecount/utils/account_type_utils.dart';
import 'package:beecount/utils/shared_ledger_picker_filter.dart';

import '../cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

class _SharedResourcesFakeProvider extends FakeBeeCountCloudProvider {
  BeeCountCloudSharedResources? nextSharedResources;

  @override
  Future<BeeCountCloudSharedResources> fetchSharedResources({
    required String ledgerId,
  }) async {
    return nextSharedResources ??
        const BeeCountCloudSharedResources(
          ownerUserId: 'owner-1',
          categories: [],
          accounts: [],
          tags: [],
        );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
  });

  tearDown(() async => db.close());

  group('全 14 类账户统一流水余额与单 SQL 批量聚合', () {
    test('所有 14 种账户类型均按 initialBalance + 交易与转账实时计算余额', () async {
      final personalLid = await repo.createLedger(name: '个人账本');
      final ownedSharedLid = await db.into(db.ledgers).insert(
            LedgersCompanion.insert(
              name: '我创建的共享账本',
              isShared: const Value(true),
              myRole: const Value('owner'),
            ),
          );
      final joinedEditorLid = await db.into(db.ledgers).insert(
            LedgersCompanion.insert(
              name: '加入的共享账本',
              isShared: const Value(true),
              myRole: const Value('editor'),
            ),
          );

      final fundingId = await repo.createAccount(
        ledgerId: personalLid,
        name: '资金来源',
        type: 'bank_card',
        initialBalance: 100000,
      );

      final idsByType = <String, int>{};
      for (final type in accountTypeOrder) {
        final id = await repo.createAccount(
          ledgerId: personalLid,
          name: '账户_$type',
          type: type,
          initialBalance: type == 'loan' ? -5000 : 1000,
        );
        idsByType[type] = id;

        // 个人账本：收入 +200，支出 -50，转入 +300，转出 -40（净变动 +410）
        await repo.addTransaction(
          ledgerId: personalLid,
          type: 'income',
          amount: 200,
          accountId: id,
          happenedAt: DateTime(2026, 6, 1),
        );
        await repo.addTransaction(
          ledgerId: personalLid,
          type: 'expense',
          amount: 50,
          accountId: id,
          happenedAt: DateTime(2026, 6, 2),
        );
        await repo.addTransaction(
          ledgerId: personalLid,
          type: 'transfer',
          amount: 300,
          accountId: fundingId,
          toAccountId: id,
          happenedAt: DateTime(2026, 6, 3),
        );
        await repo.addTransaction(
          ledgerId: personalLid,
          type: 'transfer',
          amount: 40,
          accountId: id,
          toAccountId: fundingId,
          happenedAt: DateTime(2026, 6, 4),
        );
        // 自转账净变动应为 0
        await repo.addTransaction(
          ledgerId: personalLid,
          type: 'transfer',
          amount: 99,
          accountId: id,
          toAccountId: id,
          happenedAt: DateTime(2026, 6, 4),
        );
        // 自己 Own 的共享账本：计入 (+10)
        await repo.addTransaction(
          ledgerId: ownedSharedLid,
          type: 'income',
          amount: 10,
          accountId: id,
          happenedAt: DateTime(2026, 6, 5),
        );
        // 加入的他人共享账本（Editor）：必须排除（不得计入 +9999）
        await repo.addTransaction(
          ledgerId: joinedEditorLid,
          type: 'income',
          amount: 9999,
          accountId: id,
          happenedAt: DateTime(2026, 6, 6),
        );
      }

      expect(accountTypeOrder.length, 14);
      final batchAll = await repo.getAccountBalancesBatch();
      final allStats = await repo.getAllAccountStats();

      for (final type in accountTypeOrder) {
        final id = idsByType[type]!;
        final expected = (type == 'loan' ? -5000.0 : 1000.0) + 420.0;
        expect(await repo.getAccountBalance(id), expected, reason: type);
        expect(await repo.getAccountGlobalBalance(id), expected, reason: type);
        expect(batchAll[id], expected, reason: type);
        expect(allStats[id]!.balance, expected, reason: type);
        expect(allStats[id]!.income, 210.0, reason: type);
        expect(allStats[id]!.expense, 50.0, reason: type);
      }

      // 子集查询 & 空集合查询
      final subset = await repo.getAccountBalancesBatch(
        accountIds: [idsByType['investment']!, idsByType['loan']!],
      );
      expect(subset.keys.toSet(), {idsByType['investment'], idsByType['loan']});
      expect(subset[idsByType['investment']], 1420.0);
      expect(subset[idsByType['loan']], -4580.0);
      expect(await repo.getAccountBalancesBatch(accountIds: const []), isEmpty);

      // 原估值类型（investment / loan）的每日余额趋势必须实时反映流水变动
      final investDaily = await repo.getAccountDailyBalances(
        idsByType['investment']!,
        startDate: DateTime(2026, 5, 31),
        endDate: DateTime(2026, 6, 5),
      );
      expect(investDaily.first.balance, 1000.0);
      expect(investDaily.last.balance, 1420.0);
    });

    test('getAllAccountStats 遵守 excludeFromStats（余额计入，收支统计排除）', () async {
      final lid = await repo.createLedger(name: 'L');
      final accId = await repo.createAccount(
        ledgerId: lid,
        name: '股票户',
        type: 'investment',
        initialBalance: 10000,
      );
      await repo.addTransaction(
        ledgerId: lid,
        type: 'income',
        amount: 3200,
        accountId: accId,
        excludeFromStats: true,
        happenedAt: DateTime(2026, 6, 1),
      );
      await repo.addTransaction(
        ledgerId: lid,
        type: 'income',
        amount: 500,
        accountId: accId,
        excludeFromStats: false,
        happenedAt: DateTime(2026, 6, 2),
      );

      final allStats = await repo.getAllAccountStats();
      final singleStats = await repo.getAccountStats(accId);
      expect(allStats[accId], singleStats);
      expect(allStats[accId]!.balance, 13700.0);
      expect(allStats[accId]!.income, 500.0);
      expect(allStats[accId]!.expense, 0.0);
    });
  });

  group('负债溢缴对称口径（credit_card & loan）', () {
    test('loan 正余额（超额还本）按正资产计入，不冲抵其他负债', () async {
      final lid = await repo.createLedger(name: 'L');
      final bankId = await repo.createAccount(
        ledgerId: lid,
        name: '工资卡',
        type: 'bank_card',
        initialBalance: 10000,
      );
      final overpaidLoanId = await repo.createAccount(
        ledgerId: lid,
        name: '车贷',
        type: 'loan',
        initialBalance: -1000,
      );
      await repo.createAccount(
        ledgerId: lid,
        name: '房贷',
        type: 'loan',
        initialBalance: -5000,
      );
      // 工资卡向车贷超额还款 1300 → 车贷余额 +300，工资卡余额 8700
      await repo.addTransaction(
        ledgerId: lid,
        type: 'transfer',
        amount: 1300,
        accountId: bankId,
        toAccountId: overpaidLoanId,
        happenedAt: DateTime(2026, 6, 1),
      );

      expect(await repo.getAccountBalance(overpaidLoanId), 300.0);

      final net = await repo.getNetWorthBreakdown();
      expect(net.totalAssets, 9000.0); // 8700 + 300
      expect(net.totalLiabilities, -5000.0); // 房贷不被车贷溢缴冲抵
      expect(net.netWorth, 4000.0);

      final byCurrency = await repo.getNetWorthBreakdownByCurrency();
      expect(byCurrency['CNY']!.totalAssets, 9000.0);
      expect(byCurrency['CNY']!.totalLiabilities, -5000.0);

      final composition = await repo.getAssetCompositionByType();
      final byType = {for (final e in composition) e.type: e.totalBalance};
      expect(byType['bank_card'], 8700.0);
      expect(byType['loan_overpayment'], 300.0);
      expect(byType.containsKey('loan'), isFalse);

      final trend = await repo.getNetWorthTrendSeries(
        startDate: DateTime(2026, 6, 1),
        endDate: DateTime(2026, 6, 1),
        ratesToBase: {'CNY': 1.0},
      );
      expect(trend.single.assets, 9000.0);
      expect(trend.single.liabilities, -5000.0);
      expect(trend.single.net, 4000.0);
    });
  });

  group('setAccountBalance 与 resolveDefaultReconcileLedgerId', () {
    test('更新市值支持 excludeFromStats/Budget、外币、默认 balance 图标与清洁本地化备注',
        () async {
      final cnyLedgerId = await repo.createLedger(name: '人民币账本', currency: 'CNY');
      final usdStockId = await repo.createAccount(
        ledgerId: cnyLedgerId,
        name: '美股账户',
        type: 'investment',
        currency: 'USD',
        initialBalance: 50000.0,
      );

      // 写入一点浮点噪声让当前余额成为 50000.00000000001
      final result = await repo.setAccountBalance(
        ledgerId: cnyLedgerId,
        accountId: usdStockId,
        targetBalance: 53200.00000000001,
        createBalanceAdjustment: true,
        excludeFromStats: true,
        excludeFromBudget: true,
      );

      expect(result.transactionId, isNotNull);
      final tx = (await repo.getTransactionById(result.transactionId!))!;
      expect(tx.type, 'income');
      expect(tx.currencyCode, 'USD');
      expect(tx.excludeFromStats, isTrue);
      expect(tx.excludeFromBudget, isTrue);
      expect(tx.note, isNot(contains('00000000')));
      expect(tx.note, contains('50,000'));
      expect(tx.note, contains('53,200'));

      final settlementCat = (await repo.getCategoryById(tx.categoryId!))!;
      expect(settlementCat.name, '平账');
      expect(settlementCat.icon, 'balance');

      // 余额更新但统计收入保持 0
      expect(await repo.getAccountBalance(usdStockId), closeTo(53200.0, 1e-6));
      expect((await repo.getAccountStats(usdStockId)).income, 0.0);
    });

    test('支持自定义 categoryId 而不创建平账分类', () async {
      final lid = await repo.createLedger(name: 'L');
      final investId = await repo.createAccount(
        ledgerId: lid,
        name: '基金',
        type: 'investment',
        initialBalance: 1000,
      );
      final customCatId = await repo.createCategory(
        name: '投资收益',
        kind: 'income',
        icon: 'trending_up',
      );

      final res = await repo.setAccountBalance(
        ledgerId: lid,
        accountId: investId,
        targetBalance: 1350,
        createBalanceAdjustment: true,
        categoryId: customCatId,
        excludeFromStats: false,
        excludeFromBudget: true,
      );
      final tx = (await repo.getTransactionById(res.transactionId!))!;
      expect(tx.categoryId, customCatId);
      expect(tx.excludeFromStats, isFalse);
      expect(tx.excludeFromBudget, isTrue);
      final allCats = await repo.getAllCategories();
      expect(allCats.where((c) => c.name == '平账'), isEmpty);
    });

    test('resolveDefaultReconcileLedgerId 4 级优先级与共享账本隔离', () async {
      final personal1 = await repo.createLedger(name: '个人1');
      final personal2 = await repo.createLedger(name: '个人2');
      final ownedShared = await db.into(db.ledgers).insert(
            LedgersCompanion.insert(
              name: '家庭共享',
              isShared: const Value(true),
              myRole: const Value('owner'),
            ),
          );
      final editorShared = await db.into(db.ledgers).insert(
            LedgersCompanion.insert(
              name: '他人共享',
              isShared: const Value(true),
              myRole: const Value('editor'),
            ),
          );
      final stockId = await repo.createAccount(
        ledgerId: personal1,
        name: '股票',
        type: 'investment',
      );

      // 优先级 1：当前账本本身是个人非共享账本
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: personal2,
        ),
        personal2,
      );

      // 优先级 3：当前为共享账本（Owner 或 Editor）且账户无个人流水 → 选首个个人账本
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: ownedShared,
        ),
        personal1,
      );
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: editorShared,
        ),
        personal1,
      );

      // 优先级 2：该账户在 personal2 有更近的交易 → 优先 personal2
      await repo.addTransaction(
        ledgerId: personal1,
        type: 'income',
        amount: 100,
        accountId: stockId,
        happenedAt: DateTime(2026, 6, 1),
      );
      await repo.addTransaction(
        ledgerId: personal2,
        type: 'transfer',
        amount: 200,
        accountId: null,
        toAccountId: stockId,
        happenedAt: DateTime(2026, 6, 10),
      );
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: ownedShared,
        ),
        personal2,
      );
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: editorShared,
        ),
        personal2,
      );

      // 优先级 4：无任何个人账本时，仅回退到自己 Own 的共享账本，绝不选 Editor 账本
      await (db.delete(db.ledgers)
            ..where((l) => l.id.isIn([personal1, personal2])))
          .go();
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: editorShared,
        ),
        ownedShared,
      );

      // 仅剩他人 Editor 共享账本时返回 null
      await (db.delete(db.ledgers)..where((l) => l.id.equals(ownedShared))).go();
      expect(
        await repo.resolveDefaultReconcileLedgerId(
          accountId: stockId,
          preferredLedgerId: editorShared,
        ),
        isNull,
      );
    });
  });

  group('账户写入与 local_changes 同事务原子性', () {
    test('createAccount / updateAccount / deleteAccount 在 outbox 失败时回滚',
        () async {
      final lid = await repo.createLedger(name: 'L');
      final existingId = await repo.createAccount(
        ledgerId: lid,
        name: '稳定账户',
        initialBalance: 100,
      );

      await db.customStatement(
        "CREATE TRIGGER fail_outbox BEFORE INSERT ON local_changes "
        "BEGIN SELECT RAISE(ABORT, 'outbox rejected'); END",
      );

      await expectLater(
        repo.createAccount(ledgerId: lid, name: '应回滚的新账户'),
        throwsA(anything),
      );
      expect(
        (await repo.getAllAccounts()).where((a) => a.name == '应回滚的新账户'),
        isEmpty,
      );

      await expectLater(
        repo.updateAccount(existingId, name: '不应生效', excludeFromTotal: true),
        throwsA(anything),
      );
      final afterUpdateFail = (await repo.getAccount(existingId))!;
      expect(afterUpdateFail.name, '稳定账户');
      expect(afterUpdateFail.excludeFromTotal, isFalse);

      await expectLater(
        repo.deleteAccount(existingId),
        throwsA(anything),
      );
      expect(await repo.getAccount(existingId), isNotNull);
    });
  });

  group('v40 迁移平滑升级与 LegacyValuationNotices', () {
    Future<File> buildV39Database({required bool withCloudSync}) async {
      final dir = await Directory.systemTemp.createTemp('beecount-v40-mig-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/v39.sqlite');

      final setupDb = BeeDatabase.forTesting(NativeDatabase(file));
      final setupRepo = LocalRepository(setupDb);
      final lid = await setupRepo.createLedger(name: '个人');
      final investId = await setupRepo.createAccount(
        ledgerId: lid,
        name: '股票旧估值',
        type: 'investment',
        initialBalance: 10000,
        syncId: 'sync-invest-v39',
      );
      final loanId = await setupRepo.createAccount(
        ledgerId: lid,
        name: '房贷旧估值',
        type: 'loan',
        initialBalance: -50000,
        syncId: 'sync-loan-v39',
      );
      final bankId = await setupRepo.createAccount(
        ledgerId: lid,
        name: '银行卡',
        type: 'bank_card',
        initialBalance: 20000,
      );
      // 模拟 #693：旧版本估值账户下曾存在历史流水（股票转入 +2000，房贷还本 +3000）
      await setupRepo.addTransaction(
        ledgerId: lid,
        type: 'transfer',
        amount: 2000,
        accountId: bankId,
        toAccountId: investId,
        happenedAt: DateTime(2026, 5, 1),
      );
      await setupRepo.addTransaction(
        ledgerId: lid,
        type: 'transfer',
        amount: 3000,
        accountId: bankId,
        toAccountId: loanId,
        happenedAt: DateTime(2026, 5, 2),
      );

      if (withCloudSync) {
        await setupDb.into(setupDb.syncState).insert(
              SyncStateCompanion.insert(
                deviceId: 'dev-a',
                serverCursor: const Value(42),
              ),
            );
      }

      // 将库回退到 v39 结构，准备触发真实的 onUpgrade(from=39, to=40)
      await setupDb.customStatement('DROP TABLE legacy_valuation_notices;');
      await setupDb
          .customStatement('ALTER TABLE accounts DROP COLUMN exclude_from_total;');
      await setupDb.customStatement(
          'ALTER TABLE shared_ledger_accounts DROP COLUMN hidden;');
      await setupDb.customStatement(
          'ALTER TABLE shared_ledger_accounts DROP COLUMN exclude_from_total;');
      await setupDb.customStatement('PRAGMA user_version = 39;');
      await setupDb.close();
      return file;
    }

    test('纯本地环境升级到 v40：自动反推平滑 initialBalance，余额零跳变且不生成待确认条',
        () async {
      final file = await buildV39Database(withCloudSync: false);
      final upgradedDb = BeeDatabase.forTesting(NativeDatabase(file));
      addTearDown(upgradedDb.close);
      final upgradedRepo = LocalRepository(upgradedDb);

      final accounts = {
        for (final a in await upgradedRepo.getAllAccounts()) a.name: a,
      };
      final invest = accounts['股票旧估值']!;
      final loan = accounts['房贷旧估值']!;

      // 期初基线已自动减去 flowDelta（10000 - 2000 = 8000；-50000 - 3000 = -53000）
      expect(invest.initialBalance, 8000.0);
      expect(loan.initialBalance, -53000.0);
      // 升级后实时余额与升级前估值 100% 一致
      expect(await upgradedRepo.getAccountBalance(invest.id), 10000.0);
      expect(await upgradedRepo.getAccountBalance(loan.id), -50000.0);
      // 无待确认条
      expect(await upgradedRepo.getLegacyValuationNotice(invest.id), isNull);
      expect(await upgradedRepo.getLegacyValuationNotice(loan.id), isNull);
    });

    test('Cloud 绑定环境升级到 v40：不静默改写 initialBalance，生成核对条并在跨端同步后自动消除',
        () async {
      final file = await buildV39Database(withCloudSync: true);
      final upgradedDb = BeeDatabase.forTesting(NativeDatabase(file));
      addTearDown(upgradedDb.close);
      final upgradedTracker = ChangeTracker(upgradedDb);
      final upgradedRepo =
          LocalRepository(upgradedDb, changeTracker: upgradedTracker);

      final accounts = {
        for (final a in await upgradedRepo.getAllAccounts()) a.name: a,
      };
      final invest = accounts['股票旧估值']!;
      final loan = accounts['房贷旧估值']!;

      // 不静默改写 initialBalance（防止多设备先后升级二次扣减）
      expect(invest.initialBalance, 10000.0);
      expect(loan.initialBalance, -50000.0);

      final investNotice =
          await upgradedRepo.getLegacyValuationNotice(invest.id);
      expect(investNotice, isNotNull);
      expect(investNotice!.preUpgradeInitialBalance, 10000.0);
      expect(investNotice.legacyFlowDelta, 2000.0);
      expect(investNotice.legacyTxCount, 1);

      final loanNotice = await upgradedRepo.getLegacyValuationNotice(loan.id);
      expect(loanNotice, isNotNull);
      expect(loanNotice!.preUpgradeInitialBalance, -50000.0);
      expect(loanNotice.legacyFlowDelta, 3000.0);
      expect(loanNotice.legacyTxCount, 1);

      // 模拟另一台 Cloud 设备已完成校准并推回新的 initialBalance=8000
      final provider = FakeBeeCountCloudProvider();
      final engine = SyncEngine(
        db: upgradedDb,
        provider: provider,
        changeTracker: upgradedTracker,
        repo: upgradedRepo,
      );
      addTearDown(engine.dispose);
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: 'sync-invest-v39',
        ledgerId: '1',
        payload: {
          'syncId': 'sync-invest-v39',
          'name': '股票旧估值',
          'type': 'investment',
          'currency': 'CNY',
          'initialBalance': 8000.0,
          'sortOrder': 0,
        },
      );
      await engine.pull('');

      // 再次读取核对条应自动删除并返回 null
      expect(await upgradedRepo.getLegacyValuationNotice(invest.id), isNull);
      final rawRows = await (upgradedDb.select(upgradedDb.legacyValuationNotices)
            ..where((n) => n.accountId.equals(invest.id)))
          .get();
      expect(rawRows, isEmpty);

      // 手动消除 loan 核对条
      await upgradedRepo.dismissLegacyValuationNotice(loan.id);
      expect(await upgradedRepo.getLegacyValuationNotice(loan.id), isNull);
    });
  });

  group('共享账本成员侧隐私屏蔽与同步镜像', () {
    test('HTTP 快照与 WS 事件写入 hidden/excludeFromTotal，Editor 选择器屏蔽但历史反查保留',
        () async {
      final provider = _SharedResourcesFakeProvider();
      final engine = SyncEngine(
        db: db,
        provider: provider,
        changeTracker: tracker,
        repo: repo,
      );
      addTearDown(engine.dispose);

      const ledgerSyncId = 'shared-ledger-1';
      final parsedPublic = BeeCountCloudSharedAccount.fromJson({
        'sync_id': 'owner-acc-public',
        'name': '家庭公共卡',
        'account_type': 'bank_card',
        'currency': 'CNY',
        'initial_balance': 0.0,
        'hidden': false,
        'exclude_from_total': false,
      });
      final parsedPrivate = BeeCountCloudSharedAccount.fromJson({
        'sync_id': 'owner-acc-private',
        'name': '私人私房钱',
        'account_type': 'deposit',
        'currency': 'CNY',
        'initial_balance': 0.0,
        'hidden': false,
        'exclude_from_total': true,
      });
      final parsedHidden = BeeCountCloudSharedAccount.fromJson({
        'sync_id': 'owner-acc-hidden',
        'name': '已归档旧卡',
        'account_type': 'bank_card',
        'currency': 'CNY',
        'initial_balance': 0.0,
        'hidden': true,
        'exclude_from_total': false,
      });

      provider.nextSharedResources = BeeCountCloudSharedResources(
        ownerUserId: 'owner-1',
        categories: const [],
        accounts: [parsedPublic, parsedPrivate, parsedHidden],
        tags: const [],
      );

      await engine.fetchAndStoreSharedResources(ledgerSyncId);

      const editorCtx = LedgerPickerContext(
        ledgerSyncId: ledgerSyncId,
        isShared: true,
        myRole: 'editor',
      );
      final pickerAccounts = await db.filterAccountsForLedger(const [], editorCtx);
      expect(pickerAccounts.map((a) => a.syncId), ['owner-acc-public']);
      expect(pickerAccounts.single.hidden, isFalse);
      expect(pickerAccounts.single.excludeFromTotal, isFalse);

      // 历史账单反查仍能命中被屏蔽的私人/隐藏账户并完整保留标记
      final historicalPrivate =
          await repo.getSharedAccountBySyncId('owner-acc-private');
      expect(historicalPrivate, isNotNull);
      expect(historicalPrivate!.name, '私人私房钱');
      expect(historicalPrivate.excludeFromTotal, isTrue);

      final syntheticPrivate = await db.findAccountBySyntheticId(
        syntheticIdForSyncId('owner-acc-private'),
      );
      expect(syntheticPrivate, isNotNull);
      expect(syntheticPrivate!.name, '私人私房钱');
      expect(syntheticPrivate.excludeFromTotal, isTrue);

      // WS 增量事件更新公共卡为 excludeFromTotal=true，再发缺键更新应保留 true
      engine.startListeningRealtime();
      provider.emitRealtimeEvent(const BeeCountCloudRealtimeEvent(
        type: 'shared_resource_change',
        ledgerId: ledgerSyncId,
        rawData: {
          'resourceType': 'account',
          'action': 'upsert',
          'payload': {
            'syncId': 'owner-acc-public',
            'name': '家庭公共卡',
            'type': 'bank_card',
            'currency': 'CNY',
            'excludeFromTotal': true,
          },
        },
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(
        (await repo.getSharedAccountBySyncId('owner-acc-public'))!
            .excludeFromTotal,
        isTrue,
      );
      expect(await db.filterAccountsForLedger(const [], editorCtx), isEmpty);

      // 缺键改名不抹掉 excludeFromTotal
      provider.emitRealtimeEvent(const BeeCountCloudRealtimeEvent(
        type: 'shared_resource_change',
        ledgerId: ledgerSyncId,
        rawData: {
          'resourceType': 'account',
          'action': 'upsert',
          'payload': {
            'syncId': 'owner-acc-public',
            'name': '家庭卡改名',
            'type': 'bank_card',
            'currency': 'CNY',
          },
        },
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final updated = await repo.getSharedAccountBySyncId('owner-acc-public');
      expect(updated!.name, '家庭卡改名');
      expect(updated.excludeFromTotal, isTrue);
    });
  });

  group('BillCreationService 智能账户匹配分层与转账互通', () {
    late BillCreationService service;
    late int lid;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'account_feature_enabled': true});
      service = BillCreationService(repo);
      lid = await repo.createLedger(name: '默认账本', currency: 'CNY');
      await repo.createCategory(name: '餐饮', kind: 'expense');
      await repo.createCategory(name: '转账', kind: 'expense');
    });

    test('日常支出模糊匹配“招行”优先日常账户而非先建/字母靠前的定期或房贷', () async {
      // 故意让 deposit / loan 先创建，且选用 type='other'/'wechat'（字母序在 deposit/loan 之后）
      final loanId = await repo.createAccount(
        ledgerId: lid,
        name: '招行房贷',
        type: 'loan',
        initialBalance: -500000,
      );
      final depositId = await repo.createAccount(
        ledgerId: lid,
        name: '招行定期',
        type: 'deposit',
        initialBalance: 100000,
      );
      final dailyId = await repo.createAccount(
        ledgerId: lid,
        name: '招行零钱卡',
        type: 'other',
        initialBalance: 5000,
      );

      // 模糊匹配“招行” → 命中日常层（dailyId）
      final fuzzyTxId = await service.createFromBill(
        bill: BillInfo(
          amount: -42,
          time: DateTime(2026, 6, 1),
          category: '餐饮',
          account: '招行',
          type: BillType.expense,
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(fuzzyTxId!))!.accountId, dailyId);

      // 显式精确匹配“招行房贷” → 仍精确命中房贷
      final exactTxId = await service.createFromBill(
        bill: BillInfo(
          amount: -100,
          time: DateTime(2026, 6, 2),
          category: '餐饮',
          account: '招行房贷',
          type: BillType.expense,
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(exactTxId!))!.accountId, loanId);

      // 无日常卡时，投资/定期层（deposit）优先于贷款层（loan）
      await repo.setAccountHidden(dailyId, true);
      final tier1TxId = await service.createFromBill(
        bill: BillInfo(
          amount: -50,
          time: DateTime(2026, 6, 3),
          category: '餐饮',
          account: '招行',
          type: BillType.expense,
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(tier1TxId!))!.accountId, depositId);
    });

    test('转账场景全账户开放并支持定期/公积金/房贷/车贷映射且同步更新余额（回归 #693）',
        () async {
      final bankId = await repo.createAccount(
        ledgerId: lid,
        name: '工资卡',
        type: 'bank_card',
        initialBalance: 20000,
      );
      final depositId = await repo.createAccount(
        ledgerId: lid,
        name: '大额存单',
        type: 'deposit',
        initialBalance: 10000,
      );
      final socialId = await repo.createAccount(
        ledgerId: lid,
        name: '社保账户',
        type: 'social_fund',
        initialBalance: 8000,
      );
      final loanId = await repo.createAccount(
        ledgerId: lid,
        name: '建设银行贷款',
        type: 'loan',
        initialBalance: -300000,
      );

      final tx1 = await service.createFromBill(
        bill: BillInfo(
          amount: 5000,
          time: DateTime(2026, 6, 1),
          type: BillType.transfer,
          fromAccount: '工资卡',
          toAccount: '定期',
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(tx1!))!.toAccountId, depositId);

      final tx2 = await service.createFromBill(
        bill: BillInfo(
          amount: 1200,
          time: DateTime(2026, 6, 2),
          type: BillType.transfer,
          fromAccount: '工资卡',
          toAccount: '公积金',
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(tx2!))!.toAccountId, socialId);

      final tx3 = await service.createFromBill(
        bill: BillInfo(
          amount: 3000,
          time: DateTime(2026, 6, 3),
          type: BillType.transfer,
          fromAccount: '工资卡',
          toAccount: '房贷',
        ),
        ledgerId: lid,
      );
      expect((await repo.getTransactionById(tx3!))!.toAccountId, loanId);

      // 回归 #693：双方实时余额全部准确同步更新
      expect(await repo.getAccountBalance(bankId), 10800.0);
      expect(await repo.getAccountBalance(depositId), 15000.0);
      expect(await repo.getAccountBalance(socialId), 9200.0);
      expect(await repo.getAccountBalance(loanId), -297000.0);
    });
  });
}
