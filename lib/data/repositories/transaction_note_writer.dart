/// 一次提交同一账本中选定交易的备注及必要的待推记录。
abstract interface class TransactionNoteWriter {
  /// [note] 为 null 时清空。全部成功后返回选中笔数，失败时整批回滚。
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  });
}
