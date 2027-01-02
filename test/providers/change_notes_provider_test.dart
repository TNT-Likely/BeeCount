import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/base_repository.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/providers/recording/change_notes_provider.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _UnsupportedRepository extends Fake implements BaseRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<LocalRepository> createRepository({required bool tracked}) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final ledgerId = await db.into(db.ledgers).insert(
        LedgersCompanion.insert(name: 'A', syncId: const Value('ledger-a')));
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        ledgerId: ledgerId,
        type: 'expense',
        amount: 1,
        syncId: const Value('tx')));
    return LocalRepository(db,
        changeTracker: tracked ? ChangeTracker(db) : null);
  }

  test('主容器、子容器和切换后的操作均使用当前仓储及其追踪策略', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await createRepository(tracked: false);
    final next = await createRepository(tracked: true);
    final root = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(first),
    ]);
    addTearDown(root.dispose);
    final child = ProviderContainer(parent: root, overrides: [
      repositoryProvider.overrideWithValue(next),
    ]);
    addTearDown(child.dispose);
    final local = root.read(changeNotesProvider);
    await local(ledgerId: 1, transactionIds: [1], note: 'local');
    await child.read(changeNotesProvider)(
        ledgerId: 1, transactionIds: [1], note: 'child');
    expect((await first.getTransactionById(1))!.note, 'local');
    expect((await next.getTransactionById(1))!.note, 'child');
    root.updateOverrides([repositoryProvider.overrideWithValue(next)]);
    await root.read(changeNotesProvider)(
        ledgerId: 1, transactionIds: [1], note: 'switched');
    expect((await first.getTransactionById(1))!.note, 'local');
    expect((await next.getTransactionById(1))!.note, 'switched');
    expect(await first.db.select(first.db.localChanges).get(), isEmpty);
    expect(await next.db.select(next.db.localChanges).get(), hasLength(2));
  });

  test('替身缺少备注能力时拒绝操作，不访问默认数据库', () {
    var opened = false;
    final scope = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(_UnsupportedRepository()),
      databaseProvider.overrideWith((ref) {
        opened = true;
        throw StateError('Unexpected fallback');
      }),
    ]);
    addTearDown(scope.dispose);
    expect(() => scope.read(changeNotesProvider), throwsUnsupportedError);
    expect(opened, isFalse);
  });
}
