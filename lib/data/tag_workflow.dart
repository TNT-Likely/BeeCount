import 'dart:convert';

import 'package:drift/drift.dart' as d;

import 'db.dart';

/// A preview includes identities, not only counts. A changed reference with
/// the same count must invalidate confirmation as well.
class TagImpact {
  TagImpact(
      this.source, this.target, this.transactions, this.rules, this.duplicates);
  final Tag source;
  final Tag? target;
  final Map<int, List<int>> transactions;
  final List<RecurringTransaction> rules;
  final int duplicates;
  int get count => transactions.values.fold(0, (n, ids) => n + ids.length);
  String get revision => jsonEncode([
        for (final tag in [source, if (target != null) target!])
          [tag.id, tag.syncId, tag.name],
        for (final entry in transactions.entries) [entry.key, entry.value],
        for (final r in rules)
          [
            r.id,
            r.tagSyncIds,
            r.enabled,
            r.cloudHandoffKey,
            r.updatedAt.toIso8601String()
          ],
        duplicates,
      ]);
}

extension TagWorkflowData on BeeDatabase {
  Future<void> resolvePendingTag(String key, int tagId) async {
    final pending = await customSelect(
        'SELECT 1 FROM pending_tag_links WHERE tag_key=? LIMIT 1',
        variables: [d.Variable.withString(key)]).getSingleOrNull();
    if (pending == null) return;
    await customUpdate(
        'INSERT INTO transaction_tags(transaction_id,tag_id) '
        'SELECT p.transaction_id,? FROM pending_tag_links p JOIN transactions t ON t.id=p.transaction_id '
        "JOIN ledgers l ON t.ledger_id=l.id WHERE p.tag_key=? AND (l.is_shared=0 OR l.my_role='owner') "
        'AND NOT EXISTS (SELECT 1 FROM transaction_tags x WHERE x.transaction_id=p.transaction_id AND x.tag_id=?)',
        variables: [
          d.Variable.withInt(tagId),
          d.Variable.withString(key),
          d.Variable.withInt(tagId)
        ],
        updates: {
          transactionTags
        });
    await customStatement(
        'DELETE FROM pending_tag_links WHERE tag_key=?', [key]);
  }

  Future<List<RecurringTransaction>> tagRules() async {
    final rows = await (select(recurringTransactions)
          ..where((r) => r.tagSyncIdsJson.isNotNull() & r.cloudRuleId.isNull())
          ..orderBy([(r) => d.OrderingTerm.asc(r.id)]))
        .get();
    // Owner and member tag IDs belong to different dictionaries.
    final own = (await (select(ledgers)
              ..where((l) => l.isShared.not() | l.myRole.equals('owner')))
            .get())
        .map((l) => l.id)
        .toSet();
    return rows.where((r) => own.contains(r.ledgerId)).toList();
  }

  Future<Map<String, int>> ruleCounts() async {
    final counts = <String, int>{};
    for (final rule in await tagRules()) {
      for (final id in rule.tagSyncIds.toSet()) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    return counts;
  }

  Future<TagImpact> tagImpact(int source, {int? target}) async {
    if (source <= 0 || target == source || (target != null && target <= 0))
      throw StateError('Invalid tag selection');
    final values = await (select(tags)
          ..where((t) => t.id.isIn([source, if (target != null) target])))
        .get();
    final from = values.singleWhere((t) => t.id == source);
    final dest =
        target == null ? null : values.singleWhere((t) => t.id == target);
    final refs = await customSelect(
        'SELECT DISTINCT t.ledger_id, t.id, EXISTS(SELECT 1 FROM transaction_tags dst '
        'WHERE dst.transaction_id=t.id AND dst.tag_id=?) AS duplicate '
        'FROM transaction_tags a JOIN transactions t ON t.id=a.transaction_id '
        'WHERE a.tag_id=? ORDER BY t.ledger_id,t.id',
        variables: [
          d.Variable.withInt(target ?? -1),
          d.Variable.withInt(source)
        ]).get();
    final grouped = <int, List<int>>{};
    for (final row in refs) {
      (grouped[row.read<int>('ledger_id')] ??= []).add(row.read<int>('id'));
    }
    final used = (await tagRules())
        .where((r) => r.tagSyncIds.contains(from.syncId))
        .toList();
    final duplicates = refs.where((r) => r.read<int>('duplicate') == 1).length +
        used.where((r) => r.tagSyncIds.contains(dest?.syncId)).length;
    return TagImpact(from, dest, grouped, used, duplicates);
  }

  /// Used for both an acknowledged remote change and a pure local command.
  /// All writes and Drift invalidations participate in the same transaction.
  Future<void> applyTagImpact(TagImpact preview, {bool remote = false}) =>
      transaction(() async {
        final current =
            await tagImpact(preview.source.id, target: preview.target?.id);
        if (current.revision != preview.revision ||
            (!remote && current.rules.any((r) => r.cloudHandoffKey != null))) {
          throw StateError('Tag references changed');
        }
        final from = current.source;
        final to = current.target;
        if (to != null) {
          await customUpdate(
              'INSERT INTO transaction_tags(transaction_id,tag_id) '
              'SELECT DISTINCT a.transaction_id, ? FROM transaction_tags a WHERE a.tag_id=? '
              'AND NOT EXISTS(SELECT 1 FROM transaction_tags b WHERE b.transaction_id=a.transaction_id AND b.tag_id=?)',
              variables: [
                d.Variable.withInt(to.id),
                d.Variable.withInt(from.id),
                d.Variable.withInt(to.id)
              ],
              updates: {
                transactionTags
              });
        }
        for (final rule in current.rules) {
          if (to != null && to.syncId == null)
            throw StateError('Missing tag identity');
          final ids = <String>{
            for (final id in rule.tagSyncIds)
              if (id != from.syncId) id else if (to != null) to.syncId!,
          };
          await (update(recurringTransactions)
                ..where((r) => r.id.equals(rule.id)))
              .write(RecurringTransactionsCompanion(
                  tagSyncIdsJson: d.Value(jsonEncode(ids.toList())),
                  updatedAt: d.Value(DateTime.now())));
        }
        if (from.syncId != null) {
          await customStatement(
              'DELETE FROM tag_preferences WHERE tag_key=?', [from.syncId]);
        }
        await (delete(transactionTags)..where((r) => r.tagId.equals(from.id)))
            .go();
        await (delete(tags)..where((t) => t.id.equals(from.id))).go();
      });

  Future<List<Tag>> recentTagsInLedger(int id, {int limit = 6}) async {
    final rows = await customSelect(
        'SELECT t.* FROM tags t JOIN transaction_tags x ON x.tag_id=t.id '
        'JOIN transactions b ON b.id=x.transaction_id WHERE b.ledger_id=? '
        'GROUP BY t.id ORDER BY MAX(b.happened_at) DESC, MAX(b.id) DESC,t.id LIMIT ?',
        variables: [d.Variable.withInt(id), d.Variable.withInt(limit)],
        readsFrom: {tags, transactions, transactionTags}).get();
    return rows.map((r) => tags.map(r.data)).toList();
  }
}
