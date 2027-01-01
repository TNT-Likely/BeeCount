import 'dart:typed_data';

import 'package:drift/drift.dart' as d;
import 'package:uuid/uuid.dart';

import '../../db.dart';
import '../../../services/system/logger_service.dart';
import '../../../utils/account_type_utils.dart';
import '../../../utils/credit_card_statement.dart';
import '../../../utils/app_localizations_resolver.dart';
import '../account_repository.dart';
import '../exceptions.dart';

/// 本地账户Repository实现
/// 基于 Drift 数据库实现
class LocalAccountRepository implements AccountRepository {
  static const _uuid = Uuid();
  final BeeDatabase db;

  LocalAccountRepository(this.db);

  @override
  Stream<List<Account>> watchAccountsForLedger(int ledgerId) {
    return (db.select(db.accounts)
          ..where((a) => a.ledgerId.equals(ledgerId)))
        .watch();
  }

  @override
  Stream<List<Account>> watchAllAccounts() {
    return (db.select(db.accounts)
          ..orderBy([
            (a) => d.OrderingTerm(expression: a.type),
            (a) => d.OrderingTerm(expression: a.sortOrder),
          ]))
        .watch();
  }

  @override
  Future<List<Account>> getAllAccounts() async {
    return await (db.select(db.accounts)
          ..orderBy([
            (a) => d.OrderingTerm(expression: a.type),
            (a) => d.OrderingTerm(expression: a.sortOrder),
          ]))
        .get();
  }

  @override
  Future<Account?> getAccount(int accountId) async {
    return await (db.select(db.accounts)
          ..where((a) => a.id.equals(accountId)))
        .getSingleOrNull();
  }

  @override
  Future<List<Account>> getAvailableAccountsForLedger(int ledgerId) async {
    // 获取账本信息
    final ledger = await (db.select(db.ledgers)
          ..where((l) => l.id.equals(ledgerId)))
        .getSingle();

    // 通过币种过滤账户
    return await (db.select(db.accounts)
          ..where((a) => a.currency.equals(ledger.currency)))
        .get();
  }

  @override
  Future<List<Account>> getAccountsByCurrency(String currency) async {
    return await (db.select(db.accounts)
          ..where((a) => a.currency.equals(currency)))
        .get();
  }

  @override
  Future<Map<String, List<Account>>> getAccountsGroupedByCurrency() async {
    final allAccounts = await getAllAccounts();
    final Map<String, List<Account>> grouped = {};

    for (final account in allAccounts) {
      grouped.putIfAbsent(account.currency, () => []).add(account);
    }

    return grouped;
  }

  @override
  Future<int> createAccount({
    required int ledgerId,
    required String name,
    String type = 'cash',
    String currency = 'CNY',
    double initialBalance = 0.0,
    double? creditLimit,
    int? billingDay,
    int? paymentDueDay,
    String? bankName,
    String? cardLastFour,
    String? note,
    String? syncId,
    bool excludeFromTotal = false,
  }) async {
    // 撞同名抛 DuplicateNameException(name 全局唯一)。静默路径(import /
    // app-link 等)请改用 [upsertAccount]。
    final existingByName =
        await (db.select(db.accounts)..where((a) => a.name.equals(name))).get();
    if (existingByName.isNotEmpty) {
      throw DuplicateNameException(
        entityType: 'account',
        name: name,
        existingId: existingByName.first.id,
      );
    }
    try {
      // 计算同类型最大 sortOrder + 1
      final maxSortOrderResult = await db.customSelect(
        'SELECT COALESCE(MAX(sort_order), -1) AS max_order FROM accounts WHERE type = ?1',
        variables: [d.Variable.withString(type)],
        readsFrom: {db.accounts},
      ).getSingle();
      final nextSortOrder = (maxSortOrderResult.data['max_order'] as int) + 1;

      final companion = AccountsCompanion.insert(
        ledgerId: ledgerId,
        name: name,
        type: d.Value(type),
        currency: d.Value(currency),
        initialBalance: d.Value(initialBalance),
        createdAt: d.Value(DateTime.now()),
        sortOrder: d.Value(nextSortOrder),
        creditLimit: d.Value(creditLimit),
        billingDay: d.Value(billingDay),
        paymentDueDay: d.Value(paymentDueDay),
        bankName: d.Value(bankName),
        cardLastFour: d.Value(cardLastFour),
        note: d.Value(note),
        syncId: d.Value(syncId ?? _uuid.v4()),
        excludeFromTotal: d.Value(excludeFromTotal),
      );

      final id = await db.into(db.accounts).insert(companion);
      // 单条 INFO 日志(import 批量场景下 3 条/账户 会把 logger 队列冲爆,降级
      // 到 debug;只在出错时 error)
      logger.debug('AccountCreate', '账户创建: id=$id name=$name type=$type');
      return id;
    } catch (e, stack) {
      logger.error('AccountCreate', '创建账户失败 name=$name', e, stack);
      rethrow;
    }
  }

  @override
  Future<int> upsertAccount({
    required String name,
    int ledgerId = 0,
    String type = 'cash',
    String currency = 'CNY',
    double initialBalance = 0.0,
  }) async {
    final existing = await (db.select(db.accounts)
          ..where((a) => a.name.equals(name)))
        .get();
    if (existing.isNotEmpty) return existing.first.id;
    // 复用 createAccount(此时 name 不冲突,不会抛)
    return createAccount(
      ledgerId: ledgerId,
      name: name,
      type: type,
      currency: currency,
      initialBalance: initialBalance,
    );
  }

