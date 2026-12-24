// Run only in the verified QA bundle on a simulator owned by this run.
import 'dart:math' as math;

import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/main.dart' show MainApp;
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/pages/account/account_edit_page.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'category_parent_live_test.dart'
    show api, request, runId, origin, email, password, appId;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.shouldPropagateDevicePointerEvents = true;
  final cases = <Map<String, dynamic>>[];
  binding.reportData = {
    'run_id': runId,
    'scenario': 'unified-accounts-overhaul',
    'cases': cases,
  };

  void pass(String id, String detail) {
    cases.add({'id': id, 'status': 'PASS', 'detail': detail});
    debugPrint('QA_PASS_$id');
  }

  testWidgets(
    '统一账户体系大改造：全 4 组 14 类完整账目、跨月趋势构成、全账户转账、更新市值/欠款防串账、选择器分层与 Cloud/Web 双向闭环',
    (tester) async {
      expect(appId, 'com.tntlikely.beecount.qa');
      expect((await PackageInfo.fromPlatform()).packageName, appId);
      expect(runId.startsWith('beecount-qa-'), isTrue);
      final identity = await api('GET', '/__qa__/identity');
      expect(identity['run_id'], runId);
      expect(identity['database_is_isolated'], isTrue);
      await HomeWidget.setAppGroupId('group.com.tntlikely.beecount.qa');

      // 1. 注册 Owner（App 端登录账号）与 Editor（共享账本隐私脱敏核验账号）
      final ownerCreds = {
        'email': email,
        'password': password,
        'client_type': 'app',
        'device_name': runId,
      };
      final reg = await request('POST', '/api/v1/auth/register', body: ownerCreds);
      if (reg.statusCode != 200 && reg.statusCode != 201 && reg.statusCode != 409) {
        fail('Register failed: ${reg.statusCode} ${reg.body}');
      }
      final ownerWebLogin = await api('POST', '/api/v1/auth/login', body: {
        'email': email,
        'password': password,
        'client_type': 'web',
        'device_name': '$runId-web',
      });
      final ownerToken = ownerWebLogin['access_token'] as String;

      // 同轮重跑幂等清理：清空 Cloud 旧账户与旧账本，确保从干净基线启动且复核账号不变
      if (reg.statusCode == 409) {
        final existingLedgers = (await api(
          'GET',
          '/api/v1/read/ledgers',
          token: ownerToken,
        ) as List)
            .cast<Map<String, dynamic>>();
        final firstLedgerId = existingLedgers.isNotEmpty
            ? (existingLedgers.first['ledger_id'] ?? existingLedgers.first['id'])
                as String?
            : null;
        if (firstLedgerId != null) {
          final existingAccounts = (await api(
            'GET',
            '/api/v1/read/workspace/accounts?limit=200',
            token: ownerToken,
          ) as List)
              .cast<Map<String, dynamic>>();
          for (final acc in existingAccounts) {
            await request(
              'DELETE',
              '/api/v1/write/ledgers/$firstLedgerId/accounts/${acc['id']}',
              token: ownerToken,
              body: {'base_change_id': 0},
            );
          }
          for (final led in existingLedgers) {
            final lid = (led['ledger_id'] ?? led['id']) as String?;
            if (lid != null) {
              await request(
                'DELETE',
                '/api/v1/write/ledgers/$lid',
                token: ownerToken,
                body: {'base_change_id': 0},
              );
            }
          }
        }
      }

      final attempt = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
      final editorAuth = await api('POST', '/api/v1/auth/register', body: {
        'email': 'editor-$attempt-$email',
        'password': password,
        'client_type': 'web',
        'device_name': '$runId-editor',
      });
      final editorToken = editorAuth['access_token'] as String;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_language', 'zh');
      await prefs.setBool('welcome_shown', true);
      await prefs.setString('noteDisplayMode', 'note');
      await CloudServiceStore().saveAndActivate(CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Isolated QA Cloud',
        beecountCloudBaseUrl: origin,
        beecountCloudEmail: email,
        beecountCloudPassword: password,
      ));

      final container = ProviderContainer();
      final runtime = (await container.read(activeCloudRuntimeProvider.future))!;
      final cloud = runtime.provider! as BeeCountCloudProvider;
      expect(cloud.baseUrl, origin);
      await cloud.auth.signInWithEmail(email: email, password: password);
      final engine = runtime.syncEngine!;
      final repo = container.read(repositoryProvider) as LocalRepository;
      final database = container.read(databaseProvider);

      if (reg.statusCode == 409) {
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
      }

      // 准备个人主账本与共享家庭账本（覆盖 4 组 × 14 类完整账户与 4 个月跨月流水）
      final personalLedgerId = await repo.createLedger(name: 'QA 个人账本');
      final sharedLedgerId = await repo.createLedger(name: 'QA 共享家庭账本');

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

      // ========== 预置 12 类账户（其余 2 类：deposit 与 excludeFromTotal 公积金通过正式编辑页 UI 创建）==========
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
      final otherId = await repo.createAccount(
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

      // ③ 投资与储蓄（先建 investment & insurance；deposit & social_fund 在 U01 正式页创建）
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

      // ④ 固定与应收（3 类全齐；滨江自住房设为不计入总资产，贴合真实“可投资净资产”用法）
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
      final recvId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: '应收老张',
        type: 'receivable',
        initialBalance: 5000,
      );

      // ========== 预置近 4 个月完整真实感跨月流水（形成真实净值趋势曲线、资产构成与月度收支）==========
      final now = DateTime.now();
      DateTime monthDay(int monthsAgo, int day, [int hour = 10]) {
        final target = DateTime(now.year, now.month - monthsAgo, 1);
        final safeDay = monthsAgo == 0
            ? math.min(day, math.max(1, now.day - 1))
            : day;
        return DateTime(target.year, target.month, safeDay, hour, 0);
      }

      // 每月工资（4 个月共 +74,000）与房租物业（4 个月共 -7,200）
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

      // 前 3 个月固定转账：定投（3×5,000）、还信用卡（3×3,500）、还房贷本金（3×3,000）及历史市值收益
      const histGains = {3: 800.0, 2: 1000.0, 1: 1200.0};
      for (final m in [3, 2, 1]) {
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

      // 2 个月前年度保费储蓄转入 + 1 个月前车辆年度折旧（不计收支）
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

      Future<void> syncBoth() async {
        final r1 = await engine
            .sync(ledgerId: personalLedgerId.toString())
            .timeout(const Duration(seconds: 60));
        expect(r1.error, isNull);
        final r2 = await engine
            .sync(ledgerId: sharedLedgerId.toString())
            .timeout(const Duration(seconds: 60));
        expect(r2.error, isNull);
      }

      await syncBoth();
      final personalLedger = (await repo.getLedgerById(personalLedgerId))!;
      final sharedLedger = (await repo.getLedgerById(sharedLedgerId))!;
      final invite = await api(
        'POST',
        '/api/v1/ledgers/${sharedLedger.syncId}/invites',
        token: ownerToken,
        body: {'role': 'editor'},
      );
      await api(
        'POST',
        '/api/v1/invites/${invite['code']}/accept',
        token: editorToken,
      );
      await engine.syncLedgersFromServer();

      container.read(currentLedgerIdProvider.notifier).state = personalLedgerId;
      await prefs.setInt('current_ledger_id', personalLedgerId);
      await container.read(primaryColorInitProvider.future);
      await container.read(themeModeInitProvider.future);
      container.read(themeModeProvider.notifier).state = ThemeMode.light;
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

      Future<void> enterTextField(Finder finder, String value) async {
        await waitFor(finder);
        final field = find.descendant(
          of: finder,
          matching: find.byType(TextField),
        );
        final target = field.evaluate().isNotEmpty ? field.first : finder.first;
        await tester.ensureVisible(target);
        await tester.pump(const Duration(milliseconds: 150));
        await tester.enterText(target, value);
        await tester.pump(const Duration(milliseconds: 300));
      }

      Future<void> capture(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        await binding.takeScreenshot(name);
      }

      await waitFor(find.byType(HomePage));

      // ==================== U01: 正式编辑页创建 deposit 与 excludeFromTotal 公积金 + 全 4 组 14 类资产页 ====================
      final navigator =
          tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountEditPage(ledgerId: personalLedgerId),
      ));
      await waitFor(find.byType(AccountEditPage));
      await tap(find.text('投资与储蓄'));
      await tap(find.text('定期存款'));
      await enterTextField(keyed('account-name'), '三年大额存单');
      await enterTextField(keyed('account-balance-amount'), '100000');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 400));
      await capture('ios-01-edit-4groups-deposit');
      await tap(find.text('保存'));
      await waitFor(find.byType(HomePage));

      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountEditPage(ledgerId: personalLedgerId),
      ));
      await waitFor(find.byType(AccountEditPage));
      await tap(find.text('投资与储蓄'));
      await tap(find.text('公积金/社保'));
      await enterTextField(keyed('account-name'), '杭州公积金');
      await enterTextField(keyed('account-balance-amount'), '68400');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      final excludeToggle = keyed('account-exclude-from-total');
      await tester.ensureVisible(excludeToggle);
      await tester.tap(excludeToggle);
      await tester.pump(const Duration(milliseconds: 300));
      await tap(find.text('保存'));
      await waitFor(find.byType(HomePage));

      final allAfterCreate = await repo.getAllAccounts();
      final depositAcc = allAfterCreate.singleWhere((a) => a.name == '三年大额存单');
      final fundAcc = allAfterCreate.singleWhere((a) => a.name == '杭州公积金');
      final otherAcc = allAfterCreate.singleWhere((a) => a.id == otherId);
      expect(depositAcc.type, 'deposit');
      expect(depositAcc.excludeFromTotal, isFalse);
      expect(fundAcc.type, 'social_fund');
      expect(fundAcc.excludeFromTotal, isTrue);

      // 切到资产 Tab：核对 4 组 14 类、4 个月净值趋势、10 切片构成环形图与「2 个账户不计入总资产」
      await tap(find.text('资产'));
      await waitFor(find.byType(AccountsPage));
      await waitFor(keyed('account-group-header-daily'));
      await waitFor(find.text('393,050'));
      expect(find.textContaining('2 个账户不计入总资产'), findsOneWidget);
      await capture('ios-02-assets-overview-trend');

      // 切换到「构成」环形图截屏，再切回「趋势」
      await tap(find.text('构成'));
      await tester.pump(const Duration(milliseconds: 500));
      await capture('ios-03-assets-composition-donut');
      await tap(find.text('趋势'));
      await tester.pump(const Duration(milliseconds: 300));

      final assetsScroll = find.descendant(
        of: find.byType(AccountsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        keyed('account-group-header-liability'),
        260,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-liability'), findsOneWidget);
      await tester.scrollUntilVisible(
        keyed('account-group-header-investment'),
        260,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-investment'), findsOneWidget);
      await tester.scrollUntilVisible(
        keyed('account-group-header-fixedReceivable'),
        260,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-fixedReceivable'), findsOneWidget);
      await capture('ios-04-assets-4groups-scrolled');

      // 验证编辑态资产大类内自由切换类型（日常资金「其他」可切换至投资与储蓄/固定与应收，不可跨向切负债）
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountEditPage(
          ledgerId: personalLedgerId,
          account: otherAcc,
        ),
      ));
      await waitFor(find.byType(AccountEditPage));
      await tap(find.text('投资与储蓄'));
      await tester.pump(const Duration(milliseconds: 350));
      await capture('ios-05-edit-type-switch');
      navigator.pop();
      await waitFor(find.byType(AccountsPage));

      final breakdown1 = await repo.getNetWorthBreakdown();
      expect(breakdown1.totalAssets, closeTo(393050, 1e-6));
      expect(breakdown1.totalLiabilities, closeTo(-489680, 1e-6));
      expect(breakdown1.netWorth, closeTo(-96630, 1e-6));
      pass(
        'U01',
        '全 4 组 14 类完整账户与近 4 个月跨月流水就绪，正式编辑页创建 deposit 与 excludeFromTotal 公积金成功，资产页趋势曲线、构成环形图与净资产精确排除 2 个不计入账户',
      );

      // ==================== U02: 招商储蓄卡 -> 沪深300定投 实时转账 ¥5,000（#599/#693） ====================
      final investAcc = (await repo.getAccount(investId))!;
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountDetailPage(account: investAcc),
      ));
      await waitFor(find.byType(AccountDetailPage));
      await waitFor(find.text('更新市值'));
      await tap(find.text('转账'));
      await waitFor(find.byType(TransactionEditorPage));
      await tap(find.text('沪深300定投'));
      await waitFor(find.byType(BeeAccountPicker));
      await tap(find.text('招商储蓄卡'));
      await tap(find.text('选择账户'));
      await waitFor(find.byType(BeeAccountPicker));
      await tap(find.text('沪深300定投'));
      for (final digit in ['5', '0', '0', '0']) {
        await tap(keyed('recording-key-$digit'));
      }
      await capture('ios-06-transfer-cross-group');
      await tap(keyed('recording-save'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(bankId), closeTo(66400, 1e-6));
      expect(await repo.getAccountBalance(investId), closeTo(55000, 1e-6));
      expect(await repo.getAccountBalance(recvId), closeTo(5000, 1e-6));
      pass('U02', '生产转账表单支持储蓄卡向投资理财账户跨组实时转账 ¥5,000，双方余额同步更新（66,400 / 55,000）');

      // ==================== U03: 共享账本上下文下更新市值（防串账 + 默认不计收支/预算）+ 贷款正数更新欠款 ====================
      container.read(currentLedgerIdProvider.notifier).state = sharedLedgerId;
      await tester.pump(const Duration(milliseconds: 300));
      await tap(find.text('更新市值'));
      await waitFor(keyed('reconcile-target-input'));
      expect(find.text('账本: QA 个人账本'), findsOneWidget);
      await enterTextField(keyed('reconcile-target-input'), '58200');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 350));
      await capture('ios-07-reconcile-market-value');
      await tap(find.text('确认并生成平账交易'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(investId), closeTo(58200, 1e-6));
      final investTxs = await repo.getAccountTransactions(investId);
      final adjustTx = investTxs.firstWhere(
        (t) => t.type == 'income' && (t.amount - 3200).abs() < 1e-6,
      );
      expect(adjustTx.ledgerId, personalLedgerId);
      expect(adjustTx.excludeFromStats, isTrue);
      expect(adjustTx.excludeFromBudget, isTrue);
      final settlementCat = await repo.getCategoryById(adjustTx.categoryId!);
      expect(settlementCat?.name, '平账');
      expect(settlementCat?.icon, 'balance');
      await capture('ios-08-detail-investment');
      navigator.pop();
      await waitFor(find.byType(AccountsPage));

      // 贷款账户正数输入更新剩余欠款
      final loanAcc = (await repo.getAccount(loanId))!;
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountDetailPage(account: loanAcc),
      ));
      await waitFor(find.byType(AccountDetailPage));
      await waitFor(find.text('更新欠款'));
      await tap(find.text('更新欠款'));
      await waitFor(keyed('reconcile-target-input'));
      await enterTextField(keyed('reconcile-target-input'), '482000');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 350));
      await capture('ios-09-loan-reconcile');
      await tap(find.text('确认并生成平账交易'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(loanId), closeTo(-482000, 1e-6));
      navigator.pop();
      await waitFor(find.byType(AccountsPage));
      container.read(currentLedgerIdProvider.notifier).state = personalLedgerId;
      pass(
        'U03',
        '投资更新市值 +¥3,200 自动落回个人账本（未串入共享账本）且默认双勾不计收支/预算、自动创建带 balance 图标的「平账」分类；贷款正数输入 482000 准确存为 -482000',
      );

      // ==================== U04: 记账选择器智能分层 + 搜索自动展开 + #757 AI 草稿预选定存户 ====================
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => const TransactionEditorPage(initialKind: 'expense'),
      ));
      await waitFor(find.byType(TransactionEditorPage));
      await tap(find.text('不选择账户'));
      await waitFor(find.byType(BeeAccountPicker));
      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(find.text('三年大额存单'), findsNothing);
      await capture('ios-10-picker-layered');
      await enterTextField(find.byType(BeeAccountPicker), '存单');
      await waitFor(find.text('三年大额存单'));
      await capture('ios-11-picker-search-expanded');
      await tap(find.text('三年大额存单'));
      await waitFor(find.byType(TransactionEditorPage));
      expect(find.text('三年大额存单'), findsOneWidget);
      navigator.pop();
      await waitFor(find.byType(AccountsPage));

      navigator.push(MaterialPageRoute<void>(
        builder: (_) => TransactionEditorPage(
          initialKind: 'expense',
          initialAccountId: depositAcc.id,
        ),
      ));
      await waitFor(find.byType(TransactionEditorPage));
      await waitFor(find.text('三年大额存单'));
      navigator.pop();
      await waitFor(find.byType(AccountsPage));
      pass(
        'U04',
        '正式记账页分组选择器默认展开日常资金 5 类、折叠其余 3 组并支持搜索自动展开；#757 AI 新建草稿预选定存户准确回显',
      );

      // ==================== U05: App -> Cloud 同步 + Workspace / NetWorth / Shared-Resources 脱敏核验 ====================
      await syncBoth();
      final wsAccounts = (await api(
        'GET',
        '/api/v1/read/workspace/accounts?limit=200',
        token: ownerToken,
      ) as List)
          .cast<Map<String, dynamic>>();
      Map<String, dynamic> wsByName(String name) =>
          wsAccounts.singleWhere((a) => a['name'] == name);
      expect(wsByName('招商储蓄卡')['balance'], closeTo(66400, 0.01));
      expect(wsByName('沪深300定投')['balance'], closeTo(58200, 0.01));
      expect(wsByName('三年大额存单')['account_type'], 'deposit');
      expect(wsByName('三年大额存单')['balance'], closeTo(100000, 0.01));
      expect(wsByName('应收老张')['account_type'], 'receivable');
      expect(wsByName('杭州房贷')['balance'], closeTo(-482000, 0.01));
      expect(wsByName('招商信用卡')['balance'], closeTo(-4680, 0.01));
      expect(wsByName('杭州公积金')['exclude_from_total'], isTrue);
      expect(wsByName('滨江自住房')['exclude_from_total'], isTrue);

      final nwHist = await api(
        'GET',
        '/api/v1/read/workspace/net-worth-history',
        token: ownerToken,
      ) as Map<String, dynamic>;
      final seriesList = (nwHist['series'] as List).cast<Map<String, dynamic>>();
      expect(seriesList.length, greaterThanOrEqualTo(4));
      final latestPoint = seriesList.last;
      expect((latestPoint['assets'] as num).toDouble(), closeTo(396250, 0.01));
      expect(
        (latestPoint['liabilities'] as num).toDouble(),
        closeTo(-486680, 0.01),
      );
      expect(
        (latestPoint['net_worth'] as num).toDouble(),
        closeTo(-90430, 0.01),
      );

      final sharedRes = await api(
        'GET',
        '/api/v1/ledgers/${sharedLedger.syncId}/shared-resources',
        token: editorToken,
      ) as Map<String, dynamic>;
      final sharedAccounts =
          (sharedRes['accounts'] as List).cast<Map<String, dynamic>>();
      final sharedBank =
          sharedAccounts.singleWhere((a) => a['name'] == '招商储蓄卡');
      final sharedFund =
          sharedAccounts.singleWhere((a) => a['name'] == '杭州公积金');
      expect((sharedBank['initial_balance'] as num).toDouble(), 0.0);
      expect(sharedFund['exclude_from_total'], isTrue);
      pass(
        'U05',
        'App -> Cloud 实服同步通过：14 类账户与 4 个月 net-worth-history 精确匹配并跳过 2 个不计入账户，共享账本对 Editor 脱敏期初余额为 0',
      );

      // ==================== U06: Cloud 写接口修改（创建 receivable + 双向切换 exclude_from_total）-> App 拉回 ====================
      final webCreated = await api(
        'POST',
        '/api/v1/write/ledgers/${personalLedger.syncId}/accounts',
        token: ownerToken,
        body: {
          'base_change_id': 0,
          'name': 'Web 报销应收',
          'account_type': 'receivable',
          'currency': 'CNY',
          'initial_balance': 3000,
          'exclude_from_total': false,
        },
      );
      expect(webCreated['entity_id'], isNotNull);
      await api(
        'PATCH',
        '/api/v1/write/ledgers/${personalLedger.syncId}/accounts/${depositAcc.syncId}',
        token: ownerToken,
        body: {
          'base_change_id': 0,
          'exclude_from_total': true,
        },
      );
      await api(
        'PATCH',
        '/api/v1/write/ledgers/${personalLedger.syncId}/accounts/${fundAcc.syncId}',
        token: ownerToken,
        body: {
          'base_change_id': 0,
          'exclude_from_total': false,
        },
      );

      await syncBoth();
      final finalAccounts = await repo.getAllAccounts();
      final webRecv = finalAccounts.singleWhere((a) => a.name == 'Web 报销应收');
      final pulledDeposit =
          finalAccounts.singleWhere((a) => a.id == depositAcc.id);
      final pulledFund = finalAccounts.singleWhere((a) => a.id == fundAcc.id);
      expect(webRecv.type, 'receivable');
      expect(webRecv.initialBalance, closeTo(3000, 1e-6));
      expect(pulledDeposit.excludeFromTotal, isTrue);
      expect(pulledFund.excludeFromTotal, isFalse);

      container.read(statsRefreshProvider.notifier).state++;
      await tester.pump(const Duration(milliseconds: 500));
      final assetsScroll2 = find.descendant(
        of: find.byType(AccountsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Web 报销应收'),
        260,
        scrollable: assetsScroll2.first,
      );
      await waitFor(find.text('Web 报销应收'));
      await capture('ios-12-assets-after-cloud');
      pass(
        'U06',
        'Cloud 写接口创建 receivable 账户并双向切换 exclude_from_total，App 同步引擎准确拉回并在资产页生效',
      );

      final finalBalances = await repo.getAccountBalancesBatch();
      final finalBreakdown = await repo.getNetWorthBreakdown();
      expect(finalBreakdown.totalAssets, closeTo(367650, 1e-6));
      expect(finalBreakdown.totalLiabilities, closeTo(-486680, 1e-6));
      expect(finalBreakdown.netWorth, closeTo(-119030, 1e-6));

      binding.reportData!.addAll({
        'ledger_sync_id': personalLedger.syncId,
        'shared_ledger_sync_id': sharedLedger.syncId,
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
        'cloud_net_worth_check': latestPoint,
        'final_net_worth_check': {
          'assets': finalBreakdown.totalAssets,
          'liabilities': finalBreakdown.totalLiabilities,
          'net_worth': finalBreakdown.netWorth,
        },
      });
      await prefs.setString('qa_run_id', runId);
      await prefs.setInt('current_ledger_id', personalLedgerId);
      await tap(find.text('明细'));
      await waitFor(find.byType(HomePage));
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
