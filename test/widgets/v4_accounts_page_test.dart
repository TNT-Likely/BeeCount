import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/account/account_edit_page.dart';
import 'package:beecount/pages/account/account_detail_page.dart';
import 'package:beecount/utils/account_type_utils.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/pages/account/overview/widgets/account_sections.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late BeeDatabase db;
  late LocalRepository repo;
  late ProviderContainer container;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'生活','CNY')");
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
    // Fresh local rates exercise the original throttle: no network fake/provider.
    await repo.upsertAutoRates(
        base: 'CNY',
        rateDate: '2026-10-24',
        rates: {'USD': '7.1'},
        source: 'synthetic-local',
        fetchedAt: DateTime.now().toUtc());
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });
  Future<void> ready(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (target.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    expect(target, findsWidgets);
  }

  Future<void> open(WidgetTester tester,
      {Size size = const Size(398, 844),
      double scale = 1,
      Brightness brightness = Brightness.light,
      Locale locale = const Locale('zh')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(brightness: brightness),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AccountsPage())));
    await ready(tester, find.byType(ListView).first);
  }

  AppLocalizations strings(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(AccountsPage)));
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('无账户保留设置和新建，进入真实编辑页不生成账户', (tester) async {
    await open(tester);
    final l = strings(tester);
    expect(find.byKey(const ValueKey('accounts-empty-card')), findsOneWidget);
    expect(find.text(l.accountsEmptyTitle), findsOneWidget);
    expect(find.text(l.accountsEmptyDescription), findsOneWidget);
    await tester.tap(find.text(l.accountsEmptyAction));
    await ready(tester, find.byType(AccountEditPage));
    expect(await repo.getAllAccounts(), isEmpty);
    await close(tester);
  });

  testWidgets('无账户空态在繁体中文、英文和深色小屏下正常渲染', (tester) async {
    for (final cfg in [
      (locale: const Locale('zh', 'TW'), brightness: Brightness.light, size: const Size(375, 667)),
      (locale: const Locale('en'), brightness: Brightness.dark, size: const Size(390, 844)),
    ]) {
      await open(
        tester,
        locale: cfg.locale,
        brightness: cfg.brightness,
        size: cfg.size,
      );
      final l = strings(tester);
      expect(find.byKey(const ValueKey('accounts-empty-card')), findsOneWidget);
      expect(find.text(l.accountsEmptyTitle), findsOneWidget);
      expect(find.text(l.accountsEmptyAction), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('真实单币种净资产包含隐藏账户，隐私和趋势选择保持原偏好', (tester) async {
    await repo.createAccount(
        ledgerId: 1,
        name: '现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 100);
    await repo.createAccount(
        ledgerId: 1,
        name: '银行卡',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 200);
    await repo.createAccount(
        ledgerId: 1,
        name: '信用卡',
        currency: 'CNY',
        type: 'credit_card',
        initialBalance: -50);
    final hidden = await repo.createAccount(
        ledgerId: 1,
        name: '隐藏现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 10);
    await repo.setAccountHidden(hidden, true);
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final summary =
        tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.balances.single.text, '260');
    expect(summary.assets, ['310']);
    expect(summary.liabilities, ['50']);
    await tester.tap(find.byTooltip(strings(tester).v4AmountsHide));
    await tester.pumpAndSettle();
    expect(container.read(hideAmountsProvider), true);
    expect(find.textContaining('260', findRichText: true), findsNothing);
    final tabs = find.byType(BeeCompactTabs<AssetTrendView>);
    final composition = find.descendant(
        of: tabs, matching: find.text(strings(tester).v4AssetsComposition));
    await tester.ensureVisible(composition);
    await tester.tap(composition);
    await tester.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getString('assetTrendView'),
        'composition');
    expect(await repo.getAllAccounts(), before);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('真实多币种缺失汇率不按1折算，详情保留负数符号且小屏大字可查看', (tester) async {
    await repo.createAccount(
        ledgerId: 1,
        name: '现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 100);
    await repo.createAccount(
        ledgerId: 1,
        name: '美元贷款',
        currency: 'USD',
        type: 'loan',
        initialBalance: -10);
    await repo.createAccount(
        ledgerId: 1,
        name: '欧元现金',
        currency: 'EUR',
        type: 'cash',
        initialBalance: 50);
    final before = await repo.getAllAccounts();
    await open(tester,
        size: const Size(320, 568), scale: 1.4, brightness: Brightness.dark);
    await ready(tester, find.byType(BeeAssetSummary));
    for (var i = 0; i < 50; i++) {
      if (tester
              .widget<BeeAssetSummary>(find.byType(BeeAssetSummary))
              .onDetails !=
          null) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 40));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    final summary =
        tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.balances.single.text, '¥29');
    await tester.tap(find.byTooltip(strings(tester).unconvertedBadge));
    await ready(tester, find.byType(BeeAccountConversionRow));
    final rows = tester.widgetList<BeeAccountConversionRow>(
        find.byType(BeeAccountConversionRow));
    expect(rows.singleWhere((r) => r.code == 'USD').converted, '≈ ¥-71.00');
    expect(rows.singleWhere((r) => r.code == 'EUR').missingLabel,
        strings(tester).unconvertedBadge);
    expect(rows.singleWhere((r) => r.code == 'EUR').converted, isNull);
    expect(tester.takeException(), isNull);
    expect(await repo.getAllAccounts(), before);
    await close(tester);
  });
  testWidgets('设置读写真实默认账户，排除隐藏账户，功能开关保存且不改账单', (tester) async {
    final cash = await repo.createAccount(
        ledgerId: 1,
        name: '主现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 100);
    final bank = await repo.createAccount(
        ledgerId: 1,
        name: '主卡',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 200);
    final hidden = await repo.createAccount(
        ledgerId: 1,
        name: '隐藏卡',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 50);
    await repo.setAccountHidden(hidden, true);
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.commonSettings));
    await ready(tester, find.text(l.commonSettings));
    await tester.tap(find.text(l.commonSettings).last);
    await ready(tester, find.byType(BeeAccountPreferences));
    await tester.tap(find.text(l.accountDefaultExpenseTitle));
    await ready(tester, find.byType(BeeAccountPicker));
    expect(find.text('隐藏卡'), findsNothing);
    await tester.enterText(find.byType(TextField), '主卡');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(BeeAccountPicker),
        matching: find.byWidgetPredicate((w) => w is Text && w.data == '主卡')));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getInt('default_expense_account_id'),
        bank);
    await tester.tap(find.text(l.accountDefaultIncomeTitle));
    await ready(tester, find.byType(BeeAccountPicker));
    await tester.tap(find.descendant(
        of: find.byType(BeeAccountPicker),
        matching: find.byWidgetPredicate((w) => w is Text && w.data == '主现金')));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getInt('default_income_account_id'),
        cash);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getBool('account_feature_enabled'),
        false);
    expect(find.text(l.accountDefaultExpenseTitle), findsNothing);
    expect(await repo.getAllAccounts(), before);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('资产页实际新增账户返回刷新统计，保持同一真实列表', (tester) async {
    await open(tester);
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.accountAddTooltip));
    await ready(tester, find.byKey(const ValueKey('account-name')));
    await tester.enterText(
        find.byKey(const ValueKey('account-name')), '从资产页新增');
    await tester.enterText(
        find.byKey(const ValueKey('account-balance-amount')), '123.5');
    await tester.tap(find.text(l.commonSave));
    await ready(tester, find.byType(BeeAssetSummary));
    final accounts = await repo.getAllAccounts();
    expect(accounts.single.name, '从资产页新增');
    expect(
        tester
            .widget<BeeAssetSummary>(find.byType(BeeAssetSummary))
            .balances
            .single
            .text,
        '123.5');
    expect(container.read(statsRefreshProvider), greaterThan(0));
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  for (final types in [
    const ['cash'],
    accountTypeOrder
  ]) {
    testWidgets('长账户列表首次点击隐藏提示定位未挂载分区且不改数据 ${types.length}种类型', (tester) async {
      for (var i = 0; i < 24; i++) {
        await repo.createAccount(
            ledgerId: 1,
            name: '长列表账户$i',
            currency: 'CNY',
            type: types[i % types.length],
            initialBalance: i + 1);
      }
      final hidden = await repo.createAccount(
          ledgerId: 1,
          name: '长列表隐藏账户',
          currency: 'CNY',
          type: 'bank_card',
          initialBalance: 50);
      await repo.setAccountHidden(hidden, true);
      final before = await repo.getAllAccounts();
      await open(tester);
      await ready(tester, find.byType(BeeAssetSummary));
      final l = strings(tester);
      final scroll =
          tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      expect(scroll.pixels, 0);
      expect(find.byType(HiddenAccountsSectionBinding), findsNothing,
          reason: 'Do not pre-scroll the lazy target into existence');
      final link = find.text(l.v4AssetsIncludesHidden(1));
      await tester.tap(link);
      await tester
          .tap(link); // Fast repeated taps share one locating operation.
      await tester.pumpAndSettle();
      expect(scroll.pixels, greaterThan(0));
      expect(find.byType(HiddenAccountsSectionBinding).hitTestable(),
          findsOneWidget);
      expect(await repo.getAllAccounts(), before);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('隐藏分区定位动画中离开页面不会使用已销毁的滚动位置', (tester) async {
    for (var i = 0; i < 24; i++) {
      await repo.createAccount(
          ledgerId: 1,
          name: '离开时账户$i',
          currency: 'CNY',
          type: 'cash',
          initialBalance: i + 1);
    }
    final hidden = await repo.createAccount(
        ledgerId: 1,
        name: '离开时隐藏账户',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 50);
    await repo.setAccountHidden(hidden, true);
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    await tester.tap(find.text(strings(tester).v4AssetsIncludesHidden(1)));
    await tester.pump(const Duration(milliseconds: 20));
    await close(tester);
    expect(tester.takeException(), isNull);
    expect(await repo.getAllAccounts(), before);
  });

  testWidgets('隐藏分区默认折叠，恢复保留余额且不重新分配默认账户', (tester) async {
    final active = await repo.createAccount(
        ledgerId: 1,
        name: '在用现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 100);
    final hidden = await repo.createAccount(
        ledgerId: 1,
        name: '待恢复卡',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 50);
    await repo.setAccountHidden(hidden, true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('default_expense_account_id', active);
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester);
    expect(find.text('待恢复卡'), findsNothing);
    final section = find.byType(HiddenAccountsSectionBinding);
    await tester.ensureVisible(section);
    await tester.tap(
        find.descendant(of: section, matching: find.byType(BeeMenuRow)).first);
    await tester.pumpAndSettle();
    final card = find.byWidgetPredicate(
        (w) => w is BeeCompactAccountRow && w.name == '待恢复卡');
    await tester.ensureVisible(card);
    final restore =
        find.descendant(of: card, matching: find.text(l.accountRestore));
    await tester.ensureVisible(restore);
    await tester.tap(restore);
    await tester.pumpAndSettle();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(
        (await repo.getAllAccounts()).singleWhere((a) => a.id == hidden).hidden,
        false);
    expect(prefs.getInt('default_expense_account_id'), active);
    expect(
        tester
            .widget<BeeAssetSummary>(find.byType(BeeAssetSummary))
            .balances
            .single
            .text,
        '150');
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('原币Tab只切展示，美元负债与缺失欧元不混加也不写主币种或原字段', (tester) async {
    await repo.createAccount(
        ledgerId: 1,
        name: '主现金',
        type: 'cash',
        currency: 'CNY',
        initialBalance: 100);
    await repo.createAccount(
        ledgerId: 1,
        name: '美元贷款',
        type: 'loan',
        currency: 'USD',
        initialBalance: -10);
    await repo.createAccount(
        ledgerId: 1,
        name: '欧元备用',
        type: 'bank_card',
        currency: 'EUR',
        initialBalance: 50);
    final before = await repo.getAllAccounts();
    final ratesBefore = await db.select(db.exchangeRates).get();
    final prefs = await SharedPreferences.getInstance(),
        baseBefore =
            (await SharedPreferences.getInstance()).get('baseCurrency');
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    for (var i = 0;
        i < 30 &&
            tester
                    .widget<BeeAssetSummary>(find.byType(BeeAssetSummary))
                    .balances
                    .single
                    .text !=
                '¥29';
        i++) {
      await tester.pump(const Duration(milliseconds: 30));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
    }
    expect(
        tester
            .widget<BeeAssetSummary>(find.byType(BeeAssetSummary))
            .balances
            .single
            .text,
        '¥29');
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.v4RecordingConvertedLabel('CNY')));
    await ready(tester, find.text(l.v4AssetsByCurrency));
    await tester.tap(find.text(l.v4AssetsByCurrency));
    await tester.pumpAndSettle();
    final usd =
        find.byWidgetPredicate((w) => w is BeeChoiceChip && w.label == 'USD');
    await tester.tap(usd);
    await tester.pumpAndSettle();
    var summary = tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.balances.single.text, r'$-10');
    expect(summary.assets, [r'$0']);
    expect(summary.liabilities, [r'$10']);
    final euro =
        find.byWidgetPredicate((w) => w is BeeChoiceChip && w.label == 'EUR');
    await tester.tap(euro);
    await tester.pumpAndSettle();
    summary = tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.balances.single.text, '€50');
    expect(container.read(baseCurrencyProvider), 'CNY');
    expect(prefs.get('baseCurrency'), baseBefore);
    expect(await repo.getAllAccounts(), before);
    expect(await db.select(db.exchangeRates).get(), ratesBefore);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('资产负债筛选保留负资产、信用卡溢缴款和贷款原聚合，切换不写账户', (tester) async {
    for (final v in [
      ('cash', '现金', 100.0),
      ('cash', '现金透支', -20.0),
      ('credit_card', '信用欠款', -60.0),
      ('credit_card', '信用溢缴', 20.0),
      ('loan', '贷款', -100.0)
    ]) {
      await repo.createAccount(
          ledgerId: 1, name: v.$2, type: v.$1, initialBalance: v.$3);
    }
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final summary =
        tester.widget<BeeAssetSummary>(find.byType(BeeAssetSummary));
    expect(summary.balances.single.text, '-60');
    expect(summary.assets, ['100']);
    expect(summary.liabilities, ['160']);
    final l = strings(tester), toolbar = find.byType(BeeAssetAccountToolbar);
    await tester.ensureVisible(toolbar);
    await tester.tap(
        find.descendant(of: toolbar, matching: find.text(l.assetAccounts)));
    await tester.pumpAndSettle();
    expect(find.text('现金透支'), findsOneWidget);
    expect(find.text('信用欠款'), findsNothing);
    await tester.tap(
        find.descendant(of: toolbar, matching: find.text(l.liabilityAccounts)));
    await tester.pumpAndSettle();
    expect(find.text('现金透支'), findsNothing);
    expect(find.text('信用欠款'), findsOneWidget);
    expect(await repo.getAllAccounts(), before);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('实际搜索可打开原账户详情，返回和设置取消不改字段且保留滚动位置', (tester) async {
    for (var i = 0; i < 7; i++) {
      await repo.createAccount(
          ledgerId: 1,
          name: '储蓄卡$i',
          type: 'bank_card',
          currency: 'CNY',
          initialBalance: 100 + i.toDouble());
    }
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester), toolbar = find.byType(BeeAssetAccountToolbar);
    await tester.ensureVisible(toolbar);
    await tester.tap(find.byTooltip(l.commonSearch));
    await ready(tester, find.byType(BeeAccountPicker));
    await tester.enterText(find.byType(TextField), '储蓄卡6');
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(BeeAccountPicker),
        matching:
            find.byWidgetPredicate((w) => w is Text && w.data == '储蓄卡6')));
    await ready(tester, find.byType(AccountDetailPage));
    expect(find.byType(AccountDetailPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(AccountDetailPage))).pop();
    await tester.pumpAndSettle();
    final scroll =
        tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    scroll.jumpTo(180);
    await tester.pumpAndSettle();
    final offset = scroll.pixels;
    await tester.tap(find.byTooltip(l.commonSettings));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BeeSheet))).pop();
    await tester.pumpAndSettle();
    expect(scroll.pixels, offset);
    expect(await repo.getAllAccounts(), before);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('同类型真实拖排包含隐藏邻居，只更新排序不修改余额或其他字段', (tester) async {
    final ids = <int>[];
    for (var i = 0; i < 3; i++) {
      ids.add(await repo.createAccount(
          ledgerId: 1,
          name: '排序卡$i',
          type: 'bank_card',
          initialBalance: 100 + i.toDouble()));
    }
    await repo.setAccountHidden(ids[1], true);
    final before = await repo.getAllAccounts();
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester);
    await tester.ensureVisible(find.byType(BeeAssetAccountToolbar));
    await tester.tap(find.byTooltip(l.v4AssetsOrder));
    await tester.pumpAndSettle();
    final handle = find.descendant(
        of: find.byKey(ValueKey('asset-sort-${ids.first}')),
        matching: find.byType(ReorderableDragStartListener));
    await tester.drag(handle, const Offset(0, 150));
    await tester.pumpAndSettle();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pumpAndSettle();
    final after = await repo.getAllAccounts();
    expect(after.map((a) => a.id).toList(),
        isNot(before.map((a) => a.id).toList()));
    for (final a in after) {
      final old = before.singleWhere((v) => v.id == a.id);
      expect(a.copyWith(sortOrder: old.sortOrder), old);
    }
    expect(after.singleWhere((a) => a.id == ids[1]).hidden, true);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('320英文深色140%完整类型、信用卡信息和弹层不溢出且不改数据', (tester) async {
    for (final type in accountTypeOrder) {
      await repo.createAccount(
          ledgerId: 1,
          name: 'Account $type',
          type: type,
          currency: type == 'bank_card' ? 'USD' : 'CNY',
          initialBalance: isLiabilityType(type) ? -1350 : 20000,
          creditLimit: type == 'credit_card' ? 20000 : null,
          billingDay: type == 'credit_card' ? 12 : null,
          paymentDueDay: type == 'credit_card' ? 30 : null,
          note: 'A long account note for the compact layout');
    }
    final before = await repo.getAllAccounts();
    await open(tester,
        size: const Size(320, 568),
        scale: 1.4,
        brightness: Brightness.dark,
        locale: const Locale('en'));
    await ready(tester, find.byType(BeeAssetSummary));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Account loan'), 260,
        scrollable: find.byType(Scrollable).first, maxScrolls: 35);
    await tester.pumpAndSettle();
    expect(find.text('Account loan'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.commonSettings));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    Navigator.of(tester.element(find.byType(BeeSheet))).pop();
    await tester.pumpAndSettle();
    expect(await repo.getAllAccounts(), before);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    await close(tester);
  });

  Future<int> openManyAccounts(WidgetTester tester) async {
    late int lastId;
    for (var i = 0; i < 22; i++) {
      lastId = await repo.createAccount(
          ledgerId: 1,
          name: '高频银行卡$i',
          currency: 'CNY',
          type: 'bank_card',
          initialBalance: 100 + i.toDouble());
    }
    await open(tester, size: const Size(390, 844), brightness: Brightness.dark);
    await ready(tester, find.byType(BeeAssetSummary));
    return lastId;
  }

  final picker = find.byType(BeeAccountPicker);
  final lastAccount = find
      .descendant(
          of: picker, matching: find.widgetWithText(BeeMenuRow, '高频银行卡21'))
      .hitTestable();

  Future<void> selectLastAccount(WidgetTester tester) async {
    await ready(tester, picker);
    // 从可见账户行拖动，避免 ensureVisible 直接跳转掩盖松手回弹。
    final rows = find.descendant(of: picker, matching: find.byType(BeeMenuRow));
    expect(lastAccount, findsNothing);
    for (var i = 0; i < 5 && lastAccount.evaluate().isEmpty; i++) {
      await tester.drag(rows.hitTestable().last, const Offset(0, -320));
      await tester.pumpAndSettle();
    }
    expect(lastAccount, findsOneWidget);
    await tester.tap(lastAccount);
    await tester.pumpAndSettle();
  }

  int detailAccountId(WidgetTester tester) => tester
      .widget<AccountDetailPage>(find.byType(AccountDetailPage))
      .account
      .id;

  testWidgets('iOS 多账户默认支出选择松手后能选中末项', (tester) async {
    final lastId = await openManyAccounts(tester);
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.commonSettings));
    await ready(tester, find.text(l.commonSettings));
    await tester.tap(find.text(l.commonSettings).last);
    await ready(tester, find.byType(BeeAccountPreferences));
    await tester.tap(find.text(l.accountDefaultExpenseTitle));
    await selectLastAccount(tester);
    expect(
        (await SharedPreferences.getInstance())
            .getInt('default_expense_account_id'),
        lastId);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('iOS 多账户资产搜索松手后能打开末项详情', (tester) async {
    final lastId = await openManyAccounts(tester);
    await tester.tap(find.byTooltip(strings(tester).commonSearch));
    await selectLastAccount(tester);
    expect(detailAccountId(tester), lastId);
    await close(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final (size, keyboard) in [
    (const Size(844, 390), 200.0),
    (const Size(667, 375), 190.0),
  ]) {
    testWidgets('iOS 横屏 $size 键盘弹出时可滚动选中资产搜索结果', (tester) async {
      final lastId = await openManyAccounts(tester);
      await tester.tap(find.byTooltip(strings(tester).commonSearch));
      await ready(tester, picker);
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final field =
          find.descendant(of: picker, matching: find.byType(TextField));
      await tester.enterText(field, '高频银行卡21');
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // 从搜索框下方起拖，避开输入框的光标手势。
      await tester.dragFrom(
          tester.getRect(field).bottomCenter + const Offset(0, 2),
          const Offset(0, -80));
      await tester.pumpAndSettle();
      expect(lastAccount, findsOneWidget);
      await tester.tap(lastAccount);
      tester.view.resetViewInsets();
      await ready(tester, find.byType(AccountDetailPage));
      expect(detailAccountId(tester), lastId);
      await close(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  test('14类账户语义色板无碰撞且溢缴款归入信用与负债分组', () {
    final typeColors = {
      for (final type in accountTypeOrder)
        type: getColorForAccountType(type, const Color(0xFF000000)),
    };
    expect(typeColors.values.toSet().length, accountTypeOrder.length);
    expect(getAccountGroup('credit_card_overpayment'), AccountGroup.liability);
    expect(getAccountGroup('loan_overpayment'), AccountGroup.liability);
    expect(
      AccountGroup.values.map(getAccountGroupColor).toSet().length,
      AccountGroup.values.length,
    );
  });

  testWidgets('资产构成展示彩色环图、按类型/按分组切换、图例联动中心读数且隐私遮罩金额',
      (tester) async {
    await repo.createAccount(
        ledgerId: 1,
        name: '现金',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 100);
    await repo.createAccount(
        ledgerId: 1,
        name: '银行卡',
        currency: 'CNY',
        type: 'bank_card',
        initialBalance: 200);
    await repo.createAccount(
        ledgerId: 1,
        name: '基金投资',
        currency: 'CNY',
        type: 'investment',
        initialBalance: 500);
    await repo.createAccount(
        ledgerId: 1,
        name: '房产估值',
        currency: 'CNY',
        type: 'real_estate',
        initialBalance: 200);
    final before = await repo.getAllAccounts();

    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester);

    // 趋势视图下不展示资产构成维度切换
    expect(find.byKey(const ValueKey('asset-composition-dim-type')),
        findsNothing);
    expect(find.byKey(const ValueKey('asset-composition-dim-group')),
        findsNothing);

    // 切到「构成」展示彩色环图与「按类型 / 按分组」切换
    final tabs = find.byType(BeeCompactTabs<AssetTrendView>);
    final compositionTab = find.descendant(
        of: tabs, matching: find.text(l.v4AssetsComposition));
    await tester.ensureVisible(compositionTab);
    await tester.tap(compositionTab);
    await tester.pumpAndSettle();

    final compFinder = find.byType(BeeAssetComposition);
    expect(compFinder, findsOneWidget);
    expect(find.byKey(const ValueKey('asset-composition-dim-type')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('asset-composition-dim-group')),
        findsOneWidget);
    expect(find.text(l.assetCompositionByType), findsOneWidget);
    expect(find.text(l.assetCompositionByGroup), findsOneWidget);

    final initialComp = tester.widget<BeeAssetComposition>(compFinder);
    expect(initialComp.groupMode, false);
    expect(initialComp.totalLabel, l.positiveAssetBalance);
    expect(initialComp.totalAmount, '¥1,000');
    expect(initialComp.items.map((e) => e.color).toSet(), {
      const Color(0xFFF97316),
      const Color(0xFF3B82F6),
      const Color(0xFFEC4899),
      const Color(0xFF8B5CF6),
    });
    expect(
      find.descendant(of: compFinder, matching: find.byType(CustomPaint)),
      findsWidgets,
    );
    expect(
      find.descendant(of: compFinder, matching: find.text(l.positiveAssetBalance)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining('1,000', findRichText: true)),
      findsOneWidget,
    );

    // 点击「按分组」切换到分组视图（显示 3 大分组）
    final groupBtn = find.byKey(const ValueKey('asset-composition-dim-group'));
    await tester.ensureVisible(groupBtn);
    await tester.tap(groupBtn);
    await tester.pumpAndSettle();
    expect(tester.widget<BeeAssetComposition>(compFinder).groupMode, true);
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining(l.assetCompositionGroupCount(3))),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: compFinder, matching: find.textContaining(l.accountGroupDaily)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining(l.accountGroupInvestment)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining(l.accountGroupFixedReceivable)),
      findsOneWidget,
    );

    // 点击「按类型」切回类型视图
    final typeBtn = find.byKey(const ValueKey('asset-composition-dim-type'));
    await tester.ensureVisible(typeBtn);
    await tester.tap(typeBtn);
    await tester.pumpAndSettle();
    expect(tester.widget<BeeAssetComposition>(compFinder).groupMode, false);
    expect(
      find.descendant(
          of: compFinder, matching: find.textContaining(l.accountTypeCash)),
      findsOneWidget,
    );
    expect(
      find.descendant(
          of: compFinder, matching: find.textContaining(l.accountTypeBankCard)),
      findsOneWidget,
    );

    // 点击图例行更新中心读数
    final investmentLegend = find.descendant(
      of: compFinder,
      matching: find.textContaining(l.accountTypeInvestment),
    );
    await tester.ensureVisible(investmentLegend.first);
    await tester.tap(investmentLegend.first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
          of: compFinder, matching: find.text(l.positiveAssetBalance)),
      findsNothing,
    );
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining('500', findRichText: true)),
      findsWidgets,
    );

    // 开启隐私遮罩后隐藏所有金额读数
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l.v4AmountsHide));
    await tester.pumpAndSettle();
    expect(container.read(hideAmountsProvider), true);
    expect(tester.widget<BeeAssetComposition>(compFinder).hidden, true);
    for (final masked in ['1,000', '500', '200', '100']) {
      expect(
        find.descendant(
            of: compFinder,
            matching: find.textContaining(masked, findRichText: true)),
        findsNothing,
      );
    }
    expect(
      find.descendant(
          of: compFinder,
          matching: find.textContaining('••••', findRichText: true)),
      findsWidgets,
    );

    expect(await repo.getAllAccounts(), before);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('单外币与多币种折算资产构成均按对应币种符号格式化金额', (tester) async {
    await repo.upsertAutoRates(
        base: 'USD',
        rateDate: '2026-10-24',
        rates: {'CNY': '0.14'},
        source: 'synthetic-local',
        fetchedAt: DateTime.now().toUtc());
    // 1. 单外币（主币种与账户均为 USD）
    container.read(baseCurrencyProvider.notifier).state = 'USD';
    await repo.createAccount(
        ledgerId: 1,
        name: '美元储蓄',
        currency: 'USD',
        type: 'bank_card',
        initialBalance: 1000);
    await open(tester);
    await ready(tester, find.byType(BeeAssetSummary));
    final l = strings(tester);
    final tabs = find.byType(BeeCompactTabs<AssetTrendView>);
    final compositionTab = find.descendant(
        of: tabs, matching: find.text(l.v4AssetsComposition));
    await tester.ensureVisible(compositionTab);
    await tester.tap(compositionTab);
    await tester.pumpAndSettle();

    var comp =
        tester.widget<BeeAssetComposition>(find.byType(BeeAssetComposition));
    expect(comp.totalAmount, r'$1,000');
    expect(comp.items.single.amount, r'$1,000');

    // 2. 切回 CNY 主币种触发多币种折算（USD 1000 × 7.1 = ¥7,100）
    container.read(baseCurrencyProvider.notifier).state = 'CNY';
    await tester.pumpAndSettle();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    comp = tester.widget<BeeAssetComposition>(find.byType(BeeAssetComposition));
    expect(comp.totalAmount, '¥7,100');
    expect(comp.items.single.amount, '¥7,100');
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('资产构成在繁体中文与英文深色小屏下正常切换不溢出', (tester) async {
    await repo.createAccount(
        ledgerId: 1,
        name: 'Cash',
        currency: 'CNY',
        type: 'cash',
        initialBalance: 300);
    await repo.createAccount(
        ledgerId: 1,
        name: 'Stock',
        currency: 'CNY',
        type: 'investment',
        initialBalance: 700);
    for (final cfg in [
      (
        locale: const Locale('zh', 'TW'),
        brightness: Brightness.light,
        size: const Size(375, 667),
        scale: 1.0,
      ),
      (
        locale: const Locale('en'),
        brightness: Brightness.dark,
        size: const Size(320, 568),
        scale: 1.4,
      ),
    ]) {
      await open(
        tester,
        locale: cfg.locale,
        brightness: cfg.brightness,
        size: cfg.size,
        scale: cfg.scale,
      );
      await ready(tester, find.byType(BeeAssetSummary));
      final l = strings(tester);
      final tabs = find.byType(BeeCompactTabs<AssetTrendView>);
      final compositionTab = find.descendant(
          of: tabs, matching: find.text(l.v4AssetsComposition));
      await tester.ensureVisible(compositionTab);
      await tester.tap(compositionTab);
      await tester.pumpAndSettle();
      expect(find.text(l.assetCompositionByType), findsOneWidget);
      expect(find.text(l.assetCompositionByGroup), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('asset-composition-dim-group')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(BeeAssetComposition),
          matching: find.textContaining(l.assetCompositionGroupCount(2)),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('同一账户兼任默认支出和默认收入时三语小屏完整展示不截断，叠加不计入零溢出', (tester) async {
    final bothId = await repo.createAccount(
      ledgerId: 1,
      name: '主力卡',
      currency: 'CNY',
      type: 'bank_card',
      initialBalance: 1200,
      excludeFromTotal: true,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('default_expense_account_id', bothId);
    await prefs.setInt('default_income_account_id', bothId);
    container.invalidate(defaultExpenseAccountIdProvider);
    container.invalidate(defaultIncomeAccountIdProvider);

    for (final cfg in [
      (locale: const Locale('zh'), scale: 1.0),
      (locale: const Locale('zh'), scale: 1.4),
      (locale: const Locale('zh', 'TW'), scale: 1.0),
      (locale: const Locale('en'), scale: 1.0),
      (locale: const Locale('en'), scale: 1.4),
    ]) {
      await open(
        tester,
        locale: cfg.locale,
        size: const Size(320, 568),
        scale: cfg.scale,
      );
      await ready(tester, find.byType(BeeAssetSummary));
      final l = strings(tester);
      final expectedBadge = [
        getAccountTypeLabel(
            tester.element(find.byType(AccountsPage)), 'bank_card'),
        l.v4AssetsDefaultExpense,
        l.v4AssetsDefaultIncome,
        l.accountExcludedTag,
      ].join(' · ');

      final rowFinder = find.byWidgetPredicate(
        (w) => w is BeeCompactAccountRow && w.name == '主力卡',
      );
      await tester.scrollUntilVisible(
        rowFinder,
        220,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 20,
      );
      await tester.pumpAndSettle();

      final row = tester.widget<BeeCompactAccountRow>(rowFinder);
      expect(row.badge, expectedBadge,
          reason: '${cfg.locale} scale=${cfg.scale}');
      final badgeText = find.descendant(
        of: rowFinder,
        matching: find.text(expectedBadge),
      );
      expect(badgeText, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(badgeText);
      expect(paragraph.didExceedMaxLines, isFalse,
          reason: '${cfg.locale} scale=${cfg.scale} 徽标不应被截断');
      expect(tester.takeException(), isNull);
      await close(tester);
    }
  });

  testWidgets('默认账户单角色与隐藏残留默认偏好时徽标展示正确', (tester) async {
    final cashId = await repo.createAccount(
      ledgerId: 1,
      name: '日常现金',
      currency: 'CNY',
      type: 'cash',
      initialBalance: 100,
    );
    final bankId = await repo.createAccount(
      ledgerId: 1,
      name: '工资卡',
      currency: 'CNY',
      type: 'bank_card',
      initialBalance: 500,
    );
    final hiddenId = await repo.createAccount(
      ledgerId: 1,
      name: '停用账户',
      currency: 'CNY',
      type: 'bank_card',
      initialBalance: 20,
      excludeFromTotal: true,
    );
    await repo.setAccountHidden(hiddenId, true);
    final prefs = await SharedPreferences.getInstance();

    // 1. 仅默认支出
    await prefs.setInt('default_expense_account_id', cashId);
    await prefs.remove('default_income_account_id');
    container.invalidate(defaultExpenseAccountIdProvider);
    container.invalidate(defaultIncomeAccountIdProvider);
    await open(tester);
    await ready(tester, find.byType(BeeCompactAccountRow));
    var l = strings(tester);
    final cashOnlyExpense = tester.widget<BeeCompactAccountRow>(
      find.byWidgetPredicate(
          (w) => w is BeeCompactAccountRow && w.name == '日常现金'),
    );
    final bankNone = tester.widget<BeeCompactAccountRow>(
      find.byWidgetPredicate(
          (w) => w is BeeCompactAccountRow && w.name == '工资卡'),
    );
    expect(cashOnlyExpense.badge, contains(l.v4AssetsDefaultExpense));
    expect(cashOnlyExpense.badge, isNot(contains(l.v4AssetsDefaultIncome)));
    expect(bankNone.badge, isNull);
    await close(tester);

    // 2. 仅默认收入
    await prefs.remove('default_expense_account_id');
    await prefs.setInt('default_income_account_id', bankId);
    container.invalidate(defaultExpenseAccountIdProvider);
    container.invalidate(defaultIncomeAccountIdProvider);
    await open(tester);
    await ready(tester, find.byType(BeeCompactAccountRow));
    l = strings(tester);
    final cashNone = tester.widget<BeeCompactAccountRow>(
      find.byWidgetPredicate(
          (w) => w is BeeCompactAccountRow && w.name == '日常现金'),
    );
    final bankOnlyIncome = tester.widget<BeeCompactAccountRow>(
      find.byWidgetPredicate(
          (w) => w is BeeCompactAccountRow && w.name == '工资卡'),
    );
    expect(cashNone.badge, isNull);
    expect(bankOnlyIncome.badge, contains(l.v4AssetsDefaultIncome));
    expect(bankOnlyIncome.badge, isNot(contains(l.v4AssetsDefaultExpense)));
    await close(tester);

    // 3. 隐藏账户即使残留默认支出/收入偏好，也不展示默认徽标，但保留不计入标签
    await prefs.setInt('default_expense_account_id', hiddenId);
    await prefs.setInt('default_income_account_id', hiddenId);
    container.invalidate(defaultExpenseAccountIdProvider);
    container.invalidate(defaultIncomeAccountIdProvider);
    await open(tester);
    await ready(tester, find.byType(BeeCompactAccountRow));
    l = strings(tester);
    final section = find.byType(HiddenAccountsSectionBinding);
    await tester.ensureVisible(section);
    await tester.tap(
        find.descendant(of: section, matching: find.byType(BeeMenuRow)).first);
    await tester.pumpAndSettle();
    final hiddenRowFinder = find.byWidgetPredicate(
        (w) => w is BeeCompactAccountRow && w.name == '停用账户');
    await tester.ensureVisible(hiddenRowFinder);
    final hiddenRow = tester.widget<BeeCompactAccountRow>(hiddenRowFinder);
    expect(hiddenRow.badge, isNot(contains(l.v4AssetsDefaultExpense)));
    expect(hiddenRow.badge, isNot(contains(l.v4AssetsDefaultIncome)));
    expect(hiddenRow.badge, contains(l.accountExcludedTag));
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
