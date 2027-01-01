import 'package:drift/drift.dart' show Variable;
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../cloud/recurring/recurring_handoff.dart';
import '../../cloud/recurring/recurring_rule_cache.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart' show StringCharacters;
import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/local/local_category_repository.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../utils/shared_ledger_picker_filter.dart';

typedef CategoryInput = ({String name, String? icon});
typedef CategoryUsage = ({int ledgerId, String name, int count});

/// One snapshot for the confirmation UI and a fresh one inside the write lock.
/// A parent's own count is deliberately separate from its children's counts.
class CategorySnapshot {
  CategorySnapshot(
      this.all, this.counts, this.budgets, this.rules, this.drafts);
  final List<Category> all;
  final Map<int, int> counts;
  final Set<int> budgets, rules, drafts;
  late final byId = {for (final c in all) c.id: c};
  late final parents = all.map((c) => c.parentId).whereType<int>().toSet();
  late final protectedIds = _protected();

  Set<int> _protected() {
    final ids = <int>{
      ...budgets,
      ...rules,
      ...drafts,
      for (final e in counts.entries)
        if (e.value > 0) e.key,
      for (final c in all)
        if (!{'expense', 'income'}.contains(c.kind)) c.id
    };
    for (final c in all) {
      if (c.parentId != null &&
          (ids.contains(c.id) ||
              c.kind != byId[c.parentId]?.kind ||
              c.level != 2)) {
        ids.add(c.parentId!);
      }
    }
    return ids;
  }

  bool canMove(Category c) =>
      c.id > 0 &&
      !parents.contains(c.id) &&
      !budgets.contains(c.id) &&
      !rules.contains(c.id) &&
      !drafts.contains(c.id) &&
      (c.kind == 'income' || c.kind == 'expense');

  List<Category> family(int id) =>
      all.where((c) => c.id == id || c.parentId == id).toList();

  void checkDeletion(List<Category> approved) {
    final ids = approved.map((c) => c.id).toSet();
    if (approved.any((c) => byId[c.id] != c || protectedIds.contains(c.id)) ||
        all.any((c) => ids.contains(c.parentId) && !ids.contains(c.id))) {
      throw const CategoryChanged();
    }
  }
}

class CategoryChanged implements Exception {
  const CategoryChanged();
}

/// All mutations go through the local repository so outbox and rows commit together.
class CategoryLibrary {
  CategoryLibrary(this.repo, this.db, {this.cloud});
  final BeeCountCloudProvider? cloud;
  final BaseRepository repo;
  final BeeDatabase db;

  // Never probe the server on a local write. Restrict cached rules to this
  // account and owned ledgers. Local templates are checked independently.
  Future<Set<String>> _cachedCategoryIds() async {
    final api = cloud;
    final auth = api?.auth;
    if (api == null || auth is! BeeCountCloudAuthService) return {};
    final user = auth.currentUserId;
    if (user == null) return {};
    final prefs = await SharedPreferences.getInstance();
    final ids = <String>{};
    for (final ledger in await repo.getAllLedgers()) {
      if (ledger.isShared && ledger.myRole != 'owner') continue;
      final scope = ruleScope(api, user, ledger.syncId ?? ledger.id.toString());
      final book = readCachedRuleBook(prefs, api, ledger, scope);
      if (book == null) continue;
      for (final rule in book.rules) {
        final id = recurringReference(rule.tx, 'category_id');
        if (id != null) ids.add(id);
      }
    }
    if (auth.currentUserId != user) throw const CategoryChanged();
    return ids;
  }

  Future<CategorySnapshot> snapshot() async {
    final rows = await db.customSelect("""
      SELECT category_id, 'budget' AS origin FROM budgets WHERE category_id IS NOT NULL
      UNION ALL SELECT category_id, 'rule' FROM recurring_transactions WHERE category_id IS NOT NULL
      UNION ALL SELECT category_id, 'draft' FROM ai_recognition_drafts
        WHERE category_id IS NOT NULL AND status IN ('pending','confirming')
    """).get();
    Set<int> ids(String origin) => {
          for (final row in rows)
            if (row.read<String>('origin') == origin)
              row.read<int>('category_id')
        };
    final all = await repo.getAllCategories();
    final cached = await _cachedCategoryIds();
    final rules = ids('rule')
      ..addAll(all.where((c) => cached.contains(c.syncId)).map((c) => c.id));
    return CategorySnapshot(all, await repo.getAllCategoryTransactionCounts(),
        ids('budget'), rules, ids('draft'));
  }

