import '../db.dart';
import '../../utils/credit_card_statement.dart';

/// 账户余额修改后的落库结果。
class AccountBalanceUpdateResult {
  final double oldBalance;
  final double newBalance;
  final double difference;
  final int? transactionId;

  const AccountBalanceUpdateResult({
    required this.oldBalance,
    required this.newBalance,
    required this.difference,
    this.transactionId,
  });
}

/// 账户Repository接口
/// 定义账户相关的所有数据操作
abstract class AccountRepository {
  /// 获取指定账本下的所有账户（Stream版本）
  Stream<List<Account>> watchAccountsForLedger(int ledgerId);

  /// 获取所有账户（不限账本，Stream版本）
  Stream<List<Account>> watchAllAccounts();

  /// 获取所有账户（不限账本，Future版本）
  Future<List<Account>> getAllAccounts();

  /// 获取单个账户信息
  Future<Account?> getAccount(int accountId);

  /// 获取账本可用的账户（通过币种过滤）
  Future<List<Account>> getAvailableAccountsForLedger(int ledgerId);

  /// 获取某币种的所有账户
  Future<List<Account>> getAccountsByCurrency(String currency);

  /// 按币种分组获取账户统计
  Future<Map<String, List<Account>>> getAccountsGroupedByCurrency();