  @override
  Future<void> updateAccount(
    int id, {
    String? name,
    String? type,
    String? currency,
    double? initialBalance,
    double? creditLimit,
    int? billingDay,
    int? paymentDueDay,
    bool clearCreditCardFields = false,
    String? bankName,
    String? cardLastFour,
    String? note,
    bool clearMetadataFields = false,
    bool? hidden,
    bool? excludeFromTotal,
  }) async {
    if (type != null) {
      final existing = await getAccount(id);
      if (existing != null &&
          type != existing.type &&
          !canSwitchAccountType(existing.type, type)) {
        throw ArgumentError(
          'Cannot switch account type across asset and liability polarity: '
          '${existing.type} -> $type',
        );
      }
    }
    await (db.update(db.accounts)..where((a) => a.id.equals(id))).write(
      AccountsCompanion(
        name: name != null ? d.Value(name) : const d.Value.absent(),
        type: type != null ? d.Value(type) : const d.Value.absent(),
        currency: currency != null ? d.Value(currency) : const d.Value.absent(),
        initialBalance: initialBalance != null ? d.Value(initialBalance) : const d.Value.absent(),
        updatedAt: d.Value(DateTime.now()),
        creditLimit: clearCreditCardFields ? d.Value(creditLimit) : (creditLimit != null ? d.Value(creditLimit) : const d.Value.absent()),
        billingDay: clearCreditCardFields ? d.Value(billingDay) : (billingDay != null ? d.Value(billingDay) : const d.Value.absent()),
        paymentDueDay: clearCreditCardFields ? d.Value(paymentDueDay) : (paymentDueDay != null ? d.Value(paymentDueDay) : const d.Value.absent()),
        bankName: clearMetadataFields ? const d.Value(null) : (bankName != null ? d.Value(bankName) : const d.Value.absent()),
        cardLastFour: clearMetadataFields ? const d.Value(null) : (cardLastFour != null ? d.Value(cardLastFour) : const d.Value.absent()),
        note: clearMetadataFields ? const d.Value(null) : (note != null ? d.Value(note) : const d.Value.absent()),
        hidden: hidden == null ? const d.Value.absent() : d.Value(hidden),
        excludeFromTotal: excludeFromTotal == null
            ? const d.Value.absent()
            : d.Value(excludeFromTotal),
      ),
    );
  }

  @override
  Future<void> setAccountHidden(int id, bool hidden) =>
      updateAccount(id, hidden: hidden);

  @override
  Future<void> setAccountExcludeFromTotal(int id, bool excludeFromTotal) =>
      updateAccount(id, excludeFromTotal: excludeFromTotal);

  @override
  Future<List<Account>> getCreditCardAccounts() async {
    return await (db.select(db.accounts)
          ..where((a) => a.type.equals('credit_card'))
          ..orderBy([(a) => d.OrderingTerm(expression: a.sortOrder)]))
        .get();
  }

  @override
  Future<double> getCreditCardUsedAmount(int accountId) async {
    // 已用额度 = -balance（余额为负表示欠款）
    final balance = await getAccountBalance(accountId);
    return balance < 0 ? -balance : 0.0;
  }

  @override
  Future<void> deleteAccount(int id) async {
    await (db.delete(db.accounts)..where((a) => a.id.equals(id))).go();
  }

  /// 「以成员身份加入的共享账本」ledger id 集合 —— **个人资产统计一律排除
  /// 这些账本的交易**。加入他人共享账本时,Owner 的历史流水会同步到本机并
  /// 挂在本地账户行上,若计入会把别人账本的收支算进自己的净资产,且与
  /// Web/服务端口径(成员侧不计共享账本)永久不一致。
  /// 注意:**自己 Own 的共享账本不排除** —— 那是自己的账本分享给别人,
  /// 服务端也记在 Owner 名下。SQL 版条件见 _kExcludeJoinedSharedLedgerSql。
  Future<Set<int>> _sharedLedgerIds() async {
    final rows = await (db.selectOnly(db.ledgers)
          ..addColumns([db.ledgers.id])
          ..where(db.ledgers.isShared.equals(true) &
              db.ledgers.myRole.equals('owner').not()))
        .get();
    return rows.map((r) => r.read(db.ledgers.id)!).toSet();
  }

  /// customSelect 用的排除条件(语义同 [_sharedLedgerIds])
  static const String _kExcludeJoinedSharedLedgerSql =
      "ledger_id NOT IN (SELECT id FROM ledgers WHERE is_shared = 1 AND my_role != 'owner')";

  @override
  Future<double> getAccountBalance(int accountId) async {
    final balances = await getAccountBalancesBatch(accountIds: [accountId]);
    return balances[accountId] ?? 0.0;
  }

  @override
  Future<double> getAccountGlobalBalance(int accountId) async {
    await (db.select(db.accounts)..where((a) => a.id.equals(accountId)))
        .getSingle();
    final balances = await getAccountBalancesBatch(accountIds: [accountId]);
    return balances[accountId] ?? 0.0;
  }

  @override
  Future<double> getAccountBalanceInLedger(int accountId, int ledgerId) async {
    final transactions = await (db.select(db.transactions)
          ..where((t) =>
              (t.accountId.equals(accountId) | t.toAccountId.equals(accountId)) &
              t.ledgerId.equals(ledgerId)))
        .get();

    double balance = 0.0;

    for (final tx in transactions) {
      if (tx.accountId == accountId) {
        // 作为主账户
        if (tx.type == 'income') {
          balance += tx.amount;
        } else if (tx.type == 'expense') {
          balance -= tx.amount;
        } else if (tx.type == 'transfer') {
          balance -= tx.amount;
        }
      }
      if (tx.toAccountId == accountId && tx.type == 'transfer') {
        // 作为转入账户（转账）
        balance += tx.amount;
      }
    }

    return balance;
  }

  @override
  Future<Map<int, double>> getAllAccountBalances(int ledgerId) async {
    final rows = await db.customSelect(
      '''
      SELECT a.id AS account_id,
             a.initial_balance
               + COALESCE(out_q.delta, 0.0)
               + COALESCE(in_q.delta, 0.0) AS balance
      FROM accounts a
      LEFT JOIN (
        SELECT account_id AS aid,
               SUM(CASE
                     WHEN type = 'income' THEN amount
                     WHEN type IN ('expense', 'transfer') THEN -amount
                     ELSE 0.0
                   END) AS delta
        FROM transactions
        WHERE account_id IS NOT NULL
          AND $_kExcludeJoinedSharedLedgerSql
        GROUP BY account_id
      ) out_q ON out_q.aid = a.id
      LEFT JOIN (
        SELECT to_account_id AS aid,
               SUM(amount) AS delta
        FROM transactions
        WHERE type = 'transfer'
          AND to_account_id IS NOT NULL
          AND $_kExcludeJoinedSharedLedgerSql
        GROUP BY to_account_id
      ) in_q ON in_q.aid = a.id
      WHERE a.ledger_id = ?1
      ''',
      variables: [d.Variable.withInt(ledgerId)],
      readsFrom: {db.accounts, db.transactions, db.ledgers},
    ).get();
    return {
      for (final row in rows)
        (row.data['account_id'] as num).toInt():
            (row.data['balance'] as num).toDouble(),
    };
  }

