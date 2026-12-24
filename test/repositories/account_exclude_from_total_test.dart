// 账户「不计入总资产」(issue #651)全通道闭环测试：
// - Repository 净资产 / 按币种 / 资产构成 / 净值趋势统计口径
// - Cloud 同步序列化与 pull apply 缺键保留语义
// - 桌面小组件净资产总览 / 趋势 / Top 账户过滤
// - ConfigExportService YAML/ZIP 备份恢复（含 hidden & excludeFromTotal）
// - transactions_json & TransactionsSyncManager WebDAV/S3 同步与旧版恢复
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' as fcs;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/entity_serializer.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/cloud/transactions_json.dart';
import 'package:beecount/cloud/transactions_sync_manager.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:beecount/widget/widget_data_service.dart';

import '../cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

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

  Future<({int lid, int cashId, int excludedAsset, int excludedLoan})>
      seed() async {
    final lid = await repo.createLedger(name: 'L');
    final cashId = await repo.createAccount(
      ledgerId: lid,
      name: 'Cash',
      type: 'cash',
      initialBalance: 1000,
    );
    final excludedAsset = await repo.createAccount(
      ledgerId: lid,
      name: 'Tax',
      type: 'deposit',
      initialBalance: 300,
      excludeFromTotal: true,
    );
    final excludedLoan = await repo.createAccount(
      ledgerId: lid,
      name: 'Loan',
      type: 'loan',
      initialBalance: -200,
      excludeFromTotal: true,
    );
    return (
      lid: lid,
      cashId: cashId,
      excludedAsset: excludedAsset,
      excludedLoan: excludedLoan,
    );
  }

  test('净资产 / 按币种 / 资产构成 均跳过不计入账户(资产与负债)', () async {
    final s = await seed();

    final net = await repo.getNetWorthBreakdown();
    expect(net.totalAssets, 1000);
    expect(net.totalLiabilities, 0);
    expect(net.netWorth, 1000);

    final byCurrency = await repo.getNetWorthBreakdownByCurrency();
    expect(byCurrency['CNY']!.netWorth, 1000);

    final composition = await repo.getAssetCompositionByType();
    expect(composition.single.type, 'cash');
    expect(composition.single.totalBalance, 1000);

    final byTypeCurrency = await repo.getAssetCompositionByTypeAndCurrency();
    expect(byTypeCurrency.single.type, 'cash');
    expect(byTypeCurrency.single.totalBalance, 1000);

    // 账户自身余额与批量统计不受影响
    expect(await repo.getAccountBalance(s.excludedAsset), 300);
    expect(await repo.getAccountBalance(s.excludedLoan), -200);
    final batch = await repo.getAccountBalancesBatch();
    expect(batch[s.excludedAsset], 300);
    expect(batch[s.excludedLoan], -200);
  });

  test('净值趋势序列与每日净资产跳过不计入账户', () async {
    await seed();
    final today = DateTime.now();
    final series = await repo.getNetWorthTrendSeries(
      startDate: today,
      endDate: today,
      ratesToBase: {'CNY': 1.0},
    );
    expect(series.last.assets, 1000);
    expect(series.last.liabilities, 0);
    expect(series.last.net, 1000);

    final daily =
        await repo.getNetWorthDailyBalances(startDate: today, endDate: today);
    expect(daily.last.balance, 1000);
  });

  test('桌面小组件总览 / 趋势 / Top 账户均跳过不计入账户', () async {
    final s = await seed();

    final breakdown = await WidgetDataService.gatherNetWorthBreakdown(
      repository: repo,
      baseCurrency: 'CNY',
    );
    expect(breakdown.totalAssets, 1000);
    expect(breakdown.totalLiabilities, 0);
    expect(breakdown.netWorth, 1000);

    final today = DateTime.now();
    final trend = await WidgetDataService.gatherNetWorthTrend(
      repository: repo,
      baseCurrency: 'CNY',
      start: today,
      end: today,
    );
    expect(trend.last.net, 1000);

    final top = await WidgetDataService.gatherNetWorthTopAccounts(
      repository: repo,
      baseCurrency: 'CNY',
    );
    expect(top.map((item) => item.account.id), [s.cashId]);
  });

  test('setAccountExcludeFromTotal / updateAccount 记 change 且只改 name 不动该标记',
      () async {
    final s = await seed();
    await repo.setAccountExcludeFromTotal(s.excludedAsset, false);
    expect((await repo.getNetWorthBreakdown()).netWorth, 1300);

    final account = (await repo.getAccount(s.excludedAsset))!;
    final changes = await (db.select(db.localChanges)
          ..where((c) => c.entitySyncId.equals(account.syncId!))
          ..where((c) => c.action.equals('update')))
        .get();
    expect(changes, isNotEmpty);

    await repo.updateAccount(s.excludedLoan, name: 'Loan2');
    final loanAfter = (await repo.getAccount(s.excludedLoan))!;
    expect(loanAfter.excludeFromTotal, isTrue);
    expect(
      EntitySerializer.serializeAccount(loanAfter)['excludeFromTotal'],
      isTrue,
    );
  });

  group('Cloud 同步 apply', () {
    late FakeBeeCountCloudProvider provider;
    late SyncEngine engine;

    setUp(() {
      provider = FakeBeeCountCloudProvider();
      engine = SyncEngine(
        db: db,
        provider: provider,
        changeTracker: tracker,
        repo: repo,
      );
    });

    tearDown(() async => engine.dispose());

    Future<Account> pullAccount(
      int lid,
      String syncId,
      Map<String, dynamic> extra,
    ) async {
      provider.pushFakeChange(
        entityType: 'account',
        entitySyncId: syncId,
        ledgerId: '$lid',
        payload: {
          'syncId': syncId,
          'name': 'A',
          'type': 'cash',
          'currency': 'CNY',
          'initialBalance': 0.0,
          'sortOrder': 0,
          ...extra,
        },
      );
      await engine.pull('');
      return (db.select(db.accounts)..where((t) => t.syncId.equals(syncId)))
          .getSingle();
    }

    Future<int> ledger() => db.into(db.ledgers).insert(
          LedgersCompanion.insert(name: 'L', monthStartDay: const Value(1)),
        );

    test('远端缺键 → 保留本地 true；显式 false → 覆盖', () async {
      final lid = await ledger();
      // 使用无 changeTracker 的 repo 预置“已同步确认”的本地基线（避免待推 outbox 触发 defer）
      final seededRepo = LocalRepository(db);
      await seededRepo.createAccount(
        ledgerId: lid,
        name: 'A',
        syncId: 'ax-ex-1',
        excludeFromTotal: true,
      );

      expect((await pullAccount(lid, 'ax-ex-1', {})).excludeFromTotal, isTrue);
      expect(
        (await pullAccount(lid, 'ax-ex-1', {'excludeFromTotal': false}))
            .excludeFromTotal,
        isFalse,
      );
    });

    test('远端新增账户：带 true 落 true，缺键落 false', () async {
      final lid = await ledger();
      expect(
        (await pullAccount(lid, 'ax-ex-2', {'excludeFromTotal': true}))
            .excludeFromTotal,
        isTrue,
      );
      expect(
        (await pullAccount(lid, 'ax-ex-3', {'name': 'B'})).excludeFromTotal,
        isFalse,
      );
    });
  });

  group('多通道备份与恢复（ConfigExportService / transactions_json / Legacy）', () {
    test('ConfigExportService YAML/ZIP 备份往返保留 hidden 与 excludeFromTotal',
        () async {
      final s = await seed();
      await repo.setAccountHidden(s.excludedLoan, true);

      final yaml = await ConfigExportService.exportToYaml(
        repository: repo,
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: true,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: false,
        ),
      );
      expect(yaml, contains('exclude_from_total: true'));
      expect(yaml, contains('hidden: true'));

      final targetDb = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(targetDb.close);
      final targetRepo = LocalRepository(targetDb);

      await ConfigExportService.importFromYaml(
        yaml,
        repository: targetRepo,
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: true,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: false,
        ),
      );

      final restored = {
        for (final a in await targetRepo.getAllAccounts()) a.name: a,
      };
      expect(restored['Cash']!.excludeFromTotal, isFalse);
      expect(restored['Cash']!.hidden, isFalse);
      expect(restored['Tax']!.excludeFromTotal, isTrue);
      expect(restored['Tax']!.hidden, isFalse);
      expect(restored['Loan']!.excludeFromTotal, isTrue);
      expect(restored['Loan']!.hidden, isTrue);
    });

    test('ConfigExportService 导入缺键旧版 YAML 默认 hidden=false, excludeFromTotal=false',
        () async {
      const legacyYaml = '''
accounts:
  items:
    - name: "旧账户"
      type: "bank_card"
      currency: "CNY"
      initial_balance: 500.0
''';
      final targetDb = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(targetDb.close);
      final targetRepo = LocalRepository(targetDb);

      await ConfigExportService.importFromYaml(
        legacyYaml,
        repository: targetRepo,
        options: const ExportOptions(
          ledgers: false,
          categories: false,
          accounts: true,
          tags: false,
          recurringTransactions: false,
          budgets: false,
          appSettings: false,
          ai: false,
        ),
      );

      final acc = (await targetRepo.getAllAccounts()).single;
      expect(acc.name, '旧账户');
      expect(acc.hidden, isFalse);
      expect(acc.excludeFromTotal, isFalse);
    });

    test('transactions_json 导出与导入保留 hidden 与 excludeFromTotal，旧 JSON 缺键默认 false',
        () async {
      final s = await seed();
      await repo.setAccountHidden(s.excludedLoan, true);
      final catId = await repo.createCategory(name: '餐饮', kind: 'expense');
      await repo.addTransaction(
        ledgerId: s.lid,
        type: 'expense',
        amount: 10,
        categoryId: catId,
        accountId: s.cashId,
        happenedAt: DateTime(2026, 6, 1),
      );
      await repo.addTransaction(
        ledgerId: s.lid,
        type: 'expense',
        amount: 20,
        categoryId: catId,
        accountId: s.excludedAsset,
        happenedAt: DateTime(2026, 6, 2),
      );
      await repo.addTransaction(
        ledgerId: s.lid,
        type: 'expense',
        amount: 30,
        categoryId: catId,
        accountId: s.excludedLoan,
        happenedAt: DateTime(2026, 6, 3),
      );

      final exported = await exportTransactionsJson(db, s.lid);
      final decoded = jsonDecode(exported) as Map<String, dynamic>;
      final exportedAccounts = {
        for (final a in (decoded['accounts'] as List).cast<Map<String, dynamic>>())
          a['name'] as String: a,
      };
      expect(exportedAccounts['Tax']!['excludeFromTotal'], isTrue);
      expect(exportedAccounts['Tax']!['hidden'], isFalse);
      expect(exportedAccounts['Loan']!['excludeFromTotal'], isTrue);
      expect(exportedAccounts['Loan']!['hidden'], isTrue);

      final targetDb = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(targetDb.close);
      final targetRepo = LocalRepository(targetDb);
      final targetLid = await targetRepo.createLedger(name: 'Restored');

      await importTransactionsJson(targetRepo, targetLid, exported);

      final restored = {
        for (final a in await targetRepo.getAllAccounts()) a.name: a,
      };
      expect(restored['Cash']!.excludeFromTotal, isFalse);
      expect(restored['Cash']!.hidden, isFalse);
      expect(restored['Tax']!.excludeFromTotal, isTrue);
      expect(restored['Tax']!.hidden, isFalse);
      expect(restored['Loan']!.excludeFromTotal, isTrue);
      expect(restored['Loan']!.hidden, isTrue);

      // 旧版 JSON 缺少 hidden / excludeFromTotal 时默认 false
      final legacyJson = jsonEncode({
        'version': 6,
        'ledgerId': 1,
        'ledgerName': 'Legacy',
        'currency': 'CNY',
        'count': 1,
        'accounts': [
          {
            'name': 'OldWallet',
            'type': 'cash',
            'currency': 'CNY',
            'initialBalance': 88.0,
          },
        ],
        'categories': [
          {'name': '餐饮', 'kind': 'expense', 'level': 1, 'sortOrder': 0},
        ],
        'tags': [],
        'items': [
          {
            'type': 'expense',
            'amount': 8.0,
            'categoryName': '餐饮',
            'categoryKind': 'expense',
            'happenedAt': '2026-06-05T00:00:00Z',
            'accountName': 'OldWallet',
          },
        ],
      });
      await importTransactionsJson(targetRepo, targetLid, legacyJson);
      final oldWallet = (await targetRepo.getAllAccounts())
          .singleWhere((a) => a.name == 'OldWallet');
      expect(oldWallet.hidden, isFalse);
      expect(oldWallet.excludeFromTotal, isFalse);
    });

    test('TransactionsSyncManager pre-v6 恢复保留 hidden 与 excludeFromTotal',
        () async {
      final provider = FakeBeeCountCloudProvider();
      final lid = await repo.createLedger(name: 'LegacyRestore');
      final legacyV5 = jsonEncode({
        'version': 5,
        'ledgerId': lid,
        'ledgerName': 'LegacyRestore',
        'currency': 'CNY',
        'count': 1,
        'accounts': [
          {
            'name': 'PrivateStock',
            'type': 'investment',
            'currency': 'CNY',
            'initialBalance': 5000.0,
            'hidden': true,
            'excludeFromTotal': true,
          },
        ],
        'categories': [
          {'name': '投资', 'kind': 'income', 'level': 1, 'sortOrder': 0},
        ],
        'tags': [],
        'items': [
          {
            'type': 'income',
            'amount': 200.0,
            'categoryName': '投资',
            'categoryKind': 'income',
            'happenedAt': '2026-06-05T00:00:00Z',
            'accountName': 'PrivateStock',
          },
        ],
      });
      await provider.storage.upload(path: 'ledger_$lid.json', data: legacyV5);

      final manager = TransactionsSyncManager(
        config: const fcs.CloudServiceConfig(
          type: fcs.CloudBackendType.webdav,
          name: 'QA',
          webdavUrl: 'https://fake.test',
          webdavUsername: 'u',
          webdavPassword: 'p',
        ),
        db: db,
        repo: repo,
        provider: provider,
      );
      final res = await manager.restoreLegacyBackupToCurrentLedger(
        ledgerId: lid,
      );
      expect(res.inserted, 1);
      final acc = (await repo.getAllAccounts())
          .singleWhere((a) => a.name == 'PrivateStock');
      expect(acc.hidden, isTrue);
      expect(acc.excludeFromTotal, isTrue);
    });
  });
}
