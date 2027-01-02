import 'package:shared_preferences/shared_preferences.dart';
import 'package:collection/collection.dart';

import '../../ai/core/bill_info.dart';
import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../data/category_node.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/account_type_utils.dart';
import '../../utils/shared_ledger_picker_filter.dart';
import '../data/tag_seed_service.dart';
import '../system/logger_service.dart';
import 'category_matcher.dart';

/// 账单交易创建服务。
///
/// 把 [BillInfo](AI 提取 + sanitize 后的统一表达)落库成 `transactions` 表
/// 记录,同时挂上分类/账户/标签。被以下渠道复用:
/// - [AiBookkeeper] 的 5 条路径(对话/图片/语音/自动截图/自动文本)
/// - 后续可能接入的手动录入(目前手动走 `repository.addTransaction` 直接落库)
/// 确保某币种 → 账本本位币的汇率在本地可用;返回是否可用。
///
/// 由 provider 层注入(见 `aiBookkeeperProvider` 装配),这样 service 层不必
/// 依赖 Riverpod,后台自动记账也能复用同一条汇率预拉路径(A6)。
typedef EnsureRate = Future<bool> Function(String currencyCode);

/// 供任务中心待确认区使用的预匹配草稿结果（不写入 transactions 表，纯本地只读解析）。
class ResolvedBillDraft {
  const ResolvedBillDraft({
    required this.bill,
    required this.type,
    required this.amount,
    required this.currencyCode,
    required this.happenedAt,
    required this.note,
    required this.ledgerId,
    this.categoryId,
    this.categoryName,
    this.accountId,
    this.accountName,
    this.toAccountId,
    this.toAccountName,
    this.warnings = const [],
  });

  final BillInfo bill;
  final String type;
  final double amount;
  final String currencyCode;
  final DateTime happenedAt;
  final String? note;
  final int ledgerId;
  final int? categoryId;
  final String? categoryName;
  final int? accountId;
  final String? accountName;
  final int? toAccountId;
  final String? toAccountName;
  final List<String> warnings;
}
class BillCreationService {
  static const _tag = 'BillCreation';

  final BaseRepository repo;

  /// 见 [EnsureRate]。未注入(单测 / 老调用方)时跳过预拉,行为与改动前一致。
  final EnsureRate? ensureRate;

  BillCreationService(this.repo, {this.ensureRate});

