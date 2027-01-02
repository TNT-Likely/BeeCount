import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/db.dart' as db;
import '../../../../providers.dart';
import '../../../../utils/month_range.dart';
import '../../../transaction/search/bindings/transaction_search.dart';
import '../../../shared/currency/bindings/detail_currency_totals.dart';

enum TagDetailPeriod { month, year, all }

typedef TagDetailScope = ({
  int tagId,
  int? ledgerId,
  DateTime? start,
  DateTime? end
});
typedef TagDetailStats = ({int count, double expense, double income});

/// Keep the existing all-history default and the ledger's custom month boundary.
DateRange? tagDetailRange(
        TagDetailPeriod period, int startDay, DateTime anchor) =>
    switch (period) {
      TagDetailPeriod.month =>
        periodForLabel(anchor.year, anchor.month, startDay),
      TagDetailPeriod.year => yearRangeFor(anchor.year, startDay),
      TagDetailPeriod.all => null,
    };

final tagDetailTagProvider = StreamProvider.autoDispose.family<db.Tag?, int>(
    (ref, id) => ref.watch(repositoryProvider).watchTag(id));

final tagDetailTransactionsProvider = StreamProvider.autoDispose
    .family<List<db.Transaction>, TagDetailScope>((ref, scope) => ref
        .watch(repositoryProvider)
        .watchTransactionsByTag(scope.tagId,
            ledgerId: scope.ledgerId, start: scope.start, end: scope.end));

class TagDetailRows {
  TagDetailRows(
      this.rows, this.tags, this.attachments, this.ledgers, this.currency,
      {this.categories = const {}});
  final List<SearchTransaction> rows;
  final Map<int, List<db.Tag>> tags;
  final Map<int, int> attachments;
  final Map<int, db.Ledger> ledgers;
  final DetailCurrencyProjection currency;
  final Map<int, db.Category> categories;

  // The page can rebuild for privacy, theme and editor transitions. Aggregate
  // once for each local snapshot, including the per-day and category totals.
  late final summary = TagDetailSummary(this);
}

class TagDetailSummary {
  TagDetailSummary(TagDetailRows data) {
    final categories = <int>{};
    double expense = 0, income = 0;
    for (final row in data.rows) {
      final t = row.t, category = row.category;
      if (category != null) categories.add(category.id);
      final amount =
          t.excludeFromStats ? 0.0 : data.currency.amounts[t.id] ?? 0.0;
      final day = DateUtils.dateOnly(t.happenedAt.toLocal());
      final total = days[day] ?? (expense: 0.0, income: 0.0);
      final spent = t.type == 'expense' ? amount : 0.0;
      final received = t.type == 'income' ? amount : 0.0;
      days[day] =
          (expense: total.expense + spent, income: total.income + received);
      expense += spent;
      income += received;
      if (category == null || t.type != 'expense' || t.excludeFromStats) {
        continue;
      }
      final parent =
          category.level == 2 ? data.categories[category.parentId] : null;
      final group = parent ?? category;
      final old = breakdown[group.id];
      breakdown[group.id] = (
        category: group,
        amount: (old?.amount ?? 0) + amount,
        count: (old?.count ?? 0) + 1
      );
      categorizedExpense += amount;
    }
    stats = (count: data.rows.length, expense: expense, income: income);
    categoryCount = categories.length;
    sorted = breakdown.keys.toList()
      ..sort((a, b) => breakdown[b]!.amount.compareTo(breakdown[a]!.amount));
  }

  late final TagDetailStats stats;
  late final int categoryCount;
  late final List<int> sorted;
  final days = <DateTime, ({double expense, double income})>{};
  final breakdown = <int, ({db.Category category, double amount, int count})>{};
  double categorizedExpense = 0;
}

