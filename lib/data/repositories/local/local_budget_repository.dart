import 'package:drift/drift.dart' as d;
import 'package:uuid/uuid.dart';

import '../../db.dart';
import '../budget_repository.dart';
import '../exceptions.dart';
import '../../../utils/month_range.dart';

const _uuid = Uuid();

/// 本地预算Repository实现
/// 基于 Drift 数据库实现
///
/// 这里 NOT 直接调 changeTracker;changeTracker 的注入是通过 LocalRepository
/// 包装层(lib/data/repositories/local/local_repository.dart)在 CRUD 前后
/// 统一 recordChange,保持跟 transaction / account 的代码结构一致。
class LocalBudgetRepository implements BudgetRepository {
  final BeeDatabase db;

  LocalBudgetRepository(this.db);

  Future<Ledger?> _budgetLedger(int ledgerId) async {
    try {
      return await (db.select(db.ledgers)
            ..where((l) => l.id.equals(ledgerId)))
          .getSingleOrNull();
    } catch (_) {
      return null;
    }
  }

  // ============================================
  // 基础 CRUD 操作
  // ============================================

  @override
  Future<int> createBudget({
    required int ledgerId,
    required String type,
    int? categoryId,
    required double amount,
    String period = 'monthly',
    int startDay = 1,
  }) async =>
      (await createOrRestoreBudget(
          ledgerId: ledgerId,
          type: type,
          categoryId: categoryId,
          amount: amount,
          period: period,
          startDay: startDay)).id;

  Future<void> _checkCategoryOwner(int ledgerId) async {
    // 兼容没有账本记录的旧数据，但写入鉴权时不能吞掉查询异常。
    final ledger = await (db.select(db.ledgers)
          ..where((l) => l.id.equals(ledgerId)))
        .getSingleOrNull();
    if (ledger != null && ledger.isShared && ledger.myRole != 'owner') {
      throw StateError('Budget is owner-only');
    }
  }

  Future<({int id, bool restored})> createOrRestoreBudget({
    required int ledgerId,
    required String type,
    required int? categoryId,
    required double amount,
    required String period,
    required int startDay,
  }) async {
    // 每条新建预算分配一个 UUID,跨设备 LWW 用。syncId 在 DB schema 上允许
    // NULL,只是为了 v22 migration 对老数据兼容;新建走这里永远填。
    final row = BudgetsCompanion.insert(
      ledgerId: ledgerId,
      type: d.Value(type),
      categoryId: d.Value(categoryId),
      amount: amount,
      period: d.Value(period),
      startDay: d.Value(startDay),
      syncId: d.Value(_uuid.v4()),
    );
    if (type != 'category' || categoryId == null) {
      return (id: await db.into(db.budgets).insert(row), restored: false);
    }
    // 选择分类后可能又收到同步数据。检查和写入在同一事务里完成。
    return db.transaction(() async {
      await _checkCategoryOwner(ledgerId);
      final current = await _categoryBudget(ledgerId, categoryId);
      if (current == null) {
        return (id: await db.into(db.budgets).insert(row), restored: false);
      }
      if (current.enabled) throw const DuplicateCategoryBudgetException();
      // 同步端按分类唯一。重新设置时复用停用项，并写入本次输入的值。
      await (db.update(db.budgets)..where((b) => b.id.equals(current.id)))
          .write(row.copyWith(
        enabled: const d.Value(true),
        syncId: current.syncId?.isNotEmpty == true
            ? d.Value(current.syncId)
            : row.syncId,
        updatedAt: d.Value(DateTime.now()),
      ));
      return (id: current.id, restored: true);
    });
  }

  /// 只在删除生效行会使历史副本重新出现时保留停用标记。
  Future<bool> hasHiddenCategoryBudgets(Budget budget) async {
    await _checkCategoryOwner(budget.ledgerId);
    final rows = await (_categoryQuery(budget.ledgerId)
          ..where((b) => b.categoryId.equals(budget.categoryId!))
          ..limit(2))
        .get();
    return rows.length > 1 && rows.first.id == budget.id;
  }

