import 'package:beecount/data/db.dart';
import 'package:beecount/providers/budget_reserve_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('跨夏令时按设备时区取预算，不能用扣款规则时区代替', (t) async {
    const channel = MethodChannel('com.beecount.device_time_zone');
    final messenger = t.binding.defaultBinaryMessenger;
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'identifier');
      calls++;
      return 'America/New_York';
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    const winter = Duration(hours: -5), summer = Duration(hours: -4);
    expect(await budgetTimeZone(winter, winter, ruleZone: 'Asia/Shanghai'),
        isNull);
    expect(calls, 0);
    expect(await budgetTimeZone(winter, summer, ruleZone: 'Asia/Shanghai'),
        'America/New_York');
    expect(await budgetTimeZone(summer, winter), 'America/New_York');
    expect(calls, 2);
    messenger.setMockMethodCallHandler(
        channel, (call) async => throw MissingPluginException());
    expect(await budgetTimeZone(winter, summer, ruleZone: 'America/Toronto'),
        'America/Toronto');
    expect(await budgetTimeZone(winter, summer), isNull);
    messenger.setMockMethodCallHandler(
        channel, (call) async => throw PlatformException(code: 'unavailable'));
    expect(await budgetTimeZone(winter, summer), isNull);
    messenger.setMockMethodCallHandler(channel, (call) async {
      await Future<void>.delayed(const Duration(seconds: 2));
      return 'America/New_York';
    });
    final pending = budgetTimeZone(winter, summer);
    await t.pump(const Duration(seconds: 1));
    expect(await pending, isNull);
    await t.pump(const Duration(seconds: 1));
  },
      variant: const TargetPlatformVariant(
          {TargetPlatform.iOS, TargetPlatform.android}));

  test('云端已用为零也必须核对本地账期的两个边界', () {
    final period = (start: DateTime(2026, 12, 1), end: DateTime(2027, 1, 1));
    final data = <String, dynamic>{
      'recurring_reserve': 50,
      'period_start': DateTime(2026, 12, 12).toUtc().toIso8601String(),
      'period_end': DateTime(2027, 1, 12).toUtc().toIso8601String(),
    };
    expect(BudgetReserveDetails.fromCloud(data, period: period), isNull);
    data['period_start'] = period.start.toUtc().toIso8601String();
    expect(BudgetReserveDetails.fromCloud(data, period: period), isNull);
    data['period_end'] = period.end.toUtc().toIso8601String();
    expect(BudgetReserveDetails.fromCloud(data, period: period)?.total, 50);
    data.remove('period_start');
    expect(BudgetReserveDetails.fromCloud(data, period: period), isNull);
  });

  final jan1 = DateTime(2027, 1, 1);
  final jan10 = DateTime(2027, 1, 10);
  final ledger = Ledger(
      id: 1,
      name: 'QA',
      currency: 'CNY',
      type: 'personal',
      createdAt: jan1,
      myRole: 'owner',
      memberCount: 1,
      isShared: false,
      monthStartDay: 1);
  RecurringTransaction rule(
          {int id = 1,
          String type = 'expense',
          int book = 1,
          bool enabled = true,
          DateTime? last,
          DateTime? start,
          DateTime? end,
          String frequency = 'monthly',
          int interval = 1,
          String? currency,
          String? note,
          double amount = 100,
          int? day,
          String? handoff}) =>
      RecurringTransaction(
          id: id,
          ledgerId: book,
          type: type,
          note: note,
          amount: amount,
          enabled: enabled,
          frequency: frequency,
          interval: interval,
          dayOfMonth: day,
          startDate: start ?? jan10,
          endDate: end,
          lastGeneratedDate: last,
          createdAt: jan1,
          updatedAt: jan1,
          currencyCode: currency,
          cloudHandoffKey: handoff);

  test('跨年预留按日逐笔列出，已入账、跨账期和其他账本项目不出现', () {
    final book = ledger.copyWith(monthStartDay: 12);
    final today = DateTime(2026, 12, 15);
    final weekly = rule(
      id: 2,
      frequency: 'weekly',
      start: DateTime(2026, 12, 21),
      end: DateTime(2026, 12, 28),
      amount: 15,
      note: '每周配送',
    );
    final rows = [
      rule(amount: 50, note: '星河视频'),
      rule(start: DateTime(2027, 1, 12)),
      rule(last: jan10),
      weekly,
      rule(start: DateTime(2026, 12, 18), amount: 20, note: '音乐会员'),
      rule(book: 2),
      rule(enabled: false),
    ];
    final result = localBudgetReserveDetails(book, rows, [], today)!;
    expect(result.total, 100);
    expect(result.items!.map((item) => item.name),
        ['音乐会员', '每周配送', '每周配送', '星河视频']);
    expect(result.items!.map((item) => item.dueDate), [
      DateTime(2026, 12, 18),
      DateTime(2026, 12, 21),
      DateTime(2026, 12, 28),
      jan10,
    ]);
    expect(result.items!.map((item) => item.amount), [20, 15, 15, 50]);
    expect(
        localBudgetReserveDetails(book, [rule(last: jan10)], [], today)!.items,
        isEmpty);
  });

  test('明细可区分已入账空列表、旧版仅合计和异常数据', () {
    final payment = {'due_date': '2027-01-10', 'name': '星河视频', 'amount': 100};
    BudgetReserveDetails? parse(double amount, Object? items) =>
        BudgetReserveDetails.fromCloud({
          'recurring_reserve': amount,
          'recurring_reserve_items': items,
        });
    expect(parse(100, [payment])!.items!.single.dueDate, jan10);
    expect(parse(100, [payment])!.items!.single.name, '星河视频');
    expect(parse(0, [])!.items, isEmpty);
    expect(parse(100, null)!.items, isNull);
    expect(parse(100, [])!.items, isNull);
    expect(parse(110, [payment])!.items, isNull);
    expect(
        parse(100, [
          {...payment, 'due_date': '2027-02-31'}
        ])!
            .items,
        isNull);
    expect(BudgetReserveDetails.fromCloud({}), isNull);
  });

  test('月初预留，到期但未生成仍保留，生成后释放，跨月再预留', () {
    final paid = rule(last: jan10);
    expect(localBudgetReserve(ledger, [rule()], [], jan1), 100);
    expect(localBudgetReserve(ledger, [rule()], [], jan10), 100);
    expect(localBudgetReserve(ledger, [paid], [], jan10), 0);
    expect(localBudgetReserve(ledger, [paid], [], DateTime(2027, 2)), 100);
  });

  test('按账期半开区间展开多次扣款，遵守截止日和月末顺延规则', () {
    final book = ledger.copyWith(monthStartDay: 8);
    final charges = [
      rule(
          start: DateTime(2027, 1, 8),
          frequency: 'daily',
          interval: 10,
          end: DateTime(2027, 2, 7)),
      rule(start: DateTime(2027, 2, 8)),
    ];
    expect(localBudgetReserve(book, charges, [], DateTime(2027, 1, 8)), 400);
    final monthly = rule(
        day: 31, start: DateTime(2027, 1, 31), last: DateTime(2027, 1, 31));
    expect(localBudgetReserve(ledger, [monthly], [], DateTime(2027, 2)), 100);
    expect(
        localBudgetReserve(ledger, [rule(frequency: 'weekly')], [], jan1), 400);
  });

  test('只计算本账本有效支出，忽略已交接、暂停、收入和转账', () {
    final rows = [
      rule(),
      rule(book: 2),
      rule(enabled: false),
      rule(type: 'income'),
      rule(type: 'transfer'),
      rule(handoff: 'handoff'),
      rule(end: jan1)
    ];
    expect(localBudgetReserve(ledger, rows, [], jan1), 100);
    expect(
        localBudgetReserve(ledger, [rule(currency: 'USD')], [], jan1), isNull);
  });

  test('上次生成日期滞后两个月时，仍计算本期全部未入账的每日支出', () {
    final daily = rule(
        frequency: 'daily',
        start: DateTime(2026, 10),
        last: DateTime(2026, 11));
    expect(localBudgetReserve(ledger, [daily], [], jan1), 3100);
  });

  test('首次加载不会覆盖用户刚刚更改的本机设置，账本互不影响', () async {
    SharedPreferences.setMockInitialValues({});
    final first = BudgetReserveSetting('budget.reserve.first');
    final other = BudgetReserveSetting('budget.reserve.second');
    await first.toggle(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('budget.reserve.first'), true);
    expect(prefs.getBool('budget.reserve.second'), isNull);
    first.dispose();
    other.dispose();
  });
}
