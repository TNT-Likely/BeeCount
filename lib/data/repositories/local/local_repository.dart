import 'dart:convert';

import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' show CloudServiceStore;
import 'package:drift/drift.dart' as d;
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../../db.dart';
import '../../../cloud/sync/change_tracker.dart';
import '../../../cloud/sync/transaction_sync_payload.dart' show readTransactionSyncTags;
import '../../../services/currency/rate_math.dart';
import '../../../utils/shared_ledger_picker_filter.dart';
import '../../../utils/app_localizations_resolver.dart';
import '../../../utils/credit_card_statement.dart';
import '../../../utils/format_money.dart';
import '../../../services/system/logger_service.dart';
import '../../../models/note_history.dart';
import '../../../models/home_transaction_preview.dart';
import '../base_repository.dart';
import '../exceptions.dart';
import '../account_repository.dart' show AccountBalanceUpdateResult;
import '../budget_repository.dart';
import '../transaction_repository.dart'
    show BatchAttachmentData, TransactionDateRange, TransactionUpdateBySyncIdData;
import 'local_ledger_repository.dart';
import 'local_transaction_repository.dart';
import 'local_category_repository.dart';
import 'local_account_repository.dart';
import 'local_statistics_repository.dart';
import 'local_recurring_transaction_repository.dart';
import 'local_ai_repository.dart';
import 'local_tag_repository.dart';
import 'local_budget_repository.dart';
import 'local_attachment_repository.dart';
import 'local_exchange_rate_repository.dart';
import 'tracked_write.dart';

const _balanceSettlementCategoryName = '平账';

bool isPrivateTransactionMoveLedger(Ledger ledger) =>
    !ledger.isShared && ledger.myRole == 'owner';

bool canMoveTransactionsBetween(Ledger source, Ledger target) =>
    source.id != target.id &&
    isPrivateTransactionMoveLedger(source) &&
    isPrivateTransactionMoveLedger(target) &&
    source.currency.trim().toUpperCase() == target.currency.trim().toUpperCase();

/// LocalRepository 本地数据库实现
/// 基于 Drift 本地数据库实现所有 Repository 接口
/// 使用委托模式，将具体实现委托给各个子 Repository
class LocalRepository extends BaseRepository {
  /// 底层数据库实例
  /// 仅供需要直接数据库访问的场景使用（如数据库初始化、导入导出）
  final BeeDatabase db;

  /// 可选的变更追踪器，用于云同步
  ChangeTracker? changeTracker;

  /// UUID 生成器,批量方法需要预填 syncId 才能查回插入的行登记变更。
  static const _uuid = Uuid();

  // 子 Repository 实例
  late final LocalLedgerRepository _ledgerRepo;
  late final LocalTransactionRepository _transactionRepo;
  late final LocalCategoryRepository _categoryRepo;
  late final LocalAccountRepository _accountRepo;
  late final LocalStatisticsRepository _statisticsRepo;
  late final LocalRecurringTransactionRepository _recurringTransactionRepo;
  late final LocalAIRepository _aiRepo;
  late final LocalTagRepository _tagRepo;
  late final LocalBudgetRepository _budgetRepo;
  late final LocalAttachmentRepository _attachmentRepo;
  late final LocalExchangeRateRepository _exchangeRateRepo;

  final Future<bool> Function() cloudExecutesRecurring;
  final Future<bool> Function() _recheckCloudExecutesRecurring;

  LocalRepository(
    this.db, {
    this.changeTracker,
    Future<bool> Function()? cloudExecutesRecurring,
    Future<bool> Function()? recheckCloudExecutesRecurring,
  })  : cloudExecutesRecurring =
            cloudExecutesRecurring ?? CloudServiceStore().usesCloudRecurringRules,
        _recheckCloudExecutesRecurring = recheckCloudExecutesRecurring ??
            cloudExecutesRecurring ??
            (() => CloudServiceStore()
                .usesCloudRecurringRules(allowNetworkProbe: false)) {
    _ledgerRepo = LocalLedgerRepository(db);
    _transactionRepo = LocalTransactionRepository(db);
    _categoryRepo = LocalCategoryRepository(db, trackerGetter: () => changeTracker);
    _accountRepo = LocalAccountRepository(db);
    _statisticsRepo = LocalStatisticsRepository(db);
    _recurringTransactionRepo =
        LocalRecurringTransactionRepository(db, changeTracker: changeTracker);
    _aiRepo = LocalAIRepository(db);
    _tagRepo = LocalTagRepository(db);
    _budgetRepo = LocalBudgetRepository(db);
    _attachmentRepo = LocalAttachmentRepository(db);
    _exchangeRateRepo =
        LocalExchangeRateRepository(db, trackerGetter: () => changeTracker);
  }

  // ============================================
  // LedgerRepository 接口实现 - 委托给 LocalLedgerRepository
  // ============================================

  @override
  Stream<List<Ledger>> watchLedgers() => _ledgerRepo.watchLedgers();

  @override
  Stream<Ledger?> watchLedger(int id) => _ledgerRepo.watchLedger(id);

  @override
  Future<List<Ledger>> getAllLedgers() => _ledgerRepo.getAllLedgers();

  @override
  Future<Ledger?> getLedgerById(int id) => _ledgerRepo.getLedgerById(id);

  @override
  Future<int> getLedgerCount() => _ledgerRepo.getLedgerCount();

  @override
  Future<int> ledgerCount() => _ledgerRepo.ledgerCount();

  @override
  Future<({int dayCount, int txCount})> getCountsForLedger(
          {required int ledgerId}) =>
      _ledgerRepo.getCountsForLedger(ledgerId: ledgerId);

  @override
  Future<({int dayCount, int txCount})> getCountsAll() =>
      _ledgerRepo.getCountsAll();

  @override
  Future<({double balance, int transactionCount})> getLedgerStats({
    required int ledgerId,
    bool accountFeatureEnabled = true,
    List<Transaction>? transactions,
  }) =>
      _ledgerRepo.getLedgerStats(
        ledgerId: ledgerId,
        accountFeatureEnabled: accountFeatureEnabled,
        transactions: transactions,
      );

  @override
  Future<int> createLedger({required String name, String currency = 'CNY'}) =>
      _ledgerRepo.createLedger(name: name, currency: currency);

  @override
  Future<void> updateLedgerName({required int id, required String name}) =>
      updateLedger(id: id, name: name);

  @override
  Future<void> updateLedger(
      {required int id,
      String? name,
      String? currency,
      int? monthStartDay}) =>
      db.transaction(() async {
        final row = await getLedgerById(id);
        if (row == null) return;
        final day = monthStartDay?.clamp(1, 28);
        final patch = {
          if (name != null && name != row.name) 'ledgerName': name,
          if (currency != null && currency != row.currency) 'currency': currency,
          if (day != null && day != row.monthStartDay) 'monthStartDay': day,
        };
        if (patch.isEmpty) return;
        await _ledgerRepo.updateLedger(
            id: id, name: name, currency: currency, monthStartDay: day);
        if (row.syncId?.isNotEmpty == true) {
          await changeTracker?.recordLedgerChange(
            entityType: 'ledger',
            entityId: id,
            entitySyncId: row.syncId!,
            ledgerId: id,
            action: 'update',
            payloadJson: jsonEncode(patch),
          );
        }
      });

  @override
  Future<int> updateLedgerAndRecalculateAmounts({
    required int id,
    required String currency,
    String? name,
    int? monthStartDay,
  }) =>
      db.transaction(() async {
        await updateLedger(
            id: id, name: name, currency: currency, monthStartDay: monthStartDay);
        return _recalcNativeAmountsInner(id, currency, onlyUnconverted: false);
      });