  @override
  Future<Map<int, double>> getAccountBalancesBatch({
    Iterable<int>? accountIds,
  }) async {
    final ids = accountIds?.toSet().toList();
    if (ids != null && ids.isEmpty) return const {};

    if (ids == null) {
      final rows = await db.customSelect(
        '''
        SELECT a.id AS account_id,
               a.initial_balance
                 + COALESCE(out_q.delta, 0.0)
                 + COALESCE(in_q.delta, 0.0) AS balance
        FROM accounts a
        LEFT JOIN (
          SELECT account_id AS aid,
                 SUM(CASE
                       WHEN type = 'income' THEN amount
                       WHEN type IN ('expense', 'transfer') THEN -amount
                       ELSE 0.0
                     END) AS delta
          FROM transactions
          WHERE account_id IS NOT NULL
            AND $_kExcludeJoinedSharedLedgerSql
          GROUP BY account_id
        ) out_q ON out_q.aid = a.id
        LEFT JOIN (
          SELECT to_account_id AS aid,
                 SUM(amount) AS delta
          FROM transactions
          WHERE type = 'transfer'
            AND to_account_id IS NOT NULL
            AND $_kExcludeJoinedSharedLedgerSql
          GROUP BY to_account_id
        ) in_q ON in_q.aid = a.id
        ''',
        readsFrom: {db.accounts, db.transactions, db.ledgers},
      ).get();
      return {
        for (final row in rows)
          (row.data['account_id'] as num).toInt():
              (row.data['balance'] as num).toDouble(),
      };
    }

    final result = <int, double>{};
    const chunkSize = 300;
    for (var start = 0; start < ids.length; start += chunkSize) {
      final end = (start + chunkSize > ids.length) ? ids.length : start + chunkSize;
      final chunk = ids.sublist(start, end);
      final placeholders = List.filled(chunk.length, '?').join(', ');
      final vars = <d.Variable>[
        for (final id in chunk) d.Variable.withInt(id),
        for (final id in chunk) d.Variable.withInt(id),
        for (final id in chunk) d.Variable.withInt(id),
      ];
      final rows = await db.customSelect(
        '''
        SELECT a.id AS account_id,
               a.initial_balance
                 + COALESCE(out_q.delta, 0.0)
                 + COALESCE(in_q.delta, 0.0) AS balance
        FROM accounts a
        LEFT JOIN (
          SELECT account_id AS aid,
                 SUM(CASE
                       WHEN type = 'income' THEN amount
                       WHEN type IN ('expense', 'transfer') THEN -amount
                       ELSE 0.0
                     END) AS delta
          FROM transactions
          WHERE account_id IN ($placeholders)
            AND $_kExcludeJoinedSharedLedgerSql
          GROUP BY account_id
        ) out_q ON out_q.aid = a.id
        LEFT JOIN (
          SELECT to_account_id AS aid,
                 SUM(amount) AS delta
          FROM transactions
          WHERE type = 'transfer'
            AND to_account_id IN ($placeholders)
            AND $_kExcludeJoinedSharedLedgerSql
          GROUP BY to_account_id
        ) in_q ON in_q.aid = a.id
        WHERE a.id IN ($placeholders)
        ''',
        variables: vars,
        readsFrom: {db.accounts, db.transactions, db.ledgers},
      ).get();
      for (final row in rows) {
        result[(row.data['account_id'] as num).toInt()] =
            (row.data['balance'] as num).toDouble();
      }
    }
    return result;
  }

  @override
  Future<LegacyValuationNotice?> getLegacyValuationNotice(int accountId) async {
    final notice = await (db.select(db.legacyValuationNotices)
          ..where((n) => n.accountId.equals(accountId)))
        .getSingleOrNull();
    if (notice == null) return null;
    final account = await getAccount(accountId);
    if (account == null ||
        (account.initialBalance - notice.preUpgradeInitialBalance).abs() >
            0.000001) {
      await dismissLegacyValuationNotice(accountId);
      return null;
    }
    return notice;
  }

  @override
  Future<void> dismissLegacyValuationNotice(int accountId) async {
    await (db.delete(db.legacyValuationNotices)
          ..where((n) => n.accountId.equals(accountId)))
        .go();
  }

  @override
  Future<int> getTransactionCountByAccount(int accountId) async {
    // 统计作为主账户的交易数
    final mainCount = await db.customSelect(
      'SELECT COUNT(*) AS count FROM transactions WHERE account_id = ?1',
      variables: [d.Variable.withInt(accountId)],
      readsFrom: {db.transactions},
    ).getSingle();

    // 统计作为转入账户的交易数
    final toCount = await db.customSelect(
      'SELECT COUNT(*) AS count FROM transactions WHERE to_account_id = ?1',
      variables: [d.Variable.withInt(accountId)],
      readsFrom: {db.transactions},
    ).getSingle();

    int parseCount(dynamic v) {
      if (v is int) return v;
      if (v is BigInt) return v.toInt();
      if (v is num) return v.toInt();
      return 0;
    }

    return parseCount(mainCount.data['count']) + parseCount(toCount.data['count']);
  }

  @override
  Future<double> getAccountExpense(int accountId) async =>
      (await getAccountPeriodTotals(accountId)).expense;

  @override
  Future<double> getAccountIncome(int accountId) async =>
      (await getAccountPeriodTotals(accountId)).income;

  @override
  Future<({double balance, double expense, double income})> getAccountStats(
      int accountId) async {
    final balance = await getAccountBalance(accountId);
    final totals = await getAccountPeriodTotals(accountId);
    return (balance: balance, expense: totals.expense, income: totals.income);
  }

