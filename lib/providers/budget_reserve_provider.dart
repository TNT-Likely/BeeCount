import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud/recurring/cloud_recurring_rules.dart';
import '../cloud/recurring/recurring_rule_cache.dart';
import '../data/db.dart';
import '../data/repositories/budget_repository.dart';
import '../providers.dart';
import '../services/data/recurring_transaction_service.dart';
import '../utils/month_range.dart';
import 'budget_providers.dart';

/// A display preference on this device. It never edits or syncs a budget.
final budgetReserveEnabledProvider =
    StateNotifierProvider.family<BudgetReserveSetting, bool, String>(
        (ref, book) => BudgetReserveSetting('budget.reserve.$book'));

class BudgetReserveSetting extends StateNotifier<bool> {
  BudgetReserveSetting(this.key) : super(false) {
    _load();
  }
  final String key;
  bool _changed = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted && !_changed) state = prefs.getBool(key) ?? false;
  }

  Future<void> toggle(bool value) async {
    _changed = true;
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }
}

typedef BudgetReserveItem = ({DateTime dueDate, String name, double amount});

/// Null items mean an amount-only response. An empty list means nothing is due.
class BudgetReserveDetails {
  const BudgetReserveDetails(this.total, this.items);
  final double total;
  final List<BudgetReserveItem>? items;

  static BudgetReserveDetails? fromCloud(Map<String, dynamic> snapshot,
      {DateRange? period}) {
    if (period != null) {
      bool matches(String key, DateTime expected) {
        final raw = snapshot[key];
        final date = raw is String ? DateTime.tryParse(raw) : null;
        return date != null && date.isUtc && date.isAtSameMomentAs(expected);
      }

      if (!matches('period_start', period.start) ||
          !matches('period_end', period.end)) {
        return null;
      }
    }
    final value = snapshot['recurring_reserve'];
    if (value is! num || !value.isFinite || value < 0) return null;
    final total = value.toDouble();
    final amountOnly = BudgetReserveDetails(total, null);
    final rows = snapshot['recurring_reserve_items'];
    if (rows is! List) return amountOnly;
    final items = <BudgetReserveItem>[];
    var sum = 0.0;
    for (final row in rows) {
      if (row is! Map) return amountOnly;
      final raw = row['due_date'];
      final name = row['name'];
      final amount = row['amount'];
      if (raw is! String ||
          name is! String ||
          name.trim().isEmpty ||
          amount is! num ||
          !amount.isFinite ||
          amount < 0) {
        return amountOnly;
      }
      final date = DateTime.tryParse(raw);
      if (date == null || ruleDate(date) != raw) return amountOnly;
      items.add((dueDate: date, name: name.trim(), amount: amount.toDouble()));
      sum += amount;
    }
    if ((sum - total).abs() >= 0.005) return amountOnly;
    return BudgetReserveDetails(total, List.unmodifiable(items));
  }

  Map<String, dynamic> toJson() => {
        'recurring_reserve': total,
        'recurring_reserve_items': items
            ?.map((item) => {
                  'due_date': ruleDate(item.dueDate),
                  'name': item.name,
                  'amount': item.amount,
                })
            .toList(),
      };
}

double? localBudgetReserve(Ledger ledger, List<RecurringTransaction> rules,
        List<Account> accounts, DateTime now) =>
    localBudgetReserveDetails(ledger, rules, accounts, now)?.total;

/// Use the same preview and generation cursor as the recurring editor. A monthly
/// budget can contain multiple daily or weekly payments. Never post them here.
BudgetReserveDetails? localBudgetReserveDetails(Ledger ledger,
    List<RecurringTransaction> rules, List<Account> accounts, DateTime now,
    {Map<int, String> categories = const {}}) {
  final period = periodContaining(now, ledger.monthStartDay);
  final byId = {for (final account in accounts) account.id: account};
  final items = <BudgetReserveItem>[];
  for (final rule in rules) {
    if (rule.ledgerId != ledger.id ||
        !rule.enabled ||
        rule.type != 'expense' ||
        rule.cloudRuleId != null ||
        rule.cloudHandoffKey != null) {
      continue;
    }
    final account = byId[rule.accountId];
    if (rule.accountId != null && (account == null || account.hidden)) continue;
    final dates = RecurringTransactionService.pendingDatesInPeriod(
      RecurringScheduleSpec.fromModel(rule),
      now: now,
      start: period.start,
      end: period.end,
    );
    final currency = account?.currency ?? rule.currencyCode ?? ledger.currency;
    final note = rule.note?.trim() ?? '';
    final name = note.isNotEmpty ? note : (categories[rule.categoryId] ?? '');
    for (final date in dates) {
      if (currency.toUpperCase() != ledger.currency.toUpperCase()) return null;
      items.add((dueDate: date, name: name, amount: rule.amount.abs()));
    }
  }
  items.sort((a, b) {
    final day = a.dueDate.compareTo(b.dueDate);
    if (day != 0) return day;
    final label = a.name.compareTo(b.name);
    return label != 0 ? label : a.amount.compareTo(b.amount);
  });
  final total = items.fold<double>(0, (sum, row) => sum + row.amount);
  return BudgetReserveDetails(total, List.unmodifiable(items));
}

