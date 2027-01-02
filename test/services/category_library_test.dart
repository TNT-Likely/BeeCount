import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/entity_serializer.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/services/category_package_service.dart';
import 'package:beecount/services/data/category_library.dart';
import 'package:beecount/services/data/seed_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late LocalRepository repo;
  late CategoryLibrary library;
  late Category food;
  late Directory temp;
  Future<Category> create(String name,
      {String kind = 'expense', int? parent}) async {
    final id = await repo.createCategory(
        name: name,
        kind: kind,
        parentId: parent,
        level: parent == null ? 1 : 2);
    return (await repo.getCategoryById(id))!;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db, changeTracker: ChangeTracker(db));
    library = CategoryLibrary(repo, db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'日常','CNY'),(2,'旅行','USD')");
    food = await create('餐饮');
    temp = await Directory.systemTemp.createTemp('category-test-');
  });
  tearDown(() async {
    await db.close();
    await temp.delete(recursive: true);
  });
  Future<List<LocalChange>> changes() => db.select(db.localChanges).get();
  final changed = throwsA(isA<CategoryChanged>());
  Future<CategoryImportPlan> parse(List<Object> data,
      {int version = 1, bool overwrite = true}) async {
    final bytes =
        utf8.encode(jsonEncode({'version': version, 'categories': data}));
    final archive = Archive()
      ..addFile(ArchiveFile('categories.yaml', bytes.length, bytes));
    final zip = await File('${temp.path}/file.zip')
        .writeAsBytes(ZipEncoder().encode(archive)!);
    return CategoryPackageService.prepareImport(
        filePath: zip.path, library: library, overwrite: overwrite);
  }

  test('新建页保存前拒绝把子分类当父项、跨收支类型和已失效父项', () async {
    final child = await create('早餐', parent: food.id);
    final before = await changes();
    await library.checkParent(food, 'expense');
    await expectLater(library.checkParent(child, 'expense'), changed);
    await expectLater(library.checkParent(food, 'income'), changed);
    await db
        .customStatement("UPDATE categories SET name='饮食' WHERE id=${food.id}");
    await expectLater(library.checkParent(food, 'expense'), changed);
    expect(await changes(), before);
  });
  test('仅移动原分类，跨账本笔数、账单和身份保持不变，模拟另一端移入和移出', () async {
    final child = await create('早餐');
    for (final id in [1, 2]) {
      await repo.addTransaction(
          ledgerId: id,
          type: 'expense',
          categoryId: child.id,
          amount: 12,
          happenedAt: DateTime(2026));
    }
    final transactions = await db.select(db.transactions).get();
    final usage = await library.usage(child.id);
    expect(usage.map((r) => r.count), [1, 1]);
    await expectLater(library.move(child, food, []), changed);
    await expectLater(library.move(child, child, usage), changed);
    await expectLater(
        library.move(child, await create('收入', kind: 'income'), usage),
        changed);
    final other = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(other.close);
    final peer = LocalRepository(other);
    final target = await peer.createCategory(
        name: '餐饮', kind: 'expense', syncId: food.syncId);
    final cloud = FakeBeeCountCloudProvider();
    final engine = SyncEngine(
        db: other,
        provider: cloud,
        changeTracker: ChangeTracker(other),
        repo: peer);
    Future<Category> replay(Category row) async {
      final parent = row.parentId == null ? null : food;
      cloud.pushFakeChange(
          entityType: 'category',
          entitySyncId: row.syncId!,
          ledgerId: '__user_global__',
          payload: EntitySerializer.serializeCategory(row,
              parentSyncId: parent?.syncId, parentName: parent?.name));
      await engine.pull('');
      return (await peer.getAllCategories())
          .singleWhere((c) => c.syncId == child.syncId);
    }

    await library.move(child, food, usage);
    final moved = (await repo.getCategoryById(child.id))!;
    expect(moved.syncId, child.syncId);
    expect((await replay(moved)).parentId, target);
    await expectLater(library.move(food, moved, []), changed);
    await expectLater(library.move(await create('午餐'), moved, []), changed);
    await library.move(moved, null, usage);
    final detached = (await repo.getCategoryById(child.id))!;
    expect(detached.syncId, child.syncId);
    final replayed = await replay(detached);
    expect(replayed.level, 1);
    expect(replayed.parentId, isNull);
    expect(await db.select(db.transactions).get(), transactions);
    expect(
        (await changes()).where(
            (c) => c.entitySyncId == child.syncId && c.action == 'update'),
        isNotEmpty);
  });
  test('子项、预算或周期模板在预览后变化，整组清理及覆盖被拦下', () async {
    await expectLater(library.remove([food.copyWith(id: 999)]), changed);
    final child = await create('宠物粮', parent: food.id);
    await expectLater(library.remove([food]), changed);
    final plan = await parse([
      {'kind': 'expense', 'name': '新项'}
    ]);
    expect(plan.removed.map((c) => c.id), containsAll([food.id, child.id]));
    await db.customStatement(
        "INSERT INTO recurring_transactions(ledger_id,type,category_id,amount,frequency,start_date) VALUES(2,'expense',${child.id},5,'monthly',1770000000)");
    final before = await changes();
    await expectLater(plan.apply(), changed);
    await expectLater(library.remove([food, child]), changed);
    expect((await library.snapshot()).protectedIds,
        containsAll([food.id, child.id]));
    await db.customStatement('DELETE FROM recurring_transactions');
    await db.customStatement(
        "INSERT INTO budgets(ledger_id,type,category_id,amount) VALUES(1,'category',${child.id},30)");
    await expectLater(library.remove([food, child]), changed);
    await expectLater(library.move(child, null, []), changed);
    expect(await changes(), before);
    expect(await repo.getCategoryById(food.id), food);
  });
  test('拒绝空包、非法类型、孤儿、第三层、无效图标和不兼容版本', () async {
    final before = await changes();
    const valid = {'name': '新项', 'kind': 'expense'};
    for (final bad in <List<Object>>[
      [],
      [valid, valid],
      [
        {'name': '', 'kind': 'income'}
      ],
      [
        {'kind': 'other', 'name': '新项'}
      ],
      [
        {...valid, 'level': 2, 'parent_name': '失效'}
      ],
      [
        {...valid, 'level': 3}
      ],
      [
        {
          ...valid,
          'icon_type': 'custom',
          'custom_icon_path': 'custom_icons/missing.png'
        }
      ],
      [
        {...valid, 'level': 2, 'parent_name': '新项'}
      ]
    ]) {
      await expectLater(parse(bad), throwsFormatException);
    }
    await expectLater(parse([valid], version: 4), throwsFormatException);
    expect(await changes(), before);
    expect(await repo.getCategoryById(food.id), food);
  });
  test('覆盖导入失败保留原有树和同步队列，重试只删除指定类型的闲置项', () async {
    final other = await create('工资', kind: 'income');
    final group = await create('交通');
    final child = await create('车票', parent: group.id);
    await repo.addTransaction(
        ledgerId: 2,
        categoryId: child.id,
        type: 'expense',
        amount: 2,
        happenedAt: DateTime(2026));
    final plan = await parse([
      {'kind': 'expense', 'name': '新子项', 'level': 2, 'parent_name': '新组'},
      {'kind': 'expense', 'name': '新组'},
    ]);
    expect(plan.removed, [food]);
    final before = await changes();
    await db.customStatement(
        "CREATE TRIGGER reject_import BEFORE INSERT ON categories WHEN new.name='新子项' BEGIN SELECT RAISE(ABORT,'synthetic'); END");
    await expectLater(plan.apply(), throwsA(anything));
    expect(await changes(), before);
    expect(await repo.getCategoryById(food.id), food);
    await db.customStatement('DROP TRIGGER reject_import');
    expect((await plan.apply()).imported, 2);
    expect(await repo.getCategoryById(other.id), other);
    expect(await repo.getCategoryById(group.id), group);
    expect(await repo.getCategoryById(food.id), isNull);
    expect((await changes()).skip(before.length).map((c) => c.action),
        ['delete', 'create', 'create']);
  });
  test('预览与补充默认分类的实际数量一致，保留已有地铁，重复补充不写入', () async {
    final l = await AppLocalizations.delegate.load(const Locale('zh'));
    final subway = await create('地铁');
    final plan = SeedService.planDefaults(
        await repo.getAllCategories(), l, 'expense', true);
    expect(plan.skipped, contains('地铁'));
    final n = await SeedService.addDefaultCategories(
        repository: repo,
        l10n: l,
        kind: 'expense',
        hierarchical: true,
        approved: plan);
    expect(n, plan.entries.length);
    expect(await repo.getCategoryById(subway.id), subway);
    expect(
        SeedService.planDefaults(
                await repo.getAllCategories(), l, 'expense', true)
            .entries,
        isEmpty);
  });

  for (final grouped in [false, true]) {
    test('删除两个默认项后只补回缺失项，保留图标、归属和同步标识 grouped=$grouped', () async {
      final l = await AppLocalizations.delegate.load(const Locale('zh'));
      Future<int> restore([DefaultCategoryPlan? plan]) =>
          SeedService.addDefaultCategories(
              repository: repo,
              l10n: l,
              kind: 'expense',
              hierarchical: grouped,
              approved: plan);
      await restore();
      final names = grouped ? ['早餐', '午餐'] : ['外卖', '快递'];
      final initial = await repo.getAllCategories();
      final missing = initial.where((c) => names.contains(c.name)).toList();
      expect(missing, hasLength(2));
      await library.remove(missing);
      final before = await repo.getAllCategories();
      final plan = SeedService.planDefaults(before, l, 'expense', grouped);
      expect(plan.entries.map((e) => e.name), unorderedEquals(names));
      expect(await restore(plan), 2);
      final after = await repo.getAllCategories();
      expect(after, containsAll(before));
      for (final item in missing) {
        final restored = after.singleWhere((c) => c.name == item.name);
        expect(restored.syncId, item.syncId);
        expect(restored.parentId, item.parentId);
        expect(restored.icon, item.icon);
      }
      expect(await restore(), 0);
    });
  }
}