  @override
  Future<Map<int, ({double balance, double expense, double income})>>
      getAllAccountStats() async {
    final rows = await db.customSelect(
      '''
      SELECT a.id AS account_id,
             a.initial_balance
               + COALESCE(out_q.balance_delta, 0.0)
               + COALESCE(in_q.transfer_in, 0.0) AS balance,
             COALESCE(out_q.stat_income, 0.0) AS income,
             COALESCE(out_q.stat_expense, 0.0) AS expense
      FROM accounts a
      LEFT JOIN (
        SELECT account_id AS aid,
               SUM(CASE
                     WHEN type = 'income' THEN amount
                     WHEN type IN ('expense', 'transfer') THEN -amount
                     ELSE 0.0
                   END) AS balance_delta,
               SUM(CASE
                     WHEN exclude_from_stats = 0 AND type = 'income' THEN amount
                     ELSE 0.0
                   END) AS stat_income,
               SUM(CASE
                     WHEN exclude_from_stats = 0 AND type = 'expense' THEN amount
                     ELSE 0.0
                   END) AS stat_expense
        FROM transactions
        WHERE account_id IS NOT NULL
          AND $_kExcludeJoinedSharedLedgerSql
        GROUP BY account_id
      ) out_q ON out_q.aid = a.id
      LEFT JOIN (
        SELECT to_account_id AS aid,
               SUM(amount) AS transfer_in
        FROM transactions
        WHERE type = 'transfer'
          AND to_account_id IS NOT NULL
          AND $_kExcludeJoinedSharedLedgerSql
        GROUP BY to_account_id
      ) in_q ON in_q.aid = a.id
      ''',
      readsFrom: {db.accounts, db.transactions, db.ledgers},
    ).get();

    return {
      for (final row in rows)
        (row.data['account_id'] as num).toInt(): (
          balance: (row.data['balance'] as num).toDouble(),
          expense: (row.data['expense'] as num).toDouble(),
          income: (row.data['income'] as num).toDouble(),
        ),
    };
  }

  @override
  /// ⚠️ 多币种口径未处理:本方法跨所有账本/账户按 type 裸加 amount。当前
  /// 无 UI 消费(allAccountsTotalStatsProvider 是死代码),故不影响任何界面。
  /// 若将来接「全局总收支」卡片:这是跨账本汇总,正确口径是按各账户币种
  /// rate 折算到用户主币种(同净值卡 convertedNetWorth),**不是** nativeAmount
  /// (各账本本位币可能不同,nativeAmount 相加无意义)。届时须重写,勿直接
  /// 套账本维度的 nativeAmount 折算。
  Future<({double totalBalance, double totalExpense, double totalIncome})>
      getAllAccountsTotalStats() async {
    final allStats = await getAllAccountStats();
    double totalBalance = 0.0;
    double totalExpense = 0.0;
    double totalIncome = 0.0;
    for (final stat in allStats.values) {
      totalBalance += stat.balance;
      totalExpense += stat.expense;
      totalIncome += stat.income;
    }
    return (
      totalBalance: totalBalance,
      totalExpense: totalExpense,
      totalIncome: totalIncome,
    );
  }

  @override
  Future<Map<int, int>> getAccountUsageInLedgers(int accountId) async {
    final result = await db.customSelect(
      '''
      SELECT ledger_id, COUNT(*) as count
      FROM transactions
      WHERE account_id = ? OR to_account_id = ?
      GROUP BY ledger_id
      ''',
      variables: [d.Variable.withInt(accountId), d.Variable.withInt(accountId)],
      readsFrom: {db.transactions},
    ).get();

    final Map<int, int> usage = {};
    for (final row in result) {
      final ledgerId = row.data['ledger_id'] as int;
      final count = row.data['count'];

      int countInt = 0;
      if (count is int) {
        countInt = count;
      } else if (count is BigInt) {
        countInt = count.toInt();
      } else if (count is num) {
        countInt = count.toInt();
      }

      usage[ledgerId] = countInt;
    }

    return usage;
  }

  @override
  Future<int> migrateAccount({
    required int fromAccountId,
    required int toAccountId,
  }) async {
    final beforeCount = await getTransactionCountByAccount(fromAccountId);

    // 迁移作为主账户的交易
    await (db.update(db.transactions)
          ..where((t) => t.accountId.equals(fromAccountId)))
        .write(TransactionsCompanion(accountId: d.Value(toAccountId)));

    // 迁移作为转入账户的交易
    await (db.update(db.transactions)
          ..where((t) => t.toAccountId.equals(fromAccountId)))
        .write(TransactionsCompanion(toAccountId: d.Value(toAccountId)));

    return beforeCount;
  }

  @override
  Future<bool> hasTransactions(int accountId) async {
    final count = await db.customSelect(
      'SELECT COUNT(*) as count FROM transactions WHERE account_id = ? OR to_account_id = ?',
      variables: [d.Variable.withInt(accountId), d.Variable.withInt(accountId)],
      readsFrom: {db.transactions},
    ).getSingle();

    final c = count.data['count'];
    if (c is int) return c > 0;
    if (c is BigInt) return c > BigInt.zero;
    if (c is num) return c > 0;
    return false;
  }

  @override
  Stream<Account?> watchAccount(int accountId) {
    return (db.select(db.accounts)..where((a) => a.id.equals(accountId)))
        .watchSingleOrNull();
  }

  @override
  Stream<List<Transaction>> watchAccountTransactions(int accountId) {
    return (db.select(db.transactions)
          ..where((t) => t.accountId.equals(accountId) | t.toAccountId.equals(accountId))
          ..orderBy([
            (t) => d.OrderingTerm(
                expression: t.happenedAt, mode: d.OrderingMode.desc)
          ]))
        .watch();
  }

  @override
  Future<void> batchInsertAccounts(List<AccountsCompanion> accounts) async {
    await db.batch((batch) {
      batch.insertAll(db.accounts, accounts);
    });
  }

  @override
  Future<List<Account>> getAccountsByIds(List<int> accountIds) async {
    if (accountIds.isEmpty) return [];
    return await (db.select(db.accounts)
          ..where((a) => a.id.isIn(accountIds)))
        .get();
  }

