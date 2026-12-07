import 'package:drift/drift.dart' as drift;

import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import '../../pages/category/editor/bindings/category_icon_catalog.dart';
import '../../services/currency/rate_math.dart';
import '../../utils/app_localizations_resolver.dart';
import '../../utils/shared_ledger_picker_filter.dart';
import 'local_agent_tools.dart';

final class AgentCategoryWriteInput {
  const AgentCategoryWriteInput({
    required this.name,
    required this.kind,
    this.icon,
    this.parentId,
    this.parentName,
  });

  final String name;
  final String kind;
  final String? icon;
  final int? parentId;
  final String? parentName;
}

final class AgentTransactionUpdateInput {
  const AgentTransactionUpdateInput({
    required this.transactionId,
    this.amount,
    this.type,
    this.categoryId,
    this.categoryName,
    this.accountId,
    this.accountName,
    this.toAccountId,
    this.toAccountName,
    this.happenedAt,
    this.note,
    this.excludeFromStats,
    this.excludeFromBudget,
  });

  final int transactionId;
  final double? amount;
  final String? type;
  final int? categoryId;
  final String? categoryName;
  final int? accountId;
  final String? accountName;
  final int? toAccountId;
  final String? toAccountName;
  final DateTime? happenedAt;
  final String? note;
  final bool? excludeFromStats;
  final bool? excludeFromBudget;
}

final class AgentWriteToolException implements Exception {
  const AgentWriteToolException(this.code, {this.candidates = const []});

  final String code;
  final List<Map<String, Object?>> candidates;

  Map<String, Object?> toToolData() => {
        'success': false,
        'error': code,
        'retryable': false,
        if (candidates.isNotEmpty) 'candidates': candidates,
      };
}

final class BeeCountLocalAgentWriteGateway {
  const BeeCountLocalAgentWriteGateway(this._repository, this._database);

  final BaseRepository _repository;
  final BeeDatabase _database;

  Future<Map<String, Object?>> createCategory({
    required int ledgerId,
    required AgentCategoryWriteInput input,
  }) async {
    final ledger = await _writableLedger(ledgerId);
    if (ledger == null) {
      return const AgentWriteToolException('ledger_not_writable').toToolData();
    }
    if (ledger.isShared && ledger.myRole != 'owner') {
      return const AgentWriteToolException(
              'shared_category_creation_unsupported')
          .toToolData();
    }
    final name = input.name.trim();
    if (name.isEmpty ||
        name.length > 10 ||
        RegExp(r'[\x00-\x1f]').hasMatch(name)) {
      return const AgentWriteToolException('invalid_category_name')
          .toToolData();
    }
    if (input.kind != 'expense' && input.kind != 'income') {
      return const AgentWriteToolException('invalid_category_kind')
          .toToolData();
    }
    final icon = input.icon?.trim();
    if (icon != null &&
        icon.isNotEmpty &&
        !_allowedIcons(input.kind).contains(icon)) {
      return const AgentWriteToolException('invalid_category_icon')
          .toToolData();
    }

    return _database.transaction(() async {
      if (await _repository.isCategoryNameDuplicate(
          name: name, kind: input.kind)) {
        return const AgentWriteToolException('category_already_exists')
            .toToolData();
      }
      int? parentId;
      if (input.parentId != null || input.parentName != null) {
        final parents = (await _repository.getTopLevelCategories(input.kind))
            .where((category) => category.level == 1)
            .toList();
        final parent = _resolveReference(
          parents,
          id: input.parentId,
          name: input.parentName,
          idOf: (category) => category.id,
          nameOf: (category) => category.name,
          dataOf: (category) => _categoryReference(category).toToolData(),
        );
        if (parent.error != null) return parent.error!.toToolData();
        parentId = parent.value!.id;
      }

      final id = input.parentId == null && input.parentName == null
          ? await _repository.createCategory(
              name: name,
              kind: input.kind,
              icon: icon == null || icon.isEmpty ? 'category' : icon,
            )
          : await _repository.createSubCategory(
              parentId: parentId!,
              name: name,
              kind: input.kind,
              icon: icon == null || icon.isEmpty ? 'category' : icon,
            );
      final category = await _repository.getCategoryById(id);
      if (category == null) {
        return const AgentWriteToolException('category_create_failed')
            .toToolData();
      }
      return {
        'success': true,
        'category': _categoryReference(category).toToolData(),
        'kind': category.kind,
        'level': category.level,
        'parentId': category.parentId,
      };
    });
  }

