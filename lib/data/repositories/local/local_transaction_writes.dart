part of 'local_repository.dart';

/// 始终从原仓储取得当前追踪策略。外部只拿到备注写入能力。
final class _LocalTransactionWrites implements TransactionNoteWriter {
  _LocalTransactionWrites(this._repo);

  final LocalRepository _repo;

  @override
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  }) async {
    if (transactionIds.isEmpty) return 0;
    final ids = transactionIds.toList(growable: false);
    final db = _repo.db;
    final tracker = _repo.changeTracker;
    if (tracker != null && !identical(db, tracker.db)) {
      throw StateError('Transaction tracker belongs to a different database');
    }

    return db.transaction(() async {
      final ledger = await _repo._ledgerRepo.getLedgerById(ledgerId);
      if (ledger == null ||
          ledgerId <= 0 ||
          (ledger.isShared &&
              !const {'owner', 'editor'}.contains(ledger.myRole))) {
        throw StateError('Ledger unavailable or read-only');
      }
      // 个人账本首次全量推送时可补齐账本标识，共享账本必须已有远端身份。
      if (tracker != null &&
          ledger.isShared &&
          (ledger.syncId ?? '').trim().isEmpty) {
        throw StateError('Missing shared ledger identity');
      }

      // 先核完所有分块再写，避免逐笔读取交易及其关联数据。
      final tx = db.transactions;
      final syncIds = <int, String>{};
      final seen = <String>{};
      for (final chunk in ids.slices(sqliteWriteBatchSize)) {
        final rows = await (db.selectOnly(tx)
              ..addColumns([tx.id, tx.syncId])
              ..where(tx.ledgerId.equals(ledgerId) & tx.id.isIn(chunk)))
            .get();
        if (rows.length != chunk.length) {
          throw StateError('Batch selection changed or crossed ledger scope');
        }
        if (tracker == null) continue;
        for (final row in rows) {
          final syncId = row.read(tx.syncId);
          if (syncId == null || syncId.trim().isEmpty || !seen.add(syncId)) {
            throw StateError('Missing or ambiguous transaction identity');
          }
          syncIds[row.read(tx.id)!] = syncId;
        }
      }

      final patch = TransactionsCompanion(note: d.Value(note));
      for (final chunk in ids.slices(sqliteWriteBatchSize)) {
        final count = await (db.update(tx)
              ..where((t) => t.ledgerId.equals(ledgerId) & t.id.isIn(chunk)))
            .write(patch);
        if (count != chunk.length) {
          throw StateError('Incomplete transaction note update');
        }
      }
      if (tracker != null) {
        // 与原来的逐笔 updateTransactionFields 一致，登记整笔更新。
        await tracker.recordLedgerChanges(
          ledgerId: ledgerId,
          changes: ids.map((id) => LedgerChange(
                entityType: 'transaction',
                entityId: id,
                entitySyncId: syncIds[id]!,
                action: 'update',
              )),
        );
      }
      if (!identical(tracker, _repo.changeTracker)) {
        throw StateError('Transaction tracking changed during the batch');
      }
      return ids.length;
    });
  }
}