  /// 从 [BillInfo] 创建账单交易。入参的 [bill] 经过 sanitize,
  /// **保证 amount 非空且 abs > 0、time 非空**,内部无需再做兜底。
  ///
  /// 返回创建的交易 ID,失败(数据库异常)返回 null。
  /// [sourceText] 可补充当前这一笔的子分类线索。
  Future<int?> createFromBill({
    required BillInfo bill,
    required int ledgerId,
    String? sourceText,
    List<String>? billingTypes,
    List<String>? customTagNames,
    AppLocalizations? l10n,
    bool autoAddTags = true,
    Future<int> Function(Future<int> Function() insert)? commitTransaction,
  }) async {
    final amount = bill.amount;
    if (amount == null || amount.abs() <= 0) {
      logger.warning(_tag, '[校验] amount 无效,跳过: ${bill.toJson()}');
      return null;
    }

    // 1. 确定交易类型
    final transactionType = _resolveType(bill);
    logger.debug(_tag,
        '[类型判断] type=${bill.type?.name} amount=$amount → $transactionType');

    // 2. 查询对应类型的所有可用分类
    final ledger = await repo.getLedgerById(ledgerId);
    final categories = (await CategoryHierarchy.forLedger(repo, ledger))
        .where((category) => category.kind == transactionType)
        .toList();

    // 3. 匹配分类(AI 名称 → 完全匹配 → 模糊匹配 → 规则匹配 → 兜底"其他")
    final categoryId = _matchCategory(bill.category, bill.note ?? '', categories,
            sourceText: sourceText) ??
        _fallbackCategoryId(categories);
    final category = categories.firstWhereOrNull((c) => c.id == categoryId);
    final sharedCategory = category != null && category.id < 0;

    // 3.5 账本本位币 + AI 给的币种(.docs/multi-currency-ai A1/A2)
    final ledgerCurrency = ledger?.currency;
    final ledgerBase = ledgerCurrency == null || ledgerCurrency.isEmpty
        ? 'CNY'
        : ledgerCurrency.toUpperCase();
    final requestedCurrency = bill.currency?.trim().toUpperCase();

    // 4. 匹配账户。先按当前账本上下文过滤候选池（加入的共享账本仅使用 Owner
    //    共享镜像账户，绝不泄漏或写入 Editor 个人账户），再按这笔的币种筛(A3,
    //    与手动记账 AccountSelector.filterCurrency 同构):AI 给了币种就只在该币种
    //    的账户里找;没给币种则全币种可选,由命中的账户反过来决定币种(L7)。
    final candidateAccounts = await _loadCandidateAccounts(ledger);
    Account? matchedAccount;
    Account? matchedToAccount;
    if (transactionType == 'transfer') {
      final source = bill.fromAccount ?? bill.account;
      if (source != null && source.trim().isNotEmpty) {
        matchedAccount = _matchAccountByName(
          source,
          requestedCurrency,
          candidateAccounts,
        );
      }
      if (bill.toAccount != null && bill.toAccount!.trim().isNotEmpty) {
        // **跨币种转账守卫**(.docs/multi-currency-ledger 01 §4.4):转入账户必须
        // 与这笔转账的币种一致。手动路径(transfer_form)会 toast 报错并重置转入
        // 账户;AI 是无人值守,所以退化成「匹配不到转入账户」—— 这与 AI 本来
        // 就没说转入账户时的落库形态一致,不会造出一笔币种错乱的转账。
        //
        // 这里**必须兜到 ledgerBase**,不能留 null:留 null 池就全币种开放,
        // 于是「转出账户没匹配上 + AI 没给币种」时,转入账户可能是 USD 账户而
        // 这笔按 CNY 落库(下面 4.5 算出的 txCurrency=ledgerBase)—— 账户余额读
        // 的是原币 amount,800 会当成 800 美元加到 USD 账户上,余额直接错。
        final fromCurrency = (matchedAccount?.currency.isNotEmpty ?? false)
            ? matchedAccount!.currency.toUpperCase()
            : null;
        final transferCurrency =
            fromCurrency ?? requestedCurrency ?? ledgerBase;
        matchedToAccount = _matchAccountByName(
          bill.toAccount!,
          transferCurrency,
          candidateAccounts,
        );
      }
      if (matchedAccount != null &&
          matchedToAccount != null &&
          matchedAccount.id == matchedToAccount.id) {
        matchedToAccount = null;
      }
    } else {
      matchedAccount = await _matchAccount(
        bill.account,
        ledger,
        candidateAccounts: candidateAccounts,
        transactionType: transactionType,
        requestedCurrency: requestedCurrency,
        ledgerBase: ledgerBase,
      );
    }

    // 4.5 定交易币种:命中账户 → 随账户(账户内不混币,L7/L12 的不变量);
    //     否则用 AI 给的;都没有 → 账本本位币。
    final sharedAccount = matchedAccount != null && matchedAccount.id < 0;
    final sharedToAccount =
        matchedToAccount != null && matchedToAccount.id < 0;
    final accountCurrency = (matchedAccount?.currency.isNotEmpty ?? false)
        ? matchedAccount!.currency.toUpperCase()
        : null;
    final txCurrency = accountCurrency ?? requestedCurrency ?? ledgerBase;
    if (requestedCurrency != null &&
        accountCurrency != null &&
        requestedCurrency != accountCurrency) {
      // 池已按币种筛过,正常走不到这里;留日志防未来改动引入静默错币种
      logger.warning(_tag,
          '[币种] AI 给 $requestedCurrency 但命中账户是 $accountCurrency,以账户为准');
    }
    // 外币且**本地还没有**有效汇率时才拉(A6)。本地已有就直接用 —— 否则
    // 多笔外币账单(一张图 10 笔)会各打一次 force 网络请求,后台自动记账
    // 同样受害;先查本地也让同一批里的后续账单命中第一笔刚落库的汇率。
    if (txCurrency != ledgerBase &&
        !await _hasLocalRate(ledgerBase, txCurrency)) {
      await _ensureRateAvailable(txCurrency);
    }

    // 5. 落库。nativeAmount 不传 —— 交给 LocalRepository._resolveTxCurrency
    //    按有效汇率折算;缺汇率时它会退化成 =amount 并被 L11 检测捞回。
    final happenedAt = bill.time ?? DateTime.now();
    // 仅包裹本地写入，汇率预取不进入草稿确认事务。
    Future<int> insert() => repo.addTransaction(
          ledgerId: ledgerId,
          type: transactionType,
          amount: amount.abs(),
          categoryId: sharedCategory ? null : categoryId,
          categorySyncIdOverride: sharedCategory ? category.syncId : null,
          accountId: sharedAccount ? null : matchedAccount?.id,
          accountSyncIdOverride: sharedAccount ? matchedAccount?.syncId : null,
          toAccountId: sharedToAccount ? null : matchedToAccount?.id,
          toAccountSyncIdOverride:
              sharedToAccount ? matchedToAccount?.syncId : null,
          happenedAt: happenedAt,
          note: bill.note,
          currencyCode: txCurrency,
        );

    final transactionId = await (commitTransaction == null
        ? insert()
        : commitTransaction(insert));

    // 6. 调用方可禁用全部标签，用户偏好只控制记账方式标签。
    final addedTags = autoAddTags
        ? await _addTags(
            transactionId,
            billingTypes: billingTypes,
            customTagNames: customTagNames ?? bill.tags,
            l10n: l10n,
          )
        : const <String>{};

    // 7. 汇总日志
    final categoryName = category?.name;
    final accountName = matchedAccount?.name;
    final typeStr = transactionType == 'income'
        ? '收入'
        : (transactionType == 'transfer' ? '转账' : '支出');
    logger.info(
      _tag,
      '[自动记账] 成功 | ID:$transactionId | ${amount.abs()}元 | $typeStr | '
      '分类:${categoryName ?? '未设置'} | 账户:${accountName ?? '未设置'} | '
      '时间:${_formatDateTime(happenedAt)} | 备注:${bill.note ?? '无'} | '
      '标签:${addedTags.isNotEmpty ? addedTags.join(',') : '无'}',
    );

    return transactionId;
  }