  /// 创建账户。撞同名抛 [DuplicateNameException](name 全局唯一)。
  /// 静默路径(import / app-link 等)请用 [upsertAccount](get-or-create 语义)。
  /// [syncId] 可选:seed 类路径显式塞确定性 id,UI 不传走 auto v4。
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
  });

  /// 按 name 取账户(name 全局唯一,账户跨账本可用);不存在则建一条。
  /// 给 import / app-link 等 get-or-create 语义的静默路径用 —— 不会抛
  /// [DuplicateNameException]。
  ///
  /// [ledgerId] 是 legacy 字段(早期 schema 残留),账户实际跨账本可用,默认 0。
  Future<int> upsertAccount({
    required String name,
    int ledgerId = 0,
    String type = 'cash',
    String currency = 'CNY',
    double initialBalance = 0.0,
  });

  /// 更新账户
  ///
  /// [hidden] 为 null 表示不改动(见 [setAccountHidden] 便捷法)。true/false
  /// 显式传入才会写库,配合同步 apply 的「缺键保留」语义(账户隐藏 #240)。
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
  });

  /// 隐藏 / 恢复账户(账户隐藏 #240)。内部走 [updateAccount] → 记
  /// user-global 'update' change → 同步。**不要**绕过它直接改列,否则隐藏
  /// 状态不会 push 到云端(同 `updateAccountSortOrders` / `updateAccountValuation`
  /// 的教训)。
  Future<void> setAccountHidden(int id, bool hidden);

  /// 切换账户是否不计入总资产(#651)。内部走 [updateAccount] 同步。
  Future<void> setAccountExcludeFromTotal(int id, bool excludeFromTotal);

  /// 获取所有信用卡账户
  Future<List<Account>> getCreditCardAccounts();

  /// 获取信用卡已用额度（负余额 = 欠款额度）
  Future<double> getCreditCardUsedAmount(int accountId);

  /// 获取单张信用卡的本期账单摘要（未设账单日或无历史流水返回 null）
  Future<CreditCardStatement?> getCreditCardStatement(
    int accountId, {
    CreditBillingDayRule rule = CreditBillingDayRule.nextCycle,
    DateTime? now,
  });

  /// 批量获取所有已设账单日信用卡的本期账单摘要（单次查询，无 N+1）
  Future<Map<int, CreditCardStatement>> getAllCreditCardStatements({
    Map<int, CreditBillingDayRule> rules = const {},
    DateTime? now,
  });

  /// 删除账户
  Future<void> deleteAccount(int id);

  /// 获取账户余额（收入 - 支出 + 转入 - 转出）
  Future<double> getAccountBalance(int accountId);

  /// 获取账户全局余额（跨所有账本）
  Future<double> getAccountGlobalBalance(int accountId);

  /// 获取账户在某账本的余额
  Future<double> getAccountBalanceInLedger(int accountId, int ledgerId);

  /// 批量获取所有账户余额
  Future<Map<int, double>> getAllAccountBalances(int ledgerId);

  /// 单次 SQL GROUP BY 批量计算账户实时余额（零 N+1，排除他人共享账本流水）。
  /// [accountIds] 为 null 时计算全部本地账户。
  Future<Map<int, double>> getAccountBalancesBatch({Iterable<int>? accountIds});

  /// 读取某旧估值账户在 v40 云同步升级时的待确认历史流水提示（纯本地，无则返回 null）。
  Future<LegacyValuationNotice?> getLegacyValuationNotice(int accountId);

  /// 消除某账户的 v40 旧估值历史流水一次性核对提示。
  Future<void> dismissLegacyValuationNotice(int accountId);

  /// 获取账户的交易数量
  Future<int> getTransactionCountByAccount(int accountId);

  /// 获取单个账户的消费金额
  Future<double> getAccountExpense(int accountId);

  /// 获取单个账户的收入金额
  Future<double> getAccountIncome(int accountId);

  /// 获取单个账户的统计信息（余额、消费金额、收入金额）
  Future<({double balance, double expense, double income})> getAccountStats(
      int accountId);

  /// 批量获取所有账户的统计信息
  Future<Map<int, ({double balance, double expense, double income})>>
      getAllAccountStats();

  /// 获取所有账户的汇总统计（总余额、总支出、总收入）
  Future<({double totalBalance, double totalExpense, double totalIncome})>
      getAllAccountsTotalStats();

  /// 获取账户在多个账本中的使用情况
  Future<Map<int, int>> getAccountUsageInLedgers(int accountId);

  /// 账户迁移（将fromAccountId的所有交易迁移到toAccountId）
  Future<int> migrateAccount({
    required int fromAccountId,
    required int toAccountId,
  });

  /// 检查账户是否有交易记录
  Future<bool> hasTransactions(int accountId);

  /// 响应式监听账户信息变化
  Stream<Account?> watchAccount(int accountId);

  /// 响应式监听账户相关的所有交易
  Stream<List<Transaction>> watchAccountTransactions(int accountId);

  /// 批量插入账户
  Future<void> batchInsertAccounts(List<AccountsCompanion> accounts);

  /// 批量获取账户信息（通过ID列表）
  Future<List<Account>> getAccountsByIds(List<int> accountIds);

  /// 批量更新账户排序顺序
  Future<void> updateAccountSortOrders(List<({int id, int sortOrder})> updates);

  /// 分页获取账户交易
  ///
  /// [flow] 按资金流向过滤:
  /// - 'expense':支出 + 转出(资金流出该账户)
  /// - 'income':收入 + 转入(资金流入该账户)
  /// - null:全部交易
  Future<List<Transaction>> getAccountTransactions(int accountId,
      {int limit = 50,
      int offset = 0,
      String? flow,
      DateTime? startDate,
      DateTime? endExclusive,
      String query = '',
      bool ascending = false,
      bool orderByAmount = false});

  /// 指定期间的账户收支和流水概况。转账计入流水笔数及首笔日期。
  /// 收支按交易类型汇总，并遵循不计入收支标记。排除加入的他人共享账本。
  Future<({int count, double income, double expense, DateTime? firstDate})>
      getAccountPeriodTotals(int accountId,
          {DateTime? startDate, DateTime? endExclusive});

  /// 获取账户每日余额快照（用于余额趋势图）
  Future<List<({DateTime date, double balance})>> getAccountDailyBalances(
      int accountId,
      {required DateTime startDate,
      required DateTime endDate});

  /// 获取账户级分类统计（用于分类饼图）
  Future<List<({int? id, String name, String? icon, double total})>>
      getAccountCategoryStats(int accountId,
          {required String type, DateTime? startDate, DateTime? endExclusive});

  /// 获取净资产分解（总资产、总负债、净资产）
  Future<({double totalAssets, double totalLiabilities, double netWorth})>
      getNetWorthBreakdown();

  /// 按币种分组的净资产分解
  Future<
          Map<String,
              ({double totalAssets, double totalLiabilities, double netWorth})>>
      getNetWorthBreakdownByCurrency();

  /// 获取净资产每日余额快照（用于净资产趋势图）
  Future<List<({DateTime date, double balance})>> getNetWorthDailyBalances({
    required DateTime startDate,
    required DateTime endDate,
  });

  /// 净值趋势序列:每日 (资产合计, 负债合计, 净资产),已折算到主币种。
  /// [ratesToBase]:各币种 → 主币种汇率(主币种自身 1.0);缺汇率的币种整条剔除
  /// (与净资产卡 convertedNetWorth 同口径)。负债类(credit_card/loan)计入 liabilities。
  Future<List<({DateTime date, double assets, double liabilities, double net})>>
      getNetWorthTrendSeries({
    required DateTime startDate,
    required DateTime endDate,
    required Map<String, double> ratesToBase,
  });

  /// 获取资产构成（按账户类型分组的余额汇总）
  Future<List<({String type, double totalBalance})>>
      getAssetCompositionByType();

  /// 按 (账户类型, 币种) 聚合的资产构成(多币种折算用)。currency 已大写归一。
  Future<List<({String type, String currency, double totalBalance})>>
      getAssetCompositionByTypeAndCurrency();

  /// 更新估值账户的当前估值
  Future<void> updateAccountValuation(int accountId, double newValue);

  // ============================================
  // 共享账本(§7 / v25)— 跨设备共享的 SharedLedgerAccounts 表
  // ============================================

  /// 按 syncId 查 SharedLedgerAccounts 行;Editor 视角下 tx 的
  /// accountSyncIdOverride 走这条反查 → 上层再映射成 synthetic Account。
  Future<SharedLedgerAccount?> getSharedAccountBySyncId(String syncId);

  /// 账户使用中的币种集合(去重、大写)。多币种态判定与汇率页列表用。
  Future<Set<String>> getUsedCurrencies();
}
