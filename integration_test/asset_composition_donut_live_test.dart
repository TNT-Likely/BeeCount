// Run only in the verified QA bundle on an owned App-only simulator.
import 'dart:math' as math;

import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/main.dart' show MainApp;
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const runId = String.fromEnvironment('QA_RUN_ID');
const appId = String.fromEnvironment(
  'QA_APP_ID',
  defaultValue: 'com.tntlikely.beecount.qa',
);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.shouldPropagateDevicePointerEvents = true;
  final cases = <Map<String, dynamic>>[];
  binding.reportData = {
    'run_id': runId,
    'scenario': 'asset-composition-donut',
    'mode': 'app-only',
    'cases': cases,
  };

  void pass(String id, String detail) {
    cases.add({'id': id, 'status': 'PASS', 'detail': detail});
    debugPrint('QA_PASS_$id');
  }

  testWidgets(
    '资产构成彩色环形图（仅 App 隔离验收）：Top 6 + 其他合并、点击联动、按分组切换、隐私脱敏、深色模式与趋势切换',
    (tester) async {
      expect(appId, 'com.tntlikely.beecount.qa');
      expect((await PackageInfo.fromPlatform()).packageName, appId);
      expect(runId.startsWith('beecount-qa-'), isTrue);
      await HomeWidget.setAppGroupId('group.com.tntlikely.beecount.qa');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language', 'zh');
      await prefs.setBool('welcome_shown', true);
      await prefs.setString('noteDisplayMode', 'note');
      await prefs.setBool('auto_sync', false);
      await prefs.setBool('hideAmounts', false);
      await prefs.setBool('compactAmount', false);
      await prefs.setString('themeMode', 'light');
      await prefs.setString('assetTrendView', 'trend');

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final repo = container.read(repositoryProvider) as LocalRepository;
      final database = container.read(databaseProvider);

      // 幂等清理本地库表，确保同轮重跑始终基于纯净本地合成数据
      for (final table in const [
        'transaction_tag_overrides',
        'transaction_tags',
        'transaction_attachments',
        'transactions',
        'budgets',
        'recurring_transactions',
        'accounts',
        'categories',
        'tags',
        'shared_ledger_accounts',
        'shared_ledger_categories',
        'shared_ledger_tags',
        'ledger_members',
        'ledgers',
        'local_changes',
        'sync_state',
        'legacy_valuation_notices',
      ]) {
        await database.customStatement('DELETE FROM $table');
      }

      // 1. 准备个人账本与基础分类
      final personalLedgerId = await repo.createLedger(name: 'QA 个人账本');
      final salaryCatId =
          await repo.createCategory(name: '工资', kind: 'income', icon: 'work');
      final investGainCatId = await repo.createCategory(
        name: '投资收益',
        kind: 'income',
        icon: 'trending_up',
      );
      final foodCatId = await repo.createCategory(
        name: '餐饮',
        kind: 'expense',
        icon: 'restaurant',
      );
      final transportCatId = await repo.createCategory(
        name: '交通',
        kind: 'expense',
        icon: 'directions_car',
      );
      final shoppingCatId = await repo.createCategory(
        name: '购物',
        kind: 'expense',
        icon: 'shopping_bag',
      );
      final housingCatId = await repo.createCategory(
        name: '住房物业',
        kind: 'expense',
        icon: 'home',
      );
      final depreciationCatId = await repo.createCategory(
        name: '资产折旧',
        kind: 'expense',
        icon: 'directions_car',
      );
      final transferCatId = await repo.createCategory(
        name: '转账',
        kind: 'transfer',
        icon: 'swap_horiz',
      );
      final settleCatId = await repo.createCategory(
        name: '平账',
        kind: 'income',
        icon: 'balance',
      );

      // 2. 准备 15 个本地合成账户（全 4 组 × 14 类完整覆盖）：
      //    - 10 个计入总资产的正余额类型（11 个账户），合计 ¥367,650：
      //      车辆 ¥128,000 (34.8%) / 公积金 ¥68,400 (18.6%) / 银行卡 ¥66,400 (18.1%) /
      //      投资理财 ¥58,200 (15.8%) / 保险 ¥24,000 (6.5%) / 应收款 ¥8,000 (2.2%) /
      //      其他(4项): 支付宝 ¥6,320 + 其他 ¥3,500 + 微信 ¥2,980 + 现金 ¥1,850 = ¥14,650 (4.0%)
      //    - 2 个负债账户，合计 -¥486,680（杭州房贷 -¥482,000 + 招商信用卡 -¥4,680）
      //    - 2 个不计入总资产账户（三年大额存单 ¥100,000 + 滨江自住房 ¥2,600,000）

      // ① 日常资金（5 类全齐）
      final cashId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '随身现金',
        type: 'cash',
        initialBalance: 2500,
      );
      final bankId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '招商储蓄卡',
        type: 'bank_card',
        initialBalance: 45100,
      );
      final alipayId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '支付宝余额',
        type: 'alipay',
        initialBalance: 8200,
      );
      final wechatId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '微信零钱',
        type: 'wechat',
        initialBalance: 5400,
      );
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '家庭备用金',
        type: 'other',
        initialBalance: 3500,
      );

      // ② 信用与负债（2 类全齐）
      final creditCardId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '招商信用卡',
        type: 'credit_card',
        initialBalance: -4200,
        creditLimit: 50000,
        billingDay: 5,
        paymentDueDay: 23,
      );
      final loanId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '杭州房贷',
        type: 'loan',
        initialBalance: -494000,
      );

      // ③ 投资与储蓄（4 类全齐；三年大额存单不计入总资产）
      final investId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '沪深300定投',
        type: 'investment',
        initialBalance: 32000,
      );
      final insuranceId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '重疾险现价',
        type: 'insurance',
        initialBalance: 18000,
      );
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '杭州公积金',
        type: 'social_fund',
        initialBalance: 68400,
      );
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '三年大额存单',
        type: 'deposit',
        initialBalance: 100000,
        excludeFromTotal: true,
      );

      // ④ 固定与应收（3 类全齐；滨江自住房不计入总资产；应收款含 2 账户汇总 ¥8,000）
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '滨江自住房',
        type: 'real_estate',
        initialBalance: 2600000,
        excludeFromTotal: true,
      );
      final vehicleId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '代步小车',
        type: 'vehicle',
        initialBalance: 135000,
      );
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '应收老张',
        type: 'receivable',
        initialBalance: 5000,
      );
      await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '报销应收',
        type: 'receivable',
        initialBalance: 3000,
      );

      // 3. 预置近 4 个月跨月流水，使净值趋势曲线与构成环形图均具备完整真实感数据
      final now = DateTime.now();
      DateTime monthDay(int monthsAgo, int day, [int hour = 10]) {
        final target = DateTime(now.year, now.month - monthsAgo, 1);
        final safeDay = monthsAgo == 0
            ? math.min(day, math.max(1, now.day - 1))
            : day;
        final safeHour =
            (monthsAgo == 0 && safeDay == now.day) ? 0 : hour;
        return DateTime(target.year, target.month, safeDay, safeHour, 0);
      }

      // 每月工资（4×18,500）与房租物业（4×1,800）
      for (final m in [3, 2, 1, 0]) {
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'income',
          amount: 18500,
          categoryId: salaryCatId,
          accountId: bankId,
          happenedAt: monthDay(m, 10, 9),
          note: '月度工资入账',
        );
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'expense',
          amount: 1800,
          categoryId: housingCatId,
          accountId: bankId,
          happenedAt: monthDay(m, 12, 11),
          note: '房租与物业费',
        );
      }

      // 4 个月定投（4×5,000）、前 3 个月还信用卡（3×3,500）与还房贷本金（3×3,000）及市值浮盈
      const histGains = {3: 800.0, 2: 1000.0, 1: 1200.0, 0: 3200.0};
      for (final m in [3, 2, 1, 0]) {
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'transfer',
          amount: 5000,
          categoryId: transferCatId,
          accountId: bankId,
          toAccountId: investId,
          happenedAt: monthDay(m, 15, 10),
          note: '指数基金月度定投',
        );
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'income',
          amount: histGains[m]!,
          categoryId: investGainCatId,
          accountId: investId,
          happenedAt: monthDay(m, 25, 16),
          note: '月末市值浮盈校准',
          excludeFromStats: true,
          excludeFromBudget: true,
        );
      }
      for (final m in [3, 2, 1]) {
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'transfer',
          amount: 3500,
          categoryId: transferCatId,
          accountId: bankId,
          toAccountId: creditCardId,
          happenedAt: monthDay(m, 18, 14),
          note: '信用卡账单还款',
        );
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'transfer',
          amount: 3000,
          categoryId: transferCatId,
          accountId: bankId,
          toAccountId: loanId,
          happenedAt: monthDay(m, 20, 9),
          note: '房贷月度还本',
        );
      }
      // 当月房贷剩余欠款校准（-485,000 -> -482,000）
      await repo.addTransaction(
        ledgerId: personalLedgerId,
        type: 'income',
        amount: 3000,
        categoryId: settleCatId,
        accountId: loanId,
        happenedAt: monthDay(0, 20, 10),
        note: '房贷剩余本金校准',
        excludeFromStats: true,
        excludeFromBudget: true,
      );

      // 2 个月前保费储蓄转入 + 1 个月前车辆折旧（不计收支）
      await repo.addTransaction(
        ledgerId: personalLedgerId,
        type: 'transfer',
        amount: 6000,
        categoryId: transferCatId,
        accountId: bankId,
        toAccountId: insuranceId,
        happenedAt: monthDay(2, 16, 15),
        note: '重疾险年度保费储蓄',
      );
      await repo.addTransaction(
        ledgerId: personalLedgerId,
        type: 'expense',
        amount: 7000,
        categoryId: depreciationCatId,
        accountId: vehicleId,
        happenedAt: monthDay(1, 22, 18),
        note: '车辆年度估值折旧',
        excludeFromStats: true,
        excludeFromBudget: true,
      );

      // 日常消费（覆盖现金 / 支付宝 / 微信 / 信用卡，跨 4 个月）
      final dailyExpenses = <({
        int m,
        int day,
        int accId,
        int catId,
        double amt,
        String note,
      })>[
        (m: 3, day: 6, accId: cashId, catId: foodCatId, amt: 120, note: '社区早餐与水果'),
        (m: 2, day: 8, accId: cashId, catId: foodCatId, amt: 130, note: '农贸市场买菜'),
        (m: 1, day: 9, accId: cashId, catId: transportCatId, amt: 120, note: '地铁卡充值'),
        (m: 0, day: 5, accId: cashId, catId: foodCatId, amt: 280, note: '周末家庭聚餐'),
        (m: 3, day: 11, accId: alipayId, catId: shoppingCatId, amt: 460, note: '日用品采购'),
        (m: 2, day: 14, accId: alipayId, catId: foodCatId, amt: 520, note: '咖啡与外卖'),
        (m: 1, day: 11, accId: alipayId, catId: shoppingCatId, amt: 480, note: '居家用品补货'),
        (m: 0, day: 8, accId: alipayId, catId: transportCatId, amt: 420, note: '打车与高铁票'),
        (m: 3, day: 13, accId: wechatId, catId: foodCatId, amt: 380, note: '工作日午餐'),
        (m: 2, day: 17, accId: wechatId, catId: foodCatId, amt: 410, note: '同事聚餐 AA'),
        (m: 1, day: 14, accId: wechatId, catId: transportCatId, amt: 370, note: '加油与停车费'),
        (m: 0, day: 14, accId: wechatId, catId: foodCatId, amt: 1260, note: '生鲜超市与餐饮'),
        (m: 3, day: 19, accId: creditCardId, catId: shoppingCatId, amt: 3100, note: '秋季数码配件'),
        (m: 2, day: 21, accId: creditCardId, catId: shoppingCatId, amt: 3290, note: '双十一囤货'),
        (m: 1, day: 19, accId: creditCardId, catId: foodCatId, amt: 2700, note: '家庭纪念日餐饮'),
        (m: 0, day: 16, accId: creditCardId, catId: shoppingCatId, amt: 1890, note: '冬季衣物采购'),
      ];
      for (final e in dailyExpenses) {
        await repo.addTransaction(
          ledgerId: personalLedgerId,
          type: 'expense',
          amount: e.amt,
          categoryId: e.catId,
          accountId: e.accId,
          happenedAt: monthDay(e.m, e.day, 12),
          note: e.note,
        );
      }

      final seededBreakdown = await repo.getNetWorthBreakdown();
      expect(seededBreakdown.totalAssets, closeTo(367650, 1e-6));
      expect(seededBreakdown.totalLiabilities, closeTo(-486680, 1e-6));
      expect(seededBreakdown.netWorth, closeTo(-119030, 1e-6));

      // 4. 启动真实生产 MainApp
      container.read(currentLedgerIdProvider.notifier).state = personalLedgerId;
      await prefs.setInt('current_ledger_id', personalLedgerId);
      await container.read(primaryColorInitProvider.future);
      await container.read(themeModeInitProvider.future);
      container.read(themeModeProvider.notifier).state = ThemeMode.light;
      container.read(hideAmountsProvider.notifier).state = false;
      container.read(compactAmountProvider.notifier).state = false;
      await container
          .read(languageProvider.notifier)
          .setLanguage(const Locale('zh'));
      container.read(appInitStateProvider.notifier).state = AppInitState.ready;

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const MainApp()),
      );

      Finder keyed(String key) => find.byKey(ValueKey(key));
      Future<void> waitFor(Finder finder, {int maxLoops = 120}) async {
        for (var i = 0; i < maxLoops; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (finder.evaluate().isNotEmpty) return;
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await binding.takeScreenshot('failure-$runId');
        fail('可见元素未出现: $finder');
      }

      Future<void> tap(Finder finder) async {
        await waitFor(finder);
        await tester.ensureVisible(finder.first);
        await tester.pump(const Duration(milliseconds: 150));
        await tester.tap(finder.first);
        await tester.pump(const Duration(milliseconds: 500));
      }

      Future<void> capture(String name) async {
        await tester.pump(const Duration(milliseconds: 450));
        await binding.takeScreenshot(name);
      }

      await waitFor(find.byType(HomePage));

      // ==================== D01: 进入资产页并切换「构成」，核验 Top 6 + 其他 (4项) 彩色环形图 ====================
      await tap(find.text('资产'));
      await waitFor(find.byType(AccountsPage));
      await waitFor(find.byType(BeeAssetSummary));
      await waitFor(find.text('367,650'));
      expect(find.textContaining('2 个账户不计入总资产'), findsOneWidget);

      final chartTabs = find.byType(BeeCompactTabs<AssetTrendView>);
      await tap(find.descendant(of: chartTabs, matching: find.text('构成')));
      await waitFor(keyed('asset-composition-donut'));
      expect(find.byType(BeeAssetComposition), findsOneWidget);

      // 精确 7 行图例（Top 6 + 其他 (4项)），严格按金额降序排列
      const expectedTypeRows = <(String, String)>[
        ('车辆', '34.8%'),
        ('公积金/社保', '18.6%'),
        ('银行卡', '18.1%'),
        ('投资理财', '15.8%'),
        ('保险', '6.5%'),
        ('应收款', '2.2%'),
        ('其他 (4项)', '4.0%'),
      ];
      for (var i = 0; i < expectedTypeRows.length; i++) {
        final row = keyed('asset-composition-legend-$i');
        expect(row, findsOneWidget);
        expect(
          find.descendant(of: row, matching: find.text(expectedTypeRows[i].$1)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row, matching: find.text(expectedTypeRows[i].$2)),
          findsOneWidget,
        );
      }
      expect(keyed('asset-composition-legend-7'), findsNothing);

      final center = keyed('asset-composition-center');
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('¥367,650')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await capture('01-donut-by-type-light');
      pass(
        'D01',
        '资产页「构成」彩色环形图渲染精确 7 行图例（Top 6 + 其他 (4项)），按金额降序从车辆 34.8% 排列，中心展示正余额资产 ¥367,650 且排除 2 个不计入账户',
      );

      // ==================== D02: 点击「车辆」图例行联动中心信息，再次点击取消选中 ====================
      await tester.tap(keyed('asset-composition-legend-0'));
      await tester.pump(const Duration(milliseconds: 300));
      await waitFor(
        find.descendant(of: center, matching: find.text('¥128,000')),
      );
      expect(
        find.descendant(of: center, matching: find.text('车辆')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('34.8%')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await capture('02-donut-selected-slice');

      // 再次点击同一行取消选中，恢复正余额资产总额
      await tester.tap(keyed('asset-composition-legend-0'));
      await tester.pump(const Duration(milliseconds: 300));
      await waitFor(
        find.descendant(of: center, matching: find.text('正余额资产')),
      );
      expect(
        find.descendant(of: center, matching: find.text('¥367,650')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      pass(
        'D02',
        '点击「车辆」图例行后环形图中心切换为 车辆 / ¥128,000 / 34.8%，再次点击精准恢复 正余额资产 / ¥367,650',
      );

      // ==================== D03: 切换「按分组」核验 3 大分组聚合与选中联动，再切回「按类型」 ====================
      await tap(keyed('asset-composition-dim-group'));
      await waitFor(
        find.descendant(of: center, matching: find.text('3 大分组')),
      );
      const expectedGroupRows = <(String, String)>[
        ('投资与储蓄', '41.0%'),
        ('固定与应收', '37.0%'),
        ('日常资金', '22.0%'),
      ];
      for (var i = 0; i < expectedGroupRows.length; i++) {
        final row = keyed('asset-composition-legend-$i');
        expect(row, findsOneWidget);
        expect(
          find.descendant(
            of: row,
            matching: find.text(expectedGroupRows[i].$1),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.text(expectedGroupRows[i].$2),
          ),
          findsOneWidget,
        );
      }
      expect(keyed('asset-composition-legend-3'), findsNothing);
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('¥367,650')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await capture('03-donut-by-group-light');

      // 分组模式下点击「投资与储蓄」核验选中联动
      await tap(keyed('asset-composition-legend-0'));
      await waitFor(
        find.descendant(of: center, matching: find.text('¥150,600')),
      );
      expect(
        find.descendant(of: center, matching: find.text('投资与储蓄')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('41.0%')),
        findsOneWidget,
      );

      // 切回「按类型」核验选中状态自动重置且恢复 7 行
      await tap(keyed('asset-composition-dim-type'));
      await waitFor(keyed('asset-composition-legend-6'));
      expect(
        find.descendant(of: center, matching: find.text('正余额资产')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: center, matching: find.text('¥367,650')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      pass(
        'D03',
        '切换「按分组」后展示 投资与储蓄 (41.0%) / 固定与应收 (37.0%) / 日常资金 (22.0%) 与中心「3 大分组」，分组选中 ¥150,600 联动有效且切回「按类型」正常重置',
      );

      // ==================== D04: 点击净资产卡片隐私眼睛按钮，核验金额脱敏与恢复 ====================
      await tap(find.byTooltip('隐藏金额'));
      await waitFor(find.descendant(of: center, matching: find.text('••••')));
      expect(container.read(hideAmountsProvider), isTrue);
      expect(find.textContaining('367,650', findRichText: true), findsNothing);
      expect(find.textContaining('36.77', findRichText: true), findsNothing);
      expect(find.textContaining('128,000', findRichText: true), findsNothing);
      expect(
        find.descendant(
          of: keyed('asset-composition-legend-0'),
          matching: find.text('34.8%'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await capture('04-donut-privacy-hidden');

      await tap(find.byTooltip('显示金额'));
      await waitFor(
        find.descendant(of: center, matching: find.text('¥367,650')),
      );
      expect(container.read(hideAmountsProvider), isFalse);
      expect(tester.takeException(), isNull);
      pass(
        'D04',
        '隐私模式开启后环形图中心与净资产卡片金额均脱敏为 ••••，页面无 367,650 / 36.77 / 128,000 泄漏，百分比保持可读且再次点击准确恢复',
      );

      // ==================== D05: 深色模式切换核验 ====================
      container.read(themeModeProvider.notifier).state = ThemeMode.dark;
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (Theme.of(tester.element(find.byType(BeeAssetComposition)))
                .brightness ==
            Brightness.dark) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        Theme.of(tester.element(find.byType(BeeAssetComposition))).brightness,
        Brightness.dark,
      );
      expect(keyed('asset-composition-donut'), findsOneWidget);
      expect(keyed('asset-composition-legend-6'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture('05-donut-dark-mode');

      container.read(themeModeProvider.notifier).state = ThemeMode.light;
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (Theme.of(tester.element(find.byType(BeeAssetComposition)))
                .brightness ==
            Brightness.light) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        Theme.of(tester.element(find.byType(BeeAssetComposition))).brightness,
        Brightness.light,
      );
      expect(tester.takeException(), isNull);
      pass(
        'D05',
        '深色模式下环形图、中心数字与 7 行图例渲染清晰零异常，切回浅色模式恢复正常',
      );

      // ==================== D06: 切换「趋势」核验跨月曲线，再切回「构成」供人工验收 ====================
      await tap(find.descendant(of: chartTabs, matching: find.text('趋势')));
      await waitFor(find.byType(BeeAssetTrendPreview));
      expect(tester.takeException(), isNull);

      await tap(find.descendant(of: chartTabs, matching: find.text('构成')));
      await waitFor(keyed('asset-composition-donut'));
      expect(prefs.getString('assetTrendView'), 'composition');
      expect(tester.takeException(), isNull);
      pass(
        'D06',
        '「趋势」跨月净值曲线平滑渲染无异常，切回「构成」并持久化 assetTrendView=composition 便于人工验收',
      );

      // 5. 写入验收报告与最终持久化账户清单
      final personalLedger = (await repo.getLedgerById(personalLedgerId))!;
      final finalAccounts = await repo.getAllAccounts();
      final finalBalances = await repo.getAccountBalancesBatch();
      final finalBreakdown = await repo.getNetWorthBreakdown();
      expect(finalAccounts.length, 15);
      expect(finalBreakdown.totalAssets, closeTo(367650, 1e-6));
      expect(finalBreakdown.totalLiabilities, closeTo(-486680, 1e-6));
      expect(finalBreakdown.netWorth, closeTo(-119030, 1e-6));

      binding.reportData!.addAll({
        'ledger_sync_id': personalLedger.syncId,
        'normal_ui_markers': ['QA 个人账本'],
        'final_accounts': finalAccounts
            .map((a) => {
                  'sync_id': a.syncId,
                  'name': a.name,
                  'type': a.type,
                  'currency': a.currency,
                  'initial_balance': a.initialBalance,
                  'exclude_from_total': a.excludeFromTotal ? 1 : 0,
                  'balance': finalBalances[a.id] ?? a.initialBalance,
                })
            .toList(),
        'final_net_worth_check': {
          'assets': finalBreakdown.totalAssets,
          'liabilities': finalBreakdown.totalLiabilities,
          'net_worth': finalBreakdown.netWorth,
        },
      });
      await prefs.setString('qa_run_id', runId);
      await prefs.setInt('current_ledger_id', personalLedgerId);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