  /// 仅按与 [createFromBill] 相同的匹配规则解析草稿字段并计算预警标签，不写入交易、不发起网络请求。
  Future<ResolvedBillDraft?> resolveDraftForReview({
    required BillInfo bill,
    required int ledgerId,
    String? sourceText,
  }) async {
    final amount = bill.amount;
    if (amount == null || amount.abs() <= 0) return null;

    final transactionType = _resolveType(bill);
    final ledger = await repo.getLedgerById(ledgerId);
    final categories = (await CategoryHierarchy.forLedger(repo, ledger))
        .where((category) => category.kind == transactionType)
        .toList();
    final warnings = <String>[];

    var categoryId = _matchCategory(
      bill.category,
      bill.note ?? '',
      categories,
      sourceText: sourceText,
    );
    var usedFallbackCategory = false;
    if (categoryId == null && categories.isNotEmpty) {
      categoryId = _fallbackCategoryId(categories);
      usedFallbackCategory = true;
    }
    final categoryName = categoryId == null
        ? null
        : categories.firstWhereOrNull((c) => c.id == categoryId)?.name;
    if (usedFallbackCategory) {
      warnings.add('fallback_category');
    }

    final ledgerCurrency = ledger?.currency;
    final ledgerBase = ledgerCurrency == null || ledgerCurrency.isEmpty
        ? 'CNY'
        : ledgerCurrency.toUpperCase();
    final requestedCurrency = bill.currency?.trim().toUpperCase();

    final candidateAccounts = await _loadCandidateAccounts(ledger);
    Account? matchedAccount;
    Account? matchedToAccount;
    if (transactionType == 'transfer') {
      final source = bill.fromAccount ?? bill.account;
      if (source != null && source.trim().isNotEmpty) {
        matchedAccount = _matchAccountByName(
          source,
          requestedCurrency,
          candidateAccounts,
        );
      }
      if (bill.toAccount != null && bill.toAccount!.trim().isNotEmpty) {
        final fromCurrency = (matchedAccount?.currency.isNotEmpty ?? false)
            ? matchedAccount!.currency.toUpperCase()
            : null;
        final transferCurrency =
            fromCurrency ?? requestedCurrency ?? ledgerBase;
        matchedToAccount = _matchAccountByName(
          bill.toAccount!,
          transferCurrency,
          candidateAccounts,
        );
      }
      if (matchedAccount != null &&
          matchedToAccount != null &&
          matchedAccount.id == matchedToAccount.id) {
        matchedToAccount = null;
      }
    } else {
      matchedAccount = await _matchAccount(
        bill.account,
        ledger,
        candidateAccounts: candidateAccounts,
        transactionType: transactionType,
        requestedCurrency: requestedCurrency,
        ledgerBase: ledgerBase,
      );
    }

    final accountId = matchedAccount?.id;
    final toAccountId = matchedToAccount?.id;
    final accountCurrency = (matchedAccount?.currency.isNotEmpty ?? false)
        ? matchedAccount!.currency.toUpperCase()
        : null;
    final txCurrency = accountCurrency ?? requestedCurrency ?? ledgerBase;

    final prefs = await SharedPreferences.getInstance();
    final accountEnabled = prefs.getBool('account_feature_enabled') ?? true;
    if (accountEnabled && accountId == null) {
      warnings.add('missing_account');
    }
    if (txCurrency != ledgerBase &&
        !await _hasLocalRate(ledgerBase, txCurrency)) {
      warnings.add('missing_rate');
    }

    final happenedAt = bill.time ?? DateTime.now();
    return ResolvedBillDraft(
      bill: bill.copyWith(ledgerId: ledgerId),
      type: transactionType,
      amount: amount.abs(),
      currencyCode: txCurrency,
      happenedAt: happenedAt,
      note: bill.note,
      ledgerId: ledgerId,
      categoryId: categoryId,
      categoryName: categoryName,
      accountId: accountId,
      accountName: matchedAccount?.name,
      toAccountId: toAccountId,
      toAccountName: matchedToAccount?.name,
      warnings: warnings,
    );
  }
  // ============================================================
  // 内部实现
  // ============================================================

