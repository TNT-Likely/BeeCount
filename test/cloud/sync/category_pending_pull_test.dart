import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

class _Provider extends FakeBeeCountCloudProvider {
  String? reject;
  BeeCountCloudSyncChange? parentWinner;
  Future<void> Function()? duringPush;

  @override
  Future<BeeCountCloudPushResult> pushChanges({
    required List<Map<String, dynamic>> changes,
  }) async {
    pushedBatches.add(changes);
    final hook = duringPush;
    duringPush = null;
    if (hook != null) await hook();
    return BeeCountCloudPushResult([
      for (final change in changes)
        if (change['entity_sync_id'] == reject)
          const BeeCountCloudPushItem('rejected')
        else if (change['entity_sync_id'] == 'parent' && parentWinner != null)
          BeeCountCloudPushItem('conflict', winner: parentWinner)
        else
          const BeeCountCloudPushItem('accepted', changeId: 100),
    ]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late _Provider provider;
  late SyncEngine engine;

  void open({bool persistent = false}) {
    db = BeeDatabase.forTesting(persistent
        ? NativeDatabase(File('${directory.path}/db'))
        : NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    engine = SyncEngine(
        db: db, provider: provider, changeTracker: tracker, repo: repo);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('category-outbox-');
    provider = _Provider();
    open();
  });

  tearDown(() async {
    await engine.dispose();
    await db.close();
    await directory.delete(recursive: true);
  });

  Future<int> seed(String syncId, {int? parentId}) async {
    final id = await LocalRepository(db).createCategory(
        name: syncId,
        kind: 'expense',
        icon: 'train',
        syncId: syncId,
        parentId: parentId,
        level: parentId == null ? 1 : 2);
    await tracker.recordPulledFromServer(
        entityType: 'category',
        entityId: id,
        entitySyncId: syncId,
        ledgerId: 0);
    return id;
  }

  Future<Category?> category(String syncId) =>
      (db.select(db.categories)..where((row) => row.syncId.equals(syncId)))
          .getSingleOrNull();

  Future<void> editIcon(int id) =>
      repo.updateCategoryIcon(id, iconType: 'material', icon: 'vaccines');

  BeeCountCloudSyncChange deleteParent() => provider.pushFakeChange(
      entityType: 'category',
      entitySyncId: 'parent',
      ledgerId: '__user_global__',
      action: 'delete');

  Future<void> failOutboxWrites() => db.customStatement(
      "CREATE TRIGGER fail_category_outbox BEFORE INSERT ON local_changes "
      "BEGIN SELECT RAISE(ABORT, 'outbox write failed'); END");

  for (final mutation in ['name', 'icon', 'clear custom icon']) {
    test('$mutation rolls back when the outbox insert fails', () async {
      final id = await seed('food');
      if (mutation == 'clear custom icon') {
        await LocalRepository(db).updateCategoryIcon(id,
            iconType: 'custom', customIconPath: 'custom_icons/food.png');
      }
      final before = await category('food');
      await failOutboxWrites();
      final editing = switch (mutation) {
        'name' => repo.updateCategory(id, name: 'Edited'),
        'icon' => editIcon(id),
        _ => repo.clearCategoryCustomIcon(id, materialIcon: 'vaccines'),
      };
      await expectLater(
          editing,
          throwsA(isA<Exception>().having((error) => error.toString(),
              'message', contains('outbox write failed'))));
      expect(await category('food'), before);
      expect(await tracker.getUnpushedChanges(), isEmpty);
    });
  }

  for (final child in [false, true]) {
    test('${child ? 'child' : 'root'} creation rolls back on outbox failure',
        () async {
      final parent = child ? await seed('parent') : null;
      await failOutboxWrites();
      final creating = parent == null
          ? repo.createCategory(name: 'New', kind: 'expense', syncId: 'new')
          : repo.createSubCategory(
              parentId: parent, name: 'New', kind: 'expense', syncId: 'new');
      await expectLater(creating, throwsException);
      expect(await category('new'), isNull);
      if (child) expect(await category('parent'), isNotNull);
      expect(await tracker.getUnpushedChanges(), isEmpty);
    });
  }

  test('defer just the cascade, then serialize the child after restart',
      () async {
    await engine.dispose();
    await db.close();
    open(persistent: true);
    final parent = await seed('parent');
    await editIcon(await seed('child', parentId: parent));
    deleteParent();
    provider.pushFakeChange(
        entityType: 'category',
        entitySyncId: 'other',
        payload: {'name': 'Other', 'kind': 'expense'});

    expect(await engine.pull(''), 1);
    expect((await category('child'))!.icon, 'vaccines');
    expect((await category('other'))!.name, 'Other');
    expect(await engine.appCursor.read(), 2);
    expect(await engine.pullErrors.watchUnresolved().first, isEmpty);
    expect((await tracker.getUnpushedChanges()).single.entitySyncId, 'child');

    await engine.dispose();
    await db.close();
    open(persistent: true);
    expect(await engine.pushUserGlobalEntities(), 1);
    final payload = provider.pushedBatches.single.single['payload'];
    expect(payload, containsPair('icon', 'vaccines'));
    expect(payload, containsPair('parentSyncId', 'parent'));
    expect(await category('parent'), isNull);
    expect(await category('child'), isNull);
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });

  test('partial acknowledgement waits for the last pending child', () async {
    final parent = await seed('parent');
    await editIcon(await seed('first', parentId: parent));
    await repo.createSubCategory(
        parentId: parent, name: 'New', kind: 'expense', syncId: 'second');
    deleteParent();
    await engine.pull('');
    await tracker.cleanupPushedChanges(retention: const Duration(days: -1));
    provider.reject = 'second';
    await expectLater(engine.pushUserGlobalEntities(), throwsException);
    expect((await category('second'))!.parentId, parent);
    expect((await tracker.getUnpushedChanges()).single.entitySyncId, 'second');
    provider.reject = null;
    expect(await engine.pushUserGlobalEntities(), 1);
    expect(await category('parent'), isNull);
    expect(await category('second'), isNull);
  });

  test('a second child edit in flight keeps the parent until its own ack',
      () async {
    final parent = await seed('parent');
    final child = await seed('child', parentId: parent);
    await editIcon(child);
    deleteParent();
    await engine.pull('');
    provider.duringPush = () => repo.updateCategory(child, name: 'Later');
    await engine.pushUserGlobalEntities();
    expect((await category('child'))!.name, 'Later');
    await engine.pushUserGlobalEntities();
    expect(provider.pushedBatches.last.single['payload'],
        containsPair('name', 'Later'));
    expect(await category('parent'), isNull);
  });

  test('newer parent upsert cancels the deferred delete', () async {
    final parent = await seed('parent');
    await editIcon(await seed('child', parentId: parent));
    deleteParent();
    await engine.pull('');
    provider.pushFakeChange(
        entityType: 'category',
        entitySyncId: 'parent',
        payload: {'name': 'Restored', 'kind': 'expense'});
    await engine.pull('');
    await engine.pushUserGlobalEntities();
    expect((await category('parent'))!.name, 'Restored');
    expect((await category('child'))!.parentId, parent);
  });

  test('a later local parent edit competes with the delete on its own receipt',
      () async {
    final parent = await seed('parent');
    await editIcon(await seed('child', parentId: parent));
    deleteParent();
    await engine.pull('');
    await repo.updateCategory(parent, name: 'Restored');
    await engine.pushUserGlobalEntities();
    expect((await category('parent'))!.name, 'Restored');
    expect((await category('child'))!.parentId, parent);
    expect(await tracker.getUnpushedChanges(), isEmpty);
  });

  test('a parent conflict waits for the child receipt in the same batch',
      () async {
    final parent = await seed('parent');
    await repo.updateCategory(parent, name: 'Changed');
    await editIcon(await seed('child', parentId: parent));
    provider.parentWinner = deleteParent();
    await engine.pull('');
    await expectLater(engine.pushUserGlobalEntities(), throwsException);
    expect(await category('parent'), isNull);
    expect(await category('child'), isNull);
    expect(await tracker.getUnpushedChanges(), isEmpty);
    expect(
        (await db.select(db.localChanges).get())
            .where((row) => row.deferredJson != null),
        isEmpty);
  });

  test('an unrelated pending edit does not block an ordinary cascade',
      () async {
    final parent = await seed('parent');
    await seed('child', parentId: parent);
    await editIcon(await seed('unrelated'));
    deleteParent();
    expect(await engine.pull(''), 1);
    expect(await category('parent'), isNull);
    expect(await category('child'), isNull);
    expect((await category('unrelated'))!.icon, 'vaccines');
  });
}
