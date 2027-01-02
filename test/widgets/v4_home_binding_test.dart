import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:beecount/pages/main/home/bindings/transaction_list.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/pages/shared/transactions/transaction_list_item.dart';
import 'dart:convert';
import 'dart:io';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/budget_repository.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/models/home_transaction_preview.dart';
import 'package:beecount/pages/main/home/widgets/home_journal.dart';
import 'package:beecount/pages/main/home/widgets/home_overview.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/pages/shared/branding/bee_artwork.dart';
import 'package:beecount/pages/shared/appearance/primary_header.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_list_view/flutter_list_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HomeRecordingRepository extends LocalRepository {
  _HomeRecordingRepository(super.db);

  Completer<void>? releaseNewRow;

  @override
  Stream<List<TransactionRowData>> watchTransactionsWithCategoryAll(
      {int? ledgerId}) {
    final rows = super.watchTransactionsWithCategoryAll(ledgerId: ledgerId);
    final gate = releaseNewRow;
    if (gate == null) return rows;
    return rows.asyncMap((items) async {
      if (items.any((item) => item.t.amount == 7)) await gate.future;
      return items;
    });
  }
}

void main() {
  late BeeDatabase db;
  late _HomeRecordingRepository repo;
  late ProviderContainer container;
  final events = <String>[];
  final contract = jsonDecode(
          File('test/fixtures/v4-home-design-geometry.json').readAsStringSync())
      as Map<String, dynamic>;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    events.clear();
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = _HomeRecordingRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'日常生活','CNY')");
    await repo.addTransaction(
        ledgerId: 1,
        type: 'income',
        amount: 12000,
        happenedAt: DateTime(2026, 10, 20));
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 3286.5,
        happenedAt: DateTime(2026, 10, 20));
    container = ProviderContainer(overrides: [
      headerSkinsEnabledProvider.overrideWith((_) => true),
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      currentLedgerProvider.overrideWith(
          (ref) => repo.watchLedger(ref.watch(currentLedgerIdProvider))),
      selectedMonthProvider.overrideWith((ref) => DateTime(2026, 10)),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
      budgetOverviewProvider.overrideWith((ref) async => BudgetOverview(
          totalBudget: BudgetUsage(used: 3286.5, budget: 5000),
          categoryBudgets: const [],
          daysRemaining: 10,
          dailyAvailable: 171.35)),
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> open(WidgetTester tester,
      {Size size = const Size(398, 844),
      double scale = 1,
      bool brandControl = false}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    padding: const EdgeInsets.only(top: 37, bottom: 24),
                    textScaler: TextScaler.linear(scale)),
                child: child!),
            home: Scaffold(
                body: Container(
                    decoration: BoxDecoration(border: Border.all()),
                    child: Column(children: [
                      PrimaryHeader(
                          title: '',
                          showTitleSection: false,
                          padding: const EdgeInsets.fromLTRB(17, 6, 17, 8),
                          content: HomeOverview(
                              onLedgerTap: () => events.add('ledger'),
                              onMonthTap: () => events.add('month'),
                              actions: [
                                if (brandControl)
                                  Consumer(
                                      builder: (context, ref, _) => TextButton(
                                          onPressed: () => setHomeBrandVisible(
                                              ref,
                                              !ref.read(
                                                  homeBrandVisibleProvider)),
                                          child: const Text('切换品牌')))
                              ])),
                      Expanded(
                          child: HomeJournalFrame(
                              onCalendar: () => events.add('calendar'),
                              onFilter: () => events.add('filter'),
                              onBatch: () => events.add('batch'),
                              child: const SizedBox.expand())),
                    ]))))));
    await tester.pumpAndSettle();
  }

  testWidgets('金额简写偏好切换立即更新首页汇总', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    expect(tester.widget<BeeSummaryCard>(find.byType(BeeSummaryCard)).income,
        '12,000.00');
    container.read(compactAmountProvider.notifier).state = true;
    await tester.pump();
    expect(tester.widget<BeeSummaryCard>(find.byType(BeeSummaryCard)).income,
        '1.2万');
    container.read(compactAmountProvider.notifier).state = false;
    await tester.pump();
    expect(tester.widget<BeeSummaryCard>(find.byType(BeeSummaryCard)).income,
        '12,000.00');
  });

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 398.0]) {
    testWidgets('首页分类图标与星期表头共用左边界 $width', (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final interval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      addTearDown(() =>
          VisibilityDetectorController.instance.updateInterval = interval);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              theme: beeTheme(),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const HomePage())));
      await tester.pumpAndSettle();
      for (var i = 0;
          i < 40 &&
              find
                  .byType(BeeTransactionRow, skipOffstage: false)
                  .evaluate()
                  .isEmpty;
          i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      final header =
          find.byType(BeeTransactionDayHeader, skipOffstage: false).first;
      final title = tester.widget<BeeTransactionDayHeader>(header).title;
      final titleBox = tester.getRect(find.descendant(
          of: header, matching: find.text(title, skipOffstage: false)));
      final row = tester.widget<BeeTransactionRow>(
          find.byType(BeeTransactionRow, skipOffstage: false).first);
      final icon = tester.getRect(find.byWidget(row.icon, skipOffstage: false));
      // A 34px icon is centered in its unchanged 36px category tap target.
      expect(icon.left, closeTo(titleBox.left + 1, .1));
      expect(icon.width, 34);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  for (final dark in [false, true]) {
    testWidgets('全部明细行只透过一层共享材质 dark=$dark', (t) async {
      const backdrop = Color(0xff336699);
      final boundary = GlobalKey();
      t.view.physicalSize = const Size(398, 1000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final interval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      addTearDown(() =>
          VisibilityDetectorController.instance.updateInterval = interval);
      final recent =
          await repo.getRecentTransactionsWithCategory(ledgerId: 1, limit: 20);
      final details = recent
          .map((row) => (
                t: row.t,
                category: row.category,
                account: row.account,
                toAccount: row.toAccount,
                tags: <Tag>[],
                attachmentCount: 0,
                accountName: row.account?.name,
                toAccountName: row.toAccount?.name,
              ))
          .toList();
      final list = TransactionList(
          transactionsWithDetails: details,
          flatSurface: true,
          hideAmounts: false,
          ledgerId: 1);
      final page = Center(
          child: SizedBox(
              width: 364, height: 300, child: BeeSurface(child: list)));
      final material = BeePageMaterial(enabled: true, child: page);
      final imageHost = RepaintBoundary(
          key: boundary, child: ColoredBox(color: backdrop, child: material));
      await t.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              theme: beeTheme(
                  brightness: dark ? Brightness.dark : Brightness.light),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: imageHost)));
      await t.pumpAndSettle();
      for (var i = 0;
          i < 40 &&
              find
                  .byType(BeeTransactionRow, skipOffstage: false)
                  .evaluate()
                  .isEmpty;
          i++) {
        await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 16));
      }
      final row = find.byType(BeeTransactionRow, skipOffstage: false).first;
      final tile = find
          .ancestor(
              of: row,
              matching: find.byWidgetPredicate(
                  (w) => w is Container && w.key.toString().contains('tx-'),
                  skipOffstage: false))
          .first;
      expect((t.widget<Container>(tile).decoration! as BoxDecoration).color,
          Colors.transparent);
      final origin = t.getTopLeft(find.byKey(boundary));
      final rect = t.getRect(tile).shift(-origin);
      final surface = BeeCardTheme.of(t.element(row)).surface;
      final expected = Color.alphaBlend(surface, backdrop);
      final color = await t.runAsync(() async {
        final box = boundary.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await box.toImage(pixelRatio: 1);
        final bytes =
            (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!
                .buffer
                .asUint8List();
        final offset =
            (rect.center.dy.floor() * image.width + rect.left.floor() + 39) * 4;
        final value = Color.fromARGB(bytes[offset + 3], bytes[offset],
            bytes[offset + 1], bytes[offset + 2]);
        image.dispose();
        return value;
      });
      expect((color!.r - expected.r).abs(), lessThanOrEqualTo(1 / 255));
      expect((color.g - expected.g).abs(), lessThanOrEqualTo(1 / 255));
      expect((color.b - expected.b).abs(), lessThanOrEqualTo(1 / 255));
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('首页真实汇总与 HTML 区域对齐，默认显示品牌且入口独立', (tester) async {
    await open(tester);
    final identity = tester.getRect(find.byType(BeeHomeIdentity));
    final summary = tester.getRect(find.byType(BeeSummaryCard));
    final header = tester.getRect(find.byType(BeeTransactionStreamHeader));
    final expected = contract['boxes'] as Map<String, dynamic>;
    expect(identity.top, closeTo(expected['topbar']['y'] as num, 1));
    expect(identity.height, 64);
    expect(summary.left, expected['summary']['x']);
    expect(summary.top, closeTo(expected['summary']['y'] as num, 1));
    expect(summary.width, expected['summary']['width']);
    expect(summary.height, closeTo(expected['summary']['height'] as num, 1.5));
    expect(header.top, closeTo(expected['streamHeader']['y'] as num, 1.5));
    expect(find.byType(BeeIcon), findsOneWidget);
    expect(find.text('蜜蜂记账'), findsOneWidget);
    expect(find.text('2笔'), findsOneWidget);
    expect(find.text('12,000.00'), findsOneWidget);
    expect(find.textContaining('5,000.00'), findsOneWidget);
    await tester.tap(find.text('日常生活'));
    await tester.tap(find.text('2026年 10月'));
    await tester.tap(find.bySemanticsLabel('日历'));
    await tester.tap(find.bySemanticsLabel('筛选'));
    await tester.tap(find.text('批量'));
    expect(events, ['ledger', 'month', 'calendar', 'filter', 'batch']);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  for (final skin in ['anniversary', 'anniv_cake']) {
    for (final dark in [false, true]) {
      testWidgets('首页整页原画与共享材质不挤压首卡 $skin dark=$dark', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        container.read(headerSkinProvider.notifier).state = skin;
        container.read(skinAnimationEnabledProvider.notifier).state = false;
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
                builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(padding: const EdgeInsets.only(top: 37)),
                    child: child!),
                theme: beeTheme(
                    brightness: dark ? Brightness.dark : Brightness.light),
                locale: const Locale('zh'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const HomePage())));
        await tester.pumpAndSettle();
        final artwork = tester
            .widget<HeaderSkinPageArtwork>(find.byType(HeaderSkinPageArtwork));
        expect(artwork.role, HeaderSkinPageRole.home);
        expect(artwork.skin.id, skin);
        expect(artwork.dark, dark);
        expect(tester.getSize(find.byType(HeaderSkinPageArtwork)),
            const Size(320, 568));
        final summary = find.byType(BeeSummaryCard);
        expect(tester.widget<BeeSummaryCard>(summary).background, isNull,
            reason: '首卡不再有独立渐变遮罩，统一消费页面材质');
        expect(BeeCardTheme.of(tester.element(summary)).surface.a,
            closeTo(.4, .001));
        final original = tester.getRect(summary);
        container.read(headerSkinProvider.notifier).state = 'none';
        await tester.pumpAndSettle();
        expect(tester.getRect(summary), original);
        expect(find.byType(HeaderSkinPageArtwork), findsNothing);
        expect(tester.takeException(), isNull);
        await close(tester);
      });
    }
  }

  testWidgets('首页隐私同时隐藏月汇总与预算金额，保留笔数', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('隐藏金额'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3,286.5', findRichText: true), findsNothing);
    expect(find.textContaining('1,713.5'), findsNothing);
    expect(find.textContaining('5,000'), findsNothing);
    expect(find.text('2笔'), findsOneWidget);
    expect(container.read(hideAmountsProvider), isTrue);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  for (final scale in [1.0, 1.4]) {
    testWidgets('首页小屏与大字体布局无溢出 $scale', (tester) async {
      await open(tester, size: const Size(320, 568), scale: scale);
      expect(find.byType(BeeTransactionStreamHeader), findsOneWidget);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('首页品牌选择写入偏好，重新读取后仍可切换', (tester) async {
    await open(tester, brandControl: true);
    expect(find.byType(BeeIcon), findsOneWidget);
    await tester.tap(find.text('切换品牌'));
    await tester.pumpAndSettle();
    expect(find.byType(BeeIcon), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('v4_home_show_brand'), isFalse);
    container.read(homeBrandVisibleProvider.notifier).state = true;
    container.invalidate(homeBrandPreferenceInitProvider);
    await tester.pumpAndSettle();
    expect(find.byType(BeeIcon), findsNothing);
    await tester.tap(find.text('切换品牌'));
    await tester.pumpAndSettle();
    expect(prefs.getBool('v4_home_show_brand'), isTrue);
    expect(find.byType(BeeIcon), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('首页真实列表收到空流时不回退到旧启动缓存', (tester) async {
    tester.view.physicalSize = const Size(398, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final interval = VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
        () => VisibilityDetectorController.instance.updateInterval = interval);
    final recent =
        await repo.getRecentTransactionsWithCategory(ledgerId: 1, limit: 20);
    expect(recent, hasLength(2));
    container.read(cachedTransactionsProvider.notifier).state = recent
        .map((row) => (
              t: row.t,
              category: row.category,
              account: row.account,
              toAccount: row.toAccount,
              tags: <Tag>[],
              attachmentCount: 0,
              accountName: row.account?.name,
              toAccountName: row.toAccount?.name,
            ))
        .toList();
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomePage())));
    await tester.pumpAndSettle();
    for (var i = 0;
        i < 20 &&
            find
                    .byType(TransactionListItem, skipOffstage: false)
                    .evaluate()
                    .length !=
                2;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 20));
    }
    // 该自定义 sliver 未实现 debugVisitOnstageChildren，显式遍历并核对绘制位置。
    expect(find.byType(TransactionListItem, skipOffstage: false),
        findsNWidgets(2));
    final viewport = tester.getRect(find.byType(TransactionList));
    for (final row
        in find.byType(TransactionListItem, skipOffstage: false).evaluate()) {
      expect(
          tester
              .getRect(find.byWidget(row.widget, skipOffstage: false))
              .overlaps(viewport),
          isTrue);
    }
    for (final row in recent) {
      await repo.deleteTransaction(row.t.id);
    }
    await tester.pumpAndSettle();
    for (var i = 0;
        i < 20 &&
            find
                .byType(TransactionListItem, skipOffstage: false)
                .evaluate()
                .isNotEmpty;
        i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(find.byType(TransactionListItem, skipOffstage: false), findsNothing);
    final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));
    expect(find.text(l10n.homeNoRecords), findsOneWidget);
    // 启动缓存有意保留为旧值，验证真实空流的优先级而非清缓存掩盖问题。
    expect(container.read(cachedTransactionsProvider), hasLength(2));
    expect((await repo.getCountsForLedger(ledgerId: 1)).txCount, 0);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('首页键盘压缩后恢复仍复用列表订阅并显示新账单', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(398, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final interval = VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
        () => VisibilityDetectorController.instance.updateInterval = interval);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomePage())));
    await tester.pumpAndSettle();
    final listState = tester.state<TransactionListState>(
        find.byType(TransactionList, skipOffstage: false));
    // A note keyboard can reduce the covered Home route below the compact
    // layout boundary. Returning from the editor restores the full height.
    for (final height in [568.0, 900.0, 568.0, 900.0]) {
      tester.view.physicalSize = Size(398, height);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
          tester.state<TransactionListState>(
              find.byType(TransactionList, skipOffstage: false)),
          same(listState));
    }
    final id = await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 32.5,
        happenedAt: DateTime(2026, 10, 25),
        note: '键盘返回后真实新增');
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 20));
      final list = tester.widget<TransactionList>(
          find.byType(TransactionList, skipOffstage: false));
      if (list.transactions!.any((row) => row.t.id == id)) break;
    }
    final list = tester.widget<TransactionList>(
        find.byType(TransactionList, skipOffstage: false));
    expect(list.transactions!.map((row) => row.t.id), contains(id));
    expect(list.transactions, hasLength(3));
    expect((await repo.getTransactionById(id))!.amount, 32.5);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  for (final compact in [false, true]) {
    testWidgets('新记账后首页回到最新流水，取消记账保留浏览位置 ${compact ? '小屏再记一笔' : '标准屏保存'}',
        (tester) async {
      tester.view.physicalSize =
          compact ? const Size(320, 568) : const Size(398, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final categoryId = await repo.createCategory(
          name: '验收餐饮', kind: 'expense', sortOrder: 0);
      for (var i = 0; i < 30; i++) {
        await repo.addTransaction(
            ledgerId: 1,
            type: 'expense',
            categoryId: categoryId,
            amount: 1,
            note: '旧流水 $i',
            happenedAt: DateTime(2020, 1, 31 - i));
      }
      final interval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      final releaseNewRow = repo.releaseNewRow = Completer<void>();
      try {
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: beeTheme(),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: const HomePage(),
                bottomNavigationBar: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => const TransactionEditorPage(
                              initialKind: 'expense')),
                    ),
                    child: const Text('记账'),
                  ),
                ),
              ),
            )));
        await tester.pumpAndSettle();
        final journal = find.byType(FlutterListView);
        final list = tester.widget<FlutterListView>(journal).controller!;
        final page = tester
            .widget<BeeHomeLayout>(find.byType(BeeHomeLayout))
            .controller!;
        if (compact) {
          expect(page.hasClients, isTrue);
          page.jumpTo(page.position.maxScrollExtent);
          await tester.pumpAndSettle();
        }
        await tester.drag(journal, const Offset(0, -450));
        await tester.pumpAndSettle();
        expect(list.offset, greaterThan(0));
        final oldOffset = list.offset;
        final oldPageOffset = compact ? page.offset : 0.0;

        Future<void> begin() async {
          await tester.tap(find.text('记账'));
          await tester.pumpAndSettle();
          expect(find.byType(TransactionEditorPage), findsOneWidget);
        }

        Future<void> back() async {
          final editor = tester.element(find.byType(TransactionEditorPage));
          Navigator.of(editor).maybePop();
          await tester.pumpAndSettle();
        }

        await begin();
        await back();
        expect(list.offset, closeTo(oldOffset, .01));
        if (compact) expect(page.offset, closeTo(oldPageOffset, .01));
        expect((await db.select(db.transactions).get()).length, 32);

        await begin();
        await tester
            .tap(find.byKey(ValueKey('recording-category-$categoryId')));
        await tester.tap(find.byKey(const ValueKey('recording-key-7')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(
            ValueKey(compact ? 'recording-save-next' : 'recording-save')));
        await tester.pumpAndSettle();
        if (compact) {
          expect(find.byType(TransactionEditorPage), findsOneWidget);
          expect(container.read(homeScrollToTopProvider), 0);
          await back();
        }
        expect(find.byType(TransactionEditorPage), findsNothing);
        final rows = await db.select(db.transactions).get();
        expect(rows.length, 33);
        final saved = rows.singleWhere((row) => row.amount == 7);
        // The custom sliver does not implement debugVisitOnstageChildren.
        final latest =
            find.byKey(ValueKey('tx-${saved.id}-1'), skipOffstage: false);
        expect(latest, findsNothing);
        expect(container.read(homeScrollToTopProvider), 1);
        expect(list.offset, closeTo(0, .01), reason: '保存返回时应先回顶，即使新流水尚未发布');
        if (compact) expect(page.offset, closeTo(0, .01));
        releaseNewRow.complete();
        await tester.pumpAndSettle();
        expect(
            tester
                .state<TransactionListState>(find.byType(TransactionList))
                .loadedTransactionCount,
            33);
        expect(list.offset, closeTo(0, .01), reason: '新日期进入列表后仍应留在顶部');
        expect(latest, findsOneWidget);
        expect(
            tester.getRect(latest).overlaps(tester.getRect(journal)), isTrue);
        if (compact) expect(page.offset, closeTo(0, .01));
        expect(tester.takeException(), isNull);
      } finally {
        if (!releaseNewRow.isCompleted) releaseNewRow.complete();
        await close(tester);
        VisibilityDetectorController.instance.updateInterval = interval;
      }
    });
  }

  for (final small in [false, true]) {
    testWidgets('首页更多菜单与品牌偏好完整可达，${small ? '320深色大字' : '标准屏'}', (tester) async {
      tester.view.physicalSize =
          small ? const Size(320, 568) : const Size(398, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final interval = VisibilityDetectorController.instance.updateInterval;
      VisibilityDetectorController.instance.updateInterval = Duration.zero;
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
                theme: beeTheme(
                    brightness: small ? Brightness.dark : Brightness.light),
                builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                        textScaler: TextScaler.linear(small ? 1.4 : 1)),
                    child: child!),
                locale: const Locale('zh'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(
                    body: HomePage(),
                    bottomNavigationBar: SizedBox(height: 76)))));
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(tester.element(find.byType(HomePage)));
        final menu = find.byType(BeeMenuButton<String>);
        expect(menu, findsOneWidget);
        expect(
            tester.getSemantics(menu).hasFlag(SemanticsFlag.isButton), isTrue);
        expect(
            tester.getSemantics(menu).hasFlag(SemanticsFlag.isImage), isFalse);
        await tester.tap(menu);
        await tester.pumpAndSettle();
        for (final title in [
          l.calendarTitle,
          l.v4HomeMonthShare,
          l.annualReportTitle,
          l.homeManageLedgers,
          l.v4HomeBrandHide
        ]) {
          expect(find.text(title), findsOneWidget);
        }
        await tester.tap(find.text(l.v4HomeBrandHide));
        await tester.pumpAndSettle();
        expect(
            (await SharedPreferences.getInstance())
                .getBool('v4_home_show_brand'),
            isFalse);
        expect(
            tester
                .widget<BeeHomeIdentity>(find.byType(BeeHomeIdentity))
                .showBrand,
            isFalse);
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.v4HomeBrandShow));
        await tester.pumpAndSettle();
        expect(
            (await SharedPreferences.getInstance())
                .getBool('v4_home_show_brand'),
            isTrue);
        if (small) {
          final layout =
              tester.widget<BeeHomeLayout>(find.byType(BeeHomeLayout));
          expect(layout.controller!.hasClients, isTrue);
          await tester.drag(find.byType(BeeHomeLayout), const Offset(0, -350));
          await tester.pumpAndSettle();
          expect(layout.controller!.offset, greaterThan(0));
          container.read(homeScrollToTopProvider.notifier).state++;
          await tester.pumpAndSettle();
          expect(layout.controller!.offset, 0);
        }
        expect((await repo.getCountsForLedger(ledgerId: 1)).txCount, 2);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
        await close(tester);
        VisibilityDetectorController.instance.updateInterval = interval;
      }
    });
  }
  for (final small in [false, true]) {
    testWidgets('首页账本弹窗真实列表、当前状态、搜索与选择保持原数据 ${small ? '小屏键盘大字' : '标准屏'}',
        (tester) async {
      tester.view.physicalSize =
          small ? const Size(320, 568) : const Size(398, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await db.customStatement(
          "INSERT INTO ledgers(id,name,currency) VALUES(2,'旅行','USD')");
      await tester.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      textScaler: TextScaler.linear(small ? 1.4 : 1),
                      viewInsets: EdgeInsets.only(bottom: small ? 180 : 0)),
                  child: child!),
              theme: beeTheme(),
              locale: const Locale('zh'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const HomePage())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('日常生活').first);
      await tester.pumpAndSettle();
      final picker =
          tester.widget<BeeLedgerPicker>(find.byType(BeeLedgerPicker));
      expect(picker.currentId, '1');
      expect(picker.ledgers.map((l) => l.name), ['日常生活', '旅行']);
      expect(picker.ledgers.first.detail, '2笔');
      await tester.enterText(
          find.descendant(
              of: find.byType(BeeSearchField),
              matching: find.byType(TextField)),
          '旅行');
      await tester.pumpAndSettle();
      expect(find.text('日常生活'), findsOneWidget); // underlying home identity
      await tester.ensureVisible(find.widgetWithText(BeeMenuRow, '旅行'));
      await tester.tap(find.widgetWithText(BeeMenuRow, '旅行'));
      await tester.pumpAndSettle();
      expect(find.byType(BeeLedgerPicker), findsNothing);
      expect(container.read(currentLedgerIdProvider), 2);
      expect((await repo.getCountsForLedger(ledgerId: 1)).txCount, 2);
      expect((await repo.getCountsForLedger(ledgerId: 2)).txCount, 0);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }

  testWidgets('首页更多选择三种汇总样式，可取消且不重建明细或改数据', (tester) async {
    final original = await repo.getTransactionsByLedger(1);
    tester.view.physicalSize = const Size(398, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final interval = VisibilityDetectorController.instance.updateInterval;
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
    addTearDown(
        () => VisibilityDetectorController.instance.updateInterval = interval);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomePage())));
    await tester.pumpAndSettle();
    final l = AppLocalizations.of(tester.element(find.byType(HomePage)));
    final card = find.byType(BeeSummaryCard);
    expect(tester.widget<BeeSummaryCard>(card).style, BeeHomeSummaryStyle.full);
    final feed =
        tester.state<TransactionListState>(find.byType(TransactionList));

    Future<void> openStyles(String current) async {
      await tester.tap(find.byType(BeeMenuButton<String>));
      await tester.pumpAndSettle();
      expect(find.text(current), findsOneWidget);
      await tester.tap(find.text(l.v4HomeSummaryStyle));
      await tester.pumpAndSettle();
      expect(find.byType(BeeSheet), findsOneWidget);
      expect(
          tester
              .widget<BeeMenuRow>(find.widgetWithText(
                  BeeMenuRow, l.v4HomeSummaryStyleOption(current)))
              .selected,
          true);
    }

    Future<void> pick(String label) async {
      await tester.tap(find.text(l.v4HomeSummaryStyleOption(label)));
      await tester.pumpAndSettle();
      expect(find.byType(BeeSheet), findsNothing);
    }

    await openStyles(l.v4HomeSummaryFull);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(tester.widget<BeeSummaryCard>(card).style, BeeHomeSummaryStyle.full);
    expect((await SharedPreferences.getInstance()).get(homeSummaryStyleKey),
        isNull);

    await openStyles(l.v4HomeSummaryFull);
    await pick(l.v4HomeSummaryCompact);
    final summary = tester.widget<BeeSummaryCard>(card);
    final compactHeight = tester.getSize(card).height;
    expect(summary.style, BeeHomeSummaryStyle.compact);
    expect(summary.income, '12,000.00');
    expect(summary.expense, '8,713.50');
    expect(summary.currencyLabel, 'CNY');
    expect(summary.budget, isNull);
    expect(
        tester
            .widget<BeeHomeBudgetIndicator>(find.byType(BeeHomeBudgetIndicator))
            .value,
        '34%');
    expect(
        identical(feed,
            tester.state<TransactionListState>(find.byType(TransactionList))),
        true);
    expect(
        (await SharedPreferences.getInstance()).getString(homeSummaryStyleKey),
        'compact');
    await openStyles(l.v4HomeSummaryCompact);
    await pick(l.v4HomeSummarySliding);
    expect(
        tester.widget<BeeSummaryCard>(card).style, BeeHomeSummaryStyle.sliding);
    expect(tester.getSize(card).height, lessThan(compactHeight));
    expect(find.byType(PageView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l.v4AmountsHide).first);
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<BeeHomeBudgetIndicator>(find.byType(BeeHomeBudgetIndicator))
            .value,
        '••');
    expect(
        (await SharedPreferences.getInstance()).getString(homeSummaryStyleKey),
        'sliding');
    await openStyles(l.v4HomeSummarySliding);
    await pick(l.v4HomeSummaryFull);
    expect(tester.widget<BeeSummaryCard>(card).style, BeeHomeSummaryStyle.full);
    expect(
        identical(feed,
            tester.state<TransactionListState>(find.byType(TransactionList))),
        true);
    expect(
        (await SharedPreferences.getInstance()).getString(homeSummaryStyleKey),
        'full');
    expect(
        (await repo.getTransactionsByLedger(1)).map((t) => t.toJson()).toList(),
        original.map((t) => t.toJson()).toList());
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  test('首页汇总样式兼容旧偏好，新样式优先且无效值回退', () async {
    expect(container.read(homeSummaryStyleProvider), BeeHomeSummaryStyle.full);
    await container.read(homeSummaryPreferenceInitProvider.future);
    expect(container.read(homeSummaryStyleProvider), BeeHomeSummaryStyle.full);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(homeCompactSummaryKey, true);
    final restored = ProviderContainer();
    try {
      await restored.read(homeSummaryPreferenceInitProvider.future);
      expect(
          restored.read(homeSummaryStyleProvider), BeeHomeSummaryStyle.compact);
      await preferences.setString(homeSummaryStyleKey, 'sliding');
      await restored.refresh(homeSummaryPreferenceInitProvider.future);
      expect(
          restored.read(homeSummaryStyleProvider), BeeHomeSummaryStyle.sliding);
      await preferences.setString(homeSummaryStyleKey, 'unknown');
      await restored.refresh(homeSummaryPreferenceInitProvider.future);
      expect(
          restored.read(homeSummaryStyleProvider), BeeHomeSummaryStyle.compact);
    } finally {
      restored.dispose();
    }
  });
}