  /// 决定 transaction.type:
  /// 1. BillInfo.type 显式 → 直接用
  /// 2. category 是「转账」字样 → transfer
  /// 3. 默认 expense(AI 模式下 amount 负值代表支出,prompt 已要求 AI 自行标
  ///    type;若 type 漏了我们保守按 expense 处理,避免误记成收入)
  String _resolveType(BillInfo bill) {
    if (bill.type == BillType.transfer) return 'transfer';
    if (bill.type == BillType.expense) return 'expense';
    if (bill.type == BillType.income) return 'income';
    final cat = bill.category?.trim();
    if (cat == '转账' || cat == '轉帳' || cat?.toLowerCase() == 'transfer') {
      return 'transfer';
    }
    return 'expense';
  }

  /// 按 AI 给的 category 名称匹配本地分类。完全匹配 → 模糊匹配 → 规则匹配。
  int? _matchCategory(
    String? aiCategoryName,
    String note,
    List<Category> categories, {
    String? sourceText,
  }) {
    if (categories.isEmpty) return null;

    final name = aiCategoryName?.trim().toLowerCase();
    if (name != null && name.isNotEmpty) {
      // 完全匹配
      final exact =
          categories.firstWhereOrNull((c) => c.name.trim().toLowerCase() == name);
      if (exact != null) {
        logger.debug(_tag,
            '[分类匹配-完全] AI 分类"$aiCategoryName" → ${exact.name}(ID:${exact.id})');
        if (exact.level != 1) return exact.id;
        final children = CategoryHierarchy.getSubCategoriesOf(categories, exact.id);
        final child = CategoryMatcher.matchChild(
            parent: exact.name,
            children: children,
            note: note,
            sourceText: sourceText);
        return child?.id ?? exact.id;
      }

      // 模糊匹配:分类名包含 AI 名,或 AI 名包含分类名(取匹配长度最长的)
      Category? best;
      var bestScore = 0;
      for (final c in categories) {
        final candidate = c.name.trim().toLowerCase();
        if (candidate.isEmpty) continue;
        var score = 0;
        if (candidate.contains(name)) {
          score = name.length;
        } else if (name.contains(candidate)) {
          score = candidate.length;
        }
        if (score > bestScore) {
          bestScore = score;
          best = c;
        }
      }
      if (best != null) {
        logger.debug(_tag,
            '[分类匹配-模糊] AI 分类"$aiCategoryName" → ${best.name}(ID:${best.id})');
        return best.id;
      }
      logger.debug(_tag, '[分类匹配] AI 分类"$aiCategoryName" 未匹配,降级规则匹配');
    }

    return CategoryMatcher.smartMatch(
      merchant: note,
      fullText: sourceText ?? note,
      categories: categories,
    );
  }

