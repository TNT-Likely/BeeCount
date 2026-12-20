import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/cloud/sync/transaction_sync_payload.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late LocalRepository repo;
  late int ledgerId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    repo = LocalRepository(db);
    ledgerId = await repo.createLedger(name: '分类验收', currency: 'CNY');
  });

  Future<Transaction> record(
    String? category, {
    String note = '高铁票',
    BillType type = BillType.expense,
  }) async {
    final id = await BillCreationService(repo).createFromBill(
      bill: BillInfo(
        amount: 30,
        time: DateTime(2026, 12, 20),
        category: category,
        note: note,
        type: type,
      ),
      ledgerId: ledgerId,
      autoAddTags: false,
    );
    return (await repo.getTransactionById(id!))!;
  }

  test('通用分类只参与兜底，具体的备注规则优先', () async {
    final beauty = await repo.createCategory(name: '美容', kind: 'expense');
    final dining = await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createCategory(name: '其他', kind: 'expense');

    expect((await record('其他服务', note: '理发')).categoryId, beauty);
    expect((await record('其他', note: '理发')).categoryId, beauty);
    expect(
      (await record(null, note: '和同事吃火锅，其他费用另算')).categoryId,
      dining,
    );
  });

  test('具体的「其他娱乐」仍然可以精确匹配', () async {
    final parent = await repo.createCategory(name: '娱乐', kind: 'expense');
    final child = await repo.createSubCategory(
        name: '其他娱乐', kind: 'expense', parentId: parent);
    final generic = await repo.createCategory(name: '其他', kind: 'expense');

    expect((await record('其他娱乐')).categoryId, child);
    expect((await record('其他')).categoryId, generic);
  });

  for (final name in ['杂项', '雜項', 'Other']) {
    test('沿用已有的一级「$name」及其交易引用', () async {
      final parent = await repo.createCategory(name: '餐饮', kind: 'expense');
      await repo.createSubCategory(
          name: '其他', kind: 'expense', parentId: parent);
      final generic = await repo.createCategory(name: name, kind: 'expense');
      final before = await repo.getAllCategories();

      expect((await record('高铁票')).categoryId, generic);
      expect(await repo.getAllCategories(), before);
    });
  }

  test('只有同名子类或含泛称的分类时，保存未分类交易', () async {
    final parent = await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createSubCategory(name: '其他', kind: 'expense', parentId: parent);
    await repo.createCategory(name: 'Other Services', kind: 'expense');

    for (final input in ['其他', '高铁票']) {
      final tx = await record(input);
      expect(tx.categoryId, isNull);
      expect(tx.categorySyncIdOverride, isNull);
      expect(tx.amount, 30);
      final payload = await serializeTransactionForSync(db, tx, null);
      expect(payload, isNot(contains('categoryId')));
      expect(payload['categoryName'], isNull);
    }
  });

  test('收入只复用收入侧的一级通用分类', () async {
    await repo.createCategory(name: '其他', kind: 'expense');
    await repo.createCategory(name: '工资', kind: 'income');
    expect((await record('稿费', type: BillType.income)).categoryId, isNull);

    final income = await repo.createCategory(name: '其他', kind: 'income');
    expect((await record('稿费', type: BillType.income)).categoryId, income);
  });

  test('多个通用分类并存时，允许明确同名，其余留空', () async {
    await repo.createCategory(name: '杂项', kind: 'expense');
    final other = await repo.createCategory(name: 'Other', kind: 'expense');

    expect((await record(' oThEr ')).categoryId, other);
    expect((await record('高铁票')).categoryId, isNull);
  });

  test('共享账本只使用所属账本的分类镜像', () async {
    await repo.createCategory(name: '其他', kind: 'expense');
    await (db.update(db.ledgers)..where((l) => l.id.equals(ledgerId))).write(
      const LedgersCompanion(
        isShared: Value(true),
        myRole: Value('editor'),
        syncId: Value('shared-ledger'),
      ),
    );
    final unassigned = await record('高铁票');
    expect(unassigned.categoryId, isNull);
    expect(unassigned.categorySyncIdOverride, isNull);

    await db.customStatement('''
      INSERT INTO shared_ledger_categories
        (ledger_sync_id, sync_id, name, kind, level, sort_order, updated_at)
      VALUES ('shared-ledger', 'owner-misc', '雜項', 'expense', 1, 0, 0)
    ''');
    final assigned = await record('高铁票');
    expect(assigned.categoryId, isNull);
    expect(assigned.categorySyncIdOverride, 'owner-misc');

    final payload =
        await serializeTransactionForSync(db, assigned, 'shared-ledger');
    expect(payload['categoryId'], 'owner-misc');
    expect(payload['categoryName'], '雜項');
  });
}