/// A rule may have been created in another zone. The budget follows the device.
/// Fixed-offset periods need no native call. The response boundaries are always checked.
Future<String?> budgetTimeZone(Duration startOffset, Duration endOffset,
    {String? ruleZone}) async {
  if (startOffset == endOffset) return null;
  const channel = OptionalMethodChannel('com.beecount.device_time_zone');
  try {
    final value = await channel
        .invokeMethod<String>('identifier')
        .timeout(const Duration(seconds: 1), onTimeout: () => null);
    if (value != null && value.contains('/')) return value;
  } on PlatformException {
    // Older hosts can still use the previous, boundary-checked fallback.
  }
  return ruleZone;
}

/// A cached estimate is only meaningful for the same account, budget, period
/// and posted total. A changed total invalidates it immediately on sync.
final _remoteReserve = StreamProvider.autoDispose.family<
    BudgetReserveDetails?,
    ({
      int ledgerId,
      String currency,
      String budget,
      double used,
      DateRange period
    })>((ref, key) async* {
  ref.watch(syncGenerationProvider);
  ref.watch(budgetRefreshProvider);
  final ledger = ref.watch(currentLedgerProvider).valueOrNull;
  final api = await ref.watch(beecountCloudProviderInstance.future);
  if (api == null ||
      ledger == null ||
      ledger.id != key.ledgerId ||
      ledger.syncId == null) {
    return;
  }
  final auth = api.auth;
  if (auth is! BeeCountCloudAuthService) return;
  final user = auth.currentUserId;
  if (user == null) return;
  final scope = ruleScope(api, user, ledger.syncId!);
  final prefs = await SharedPreferences.getInstance();
  final cacheKey = 'budget.reserve.cache.$scope';
  final offset = DateTime.now().timeZoneOffset.inMinutes;
  final period = key.period;
  final ruleZone =
      readCachedRuleBook(prefs, api, ledger, scope)?.snapshot['time_zone'];
  final zone = await budgetTimeZone(
      period.start.timeZoneOffset, period.end.timeZoneOffset,
      ruleZone: ruleZone is String ? ruleZone : null);
  final prefix = '${key.budget}/${key.currency}/'
      '${period.start.millisecondsSinceEpoch}/'
      '${period.end.millisecondsSinceEpoch}/${key.used}/$offset/${zone ?? ''}/';
  final cached = prefs.getString(cacheKey);
  if (cached != null && cached.startsWith(prefix)) {
    try {
      final data = jsonDecode(cached.substring(prefix.length));
      if (data is Map<String, dynamic>) {
        yield BudgetReserveDetails.fromCloud(data);
      }
    } on FormatException {
      // Replace an incomplete cache on the next successful read.
    }
  }
  final response = await api.readBudgetReserveUsage(
      ledger.syncId!, key.budget, key.used,
      timeZone: zone);
  final value = response == null
      ? null
      : BudgetReserveDetails.fromCloud(response, period: period);
  if (auth.currentUserId != user) return;
  if (value == null) {
    await prefs.remove(cacheKey);
  } else {
    await prefs.setString(cacheKey, '$prefix${jsonEncode(value.toJson())}');
  }
  yield value;
});

/// Local budgets remain available even when Cloud is offline. The page only
/// subscribes to this optional estimate after the user turns it on.
final budgetReserveDetailsProvider =
    NotifierProvider.autoDispose<_BudgetReserveDetails, BudgetReserveDetails?>(
        _BudgetReserveDetails.new);

class _BudgetReserveDetails extends AutoDisposeNotifier<BudgetReserveDetails?> {
  ({BudgetPeriodScope scope, BudgetReserveDetails details})? _localSnapshot;

  @override
  BudgetReserveDetails? build() {
    final previous = _localSnapshot;
    _localSnapshot = null;
    final ledger = ref.watch(currentLedgerProvider).valueOrNull;
    if (ledger == null || ledger.id != ref.watch(currentLedgerIdProvider)) {
      return null;
    }
    final cloud = ref.watch(cloudRecurringModeProvider).valueOrNull;
    if (cloud == null) return null;
    final now = ref.watch(budgetDayProvider);
    final scope = (
      ledgerId: ledger.id,
      currency: ledger.currency,
      period: periodContaining(now, ledger.monthStartDay),
    );
    final overviewState = ref.watch(budgetOverviewProvider);
    final overview = overviewState.valueOrNull;
    if (overviewState.hasError || overview == null || overview.scope != scope) {
      return null;
    }
    final usage = overview.totalBudget;
    if (usage == null) return null;
    if (cloud) {
      final budgetId = overview.totalBudgetSyncId;
      if (budgetId == null) return null;
      return ref
          .watch(_remoteReserve((
            ledgerId: scope.ledgerId,
            currency: scope.currency,
            budget: budgetId,
            used: usage.used,
            period: scope.period,
          )))
          .valueOrNull;
    }

    // The scheduler may advance the rule cursor before the updated used amount
    // returns. Keep the previous estimate paired with the previous balance.
    if (overviewState.isLoading) {
      if (previous?.scope != scope) return null;
      _localSnapshot = previous;
      return previous?.details;
    }
    final rules = ref.watch(allRecurringTransactionsProvider).valueOrNull;
    final accounts = ref.watch(allAccountsStreamProvider).valueOrNull;
    if (rules == null || accounts == null) return null;
    final categories = ref.watch(categoriesProvider).valueOrNull;
    final details = localBudgetReserveDetails(ledger, rules, accounts, now,
        categories: {
          if (categories != null)
            for (final category in categories) category.id: category.name,
        });
    if (details != null) _localSnapshot = (scope: scope, details: details);
    return details;
  }
}
