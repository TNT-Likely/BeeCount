import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/exceptions.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late LocalRepository repo;
  late int ledger, category;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    ledger = await repo.createLedger(name: '日常');
    category = await repo.createCategory(name: '餐饮', kind: 'expense');
  });
  tearDown(() => db.close());

  test('同一分类并发新增只允许一次写入，其他账本独立', () async {
    Future<int> create(int ledgerId) => repo.createBudget(
        ledgerId: ledgerId, type: 'category', categoryId: category, amount: 80);
    await expectLater(
      Future.wait([create(ledger), create(ledger)]),
      throwsA(isA<DuplicateCategoryBudgetException>()),
    );
    expect(await repo.getAllBudgets(ledger), hasLength(1));
    final other = await repo.createLedger(name: '旅行');
    await create(other);
    expect(await repo.getCategoryBudgets(other), hasLength(1));
  });

  test('历史重复分类预算在列表、单项和用量中选择相同的最大同步 ID，保留原始行', () async {
    for (final syncId in ['b', 'z', 'a', null]) {
      await db.customStatement(
          "INSERT INTO budgets(ledger_id,type,category_id,amount,sync_id) VALUES(?,'category',?,?,?)",
          [ledger, category, syncId == 'z' ? 200 : 100, syncId]);
    }
    final winner = (await repo.getCategoryBudgets(ledger)).single;
    expect(winner.syncId, 'z');
    expect((await repo.getBudgetByCategory(ledger, category))?.id, winner.id);
    final overview = await repo.getBudgetOverview(ledger, DateTime.now());
    expect(overview.totalBudget, isNull);
    expect(overview.categoryBudgets.single.budgetId, winner.id);
    expect(overview.categoryBudgets.single.usage.budget, 200);
    expect(await repo.getAllBudgets(ledger), hasLength(4));

    await repo.updateBudget(winner.id, enabled: false);
    expect(await repo.getCategoryBudgets(ledger), isEmpty);
    expect(await repo.getBudgetByCategory(ledger, category), isNull);
  });

  test('删除生效的重复预算不复活旧金额，重新设置保留同步身份并更新输入', () async {
    repo = LocalRepository(db, changeTracker: ChangeTracker(db));
    for (final key in ['a', 'z']) {
      await db.customStatement(
          "INSERT INTO budgets(ledger_id,type,category_id,amount,sync_id) VALUES(?,'category',?,?,?)",
          [ledger, category, key == 'z' ? 200 : 100, key]);
    }
    final active = (await repo.getCategoryBudgets(ledger)).single;
    await repo.deleteBudget(active.id);
    expect(await repo.getCategoryBudgets(ledger), isEmpty);
    final history = await repo.getAllBudgets(ledger);
    expect(history, hasLength(2));
    expect(history.singleWhere((b) => b.syncId == 'a').amount, 100);
    expect(history.singleWhere((b) => b.syncId == 'z').enabled, isFalse);

    final id = await repo.createBudget(
        ledgerId: ledger,
        type: 'category',
        categoryId: category,
        amount: 320.50,
        period: 'weekly',
        startDay: 4);
    final current = (await repo.getCategoryBudgets(ledger)).single;
    expect(id, active.id);
    expect(current.syncId, 'z');
    expect(current.amount, 320.50);
    expect(current.period, 'weekly');
    expect(current.startDay, 4);
    expect(await repo.getAllBudgets(ledger), hasLength(2));
    final changes = await db.select(db.localChanges).get();
    expect(changes.map((c) => (c.entitySyncId, c.action)),
        [('z', 'update'), ('z', 'update')]);
  });

  test('停用的分类预算不因导入覆盖，且共享成员不能重新启用', () async {
    Future<int> create() => repo.createBudget(
        ledgerId: ledger, type: 'category', categoryId: category, amount: 80);
    final id = await create();
    await repo.updateBudget(id, enabled: false);
    await ConfigExportService.importFromYaml("""
budgets:
  items:
    - ledger_name: 日常
      type: category
      category_name: 餐饮
      amount: 90
""", repository: repo, ledgerId: ledger);
    expect((await repo.getAllBudgets(ledger)).single.amount, 80);
    await db.customStatement(
        "UPDATE ledgers SET is_shared=1, my_role='editor' WHERE id=?",
        [ledger]);
    await expectLater(create(), throwsStateError);
    await expectLater(repo.deleteBudget(id), throwsStateError);
    expect((await repo.getAllBudgets(ledger)).single.enabled, isFalse);
  });

  test('配置导入遇到已有分类预算时保留原值，继续导入后续分类', () async {
    await repo.createBudget(
        ledgerId: ledger, type: 'category', categoryId: category, amount: 80);
    final other = await repo.createCategory(name: '交通', kind: 'expense');
    await ConfigExportService.importFromYaml('''
budgets:
  items:
    - ledger_name: 日常
      type: category
      category_name: 餐饮
      amount: 90
    - ledger_name: 日常
      type: category
      category_name: 交通
      amount: 60
''', repository: repo, ledgerId: ledger);
    expect(await repo.getAllBudgets(ledger), hasLength(2));
    expect((await repo.getBudgetByCategory(ledger, category))?.amount, 80);
    expect((await repo.getBudgetByCategory(ledger, other))?.amount, 60);
  });
}
