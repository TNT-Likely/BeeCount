import 'ledger_repository.dart';
import 'transaction_repository.dart';
import '../db.dart' show Transaction;
import 'category_repository.dart';
import 'account_repository.dart'
    show AccountBalanceUpdateResult, AccountRepository;
import 'statistics_repository.dart';
import 'recurring_transaction_repository.dart';
import 'ai_repository.dart';
import 'tag_repository.dart';
import 'budget_repository.dart';
import 'attachment_repository.dart';
import 'exchange_rate_repository.dart';
import '../../models/home_transaction_preview.dart';

/// 基础 Repository 抽象类
/// 组合所有 Repository 接口，用于类型约束
/// LocalRepository、CloudRepository、ApiRepository 等都应该实现这个抽象类
///
/// 设计原则：
/// - 不包含任何具体实现细节（如数据库访问）
/// - 仅定义数据访问的抽象接口
/// - 支持无缝切换不同的数据源实现
abstract class BaseRepository
    implements
        LedgerRepository,
        TransactionRepository,
        CategoryRepository,
        AccountRepository,
        StatisticsRepository,
        RecurringTransactionRepository,
        AIRepository,
        TagRepository,
        BudgetRepository,
        AttachmentRepository,
        ExchangeRateRepository {
  /// Read a small, complete first screen and its full-day totals in one snapshot.
  /// The ordering must be the exact prefix of watchTransactionsWithCategoryAll.
  Future<HomeTransactionPreview> getHomeTransactionPreview({
    required int ledgerId,
    int limit = 20,
  });

  /// 将账户当前余额校准到目标值。该操作需要同时更新账户基线、交易和同步
  /// 变更，属于聚合 Repository 的用例，不由账户子 Repository 单独实现。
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
  });

  /// 为「更新市值 / 校准余额」选择安全的默认记账账本：
  /// 优先当前账本（仅限本人非共享个人账本）→ 该账户最近使用过的个人账本 → 首个个人账本。
  /// 若用户仅有自己创建的共享账本，则兜底返回首个可写账本；绝不返回他人共享账本（Editor）。
  Future<int?> resolveDefaultReconcileLedgerId({
    required int accountId,
    required int preferredLedgerId,
  });

  // -------------------------------------------------------------------
  // v30 交易级多币种(.docs/multi-currency-ledger):重算 / 检测。
  // 声明在聚合层而非 TransactionRepository:这些方法要同时访问交易表与
  // 有效汇率(ExchangeRateRepository),交易子仓拿不到汇率。
  // -------------------------------------------------------------------

  /// 本位币变更后全量重算该账本交易的 nativeAmount(用当前有效汇率,历史
  /// 汇率不可得)。逐笔记 change(L13:不记则云端投影永远旧值、full_pull 会
  /// 把重算成果冲回)。返回实际改动条数。
  Future<int> recalcNativeAmountsForLedger(int ledgerId, String newBase);

  /// 保存用户确认的本位币及按该币种重算的交易，一起提交同步队列。
  Future<int> updateLedgerAndRecalculateAmounts({
    required int id,
    required String currency,
    String? name,
    int? monthStartDay,
  });

  /// 存量补折算(L11):只重算「currencyCode≠本位币 且 nativeAmount==amount」
  /// 的外币交易(迁移回填后从没折算过的)。缺汇率的跳过留待用户。逐笔记 change。
  /// 返回实际改动条数。
  Future<int> recomputeForeignTxForLedger(int ledgerId);

  /// 检测:该账本「未折算外币交易」条数(currencyCode≠本位币 且
  /// nativeAmount==amount;currency_code IS NULL 的行 join 账户币种兜底判定)。
  /// 统计页横幅按 >0 显示。
  Future<int> countUnconvertedForeignTx(int ledgerId);

  /// 该账本外币交易条数(currencyCode≠本位币,含已折算)。统计页折算脚注
  /// 按 >0 显示(01 §五:「含外币,已按各笔记账时汇率折算为 {本位币}」)。
  Future<int> countForeignCurrencyTx(int ledgerId);

  /// 该账本交易涉及的全部外币币种集合(重算前并入汇率拉取 extraQuotes)。
  Future<Set<String>> getLedgerForeignCurrencies(int ledgerId);

  /// 按 picker 账户 id 解析币种:正数=主表账户;负数=共享账本 synthetic id。
  Future<String?> getAccountCurrencyByAnyId(int accountId);

  /// 原子生成单期周期账单：在同一数据库事务中重读规则校验未过期消费、
  /// 创建携带 `recurringId` 的交易（并登记 ChangeTracker 变更）以及更新
  /// `lastGeneratedDate`。若规则已禁用、已推进、关联账户隐藏或缺失则返回 null。
  Future<Transaction?> generateRecurringOccurrence({
    required int recurringId,
    required DateTime scheduledDate,
  });
}
