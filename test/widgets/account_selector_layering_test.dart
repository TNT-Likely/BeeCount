import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/shared/selectors/account_selector.dart';
import 'package:beecount/pages/transaction/recording/bindings/amount_editor_sheet.dart';
import 'package:beecount/pages/transaction/recording/bindings/transfer_form.dart';
import 'package:beecount/pages/transaction/recording/bindings/transfer_inline_accounts.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingLocalRepository extends LocalRepository {
  _CountingLocalRepository(super.db);

  int batchBalanceCalls = 0;
  int singleStatsCalls = 0;

  @override
  Future<Map<int, double>> getAccountBalancesBatch(
      {Iterable<int>? accountIds}) {
    batchBalanceCalls++;
    return super.getAccountBalancesBatch(accountIds: accountIds);
  }

  @override
  Future<({double balance, double expense, double income})> getAccountStats(
      int accountId) {
    singleStatsCalls++;
    return super.getAccountStats(accountId);
  }
}

void _layeringTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BeeAccountStrip & BeeAccountPicker 展示契约', () {
    _layeringTest('BeeAccountStrip 支持尾部更多账户胶囊、固定高度 32 与向后兼容', (tester) async {
      var moreTaps = 0;
      String? picked = '1';
      await tester.pumpWidget(MaterialApp(
        theme: beeTheme(),
        home: Scaffold(
          body: BeeAccountStrip(
            items: const [
              BeeAccountStripItem(id: '1', label: '招商储蓄卡'),
              BeeAccountStripItem(id: '2', label: '微信零钱'),
            ],
            selected: picked,
            unsetLabel: '不选择账户',
            emptyLabel: '暂无账户',
            hiddenLabel: '已隐藏',
            moreLabel: '更多账户 +3',
            onMorePressed: () => moreTaps++,
            onSelected: (id) => picked = id,
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(BeeAccountStrip)).height, 32);
      expect(find.text('更多账户 +3'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('account-strip-more')));
      await tester.pumpAndSettle();
      expect(moreTaps, 1);
      expect(tester.takeException(), isNull);
    });

    for (final brightness in Brightness.values) {
      _layeringTest(
          'BeeAccountPicker 分组折叠、搜索自动展开及 320px 1.4x 无溢出 ($brightness)',
          (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        String? chosen;
        await tester.pumpWidget(MaterialApp(
          theme: beeTheme(brightness: brightness),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: Scaffold(
              body: SizedBox(
                height: 520,
                child: BeeAccountPicker(
                  accounts: const [
                    BeeAccountChoice(
                      id: '1',
                      name: '招商储蓄卡',
                      currency: 'CNY',
                      balance: '¥44282.50',
                      detail: '银行卡',
                      groupId: 'daily',
                      groupTitle: '日常资金',
                      groupColor: Color(0xFF1890FF),
                      groupInitiallyExpanded: true,
                    ),
                    BeeAccountChoice(
                      id: '2',
                      name: '工行三年定存',
                      currency: 'CNY',
                      balance: '¥100000.00',
                      detail: '定期存款',
                      groupId: 'investment',
                      groupTitle: '投资与储蓄',
                      groupColor: Color(0xFFF59E0B),
                      groupInitiallyExpanded: false,
                      groupCollapsedHint: '默认折叠',
                    ),
                    BeeAccountChoice(
                      id: '3',
                      name: '杭州房贷',
                      currency: 'CNY',
                      balance: '-¥485000.00',
                      detail: '贷款',
                      groupId: 'liability',
                      groupTitle: '信用与负债',
                      groupColor: Color(0xFFEF4444),
                      groupInitiallyExpanded: false,
                      groupCollapsedHint: '默认折叠',
                    ),
                  ],
                  currency: 'CNY',
                  filterByCurrency: false,
                  selected: '1',
                  searchLabel: '搜索账户',
                  emptyLabel: '暂无账户',
                  unsetLabel: '不选择账户',
                  onSelected: (v) => chosen = v,
                ),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();

        expect(find.text('招商储蓄卡'), findsOneWidget);
        expect(find.text('工行三年定存'), findsNothing);
        expect(find.text('杭州房贷'), findsNothing);
        expect(find.text('默认折叠'), findsNWidgets(2));

        // 搜索自动展开折叠分组
        await tester.enterText(find.byType(TextField), '定存');
        await tester.pumpAndSettle();
        expect(find.text('工行三年定存'), findsOneWidget);
        expect(find.text('招商储蓄卡'), findsNothing);

        await tester.enterText(find.byType(TextField), '房贷');
        await tester.pumpAndSettle();
        expect(find.text('杭州房贷'), findsOneWidget);

        await tester.tap(find.text('杭州房贷'));
        await tester.pumpAndSettle();
        expect(chosen, '3');
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('AccountSelector 智能分层、AI 草稿钉住与单次批量余额', () {
    late BeeDatabase db;
    late _CountingLocalRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = _CountingLocalRepository(db);
      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency) VALUES (1, '主账本', 'CNY')");
      for (final row in [
        "1, '招商储蓄卡', 'CNY', 0, 'bank_card', 10000.0, 0",
        "2, '微信零钱', 'CNY', 0, 'wechat', 500.0, 0",
        "3, '招商信用卡', 'CNY', 0, 'credit_card', -3000.0, 0",
        "4, '杭州房贷', 'CNY', 0, 'loan', -485000.0, 0",
        "5, '工行三年定存', 'CNY', 0, 'deposit', 100000.0, 0",
        "6, '沪深300定投户', 'CNY', 0, 'investment', 50000.0, 0",
        "7, '杭州公积金', 'CNY', 0, 'social_fund', 68400.0, 1",
        "8, '应收·老张', 'CNY', 0, 'receivable', 5000.0, 0",
      ]) {
        await db.customStatement(
            'INSERT INTO accounts (id, name, currency, hidden, type, initial_balance, exclude_from_total, ledger_id) '
            'SELECT $row, 1');
      }
    });

    tearDown(() async => db.close());

    _layeringTest('横滑条置顶日常+信用卡、末尾展示更多账户+N、点击弹出分组选择器并搜索自动展开，零 N+1 余额查询',
        (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      int? selected = 1;
      late StateSetter update;
      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: StatefulBuilder(builder: (context, setState) {
              update = setState;
              return AccountSelector(
                selectedAccountId: selected,
                ledgerId: 1,
                filterCurrency: 'CNY',
                onAccountSelected: (id) => update(() => selected = id),
              );
            }),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // 单次 SQL 批量查询余额，禁止逐账户 N+1
      expect(repo.batchBalanceCalls, 1);
      expect(repo.singleStatsCalls, 0);

      // 横滑条仅露出日常资金 + 信用卡 + 更多账户 +5
      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(find.text('微信零钱'), findsOneWidget);
      expect(find.text('招商信用卡'), findsOneWidget);
      expect(find.text('工行三年定存'), findsNothing);
      expect(find.text('杭州房贷'), findsNothing);
      expect(find.text('应收·老张'), findsNothing);

      final moreChip = find.byKey(const ValueKey('account-strip-more'));
      await tester.dragUntilVisible(
        moreChip,
        find.byType(ListView).first,
        const Offset(-160, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('更多账户 +5'), findsOneWidget);

      // 点击「更多账户 +5」打开分组选择器
      await tester.tap(moreChip);
      await tester.pumpAndSettle();
      expect(find.byType(BeeAccountPicker), findsOneWidget);

      // 日常与含信用卡的负债组展开；投资与储蓄、固定与应收默认折叠
      expect(find.text('日常资金 (2)'), findsOneWidget);
      expect(find.text('信用与负债 (2)'), findsOneWidget);
      expect(find.text('投资与储蓄 (3)'), findsOneWidget);
      expect(find.text('固定与应收 (1)'), findsOneWidget);
      expect(find.text('工行三年定存'), findsNothing);
      expect(find.text('应收·老张'), findsNothing);

      // 搜索「定存」立即自动展开折叠分组
      await tester.enterText(find.byType(TextField), '定存');
      await tester.pumpAndSettle();
      expect(find.text('工行三年定存'), findsOneWidget);
      expect(find.text('¥100000.00'), findsOneWidget);

      // 选中「工行三年定存」后自动关闭并钉入横滑条首位
      await tester.tap(find.text('工行三年定存'));
      await tester.pumpAndSettle();
      expect(find.byType(BeeAccountPicker), findsNothing);
      expect(selected, 5);
      await tester.drag(
        find.descendant(
            of: find.byType(BeeAccountStrip), matching: find.byType(ListView)),
        const Offset(300, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('工行三年定存'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('工行三年定存')).dx,
        lessThan(tester.getTopLeft(find.text('招商储蓄卡')).dx),
      );

      // 再次打开「更多账户 +4」后点击关闭按钮不应清空已选账户
      await tester.drag(
        find.descendant(
            of: find.byType(BeeAccountStrip), matching: find.byType(ListView)),
        const Offset(-300, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('account-strip-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CloseButton).last);
      await tester.pumpAndSettle();
      expect(selected, 5);
      expect(tester.takeException(), isNull);
    });

    _layeringTest('#757 AI 任务中心草稿（editingTransactionId == null）预选定存户立即钉入横滑条首位',
        (tester) async {
      tester.view.physicalSize = const Size(430, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repo),
          currentLedgerCurrencyProvider.overrideWithValue('CNY'),
          accountFeatureEnabledProvider.overrideWith((ref) async => true),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: AmountEditorSheet(
                categoryName: '理财',
                initialDate: DateTime(2026, 12, 24),
                initialAmount: 2000,
                initialAccountId: 5, // 工行三年定存（非日常）
                editingTransactionId: null, // AI 待确认草稿为新建态
                showAccountPicker: true,
                ledgerId: 1,
                onSubmit: (_) {},
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      // 非日常定存账户被无条件钉在横滑条首位，早于日常储蓄卡
      expect(find.byType(BeeAccountStrip), findsOneWidget);
      expect(find.text('工行三年定存'), findsOneWidget);
      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('工行三年定存')).dx,
        lessThan(tester.getTopLeft(find.text('招商储蓄卡')).dx),
      );
      expect(tester.takeException(), isNull);
    });

    _layeringTest('仅含贷款账户无信用卡时，信用与负债分组默认折叠且搜索房贷自动展开', (tester) async {
      // 移除信用卡，负债组仅保留贷款
      await db.customStatement('DELETE FROM accounts WHERE id = 3');

      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              height: 520,
              child: AccountSelector(
                expandedPicker: true,
                selectedAccountId: 1,
                ledgerId: 1,
                filterCurrency: 'CNY',
                onAccountSelected: (_) {},
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(find.text('信用与负债 (1)'), findsOneWidget);
      expect(find.text('杭州房贷'), findsNothing);

      await tester.enterText(find.byType(TextField), '房贷');
      await tester.pumpAndSettle();
      expect(find.text('杭州房贷'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    _layeringTest('共享账本 Editor 视角隐藏 Owner 余额并展示「共享可用」', (tester) async {
      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency, is_shared, my_role, sync_id) "
          "VALUES (2, '家庭共享账本', 'CNY', 1, 'editor', 'shared-ledger-1')");
      await db.customStatement(
          "INSERT INTO shared_ledger_accounts "
          "(ledger_sync_id, sync_id, name, account_type, currency, initial_balance, updated_at) "
          "VALUES ('shared-ledger-1', 'shared-acc-1', '家庭公用卡', 'bank_card', 'CNY', 88888.0, 1700000000)");

      await tester.pumpWidget(ProviderScope(
        overrides: [repositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SizedBox(
              height: 500,
              child: AccountSelector(
                expandedPicker: true,
                selectedAccountId: null,
                ledgerId: 2,
                filterCurrency: 'CNY',
                onAccountSelected: (_) {},
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('家庭公用卡'), findsOneWidget);
      expect(find.textContaining('共享可用'), findsOneWidget);
      expect(find.textContaining('88888'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    _layeringTest('转账选择器默认全展开 4 大分组，投资/定存/应收/贷款全部开放互转', (tester) async {
      tester.view.physicalSize = const Size(430, 960);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // 所有非隐藏 14 类账户均可参与转账
      for (final account in await repo.getAllAccounts()) {
        expect(
          isTransferInlineAccountEligible(account,
              pinnedIds: const {}, editing: false),
          isTrue,
          reason: '${account.type} should be eligible for transfers',
        );
      }

      final cnyLedger = Ledger(
        id: 1,
        name: '主账本',
        currency: 'CNY',
        type: 'personal',
        createdAt: DateTime(2026, 1, 1),
        myRole: 'owner',
        memberCount: 1,
        isShared: false,
        monthStartDay: 1,
      );

      await tester.pumpWidget(ProviderScope(
        overrides: [
          repositoryProvider.overrideWithValue(repo),
          currentLedgerProvider
              .overrideWith((ref) => Stream<Ledger?>.value(cnyLedger)),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TransferForm(onTransferComplete: () {}),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      final rows = find.descendant(
        of: find.byType(BeeTransferAccountPair),
        matching: find.byType(BeeMenuRow),
      );
      await tester.tap(rows.first);
      await tester.pumpAndSettle();

      expect(find.byType(BeeAccountPicker), findsOneWidget);
      expect(find.text('日常资金 (2)'), findsOneWidget);
      expect(find.text('信用与负债 (2)'), findsOneWidget);
      expect(find.text('投资与储蓄 (3)'), findsOneWidget);
      expect(find.text('固定与应收 (1)'), findsOneWidget);
      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(find.text('杭州房贷'), findsOneWidget);
      expect(find.text('沪深300定投户'), findsOneWidget);
      expect(find.text('工行三年定存'), findsOneWidget);
      expect(find.text('应收·老张'), findsOneWidget);
      expect(find.text('默认折叠'), findsNothing);

      // 选储蓄卡为转出，再选工行三年定存为转入
      await tester.tap(find.text('招商储蓄卡'));
      await tester.pumpAndSettle();
      await tester.tap(rows.last);
      await tester.pumpAndSettle();
      expect(find.text('工行三年定存'), findsOneWidget);
      await tester.tap(find.text('工行三年定存'));
      await tester.pumpAndSettle();
      expect(find.text('招商储蓄卡'), findsOneWidget);
      expect(find.text('工行三年定存'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