// A save changes the transactions, not the category dictionary.
final tagDetailCategoriesProvider =
    FutureProvider.autoDispose<List<db.Category>>((ref) {
  ref.watch(categoryListRefreshProvider);
  ref.watch(syncGenerationProvider);
  return ref.watch(repositoryProvider).getAllCategoriesIncludingShared();
});

// Keep SQL reads independent of currency and global stats refreshes. A save
// can update both the transaction stream and the conversion context.
typedef _LocalTagRows = ({
  List<db.Transaction> transactions,
  List<SearchTransaction> rows,
  Map<int, List<db.Tag>> tags,
  Map<int, int> attachments,
  Map<int, db.Category> categories
});

final _localTagRowsProvider = FutureProvider.autoDispose
    .family<_LocalTagRows, TagDetailScope>((ref, scope) async {
  final repo = ref.watch(repositoryProvider);
  final (transactions, categories) = await (
    ref.watch(tagDetailTransactionsProvider(scope).future),
    ref.watch(tagDetailCategoriesProvider.future),
  ).wait;
  final ids = transactions.map((t) => t.id).toList();
  final (tags, attachments, accounts) = await (
    repo.getTagsForTransactions(ids),
    repo.getAttachmentCountsForTransactions(ids),
    repo.getAllAccounts(),
  ).wait;
  final accountsById = {for (final account in accounts) account.id: account};
  final accountsBySyncId = {
    for (final account in accounts)
      if (account.syncId?.isNotEmpty == true) account.syncId!: account,
  };
  db.Account? account(int? id, String? syncId) =>
      syncId?.isNotEmpty == true ? accountsBySyncId[syncId] : accountsById[id];
  final categoriesById = {
    for (final category in categories) category.id: category
  };
  final categoriesBySyncId = {
    for (final category in categories)
      if (category.syncId?.isNotEmpty == true) category.syncId!: category,
  };
  // Shared rows point at sync IDs, not the local account table. Reuse the
  // repository's hydrated projection once per affected ledger.
  final shared = <int, SearchTransaction>{};
  final sharedLedgers = transactions
      .where((t) =>
          t.accountSyncIdOverride?.isNotEmpty == true ||
          t.toAccountSyncIdOverride?.isNotEmpty == true)
      .map((t) => t.ledgerId)
      .toSet();
  for (final ledgerId in sharedLedgers) {
    for (final row in await repo.getTransactionsWithCategoryByIds(
        ledgerId: ledgerId,
        transactionIds: transactions
            .where((t) => t.ledgerId == ledgerId)
            .map((t) => t.id)
            .toList())) {
      shared[row.t.id] = row;
    }
  }
  return (
    transactions: transactions,
    rows: transactions.map((t) {
      final category = t.categorySyncIdOverride?.isNotEmpty == true
          ? categoriesBySyncId[t.categorySyncIdOverride]
          : categoriesById[t.categoryId];
      return (
        t: t,
        category: category,
        account: shared[t.id]?.account ??
            account(t.accountId, t.accountSyncIdOverride),
        toAccount: shared[t.id]?.toAccount ??
            account(t.toAccountId, t.toAccountSyncIdOverride)
      );
    }).toList(),
    tags: tags,
    attachments: attachments,
    categories: categoriesById
  );
});

/// Keep one result per visible scope while the next SQLite snapshot loads.
final tagDetailRowsProvider = FutureProvider.autoDispose
    .family<TagDetailRows, TagDetailScope>((ref, scope) async {
  final (local, currency) = await (
    ref.watch(_localTagRowsProvider(scope).future),
    ref.watch(detailCurrencyContextProvider.future),
  ).wait;
  return TagDetailRows(
      local.rows,
      local.tags,
      local.attachments,
      currency.ledgers,
      projectDetailCurrencyTransactions(currency, local.transactions),
      categories: local.categories);
});

Color tagDetailColor(String? hex, Color fallback) {
  if (hex == null || hex.isEmpty) return fallback;
  final clean = hex.replaceFirst('#', '');
  final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
  return value == null ? fallback : Color(value);
}