  @override
  Future<void> updateBudget(
    int id, {
    double? amount,
    int? startDay,
    bool? enabled,
  }) async {
    await (db.update(db.budgets)..where((b) => b.id.equals(id))).write(
      BudgetsCompanion(
        amount: amount != null ? d.Value(amount) : const d.Value.absent(),
        startDay: startDay != null ? d.Value(startDay) : const d.Value.absent(),
        enabled: enabled != null ? d.Value(enabled) : const d.Value.absent(),
        updatedAt: d.Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteBudget(int id) async {
    // 先获取预算信息，判断是否为总预算
    final budget = await (db.select(db.budgets)
          ..where((b) => b.id.equals(id)))
        .getSingleOrNull();

    if (budget == null) return;

    if (budget.type == 'total') {
      // 删除总预算时，同时删除该账本的所有分类预算
      await (db.delete(db.budgets)
            ..where((b) => b.ledgerId.equals(budget.ledgerId)))
          .go();
    } else {
      // 删除单个分类预算
      await (db.delete(db.budgets)..where((b) => b.id.equals(id))).go();
    }
  }

  @override
  Future<Budget?> getTotalBudget(int ledgerId) async {
    // 使用 .get() 然后取第一个，避免多条脏数据时报错
    final budgets = await (db.select(db.budgets)
          ..where((b) => b.ledgerId.equals(ledgerId) & b.type.equals('total') & b.enabled.equals(true))
          ..orderBy([(b) => d.OrderingTerm(expression: b.createdAt)]))
        .get();
    return budgets.firstOrNull;
  }

  // 与 Cloud 预算列表及用量接口一致，重复项取 syncId 字典序最大的一条。
  // 旧库缺失 syncId 时以本地 id 稳定排序，原始行仍供全量同步使用。
  static final _categoryOrder = <d.OrderingTerm Function($BudgetsTable)>[
    (b) => d.OrderingTerm.desc(b.syncId),
    (b) => d.OrderingTerm.desc(b.id),
  ];

  d.SimpleSelectStatement<$BudgetsTable, Budget> _categoryQuery(int ledgerId) =>
      db.select(db.budgets)
        ..where((b) =>
            b.ledgerId.equals(ledgerId) &
            b.type.equals('category') &
            b.categoryId.isNotNull())
        ..orderBy(_categoryOrder);

  Future<Budget?> _categoryBudget(int ledgerId, int categoryId) =>
      (_categoryQuery(ledgerId)
            ..where((b) => b.categoryId.equals(categoryId))
            ..limit(1))
          .getSingleOrNull();

  @override
  Future<List<Budget>> getCategoryBudgets(int ledgerId) async {
    final rows = await _categoryQuery(ledgerId).get();
    final seen = <int>{};
    return [
      for (final row in rows)
        if (seen.add(row.categoryId!) && row.enabled) row,
    ];
  }

  @override
  Future<Budget?> getBudgetByCategory(int ledgerId, int categoryId) async {
    final row = await _categoryBudget(ledgerId, categoryId);
    return row?.enabled == true ? row : null;
  }

  @override
  Future<List<Budget>> getAllBudgets(int ledgerId) async {
    return await (db.select(db.budgets)
          ..where((b) => b.ledgerId.equals(ledgerId))
          ..orderBy([
            (b) => d.OrderingTerm(expression: b.type),
            (b) => d.OrderingTerm(expression: b.createdAt),
          ]))
        .get();
  }

  @override
  Future<List<Budget>> getAllBudgetsForExport() async {
    final rows = await (db.select(db.budgets)
          ..orderBy([
            (b) => d.OrderingTerm(expression: b.ledgerId),
            (b) => d.OrderingTerm(expression: b.type),
            (b) => d.OrderingTerm.asc(b.type.caseMatch(
                  when: {const d.Constant('total'): b.createdAt},
                )),
            ..._categoryOrder,
          ]))
        .get();
    // 先按账本和分类去重，保留胜出行的停用状态供配置导入判重。
    final seen = <(int, int?)>{};
    return [
      for (final b in rows)
        if (b.type != 'category' ||
            (b.categoryId != null && seen.add((b.ledgerId, b.categoryId))))
          b,
    ];
  }

  // ============================================
  // 预算统计
  // ============================================

  @override
  Future<BudgetUsage> getBudgetUsage(int budgetId, DateTime month) async {
    final budget = await (db.select(db.budgets)
          ..where((b) => b.id.equals(budgetId)))
        .getSingleOrNull();

    if (budget == null) {
      return BudgetUsage(used: 0, budget: 0);
    }

    // 预算周期跟随账本 monthStartDay(设计 D5:budget.startDay 弃用,列保留
    // 兼容历史同步数据)。month 参数语义 = 「包含该日期的周期」,调用方传 now
    // (见 budget_providers.dart)。
    final ledger = await _budgetLedger(budget.ledgerId);
    return _getBudgetUsage(
        budget, periodContaining(month, ledger?.monthStartDay ?? 1));
  }

  Future<BudgetUsage> _getBudgetUsage(Budget budget, DateRange range) async {
    final startDate = range.start;
    final endDate = range.end;

    // 查询该周期内的支出
    double used = 0;
    if (budget.type == 'total') {
      // 总预算：统计所有支出
      final result = await db.customSelect(
        '''
        SELECT COALESCE(SUM(COALESCE(native_amount, amount)), 0) as total
        FROM transactions
        WHERE ledger_id = ?
          AND type = 'expense'
          AND exclude_from_budget = 0
          AND happened_at >= ?
          AND happened_at < ?
        ''',
        variables: [
          d.Variable.withInt(budget.ledgerId),
          d.Variable.withDateTime(startDate),
          d.Variable.withDateTime(endDate),
        ],
        readsFrom: {db.transactions},
      ).getSingle();
      used = _parseDouble(result.data['total']);
    } else {
      // 分类预算：统计该分类支出（包含子分类）
      final result = await db.customSelect(
        '''
        SELECT COALESCE(SUM(COALESCE(t.native_amount, t.amount)), 0) as total
        FROM transactions t
        LEFT JOIN categories c ON t.category_id = c.id
        WHERE t.ledger_id = ?
          AND t.type = 'expense'
          AND t.exclude_from_budget = 0
          AND t.happened_at >= ?
          AND t.happened_at < ?
          AND (t.category_id = ? OR c.parent_id = ?)
        ''',
        variables: [
          d.Variable.withInt(budget.ledgerId),
          d.Variable.withDateTime(startDate),
          d.Variable.withDateTime(endDate),
          d.Variable.withInt(budget.categoryId!),
          d.Variable.withInt(budget.categoryId!),
        ],
        readsFrom: {db.transactions, db.categories},
      ).getSingle();
      used = _parseDouble(result.data['total']);
    }

    return BudgetUsage(used: used, budget: budget.amount);
  }

  @override
  Future<BudgetOverview> getBudgetOverview(int ledgerId, DateTime month) async {
    final ledger = await _budgetLedger(ledgerId);
    final startDay = ledger?.monthStartDay ?? 1;
    final period = periodContaining(month, startDay);
    final totalBudget = await getTotalBudget(ledgerId);
    final totalUsage = totalBudget == null
        ? null
        : await _getBudgetUsage(totalBudget, period);
    final categoryUsages = await _getCategoryBudgetUsages(ledgerId, period);

    // 计算剩余天数(周期跟随账本 monthStartDay,与 getBudgetUsage 同口径)
    final now = DateTime.now();
    final endDate = periodContaining(now, startDay).end;
    final daysRemaining = endDate.difference(now).inDays;

    // 计算日均可用
    final remaining = totalUsage?.remaining ?? 0;
    final dailyAvailable = daysRemaining > 0 ? remaining / daysRemaining : 0.0;

    return BudgetOverview(
      totalBudget: totalUsage,
      categoryBudgets: categoryUsages,
      daysRemaining: daysRemaining > 0 ? daysRemaining : 0,
      dailyAvailable: dailyAvailable > 0 ? dailyAvailable : 0,
      scope: ledger == null
          ? null
          : (ledgerId: ledgerId, currency: ledger.currency, period: period),
      totalBudgetSyncId: totalBudget?.syncId,
    );
  }

  @override
  Future<List<CategoryBudgetUsage>> getCategoryBudgetUsages(
    int ledgerId,
    DateTime month,
  ) async {
    final ledger = await _budgetLedger(ledgerId);
    return _getCategoryBudgetUsages(
        ledgerId, periodContaining(month, ledger?.monthStartDay ?? 1));
  }

  Future<List<CategoryBudgetUsage>> _getCategoryBudgetUsages(
    int ledgerId,
    DateRange period,
  ) async {
    final budgets = await getCategoryBudgets(ledgerId);
    final result = <CategoryBudgetUsage>[];

    for (final budget in budgets) {
      if (budget.categoryId == null) continue;

      // 获取分类信息
      final category = await (db.select(db.categories)
            ..where((c) => c.id.equals(budget.categoryId!)))
          .getSingleOrNull();

      if (category == null) continue;

      // 获取使用情况
      final usage = await _getBudgetUsage(budget, period);

      result.add(CategoryBudgetUsage(
        budgetId: budget.id,
        categoryId: category.id,
        categoryName: category.name,
        categoryIcon: category.icon,
        // 透传完整 Category 给 UI,让 CategoryBudgetTile 能用 CategoryIconWidget
        // 渲染 iconType='custom' 的自定义图片图标(只有 categoryIcon 字符串时
        // 走 CategoryService.getCategoryIcon switch,自定义路径会兜底成
        // Icons.category 通用占位 — 这是用户报"分类预算图标不正确"的根因)。
        category: category,
        usage: usage,
      ));
    }

    // 按使用率降序排列
    result.sort((a, b) => b.usage.rate.compareTo(a.usage.rate));

    return result;
  }

  // ============================================
  // 监听
  // ============================================

  @override
  Stream<List<Budget>> watchBudgets(int ledgerId) {
    return (db.select(db.budgets)
          ..where((b) => b.ledgerId.equals(ledgerId))
          ..orderBy([
            (b) => d.OrderingTerm(expression: b.type),
            (b) => d.OrderingTerm(expression: b.createdAt),
          ]))
        .watch();
  }

  // ============================================
  // 辅助方法
  // ============================================

  double _parseDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is num) return v.toDouble();
    return 0.0;
  }
}