  Future<List<CategoryUsage>> usage(int categoryId) async {
    final rows = await db.customSelect('''
      SELECT t.ledger_id, l.name, COUNT(*) AS n FROM transactions t
      LEFT JOIN ledgers l ON l.id=t.ledger_id WHERE t.category_id=?
      GROUP BY t.ledger_id, l.name ORDER BY t.ledger_id
    ''', variables: [Variable.withInt(categoryId)]).get();
    return [
      for (final row in rows)
        (
          ledgerId: row.read<int>('ledger_id'),
          name: row.readNullable<String>('name') ??
              '#${row.read<int>('ledger_id')}',
          count: row.read<int>('n')
        )
    ];
  }

  static int nextOrder(Iterable<Category> siblings) =>
      siblings.fold<int>(-1, (v, c) => v > c.sortOrder ? v : c.sortOrder) + 1;

  static bool same(Category? current, Category expected) =>
      current != null &&
      current.id == expected.id &&
      current.kind == expected.kind &&
      current.level == expected.level &&
      current.parentId == expected.parentId &&
      current.name == expected.name &&
      (expected.syncId == null || current.syncId == expected.syncId);

  Future<void> checkParent(Category parent, String kind) async {
    if (parent.id <= 0 ||
        parent.kind != kind ||
        parent.level != 1 ||
        parent.parentId != null ||
        (kind != 'expense' && kind != 'income') ||
        !same(await repo.getCategoryById(parent.id), parent)) {
      throw const CategoryChanged();
    }
  }

  Future<List<Category>> add(Category parent, List<CategoryInput> inputs,
          {int? ledgerId}) =>
      db.transaction(() async {
        if (ledgerId != null) {
          final scope = await db.loadLedgerPickerContext(ledgerId);
          if (scope == null || scope.isEditorInShared) {
            throw const CategoryChanged();
          }
        }
        await checkParent(parent, parent.kind);
        final existing = await repo.getAllCategories();
        final names = {
          for (final c in existing)
            if (c.kind == parent.kind) c.name
        };
        if (inputs.isEmpty ||
            inputs.any((i) =>
                i.name.trim().isEmpty ||
                i.name != i.name.trim() ||
                i.name.characters.length > 10 ||
                !names.add(i.name))) {
          throw const CategoryChanged();
        }
        var order = nextOrder(existing.where((c) => c.parentId == parent.id));
        final ids = <int>[];
        for (final i in inputs) {
          ids.add(await repo.createSubCategory(
              parentId: parent.id,
              name: i.name,
              kind: parent.kind,
              icon: i.icon ?? parent.icon,
              sortOrder: order++));
        }
        final created = {
          for (final c in await repo.getSubCategories(parent.id)) c.id: c
        };
        return [for (final id in ids) created[id]!];
      });

  Future<void> reorder(List<Category> siblings) => db.transaction(() async {
        if (siblings.length < 2) return;
        final first = siblings.first;
        final current = {
          for (final c in await repo.getAllCategories())
            if (c.kind == first.kind && c.parentId == first.parentId) c.id: c
        };
        if (current.length != siblings.length ||
            siblings.map((c) => c.id).toSet().length != siblings.length ||
            siblings.any((c) => !same(current[c.id], c))) {
          throw const CategoryChanged();
        }
        await repo.updateCategorySortOrders([
          for (final e in siblings.asMap().entries)
            (id: e.value.id, sortOrder: e.key)
        ]);
      });

  Future<void> move(
          Category source, Category? target, List<CategoryUsage> approved) =>
      db.transaction(() async {
        final state = await snapshot();
        if (!same(state.byId[source.id], source) ||
            !state.canMove(source) ||
            source.parentId == target?.id ||
            source.id == target?.id ||
            !listEquals(approved, await usage(source.id))) {
          throw const CategoryChanged();
        }
        if (target != null) await checkParent(target, source.kind);
        final order = nextOrder(state.all
            .where((c) => c.kind == source.kind && c.parentId == target?.id));
        await repo.updateCategory(source.id,
            parentId: target?.id ?? -1, level: target == null ? 1 : 2);
        await repo
            .updateCategorySortOrders([(id: source.id, sortOrder: order)]);
      });

  Future<void> remove(List<Category> approved) =>
      replace(approved, () async {});

  /// Files are outside SQLite. Defer unlinking until the outer commit succeeds.
  Future<T> replace<T>(
      List<Category> approved, Future<T> Function() write) async {
    final local = LocalCategoryRepository(db,
        trackerGetter: () => (repo as LocalRepository).changeTracker);
    List<String> icons = const [];
    final result = await db.transaction(() async {
      if (approved.isNotEmpty) {
        (await snapshot()).checkDeletion(approved);
        icons = await local.deleteRows(approved.map((c) => c.id).toList());
      }
      return write();
    });
    if (icons.isNotEmpty) await local.deleteUnusedIcons(icons);
    return result;
  }
}
