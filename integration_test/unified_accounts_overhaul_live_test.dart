// Run only in the verified QA bundle on a simulator owned by this run.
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
    '统一账户体系大改造：4组14类、全账户转账、更新市值防串账、选择器分层与 Cloud/Web 双向闭环',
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

      // 同轮失败重试幂等清理：若上次半途中断在 Cloud 留有旧账户/账本，先通过生产写 API 清空，
      // 保证本轮从干净基线启动且复核账号仍为 credentials.json 的 email。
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

      // 若本次是同一隔离模拟器上的失败重试，先清空本地残留的半成品 QA 表数据，确保从干净基线启动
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

      // 准备个人主账本与一个本人创建的共享家庭账本（验证更新市值防串账 + 共享账本脱敏）
      final personalLedgerId = await repo.createLedger(name: 'QA 个人账本');
      final sharedLedgerId = await repo.createLedger(name: 'QA 共享家庭账本');
      await repo.createCategory(name: '餐饮', kind: 'expense', icon: 'restaurant');
      await repo.createCategory(name: '转账', kind: 'transfer', icon: 'swap_horiz');

      // 预置日常资金、投资、应收、贷款四个基础账户，另两个（定存、不计入公积金）通过正式编辑页 UI 创建
      final bankId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: 'QA 招商储蓄卡',
        type: 'bank_card',
        initialBalance: 50000,
      );
      final investId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: 'QA 沪深300定投',
        type: 'investment',
        initialBalance: 50000,
      );
      final recvId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: 'QA 应收老张',
        type: 'receivable',
        initialBalance: 5000,
      );
      final loanId = await repo.createAccount(
        ledgerId: personalLedgerId,
        name: 'QA 杭州房贷',
        type: 'loan',
        initialBalance: -485000,
      );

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
      // 将 QA 共享家庭账本分享给 Editor，并同步回本地更新 isShared=true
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
        await tester.pump(const Duration(milliseconds: 350));
        await binding.takeScreenshot(name);
      }

      await waitFor(find.byType(HomePage));

      // ==================== U01: 通过正式编辑页创建 deposit 与 excludeFromTotal 公积金 ====================
      final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountEditPage(ledgerId: personalLedgerId),
      ));
      await waitFor(find.byType(AccountEditPage));
      await tap(find.text('投资与储蓄'));
      await tap(find.text('定期存款'));
      await enterTextField(keyed('account-name'), 'QA 三年定存');
      await enterTextField(keyed('account-balance-amount'), '100000');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 400));
      await capture('01-app-edit-4groups-deposit');
      await tap(find.text('保存'));
      await waitFor(find.byType(HomePage));

      // 再建一个开启「不计入总资产」的公积金账户
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountEditPage(ledgerId: personalLedgerId),
      ));
      await waitFor(find.byType(AccountEditPage));
      await tap(find.text('投资与储蓄'));
      await tap(find.text('公积金/社保'));
      await enterTextField(keyed('account-name'), 'QA 公积金不计入');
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
      final depositAcc = allAfterCreate.singleWhere((a) => a.name == 'QA 三年定存');
      final fundAcc = allAfterCreate.singleWhere((a) => a.name == 'QA 公积金不计入');
      expect(depositAcc.type, 'deposit');
      expect(depositAcc.excludeFromTotal, isFalse);
      expect(fundAcc.type, 'social_fund');
      expect(fundAcc.excludeFromTotal, isTrue);

      // 切到资产 Tab 校验 4 大分组、不计入徽标与净资产排除统计
      await tap(find.text('资产'));
      await waitFor(find.byType(AccountsPage));
      await waitFor(keyed('account-group-header-daily'));
      await waitFor(find.text('205,000'));
      expect(find.textContaining('1 个账户不计入总资产'), findsOneWidget);
      await capture('02-app-assets-4groups');
      final assetsScroll = find.descendant(
        of: find.byType(AccountsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        keyed('account-group-header-liability'),
        240,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-liability'), findsOneWidget);
      await tester.scrollUntilVisible(
        keyed('account-group-header-investment'),
        240,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-investment'), findsOneWidget);
      await tester.scrollUntilVisible(
        keyed('account-group-header-fixedReceivable'),
        240,
        scrollable: assetsScroll.first,
      );
      expect(keyed('account-group-header-fixedReceivable'), findsOneWidget);
      await capture('02b-app-assets-4groups-scrolled');
      final breakdown1 = await repo.getNetWorthBreakdown();
      expect(breakdown1.totalAssets, closeTo(205000, 1e-6));
      expect(breakdown1.totalLiabilities, closeTo(-485000, 1e-6));
      expect(breakdown1.netWorth, closeTo(-280000, 1e-6));
      pass('U01', '正式账户编辑页创建 deposit 与 excludeFromTotal 公积金成功，资产页按 4 分组展示且净资产准确排除不计入账户');

      // ==================== U02: 银行卡 -> 投资账户转账（全账户流水互通，#599/#693） ====================
      final investAcc = (await repo.getAccount(investId))!;
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => AccountDetailPage(account: investAcc),
      ));
      await waitFor(find.byType(AccountDetailPage));
      await waitFor(find.text('更新市值'));
      await tap(find.text('转账'));
      await waitFor(find.byType(TransactionEditorPage));
      // 此时 TransferForm 已自动选中转出=投资户；为模拟「招商储蓄卡 -> 沪深300定投」，点转出选招商储蓄卡、点转入选投资户
      await tap(find.text('QA 沪深300定投'));
      await waitFor(find.byType(BeeAccountPicker));
      await tap(find.text('QA 招商储蓄卡'));
      await tap(find.text('选择账户'));
      await waitFor(find.byType(BeeAccountPicker));
      await tap(find.text('QA 沪深300定投'));
      for (final digit in ['5', '0', '0', '0']) {
        await tap(keyed('recording-key-$digit'));
      }
      await tap(keyed('recording-save'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(bankId), closeTo(45000, 1e-6));
      expect(await repo.getAccountBalance(investId), closeTo(55000, 1e-6));
      expect(await repo.getAccountBalance(recvId), closeTo(5000, 1e-6));
      pass('U02', '生产转账表单支持储蓄卡向投资理财账户实时转账 ¥5,000，双方余额同步更新');

      // ==================== U03: 共享账本上下文下更新市值（防串账 + 默认不计收支/预算）+ 贷款正数更新欠款 ====================
      // 故意把当前活跃账本切到「QA 共享家庭账本」，验证更新市值默认落回「QA 个人账本」
      container.read(currentLedgerIdProvider.notifier).state = sharedLedgerId;
      await tester.pump(const Duration(milliseconds: 300));
      await tap(find.text('更新市值'));
      await waitFor(keyed('reconcile-target-input'));
      expect(find.text('账本: QA 个人账本'), findsOneWidget);
      await enterTextField(keyed('reconcile-target-input'), '58200');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 350));
      await capture('03-app-reconcile-market-value');
      await tap(find.text('确认并生成平账交易'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(investId), closeTo(58200, 1e-6));
      final investTxs = await repo.getAccountTransactions(investId);
      final adjustTx = investTxs.firstWhere((t) => t.type == 'income');
      expect(adjustTx.ledgerId, personalLedgerId);
      expect(adjustTx.excludeFromStats, isTrue);
      expect(adjustTx.excludeFromBudget, isTrue);
      expect(adjustTx.amount, closeTo(3200, 1e-6));
      final settlementCat = await repo.getCategoryById(adjustTx.categoryId!);
      expect(settlementCat?.icon, 'balance');
      await capture('04-app-detail-investment');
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
      await tester.pump(const Duration(milliseconds: 300));
      await tap(find.text('确认并生成平账交易'));
      await waitFor(find.byType(AccountDetailPage));
      expect(await repo.getAccountBalance(loanId), closeTo(-482000, 1e-6));
      navigator.pop();
      await waitFor(find.byType(AccountsPage));
      container.read(currentLedgerIdProvider.notifier).state = personalLedgerId;
      pass('U03', '投资更新市值 +¥3,200 自动落回个人账本（未串入共享账本）且默认双勾不计收支/预算、平账分类带 balance 图标；贷款正数输入 482000 准确存为 -482000');

      // ==================== U04: 记账选择器智能分层 + #757 AI 草稿预选定存户 ====================
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => const TransactionEditorPage(initialKind: 'expense'),
      ));
      await waitFor(find.byType(TransactionEditorPage));
      await tap(find.text('不选择账户'));
      await waitFor(find.byType(BeeAccountPicker));
      // 验证日常资金默认展开、投资与储蓄/固定与应收默认折叠（不干扰日常记账）
      expect(find.text('QA 招商储蓄卡'), findsOneWidget);
      expect(find.text('QA 三年定存'), findsNothing);
      await capture('05-app-picker-layered');
      // 搜索「定存」自动展开折叠的投资与储蓄组
      await enterTextField(find.byType(BeeAccountPicker), '定存');
      await waitFor(find.text('QA 三年定存'));
      await tap(find.text('QA 三年定存'));
      await waitFor(find.byType(TransactionEditorPage));
      expect(find.text('QA 三年定存'), findsOneWidget);
      navigator.pop();
      await waitFor(find.byType(AccountsPage));

      // 模拟 #757 AI 任务中心待确认草稿（editingTransactionId == null 但预选定存户）
      navigator.push(MaterialPageRoute<void>(
        builder: (_) => TransactionEditorPage(
          initialKind: 'expense',
          initialAccountId: depositAcc.id,
        ),
      ));
      await waitFor(find.byType(TransactionEditorPage));
      await waitFor(find.text('QA 三年定存'));
      navigator.pop();
      await waitFor(find.byType(AccountsPage));
      pass('U04', '正式记账页分组选择器默认折叠投资/固定/贷款组并支持搜索自动展开；#757 AI 新建草稿预选定存户准确回显');

      // ==================== U05: App -> Cloud 同步 + Cloud Workspace / NetWorth / Shared-Resources 脱敏核验 ====================
      await syncBoth();
      final wsAccounts = (await api(
        'GET',
        '/api/v1/read/workspace/accounts?limit=200',
        token: ownerToken,
      ) as List)
          .cast<Map<String, dynamic>>();
      Map<String, dynamic> wsByName(String name) =>
          wsAccounts.singleWhere((a) => a['name'] == name);
      expect(wsByName('QA 招商储蓄卡')['balance'], closeTo(45000, 0.01));
      expect(wsByName('QA 沪深300定投')['balance'], closeTo(58200, 0.01));
      expect(wsByName('QA 三年定存')['account_type'], 'deposit');
      expect(wsByName('QA 三年定存')['balance'], closeTo(100000, 0.01));
      expect(wsByName('QA 应收老张')['account_type'], 'receivable');
      expect(wsByName('QA 杭州房贷')['balance'], closeTo(-482000, 0.01));
      expect(wsByName('QA 公积金不计入')['exclude_from_total'], isTrue);
      expect(wsByName('QA 公积金不计入')['balance'], closeTo(68400, 0.01));

      final nwHist = await api(
        'GET',
        '/api/v1/read/workspace/net-worth-history',
        token: ownerToken,
      ) as Map<String, dynamic>;
      final seriesList = (nwHist['series'] as List).cast<Map<String, dynamic>>();
      final latestPoint = seriesList.last;
      // 计入总资产 = 45000 + 58200 + 100000 + 5000 = 208200，负债 = -482000，净值 = -273800（跳过 68400 公积金）
      expect((latestPoint['assets'] as num).toDouble(), closeTo(208200, 0.01));
      expect((latestPoint['liabilities'] as num).toDouble(), closeTo(-482000, 0.01));
      expect((latestPoint['net_worth'] as num).toDouble(), closeTo(-273800, 0.01));

      // 共享账本 Editor 调用 /shared-resources 校验隐私脱敏（initial_balance=0.0）与 exclude_from_total 传递
      final sharedRes = await api(
        'GET',
        '/api/v1/ledgers/${sharedLedger.syncId}/shared-resources',
        token: editorToken,
      ) as Map<String, dynamic>;
      final sharedAccounts =
          (sharedRes['accounts'] as List).cast<Map<String, dynamic>>();
      final sharedBank =
          sharedAccounts.singleWhere((a) => a['name'] == 'QA 招商储蓄卡');
      final sharedFund =
          sharedAccounts.singleWhere((a) => a['name'] == 'QA 公积金不计入');
      expect((sharedBank['initial_balance'] as num).toDouble(), 0.0);
      expect(sharedFund['exclude_from_total'], isTrue);
      pass('U05', 'App -> Cloud 实服同步通过：Workspace 余额与 net-worth-history 精确匹配并跳过不计入账户，共享账本对 Editor 脱敏期初余额为 0');

      // ==================== U06: Cloud 写接口修改（创建 receivable + 切换 exclude_from_total）-> App 拉回 ====================
      final webCreated = await api(
        'POST',
        '/api/v1/write/ledgers/${personalLedger.syncId}/accounts',
        token: ownerToken,
        body: {
          'base_change_id': 0,
          'name': 'QA Web 应收款',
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
      final webRecv = finalAccounts.singleWhere((a) => a.name == 'QA Web 应收款');
      final pulledDeposit = finalAccounts.singleWhere((a) => a.id == depositAcc.id);
      final pulledFund = finalAccounts.singleWhere((a) => a.id == fundAcc.id);
      expect(webRecv.type, 'receivable');
      expect(webRecv.initialBalance, closeTo(3000, 1e-6));
      expect(pulledDeposit.excludeFromTotal, isTrue);
      expect(pulledFund.excludeFromTotal, isFalse);

      // 触发 UI 刷新并截取云端回流后的资产页
      container.read(statsRefreshProvider.notifier).state++;
      await tester.pump(const Duration(milliseconds: 500));
      final assetsScroll2 = find.descendant(
        of: find.byType(AccountsPage),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('QA Web 应收款'),
        240,
        scrollable: assetsScroll2.first,
      );
      await waitFor(find.text('QA Web 应收款'));
      await capture('06-app-assets-after-cloud');
      pass('U06', 'Cloud 写接口创建 receivable 账户并双向切换 exclude_from_total，App 同步引擎准确拉回并在资产页生效');

      // 准备正常入口重启核验载荷
      final finalBalances = await repo.getAccountBalancesBatch();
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
      });
      await prefs.setString('qa_run_id', runId);
      await prefs.setInt('current_ledger_id', personalLedgerId);
      // 保留一次干净数据在首页方便人工复核
      await tap(find.text('明细'));
      await waitFor(find.byType(HomePage));
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
