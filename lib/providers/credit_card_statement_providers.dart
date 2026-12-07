import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/credit_card_statement.dart';
import 'database_providers.dart';
import 'statistics_providers.dart';
import 'sync_providers.dart';

/// 信用卡本期账单参考时钟，默认返回当前系统时间；测试可覆盖以锁定参考日。
final creditCardStatementClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// 读写每张信用卡「账单日当天消费归属」的 SharedPreferences 辅助类。
///
/// 键名 `cc_billing_day_rule_<accountId>` 与现有 `cc_reminder_enabled_<accountId>`、
/// `cc_reminder_days_<accountId>` 保持一致，零数据库 Schema 变更。
class CreditCardBillingRuleStore {
  static const _prefix = 'cc_billing_day_rule_';

  static Future<CreditBillingDayRule> load(int accountId) async {
    return await loadStored(accountId) ?? CreditBillingDayRule.nextCycle;
  }

  /// 仅读取已显式落盘的归属偏好；未落盘或非法值返回 `null`，避免同步层
  /// 把未配置本地偏好的卡误序列化为默认值覆盖远端。
  static Future<CreditBillingDayRule?> loadStored(int accountId) async {
    final prefs = await SharedPreferences.getInstance();
    return CreditBillingDayRule.tryFromStorage(
      prefs.getString(CreditBillingDayRule.prefKey(accountId)),
    );
  }

  static Future<Map<int, CreditBillingDayRule>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final map = <int, CreditBillingDayRule>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_prefix)) continue;
      final id = int.tryParse(key.substring(_prefix.length));
      if (id == null) continue;
      final parsed = CreditBillingDayRule.tryFromStorage(prefs.getString(key));
      if (parsed != null) map[id] = parsed;
    }
    return map;
  }

  static Future<void> save(int accountId, CreditBillingDayRule rule) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      CreditBillingDayRule.prefKey(accountId),
      rule.storageValue,
    );
  }

  static Future<void> clear(int accountId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(CreditBillingDayRule.prefKey(accountId));
  }
}

/// 所有信用卡的本期账单摘要（批量单次 SQL，无 N+1，供资产列表页消费）。
final allCreditCardStatementsProvider =
    FutureProvider.autoDispose<Map<int, CreditCardStatement>>((ref) async {
  final repo = ref.watch(repositoryProvider);
  ref.watch(statsRefreshProvider);
  ref.watch(syncGenerationProvider);
  final now = ref.watch(creditCardStatementClockProvider)();
  final link = ref.keepAlive();
  ref.onDispose(link.close);
  final rules = await CreditCardBillingRuleStore.loadAll();
  return repo.getAllCreditCardStatements(rules: rules, now: now);
});

/// 单张信用卡的本期账单摘要（供账户详情页消费）。
final creditCardStatementProvider = FutureProvider.autoDispose
    .family<CreditCardStatement?, int>((ref, accountId) async {
  final repo = ref.watch(repositoryProvider);
  ref.watch(statsRefreshProvider);
  ref.watch(syncGenerationProvider);
  final now = ref.watch(creditCardStatementClockProvider)();
  final link = ref.keepAlive();
  ref.onDispose(link.close);
  final rule = await CreditCardBillingRuleStore.load(accountId);
  return repo.getCreditCardStatement(accountId, rule: rule, now: now);
});
