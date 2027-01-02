import 'package:flutter/foundation.dart' show setEquals;
import '../../../../data/db.dart';
import '../../../../data/repositories/base_repository.dart';
import '../../../../data/repositories/local/local_repository.dart';
import '../../../../utils/shared_ledger_picker_filter.dart';

enum TagBatchAction { append, remove, replace, clear }

class TagBatchPlan {
  TagBatchPlan(this.action, Map<int, Set<int>> snapshot, Set<int> selected)
      : before = {
          for (final row in snapshot.entries)
            row.key: Set<int>.unmodifiable(row.value)
        } {
    if (action != TagBatchAction.clear && selected.isEmpty) return;
    for (final row in before.entries) {
      final old = row.value;
      final next = switch (action) {
        TagBatchAction.append => old.union(selected),
        TagBatchAction.remove => old.difference(selected),
        TagBatchAction.replace => {...selected},
        TagBatchAction.clear => <int>{},
      };
      if (setEquals(old, next)) continue;
      added += next.difference(old).length;
      removed += old.difference(next).length;
      changes[row.key] = next;
    }
  }
  final TagBatchAction action;
  final Map<int, Set<int>> before;
  final changes = <int, Set<int>>{};
  int added = 0, removed = 0;
}

/// Financial values and relationships are deliberately absent from these writes.
/// The UI owns confirmation and selection; the binding rechecks scope at commit.
class TransactionBatchBinding {
  const TransactionBatchBinding(this.repository);
  final BaseRepository repository;

  Future<int> applyTags(int ledgerId, TagBatchPlan plan) async {
    final repo = repository;
    if (plan.changes.isEmpty) return 0;
    Future<int> run() async {
      final current =
          await repo.getTagsForTransactions(plan.before.keys.toList());
      for (final row in plan.before.entries) {
        if (!setEquals(row.value,
            (current[row.key] ?? const <Tag>[]).map((t) => t.id).toSet())) {
          throw StateError('Tag preview has changed');
        }
      }
      return _edit(
          ledgerId: ledgerId,
          transactionIds: plan.changes.keys,
          update: (tx) {
            final ids = plan.changes[tx.id]!.toList();
            if (repo is LocalRepository)
              return repo.updateTransactionTags(
                  transactionId: tx.id,
                  tagIds: ids,
                  operation: plan.action.name);
            return repo.updateTransactionTags(
                transactionId: tx.id, tagIds: ids);
          });
    }

    return repo is LocalRepository ? repo.db.transaction(run) : run();
  }

  Future<int> replaceTags(
      {required int ledgerId,
      required Iterable<int> transactionIds,
      required Iterable<int> tagIds}) async {
    final ids = tagIds.toSet();
    final repo = repository;
    var available = await repo.getAllTags();
    if (repo is LocalRepository) {
      final scope = await repo.db.loadLedgerPickerContext(ledgerId);
      available = await repo.db.filterTagsForLedger(available, scope);
    }
    final byId = {for (final tag in available) tag.id: tag};
    if (ids.any((id) => !byId.containsKey(id))) {
      throw StateError('The selected tag is no longer available');
    }
    return _edit(
        ledgerId: ledgerId,
        transactionIds: transactionIds,
        validate: (transactions) {
          if (ids.any((id) => id < 0) &&
              (repo is! LocalRepository ||
                  transactions.any((t) => t.syncId == null))) {
            throw StateError(
                'Shared tags require a synchronized transaction identity');
          }
        },
        update: (transaction) => repo.updateTransactionTags(
            transactionId: transaction.id, tagIds: ids.toList()));
  }

  Future<int> replaceNotes({
    required int ledgerId,
    required Iterable<int> transactionIds,
    required String note,
  }) =>
      _edit(
          ledgerId: ledgerId,
          transactionIds: transactionIds,
          update: (transaction) => repository.updateTransactionFields(
              id: transaction.id,
              writeNote: true,
              note: note.trim().isEmpty ? null : note.trim()));

  Future<int> changeCategory({
    required int ledgerId,
    required Iterable<int> transactionIds,
    required Category category,
  }) =>
      _edit(
          ledgerId: ledgerId,
          transactionIds: transactionIds,
          category: category,
          update: (transaction) => repository.updateTransactionFields(
              id: transaction.id,
              writeCategory: true,
              categoryId: category.id < 0 ? null : category.id,
              categorySyncIdOverride:
                  category.id < 0 ? category.syncId : null));

  Future<int> _edit({
    required int ledgerId,
    required Iterable<int> transactionIds,
    required Future<void> Function(Transaction) update,
    Category? category,
    void Function(List<Transaction>)? validate,
  }) async {
    final ids = transactionIds.toSet();
    if (ids.isEmpty) return 0;
    Future<int> run() async {
      final transactions = <Transaction>[];
      for (final id in ids) {
        final transaction = await repository.getTransactionById(id);
        if (transaction == null || transaction.ledgerId != ledgerId) {
          throw StateError('Batch selection changed or crossed ledger scope');
        }
        transactions.add(transaction);
      }
      validate?.call(transactions);
      if (category != null) {
        if (transactions
            .any((t) => t.type == 'transfer' || t.type != category.kind)) {
          throw StateError(
              'The selected transaction types cannot use this category');
        }
        var available = (await repository.getAllCategories())
            .where((c) => c.kind == category.kind)
            .toList();
        final repo = repository;
        if (repo is LocalRepository) {
          final scope = await repo.db.loadLedgerPickerContext(ledgerId);
          available = await repo.db.filterCategoriesForLedger(available, scope,
              kind: category.kind, topLevelOnly: false);
        }
        if (!available
            .any((c) => c.id == category.id && c.syncId == category.syncId)) {
          throw StateError('The selected category is no longer available');
        }
      }
      for (final transaction in transactions) {
        await update(transaction);
      }
      return transactions.length;
    }

    final repo = repository;
    return repo is LocalRepository ? repo.db.transaction(run) : run();
  }
}