  @override
  Future<void> updateAccountSortOrders(
      List<({int id, int sortOrder})> updates) async {
    await db.transaction(() async {
      for (final update in updates) {
        await (db.update(db.accounts)..where((a) => a.id.equals(update.id)))
            .write(AccountsCompanion(sortOrder: d.Value(update.sortOrder)));
      }
    });
  }

  @override
  Future<List<Transaction>> getAccountTransactions(int accountId,
      {int limit = 50,
      int offset = 0,
      String? flow,
      DateTime? startDate,
      DateTime? endExclusive,
      String query = '',
      bool ascending = false,
      bool orderByAmount = false}) async {
    final where = switch (flow) {
      'expense' => "t.account_id = ?1 AND t.type IN ('expense', 'transfer')",
      'income' =>
        "(t.type = 'income' AND t.account_id = ?1) OR (t.type = 'transfer' AND t.to_account_id = ?1)",
      _ => 't.account_id = ?1 OR t.to_account_id = ?1',
    };
    final order = orderByAmount ? 't.amount' : 't.happened_at';
    final direction = ascending ? 'ASC' : 'DESC';
    final results = await db.customSelect(
      """
      SELECT t.* FROM transactions t
      LEFT JOIN categories c ON c.id = t.category_id
      LEFT JOIN ledgers l ON l.id = t.ledger_id
      WHERE ($where) AND t.$_kExcludeJoinedSharedLedgerSql
        AND (?2 IS NULL OR t.happened_at >= ?2)
        AND (?3 IS NULL OR t.happened_at < ?3)
        AND (?4 = '' OR instr(lower(COALESCE(t.note, '')), lower(?4)) > 0
          OR instr(lower(COALESCE(c.name, '')), lower(?4)) > 0
          OR instr(lower(COALESCE(l.name, '')), lower(?4)) > 0)
      ORDER BY $order $direction, t.id $direction LIMIT ?5 OFFSET ?6
      """,
      variables: [
        d.Variable.withInt(accountId),
        d.Variable<DateTime>(startDate),
        d.Variable<DateTime>(endExclusive),
        d.Variable.withString(query),
        d.Variable.withInt(limit),
        d.Variable.withInt(offset)
      ],
      readsFrom: {db.transactions, db.categories, db.ledgers},
    ).get();
    return results.map((row) => db.transactions.map(row.data)).toList();
  }

  @override
  Future<({int count, double income, double expense, DateTime? firstDate})>
      getAccountPeriodTotals(int accountId,
          {DateTime? startDate, DateTime? endExclusive}) async {
    final row = await db.customSelect("""
      SELECT COUNT(*) AS entries, MIN(happened_at) AS first_at,
        COALESCE(SUM(CASE WHEN exclude_from_stats = 0 AND account_id = ?1 AND
          type = 'income' THEN amount ELSE 0 END), 0) AS income,
        COALESCE(SUM(CASE WHEN exclude_from_stats = 0 AND account_id = ?1 AND
          type = 'expense' THEN amount ELSE 0 END), 0) AS expense
      FROM transactions WHERE (account_id = ?1 OR to_account_id = ?1)
        AND $_kExcludeJoinedSharedLedgerSql
        AND (?2 IS NULL OR happened_at >= ?2)
        AND (?3 IS NULL OR happened_at < ?3)
    """, variables: [
      d.Variable.withInt(accountId),
      d.Variable<DateTime>(startDate),
      d.Variable<DateTime>(endExclusive)
    ], readsFrom: {
      db.transactions,
      db.ledgers
    }).getSingle();
    final first = row.data['first_at'] as int?;
    return (
      count: (row.data['entries'] as num).toInt(),
      income: (row.data['income'] as num).toDouble(),
      expense: (row.data['expense'] as num).toDouble(),
      firstDate: first == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(first * 1000)
    );
  }