  Future<Map<String, Object?>> updateTransaction({
    required int ledgerId,
    required AgentTransactionUpdateInput input,
  }) async {
    final ledger = await _writableLedger(ledgerId);
    if (ledger == null) {
      return const AgentWriteToolException('ledger_not_writable').toToolData();
    }
    if (input.amount != null &&
        (!input.amount!.isFinite || input.amount! <= 0)) {
      return const AgentWriteToolException('invalid_amount').toToolData();
    }
    final rawNote = input.note;
    if (rawNote != null && rawNote.length > 160) {
      return const AgentWriteToolException('invalid_note').toToolData();
    }

    return _database.transaction(() async {
      final transaction = await _repository.getTransactionById(
        input.transactionId,
      );
      if (transaction == null || transaction.ledgerId != ledgerId) {
        return const AgentWriteToolException('transaction_not_found')
            .toToolData();
      }
      final type = input.type ?? transaction.type;
      if (!const {'expense', 'income', 'transfer'}.contains(type)) {
        return const AgentWriteToolException('invalid_transaction_type')
            .toToolData();
      }
      if (type != transaction.type) {
        return const AgentWriteToolException(
                'transaction_type_change_unsupported')
            .toToolData();
      }

      _ResolvedReference<Category>? category;
      if (input.categoryId != null || input.categoryName != null) {
        if (type == 'transfer') {
          return const AgentWriteToolException(
                  'transfer_category_not_supported')
              .toToolData();
        }
        category = _resolveReference(
          await _ledgerCategories(ledgerId, type),
          id: input.categoryId,
          name: input.categoryName,
          idOf: (category) => category.id,
          nameOf: (category) => category.name,
          dataOf: (category) => _categoryReference(category).toToolData(),
        );
        if (category.error != null) return category.error!.toToolData();
      }

      _ResolvedReference<Account>? account;
      if (input.accountId != null || input.accountName != null) {
        account = _resolveReference(
          await _ledgerAccounts(ledgerId),
          id: input.accountId,
          name: input.accountName,
          idOf: (account) => account.id,
          nameOf: (account) => account.name,
          dataOf: (account) => _accountReference(account).toToolData(),
        );
        if (account.error != null) return account.error!.toToolData();
      }

      _ResolvedReference<Account>? toAccount;
      if (input.toAccountId != null || input.toAccountName != null) {
        if (type != 'transfer') {
          return const AgentWriteToolException(
                  'destination_account_requires_transfer')
              .toToolData();
        }
        toAccount = _resolveReference(
          await _ledgerAccounts(ledgerId),
          id: input.toAccountId,
          name: input.toAccountName,
          idOf: (account) => account.id,
          nameOf: (account) => account.name,
          dataOf: (account) => _accountReference(account).toToolData(),
        );
        if (toAccount.error != null) return toAccount.error!.toToolData();
      }

      final nextCategory = category?.value;
      final nextAccount = account?.value;
      final nextToAccount = toAccount?.value;
      final nextNote = rawNote?.trim();
      final nextAmount = input.amount ?? transaction.amount;
      final nextCurrency = await _nextCurrency(
        ledger: ledger,
        transaction: transaction,
        nextAccount: nextAccount,
      );
      final nextNativeAmount = await _nextNativeAmount(
        ledger: ledger,
        transaction: transaction,
        nextAccount: nextAccount,
        nextAmount: nextAmount,
      );
      if (_sameCategory(transaction, nextCategory, category != null) &&
          _sameAccount(transaction.accountId, transaction.accountSyncIdOverride,
              nextAccount, account != null) &&
          _sameAccount(
              transaction.toAccountId,
              transaction.toAccountSyncIdOverride,
              nextToAccount,
              toAccount != null) &&
          nextAmount == transaction.amount &&
          (input.happenedAt == null ||
              input.happenedAt == transaction.happenedAt) &&
          (rawNote == null || nextNote == (transaction.note ?? '')) &&
          (input.excludeFromStats == null ||
              input.excludeFromStats == transaction.excludeFromStats) &&
          (input.excludeFromBudget == null ||
              input.excludeFromBudget == transaction.excludeFromBudget)) {
        return const AgentWriteToolException('no_changes').toToolData();
      }

      await _repository.updateTransaction(
        id: transaction.id,
        type: type,
        amount: nextAmount,
        categoryId: category == null
            ? transaction.categoryId
            : nextCategory!.id < 0
                ? null
                : nextCategory.id,
        note: rawNote == null ? transaction.note : nextNote,
        happenedAt: input.happenedAt,
        accountId: account == null
            ? transaction.accountId
            : nextAccount!.id < 0
                ? const drift.Value<int?>(null)
                : nextAccount.id,
        categorySyncIdOverride: category == null
            ? transaction.categorySyncIdOverride
            : nextCategory!.id < 0
                ? nextCategory.syncId
                : null,
        accountSyncIdOverride: account == null
            ? transaction.accountSyncIdOverride
            : nextAccount!.id < 0
                ? nextAccount.syncId
                : null,
        toAccountSyncIdOverride: toAccount == null
            ? transaction.toAccountSyncIdOverride
            : nextToAccount!.id < 0
                ? nextToAccount.syncId
                : null,
        excludeFromStats: input.excludeFromStats,
        excludeFromBudget: input.excludeFromBudget,
        currencyCode: nextCurrency,
        nativeAmount: nextNativeAmount,
      );
      if (toAccount != null) {
        await _repository.updateTransactionFields(
          id: transaction.id,
          toAccountId: nextToAccount!.id < 0
              ? const drift.Value<int?>(null)
              : nextToAccount.id,
          writeToAccountSyncIdOverride: true,
          toAccountSyncIdOverride:
              nextToAccount.id < 0 ? nextToAccount.syncId : null,
        );
      }

      final rows = await _repository.getTransactionsWithCategoryByIds(
        ledgerId: ledgerId,
        transactionIds: [transaction.id],
      );
      if (rows.length != 1) {
        return const AgentWriteToolException('transaction_update_failed')
            .toToolData();
      }
      final row = rows.single;
      final tags = await _repository.getTagsForTransactions([transaction.id]);
      final summary = agentTransactionSummary(
        transaction: row.t,
        category: row.category,
        account: row.account,
        toAccount: row.toAccount,
        tags: tags[transaction.id] ?? const [],
        ledgerCurrency: ledger.currency,
      );
      return {
        'success': true,
        'transaction': summary.toToolData(),
      };
    });
  }