  @override
  Future<void> deleteLedger(int id, {bool localOnly = false}) async {
    if (localOnly || changeTracker == null) {
      await _ledgerRepo.deleteLedger(id, localOnly: localOnly);
      return;
    }
    // 删除前预查级联会消失的 transactions 和 budgets,删完后逐条登记 delete
    // change。之前只记 ledger_snapshot:delete 一条,server 端如果不做级联
    // (或对端 mobile 各按自己的契约 apply),本地删干净的 tx 在云端可能继续
    // 残留。多记不会错,server 重复 delete 是幂等的。
    //
    // 顺便清掉 budgets:子仓库 deleteLedger 当前只 cascade tx,budgets 留着
    // 会成 ledgerId 悬空的孤儿行(pre-existing 小 bug)。在同一个 db.transaction
    // 里清掉,登记 budget:delete 推到 server。
    //
    // 关键修复:必须先把 ledger.syncId 拿出来,否则 _ledgerRepo.deleteLedger
    // 之后 ledger 行就没了,后续 _push 拿不到 syncId 推不掉云端账本。
    await db.transaction(() async {
      final ledgerRow = await (db.select(db.ledgers)
            ..where((l) => l.id.equals(id)))
          .getSingleOrNull();
      // ledger.syncId 是 server 端的 external_id(v21 migration 把老数据回填
      // 成 id.toString(),新建账本是 UUID)。删本地行之后这个值就丢了,所以
      // 必须现在捕获。fallback id.toString() 只为兼容缺 syncId 的极老数据。
      final ledgerSyncId = ledgerRow?.syncId ?? id.toString();

      final txs = await (db.select(db.transactions)
            ..where((t) => t.ledgerId.equals(id)))
          .get();
      final budgets = await (db.select(db.budgets)
            ..where((b) => b.ledgerId.equals(id)))
          .get();

      await _ledgerRepo.deleteLedger(id);
      // 顺便把残留的 budgets 一起清,见上面注释。
      if (budgets.isNotEmpty) {
        await (db.delete(db.budgets)..where((b) => b.ledgerId.equals(id))).go();
      }

      for (final tx in txs) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: id,
          action: 'delete',
        );
      }
      for (final b in budgets) {
        if (b.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'budget',
          entityId: b.id,
          entitySyncId: b.syncId!,
          ledgerId: id,
          action: 'delete',
        );
      }
      // ledger_snapshot:delete 用 ledger.syncId 作为 entity_sync_id,server
      // 才能按 external_id 找到对应的 ledger 删掉(server 用 syncId/UUID 做
      // external_id,不是本地 int id)。这点跟 sync_engine._pushAllEntities
      // line 2116 `final ledgerId = ledger.syncId ?? ledger.id.toString()`
      // 完全一致。
      await changeTracker!.recordLedgerChange(
        entityType: 'ledger_snapshot',
        entityId: id,
        entitySyncId: ledgerSyncId,
        ledgerId: id,
        action: 'delete',
      );
      logger.info(
          'LocalRepository',
          'deleteLedger($id) 已登记 ${txs.length} 条 transaction:delete + '
              '${budgets.length} 条 budget:delete + 1 条 ledger_snapshot:delete '
              '(ledgerSyncId=$ledgerSyncId)');
    });
  }

  @override
  Future<int> getMaxLedgerId() => _ledgerRepo.getMaxLedgerId();

  @override
  Future<int> getNextFreeLedgerId() => _ledgerRepo.getNextFreeLedgerId();

  @override
  Future<void> reassignLedgerId({required int fromId, required int toId}) =>
      _ledgerRepo.reassignLedgerId(fromId: fromId, toId: toId);

  @override
  Future<int> clearLedgerTransactions(int ledgerId) async {
    if (changeTracker == null) {
      return _ledgerRepo.clearLedgerTransactions(ledgerId);
    }
    // 删除前预查 (id, syncId),删完才能登记 N 条 transaction:delete 变更。
    // 之前清空账本走裸 SQL bulk delete 不登记变更,UI 调了 sync 但
    // ChangeTracker 是空,云端永远删不掉。
    return db.transaction(() async {
      final txs = await (db.select(db.transactions)
            ..where((t) => t.ledgerId.equals(ledgerId)))
          .get();
      final n = await _ledgerRepo.clearLedgerTransactions(ledgerId);
      for (final tx in txs) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: ledgerId,
          action: 'delete',
        );
      }
      return n;
    });
  }

  @override
  Future<double> getTotalInitialBalance(int ledgerId) =>
      _ledgerRepo.getTotalInitialBalance(ledgerId);

  // ============================================
  // 交易查询和写入。公开提交在这里控制事务，底层 SQL 不负责同步。
  // ============================================

  @override
  Stream<List<Transaction>> watchRecentTransactions(
          {required int ledgerId, int limit = 20}) =>
      _transactionRepo.watchRecentTransactions(
          ledgerId: ledgerId, limit: limit);

  @override
  Stream<List<Transaction>> watchTransactionsInMonth(
          {required int ledgerId, required DateTime month}) =>
      _transactionRepo.watchTransactionsInMonth(
          ledgerId: ledgerId, month: month);

  @override
  Stream<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> watchTransactionsWithCategoryAll({int? ledgerId}) =>
      _transactionRepo.watchTransactionsWithCategoryAll(ledgerId: ledgerId);

  @override
  Stream<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> watchTransactionsWithCategoryInMonth({
    required int ledgerId,
    required DateTime month,
  }) =>
      _transactionRepo.watchTransactionsWithCategoryInMonth(
          ledgerId: ledgerId, month: month);

  @override
  Stream<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> watchTransactionsWithCategoryInYear({
    required int ledgerId,
    required int year,
  }) =>
      _transactionRepo.watchTransactionsWithCategoryInYear(
          ledgerId: ledgerId, year: year);

  @override
  Stream<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> watchTransactionsForCategoryInRange({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
    int? categoryId,
    required String type,
  }) =>
      _transactionRepo.watchTransactionsForCategoryInRange(
        ledgerId: ledgerId,
        start: start,
        end: end,
        categoryId: categoryId,
        type: type,
      );

  @override
  Future<int> addTransaction({
    required int ledgerId,
    required String type,
    required double amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    required DateTime happenedAt,
    String? note,
    String? syncId,
    String? categorySyncIdOverride,
    String? accountSyncIdOverride,
    String? toAccountSyncIdOverride,
    bool excludeFromStats = false,
    bool excludeFromBudget = false,
    int? recurringId,
    String? currencyCode,
    double? nativeAmount,
    List<int> tagIds = const [],
  }) async {
    return trackedWrite(db, () => changeTracker, (tracker) async {
      // 当前账本 ID 可以是启动默认值或已删除的旧值。校验和写入必须在同一事务，
      // 包括已带齐币种、折算金额的调用，以及不经过编辑器的自动记账。
      final ledger = await _requireTransactionLedger(ledgerId);
      final (cc, na) = await _resolveTxCurrency(
        ledger: ledger,
        accountId: accountId,
        amount: amount,
        currencyCode: currencyCode,
        nativeAmount: nativeAmount,
      );
      final id = await _transactionRepo.addTransaction(
        ledgerId: ledgerId,
        type: type,
        amount: amount,
        categoryId: categoryId,
        accountId: accountId,
        toAccountId: toAccountId,
        happenedAt: happenedAt,
        note: note,
        syncId: syncId,
        categorySyncIdOverride: categorySyncIdOverride,
        accountSyncIdOverride: accountSyncIdOverride,
        toAccountSyncIdOverride: toAccountSyncIdOverride,
        excludeFromStats: excludeFromStats,
        excludeFromBudget: excludeFromBudget,
        recurringId: recurringId,
        currencyCode: cc,
        nativeAmount: na,
      );
      if (tracker != null || tagIds.isNotEmpty) {
        final tx = await _transactionRepo.getTransactionById(id);
        if (tx != null) {
          if (tagIds.isNotEmpty) {
            await _replaceTransactionTags(tx,
                tagIds.any((id) => id < 0) ? ledger.syncId : null, tagIds);
          }
          await tracker?.recordLedgerChange(
            entityType: 'transaction',
            entityId: id,
            entitySyncId: tx.syncId!,
            ledgerId: ledgerId,
            action: 'create',
          );
        }
      }
      return id;
    });
  }

  @override
  Future<int> insertTransactionsBatch(
    List<TransactionsCompanion> items, {
    bool recordChanges = true,
  }) async {
    // recordChanges=false:FullPull 走静默写入路径,云端拉下来的数据**不**再
    // 反向 push 回去(否则 10k 条 fullPull 会产生 10k 行 local_changes,触发
    // SyncCoordinator 反向同步,白白多一轮)。
    if (!recordChanges || changeTracker == null || items.isEmpty) {
      return _transactionRepo.insertTransactionsBatch(items);
    }
    // 预填充 syncId,这样插入完能根据 syncId 查回行,逐条登记 create change。
    // 子仓库虽然也会自动补 syncId,但补完是局部变量,wrapper 这里看不到,所
    // 以不能依赖。
    final effective = items.map((item) {
      if (item.syncId == const d.Value.absent() || item.syncId.value == null) {
        return item.copyWith(syncId: d.Value(_uuid.v4()));
      }
      return item;
    }).toList();
    return db.transaction(() async {
      final n = await _transactionRepo.insertTransactionsBatch(effective);
      final syncIds =
          effective.map((c) => c.syncId.value).whereType<String>().toList();
      if (syncIds.isEmpty) return n;
      final inserted = await (db.select(db.transactions)
            ..where((t) => t.syncId.isIn(syncIds)))
          .get();
      for (final tx in inserted) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'create',
        );
      }
      return n;
    });
  }

  @override
  Future<void> updateTransaction({
    required int id,
    required String type,
    required double amount,
    int? categoryId,
    String? note,
    DateTime? happenedAt,
    dynamic accountId,
    String? categorySyncIdOverride,
    String? accountSyncIdOverride,
    String? toAccountSyncIdOverride,
    bool? excludeFromStats,
    bool? excludeFromBudget,
    String? currencyCode,
    double? nativeAmount,
  }) async {
    return db.transaction(() async {
      final old = await _transactionRepo.getTransactionById(id);
      if (old == null) return;
      final ledger = await _requireTransactionLedger(old.ledgerId);
      // v30 联动兜底(与 Cloud merge/mutator 的 L14 同规则):调用方不传两字段时——
      //   a) 账户变了(如转账换账户对,transfer_form 不传币种)→ 币种应跟随新
      //      账户,按新币种重新解析+折算(审查发现:原只联动 amount,换账户后
      //      currencyCode 残留旧币种);
      //   b) 仅 amount 变了 → 按该笔隐含汇率联动缩放;amount 未变 → 不动。
      var effCurrency = currencyCode;
      var effNative = nativeAmount;
      if (currencyCode == null && nativeAmount == null) {
        final int? newAccountId = accountId is d.Value<int?>
            ? accountId.value
            : (accountId is int ? accountId : old.accountId);
        final accountChanged = (accountId is d.Value<int?> || accountId is int) &&
            newAccountId != old.accountId;
        if (accountChanged) {
          final (cc, na) = await _resolveTxCurrency(
            ledger: ledger,
            accountId: newAccountId,
            amount: amount,
          );
          effCurrency = cc;
          effNative = na;
        } else if (old.nativeAmount != null && old.amount != amount) {
          final oldNative = old.nativeAmount!;
          if (old.amount == 0 || oldNative == old.amount) {
            effNative = amount; // 同币种/未折算(隐含汇率 1)→ 跟随
          } else {
            effNative = oldNative / old.amount * amount; // 外币按隐含汇率缩放
          }
        }
      }
      await _transactionRepo.updateTransaction(
        id: id,
        type: type,
        amount: amount,
        categoryId: categoryId,
        note: note,
        happenedAt: happenedAt,
        accountId: accountId,
        categorySyncIdOverride: categorySyncIdOverride,
        accountSyncIdOverride: accountSyncIdOverride,
        toAccountSyncIdOverride: toAccountSyncIdOverride,
        excludeFromStats: excludeFromStats,
        excludeFromBudget: excludeFromBudget,
        currencyCode: effCurrency,
        nativeAmount: effNative,
      );
      if (changeTracker != null && old.syncId != null) {
        final updated = await _transactionRepo.getTransactionById(id);
        if (updated != null) await changeTracker!.recordTransactionEdit(old, updated);
      }
    });
  }

  @override
  Future<void> deleteTransaction(int id) async {
    return db.transaction(() async {
      if (changeTracker != null) {
        final tx = await _transactionRepo.getTransactionById(id);
        if (tx?.syncId != null) {
          await changeTracker!.recordLedgerChange(
            entityType: 'transaction',
            entityId: id,
            entitySyncId: tx!.syncId!,
            ledgerId: tx.ledgerId,
            action: 'delete',
          );
        }
      }
      await _transactionRepo.deleteTransaction(id);
    });
  }

  @override
  Future<Transaction?> getTransactionById(int id) =>
      _transactionRepo.getTransactionById(id);

  // ---------------------------------------------------------------------
  // v30 交易级多币种:折算兜底 + 重算/检测(.docs/multi-currency-ledger)
  // ---------------------------------------------------------------------

  /// 以 [base] 为本位币合成有效汇率(手动 > 最新自动)。repo 层不读 provider,
  /// 聚合层自身实现 ExchangeRateRepository,直接查表合成。
  Future<Map<String, EffectiveRate>> _effectiveRatesFor(String base) async {
    final autos = await getLatestAutoRates(base);
    final overrides = await getOverrides(base);
    return mergeEffectiveRates(
      autoRates: [
        for (final r in autos)
          (quote: r.quoteCurrency, rate: r.rate, rateDate: r.rateDate)
      ],
      overrides: [
        for (final o in overrides) (quote: o.quoteCurrency, rate: o.rate)
      ],
    );
  }

  Future<Ledger> _requireTransactionLedger(int ledgerId) async {
    final ledger = await getLedgerById(ledgerId);
    if (ledger == null) throw RecordingLedgerException.missing;
    return ledger;
  }

  /// 兜底解析 (currencyCode, nativeAmount):
  /// currencyCode ??= 账户币种 ?? 账本本位币;
  /// nativeAmount ??= 同币种 → amount;外币 → 有效汇率折算,取不到 → amount
  /// (恰命中 L11 检测条件 currencyCode≠base && native==amount,横幅可捞回)。
  Future<(String, double)> _resolveTxCurrency({
    required Ledger ledger,
    required int? accountId,
    required double amount,
    String? currencyCode,
    double? nativeAmount,
  }) async {
    // 两字段都显式传入(UI 记账主路径)→ 零查询直通,批量调用不放大 I/O
    if (currencyCode != null &&
        currencyCode.isNotEmpty &&
        nativeAmount != null) {
      return (currencyCode.toUpperCase(), nativeAmount);
    }
    final base =
        (ledger.currency.isNotEmpty ? ledger.currency : 'CNY').toUpperCase();
    var cc = currencyCode?.toUpperCase();
    if (cc == null || cc.isEmpty) {
      final acc = accountId == null ? null : await getAccount(accountId);
      cc = ((acc?.currency.isNotEmpty ?? false) ? acc!.currency : base)
          .toUpperCase();
    }
    var na = nativeAmount;
    if (na == null) {
      if (cc == base) {
        na = amount;
      } else {
        final rates = await _effectiveRatesFor(base);
        na = computeNativeAmount(
                amount: amount,
                accountCurrency: cc,
                ledgerBase: base,
                rates: rates) ??
            amount;
      }
    }
    return (cc, na);
  }

  /// 重算核心:遍历该账本交易按 [base] 重算 nativeAmount。
  /// [onlyUnconverted]=true → 只补「currencyCode≠base 且 native==amount」的
  /// 存量外币交易(L11);false → 全量(改本位币,§八)。
  /// 每笔改动**必须**逐笔记 change(L13:changeTracker 挂本层,直接 db.update
  /// 不产 change → 云端投影永远旧值、full_pull 会把重算成果冲回)。
  Future<int> _recalcNativeAmounts(
    int ledgerId,
    String base, {
    required bool onlyUnconverted,
  }) =>
      // 单事务包裹:逐笔 UPDATE + change INSERT 不再各自 commit/fsync
      // (万笔账本从 ~2 万次独立 commit 降到 1 次)
      db.transaction(() => _recalcNativeAmountsInner(ledgerId, base,
          onlyUnconverted: onlyUnconverted));

  Future<int> _recalcNativeAmountsInner(
    int ledgerId,
    String base, {
    required bool onlyUnconverted,
  }) async {
    final baseUp = base.toUpperCase();
    final rates = await _effectiveRatesFor(baseUp);
    final txs = await (db.select(db.transactions)
          ..where((t) => t.ledgerId.equals(ledgerId)))
        .get();
    // 预取账户币种 map,兜底 currency_code IS NULL 的行(绕过 repo 的历史写入)
    final accounts = await (db.select(db.accounts)).get();
    final accCurrency = {
      for (final a in accounts) a.id: a.currency.toUpperCase()
    };
    var n = 0;
    for (final t in txs) {
      final cc = (t.currencyCode ??
              (t.accountId != null ? accCurrency[t.accountId!] : null) ??
              baseUp)
          .toUpperCase();
      if (cc == baseUp) {
        // 本位币交易:全量重算时对齐 native=amount(改本位币后旧快照失效);
        // 补折算模式跳过(非外币)。
        if (onlyUnconverted || t.nativeAmount == t.amount) continue;
        await (db.update(db.transactions)..where((x) => x.id.equals(t.id)))
            .write(TransactionsCompanion(nativeAmount: d.Value(t.amount)));
      } else {
        if (onlyUnconverted &&
            t.nativeAmount != null &&
            t.nativeAmount != t.amount) {
          continue; // 已折算过,不动(L11 只补从没折算的)
        }
        var na = computeNativeAmount(
            amount: t.amount,
            accountCurrency: cc,
            ledgerBase: baseUp,
            rates: rates);
        if (na == null) {
          if (onlyUnconverted) {
            // 补折算模式:native==amount 原样保留,横幅继续亮,下次有汇率再补
            continue;
          }
          // 全量重算(改本位币):旧 native 是按【旧本位币】折算的,保留它比
          // 1:1 更错且 native≠amount 使 L11 永远检测不到 → 退化 =amount,
          // 让 L11 横幅能捞回(审查发现:原 continue 会留下永久静默错值)。
          na = t.amount;
        }
        if (t.nativeAmount == na && t.currencyCode != null) continue; // 无变化
        await (db.update(db.transactions)..where((x) => x.id.equals(t.id)))
            .write(TransactionsCompanion(
          nativeAmount: d.Value(na),
          // 顺手补齐 NULL currencyCode(历史绕过写入)
          currencyCode: d.Value(cc),
        ));
      }
      if (changeTracker != null && t.syncId != null) {
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: t.id,
          entitySyncId: t.syncId!,
          ledgerId: ledgerId,
          action: 'update',
        );
      }
      n++;
    }
    if (n > 0) {
      logger.info('LocalRepository',
          '多币种重算完成 ledger=$ledgerId base=$baseUp onlyUnconverted=$onlyUnconverted 改动 $n 笔');
    }
    return n;
  }

  @override
  Future<int> recalcNativeAmountsForLedger(int ledgerId, String newBase) =>
      _recalcNativeAmounts(ledgerId, newBase, onlyUnconverted: false);

  @override
  Future<int> recomputeForeignTxForLedger(int ledgerId) async {
    final ledger = await getLedgerById(ledgerId);
    final base =
        ((ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY')
            .toUpperCase();
    return _recalcNativeAmounts(ledgerId, base, onlyUnconverted: true);
  }

  @override
  Future<int> countUnconvertedForeignTx(int ledgerId) async {
    final ledger = await getLedgerById(ledgerId);
    final base =
        ((ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY')
            .toUpperCase();
    // currency_code IS NULL 的行(绕过 repo 的历史写入)LEFT JOIN 账户币种兜底
    final row = await db.customSelect(
      'SELECT COUNT(*) AS cnt FROM transactions t '
      'LEFT JOIN accounts a ON a.id = t.account_id '
      'WHERE t.ledger_id = ?1 '
      "AND UPPER(COALESCE(t.currency_code, a.currency, ?2)) != ?2 "
      'AND t.native_amount = t.amount',
      variables: [d.Variable.withInt(ledgerId), d.Variable.withString(base)],
      readsFrom: {db.transactions, db.accounts},
    ).getSingle();
    return row.read<int>('cnt');
  }

  @override
  Future<int> countForeignCurrencyTx(int ledgerId) async {
    final ledger = await getLedgerById(ledgerId);
    final base =
        ((ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY')
            .toUpperCase();
    final row = await db.customSelect(
      'SELECT COUNT(*) AS cnt FROM transactions t '
      'LEFT JOIN accounts a ON a.id = t.account_id '
      'WHERE t.ledger_id = ?1 '
      "AND UPPER(COALESCE(t.currency_code, a.currency, ?2)) != ?2",
      variables: [d.Variable.withInt(ledgerId), d.Variable.withString(base)],
      readsFrom: {db.transactions, db.accounts},
    ).getSingle();
    return row.read<int>('cnt');
  }

  @override
  Future<List<int>> insertTransactionsBatchWithRelations({
    required List<TransactionsCompanion> transactions,
    Map<int, List<int>> tagIdsByIndex = const {},
    Map<int, List<BatchAttachmentData>> attachmentsByIndex = const {},
    bool recordChanges = true,
  }) async {
    if (transactions.isEmpty) return const [];
    // recordChanges=false / 没挂 changeTracker → 直接走子仓库,不补 change log。
    if (!recordChanges || changeTracker == null) {
      return _transactionRepo.insertTransactionsBatchWithRelations(
        transactions: transactions,
        tagIdsByIndex: tagIdsByIndex,
        attachmentsByIndex: attachmentsByIndex,
      );
    }
    // 预填充 syncId 让 wrapper 也能根据 syncId 查回行后登记 change(子仓库会
    // 看到这些已填的 syncId,不会重复生成)。
    final effective = transactions.map((tx) {
      if (tx.syncId == const d.Value.absent() || tx.syncId.value == null) {
        return tx.copyWith(syncId: d.Value(_uuid.v4()));
      }
      return tx;
    }).toList();
    return db.transaction(() async {
      final ids = await _transactionRepo.insertTransactionsBatchWithRelations(
        transactions: effective,
        tagIdsByIndex: tagIdsByIndex,
        attachmentsByIndex: attachmentsByIndex,
      );
      // 一次性 batch insert N 条 transaction:create change,代替逐条
      // recordLedgerChange,把 N 次跨 isolate boundary 摊成 1 次。
      final syncIds =
          effective.map((c) => c.syncId.value).whereType<String>().toList();
      if (syncIds.isEmpty) return ids;
      final inserted = await (db.select(db.transactions)
            ..where((t) => t.syncId.isIn(syncIds)))
          .get();
      await db.batch((b) {
        for (final tx in inserted) {
          if (tx.syncId == null) continue;
          b.insert(
            db.localChanges,
            LocalChangesCompanion.insert(
              entityType: 'transaction',
              entityId: tx.id,
              entitySyncId: tx.syncId!,
              ledgerId: tx.ledgerId,
              action: 'create',
            ),
          );
        }
      });
      return ids;
    });
  }

  @override
  Future<int> insertTransactionCompanion(
    TransactionsCompanion item, {
    bool recordChanges = true,
  }) async {
    if (!recordChanges || changeTracker == null) {
      return _transactionRepo.insertTransactionCompanion(item);
    }
    // 带标签/附件的交易走这条单条插入路径(见 data_import_service.dart:510)。
    // 之前此处只 delegate,导入完没登记 transaction:create 变更,云端拿不到
    // 这部分交易。现在跟 insertTransactionsBatch 一样补登记。
    return db.transaction(() async {
      final id = await _transactionRepo.insertTransactionCompanion(item);
      final tx = await _transactionRepo.getTransactionById(id);
      if (tx != null && tx.syncId != null) {
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'create',
        );
      }
      return id;
    });
  }

  @override
  Stream<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> transactionsWithCategoryAll({int? ledgerId}) =>
      _transactionRepo.transactionsWithCategoryAll(ledgerId: ledgerId);

  /// 转发历史备注聚合查询，保持交易数据访问统一由子仓储处理。
  @override
  Future<List<NoteHistoryEntry>> getNoteHistory({
    required int ledgerId,
    int? categoryId,
    String? categorySyncId,
    required NoteHistorySort sort,
    int limit = 20,
  }) =>
      _transactionRepo.getNoteHistory(
        ledgerId: ledgerId,
        categoryId: categoryId,
        categorySyncId: categorySyncId,
        sort: sort,
        limit: limit,
      );

  @override
  Future<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> getRecentTransactionsWithCategory({
    required int ledgerId,
    required int limit,
  }) =>
      _transactionRepo.getRecentTransactionsWithCategory(
          ledgerId: ledgerId, limit: limit);

  @override
  Future<HomeTransactionPreview> getHomeTransactionPreview({
    required int ledgerId,
    int limit = 20,
  }) {
    if (limit < 1 || limit > 100) {
      throw ArgumentError.value(limit, 'limit', 'Preview must remain bounded');
    }
    return db.transaction(() async {
      final recent = await getRecentTransactionsWithCategory(
          ledgerId: ledgerId, limit: limit);
      final ids = recent.map((row) => row.t.id).toList(growable: false);
      final tags = await getTagsForTransactions(ids);
      final attachments = await getAttachmentCountsForTransactions(ids);
      final count = await db.customSelect(
          'SELECT COUNT(*) AS count FROM transactions WHERE ledger_id = ?',
          variables: [d.Variable.withInt(ledgerId)],
          readsFrom: {db.transactions}).getSingle();
      final days = <String, DateTime>{};
      for (final row in recent) {
        final date = row.t.happenedAt.toLocal();
        final day = DateTime(date.year, date.month, date.day);
        days[day.toIso8601String().substring(0, 10)] = day;
      }
      final totals = <String, TransactionDayTotals>{};
      for (final entry in days.entries) {
        final start = entry.value;
        final end = DateTime(start.year, start.month, start.day + 1);
        // Match the existing journal day header: exclude flags do not filter
        // these totals, transfers do not contribute, refunds keep their sign.
        final total = await db.customSelect('''
          SELECT
            COALESCE(SUM(CASE WHEN type = 'income'
              THEN COALESCE(native_amount, amount) ELSE 0 END), 0) AS income,
            COALESCE(SUM(CASE WHEN type = 'expense'
              THEN COALESCE(native_amount, amount) ELSE 0 END), 0) AS expense
          FROM transactions
          WHERE ledger_id = ? AND happened_at >= ? AND happened_at < ?
          ''', variables: [
          d.Variable.withInt(ledgerId),
          d.Variable.withDateTime(start),
          d.Variable.withDateTime(end),
        ], readsFrom: {
          db.transactions
        }).getSingle();
        totals[entry.key] = (
          income: total.read<double>('income'),
          expense: total.read<double>('expense'),
        );
      }
      return HomeTransactionPreview(
          ledgerId: ledgerId,
          totalCount: count.read<int>('count'),
          dayTotals: Map.unmodifiable(totals),
          rows: List.unmodifiable(recent.map((row) => (
                t: row.t,
                category: row.category,
                account: row.account,
                toAccount: row.toAccount,
                tags: List<Tag>.unmodifiable(tags[row.t.id] ?? const []),
                attachmentCount: attachments[row.t.id] ?? 0,
                accountName: row.account?.name,
                toAccountName: row.toAccount?.name,
              ))));
    });
  }

  @override
  Stream<int> watchTransactionCount({
    required int ledgerId,
    TransactionDateRange? range,
  }) =>
      _transactionRepo.watchTransactionCount(ledgerId: ledgerId, range: range);

  @override
  Future<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> getTransactionsWithCategoryInRange({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
  }) =>
      _transactionRepo.getTransactionsWithCategoryInRange(
        ledgerId: ledgerId,
        start: start,
        end: end,
      );

  @override
  Future<
      List<
          ({
            Transaction t,
            Category? category,
            Account? account,
            Account? toAccount
          })>> getTransactionsWithCategoryByIds({
    required int ledgerId,
    required List<int> transactionIds,
  }) =>
      _transactionRepo.getTransactionsWithCategoryByIds(
        ledgerId: ledgerId,
        transactionIds: transactionIds,
      );

  @override
  Future<int> countByTypeInRange({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
      _transactionRepo.countByTypeInRange(
        ledgerId: ledgerId,
        type: type,
        start: start,
        end: end,
      );

  @override
  Future<List<Transaction>> getTransactionsByLedger(int ledgerId) =>
      _transactionRepo.getTransactionsByLedger(ledgerId);

  @override
  Future<List<Transaction>> getTransactionsByLedgerInRange({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
  }) =>
      _transactionRepo.getTransactionsByLedgerInRange(
        ledgerId: ledgerId,
        start: start,
        end: end,
      );

  @override
  Future<List<Transaction>> getRecentTransactions(
    int ledgerId, {
    int limit = 10,
  }) =>
      _transactionRepo.getRecentTransactions(ledgerId, limit: limit);

  @override
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  }) async {
    if (transactionIds.isEmpty) return 0;
    final ids = transactionIds.toList(growable: false);

    return trackedWrite(db, () => changeTracker, (tracker) async {
      final ledger = await _ledgerRepo.getLedgerById(ledgerId);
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

      final syncIds = await _transactionRepo.replaceNoteRows(
        ledgerId: ledgerId,
        ids: ids,
        note: note,
        requireSyncIds: tracker != null,
      );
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
      return ids.length;
    });
  }

  @override
  Future<void> updateTransactionFields({
    required int id,
    dynamic accountId,
    dynamic toAccountId,
    String? accountSyncIdOverride,
    String? toAccountSyncIdOverride,
    bool writeAccountSyncIdOverride = false,
    bool writeToAccountSyncIdOverride = false,
    int? categoryId,
    String? categorySyncIdOverride,
    bool writeCategory = false,
    String? note,
    bool writeNote = false,
  }) {
    Future<void> writeFields() => _transactionRepo.updateTransactionFields(
          id: id,
          accountId: accountId,
          toAccountId: toAccountId,
          accountSyncIdOverride: accountSyncIdOverride,
          toAccountSyncIdOverride: toAccountSyncIdOverride,
          writeAccountSyncIdOverride: writeAccountSyncIdOverride,
          writeToAccountSyncIdOverride: writeToAccountSyncIdOverride,
          categoryId: categoryId,
          categorySyncIdOverride: categorySyncIdOverride,
          writeCategory: writeCategory,
          note: note,
          writeNote: writeNote,
        );
    final tracker = changeTracker;
    if (tracker == null) return writeFields();

    // 单笔调用也要保证字段修改与待推登记一起提交，批量调用仍由外层事务整批回滚。
    return db.transaction(() async {
      await writeFields();
      final tx = await _transactionRepo.getTransactionById(id);
      if (tx == null || tx.syncId == null) return;
      // 局部编辑沿用整笔 LWW。完整编辑入口仍由 recordTransactionEdit 计算字段差异。
      await tracker.recordLedgerChange(
        entityType: 'transaction',
        entityId: tx.id,
        entitySyncId: tx.syncId!,
        ledgerId: tx.ledgerId,
        action: 'update',
      );
    });
  }

  @override
  Future<Transaction?> getFirstTransactionByLedger(int ledgerId) =>
      _transactionRepo.getFirstTransactionByLedger(ledgerId);

  @override
  Future<Transaction?> getLastTransactionByLedger(int ledgerId) =>
      _transactionRepo.getLastTransactionByLedger(ledgerId);

  @override
  Future<DateTime?> getEarliestTransactionDate() =>
      _transactionRepo.getEarliestTransactionDate();

  Future<int> moveTransactionsLocally({
    required int sourceLedgerId,
    required int targetLedgerId,
    required Set<int> transactionIds,
  }) =>
      db.transaction(() async {
        if (changeTracker != null) {
          throw StateError('BeeCount Cloud must commit the move first');
        }
        final source = await getLedgerById(sourceLedgerId);
        final target = await getLedgerById(targetLedgerId);
        if (source == null ||
            target == null ||
            !canMoveTransactionsBetween(source, target)) {
          throw StateError('Ineligible ledgers');
        }
        final ids = transactionIds.toList();
        var moved = 0;
        for (var start = 0; start < ids.length; start += 500) {
          moved += await (db.update(db.transactions)
                ..where((tx) =>
                    tx.ledgerId.equals(sourceLedgerId) &
                    tx.id.isIn(ids.skip(start).take(500))))
              .write(TransactionsCompanion(ledgerId: d.Value(targetLedgerId)));
        }
        if (moved != ids.length) throw StateError('Transaction selection changed');
        return moved;
      });

  /// v30:该账本交易涉及的全部外币币种(≠本位币,含 NULL 列按账户币种兜底后
  /// 的判定)。补折算/改本位币重算前把它们并入汇率拉取(extraQuotes),否则
  /// 无对应账户的币种(CSV 导入/手选)拉不到汇率,重算永远补不上。
  @override
  Future<Set<String>> getLedgerForeignCurrencies(int ledgerId) async {
    final ledger = await getLedgerById(ledgerId);
    final base =
        ((ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY')
            .toUpperCase();
    final rows = await db.customSelect(
      'SELECT DISTINCT UPPER(COALESCE(t.currency_code, a.currency, ?2)) AS cc '
      'FROM transactions t LEFT JOIN accounts a ON a.id = t.account_id '
      'WHERE t.ledger_id = ?1',
      variables: [d.Variable.withInt(ledgerId), d.Variable.withString(base)],
      readsFrom: {db.transactions, db.accounts},
    ).get();
    return {
      for (final r in rows)
        if (r.read<String>('cc') != base) r.read<String>('cc')
    };
  }

  /// v30:按 picker 给的账户 id 解析币种 —— 正数查主表;负数是共享账本
  /// Owner 资源的 synthetic id(§7),查 SharedLedgerAccounts 镜像。
  /// (审查发现:金额弹窗对 synthetic 账户解析不到币种,外币被静默按本位币。)
  @override
  Future<String?> getAccountCurrencyByAnyId(int accountId) async {
    if (accountId >= 0) {
      final acc = await getAccount(accountId);
      return (acc?.currency.isNotEmpty ?? false)
          ? acc!.currency.toUpperCase()
          : null;
    }
    final acc = await db.findAccountBySyntheticId(accountId);
    return (acc?.currency.isNotEmpty ?? false)
        ? acc!.currency.toUpperCase()
        : null;
  }

  /// 共享账本:本地 tx 写完后回填 createdByUserId / lastEditedByUserId。
  /// 详见 [LocalTransactionRepository.markTxAuthor]。
  Future<void> markTxAuthor({
    required int txId,
    required String userId,
    required bool isCreate,
  }) =>
      _transactionRepo.markTxAuthor(
        txId: txId,
        userId: userId,
        isCreate: isCreate,
      );

  // ==================== 日历功能相关 ====================

  @override
  Future<Map<String, (double, double)>> getDailyTotalsByMonth({
    required int ledgerId,
    required DateTime month,
  }) =>
      _transactionRepo.getDailyTotalsByMonth(ledgerId: ledgerId, month: month);

  @override
  Future<
      List<
          ({
            Transaction t,
            Category? category,
            List<Tag> tags,
            List<TransactionAttachment> attachments,
            Account? account,
          })>> getTransactionsByDate({
    required int ledgerId,
    required DateTime date,
  }) =>
      _transactionRepo.getTransactionsByDate(ledgerId: ledgerId, date: date);

  @override
  Future<
      List<
          ({
            Transaction t,
            Category? category,
            List<Tag> tags,
            List<TransactionAttachment> attachments,
            Account? account,
          })>> getTransactionsByDateRange({
    required int ledgerId,
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      _transactionRepo.getTransactionsByDateRange(
          ledgerId: ledgerId, startDate: startDate, endDate: endDate);

  @override
  Future<List<String>> getTransactionDatesByMonth({
    required int ledgerId,
    required DateTime month,
  }) =>
      _transactionRepo.getTransactionDatesByMonth(
          ledgerId: ledgerId, month: month);

  @override
  Future<Transaction?> getTransactionBySyncId(String syncId) =>
      _transactionRepo.getTransactionBySyncId(syncId);

  @override
  Future<void> updateTransactionBySyncId({
    required String syncId,
    required String type,
    required double amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    required DateTime happenedAt,
    String? note,
  }) =>
      _transactionRepo.updateTransactionBySyncId(
        syncId: syncId,
        type: type,
        amount: amount,
        categoryId: categoryId,
        accountId: accountId,
        toAccountId: toAccountId,
        happenedAt: happenedAt,
        note: note,
      );

  @override
  Future<void> deleteTransactionBySyncId(String syncId) =>
      _transactionRepo.deleteTransactionBySyncId(syncId);

  @override
  Future<Map<String, int>> updateTransactionsBatchBySyncId(
    List<TransactionUpdateBySyncIdData> updates, {
    bool recordChanges = true,
  }) async {
    if (updates.isEmpty) return const {};
    if (!recordChanges || changeTracker == null) {
      return _transactionRepo.updateTransactionsBatchBySyncId(updates);
    }
    return db.transaction(() async {
      final syncIdToTxId =
          await _transactionRepo.updateTransactionsBatchBySyncId(updates);
      if (syncIdToTxId.isEmpty) return syncIdToTxId;
      // 反查 ledgerId 用于 change log
      final txs = await (db.select(db.transactions)
            ..where((t) => t.syncId.isIn(syncIdToTxId.keys.toList())))
          .get();
      await db.batch((b) {
        for (final tx in txs) {
          if (tx.syncId == null) continue;
          b.insert(
            db.localChanges,
            LocalChangesCompanion.insert(
              entityType: 'transaction',
              entityId: tx.id,
              entitySyncId: tx.syncId!,
              ledgerId: tx.ledgerId,
              action: 'update',
            ),
          );
        }
      });
      return syncIdToTxId;
    });
  }

  @override
  Future<int> deleteTransactionsBatchBySyncIds(
    List<String> syncIds, {
    bool recordChanges = true,
  }) async {
    if (syncIds.isEmpty) return 0;
    // recordChanges=false / 无 changeTracker → 直接走子仓库,不写 change log
    if (!recordChanges || changeTracker == null) {
      return _transactionRepo.deleteTransactionsBatchBySyncIds(syncIds);
    }
    return db.transaction(() async {
      // 先 SELECT 出待删的 tx(留下 ledgerId / syncId 用于 change log)
      final rows = await (db.select(db.transactions)
            ..where((t) => t.syncId.isIn(syncIds)))
          .get();
      if (rows.isEmpty) return 0;
      final deleted =
          await _transactionRepo.deleteTransactionsBatchBySyncIds(syncIds);
      // 一次性 batch insert N 条 transaction:delete change,代替逐条
      // recordLedgerChange,跨 isolate boundary 从 N 次降到 1 次。
      await db.batch((b) {
        for (final tx in rows) {
          if (tx.syncId == null) continue;
          b.insert(
            db.localChanges,
            LocalChangesCompanion.insert(
              entityType: 'transaction',
              entityId: tx.id,
              entitySyncId: tx.syncId!,
              ledgerId: tx.ledgerId,
              action: 'delete',
            ),
          );
        }
      });
      return deleted;
    });
  }

  // ============================================
  // CategoryRepository 接口实现 - 委托给 LocalCategoryRepository
  // ============================================

  Future<void> _recordCategoryChange(int id, String action) async {
    final tracker = changeTracker;
    if (tracker == null) return;
    final syncId = (await _categoryRepo.getCategoryById(id))?.syncId;
    if (syncId == null) return;
    await tracker.recordUserGlobalChange(
      entityType: 'category',
      entityId: id,
      entitySyncId: syncId,
      action: action,
    );
  }

  @override
  Future<int> createCategory({
    required String name,
    required String kind,
    String? icon,
    int? sortOrder,
    int level = 1,
    int? parentId,
    String? syncId,
  }) async {
    return db.transaction(() async {
      final id = await _categoryRepo.createCategory(
        name: name,
        kind: kind,
        icon: icon,
        sortOrder: sortOrder,
        level: level,
        parentId: parentId,
        syncId: syncId,
      );
      await _recordCategoryChange(id, 'create');
      return id;
    });
  }

  @override
  Future<int> createSubCategory({
    required int parentId,
    required String name,
    required String kind,
    String? icon,
    int? sortOrder,
    String? syncId,
  }) async {
    return db.transaction(() async {
      final id = await _categoryRepo.createSubCategory(
        parentId: parentId,
        name: name,
        kind: kind,
        icon: icon,
        sortOrder: sortOrder,
        syncId: syncId,
      );
      await _recordCategoryChange(id, 'create');
      return id;
    });
  }

  @override
  Future<void> updateCategory(int id,
      {String? name, String? icon, int? parentId, int? level}) async {
    await db.transaction(() async {
      await _categoryRepo.updateCategory(id,
          name: name, icon: icon, parentId: parentId, level: level);
      await _recordCategoryChange(id, 'update');
    });
  }

  @override
  Future<void> deleteCategory(int id) => _categoryRepo.deleteCategory(id);

  @override
  Future<void> deleteCategoriesByIds(List<int> ids) =>
      _categoryRepo.deleteCategoriesByIds(ids);

  @override
  Future<int> upsertCategory({
    required String name,
    required String kind,
    String? icon,
    int? sortOrder,
  }) =>
      _categoryRepo.upsertCategory(
          name: name, kind: kind, icon: icon, sortOrder: sortOrder);

  @override
  Future<Category?> getCategoryById(int categoryId) =>
      _categoryRepo.getCategoryById(categoryId);

  @override
  Future<List<Category>> getTopLevelCategories(String kind) =>
      _categoryRepo.getTopLevelCategories(kind);

  @override
  Future<List<Category>> getSubCategories(int parentId) =>
      _categoryRepo.getSubCategories(parentId);

  @override
  Future<List<Category>> getUsableCategories(String kind) =>
      _categoryRepo.getUsableCategories(kind);

  @override
  Future<bool> isCategoryNameDuplicate(
          {required String name, required String kind, int? excludeId}) =>
      _categoryRepo.isCategoryNameDuplicate(
          name: name, kind: kind, excludeId: excludeId);

  @override
  Future<bool> hasSubCategories(int categoryId) =>
      _categoryRepo.hasSubCategories(categoryId);

  @override
  Future<int> getSubCategoryCount(int categoryId) =>
      _categoryRepo.getSubCategoryCount(categoryId);

  @override
  Future<int> getTransactionCountByCategory(int categoryId) =>
      _categoryRepo.getTransactionCountByCategory(categoryId);

  @override
  Future<Map<int, int>> getAllCategoryTransactionCounts() =>
      _categoryRepo.getAllCategoryTransactionCounts();

  @override
  Future<({int totalCount, double totalAmount, double averageAmount})>
      getCategorySummary(int categoryId) =>
          _categoryRepo.getCategorySummary(categoryId);

  @override
  Future<List<Transaction>> getTransactionsByCategory(int categoryId) =>
      _categoryRepo.getTransactionsByCategory(categoryId);

  @override
  Future<List<Transaction>> getTransactionsByCategoryWithSort(
    int categoryId, {
    String sortBy = 'time',
    bool ascending = false,
  }) =>
      _categoryRepo.getTransactionsByCategoryWithSort(
        categoryId,
        sortBy: sortBy,
        ascending: ascending,
      );

  @override
  Future<int> migrateCategory(
      {required int fromCategoryId, required int toCategoryId}) async {
    if (changeTracker == null) {
      return _categoryRepo.migrateCategory(
        fromCategoryId: fromCategoryId,
        toCategoryId: toCategoryId,
      );
    }
    return db.transaction(() async {
      // 预查受影响的交易,迁移完后逐条登记 update change。
      final affected = await (db.select(db.transactions)
            ..where((t) => t.categoryId.equals(fromCategoryId)))
          .get();
      final n = await _categoryRepo.migrateCategory(
        fromCategoryId: fromCategoryId,
        toCategoryId: toCategoryId,
      );
      for (final tx in affected) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'update',
        );
      }
      return n;
    });
  }

  @override
  Future<({int migratedTransactions, int migratedSubCategories})>
      migrateCategoryTransactions({
    required int fromCategoryId,
    required int toCategoryId,
  }) async {
    if (changeTracker == null) {
      return _categoryRepo.migrateCategoryTransactions(
        fromCategoryId: fromCategoryId,
        toCategoryId: toCategoryId,
      );
    }
    return db.transaction(() async {
      // 预查 fromCategory + 子分类(level=1 时),以及所有可能受影响的交易。
      // 子分类有两种命运:
      //   - 目标父类下已有同名 → 子分类被合并(删除)
      //   - 没有同名 → 子分类被移动(parentId 改变)
      // 用"迁移前 vs 迁移后"对比来区分这两种情况,避免提前 hardcode 决策。
      final fromCategory = await _categoryRepo.getCategoryById(fromCategoryId);
      final subCategories = fromCategory?.level == 1
          ? await _categoryRepo.getSubCategories(fromCategoryId)
          : <Category>[];
      final affectedCategoryIds = [
        fromCategoryId,
        ...subCategories.map((s) => s.id),
      ];
      final affectedTxs = await (db.select(db.transactions)
            ..where((t) => t.categoryId.isIn(affectedCategoryIds)))
          .get();

      final result = await _categoryRepo.migrateCategoryTransactions(
        fromCategoryId: fromCategoryId,
        toCategoryId: toCategoryId,
      );

      // 受影响交易: categoryId 变了,登记 update。
      for (final tx in affectedTxs) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'update',
        );
      }
      // 子分类:迁移后查不到 → 被合并删除;parentId 变了 → 被移动。
      for (final sub in subCategories) {
        if (sub.syncId == null) continue;
        final after = await _categoryRepo.getCategoryById(sub.id);
        if (after == null) {
          await changeTracker!.recordUserGlobalChange(
            entityType: 'category',
            entityId: sub.id,
            entitySyncId: sub.syncId!,
            action: 'delete',
          );
        } else if (after.parentId != sub.parentId) {
          await changeTracker!.recordUserGlobalChange(
            entityType: 'category',
            entityId: sub.id,
            entitySyncId: sub.syncId!,
            action: 'update',
          );
        }
      }
      return result;
    });
  }

  @override
  Future<({int transactionCount, bool canMigrate})> getCategoryMigrationInfo({
    required int fromCategoryId,
    required int toCategoryId,
  }) =>
      _categoryRepo.getCategoryMigrationInfo(
        fromCategoryId: fromCategoryId,
        toCategoryId: toCategoryId,
      );

  @override
  Future<void> updateCategorySortOrders(
      List<({int id, int sortOrder})> updates) async {
    if (updates.isEmpty) return;
    final tracker = changeTracker;
    if (tracker == null) return _categoryRepo.updateCategorySortOrders(updates);

    final orders = {for (final update in updates) update.id: update.sortOrder};
    await db.transaction(() async {
      final categories = await (db.select(db.categories)
            ..where((row) => row.id.isIn(orders.keys)))
          .get();
      for (final category in categories) {
        final order = orders[category.id]!;
        if (category.sortOrder == order) continue;
        final syncId =
            (category.syncId ?? '').isEmpty ? _uuid.v4() : category.syncId!;
        await (db.update(db.categories)
              ..where((row) => row.id.equals(category.id)))
            .write(CategoriesCompanion(
                sortOrder: d.Value(order), syncId: d.Value(syncId)));
        await tracker.recordUserGlobalChange(
          entityType: 'category',
          entityId: category.id,
          entitySyncId: syncId,
          action: 'update',
        );
      }
    });
  }

  @override
  Future<String> getCategoryFullName(int categoryId) =>
      _categoryRepo.getCategoryFullName(categoryId);

  @override
  Stream<Category?> watchCategory(int categoryId) =>
      _categoryRepo.watchCategory(categoryId);

  @override
  Stream<List<Transaction>> watchTransactionsByCategory(int categoryId,
          {int? ledgerId}) =>
      _categoryRepo.watchTransactionsByCategory(categoryId, ledgerId: ledgerId);

  @override
  Stream<List<Category>> watchCategoryWithSubs(int categoryId) =>
      _categoryRepo.watchCategoryWithSubs(categoryId);

  @override
  Stream<List<({Category category, int transactionCount})>>
      watchCategoriesWithCount() => _categoryRepo.watchCategoriesWithCount();

  @override
  Future<List<Category>> getAllCategories() => _categoryRepo.getAllCategories();

  @override
  Future<List<Category>> getAllCategoriesIncludingShared() =>
      _categoryRepo.getAllCategoriesIncludingShared();

  @override
  Future<void> batchInsertCategories(
      List<CategoriesCompanion> categories) async {
    if (changeTracker == null || categories.isEmpty) {
      return _categoryRepo.batchInsertCategories(categories);
    }
    // 预填充 syncId 以便插入后查回登记 create change。子仓库 batchInsert
    // 不会自动补 syncId,companion 里没有的会被插成 NULL,跨设备同步对不上。
    final effective = categories.map((c) {
      if (c.syncId == const d.Value.absent() || c.syncId.value == null) {
        return c.copyWith(syncId: d.Value(_uuid.v4()));
      }
      return c;
    }).toList();
    await db.transaction(() async {
      await _categoryRepo.batchInsertCategories(effective);
      final syncIds =
          effective.map((c) => c.syncId.value).whereType<String>().toList();
      if (syncIds.isEmpty) return;
      final inserted = await (db.select(db.categories)
            ..where((c) => c.syncId.isIn(syncIds)))
          .get();
      for (final c in inserted) {
        if (c.syncId == null) continue;
        await changeTracker!.recordUserGlobalChange(
          entityType: 'category',
          entityId: c.id,
          entitySyncId: c.syncId!,
          action: 'create',
        );
      }
    });
  }

  @override
  Future<int> insertCategory(CategoriesCompanion category) =>
      _categoryRepo.insertCategory(category);

  @override
  Future<void> updateCategoryIcon(
    int id, {
    required String iconType,
    String? icon,
    String? customIconPath,
    String? communityIconId,
  }) async {
    await db.transaction(() async {
      await _categoryRepo.updateCategoryIcon(
        id,
        iconType: iconType,
        icon: icon,
        customIconPath: customIconPath,
        communityIconId: communityIconId,
      );
      await _recordCategoryChange(id, 'update');
    });
  }

  @override
  Future<void> clearCategoryCustomIcon(int id, {String? materialIcon}) async {
    await db.transaction(() async {
      await _categoryRepo.clearCategoryCustomIcon(id,
          materialIcon: materialIcon);
      await _recordCategoryChange(id, 'update');
    });
  }

  @override
  Future<List<String>> getCustomIconPaths() =>
      _categoryRepo.getCustomIconPaths();

  // 兼容入口可能补建或合并转账分类。读取快照、迁移引用和登记共同提交。
  @override
  Future<Category> getTransferCategory() =>
      trackedWrite(db, () => changeTracker, _ensureTransferCategory);

  Future<Category> _ensureTransferCategory(ChangeTracker? tracker) async {
    final all = await _categoryRepo.getAllTransferCategories();
    if (all.isEmpty) return _categoryRepo.getTransferCategory();
    if (all.length == 1) return all.single;

    final keeper = all.first;
    final dupes = all.sublist(1);
    final dupeIds = dupes.map((c) => c.id).toList();
    logger.warning(
      'LocalRepository',
      'transfer 分类发现 ${all.length} 条,合并 → keeper=${keeper.id} dupes=$dupeIds',
    );

    // 预查受影响的 transactions(为 ChangeTracker 记录)
    final affectedTxs = await (db.select(db.transactions)
          ..where((t) => t.categoryId.isIn(dupeIds)))
        .get();

    // 1) 把 transactions.categoryId 从 dupes 改写到 keeper
    await (db.update(db.transactions)
          ..where((t) => t.categoryId.isIn(dupeIds)))
        .write(TransactionsCompanion(categoryId: d.Value(keeper.id)));

    // 2) 同步把 budgets / recurring_transactions 上引用的 dupe 也搬到 keeper
    await (db.update(db.budgets)..where((b) => b.categoryId.isIn(dupeIds)))
        .write(BudgetsCompanion(categoryId: d.Value(keeper.id)));
    await (db.update(db.recurringTransactions)
          ..where((r) => r.categoryId.isIn(dupeIds)))
        .write(
            RecurringTransactionsCompanion(categoryId: d.Value(keeper.id)));

    // 3) 删 dupe categories
    await (db.delete(db.categories)..where((c) => c.id.isIn(dupeIds))).go();

    // ChangeTracker 记录:受影响 transactions 的 update + dupe categories 的 delete
    if (tracker != null) {
      for (final tx in affectedTxs) {
        if (tx.syncId == null) continue;
        await tracker.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'update',
        );
      }
      for (final dupe in dupes) {
        if (dupe.syncId == null) continue;
        await tracker.recordUserGlobalChange(
          entityType: 'category',
          entityId: dupe.id,
          entitySyncId: dupe.syncId!,
          action: 'delete',
        );
      }
    }

    return keeper;
  }

  // ============================================
  // AccountRepository 接口实现 - 委托给 LocalAccountRepository
  // ============================================

  @override
  Stream<List<Account>> watchAccountsForLedger(int ledgerId) =>
      _accountRepo.watchAccountsForLedger(ledgerId);

  @override
  Stream<List<Account>> watchAllAccounts() => _accountRepo.watchAllAccounts();

  @override
  Future<List<Account>> getAllAccounts() => _accountRepo.getAllAccounts();

  @override
  Future<Account?> getAccount(int accountId) =>
      _accountRepo.getAccount(accountId);

  @override
  Future<List<Account>> getAvailableAccountsForLedger(int ledgerId) =>
      _accountRepo.getAvailableAccountsForLedger(ledgerId);

  @override
  Future<List<Account>> getAccountsByCurrency(String currency) =>
      _accountRepo.getAccountsByCurrency(currency);

  @override
  Future<Map<String, List<Account>>> getAccountsGroupedByCurrency() =>
      _accountRepo.getAccountsGroupedByCurrency();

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
    return db.transaction(() async {
      final id = await _accountRepo.createAccount(
        ledgerId: ledgerId,
        name: name,
        type: type,
        currency: currency,
        initialBalance: initialBalance,
        creditLimit: creditLimit,
        billingDay: billingDay,
        paymentDueDay: paymentDueDay,
        bankName: bankName,
        cardLastFour: cardLastFour,
        note: note,
        syncId: syncId,
        excludeFromTotal: excludeFromTotal,
      );
      if (changeTracker != null) {
        final account = await _accountRepo.getAccount(id);
        if (account?.syncId != null) {
          await changeTracker!.recordUserGlobalChange(
            entityType: 'account',
            entityId: id,
            entitySyncId: account!.syncId!,
            action: 'create',
          );
        }
      }
      return id;
    });
  }

  /// 静默创建账户（供从云端水合 / 全量拉取导入时使用，不登记 local_changes，
  /// 同事务写入 hidden 与 excludeFromTotal）。
  Future<int> createAccountWithoutChangeTracking({
    required int ledgerId,
    required String name,
    String type = 'cash',
    String currency = 'CNY',
    double initialBalance = 0.0,
    bool hidden = false,
    bool excludeFromTotal = false,
  }) async {
    return db.transaction(() async {
      final id = await _accountRepo.createAccount(
        ledgerId: ledgerId,
        name: name,
        type: type,
        currency: currency,
        initialBalance: initialBalance,
        excludeFromTotal: excludeFromTotal,
      );
      if (hidden) {
        await _accountRepo.setAccountHidden(id, true);
      }
      return id;
    });
  }

  @override
  Future<int> upsertAccount({
    required String name,
    int ledgerId = 0,
    String type = 'cash',
    String currency = 'CNY',
    double initialBalance = 0.0,
  }) async {
    // 委托底层 upsert(同名复用)。新建分支会自动记 sync change(走 createAccount
    // 已有逻辑);复用分支已有 syncId、不需要再记 create。
    final existing = await _accountRepo.getAllAccounts();
    final hit = existing.where((a) => a.name == name).toList();
    if (hit.isNotEmpty) return hit.first.id;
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
    await db.transaction(() async {
      final account =
          changeTracker != null ? await _accountRepo.getAccount(id) : null;
      await _accountRepo.updateAccount(
        id,
        name: name,
        type: type,
        currency: currency,
        initialBalance: initialBalance,
        creditLimit: creditLimit,
        billingDay: billingDay,
        paymentDueDay: paymentDueDay,
        clearCreditCardFields: clearCreditCardFields,
        bankName: bankName,
        cardLastFour: cardLastFour,
        note: note,
        clearMetadataFields: clearMetadataFields,
        hidden: hidden,
        excludeFromTotal: excludeFromTotal,
      );
      if (changeTracker != null && account != null) {
        var syncId = account.syncId;
        if (syncId == null || syncId.isEmpty) {
          syncId = _uuid.v4();
          await (db.update(db.accounts)..where((row) => row.id.equals(id)))
              .write(AccountsCompanion(syncId: d.Value(syncId)));
        }
        await changeTracker!.recordUserGlobalChange(
          entityType: 'account',
          entityId: id,
          entitySyncId: syncId,
          action: 'update',
        );
      }
    });
  }

  String _formatAdjustmentAmount(double value) {
    final normalized = value.abs() < 0.005 ? 0.0 : value;
    return formatMoneyCompact(normalized, maxDecimals: 2);
  }

  @override
  Future<AccountBalanceUpdateResult> setAccountBalance({
    required int ledgerId,
    required int accountId,
    required double targetBalance,
    required bool createBalanceAdjustment,
    int? categoryId,
    bool excludeFromStats = false,
    bool excludeFromBudget = false,
    DateTime? happenedAt,
    String? note,
  }) async {
    // 纯本地原子事务：严禁在锁内发起任何网络/汇率 HTTP 请求。
    return db.transaction(() async {
      if (createBalanceAdjustment) {
        final ledger = await getLedgerById(ledgerId);
        if (ledger == null) {
          throw StateError(resolveAppLocalizations(null).ledgerMissing);
        }
        if (ledger.isShared && ledger.myRole != 'owner') {
          throw StateError(
              resolveAppLocalizations(null).sharedLedgerBalanceRestricted);
        }
      }

      final account = await getAccount(accountId);
      if (account == null) {
        throw StateError(resolveAppLocalizations(null).accountMissing);
      }
      final oldBalance = await getAccountBalance(accountId);
      final difference = targetBalance - oldBalance;
      if (difference.abs() < 0.0000001) {
        await _accountRepo.dismissLegacyValuationNotice(accountId);
        return AccountBalanceUpdateResult(
          oldBalance: oldBalance,
          newBalance: oldBalance,
          difference: 0,
        );
      }

      if (createBalanceAdjustment) {
        final transactionType = difference > 0 ? 'income' : 'expense';
        final resolvedCategoryId = categoryId ??
            await _ensureBalanceSettlementCategory(transactionType);
        final resolvedNote = note ??
            resolveAppLocalizations(null).accountBalanceAdjustmentNote(
              _formatAdjustmentAmount(oldBalance),
              _formatAdjustmentAmount(targetBalance),
            );
        final transactionId = await addTransaction(
          ledgerId: ledgerId,
          type: transactionType,
          accountId: accountId,
          amount: difference.abs(),
          categoryId: resolvedCategoryId,
          currencyCode: account.currency.toUpperCase(),
          excludeFromStats: excludeFromStats,
          excludeFromBudget: excludeFromBudget,
          happenedAt: happenedAt ?? DateTime.now(),
          note: resolvedNote,
        );
        await _accountRepo.dismissLegacyValuationNotice(accountId);
        return AccountBalanceUpdateResult(
          oldBalance: oldBalance,
          newBalance: targetBalance,
          difference: difference,
          transactionId: transactionId,
        );
      }

      // 余额由 initialBalance + 交易净变动计算。仅修改余额时调整基线，
      // 不产生任何交易，也不影响收入/支出统计。
      final newInitialBalance =
          targetBalance - (oldBalance - account.initialBalance);
      await updateAccount(accountId, initialBalance: newInitialBalance);
      await _accountRepo.dismissLegacyValuationNotice(accountId);
      return AccountBalanceUpdateResult(
        oldBalance: oldBalance,
        newBalance: targetBalance,
        difference: difference,
      );
    });
  }

  @override
  Future<int?> resolveDefaultReconcileLedgerId({
    required int accountId,
    required int preferredLedgerId,
  }) async {
    final ledgers = await getAllLedgers();
    if (ledgers.isEmpty) return null;

    bool isPersonalOwned(Ledger l) => !l.isShared && l.myRole == 'owner';
    bool isOwnedWritable(Ledger l) => !l.isShared || l.myRole == 'owner';

    // 1. 当前账本若是本人非共享个人账本，直接选用
    for (final l in ledgers) {
      if (l.id == preferredLedgerId && isPersonalOwned(l)) {
        return l.id;
      }
    }

    final personalLedgers = ledgers.where(isPersonalOwned).toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    if (personalLedgers.isNotEmpty) {
      // 2. 该账户最近产生过流水的本人个人账本
      final recentRow = await db.customSelect(
        '''
        SELECT t.ledger_id
        FROM transactions t
        INNER JOIN ledgers l ON l.id = t.ledger_id
        WHERE (t.account_id = ?1 OR t.to_account_id = ?1)
          AND l.is_shared = 0
          AND l.my_role = 'owner'
        ORDER BY t.happened_at DESC, t.id DESC
        LIMIT 1
        ''',
        variables: [d.Variable.withInt(accountId)],
        readsFrom: {db.transactions, db.ledgers},
      ).getSingleOrNull();
      if (recentRow != null) {
        return (recentRow.data['ledger_id'] as num).toInt();
      }
      // 3. 首个本人非共享个人账本（按 id ASC）
      return personalLedgers.first.id;
    }

    // 4. 兜底：若用户仅有自己创建的共享账本，返回首个可写账本；绝不返回他人共享账本
    final ownedWritable = ledgers.where(isOwnedWritable).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return ownedWritable.isEmpty ? null : ownedWritable.first.id;
  }

  Future<int> _ensureBalanceSettlementCategory(String kind) async {
    final existing = (await getAllCategories()).where(
      (category) =>
          category.name == _balanceSettlementCategoryName &&
          category.kind == kind,
    );
    final category = existing.isEmpty ? null : existing.first;
    if (category != null) return category.id;
    return createCategory(
      name: _balanceSettlementCategoryName,
      kind: kind,
      icon: 'balance',
    );
  }

  /// 隐藏 / 恢复账户(账户隐藏 #240)。**必须**走 [updateAccount](本类上面这个
  /// 已带 change 追踪的版本),不能直接委托 `_accountRepo.setAccountHidden` ——
  /// 后者(LocalAccountRepository 的裸实现)不知道 changeTracker,直接调用会
  /// 让隐藏状态不同步到云端(同 `updateAccountSortOrders` / `updateAccountValuation`
  /// 的教训)。
  @override
  Future<void> setAccountHidden(int id, bool hidden) =>
      updateAccount(id, hidden: hidden);

  @override
  Future<void> setAccountExcludeFromTotal(int id, bool excludeFromTotal) =>
      updateAccount(id, excludeFromTotal: excludeFromTotal);

  @override
  Future<List<Account>> getCreditCardAccounts() =>
      _accountRepo.getCreditCardAccounts();

  @override
  Future<double> getCreditCardUsedAmount(int accountId) =>
      _accountRepo.getCreditCardUsedAmount(accountId);

  @override
  Future<CreditCardStatement?> getCreditCardStatement(
    int accountId, {
    CreditBillingDayRule rule = CreditBillingDayRule.nextCycle,
    DateTime? now,
  }) =>
      _accountRepo.getCreditCardStatement(
        accountId,
        rule: rule,
        now: now,
      );

  @override
  Future<Map<int, CreditCardStatement>> getAllCreditCardStatements({
    Map<int, CreditBillingDayRule> rules = const {},
    DateTime? now,
  }) =>
      _accountRepo.getAllCreditCardStatements(
        rules: rules,
        now: now,
      );

  @override
  Future<void> deleteAccount(int id) async {
    await db.transaction(() async {
      if (changeTracker != null) {
        final account = await _accountRepo.getAccount(id);
        if (account?.syncId != null) {
          await changeTracker!.recordUserGlobalChange(
            entityType: 'account',
            entityId: id,
            entitySyncId: account!.syncId!,
            action: 'delete',
          );
        }
      }
      await _accountRepo.dismissLegacyValuationNotice(id);
      await _accountRepo.deleteAccount(id);
    });
  }

  @override
  Future<double> getAccountBalance(int accountId) =>
      _accountRepo.getAccountBalance(accountId);

  @override
  Future<double> getAccountGlobalBalance(int accountId) =>
      _accountRepo.getAccountGlobalBalance(accountId);

  @override
  Future<double> getAccountBalanceInLedger(int accountId, int ledgerId) =>
      _accountRepo.getAccountBalanceInLedger(accountId, ledgerId);

  @override
  Future<Map<int, double>> getAllAccountBalances(int ledgerId) =>
      _accountRepo.getAllAccountBalances(ledgerId);

  @override
  Future<Map<int, double>> getAccountBalancesBatch({
    Iterable<int>? accountIds,
  }) =>
      _accountRepo.getAccountBalancesBatch(accountIds: accountIds);

  @override
  Future<LegacyValuationNotice?> getLegacyValuationNotice(int accountId) =>
      _accountRepo.getLegacyValuationNotice(accountId);

  @override
  Future<void> dismissLegacyValuationNotice(int accountId) =>
      _accountRepo.dismissLegacyValuationNotice(accountId);

  @override
  Future<int> getTransactionCountByAccount(int accountId) =>
      _accountRepo.getTransactionCountByAccount(accountId);

  @override
  Future<double> getAccountExpense(int accountId) =>
      _accountRepo.getAccountExpense(accountId);

  @override
  Future<double> getAccountIncome(int accountId) =>
      _accountRepo.getAccountIncome(accountId);

  @override
  Future<({double balance, double expense, double income})> getAccountStats(
          int accountId) =>
      _accountRepo.getAccountStats(accountId);

  @override
  Future<Map<int, ({double balance, double expense, double income})>>
      getAllAccountStats() => _accountRepo.getAllAccountStats();

  @override
  Future<({double totalBalance, double totalExpense, double totalIncome})>
      getAllAccountsTotalStats() => _accountRepo.getAllAccountsTotalStats();

  @override
  Future<Map<int, int>> getAccountUsageInLedgers(int accountId) =>
      _accountRepo.getAccountUsageInLedgers(accountId);

  @override
  Future<int> migrateAccount(
      {required int fromAccountId, required int toAccountId}) async {
    if (changeTracker == null) {
      return _accountRepo.migrateAccount(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
      );
    }
    return db.transaction(() async {
      // 既要迁移作为主账户的交易,也要迁移作为转入账户的交易,两处都要预查。
      final affected = await (db.select(db.transactions)
            ..where((t) =>
                t.accountId.equals(fromAccountId) |
                t.toAccountId.equals(fromAccountId)))
          .get();
      final n = await _accountRepo.migrateAccount(
        fromAccountId: fromAccountId,
        toAccountId: toAccountId,
      );
      for (final tx in affected) {
        if (tx.syncId == null) continue;
        await changeTracker!.recordLedgerChange(
          entityType: 'transaction',
          entityId: tx.id,
          entitySyncId: tx.syncId!,
          ledgerId: tx.ledgerId,
          action: 'update',
        );
      }
      return n;
    });
  }

  @override
  Future<bool> hasTransactions(int accountId) =>
      _accountRepo.hasTransactions(accountId);

  @override
  Stream<Account?> watchAccount(int accountId) =>
      _accountRepo.watchAccount(accountId);

  @override
  Stream<List<Transaction>> watchAccountTransactions(int accountId) =>
      _accountRepo.watchAccountTransactions(accountId);

  @override
  Future<void> batchInsertAccounts(List<AccountsCompanion> accounts) async {
    if (changeTracker == null || accounts.isEmpty) {
      return _accountRepo.batchInsertAccounts(accounts);
    }
    final effective = accounts.map((a) {
      if (a.syncId == const d.Value.absent() || a.syncId.value == null) {
        return a.copyWith(syncId: d.Value(_uuid.v4()));
      }
      return a;
    }).toList();
    await db.transaction(() async {
      await _accountRepo.batchInsertAccounts(effective);
      final syncIds =
          effective.map((c) => c.syncId.value).whereType<String>().toList();
      if (syncIds.isEmpty) return;
      final inserted = await (db.select(db.accounts)
            ..where((a) => a.syncId.isIn(syncIds)))
          .get();
      for (final a in inserted) {
        if (a.syncId == null) continue;
        await changeTracker!.recordUserGlobalChange(
          entityType: 'account',
          entityId: a.id,
          entitySyncId: a.syncId!,
          action: 'create',
        );
      }
    });
  }

  @override
  Future<List<Account>> getAccountsByIds(List<int> accountIds) =>
      _accountRepo.getAccountsByIds(accountIds);

  @override
  Future<void> updateAccountSortOrders(
          List<({int id, int sortOrder})> updates) =>
      _accountRepo.updateAccountSortOrders(updates);

  @override
  Future<Set<String>> getUsedCurrencies() => _accountRepo.getUsedCurrencies();

  @override
  Future<List<Transaction>> getAccountTransactions(int accountId,
          {int limit = 50,
          int offset = 0,
          String? flow,
          DateTime? startDate,
          DateTime? endExclusive,
          String query = '',
          bool ascending = false,
          bool orderByAmount = false}) =>
      _accountRepo.getAccountTransactions(accountId,
          limit: limit,
          offset: offset,
          flow: flow,
          startDate: startDate,
          endExclusive: endExclusive,
          query: query,
          ascending: ascending,
          orderByAmount: orderByAmount);

  @override
  Future<({int count, double income, double expense, DateTime? firstDate})>
      getAccountPeriodTotals(int accountId,
              {DateTime? startDate, DateTime? endExclusive}) =>
          _accountRepo.getAccountPeriodTotals(accountId,
              startDate: startDate, endExclusive: endExclusive);

  @override
  Future<List<({DateTime date, double balance})>> getAccountDailyBalances(
          int accountId,
          {required DateTime startDate,
          required DateTime endDate}) =>
      _accountRepo.getAccountDailyBalances(accountId,
          startDate: startDate, endDate: endDate);

  @override
  Future<List<({int? id, String name, String? icon, double total})>>
      getAccountCategoryStats(int accountId,
              {required String type,
              DateTime? startDate,
              DateTime? endExclusive}) =>
          _accountRepo.getAccountCategoryStats(accountId,
              type: type, startDate: startDate, endExclusive: endExclusive);

  @override
  Future<({double totalAssets, double totalLiabilities, double netWorth})>
      getNetWorthBreakdown() => _accountRepo.getNetWorthBreakdown();

  @override
  Future<
          Map<String,
              ({double totalAssets, double totalLiabilities, double netWorth})>>
      getNetWorthBreakdownByCurrency() =>
          _accountRepo.getNetWorthBreakdownByCurrency();

  @override
  Future<List<({DateTime date, double balance})>> getNetWorthDailyBalances({
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      _accountRepo.getNetWorthDailyBalances(
          startDate: startDate, endDate: endDate);

  @override
  Future<List<({DateTime date, double assets, double liabilities, double net})>>
      getNetWorthTrendSeries({
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, double> ratesToBase,
  }) =>
          _accountRepo.getNetWorthTrendSeries(
              startDate: startDate, endDate: endDate, ratesToBase: ratesToBase);

  @override
  Future<List<({String type, double totalBalance})>>
      getAssetCompositionByType() => _accountRepo.getAssetCompositionByType();

  @override
  Future<List<({String type, String currency, double totalBalance})>>
      getAssetCompositionByTypeAndCurrency() =>
          _accountRepo.getAssetCompositionByTypeAndCurrency();

  @override
  Future<void> updateAccountValuation(int accountId, double newValue) =>
      updateAccount(accountId, initialBalance: newValue);

  @override
  Future<SharedLedgerAccount?> getSharedAccountBySyncId(String syncId) =>
      _accountRepo.getSharedAccountBySyncId(syncId);

  // ============================================
  // StatisticsRepository 接口实现 - 委托给 LocalStatisticsRepository
  // ============================================

  @override
  Future<List<({int? id, String name, String? icon, double total})>>
      totalsByCategory({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
          _statisticsRepo.totalsByCategory(
            ledgerId: ledgerId,
            type: type,
            start: start,
            end: end,
          );

  @override
  Future<
      List<
          ({
            int? id,
            String name,
            String? icon,
            int? parentId,
            int level,
            double total
          })>> totalsByCategoryWithHierarchy({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
      _statisticsRepo.totalsByCategoryWithHierarchy(
        ledgerId: ledgerId,
        type: type,
        start: start,
        end: end,
      );

  @override
  Future<List<({DateTime day, double total})>> totalsByDay({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
      _statisticsRepo.totalsByDay(
        ledgerId: ledgerId,
        type: type,
        start: start,
        end: end,
      );

  @override
  Future<List<({DateTime month, double total})>> totalsByMonth({
    required int ledgerId,
    required String type,
    required int year,
  }) =>
      _statisticsRepo.totalsByMonth(
        ledgerId: ledgerId,
        type: type,
        year: year,
      );

  @override
  Future<List<({int year, double total})>> totalsByYearSeries({
    required int ledgerId,
    required String type,
  }) =>
      _statisticsRepo.totalsByYearSeries(
        ledgerId: ledgerId,
        type: type,
      );

  @override
  Future<List<({DateTime month, double total})>> totalsByMonthInRange({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
      _statisticsRepo.totalsByMonthInRange(
        ledgerId: ledgerId,
        type: type,
        start: start,
        end: end,
      );

  @override
  Future<List<({int year, double total})>> totalsByYearInRange({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) =>
      _statisticsRepo.totalsByYearInRange(
        ledgerId: ledgerId,
        type: type,
        start: start,
        end: end,
      );

  @override
  Future<(double income, double expense)> totalsInRange({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
  }) =>
      _statisticsRepo.totalsInRange(
        ledgerId: ledgerId,
        start: start,
        end: end,
      );

  @override
  Future<(double income, double expense)> monthlyTotals({
    required int ledgerId,
    required DateTime month,
  }) =>
      _statisticsRepo.monthlyTotals(
        ledgerId: ledgerId,
        month: month,
      );

  @override
  Future<(double income, double expense)> yearlyTotals({
    required int ledgerId,
    required int year,
  }) =>
      _statisticsRepo.yearlyTotals(
        ledgerId: ledgerId,
        year: year,
      );

  @override
  Future<Map<int, Category>> getSharedSyntheticCategoriesForLedger(
          int ledgerId) =>
      _statisticsRepo.getSharedSyntheticCategoriesForLedger(ledgerId);

  // ============================================
  // RecurringTransactionRepository 接口实现 - 委托给 LocalRecurringTransactionRepository
  // ============================================

  @override
  Future<List<RecurringTransaction>> getAllRecurringTransactions() =>
      _recurringTransactionRepo.getAllRecurringTransactions();

  @override
  Future<List<RecurringTransaction>> getRecurringTransactionsByLedger(
          int ledgerId) =>
      _recurringTransactionRepo.getRecurringTransactionsByLedger(ledgerId);

  @override
  Future<List<RecurringTransaction>> getEnabledRecurringTransactions(
          int ledgerId) =>
      _recurringTransactionRepo.getEnabledRecurringTransactions(ledgerId);

  @override
  Future<int> addRecurringTransaction({
    required int ledgerId,
    required String type,
    required double amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    String? note,
    required String frequency,
    required int interval,
    int? dayOfMonth,
    int? dayOfWeek,
    int? monthOfYear,
    required DateTime startDate,
    DateTime? endDate,
    bool enabled = true,
    String? currencyCode,
    List<int>? tagIds,
  }) =>
      _recurringTransactionRepo.addRecurringTransaction(
        ledgerId: ledgerId,
        type: type,
        amount: amount,
        categoryId: categoryId,
        accountId: accountId,
        toAccountId: toAccountId,
        note: note,
        frequency: frequency,
        interval: interval,
        dayOfMonth: dayOfMonth,
        dayOfWeek: dayOfWeek,
        monthOfYear: monthOfYear,
        startDate: startDate,
        endDate: endDate,
        enabled: enabled,
        currencyCode: currencyCode,
        tagIds: tagIds,
      );

  @override
  Future<void> updateRecurringTransaction({
    required int id,
    required int ledgerId,
    required String type,
    required double amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    String? note,
    required String frequency,
    required int interval,
    int? dayOfMonth,
    int? dayOfWeek,
    int? monthOfYear,
    required DateTime startDate,
    DateTime? endDate,
    bool? enabled,
    DateTime? lastGeneratedDate,
    bool updateLastGeneratedDate = false,
    String? currencyCode,
    List<int>? tagIds,
  }) =>
      _recurringTransactionRepo.updateRecurringTransaction(
        id: id,
        ledgerId: ledgerId,
        type: type,
        amount: amount,
        categoryId: categoryId,
        accountId: accountId,
        toAccountId: toAccountId,
        note: note,
        frequency: frequency,
        interval: interval,
        dayOfMonth: dayOfMonth,
        dayOfWeek: dayOfWeek,
        monthOfYear: monthOfYear,
        startDate: startDate,
        endDate: endDate,
        enabled: enabled,
        lastGeneratedDate: lastGeneratedDate,
        updateLastGeneratedDate: updateLastGeneratedDate,
        currencyCode: currencyCode,
        tagIds: tagIds,
      );

  @override
  Future<Transaction?> generateRecurringOccurrence({
    required int recurringId,
    required DateTime scheduledDate,
  }) async {
    // Local-First: check Cloud ownership before acquiring the SQLite write
    // transaction lock so a network version probe never stalls DB writes.
    if (await cloudExecutesRecurring()) return null;
    final targetDay =
        DateTime(scheduledDate.year, scheduledDate.month, scheduledDate.day);
    return db.transaction(() async {
      final current = await (db.select(db.recurringTransactions)
            ..where((r) => r.id.equals(recurringId)))
          .getSingleOrNull();
      if (current == null ||
          !current.enabled ||
          current.cloudRuleId != null ||
          current.cloudHandoffKey != null) {
        return null;
      }
      // Recheck inside the same transaction as the posting and cursor advance
      // (using a local-only check by default so no network I/O happens under
      // the SQLite write lock) to prevent duplicate local postings if Cloud
      // took ownership while this call was queued.
      if (await _recheckCloudExecutesRecurring()) return null;

      if (current.lastGeneratedDate != null) {
        final lastDay = DateTime(
          current.lastGeneratedDate!.year,
          current.lastGeneratedDate!.month,
          current.lastGeneratedDate!.day,
        );
        if (!targetDay.isAfter(lastDay)) return null;
      }

      final ledger = await getLedgerById(current.ledgerId);
      if (ledger == null) return null;

      final fromAccount = current.accountId != null
          ? await getAccount(current.accountId!)
          : null;
      final toAccount = current.toAccountId != null
          ? await getAccount(current.toAccountId!)
          : null;
      if ((fromAccount?.hidden ?? false) || (toAccount?.hidden ?? false)) {
        return null;
      }
      if ((current.accountId != null && fromAccount == null) ||
          (current.toAccountId != null && toAccount == null)) {
        return null;
      }

      final txCurrency =
          current.accountId != null ? null : current.currencyCode;
      final tags = await db.resolveTagsBySyncIds(ledger, current.tagSyncIds);
      final txId = await addTransaction(
        ledgerId: current.ledgerId,
        type: current.type,
        amount: current.amount,
        categoryId: current.categoryId,
        accountId: current.accountId,
        toAccountId: current.toAccountId,
        happenedAt: targetDay,
        note: current.note,
        recurringId: current.id,
        currencyCode: txCurrency,
        tagIds: tags.map((tag) => tag.id).toList(),
      );
      await updateLastGeneratedDate(current.id, targetDay);
      return await _transactionRepo.getTransactionById(txId);
    });
  }

  @override
  Future<void> deleteRecurringTransaction(int id) =>
      _recurringTransactionRepo.deleteRecurringTransaction(id);

  @override
  Future<void> toggleRecurringTransaction(int id, bool enabled) =>
      _recurringTransactionRepo.toggleRecurringTransaction(id, enabled);

  @override
  Future<void> updateLastGeneratedDate(int id, DateTime date) =>
      _recurringTransactionRepo.updateLastGeneratedDate(id, date);

  @override
  Future<int> getActiveRecurringCountByAccount(int accountId) =>
      _recurringTransactionRepo.getActiveRecurringCountByAccount(accountId);

  @override
  Stream<List<RecurringTransaction>> watchAllRecurringTransactions() =>
      _recurringTransactionRepo.watchAllRecurringTransactions();

  @override
  Stream<List<RecurringTransaction>> watchRecurringTransactionsByLedger(
          int ledgerId) =>
      _recurringTransactionRepo.watchRecurringTransactionsByLedger(ledgerId);

  @override
  Future<void> batchInsertRecurringTransactions(
          List<RecurringTransactionsCompanion> items) =>
      _recurringTransactionRepo.batchInsertRecurringTransactions(items);

  // ============================================
  // AIRepository 接口实现 - 委托给 LocalAIRepository
  // ============================================

  @override
  Future<Conversation?> getActiveConversation() =>
      _aiRepo.getActiveConversation();

  @override
  Future<Conversation?> getConversationById(int id) =>
      _aiRepo.getConversationById(id);

  @override
  Future<int> createConversation(ConversationsCompanion conversation) =>
      _aiRepo.createConversation(conversation);

  @override
  Future<void> updateConversation(Conversation conversation) =>
      _aiRepo.updateConversation(conversation);

  @override
  Future<void> deleteConversation(int id) => _aiRepo.deleteConversation(id);

  @override
  Stream<List<Message>> watchMessages(int conversationId) =>
      _aiRepo.watchMessages(conversationId);

  @override
  Future<Message?> getMessageById(int id) => _aiRepo.getMessageById(id);

  @override
  Future<int> createMessage(MessagesCompanion message) =>
      _aiRepo.createMessage(message);

  @override
  Future<void> updateMessage(Message message) => _aiRepo.updateMessage(message);

  @override
  Future<void> deleteMessagesByConversation(int conversationId) =>
      _aiRepo.deleteMessagesByConversation(conversationId);

  @override
  Future<void> deleteMessage(int id) => _aiRepo.deleteMessage(id);

  @override
  Future<Message?> getMessageByTransactionId(int transactionId) =>
      _aiRepo.getMessageByTransactionId(transactionId);

  // ============================================
  // TagRepository 接口实现 - 委托给 LocalTagRepository
  // ============================================

  @override
  Future<int> createTag({
    required String name,
    String? color,
    int sortOrder = 0,
    String? syncId,
  }) =>
      db.transaction(() async {
        final id = await _tagRepo.createTag(
            name: name, color: color, sortOrder: sortOrder, syncId: syncId);
        if (changeTracker != null) {
          final tag = await _tagRepo.getTagById(id);
          if (tag?.syncId != null) {
            await changeTracker!.recordUserGlobalChange(
              entityType: 'tag',
              entityId: id,
              entitySyncId: tag!.syncId!,
              action: 'create',
            );
          }
        }
        return id;
      });

  @override
  Future<int> upsertTag({
    required String name,
    String? color,
  }) async {
    // 委托底层 upsert;新建分支走 createTag 自动记 sync change。
    final existing = await _tagRepo.getTagByName(name);
    if (existing != null) return existing.id;
    return createTag(name: name, color: color);
  }

  @override
  Future<void> updateTag(
    int id, {
    String? name,
    String? color,
    int? sortOrder,
  }) =>
      db.transaction(() async {
        final tag =
            changeTracker != null ? await _tagRepo.getTagById(id) : null;
        await _tagRepo.updateTag(id,
            name: name, color: color, sortOrder: sortOrder);
        if (tag?.syncId != null) {
          await changeTracker!.recordUserGlobalChange(
            entityType: 'tag',
            entityId: id,
            entitySyncId: tag!.syncId!,
            action: 'update',
          );
        }
      });

  @override
  Future<void> deleteTag(int id) => db.transaction(() async {
        var recorded = false;
        if (changeTracker != null) {
          final tag = await _tagRepo.getTagById(id);
          if (tag?.syncId != null) {
            await changeTracker!.recordUserGlobalChange(
              entityType: 'tag',
              entityId: id,
              entitySyncId: tag!.syncId!,
              action: 'delete',
            );
            recorded = true;
          } else if (tag != null) {
            logger.info('LocalRepository',
                'deleteTag($id) tag.syncId=null,跳过 change 登记(本地未同步过的种子标签)');
          }
        }
        await _tagRepo.deleteTag(id);
        if (changeTracker != null && !recorded) {
          logger.debug('LocalRepository',
              'deleteTag($id): changeTracker 在但没登记 change(syncId 缺失)');
        }
      });

  @override
  Future<Tag?> getTagById(int id) => _tagRepo.getTagById(id);

  @override
  Future<Tag?> getTagByName(String name) => _tagRepo.getTagByName(name);

  @override
  Future<List<Tag>> getAllTags() => _tagRepo.getAllTags();

  @override
  Future<void> batchInsertTags(List<TagsCompanion> tags) async {
    if (tags.isEmpty) {
      return;
    }
    final effective = tags.map((t) {
      if (t.syncId == const d.Value.absent() || t.syncId.value == null) {
        return t.copyWith(syncId: d.Value(_uuid.v4()));
      }
      return t;
    }).toList();
    await db.transaction(() async {
      await _tagRepo.batchInsertTags(effective);
      if (changeTracker == null) return;
      final syncIds =
          effective.map((c) => c.syncId.value).whereType<String>().toList();
      if (syncIds.isEmpty) return;
      final inserted = await (db.select(db.tags)
            ..where((t) => t.syncId.isIn(syncIds)))
          .get();
      for (final t in inserted) {
        if (t.syncId == null) continue;
        await changeTracker!.recordUserGlobalChange(
          entityType: 'tag',
          entityId: t.id,
          entitySyncId: t.syncId!,
          action: 'create',
        );
      }
    });
  }

  /// Persist only the tag relationship. A later edit to an unrelated field on
  /// another device must survive an offline tag change.
  Future<void> _editTransactionTags(int transactionId,
      Future<void> Function(Transaction tx, String? ledgerSyncId) edit,
      {String? operation}) {
    return db.transaction(() async {
      var tx = await _transactionRepo.getTransactionById(transactionId);
      if (tx == null) return;
      final ledgerSyncId = (await getLedgerById(tx.ledgerId))?.syncId;
      final tracker = changeTracker;
      if (tracker == null) return edit(tx, ledgerSyncId);
      if ((tx.syncId ?? '').isEmpty) {
        final id = _uuid.v4();
        await (db.update(db.transactions)
              ..where((row) => row.id.equals(transactionId)))
            .write(TransactionsCompanion(syncId: d.Value(id)));
        tx = tx.copyWith(syncId: d.Value(id));
      }
      final before = await readTransactionSyncTags(db, tx, ledgerSyncId);
      await edit(tx, ledgerSyncId);
      final after = await readTransactionSyncTags(db, tx, ledgerSyncId);
      if (listEquals(before.names, after.names) &&
          listEquals(before.ids, after.ids)) return;
      await tracker.recordLedgerChange(
        entityType: 'transaction',
        entityId: tx.id,
        entitySyncId: tx.syncId!,
        ledgerId: tx.ledgerId,
        action: 'update',
        payloadJson: jsonEncode({
          'tags': after.names.join(','),
          'tagIds': after.ids,
          'tagEdit': {
            'base': before.ids,
            'op': operation ??
                (after.ids.toSet().containsAll(before.ids)
                    ? 'append'
                    : before.ids.toSet().containsAll(after.ids)
                        ? 'remove'
                        : 'replace')
          }
        }),
      );
    });
  }

  @override
  Future<void> addTagToTransaction(
          {required int transactionId, required int tagId}) =>
      addTagsToTransaction(transactionId: transactionId, tagIds: [tagId]);

  @override
  Future<void> addTagsToTransaction(
          {required int transactionId, required List<int> tagIds}) =>
      _editTransactionTags(transactionId, (tx, ledger) async {
        final current = await getTagsForTransaction(tx.id);
        await _replaceTransactionTags(
            tx, ledger, {...current.map((t) => t.id), ...tagIds}.toList());
      }, operation: 'append');

  @override
  Future<void> removeTagFromTransaction(
          {required int transactionId, required int tagId}) =>
      _editTransactionTags(transactionId, (tx, ledger) async {
        final current = await getTagsForTransaction(tx.id);
        await _replaceTransactionTags(tx, ledger,
            current.where((t) => t.id != tagId).map((t) => t.id).toList());
      }, operation: 'remove');

  @override
  Future<void> removeAllTagsFromTransaction(int transactionId) =>
      applyTagEdit(
          transactionId: transactionId, tagIds: const [], operation: 'clear');

  @override
  Future<void> updateTransactionTags(
          {required int transactionId, required List<int> tagIds}) =>
      applyTagEdit(transactionId: transactionId, tagIds: tagIds);

  Future<void> applyTagEdit(
          {required int transactionId,
          required List<int> tagIds,
          String? operation}) =>
      _editTransactionTags(
          transactionId,
          (tx, ledgerSyncId) =>
              _replaceTransactionTags(tx, ledgerSyncId, tagIds),
          operation: operation);

  Future<void> _replaceTransactionTags(
      Transaction tx, String? ledgerSyncId, List<int> tagIds) async {
    final scope = await db.loadLedgerPickerContext(tx.ledgerId);
    if (scope == null ||
        (scope.isEditorInShared && scope.myRole != 'editor') ||
        tagIds.any((id) => (id < 0) != scope.isEditorInShared)) {
      throw StateError('Invalid ledger or tag permission');
    }
    if (!scope.isEditorInShared && tagIds.isNotEmpty) {
      final found =
          await (db.select(db.tags)..where((t) => t.id.isIn(tagIds))).get();
      if (found.length != tagIds.toSet().length)
        throw StateError('Tag no longer available');
    }
    if (await db.customSelect(
            'SELECT 1 FROM pending_tag_links WHERE transaction_id=? LIMIT 1',
            variables: [d.Variable.withInt(tx.id)]).getSingleOrNull() !=
        null) {
      throw StateError('Unresolved tag references');
    }
    await _tagRepo.updateTransactionTags(
        transactionId: tx.id, tagIds: tagIds.where((id) => id >= 0).toList());
    final requested = tagIds.where((id) => id < 0).toSet();
    if (tx.syncId == null) {
      if (requested.isNotEmpty) {
        throw StateError(
            'Shared tags require a synchronized transaction identity');
      }
      return;
    }
    await (db.delete(db.transactionTagOverrides)
          ..where((row) => row.transactionSyncId.equals(tx.syncId!)))
        .go();
    if (requested.isEmpty) return;
    final shared = await (db.select(db.sharedLedgerTags)
          ..where((row) => row.ledgerSyncId.equals(ledgerSyncId ?? '')))
        .get();
    final selected = shared
        .where((tag) => requested.contains(syntheticIdForSyncId(tag.syncId)))
        .toList();
    if (selected.length != requested.length) {
      throw StateError('The selected shared tag is no longer available');
    }
    final now = DateTime.now().toUtc();
    await db.batch((batch) => batch.insertAll(db.transactionTagOverrides, [
          for (final tag in selected)
            TransactionTagOverridesCompanion.insert(
                transactionSyncId: tx.syncId!,
                tagSyncId: tag.syncId,
                createdAt: now),
        ]));
  }

  @override
  Future<List<Tag>> getTagsForTransaction(int transactionId) =>
      _tagRepo.getTagsForTransaction(transactionId);

  @override
  Future<Map<int, List<Tag>>> getTagsForTransactions(
          List<int> transactionIds) =>
      _tagRepo.getTagsForTransactions(transactionIds);

  @override
  Future<List<int>> getTransactionIdsByTag(int tagId) =>
      _tagRepo.getTransactionIdsByTag(tagId);

  @override
  Future<int> getTransactionCountByTag(int tagId) =>
      _tagRepo.getTransactionCountByTag(tagId);

  @override
  Future<Map<int, int>> getAllTagTransactionCounts() =>
      _tagRepo.getAllTagTransactionCounts();

  @override
  Future<({int count, double expense, double income})> getTagStats(int tagId,
          {int? ledgerId, DateTime? start, DateTime? end}) =>
      _tagRepo.getTagStats(tagId, ledgerId: ledgerId, start: start, end: end);

  @override
  Future<List<Transaction>> getTransactionsByTag(int tagId) =>
      _tagRepo.getTransactionsByTag(tagId);

  @override
  Future<List<Transaction>> getTransactionsByTagInRange({
    required int tagId,
    required DateTime start,
    required DateTime end,
  }) =>
      _tagRepo.getTransactionsByTagInRange(
          tagId: tagId, start: start, end: end);

  @override
  Stream<List<Tag>> watchAllTags() => _tagRepo.watchAllTags();

  @override
  Stream<List<({Tag tag, int transactionCount})>> watchTagsWithStats() =>
      _tagRepo.watchTagsWithStats();

  @override
  Stream<Tag?> watchTag(int tagId) => _tagRepo.watchTag(tagId);

  @override
  Stream<List<Tag>> watchTagsForTransaction(int transactionId) =>
      _tagRepo.watchTagsForTransaction(transactionId);

  @override
  Stream<List<Transaction>> watchTransactionsByTag(int tagId,
          {int? ledgerId, DateTime? start, DateTime? end}) =>
      _tagRepo.watchTransactionsByTag(tagId,
          ledgerId: ledgerId, start: start, end: end);

  @override
  Future<bool> isTagNameDuplicate({required String name, int? excludeId}) =>
      _tagRepo.isTagNameDuplicate(name: name, excludeId: excludeId);

  @override
  Future<void> updateTagSortOrders(List<({int id, int sortOrder})> updates) =>
      db.transaction(() async {
        await _tagRepo.updateTagSortOrders(updates);
        if (changeTracker == null) return;
        final rows = await (db.select(db.tags)
              ..where((t) => t.id.isIn(updates.map((u) => u.id))))
            .get();
        for (final tag in rows) {
          if (tag.syncId == null) continue;
          await changeTracker!.recordUserGlobalChange(
              entityType: 'tag',
              entityId: tag.id,
              entitySyncId: tag.syncId!,
              action: 'update',
              payloadJson: jsonEncode({'sortOrder': tag.sortOrder}));
        }
      });

  @override
  Future<List<Tag>> getRecentlyUsedTags({int limit = 10}) =>
      _tagRepo.getRecentlyUsedTags(limit: limit);

  // ============================================
  // BudgetRepository 接口实现 - 委托给 LocalBudgetRepository
  // ============================================

  @override
  Future<int> createBudget({
    required int ledgerId,
    required String type,
    int? categoryId,
    required double amount,
    String period = 'monthly',
    int startDay = 1,
  }) =>
      trackedWrite(db, () => changeTracker, (tracker) async {
        final result = await _budgetRepo.createOrRestoreBudget(
          ledgerId: ledgerId,
          type: type,
          categoryId: categoryId,
          amount: amount,
          period: period,
          startDay: startDay,
        );
        await _recordBudgetChange(
            tracker, result.id, result.restored ? 'update' : 'create');
        return result.id;
      });

  @override
  Future<void> updateBudget(
    int id, {
    double? amount,
    int? startDay,
    bool? enabled,
  }) =>
      trackedWrite(db, () => changeTracker, (tracker) async {
        await _budgetRepo.updateBudget(
          id,
          amount: amount,
          startDay: startDay,
          enabled: enabled,
        );
        await _recordBudgetChange(tracker, id, 'update');
      });

  Future<void> _recordBudgetChange(
      ChangeTracker? tracker, int id, String action) async {
    if (tracker == null) return;
    final row = await (db.select(db.budgets)..where((b) => b.id.equals(id)))
        .getSingleOrNull();
    if (row == null || row.syncId == null) return;
    await tracker.recordLedgerChange(
      entityType: 'budget',
      entityId: id,
      entitySyncId: row.syncId!,
      ledgerId: row.ledgerId,
      action: action,
    );
  }

  @override
  Future<void> deleteBudget(int id) =>
      trackedWrite(
          db, () => changeTracker, (tracker) => _deleteBudget(id, tracker));

  Future<void> _deleteBudget(int id, ChangeTracker? tracker) async {
    // 先拿到要删的行(syncId / ledgerId),再走仓库的级联删除。删总预算会连同
    // 带所有分类预算一起清;这里需要为每条挂掉的 budget 登记一条 delete change,
    // 否则对端的总预算删不掉。
    final target = await (db.select(db.budgets)..where((b) => b.id.equals(id)))
        .getSingleOrNull();
    if (target == null) return;

    if (target.type == 'category' &&
        target.categoryId != null &&
        await _budgetRepo.hasHiddenCategoryBudgets(target)) {
      // 同步停用当前项，既不批量删除历史记录，也不让旧金额重新生效。
      await updateBudget(id, enabled: false);
      return;
    }

    List<Budget> toRecord = [target];
    if (target.type == 'total') {
      // 总预算的删除会级联清同 ledger 下所有 budget。
      toRecord = await (db.select(db.budgets)
            ..where((b) => b.ledgerId.equals(target.ledgerId)))
          .get();
    }

    await _budgetRepo.deleteBudget(id);

    if (tracker != null) {
      for (final b in toRecord) {
        if (b.syncId == null) continue;
        await tracker.recordLedgerChange(
          entityType: 'budget',
          entityId: b.id,
          entitySyncId: b.syncId!,
          ledgerId: b.ledgerId,
          action: 'delete',
        );
      }
    }
  }

  @override
  Future<Budget?> getTotalBudget(int ledgerId) =>
      _budgetRepo.getTotalBudget(ledgerId);

  @override
  Future<List<Budget>> getCategoryBudgets(int ledgerId) =>
      _budgetRepo.getCategoryBudgets(ledgerId);

  @override
  Future<Budget?> getBudgetByCategory(int ledgerId, int categoryId) =>
      _budgetRepo.getBudgetByCategory(ledgerId, categoryId);

  @override
  Future<List<Budget>> getAllBudgets(int ledgerId) =>
      _budgetRepo.getAllBudgets(ledgerId);

  @override
  Future<List<Budget>> getAllBudgetsForExport() =>
      _budgetRepo.getAllBudgetsForExport();

  @override
  Future<BudgetUsage> getBudgetUsage(int budgetId, DateTime month) =>
      _budgetRepo.getBudgetUsage(budgetId, month);

  @override
  Future<BudgetOverview> getBudgetOverview(int ledgerId, DateTime month) =>
      _budgetRepo.getBudgetOverview(ledgerId, month);

  @override
  Future<List<CategoryBudgetUsage>> getCategoryBudgetUsages(
          int ledgerId, DateTime month) =>
      _budgetRepo.getCategoryBudgetUsages(ledgerId, month);

  @override
  Stream<List<Budget>> watchBudgets(int ledgerId) =>
      _budgetRepo.watchBudgets(ledgerId);

  // ============================================
  // AttachmentRepository 接口实现 - 委托给 LocalAttachmentRepository
  // ============================================

  @override
  Future<int> createAttachment({
    required int transactionId,
    required String fileName,
    String? originalName,
    int? fileSize,
    int? width,
    int? height,
    int sortOrder = 0,
    String? cloudFileId,
    String? cloudSha256,
  }) async {
    return db.transaction(() async {
      final id = await _attachmentRepo.createAttachment(
        transactionId: transactionId,
        fileName: fileName,
        originalName: originalName,
        fileSize: fileSize,
        width: width,
        height: height,
        sortOrder: sortOrder,
        cloudFileId: cloudFileId,
        cloudSha256: cloudSha256,
      );
      await changeTracker?.recordTransactionAttachments(transactionId);
      return id;
    });
  }

  @override
  Future<TransactionAttachment?> getAttachmentById(int id) =>
      _attachmentRepo.getAttachmentById(id);

  @override
  Future<List<TransactionAttachment>> getAttachmentsByTransaction(
          int transactionId) =>
      _attachmentRepo.getAttachmentsByTransaction(transactionId);

  Future<void> _changeAttachments(
      d.Expression<bool> affected, Future<void> Function() mutate) async {
    final tracker = changeTracker;
    if (tracker == null) return mutate();
    final table = db.transactionAttachments;
    await db.transaction(() async {
      final parents = await (db.selectOnly(table, distinct: true)
            ..addColumns([table.transactionId])
            ..where(affected)).get();
      await mutate();
      for (final parent in parents) {
        await tracker.recordTransactionAttachments(parent.read(table.transactionId)!);
      }
    });
  }

  @override
  Future<void> deleteAttachment(int id) => _changeAttachments(
      db.transactionAttachments.id.equals(id), () => _attachmentRepo.deleteAttachment(id));

  @override
  Future<void> deleteAttachmentsByTransaction(int transactionId) => _changeAttachments(
      db.transactionAttachments.transactionId.equals(transactionId),
      () => _attachmentRepo.deleteAttachmentsByTransaction(transactionId));

  @override
  Future<void> updateAttachmentSortOrder(int id, int sortOrder) =>
      updateAttachmentSortOrders([(id: id, sortOrder: sortOrder)]);

  @override
  Future<void> updateAttachmentSortOrders(List<({int id, int sortOrder})> updates) =>
      _changeAttachments(db.transactionAttachments.id.isIn(updates.map((row) => row.id)),
          () => _attachmentRepo.updateAttachmentSortOrders(updates));

  @override
  Future<void> updateAttachmentCloudRef(int id,
          {String? cloudFileId, String? cloudSha256}) =>
      _changeAttachments(db.transactionAttachments.id.equals(id),
          () => _attachmentRepo.updateAttachmentCloudRef(id,
              cloudFileId: cloudFileId, cloudSha256: cloudSha256));

  @override
  Future<bool> attachmentExistsByFileName(String fileName) =>
      _attachmentRepo.attachmentExistsByFileName(fileName);

  @override
  Future<int> countAttachmentsByFileName(String fileName) =>
      _attachmentRepo.countAttachmentsByFileName(fileName);

  @override
  Future<List<String>> getAttachmentFileNamesByLedger(int ledgerId) =>
      _attachmentRepo.getAttachmentFileNamesByLedger(ledgerId);

  @override
  Future<int> getAttachmentCountByTransaction(int transactionId) =>
      _attachmentRepo.getAttachmentCountByTransaction(transactionId);

  @override
  Future<Map<int, int>> getAttachmentCountsForTransactions(
          List<int> transactionIds) =>
      _attachmentRepo.getAttachmentCountsForTransactions(transactionIds);

  @override
  Future<Map<int, List<TransactionAttachment>>> getAttachmentsForTransactions(
          List<int> transactionIds) =>
      _attachmentRepo.getAttachmentsForTransactions(transactionIds);

  @override
  Future<List<int>> getTransactionIdsWithAttachments() =>
      _attachmentRepo.getTransactionIdsWithAttachments();

  @override
  Future<List<TransactionAttachment>> getAllAttachments() =>
      _attachmentRepo.getAllAttachments();

  @override
  Future<void> deleteAttachmentByFileName(String fileName) => _changeAttachments(
      db.transactionAttachments.fileName.equals(fileName),
      () => _attachmentRepo.deleteAttachmentByFileName(fileName));

  @override
  Stream<List<TransactionAttachment>> watchAttachmentsByTransaction(
          int transactionId) =>
      _attachmentRepo.watchAttachmentsByTransaction(transactionId);

  @override
  Stream<int> watchAttachmentCountByTransaction(int transactionId) =>
      _attachmentRepo.watchAttachmentCountByTransaction(transactionId);

  // ============================================
  // ExchangeRateRepository 接口实现 - 委托给 LocalExchangeRateRepository
  // ============================================

  @override
  Future<void> upsertAutoRates({
    required String base,
    required String rateDate,
    required Map<String, String> rates,
    required String source,
    required DateTime fetchedAt,
  }) =>
      _exchangeRateRepo.upsertAutoRates(
        base: base,
        rateDate: rateDate,
        rates: rates,
        source: source,
        fetchedAt: fetchedAt,
      );

  @override
  Future<List<ExchangeRate>> getLatestAutoRates(String base) =>
      _exchangeRateRepo.getLatestAutoRates(base);

  @override
  Future<DateTime?> getLastFetchedAt(String base) =>
      _exchangeRateRepo.getLastFetchedAt(base);

  @override
  Future<List<ExchangeRateOverride>> getOverrides(String base) =>
      _exchangeRateRepo.getOverrides(base);

  @override
  Stream<List<ExchangeRateOverride>> watchOverrides(String base) =>
      _exchangeRateRepo.watchOverrides(base);

  @override
  Future<void> setOverride({
    required String base,
    required String quote,
    required String rate,
  }) =>
      _exchangeRateRepo.setOverride(base: base, quote: quote, rate: rate);

  @override
  Future<void> removeOverride({required String base, required String quote}) =>
      _exchangeRateRepo.removeOverride(base: base, quote: quote);
}
