import '../../../data/repositories/transaction_note_writer.dart';

/// 一次确认对应一次原子写入。取消时由调用方跳过，提交空白表示清空。
final class ChangeNotes {
  const ChangeNotes(this._writer);

  final TransactionNoteWriter _writer;

  Future<int> call({
    required int ledgerId,
    required Iterable<int> transactionIds,
    required String note,
  }) async {
    final ids = Set<int>.unmodifiable(transactionIds);
    if (ids.isEmpty) return 0;
    final trimmed = note.trim();
    return _writer.replaceNotesAtomically(
      ledgerId: ledgerId,
      transactionIds: ids,
      note: trimmed.isEmpty ? null : trimmed,
    );
  }
}
