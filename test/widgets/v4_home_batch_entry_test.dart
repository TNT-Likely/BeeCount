import 'dart:async';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/data/repositories/transaction_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/modules/recording/recording.dart';
import 'package:beecount/pages/transaction/search/bindings/transaction_search.dart';
import 'package:beecount/pages/transaction/search_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/providers/recording/change_notes_provider.dart';
import 'package:beecount/pages/shared/transactions/transaction_list_item.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LocalSync extends LocalOnlySyncService {
  final changedLedgers = <int>[];

  @override
  void markLocalChanged({required int ledgerId}) =>
      changedLedgers.add(ledgerId);
}

class _RejectNotes extends Fake implements TransactionRepository {
  int calls = 0;

  @override
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  }) async {
    calls++;
    throw StateError('synthetic failure');
  }
}

void main() {
  late BeeDatabase db;
  late LocalRepository repo;
  late ProviderContainer container;
  late _LocalSync sync;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'生活','CNY'),(2,'旅行','USD')");
    for (final id in [1, 1, 2]) {
      await repo.addTransaction(
          ledgerId: id,
          type: 'expense',
          amount: id * 10,
          happenedAt: DateTime(2026, 10, 24),
          note: '账本$id的记录');
    }
    sync = _LocalSync();
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWith((ref) => repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      currentLedgerProvider.overrideWith((ref) => repo.watchLedger(1)),
      syncServiceProvider.overrideWithValue(sync),
      accountFeatureEnabledProvider.overrideWith((ref) async => true),
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> open(WidgetTester tester,
      {bool batch = true,
      bool filter = false,
      double scale = 1,
      ProviderContainer? scope,
      TransactionSearchFilter initialFilter =
          const TransactionSearchFilter()}) async {
    await tester.pumpWidget(UncontrolledProviderScope(
        container: scope ?? container,
        child: MaterialApp(
            theme: beeTheme(),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SearchPage(
                                    initialBatchMode: batch,
                                    initialFilter: initialFilter,
                                    initialOpenFilter: filter))),
                        child: const Text('打开明细')))))));
    await tester.tap(find.text('打开明细'));
    await tester.pumpAndSettle();
  }

  Future<void> swipeDelete(WidgetTester tester) async {
    await tester.drag(
        find.byType(TransactionListItem).first, const Offset(-140, 0));
    await tester.pumpAndSettle();
    await tester.tap(
        find.byKey(const ValueKey('transaction-swipe-delete')).hitTestable());
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    expect(find.text(l.deleteConfirmTitle), findsOneWidget);
  }

  testWidgets('标签筛选结果左滑删除只移除确认的记录，并保留筛选条件', (tester) async {
    final tag = await repo.createTag(name: '待报销', color: '#219c9c');
    await repo.addTagToTransaction(transactionId: 1, tagId: tag);
    await open(tester,
        batch: false, initialFilter: TransactionSearchFilter(tagId: tag));
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    final row = find.byType(TransactionListItem);
    expect(row, findsOneWidget);

    await swipeDelete(tester);
    await tester.tap(find.text(l.commonCancel));
    await tester.pumpAndSettle();
    expect(await repo.getTransactionById(1), isNotNull);
    await swipeDelete(tester);
    await tester.tap(find.text(l.commonConfirm));
    await tester.pumpAndSettle();
    expect(find.text(l.ledgersDeleted), findsOneWidget);
    expect(await repo.getTransactionById(1), isNull);
    expect(await repo.getTransactionById(2), isNotNull);
    expect(await repo.getTransactionById(3), isNotNull);
    expect(row, findsNothing);
    expect(find.textContaining('待报销'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('左滑后修改关键词，替换到同一位置的交易不保留删除按钮', (tester) async {
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 15,
        happenedAt: DateTime(2026, 10, 25),
        note: '午餐');
    await open(tester,
        batch: false,
        initialFilter: const TransactionSearchFilter(kind: 'expense'));
    final rows = find.byType(TransactionListItem);
    final delete =
        find.byKey(const ValueKey('transaction-swipe-delete')).hitTestable();
    expect(tester.widget<TransactionListItem>(rows.first).title, '午餐');
    await tester.drag(rows.first, const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(delete, findsOneWidget);

    await tester.enterText(find.byType(TextField), '账本1');
    await tester.pumpAndSettle();
    expect(tester.widget<TransactionListItem>(rows.first).title, '账本1的记录');
    expect(delete, findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('左滑确认前记录已被移除，提示选择已变更并保留其他记录', (tester) async {
    final tag = await repo.createTag(name: '待报销', color: '#219c9c');
    await repo.addTagToTransaction(transactionId: 1, tagId: tag);
    await open(tester,
        batch: false, initialFilter: TransactionSearchFilter(tagId: tag));
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await swipeDelete(tester);
    await repo.deleteTransaction(1);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.commonConfirm));
    await tester.pumpAndSettle();
    expect(find.text(l.transactionMoveChanged), findsOneWidget);
    expect(find.byType(TransactionListItem), findsNothing);
    expect(await repo.getTransactionById(2), isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('左滑删除弹窗期间切换账本，确认也不删除原记录', (tester) async {
    await open(tester,
        batch: false,
        initialFilter: const TransactionSearchFilter(kind: 'expense'));
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await swipeDelete(tester);
    container.read(currentLedgerIdProvider.notifier).state = 2;
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.commonConfirm));
    await tester.pumpAndSettle();
    expect(await repo.getTransactionsByLedger(1), hasLength(2));
    expect(await repo.getTransactionsByLedger(2), hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('首页直接批量入口不要求关键词，展示当前账本并可退出，实时新增同步刷新', (tester) async {
    await open(tester);
    expect(find.byType(TransactionListItem), findsNWidgets(2));
    await tester.drag(
        find.byType(TransactionListItem).first, const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('transaction-swipe-delete')), findsNothing);
    final l10n = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    expect(find.text(l10n.v4SearchSelected(0)), findsOneWidget);
    await tester.tap(find.text(l10n.searchSelectAll).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.v4SearchSelected(2)), findsOneWidget);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'income',
        amount: 5,
        happenedAt: DateTime(2026, 10, 24),
        note: '实时新增');
    await tester.pumpAndSettle();
    expect(find.text(l10n.v4SearchSelected(2)), findsOneWidget);
    expect(find.textContaining(l10n.searchResultsCount(3)), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.searchExitBatchMode));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsNothing);
    expect((await repo.getCountsForLedger(ledgerId: 1)).txCount, 3);
    expect((await repo.getCountsForLedger(ledgerId: 2)).txCount, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('批量空账本仍有退出操作，普通搜索保留无关键词提示', (tester) async {
    container.read(currentLedgerIdProvider.notifier).state = 99;
    await open(tester);
    final l10n = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    expect(find.text(l10n.v4SearchSelected(0)), findsOneWidget);
    expect(find.byTooltip(l10n.searchExitBatchMode), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.searchExitBatchMode));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await open(tester, batch: false);
    expect(find.text(l10n.searchNoInput), findsOneWidget);
    expect(find.byType(TransactionListItem), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
  testWidgets('批量列表将真实转账作为中性金额，保留双账户与原有标记', (tester) async {
    final from =
        await repo.createAccount(ledgerId: 1, name: '转出账户', currency: 'CNY');
    final to =
        await repo.createAccount(ledgerId: 1, name: '转入账户', currency: 'CNY');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'transfer',
        amount: 25,
        accountId: from,
        toAccountId: to,
        happenedAt: DateTime(2026, 10, 24),
        excludeFromStats: true,
        excludeFromBudget: true);
    await open(tester);
    expect(find.text('25.00', findRichText: true), findsOneWidget);
    expect(find.text('+25.00', findRichText: true), findsNothing);
    expect(find.textContaining('转出账户 → 转入账户'), findsOneWidget);
    final transfer = tester
        .widgetList<BeeTransactionRow>(find.byType(BeeTransactionRow))
        .singleWhere((row) => row.kind == BeeTransactionKind.transfer);
    expect(transfer.statusLabels, hasLength(2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  Future<AppLocalizations> editNotes(WidgetTester tester, String text,
      {ProviderContainer? scope}) async {
    await open(tester, scope: scope);
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await tester.tap(find.text(l.searchSelectAll).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.searchBatchSetNote));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), text);
    return l;
  }

  void expectRefreshes(int count) {
    expect(container.read(statsRefreshProvider), count);
    expect(container.read(budgetRefreshProvider), count);
    expect(container.read(tagListRefreshProvider), count);
    expect(sync.changedLedgers, List.filled(count, 1));
  }

  testWidgets('批量备注取消保留选择，确认空白时每笔仅清空一次且整批只刷新一次', (tester) async {
    repo = LocalRepository(db, changeTracker: ChangeTracker(db));
    final before = await repo.getTransactionsByLedger(1);
    final l = await editNotes(tester, '未确认的输入');
    await tester.tap(find.widgetWithText(BeeButton, l.commonCancel));
    await tester.pumpAndSettle();
    expect(await repo.getTransactionsByLedger(1), before);
    expect(await db.select(db.localChanges).get(), isEmpty);
    expect(find.text(l.v4SearchSelected(2)), findsOneWidget);
    expectRefreshes(0);

    await tester.tap(find.text(l.searchBatchSetNote));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.widgetWithText(BeeButton, l.commonConfirm));
    await tester.pumpAndSettle();
    expect((await repo.getTransactionsByLedger(1)).map((t) => t.note),
        [null, null]);
    expect((await db.select(db.localChanges).get()).map((c) => c.entityId),
        unorderedEquals([1, 2]));
    expect(find.text(l.v4SearchSelected(0)), findsOneWidget);
    expectRefreshes(1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('批量备注只调用一次注入的操作，失败保留选择且不刷新或唤醒同步', (tester) async {
    final before = await repo.getTransactionsByLedger(1);
    final writer = _RejectNotes();
    final scope = ProviderContainer(parent: container, overrides: [
      changeNotesProvider.overrideWithValue(ChangeNotes(writer)),
    ]);
    addTearDown(scope.dispose);
    final l = await editNotes(tester, '整批拒绝', scope: scope);
    await tester.tap(find.widgetWithText(BeeButton, l.commonConfirm));
    await tester.pumpAndSettle();
    expect(writer.calls, 1);
    expect(await repo.getTransactionsByLedger(1), before);
    expect(find.text(l.v4SearchSelected(2)), findsOneWidget);
    expect(
        tester.widget<BeeBatchActionBar>(find.byType(BeeBatchActionBar)).busy,
        isFalse);
    expectRefreshes(0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('批量备注弹窗期间仓储切换，即使账本和交易 ID 相同也拒绝旧选择', (tester) async {
    final before = await repo.getTransactionsByLedger(1);
    final l = await editNotes(tester, '旧作用域的输入');
    repo = LocalRepository(db, changeTracker: ChangeTracker(db));
    container.invalidate(repositoryProvider);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(BeeButton, l.commonConfirm));
    await tester.pumpAndSettle();
    expect(await repo.getTransactionsByLedger(1), before);
    expect(await db.select(db.localChanges).get(), isEmpty);
    expectRefreshes(0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('批量备注提交前页面被移除，提交后仍只刷新和唤醒同步一次', (tester) async {
    final l = await editNotes(tester, '离页后提交');
    final locked = Completer<void>(), release = Completer<void>();
    final lock = db.transaction(() {
      locked.complete();
      return release.future;
    });
    await locked.future;
    try {
      await tester.tap(find.widgetWithText(BeeButton, l.commonConfirm));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
          tester.widget<BeeBatchActionBar>(find.byType(BeeBatchActionBar)).busy,
          isTrue);
      expectRefreshes(0);
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      release.complete();
      await lock;
    }
    await tester.pumpAndSettle();
    expect((await repo.getTransactionsByLedger(1)).map((t) => t.note),
        ['离页后提交', '离页后提交']);
    expectRefreshes(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('真实批量备注入口只修改备注，不丢外币快照、共享引用与附件', (tester) async {
    final id = await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 12,
        currencyCode: 'USD',
        nativeAmount: 85.2,
        categorySyncIdOverride: 'shared-category',
        accountSyncIdOverride: 'shared-account',
        happenedAt: DateTime(2026, 10, 24, 12, 34, 56),
        note: '外币旧备注',
        excludeFromStats: true,
        excludeFromBudget: true);
    final attachment = await repo.createAttachment(
        transactionId: id, fileName: 'synthetic.png', fileSize: 20);
    final before = (await repo.getTransactionById(id))!.toJson();
    final l10n = await editNotes(tester, '统一备注');
    await tester.tap(find.widgetWithText(BeeButton, l10n.commonConfirm));
    await tester.pumpAndSettle();
    expect((await repo.getTransactionById(id))!.toJson(),
        {...before, 'note': '统一备注'});
    expect((await repo.getAttachmentById(attachment))!.fileSize, 20);
    expect(find.text(l10n.v4SearchSelected(0)), findsOneWidget);
    expect(await repo.getTransactionsByLedger(2), hasLength(1));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('小屏大字筛选使用规范弹窗，取消不应用输入或修改账单', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final before = await repo.getTransactionsByLedger(1);
    await open(tester, batch: false, filter: true, scale: 1.4);
    expect(find.byType(BeeDialog), findsOneWidget);
    final dialogL10n =
        AppLocalizations.of(tester.element(find.byType(SearchPage)));
    expect(find.widgetWithText(BeeButton, dialogL10n.commonConfirm),
        findsOneWidget);
    final fields = find.descendant(
        of: find.byType(BeeDialog), matching: find.byType(TextField));
    expect(fields, findsNWidgets(2));
    await tester.enterText(fields.first, '100');
    final l10n = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text(l10n.commonCancel)));
    await tester.pumpAndSettle();
    expect(find.byType(BeeDialog), findsNothing);
    expect(find.text(l10n.searchNoInput), findsOneWidget);
    expect(await repo.getTransactionsByLedger(1), before);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
  testWidgets('小屏大字批量操作始终贴底，滚动只移动结果且无选择时禁用', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (var i = 0; i < 20; i++) {
      await repo.addTransaction(
          ledgerId: 1,
          type: 'expense',
          amount: i + 1,
          happenedAt: DateTime(2026, 10, 24),
          note: '滚动$i');
    }
    await open(tester, scale: 1.4);
    final bar = find.byType(BeeBatchActionBar);
    final rect = tester.getRect(bar);
    expect(rect.bottom, 568);
    expect(
        tester
            .widgetList<TextButton>(
                find.descendant(of: bar, matching: find.byType(TextButton)))
            .every((b) => b.onPressed == null),
        isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(bar), rect);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
  testWidgets('批量标签默认追加，选择和预览可取消，确认只改当前账本关联', (tester) async {
    final tag = await repo.createTag(name: '周末', color: '#219c9c');
    final before = await repo.getTransactionsByLedger(1);
    await open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await tester.tap(find.text(l.searchSelectAll));
    await tester.pumpAndSettle();
    Future<void> begin() async {
      await tester.tap(find.text(l.v4SearchSetTags));
      await tester.pumpAndSettle();
      expect(find.byType(BeeSheet), findsOneWidget);
      expect(
          tester
              .widget<BeeChoiceChip>(
                  find.widgetWithText(BeeChoiceChip, l.tagAppend))
              .selected,
          isTrue);
      expect(
          tester
              .widget<BeeButton>(find.widgetWithText(BeeButton, l.tagAppend))
              .onPressed,
          isNull);
    }

    Future<void> choose({bool cancel = false}) async {
      await tester.tap(find.text(l.tagSelectTitle).last);
      await tester.pumpAndSettle();
      expect(find.byType(BeeTagPicker), findsOneWidget);
      await tester.tap(find.text('周末').last);
      await tester.pumpAndSettle();
      await tester.tap(cancel
          ? find.byType(CloseButton).last
          : find.descendant(
              of: find.byType(BeeTagPicker),
              matching: find.text(l.commonConfirm)));
      await tester.pumpAndSettle();
    }

    Future<void> unchanged() async {
      for (final tx in before) {
        expect(await repo.getTagsForTransaction(tx.id), isEmpty);
      }
      expect(await repo.getTransactionsByLedger(1), before);
    }

    await begin();
    await choose(cancel: true);
    await unchanged();
    await choose();
    expect(
        find.text(
            '${l.tagTransactionCount(before.length)}   +${before.length}   −0'),
        findsOneWidget);
    await unchanged();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await unchanged();
    await begin();
    await choose();
    await tester.tap(find.widgetWithText(BeeButton, l.tagAppend));
    await tester.pumpAndSettle();
    for (final tx in before) {
      expect((await repo.getTagsForTransaction(tx.id)).single.id, tag);
    }
    expect(await repo.getTransactionsByLedger(1), before);
    expect(await repo.getTagsForTransaction(3), isEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
  testWidgets('搜索分类筛选传递账本范围，只显示共享拥有者分类并保留负数身份', (tester) async {
    await repo.createCategory(name: '个人私有分类', kind: 'expense');
    await db.customStatement(
        "UPDATE ledgers SET sync_id='filter-ledger',is_shared=1,my_role='editor' WHERE id=1");
    await db.customStatement(
        "INSERT INTO shared_ledger_categories(ledger_sync_id,sync_id,name,kind,icon,level,sort_order,updated_at) VALUES('filter-ledger','filter-parent','共享筛选父类','expense','restaurant',1,0,1792713600)");
    await db.customStatement(
        "INSERT INTO shared_ledger_categories(ledger_sync_id,sync_id,name,kind,icon,level,parent_sync_id,sort_order,updated_at) VALUES('filter-ledger','filter-child','共享筛选子类','expense','coffee',2,'filter-parent',0,1792713600)");
    final before = await db.select(db.transactions).get();
    await open(tester, batch: false, filter: true);
    final l = AppLocalizations.of(tester.element(find.byType(SearchPage)));
    await tester.tap(find.widgetWithText(BeeMenuRow, l.searchCategoryFilter));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(RecordingCategoryTile, '个人私有分类'), findsNothing);
    expect(
        find.widgetWithText(RecordingCategoryTile, '共享筛选父类'), findsOneWidget);
    await tester.tap(find.widgetWithText(RecordingSubcategoryChip, '共享筛选子类'));
    await tester.pumpAndSettle();
    expect(find.text('共享筛选子类'), findsOneWidget);
    await tester.tap(find.text(l.commonConfirm));
    await tester.pumpAndSettle();
    expect(find.text('共享筛选子类'), findsOneWidget);
    expect(await db.select(db.transactions).get(), before);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
