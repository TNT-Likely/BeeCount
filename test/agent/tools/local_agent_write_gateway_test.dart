import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/agent/tools/local_agent_tools.dart';
import 'package:beecount/agent/tools/local_agent_write_gateway.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart' hide AgentToolCall;
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:agentcore/agentcore.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late BeeDatabase database;
  late LocalRepository repository;
  late BeeCountLocalAgentWriteGateway gateway;
  late int ledgerId;
  late int foodId;
  late int travelId;
  late int cashId;
  late int cardId;

  setUp(() async {
    database = BeeDatabase.forTesting(NativeDatabase.memory());
    repository = LocalRepository(database);
    gateway = BeeCountLocalAgentWriteGateway(repository, database);
    ledgerId = await repository.createLedger(name: '生活');
    foodId = await repository.createCategory(name: '餐饮', kind: 'expense');
    travelId = await repository.createCategory(name: '旅行', kind: 'expense');
    cashId = await repository.createAccount(
      ledgerId: ledgerId,
      name: '现金',
    );
    cardId = await repository.createAccount(
      ledgerId: ledgerId,
      name: '银行卡',
    );
  });

  tearDown(() => database.close());

  Future<int> addTransaction({
    int? ledger,
    double amount = 35,
  }) =>
      repository.addTransaction(
        ledgerId: ledger ?? ledgerId,
        type: 'expense',
        amount: amount,
        categoryId: foodId,
        accountId: cashId,
        happenedAt: DateTime(2026, 11, 29, 12),
        note: '午饭',
      );

  test('updates only the requested fields and returns persisted transaction',
      () async {
    final transactionId = await addTransaction();
    final newDate = DateTime(2026, 11, 28, 18, 30);

    final result = await gateway.updateTransaction(
      ledgerId: ledgerId,
      input: AgentTransactionUpdateInput(
        transactionId: transactionId,
        amount: 48,
        categoryId: travelId,
        accountId: cardId,
        happenedAt: newDate,
        note: '车票',
        excludeFromStats: true,
      ),
    );

    expect(result['success'], isTrue);
    final updated = await repository.getTransactionById(transactionId);
    expect(updated!.amount, 48);
    expect(updated.categoryId, travelId);
    expect(updated.accountId, cardId);
    expect(updated.happenedAt, newDate);
    expect(updated.note, '车票');
    expect(updated.excludeFromStats, isTrue);
    expect(updated.excludeFromBudget, isFalse);
    expect(result['transaction'], {
      'id': transactionId,
      'ledgerId': ledgerId,
      'type': 'expense',
      'amount': 48.0,
      'ledgerAmount': 48.0,
      'currency': 'CNY',
      'ledgerCurrency': 'CNY',
      'category': {'id': travelId, 'name': '旅行'},
      'account': {'id': cardId, 'name': '银行卡', 'currency': 'CNY'},
      'toAccount': null,
      'tags': [],
      'excludeFromStats': true,
      'excludeFromBudget': false,
      'happenedAt': newDate.toIso8601String(),
      'note': '车票',
    });
  });

  test('rejects cross-ledger IDs and invalid updates without writing',
      () async {
    final otherLedger = await repository.createLedger(name: '其他');
    final transactionId = await addTransaction(ledger: otherLedger);

    final crossLedger = await gateway.updateTransaction(
      ledgerId: ledgerId,
      input: AgentTransactionUpdateInput(
        transactionId: transactionId,
        amount: 99,
      ),
    );
    final invalid = await gateway.updateTransaction(
      ledgerId: ledgerId,
      input: AgentTransactionUpdateInput(
        transactionId: transactionId,
        amount: -1,
      ),
    );

    expect(crossLedger['error'], 'transaction_not_found');
    expect(invalid['error'], 'invalid_amount');
    expect((await repository.getTransactionById(transactionId))!.amount, 35);
  });

  test('scales the existing native amount when an amount is corrected',
      () async {
    final usdId = await repository.createAccount(
      ledgerId: ledgerId,
      name: '美元现金',
      currency: 'USD',
    );
    final transactionId = await repository.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 10,
      categoryId: foodId,
      accountId: usdId,
      happenedAt: DateTime(2026, 11, 29),
      currencyCode: 'USD',
      nativeAmount: 72,
    );

    final result = await gateway.updateTransaction(
      ledgerId: ledgerId,
      input: AgentTransactionUpdateInput(
        transactionId: transactionId,
        amount: 20,
      ),
    );

    expect(result['success'], isTrue);
    expect((await repository.getTransactionById(transactionId))!.nativeAmount,
        144);
  });

  test('creates top-level and child categories and rejects duplicates',
      () async {
    final parent = await gateway.createCategory(
      ledgerId: ledgerId,
      input: const AgentCategoryWriteInput(
        name: '宠物',
        kind: 'expense',
        icon: 'pets',
      ),
    );
    expect(parent['success'], isTrue);
    final parentId = (parent['category'] as Map)['id'] as int;

    final child = await gateway.createCategory(
      ledgerId: ledgerId,
      input: AgentCategoryWriteInput(
        name: '猫粮',
        kind: 'expense',
        parentId: parentId,
      ),
    );
    final duplicate = await gateway.createCategory(
      ledgerId: ledgerId,
      input: const AgentCategoryWriteInput(name: '宠物', kind: 'expense'),
    );
    final mismatchedParent = await gateway.createCategory(
      ledgerId: ledgerId,
      input: AgentCategoryWriteInput(
        name: '工资补贴',
        kind: 'income',
        parentId: parentId,
      ),
    );

    expect(child['success'], isTrue);
    expect(child['level'], 2);
    expect(child['parentId'], parentId);
    expect(duplicate['error'], 'category_already_exists');
    expect(mismatchedParent['error'], 'not_found');
    expect(await repository.getCategoryById(parentId), isNotNull);
  });

  test('registers write tools with bounded current-ledger arguments', () async {
    final tools = LocalAgentTools(
      scope: const AgentScope(id: 'write-test', ledgerId: 1),
      gateway: _FakeWriteGateway(),
    ).build();

    final invalid = await tools['update_transaction']!.execute(
      AgentToolCall(name: 'update_transaction'),
    );
    expect(invalid['error'], 'invalid_transaction_id');

    final created = await tools['create_category']!.execute(
      AgentToolCall(
        name: 'create_category',
        arguments: const {'name': '医疗', 'kind': 'expense'},
      ),
    );
    expect(created['success'], isTrue);
    expect(created['ledgerId'], 1);
  });

  test('registers category and transaction writes for cloud sync', () async {
    final tracker = ChangeTracker(database);
    final trackedRepository = LocalRepository(database, changeTracker: tracker);
    final trackedGateway =
        BeeCountLocalAgentWriteGateway(trackedRepository, database);
    final transactionId = await trackedRepository.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 35,
      categoryId: foodId,
      happenedAt: DateTime(2026, 11, 29),
    );
    final before = await tracker.getUnpushedChanges();

    await trackedGateway.createCategory(
      ledgerId: ledgerId,
      input: const AgentCategoryWriteInput(name: '医疗', kind: 'expense'),
    );
    await trackedGateway.updateTransaction(
      ledgerId: ledgerId,
      input: AgentTransactionUpdateInput(
        transactionId: transactionId,
        note: '已核对',
      ),
    );

    final changes = await tracker.getUnpushedChanges();
    final added = changes.skip(before.length);
    expect(
      added.any((change) =>
          change.entityType == 'category' && change.action == 'create'),
      isTrue,
    );
    expect(
      added.any((change) =>
          change.entityType == 'transaction' && change.action == 'update'),
      isTrue,
    );
  });
}

final class _FakeWriteGateway implements LocalAgentToolGateway {
  @override
  Future<Map<String, Object?>> createCategory({
    required int ledgerId,
    required AgentCategoryWriteInput input,
  }) async =>
      {'success': true, 'ledgerId': ledgerId};

  @override
  Future<Map<String, Object?>> updateTransaction({
    required int ledgerId,
    required AgentTransactionUpdateInput input,
  }) async =>
      {'success': true};

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