  /// 获取兜底分类("其他"系列或最后一个)
  int? _fallbackCategoryId(List<Category> categories) {
    if (categories.isEmpty) return null;
    const keywords = ['其他', 'other', '其它', '杂项', 'misc'];
    for (final k in keywords) {
      final hit = categories.firstWhereOrNull(
        (c) => c.name.toLowerCase().contains(k.toLowerCase()),
      );
      if (hit != null) {
        logger.debug(_tag, '[分类兜底] 使用"${hit.name}"(ID:${hit.id})');
        return hit.id;
      }
    }
    final last = categories.last;
    logger.debug(_tag, '[分类兜底] 使用"${last.name}"(ID:${last.id})');
    return last.id;
  }

  /// 按当前账本上下文加载候选账户池：
  /// - 个人账本 / Owner 视角：返回主表非隐藏账户；
  /// - 加入的共享账本（Editor 视角）：仅返回 Owner 公开且未隐藏的共享镜像账户
  ///   （synthetic id < 0），绝不返回 Editor 的个人账户。
  Future<List<Account>> _loadCandidateAccounts(Ledger? ledger) async {
    final isEditorInShared =
        ledger != null && ledger.isShared && ledger.myRole != 'owner';
    if (repo case final LocalRepository localRepo) {
      final ctx = ledger == null
          ? null
          : LedgerPickerContext(
              ledgerSyncId: ledger.syncId,
              isShared: ledger.isShared,
              myRole: ledger.myRole,
            );
      if (ctx != null &&
          ctx.isEditorInShared &&
          (ctx.ledgerSyncId == null || ctx.ledgerSyncId!.isEmpty)) {
        return const [];
      }
      final allAccounts = await repo.getAllAccounts();
      return localRepo.db.filterAccountsForLedger(allAccounts, ctx);
    }
    if (isEditorInShared) {
      return const [];
    }
    final allAccounts = await repo.getAllAccounts();
    return allAccounts.where((a) => !a.hidden).toList();
  }