  /// 批量计算一组账户在 [startDate, endDate]（闭区间，含当天全天流水）的每日收盘余额。
  ///
  /// - 仅查询一次 `_sharedLedgerIds()` 排除他人共享账本流水；
  /// - 按 300 账户分片，仅执行 2 条命中 `(account_id, happened_at)` 与
  ///   `(to_account_id, happened_at)` 复合索引的批量查询（彻底消除 3N+1 循环）；
  /// - 在内存中以 O(T + A × D) 完成按日增量分桶与前缀和聚合。
  Future<({List<DateTime> dates, List<Float64List> balancesByAccount})>
      _computeAccountsDailyBalances(
    List<Account> accounts, {
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final startDay = DateTime(startDate.year, startDate.month, startDate.day);
    final endDay = DateTime(endDate.year, endDate.month, endDate.day);
    if (startDay.isAfter(endDay)) {
      return (dates: const <DateTime>[], balancesByAccount: const <Float64List>[]);
    }

    final startUtc = DateTime.utc(startDay.year, startDay.month, startDay.day);
    final endUtc = DateTime.utc(endDay.year, endDay.month, endDay.day);
    final dayCount = endUtc.difference(startUtc).inDays + 1;
    final dates = List<DateTime>.generate(
      dayCount,
      (i) => DateTime(startDay.year, startDay.month, startDay.day + i),
      growable: false,
    );
    if (accounts.isEmpty) {
      return (dates: dates, balancesByAccount: const <Float64List>[]);
    }

    // endDate 语义为「含当天全天」：使用次日 00:00:00 作为严格上界。
    final endExclusive = DateTime(endDay.year, endDay.month, endDay.day + 1);
    final sharedIds = await _sharedLedgerIds();

    final indexByAccountId = <int, int>{};
    final opening = Float64List(accounts.length);
    final dailyBuffers = List<Float64List>.generate(
      accounts.length,
      (_) => Float64List(dayCount),
      growable: false,
    );
    for (var i = 0; i < accounts.length; i++) {
      indexByAccountId[accounts[i].id] = i;
      opening[i] = accounts[i].initialBalance;
    }

    void applyDelta(int accountId, DateTime happenedAt, double delta) {
      final aIdx = indexByAccountId[accountId];
      if (aIdx == null || delta == 0.0) return;
      final localAt = happenedAt.isUtc ? happenedAt.toLocal() : happenedAt;
      final dayIdx = DateTime.utc(localAt.year, localAt.month, localAt.day)
          .difference(startUtc)
          .inDays;
      if (dayIdx < 0) {
        opening[aIdx] += delta;
      } else if (dayIdx < dayCount) {
        dailyBuffers[aIdx][dayIdx] += delta;
      }
    }

    final accountIds = accounts.map((a) => a.id).toList(growable: false);
    const chunkSize = 300;
    for (var start = 0; start < accountIds.length; start += chunkSize) {
      final end = (start + chunkSize > accountIds.length)
          ? accountIds.length
          : start + chunkSize;
      final chunk = accountIds.sublist(start, end);

      // 查询 1：作为主账户（account_id IN (...)）的收入 / 支出 / 转出
      final outRows = await (db.selectOnly(db.transactions)
            ..addColumns([
              db.transactions.accountId,
              db.transactions.type,
              db.transactions.amount,
              db.transactions.happenedAt,
              db.transactions.ledgerId,
            ])
            ..where(
              db.transactions.accountId.isIn(chunk) &
                  db.transactions.happenedAt.isSmallerThanValue(endExclusive),
            ))
          .get();
      for (final row in outRows) {
        final ledgerId = row.read(db.transactions.ledgerId)!;
        if (sharedIds.contains(ledgerId)) continue;
        final aid = row.read(db.transactions.accountId);
        if (aid == null) continue;
        final type = row.read(db.transactions.type)!;
        final amount = row.read(db.transactions.amount)!;
        final happenedAt = row.read(db.transactions.happenedAt)!;
        final double delta;
        if (type == 'income') {
          delta = amount;
        } else if (type == 'expense' || type == 'transfer') {
          delta = -amount;
        } else {
          continue;
        }
        applyDelta(aid, happenedAt, delta);
      }

      // 查询 2：作为转入账户（to_account_id IN (...)）的转账转入
      final inRows = await (db.selectOnly(db.transactions)
            ..addColumns([
              db.transactions.toAccountId,
              db.transactions.amount,
              db.transactions.happenedAt,
              db.transactions.ledgerId,
            ])
            ..where(
              db.transactions.toAccountId.isIn(chunk) &
                  db.transactions.happenedAt.isSmallerThanValue(endExclusive) &
                  db.transactions.type.equals('transfer'),
            ))
          .get();
      for (final row in inRows) {
        final ledgerId = row.read(db.transactions.ledgerId)!;
        if (sharedIds.contains(ledgerId)) continue;
        final toAid = row.read(db.transactions.toAccountId);
        if (toAid == null) continue;
        final amount = row.read(db.transactions.amount)!;
        final happenedAt = row.read(db.transactions.happenedAt)!;
        applyDelta(toAid, happenedAt, amount);
      }
    }

    // 原地前缀和：将每日净变动缓冲转为每日收盘余额
    for (var i = 0; i < accounts.length; i++) {
      var running = opening[i];
      final buffer = dailyBuffers[i];
      for (var d = 0; d < dayCount; d++) {
        running += buffer[d];
        buffer[d] = running;
      }
    }

    return (dates: dates, balancesByAccount: dailyBuffers);
  }

  @override
  Future<List<({DateTime date, double balance})>> getAccountDailyBalances(
    int accountId, {
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final account = await getAccount(accountId);
    if (account == null) return [];

    final computed = await _computeAccountsDailyBalances(
      [account],
      startDate: startDate,
      endDate: endDate,
    );
    if (computed.dates.isEmpty) return [];
    final balances = computed.balancesByAccount.first;
    return [
      for (var i = 0; i < computed.dates.length; i++)
        (date: computed.dates[i], balance: balances[i]),
    ];
  }

  @override
  Future<List<({int? id, String name, String? icon, double total})>>
      getAccountCategoryStats(int accountId,
          {required String type,
          DateTime? startDate,
          DateTime? endExclusive}) async {
    final results = await db.customSelect(
      '''
      SELECT COALESCE(p.id, c.id) AS id,
             COALESCE(p.name, c.name) AS name,
             CASE WHEN p.id IS NULL THEN c.icon ELSE p.icon END AS icon,
             SUM(t.amount) AS total
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      LEFT JOIN categories p ON c.level = 2 AND c.parent_id = p.id
        AND c.kind = p.kind
      WHERE t.account_id = ?1 AND t.type = ?2
        AND t.exclude_from_stats = 0
        AND t.$_kExcludeJoinedSharedLedgerSql
        AND (?3 IS NULL OR t.happened_at >= ?3)
        AND (?4 IS NULL OR t.happened_at < ?4)
      GROUP BY COALESCE(p.id, c.id)
      ORDER BY total DESC
      ''',
      variables: [
        d.Variable.withInt(accountId),
        d.Variable.withString(type),
        d.Variable<DateTime>(startDate),
        d.Variable<DateTime>(endExclusive),
      ],
      readsFrom: {db.transactions, db.categories, db.ledgers},
    ).get();

    return results.map((row) {
      return (
        id: row.data['id'] as int?,
        name: (row.data['name'] as String?) ??
            resolveAppLocalizations(null).commonUncategorized,
        icon: row.data['icon'] as String?,
        total: (row.data['total'] as num).toDouble(),
      );
    }).toList();
  }

  /// 净资产/资产构成/净值趋势的统计口径:排除「不计入总资产」账户(#651)。
  Future<List<Account>> _accountsCountedInTotal() async =>
      (await getAllAccounts()).where((a) => !a.excludeFromTotal).toList();

  @override
  Future<({double totalAssets, double totalLiabilities, double netWorth})> getNetWorthBreakdown() async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) {
      return (totalAssets: 0.0, totalLiabilities: 0.0, netWorth: 0.0);
    }
    final balances = await getAccountBalancesBatch(
      accountIds: accounts.map((a) => a.id),
    );
    double totalAssets = 0.0;
    double totalLiabilities = 0.0;

    for (final account in accounts) {
      final balance = balances[account.id] ?? account.initialBalance;
      if (isAssetBalance(account.type, balance)) {
        totalAssets += balance;
      } else {
        totalLiabilities += balance;
      }
    }

    return (
      totalAssets: totalAssets,
      totalLiabilities: totalLiabilities,
      netWorth: totalAssets + totalLiabilities,
    );
  }

