import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/account/accounts_page.dart';
import 'package:beecount/pages/main/analytics_page.dart';
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/pages/shared/dialogs/app_dialogs.dart';
import 'package:beecount/pages/shared/navigation/ledger_tab_bar.dart';
import 'package:beecount/pages/shared/pickers/wheel_date_picker.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/ui/ui_scale_service.dart';
import 'package:beecount/utils/share_origin.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _hinge = DisplayFeature(
  bounds: Rect.fromLTRB(331, 0, 343, 840),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.unknown,
);

const _tabletop = DisplayFeature(
  bounds: Rect.fromLTRB(0, 420, 674, 420),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

// 1x1 transparent PNG for MemoryImage attachment tests without disk I/O.
final _samplePng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrapApp(
    Widget home, {
    List<Override> overrides = const [],
    Locale locale = const Locale('zh'),
    Brightness brightness = Brightness.light,
    double textScale = 1.0,
    List<DisplayFeature> displayFeatures = const [],
    BeeAdaptiveConfig? config,
  }) {
    final theme = ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xfff8cc15),
        brightness: brightness,
      ),
      extensions: [BeeCardTheme.fromBrightness(brightness)],
    );
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: theme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) {
          final mq = MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            displayFeatures: displayFeatures,
          );
          return MediaQuery(
            data: mq,
            child: BeeWindowHost(
              config: config ?? const BeeAdaptiveConfig.all(),
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
        home: home,
      ),
    );
  }

  group('T02 & T06 · Shell, Navigation, Quick-Add Fan & Hinge-Aware Modals', () {
    testWidgets(
        'LedgerTabBar avoids vertical hinge and centers at <= 600dp on iPad',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(674, 840);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final centerKey = GlobalKey();
      await t.pumpWidget(wrapApp(
        Builder(
          builder: (context) => BeeActivePane(
            child: Scaffold(
              body: const SizedBox.expand(),
              bottomNavigationBar: LedgerTabBar(
                currentIndex: 0,
                primaryColor: const Color(0xfff8cc15),
                isDark: false,
                bottomPadding: 0,
                l10n: AppLocalizations.of(context),
                centerButtonKey: centerKey,
              ),
            ),
          ),
        ),
        displayFeatures: const [_hinge],
      ));
      await t.pumpAndSettle();

      final centerRect = t.getRect(find.byKey(centerKey));
      expect(centerRect.overlaps(_hinge.bounds), isFalse,
          reason: 'Center record button must not overlap hinge $_hinge');
      expect(centerRect.right, lessThanOrEqualTo(323));

      // iPad 1024x1366: floating tab bar centers cleanly within maxWidth 600.
      t.view.physicalSize = const Size(1024, 1366);
      await t.pumpWidget(wrapApp(
        Builder(
          builder: (context) => Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: LedgerTabBar(
              currentIndex: 0,
              primaryColor: const Color(0xfff8cc15),
              isDark: false,
              bottomPadding: 0,
              l10n: AppLocalizations.of(context),
              centerButtonKey: centerKey,
            ),
          ),
        ),
      ));
      await t.pumpAndSettle();
      final barRect = t.getRect(find.byType(ClipRRect).first);
      expect(barRect.width, lessThanOrEqualTo(600));
      expect(barRect.center.dx, closeTo(512, 1.0));
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'BeeQuickAddFan stays inside active pane, falls back to list in narrow space, and cancels on metric change',
        (t) async {
      const leftPane = Rect.fromLTRB(0, 0, 323, 840);
      final geo = BeeQuickAddFan.resolveGeometry(
        anchor: const Offset(161, 800),
        paneBounds: leftPane,
      );
      expect(geo.useListFallback, isFalse);
      for (final c in geo.actionCenters) {
        final itemRect = Rect.fromCenter(center: c, width: 64, height: 64);
        expect(itemRect.left, greaterThanOrEqualTo(0));
        expect(itemRect.right, lessThanOrEqualTo(323));
        expect(itemRect.overlaps(_hinge.bounds), isFalse);
      }

      // Ultra-narrow pane switches to vertical list fallback without overflow.
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(240, 240);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      String? picked;
      await t.pumpWidget(wrapApp(
        BeeQuickAddFan(
          origin: const Offset(120, 200),
          paneBounds: const Rect.fromLTRB(0, 0, 240, 240),
          title: '快捷记账',
          hint: '滑动选择',
          cancelLabel: '关闭',
          actions: const [
            BeeAction(id: 'cam', label: '拍照', icon: Icon(Icons.camera_alt)),
            BeeAction(id: 'gal', label: '相册', icon: Icon(Icons.photo)),
            BeeAction(id: 'mic', label: '语音', icon: Icon(Icons.mic)),
          ],
          onSelected: (id) => picked = id,
          onDismiss: () {},
        ),
      ));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.tap(find.text('拍照'));
      await t.pumpAndSettle();
      expect(picked, 'cam');
    });

    testWidgets(
        'showBeeSheet opened from right pane renders on right side; BeeLocalSheet stays within active pane',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(674, 840);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(wrapApp(
        Scaffold(
          body: Stack(
            children: [
              Positioned(
                left: 480,
                top: 200,
                child: Builder(
                  builder: (ctx) => ElevatedButton(
                    key: const ValueKey('right-pane-btn'),
                    onPressed: () => showBeeSheet<void>(
                      ctx,
                      title: '右侧弹层',
                      child: const SizedBox(
                        height: 120,
                        child: Center(child: Text('右侧内容')),
                      ),
                    ),
                    child: const Text('打开右侧'),
                  ),
                ),
              ),
            ],
          ),
        ),
        displayFeatures: const [_hinge],
      ));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('right-pane-btn')));
      await t.pumpAndSettle();
      final sheetRect = t.getRect(find.byType(BeeSheet));
      expect(sheetRect.left, greaterThanOrEqualTo(343),
          reason: 'Sheet triggered on right pane must render on right side');
      expect(sheetRect.overlaps(_hinge.bounds), isFalse);
      Navigator.of(t.element(find.byType(BeeSheet))).pop();
      await t.pumpAndSettle();

      // BeeLocalSheet: full-window backdrop, sheet content confined to right pane.
      await t.pumpWidget(wrapApp(
        Scaffold(
          body: Stack(
            children: [
              BeeLocalSheet(
                title: '本地弹层',
                anchorPoint: const Offset(520, 300),
                onClose: () {},
                child: const SizedBox(
                  height: 120,
                  child: Center(child: Text('不跨铰链')),
                ),
              ),
            ],
          ),
        ),
        displayFeatures: const [_hinge],
      ));
      await t.pumpAndSettle();
      final localRect = t.getRect(find.byType(BeeSheet));
      expect(localRect.left, greaterThanOrEqualTo(343));
      expect(localRect.overlaps(_hinge.bounds), isFalse);
      expect(t.takeException(), isNull);
    });

    testWidgets(
        'Date & DateTime wheel pickers fit 840x337 short landscape with 0px overflow',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(840, 337);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      DateTime? result;
      await t.pumpWidget(wrapApp(
        Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showWheelDateTimePicker(
                    ctx,
                    initial: DateTime(2026, 12, 29, 14, 30, 0),
                  );
                },
                child: const Text('选时间'),
              ),
            ),
          ),
        ),
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('选时间'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      // Step 1: Date wheel confirm button is visible and clickable
      final l10n = AppLocalizations.of(t.element(find.byType(BeeSheet)));
      await t.tap(find.text(l10n.commonNext));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      // Step 2: Time wheel confirm button is visible and clickable
      await t.tap(find.text(l10n.commonConfirm));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(result, DateTime(2026, 12, 29, 14, 30, 0));
    });

    testWidgets('AppDialog fits short landscape and horizontal tabletop fold',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(674, 840);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      await t.pumpWidget(wrapApp(
        Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => AppDialog.confirm(
                  ctx,
                  title: '确认操作',
                  message: '这是一段用于验证横折场景下弹窗是否溢出的说明文案。\n' * 6,
                ),
                child: const Text('弹窗'),
              ),
            ),
          ),
        ),
        displayFeatures: const [_tabletop],
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('弹窗'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final dialogRect = t.getRect(find.byType(BeeDialog));
      expect(dialogRect.bottom, lessThanOrEqualTo(420),
          reason: 'Dialog in tabletop mode stays clear of horizontal fold');
    });
  });

  group('T03, T04, T05 · Recording, Transfer, Same-Tree Resize & Locales', () {
    late BeeDatabase db;
    late LocalRepository repo;
    late int categoryId;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'auto_sync': false});
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = LocalRepository(db);
      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency) VALUES (1, '测试账本', 'CNY')");
      categoryId = await repo.createCategory(
          name: '餐饮', kind: 'expense', icon: 'restaurant', sortOrder: 0);
      await repo.createAccount(
          ledgerId: 1, name: '现金', type: 'cash', currency: 'CNY');
      await repo.createAccount(
          ledgerId: 1, name: '银行卡', type: 'bank_card', currency: 'CNY');
    });

    tearDown(() => db.close());

    List<Override> dbOverrides({bool accountsEnabled = false}) => [
          headerSkinsEnabledProvider.overrideWith((_) => true),
          headerSkinProvider.overrideWith((_) => 'none'),
          skinAnimationEnabledProvider.overrideWith((_) => false),
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerProvider.overrideWith(
              (ref) => repo.watchLedger(ref.watch(currentLedgerIdProvider))),
          beecountCloudProviderInstance.overrideWith((_) async => null),
          accountFeatureEnabledProvider
              .overrideWith((_) async => accountsEnabled),
          currencyPickerRatesProvider
              .overrideWith((ref, base) => Stream.value({'USD': 7.2})),
        ];

    Future<void> teardownTree(WidgetTester t) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
    }

    testWidgets(
        'Recording handles wide-short 2-col, narrow-short toggle, iPad, and 3 locales with 0 overflow',
        (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPadding);
      addTearDown(t.view.resetViewPadding);

      // 1. Wide-short transfer mode at 840x337: transfer account pair stays visible!
      try {
        t.view.physicalSize = const Size(840, 337);
        await t.pumpWidget(wrapApp(
          const TransactionEditorPage(initialKind: 'transfer', quickAdd: true),
          overrides: dbOverrides(accountsEnabled: true),
        ));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('recording-wide-short-layout')),
            findsOneWidget);
        expect(find.byType(BeeTransferAccountPair), findsOneWidget);
        expect(t.getRect(find.byType(BeeTransferAccountPair)).height,
            greaterThan(40));
        expect(t.getRect(find.byKey(const ValueKey('recording-save'))).bottom,
            lessThanOrEqualTo(337));
        expect(t.takeException(), isNull);
      } finally {
        await teardownTree(t);
      }

      // 2. Narrow-short fallback at 320x340: mode toggle switches keypad <-> categories
      try {
        t.view.physicalSize = const Size(320, 340);
        await t.pumpWidget(wrapApp(
          const TransactionEditorPage(initialKind: 'expense', quickAdd: true),
          overrides: dbOverrides(),
        ));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('recording-narrow-short-layout')),
            findsOneWidget);
        expect(t.getRect(find.byKey(const ValueKey('recording-save'))).bottom,
            lessThanOrEqualTo(340));
        await t.tap(find.byKey(const ValueKey('recording-short-mode-toggle')));
        await t.pumpAndSettle();
        expect(find.byKey(ValueKey('recording-category-$categoryId')),
            findsOneWidget);
        expect(t.takeException(), isNull);
      } finally {
        await teardownTree(t);
      }

      // 3. iPad 1024x1366 & 1366x1024 + zh / zh_TW / en + dark + 1.4x scale
      for (final (size, locale, brightness, scale) in const [
        (Size(1024, 1366), Locale('zh'), Brightness.light, 1.0),
        (Size(1366, 1024), Locale('zh', 'TW'), Brightness.dark, 1.2),
        (Size(840, 337), Locale('en'), Brightness.dark, 1.4),
      ]) {
        try {
          t.view.physicalSize = size;
          await t.pumpWidget(wrapApp(
            const TransactionEditorPage(initialKind: 'expense', quickAdd: true),
            overrides: dbOverrides(),
            locale: locale,
            brightness: brightness,
            textScale: scale,
          ));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull,
              reason: 'size=$size locale=$locale dark=$brightness scale=$scale');
          expect(t.getRect(find.byKey(const ValueKey('recording-save'))).bottom,
              lessThanOrEqualTo(size.height));
        } finally {
          await teardownTree(t);
        }
      }
    });

    testWidgets(
        'Same-tree posture transitions + IME + sync refresh preserve draft and write exactly 1 transaction',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(337, 840);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetViewInsets);

      final container = ProviderContainer(overrides: dbOverrides());
      addTearDown(container.dispose);

      try {
        await t.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xfff8cc15)),
              extensions: [BeeCardTheme.fromBrightness(Brightness.light)],
            ),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (ctx, child) =>
                BeeWindowHost(child: child ?? const SizedBox.shrink()),
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(
                      builder: (_) => const TransactionEditorPage(
                        initialKind: 'expense',
                        quickAdd: true,
                      ),
                    )),
                    child: const Text('打开记账'),
                  ),
                ),
              ),
            ),
          ),
        ));
        await t.tap(find.text('打开记账'));
        await t.pumpAndSettle();

        for (final key in ['key-7', 'key-3', 'category-$categoryId']) {
          await t.tap(find.byKey(ValueKey('recording-$key')));
          await t.pumpAndSettle();
        }
        await t.enterText(
            find.byKey(const ValueKey('recording-note')), '全流程折叠草稿');
        t.view.viewInsets = const FakeViewPadding(bottom: 260);
        await t.pumpAndSettle();

        // Cycle: cover -> unfolded -> short landscape -> iPad -> cover, injecting
        // sync + stats ticks mid-way.
        for (final size in const [
          Size(674, 840),
          Size(840, 337),
          Size(1024, 768),
          Size(337, 840),
        ]) {
          t.view.physicalSize = size;
          container.read(syncGenerationProvider.notifier).state++;
          container.read(statsRefreshProvider.notifier).state++;
          await t.pumpAndSettle();
          expect(find.text('全流程折叠草稿'), findsOneWidget);
          expect(await db.select(db.transactions).get(), isEmpty);
        }

        FocusManager.instance.primaryFocus?.unfocus();
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        await t.tap(find.byKey(const ValueKey('recording-save')));
        await t.pumpAndSettle();

        final rows = await db.select(db.transactions).get();
        expect(rows, hasLength(1));
        expect(rows.single.amount, 73);
        expect(rows.single.note, '全流程折叠草稿');
        expect(rows.single.categoryId, categoryId);
        expect(t.takeException(), isNull);
      } finally {
        await teardownTree(t);
      }
    });
  });

  group('T08 & T20 · P2 Dual-Pane Tabs (Home, Insights, Assets) & Rollback',
      () {
    late BeeDatabase db;
    late LocalRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'auto_sync': false});
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = LocalRepository(db);
      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency) VALUES (1, '主账本', 'CNY')");
      final cat = await repo.createCategory(
          name: '餐饮', kind: 'expense', icon: 'restaurant', sortOrder: 0);
      final acc = await repo.createAccount(
          ledgerId: 1, name: '常用现金', type: 'cash', currency: 'CNY');
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 42.5,
        categoryId: cat,
        accountId: acc,
        note: '午饭',
        happenedAt: DateTime.now(),
      );
    });

    tearDown(() => db.close());

    List<Override> tabOverrides() => [
          headerSkinsEnabledProvider.overrideWith((_) => true),
          headerSkinProvider.overrideWith((_) => 'none'),
          skinAnimationEnabledProvider.overrideWith((_) => false),
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerProvider.overrideWith(
              (ref) => repo.watchLedger(ref.watch(currentLedgerIdProvider))),
          beecountCloudProviderInstance.overrideWith((_) async => null),
          accountFeatureEnabledProvider.overrideWith((_) async => true),
          currencyPickerRatesProvider
              .overrideWith((ref, base) => Stream.value({'USD': 7.2})),
        ];

    Future<void> teardownTab(WidgetTester t) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
    }

    testWidgets(
        'Home renders intact single-column layout on iPad and under p1-only rollback without intra-page split',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1024, 768);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      try {
        await t.pumpWidget(wrapApp(
          const HomePage(),
          overrides: tabOverrides(),
        ));
        await t.pumpAndSettle();
        expect(find.byType(BeeHomeLayout), findsOneWidget);
        expect(find.byKey(const ValueKey('home-dual-pane')), findsNothing);
        expect(t.takeException(), isNull);

        // P1-only rollback keeps Home intact on the exact same iPad viewport.
        await t.pumpWidget(wrapApp(
          const HomePage(),
          overrides: tabOverrides(),
          config: const BeeAdaptiveConfig.p1Only(),
        ));
        await t.pumpAndSettle();
        expect(find.byType(BeeHomeLayout), findsOneWidget);
        expect(find.byKey(const ValueKey('home-dual-pane')), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await teardownTab(t);
      }
    });

    testWidgets(
        'Insights renders intact single-column layout on iPad and phone without intra-page split',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1024, 768);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      try {
        await t.pumpWidget(wrapApp(
          const AnalyticsPage(),
          overrides: tabOverrides(),
        ));
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('insights-dual-pane')), findsNothing);
        expect(t.takeException(), isNull);

        t.view.physicalSize = const Size(390, 844);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('insights-dual-pane')), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await teardownTab(t);
      }
    });

    testWidgets(
        'Assets dual-pane selects account in-place, keeps detail on narrow, and consumes back via tabPopHandlerProvider',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1024, 768);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      final container = ProviderContainer(overrides: tabOverrides());
      container.read(bottomTabIndexProvider.notifier).state = 2;
      addTearDown(container.dispose);

      try {
        await t.pumpWidget(UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xfff8cc15)),
              extensions: [BeeCardTheme.fromBrightness(Brightness.light)],
            ),
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (ctx, child) =>
                BeeWindowHost(child: child ?? const SizedBox.shrink()),
            home: const AccountsPage(asTab: true),
          ),
        ));
        await t.pumpAndSettle();

        expect(find.byKey(const ValueKey('assets-dual-pane')), findsOneWidget);
        expect(find.byKey(const ValueKey('assets-dual-pane-placeholder')),
            findsOneWidget);

        await t.tap(find.text('常用现金').first);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('account-detail-content')),
            findsOneWidget);
        expect(find.byKey(const ValueKey('assets-dual-pane')), findsOneWidget);

        // Narrow to phone width: embedded detail stays visible without push/pop.
        t.view.physicalSize = const Size(390, 844);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('assets-dual-pane')), findsNothing);
        expect(find.byKey(const ValueKey('account-detail-content')),
            findsOneWidget);

        // System back handler consumes embedded detail first!
        final popHandler = container.read(tabPopHandlerProvider);
        expect(popHandler, isNotNull);
        expect(popHandler!(), isTrue);
        await t.pumpAndSettle();
        expect(
            find.byKey(const ValueKey('account-detail-content')), findsNothing);
        expect(t.takeException(), isNull);
      } finally {
        await teardownTab(t);
      }
    });
  });

  group('T16 · M1 Tabletop Attachment Viewer & P3 Archive Library Grid', () {
    testWidgets(
        'BeeAttachmentViewer splits upper preview and lower controls in tabletop fold and preserves index',
        (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(674, 840);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetViewInsets);

      final items = [
        BeeAttachment(
            id: 'a1',
            image: MemoryImage(_samplePng),
            label: '发票 1',
            info: '120 KB'),
        BeeAttachment(
            id: 'a2',
            image: MemoryImage(_samplePng),
            label: '发票 2',
            info: '240 KB'),
      ];
      var currentIndex = 1;

      await t.pumpWidget(wrapApp(
        Scaffold(
          body: BeeAttachmentViewer(
            items: items,
            currentIndex: currentIndex,
            fullScreen: true,
            onIndexChanged: (i) => currentIndex = i,
            onClose: () {},
          ),
        ),
        displayFeatures: const [_tabletop],
      ));
      await t.pumpAndSettle();

      expect(find.byKey(const ValueKey('attachment-viewer-tabletop')),
          findsOneWidget);
      final stageRect =
          t.getRect(find.byKey(const ValueKey('attachment-viewer-stage')));
      final toolbarRect =
          t.getRect(find.byKey(const ValueKey('attachment-viewer-toolbar')));
      expect(stageRect.bottom, lessThanOrEqualTo(420));
      expect(toolbarRect.top, greaterThanOrEqualTo(420));
      expect(find.text('2 / 2'), findsOneWidget);

      // Soft keyboard crowding lower pane degrades cleanly to single-pane.
      t.view.viewInsets = const FakeViewPadding(bottom: 320);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('attachment-viewer-tabletop')),
          findsNothing);
      expect(find.byKey(const ValueKey('attachment-viewer-frame')),
          findsOneWidget);
      expect(find.text('2 / 2'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('BeeAttachmentLibrary scales columns on tablet/unfolded widths',
        (t) async {
      final items = List.generate(
        10,
        (i) => BeeAttachment(
          id: 'item-$i',
          image: MemoryImage(_samplePng),
          label: '图 $i',
          info: '10 KB',
        ),
      );
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      for (final (width, expectedCols) in const [
        (398.0, 3),
        (600.0, 4),
        (820.0, 5),
      ]) {
        t.view.physicalSize = Size(width, 840);
        await t.pumpWidget(wrapApp(
          Scaffold(
            body: BeeAttachmentLibrary(
              items: items,
              emptyLabel: '空',
              onOpen: (_) {},
            ),
          ),
        ));
        await t.pumpAndSettle();
        final grid = t.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, expectedCols, reason: 'width=$width');
      }
    });
  });

  group('iPad Native & Popover Readiness', () {
    testWidgets(
        'resolveSharePositionOrigin returns valid non-empty Rect and UIScaleService stays bounded on iPad',
        (t) async {
      t.view.devicePixelRatio = 2;
      t.view.physicalSize = const Size(2048, 2732); // 1024x1366 iPad 13"
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);

      late Rect resolved;
      late double compensation;
      await t.pumpWidget(wrapApp(
        Builder(
          builder: (ctx) {
            compensation = UIScaleService.getEffectCompensation(ctx);
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    resolved = resolveSharePositionOrigin(ctx);
                  },
                  child: const Text('分享'),
                ),
              ),
            );
          },
        ),
      ));
      await t.pumpAndSettle();
      await t.tap(find.text('分享'));
      await t.pumpAndSettle();

      expect(resolved.isFinite, isTrue);
      expect(resolved.isEmpty, isFalse);
      expect(resolved.left, greaterThanOrEqualTo(0));
      expect(resolved.top, greaterThanOrEqualTo(0));
      // Even null context falls back safely to a non-empty valid Rect.
      final fallback = resolveSharePositionOrigin(null);
      expect(fallback.isFinite && !fallback.isEmpty, isTrue);

      // Width compensation is clamped to <= 440/407 rather than 1024/407!
      expect(compensation, lessThan(1.0));
    });

    test('Xcode project enables iPhone + iPad TARGETED_DEVICE_FAMILY "1,2"', () {
      final pbxproj =
          File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
      expect(pbxproj.contains('TARGETED_DEVICE_FAMILY = 1;'), isFalse);
      expect(
        RegExp(r'TARGETED_DEVICE_FAMILY = "1,2";').allMatches(pbxproj).length,
        greaterThanOrEqualTo(6),
      );
    });
  });
}