  /// 收入/支出场景的账户匹配。
  Future<Account?> _matchAccount(
    String? aiAccountName,
    Ledger? ledger, {
    required List<Account> candidateAccounts,
    required String transactionType,
    required String? requestedCurrency,
    required String ledgerBase,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('account_feature_enabled') ?? true;
    if (!enabled) {
      logger.debug(_tag, '[账户匹配] 账户功能未启用,跳过');
      return null;
    }

    if (aiAccountName == null || aiAccountName.isEmpty) {
      logger.debug(_tag, '[账户匹配] AI 未识别账户,使用默认账户');
      return _getDefaultAccount(
        transactionType,
        prefs,
        requestedCurrency ?? ledgerBase,
        ledger,
        candidateAccounts,
      );
    }

    final matched = _matchAccountByName(
      aiAccountName,
      requestedCurrency,
      candidateAccounts,
      preferPrimaryTypes: true,
    );
    if (matched != null) return matched;

    logger.debug(_tag, '[账户匹配] "$aiAccountName" 未匹配,尝试默认账户');
    return _getDefaultAccount(
      transactionType,
      prefs,
      requestedCurrency ?? ledgerBase,
      ledger,
      candidateAccounts,
    );
  }

  /// 模糊匹配与类型映射的账户分层优先级（仅在日常收支模式下启用）：
  /// 0 = 日常资金 & 信用卡；1 = 投资与储蓄；2 = 固定与应收 & 贷款。
  static int _accountFuzzyPriority(String type) {
    if (isPrimaryRecordingType(type)) return 0;
    if (investmentAccountTypes.contains(type)) return 1;
    return 2;
  }

  /// 按名称匹配账户。完全 → 模糊 → 类型映射。
  ///
  /// [currency] 非空时只在该币种的账户里找(AI 明确说了外币,就不该匹配到本位
  /// 币账户 —— 45 美元记成 45 元是比「没匹配到账户」严重得多的错);为空则全
  /// 币种可选,命中的账户反过来决定这笔的币种(L7)。
  ///
  /// [preferPrimaryTypes] 为 true（收入/支出场景）时，完全匹配仍优先全账户，
  /// 进入子串模糊匹配与类型映射时按「日常资金 & 信用卡 > 投资与储蓄 >
  /// 固定与应收 & 贷款」排序，防止刷“招行”消费误配到“招行房贷/招行定期”。
  /// 转账场景传 false，全账户等权匹配。
  Account? _matchAccountByName(
    String accountName,
    String? currency,
    List<Account> candidateAccounts, {
    bool preferPrimaryTypes = false,
  }) {
    // 候选池已按当前账本上下文过滤（个人账本排 hidden，共享账本仅 Owner 公开镜像）
    final wanted = currency?.toUpperCase();
    final pool = candidateAccounts
        .where((a) =>
            !a.hidden &&
            (wanted == null || a.currency.toUpperCase() == wanted))
        .toList();
    final target = accountName.toLowerCase().trim();

    // 完全匹配（全账户池最高优）
    for (final a in pool) {
      if (a.name.toLowerCase().trim() == target) {
        logger.debug(_tag,
            '[账户匹配-完全] "$accountName" → ${a.name}(ID:${a.id})');
        return a;
      }
    }

    // 分层候选池（保留各层内原始顺序）
    final fuzzyPool = preferPrimaryTypes
        ? [
            ...pool.where((a) => _accountFuzzyPriority(a.type) == 0),
            ...pool.where((a) => _accountFuzzyPriority(a.type) == 1),
            ...pool.where((a) => _accountFuzzyPriority(a.type) == 2),
          ]
        : pool;

    // 模糊匹配
    for (final a in fuzzyPool) {
      final n = a.name.toLowerCase().trim();
      if (n.contains(target) || target.contains(n)) {
        logger.debug(_tag,
            '[账户匹配-模糊] "$accountName" → ${a.name}(ID:${a.id})');
        return a;
      }
    }
    // 类型映射(余额宝 → 支付宝, 定期/公积金/房贷/车贷 等)
    const typeMap = {
      '余额宝': ['支付宝', 'alipay'],
      '花呗': ['支付宝', 'alipay'],
      '微信支付': ['微信', 'wechat'],
      '微信钱包': ['微信', 'wechat'],
      '零钱': ['微信', 'wechat'],
      '零钱通': ['微信', 'wechat'],
      '定期': ['定期', '存单', 'deposit'],
      '公积金': ['公积金', '社保', 'social_fund'],
      '房贷': ['房贷', '贷款', 'loan'],
      '车贷': ['车贷', '贷款', 'loan'],
    };
    final related = typeMap[target] ?? const [];
    for (final a in fuzzyPool) {
      final n = a.name.toLowerCase().trim();
      final t = a.type.toLowerCase();
      for (final r in related) {
        final lower = r.toLowerCase();
        if (n.contains(lower) || t == lower) {
          logger.debug(_tag,
              '[账户匹配-类型] "$accountName" → ${a.name}(ID:${a.id})');
          return a;
        }
      }
    }
    return null;
  }

  /// 默认账户。[txCurrency] 是这笔的币种(AI 给的,没给就是账本本位币)——
  /// 记外币时本位币的默认账户**不适用**,返回 null 让这笔不挂账户(Q3),
  /// 而不是硬塞一个币种不符的账户进去。
  /// 加入他人共享账本时绝不回退到 Editor 个人默认账户。
  Account? _getDefaultAccount(
    String transactionType,
    SharedPreferences prefs,
    String txCurrency,
    Ledger? ledger,
    List<Account> candidateAccounts,
  ) {
    if (transactionType == 'transfer') return null;
    if (ledger != null && ledger.isShared && ledger.myRole != 'owner') {
      return null;
    }
    final key = transactionType == 'income'
        ? 'default_income_account_id'
        : 'default_expense_account_id';
    final defaultId = prefs.getInt(key);
    if (defaultId == null) return null;

    final account =
        candidateAccounts.firstWhereOrNull((a) => a.id == defaultId);
    if (account == null) return null;
    if (account.currency.toUpperCase() != txCurrency.toUpperCase()) {
      logger.debug(_tag,
          '[默认账户] 币种不匹配: ${account.currency} vs $txCurrency');
      return null;
    }
    logger.debug(_tag, '[默认账户] → ${account.name}(ID:${account.id})');
    return account;
  }

  /// 本地是否已有 [quote] → [base] 的有效汇率(手动 override 或最新自动源)。
  /// 判定口径与 `mergeEffectiveRates` 一致:rate 能解析成正数才算有效。
  Future<bool> _hasLocalRate(String base, String quote) async {
    bool valid(String rate) => (double.tryParse(rate) ?? 0) > 0;
    try {
      final overrides = await repo.getOverrides(base);
      if (overrides.any((o) =>
          o.quoteCurrency.toUpperCase() == quote && valid(o.rate))) {
        return true;
      }
      final autos = await repo.getLatestAutoRates(base);
      return autos.any(
          (r) => r.quoteCurrency.toUpperCase() == quote && valid(r.rate));
    } catch (e) {
      // 查不了就当没有,交给 _ensureRateAvailable 兜(它自己也吞异常)
      logger.debug(_tag, '[汇率] 本地汇率检查失败,按「无」处理: $e');
      return false;
    }
  }

  /// 尽力把 [code] → 账本本位币的汇率拉到本地(A6)。
  ///
  /// 拉不到**不阻断**:自动截图/通知记账是无人值守的,阻断等于丢账。落库时
  /// repo 会退化成 `nativeAmount = amount`,恰好命中 L11 检测条件,用户在统计
  /// 页点一次「补折算」即可修正。手动记账那条路径仍然是阻断的(L8)。
  Future<void> _ensureRateAvailable(String code) async {
    final fn = ensureRate;
    if (fn == null) return;
    try {
      final ok = await fn(code);
      if (!ok) {
        logger.info(_tag, '[汇率] $code 拉取未成功,本笔按 1:1 暂记(L11 可补折算)');
      }
    } catch (e, st) {
      logger.warning(_tag, '[汇率] $code 拉取异常,本笔按 1:1 暂记', st);
      logger.debug(_tag, '[汇率] 异常详情: $e');
    }
  }

  /// 自动添加标签(记账方式 + 自定义)
  Future<Set<String>> _addTags(
    int transactionId, {
    List<String>? billingTypes,
    List<String>? customTagNames,
    AppLocalizations? l10n,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final addSourceTags = prefs.getBool('smartBillingAutoTags') ?? true;
      final names = <String>{
        if (addSourceTags && billingTypes != null && l10n != null)
          ...TagSeedService.getBillingTagNames(billingTypes, l10n),
        if (customTagNames != null)
          ...customTagNames.map((n) => n.trim()).where((n) => n.isNotEmpty),
      };

      final tagIds = <int>[];
      for (final name in names) {
        var tag = await repo.getTagByName(name);
        if (tag == null) {
          final color = TagSeedService.getRandomColor();
          final id = await repo.createTag(name: name, color: color);
          tagIds.add(id);
        } else {
          tagIds.add(tag.id);
        }
      }
      if (tagIds.isNotEmpty) {
        await repo.addTagsToTransaction(
            transactionId: transactionId, tagIds: tagIds);
      }
      return names;
    } catch (e, st) {
      logger.error(_tag, '[标签] 添加失败', e, st);
      return const {};
    }
  }

  String _formatDateTime(DateTime dt) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${pad(dt.month)}-${pad(dt.day)} ${pad(dt.hour)}:${pad(dt.minute)}';
  }
}