  @override
  Future<Map<String, ({double totalAssets, double totalLiabilities, double netWorth})>> getNetWorthBreakdownByCurrency() async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) return {};
    final balances = await getAccountBalancesBatch(
      accountIds: accounts.map((a) => a.id),
    );
    final Map<String, ({double totalAssets, double totalLiabilities, double netWorth})> result = {};

    for (final account in accounts) {
      final balance = balances[account.id] ?? account.initialBalance;
      final currency = account.currency.toUpperCase();
      final prev = result[currency] ?? (totalAssets: 0.0, totalLiabilities: 0.0, netWorth: 0.0);

      if (isAssetBalance(account.type, balance)) {
        result[currency] = (
          totalAssets: prev.totalAssets + balance,
          totalLiabilities: prev.totalLiabilities,
          netWorth: prev.netWorth + balance,
        );
      } else {
        result[currency] = (
          totalAssets: prev.totalAssets,
          totalLiabilities: prev.totalLiabilities + balance,
          netWorth: prev.netWorth + balance,
        );
      }
    }

    return result;
  }

  @override
  Future<List<({DateTime date, double balance})>> getNetWorthDailyBalances({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) return [];

    final computed = await _computeAccountsDailyBalances(
      accounts,
      startDate: startDate,
      endDate: endDate,
    );
    final result = <({DateTime date, double balance})>[];
    for (var dayIndex = 0; dayIndex < computed.dates.length; dayIndex++) {
      double dayTotal = 0.0;
      for (var i = 0; i < accounts.length; i++) {
        dayTotal += computed.balancesByAccount[i][dayIndex];
      }
      result.add((date: computed.dates[dayIndex], balance: dayTotal));
    }

    return result;
  }

  @override
  Future<List<({DateTime date, double assets, double liabilities, double net})>>
      getNetWorthTrendSeries({
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, double> ratesToBase,
  }) async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) return [];

    // 折算到主币种:缺汇率的币种整条剔除(与净资产卡同口径,绝不按 1.0 裸加)。
    final ratedAccounts = <Account>[];
    final rates = <double>[];
    for (final account in accounts) {
      final rate = ratesToBase[account.currency.toUpperCase()];
      if (rate == null) continue;
      ratedAccounts.add(account);
      rates.add(rate);
    }

    final computed = await _computeAccountsDailyBalances(
      ratedAccounts,
      startDate: startDate,
      endDate: endDate,
    );
    final result =
        <({DateTime date, double assets, double liabilities, double net})>[];
    for (var dayIndex = 0; dayIndex < computed.dates.length; dayIndex++) {
      double assets = 0.0, liabilities = 0.0;
      for (var i = 0; i < ratedAccounts.length; i++) {
        final bal = computed.balancesByAccount[i][dayIndex] * rates[i];
        if (isAssetBalance(ratedAccounts[i].type, bal)) {
          assets += bal;
        } else {
          liabilities += bal;
        }
      }
      result.add((
        date: computed.dates[dayIndex],
        assets: assets,
        liabilities: liabilities,
        net: assets + liabilities,
      ));
    }
    return result;
  }

  @override
  Future<List<({String type, double totalBalance})>> getAssetCompositionByType() async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) return [];
    final balances = await getAccountBalancesBatch(
      accountIds: accounts.map((a) => a.id),
    );
    final Map<String, double> typeBalances = {};

    for (final account in accounts) {
      final balance = balances[account.id] ?? account.initialBalance;
      final type = positiveAssetCompositionType(account.type, balance) ??
          (isAssetType(account.type) && balance < 0 ? '_negative_assets_' : null);
      if (type == null) continue;
      typeBalances.update(type, (v) => v + balance, ifAbsent: () => balance);
    }

    return typeBalances.entries
        .map((e) => (type: e.key, totalBalance: e.value))
        .toList();
  }

  @override
  Future<List<({String type, String currency, double totalBalance})>>
      getAssetCompositionByTypeAndCurrency() async {
    final accounts = await _accountsCountedInTotal();
    if (accounts.isEmpty) return [];
    final accountBalances = await getAccountBalancesBatch(
      accountIds: accounts.map((a) => a.id),
    );
    // (type, currency 大写) -> 余额累加
    final Map<({String type, String currency}), double> balances = {};

    for (final account in accounts) {
      final balance = accountBalances[account.id] ?? account.initialBalance;
      final type = positiveAssetCompositionType(account.type, balance) ??
          (isAssetType(account.type) && balance < 0 ? '_negative_assets_' : null);
      if (type == null) continue;
      final key = (type: type, currency: account.currency.toUpperCase());
      balances.update(key, (v) => v + balance, ifAbsent: () => balance);
    }

    return balances.entries
        .map((e) => (
              type: e.key.type,
              currency: e.key.currency,
              totalBalance: e.value,
            ))
        .toList();
  }

  @override
  Future<void> updateAccountValuation(int accountId, double newValue) async {
    await (db.update(db.accounts)..where((a) => a.id.equals(accountId))).write(
      AccountsCompanion(
        initialBalance: d.Value(newValue),
        updatedAt: d.Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<SharedLedgerAccount?> getSharedAccountBySyncId(String syncId) {
    return (db.select(db.sharedLedgerAccounts)
          ..where((t) => t.syncId.equals(syncId)))
        .getSingleOrNull();
  }

  @override
  Future<Set<String>> getUsedCurrencies() async {
    final rows = await db
        .customSelect('SELECT DISTINCT currency FROM accounts')
        .get();
    return rows
        .map((r) => (r.read<String>('currency')).toUpperCase())
        .toSet();
  }

  @override
  Future<CreditCardStatement?> getCreditCardStatement(
    int accountId, {
    CreditBillingDayRule rule = CreditBillingDayRule.nextCycle,
    DateTime? now,
  }) async {
    final account = await getAccount(accountId);
    if (account == null ||
        account.type != 'credit_card' ||
        account.billingDay == null) {
      return null;
    }

    final referenceNow = now ?? DateTime.now();
    final cycle = resolveLatestCreditBillingCycle(
      billingDay: account.billingDay!,
      paymentDueDay: account.paymentDueDay,
      rule: rule,
      now: referenceNow,
    );
    final todayEndExclusive = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    ).add(const Duration(days: 1));

    final row = await db.customSelect(
      '''
      SELECT
        COUNT(*) AS total_count,
        COALESCE(SUM(CASE
          WHEN happened_at < ?2 THEN
            (CASE
              WHEN account_id = ?1 AND type = 'income' THEN amount
              WHEN account_id = ?1 AND type IN ('expense', 'transfer') THEN -amount
              ELSE 0 END) +
            (CASE
              WHEN to_account_id = ?1 AND type = 'transfer' THEN amount
              ELSE 0 END)
          ELSE 0 END), 0) AS opening_delta,
        COALESCE(SUM(CASE
          WHEN happened_at >= ?2 AND happened_at < ?3 AND account_id = ?1 AND type = 'expense'
          THEN amount ELSE 0 END), 0) AS normal_expense,
        COALESCE(SUM(CASE
          WHEN happened_at >= ?2 AND happened_at < ?3 AND account_id = ?1 AND type = 'transfer'
            AND (to_account_id IS NULL OR to_account_id != ?1)
          THEN amount ELSE 0 END), 0) AS cash_out_expense,
        COALESCE(SUM(CASE
          WHEN happened_at >= ?2 AND happened_at < ?3 AND account_id = ?1 AND type = 'income'
          THEN amount ELSE 0 END), 0) AS cycle_refund,
        COALESCE(SUM(CASE
          WHEN happened_at >= ?2 AND happened_at < ?3 AND to_account_id = ?1 AND type = 'transfer'
            AND (account_id IS NULL OR account_id != ?1)
          THEN amount ELSE 0 END), 0) AS cycle_repayment,
        COALESCE(SUM(CASE
          WHEN happened_at >= ?3 AND happened_at < ?4 AND account_id = ?1 AND
            (type = 'expense' OR (type = 'transfer' AND (to_account_id IS NULL OR to_account_id != ?1)))
          THEN amount ELSE 0 END), 0) AS unbilled_expense
      FROM transactions
      WHERE (account_id = ?1 OR to_account_id = ?1)
        AND NOT (type = 'transfer' AND account_id = ?1 AND to_account_id = ?1)
        AND $_kExcludeJoinedSharedLedgerSql
      ''',
      variables: [
        d.Variable.withInt(accountId),
        d.Variable<DateTime>(cycle.start),
        d.Variable<DateTime>(cycle.endExclusive),
        d.Variable<DateTime>(todayEndExclusive),
      ],
      readsFrom: {db.transactions, db.ledgers},
    ).getSingle();

    final totalCount = (row.data['total_count'] as num).toInt();
    if (totalCount == 0) return null;

    return CreditCardStatement(
      accountId: accountId,
      cycle: cycle,
      rule: rule,
      openingBalance:
          account.initialBalance + (row.data['opening_delta'] as num).toDouble(),
      normalExpense: (row.data['normal_expense'] as num).toDouble(),
      cashOutExpense: (row.data['cash_out_expense'] as num).toDouble(),
      refund: (row.data['cycle_refund'] as num).toDouble(),
      repayment: (row.data['cycle_repayment'] as num).toDouble(),
      unbilledExpense: (row.data['unbilled_expense'] as num).toDouble(),
      totalTransactionCount: totalCount,
    );
  }

  @override
  Future<Map<int, CreditCardStatement>> getAllCreditCardStatements({
    Map<int, CreditBillingDayRule> rules = const {},
    DateTime? now,
  }) async {
    final cards = await (db.select(db.accounts)
          ..where((a) => a.type.equals('credit_card') & a.billingDay.isNotNull()))
        .get();
    if (cards.isEmpty) return const {};

    final referenceNow = now ?? DateTime.now();
    final cardIds = cards.map((c) => c.id).toList();
    final cardIdSet = cardIds.toSet();
    final sharedIds = await _sharedLedgerIds();

    final query = db.selectOnly(db.transactions)
      ..addColumns([
        db.transactions.type,
        db.transactions.amount,
        db.transactions.accountId,
        db.transactions.toAccountId,
        db.transactions.happenedAt,
      ])
      ..where(
        (db.transactions.accountId.isIn(cardIds) |
            db.transactions.toAccountId.isIn(cardIds)) &
            db.transactions.ledgerId.isNotIn(sharedIds),
      );

    final rows = await query.get();
    final byCard = <int, List<CreditCardTxEntry>>{};
    for (final r in rows) {
      final entry = CreditCardTxEntry(
        type: r.read(db.transactions.type)!,
        amount: r.read(db.transactions.amount)!,
        accountId: r.read(db.transactions.accountId),
        toAccountId: r.read(db.transactions.toAccountId),
        happenedAt: r.read(db.transactions.happenedAt)!,
      );
      if (entry.accountId != null && cardIdSet.contains(entry.accountId)) {
        (byCard[entry.accountId!] ??= []).add(entry);
      }
      if (entry.toAccountId != null &&
          entry.toAccountId != entry.accountId &&
          cardIdSet.contains(entry.toAccountId)) {
        (byCard[entry.toAccountId!] ??= []).add(entry);
      }
    }

    final result = <int, CreditCardStatement>{};
    for (final card in cards) {
      final txs = byCard[card.id];
      if (txs == null || txs.isEmpty) continue;
      final statement = computeCreditCardStatementFromRows(
        accountId: card.id,
        initialBalance: card.initialBalance,
        billingDay: card.billingDay!,
        paymentDueDay: card.paymentDueDay,
        rule: rules[card.id] ?? CreditBillingDayRule.nextCycle,
        transactions: txs,
        now: referenceNow,
      );
      if (statement != null) {
        result[card.id] = statement;
      }
    }
    return result;
  }
}
