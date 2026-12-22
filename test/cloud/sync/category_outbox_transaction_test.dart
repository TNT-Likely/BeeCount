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
  late LocalRepository repository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    tracker = ChangeTracker(db);
    repository = LocalRepository(db, changeTracker: tracker);
  });

  tearDown(() => db.close());

  Future<int> seedCategory(String syncId) => LocalRepository(db).createCategory(
        name: syncId,
        kind: 'expense',
        icon: 'train',
        syncId: syncId,
      );

  Future<Category?> category(String syncId) =>
      (db.select(db.categories)..where((row) => row.syncId.equals(syncId)))
          .getSingleOrNull();

  Future<void> failOutboxWrites() => db.customStatement('''
    CREATE TRIGGER fail_category_outbox BEFORE INSERT ON local_changes
    WHEN NEW.entity_type = 'category'
    BEGIN SELECT RAISE(ABORT, 'outbox write failed'); END
  ''');

  final outboxWriteFailure = throwsA(isA<Exception>().having(
      (error) => error.toString(), 'message', contains('outbox write failed')));

  Future<void> expectPendingChange(Category saved, String action) async {
    final changes = await tracker.getUnpushedChanges();
    expect(changes, hasLength(1));
    final change = changes.single;
    expect(change.entityType, 'category');
    expect(change.entityId, saved.id);
    expect(change.entitySyncId, saved.syncId);
    expect(change.ledgerId, 0);
    expect(change.action, action);
  }

  for (final mutation in ['name', 'icon', 'clear custom icon']) {
    test('$mutation rolls back on outbox failure and can be retried', () async {
      final id = await seedCategory('food');
      if (mutation == 'clear custom icon') {
        await LocalRepository(db).updateCategoryIcon(id,
            iconType: 'custom', customIconPath: 'custom_icons/food.png');
      }
      final before = (await category('food'))!;

      Future<void> edit() => switch (mutation) {
            'name' => repository.updateCategory(id, name: 'Edited'),
            'icon' => repository.updateCategoryIcon(id,
                iconType: 'material', icon: 'vaccines'),
            _ =>
              repository.clearCategoryCustomIcon(id, materialIcon: 'vaccines'),
          };

      await failOutboxWrites();
      await expectLater(edit(), outboxWriteFailure);
      expect(await category('food'), before);
      expect(await tracker.getUnpushedChanges(), isEmpty);

      await db.customStatement('DROP TRIGGER fail_category_outbox');
      await edit();
      final saved = (await category('food'))!;
      expect(saved, isNot(before));
      await expectPendingChange(saved, 'update');
    });
  }

  for (final isChild in [false, true]) {
    test('${isChild ? 'child' : 'root'} creation rolls back and can be retried',
        () async {
      final parentId = isChild ? await seedCategory('parent') : null;

      Future<int> create() => parentId == null
          ? repository.createCategory(
              name: 'New', kind: 'expense', syncId: 'new')
          : repository.createSubCategory(
              parentId: parentId, name: 'New', kind: 'expense', syncId: 'new');

      await failOutboxWrites();
      await expectLater(create(), outboxWriteFailure);
      expect(await category('new'), isNull);
      if (isChild) expect((await category('parent'))!.id, parentId);
      expect(await tracker.getUnpushedChanges(), isEmpty);

      await db.customStatement('DROP TRIGGER fail_category_outbox');
      final id = await create();
      final saved = (await category('new'))!;
      expect(saved.id, id);
      expect(saved.parentId, parentId);
      await expectPendingChange(saved, 'create');
    });
  }
}