  Future<Ledger?> _writableLedger(int ledgerId) async {
    final ledger = await _repository.getLedgerById(ledgerId);
    if (ledger == null ||
        ledger.isShared && !const {'owner', 'editor'}.contains(ledger.myRole)) {
      return null;
    }
    return ledger;
  }

  Future<List<Category>> _ledgerCategories(int ledgerId, String kind) async {
    final pickerContext = await _database.loadLedgerPickerContext(ledgerId);
    final categories = await _database.filterCategoriesForLedger(
      await _repository.getUsableCategories(kind),
      pickerContext,
      kind: kind,
      topLevelOnly: false,
    );
    return categories.where((category) => category.kind == kind).toList();
  }

  Future<List<Account>> _ledgerAccounts(int ledgerId) async {
    return _database.filterAccountsForLedger(
      await _repository.getAllAccounts(),
      await _database.loadLedgerPickerContext(ledgerId),
    );
  }

  Future<String> _nextCurrency({
    required Ledger ledger,
    required Transaction transaction,
    required Account? nextAccount,
  }) async {
    final base = ledger.currency.toUpperCase();
    if (nextAccount != null) {
      return nextAccount.currency.isEmpty
          ? base
          : nextAccount.currency.toUpperCase();
    }
    return (transaction.currencyCode ??
            (transaction.accountId == null
                ? null
                : (await _repository.getAccount(transaction.accountId!))
                    ?.currency) ??
            base)
        .toUpperCase();
  }

