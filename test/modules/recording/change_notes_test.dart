import 'package:beecount/data/repositories/transaction_repository.dart';
import 'package:beecount/modules/recording/recording.dart';
import 'package:flutter_test/flutter_test.dart';

class _Writer extends Fake implements TransactionRepository {
  final calls = <(int, Set<int>, String?)>[];
  Object? error;

  @override
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  }) async {
    calls.add((ledgerId, transactionIds, note));
    if (error != null) throw error!;
    return transactionIds.length;
  }
}

void main() {
  final writer = _Writer();
  final change = ChangeNotes(writer);

  setUp(() {
    writer.calls.clear();
    writer.error = null;
  });

  test('空选择直接返回，不访问存储', () async {
    expect(await change(ledgerId: 9, transactionIds: [], note: ' n '), 0);
    expect(writer.calls, isEmpty);
  });

  test('一次提交按原顺序去重，固定选择，保留备注内部空白', () async {
    final ids = [4, 1, 4];
    final result = change(ledgerId: 9, transactionIds: ids, note: '  a  b\n ');
    ids.clear();
    expect(await result, 2);
    final (ledgerId, selected, note) = writer.calls.single;
    expect(ledgerId, 9);
    expect(selected.toList(), [4, 1]);
    expect(() => selected.add(3), throwsUnsupportedError);
    expect(note, 'a  b');
  });

  test('提交空白明确清空', () async {
    await change(ledgerId: 8, transactionIds: [4], note: ' \t　\n');
    expect(writer.calls.single.$3, isNull);
  });

  test('失败原样交还调用方，不拆单重试', () async {
    final failure = StateError('outbox');
    writer.error = failure;
    await expectLater(change(ledgerId: 8, transactionIds: [1, 2], note: 'a'),
        throwsA(same(failure)));
    expect(writer.calls, hasLength(1));
  });
}