  Future<double> _nextNativeAmount({
    required Ledger ledger,
    required Transaction transaction,
    required Account? nextAccount,
    required double nextAmount,
  }) async {
    final currency = await _nextCurrency(
      ledger: ledger,
      transaction: transaction,
      nextAccount: nextAccount,
    );
    final base = ledger.currency.toUpperCase();
    if (currency == base) return nextAmount;
    if (nextAccount == null) {
      final nativeAmount = transaction.nativeAmount ?? transaction.amount;
      return nextAmount == transaction.amount || transaction.amount == 0
          ? nativeAmount
          : nativeAmount / transaction.amount * nextAmount;
    }
    final rates = mergeEffectiveRates(
      autoRates: [
        for (final rate in await _repository.getLatestAutoRates(base))
          (quote: rate.quoteCurrency, rate: rate.rate, rateDate: rate.rateDate),
      ],
      overrides: [
        for (final rate in await _repository.getOverrides(base))
          (quote: rate.quoteCurrency, rate: rate.rate),
      ],
    );
    return computeNativeAmount(
          amount: nextAmount,
          accountCurrency: currency,
          ledgerBase: base,
          rates: rates,
        ) ??
        nextAmount;
  }

  Set<String> _allowedIcons(String kind) => {
        for (final group
            in categoryEditorIconGroups(resolveAppLocalizations(null), kind))
          ...group.iconKeys,
      };

  AgentCategoryReference _categoryReference(Category category) =>
      AgentCategoryReference(
        id: category.id,
        name: category.name,
        icon: category.icon,
      );

  AgentAccountReference _accountReference(Account account) =>
      AgentAccountReference(
        id: account.id,
        name: account.name,
        currency: account.currency,
      );

  bool _sameCategory(
    Transaction transaction,
    Category? next,
    bool requested,
  ) {
    if (!requested) return true;
    if (next!.id < 0) {
      return transaction.categorySyncIdOverride == next.syncId;
    }
    return transaction.categoryId == next.id &&
        transaction.categorySyncIdOverride == null;
  }

  bool _sameAccount(
    int? previousId,
    String? previousSyncId,
    Account? next,
    bool requested,
  ) {
    if (!requested) return true;
    if (next!.id < 0) return previousSyncId == next.syncId;
    return previousId == next.id && previousSyncId == null;
  }
}

final class _ResolvedReference<T> {
  const _ResolvedReference({this.value, this.error});

  final T? value;
  final AgentWriteToolException? error;
}

_ResolvedReference<T> _resolveReference<T>(
  Iterable<T> values, {
  required int? id,
  required String? name,
  required int Function(T) idOf,
  required String Function(T) nameOf,
  required Map<String, Object?> Function(T) dataOf,
}) {
  final normalized = name?.trim();
  final matches = values.where((value) {
    if (id != null && idOf(value) != id) return false;
    return normalized == null ||
        nameOf(value).trim().toLowerCase() == normalized.toLowerCase();
  }).toList();
  if (matches.length == 1) return _ResolvedReference(value: matches.single);
  if (matches.isEmpty) {
    return const _ResolvedReference(
        error: AgentWriteToolException('not_found'));
  }
  return _ResolvedReference(
    error: AgentWriteToolException(
      'ambiguous_reference',
      candidates: matches.take(10).map(dataOf).toList(),
    ),
  );
}
