import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/main/ledgers_page_new.dart';
import 'package:beecount/pages/settings/app_lock_settings_page.dart';
import 'package:beecount/pages/settings/appearance_settings_page.dart';
import 'package:beecount/pages/settings/data_management_page.dart';
import 'package:beecount/pages/settings/personalize_page.dart';
import 'package:beecount/pages/settings/widget_management_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/security_providers.dart';
import 'package:beecount/services/security/app_lock_service.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_business_ui/maintenance.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const navBottomInset = 48.0;
  late BeeDatabase db;
  late ProviderContainer container;

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('home_widget'),
      (call) async => call.method == 'getInstalledWidgets' ? <dynamic>[] : true,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/local_auth'),
      (call) async =>
          call.method == 'getAvailableBiometrics' ? ['fingerprint'] : true,
    );
    SharedPreferences.setMockInitialValues({
      'auto_sync': false,
      'baseCurrency': 'CNY',
    });
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO ledgers(id,name,currency) VALUES "
      "(1,'账本一','CNY'),(2,'账本二','CNY'),(3,'账本三','CNY'),"
      "(4,'账本四','CNY'),(5,'账本五','CNY'),(6,'账本六','CNY')",
    );
    container = ProviderContainer(overrides: [
      headerSkinsEnabledProvider.overrideWith((_) => true),
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(LocalRepository(db)),
      currentLedgerIdProvider.overrideWith((_) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
    ]);
    for (final init in [
      themeModeInitProvider,
      compactAmountInitProvider,
      showTransactionTimeInitProvider,
      noteDisplayModeInitProvider,
      noteHistoryPreferencesInitProvider,
      incomeExpenseColorSchemeInitProvider,
      skinAnimationInitProvider,
    ]) {
      await container.read(init.future);
    }
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('home_widget'), null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/local_auth'), null);
    container.dispose();
    await db.close();
  });

  Future<void> mountWithNavBar(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(398, 700),
    Finder? waitFor,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(bottom: navBottomInset),
              viewPadding: const EdgeInsets.only(bottom: navBottomInset),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: page,
        ),
      ),
    );
    if (waitFor != null) {
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        if (waitFor.evaluate().isNotEmpty) {
          await tester.pump(const Duration(milliseconds: 300));
          break;
        }
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      expect(waitFor, findsWidgets);
    } else {
      await tester.pumpAndSettle();
    }
  }

  Future<void> scrollToBottomAndExpectClear(
    WidgetTester tester, {
    required Finder lastItem,
    required double viewportHeight,
  }) async {
    final scrollable = find.byType(Scrollable).first;
    final state = tester.state<ScrollableState>(scrollable);
    expect(state.position.maxScrollExtent, greaterThan(0));
    for (var i = 0; i < 6; i++) {
      final target = state.position.maxScrollExtent;
      state.position.jumpTo(target);
      await tester.pumpAndSettle();
      if ((state.position.pixels - state.position.maxScrollExtent).abs() <
          0.5) {
        break;
      }
    }
    expect(lastItem, findsOneWidget);
    final bottom = tester.getBottomRight(lastItem).dy;
    expect(
      bottom,
      lessThanOrEqualTo(viewportHeight - navBottomInset),
      reason: 'Bottom item ($bottom) must clear nav bar '
          '(${viewportHeight - navBottomInset})',
    );
    expect(tester.takeException(), isNull);
  }

  testWidgets('账本管理页滚到底部后最末按钮不被三键导航栏遮挡', (tester) async {
    const height = 700.0;
    await mountWithNavBar(
      tester,
      const LedgersPageNew(),
      size: const Size(398, height),
      waitFor: find.byType(BeeLedgerCard),
    );
    final l = AppLocalizations.of(tester.element(find.byType(LedgersPageNew)));
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.widgetWithText(BeeButton, l.ledgersNew),
      viewportHeight: height,
    );
  });

  testWidgets('资料管理页滚到底部后最末条目不被三键导航栏遮挡', (tester) async {
    const height = 700.0;
    await mountWithNavBar(
      tester,
      const DataManagementPage(),
      size: const Size(398, height),
    );
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.byType(BeeFileTransferStatus).last,
      viewportHeight: height,
    );
  });

  testWidgets('个性化设置页滚到底部后最末条目不被三键导航栏遮挡', (tester) async {
    const height = 700.0;
    await mountWithNavBar(
      tester,
      const AppearanceSettingsPage(),
      size: const Size(398, height),
    );
    final l = AppLocalizations.of(
        tester.element(find.byType(AppearanceSettingsPage)));
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.widgetWithText(BeeMenuRow, l.appLockTitle),
      viewportHeight: height,
    );
  });

  testWidgets('主题色页滚到底部后最末条目不被三键导航栏遮挡', (tester) async {
    const height = 420.0;
    await mountWithNavBar(
      tester,
      const PersonalizePage(),
      size: const Size(398, height),
    );
    final l = AppLocalizations.of(tester.element(find.byType(PersonalizePage)));
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.widgetWithText(BeeMenuRow, l.personalizeCustomColor),
      viewportHeight: height,
    );
  });

  testWidgets('应用锁设置页滚到底部后最末条目不被三键导航栏遮挡', (tester) async {
    await AppLockService.setPin('7391');
    await container.read(securityInitProvider.future);
    const height = 280.0;
    await mountWithNavBar(
      tester,
      const AppLockSettingsPage(),
      size: const Size(398, height),
    );
    final l =
        AppLocalizations.of(tester.element(find.byType(AppLockSettingsPage)));
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.widgetWithText(BeeMenuRow, l.appLockTimeout),
      viewportHeight: height,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('桌面小组件页滚到底部后最末卡片不被三键导航栏遮挡', (tester) async {
    const height = 700.0;
    await mountWithNavBar(
      tester,
      const WidgetManagementPage(),
      size: const Size(398, height),
    );
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.byType(BeeMaintenanceInfo).last,
      viewportHeight: height,
    );
  });

  for (final withFooter in [false, true]) {
    testWidgets(
      'BeeTagLibrary ${withFooter ? "有 footer" : "无 footer"} 滚到底部不被三键导航栏遮挡',
      (tester) async {
        const height = 520.0;
        final items = [
          for (var i = 0; i < 16; i++)
            BeeTagLibraryItem(
              tag: BeeTagData('$i', '标签$i', const Color(0xff219c9c)),
              count: '$i 笔',
            ),
        ];
        await mountWithNavBar(
          tester,
          Scaffold(
            body: BeeTagLibrary(
              items: items,
              deleteLabel: '删除',
              footer: withFooter
                  ? const SizedBox(height: 44, child: Text('末尾工具'))
                  : null,
              onOpen: (_) {},
              onDelete: (_) {},
            ),
          ),
          size: const Size(398, height),
        );
        await scrollToBottomAndExpectClear(
          tester,
          lastItem:
              withFooter ? find.text('末尾工具') : find.byType(BeeSurface).last,
          viewportHeight: height,
        );
      },
    );
  }

  testWidgets('BeeAttachmentLibrary 滚到底部后最末卡片不被三键导航栏遮挡', (tester) async {
    const height = 520.0;
    final items = [
      for (var i = 0; i < 18; i++)
        BeeAttachment(
          id: '$i',
          label: '附件$i',
          info: '1 KB',
          image: MemoryImage(Uint8List.fromList(const [
            0x89,
            0x50,
            0x4e,
            0x47,
            0x0d,
            0x0a,
            0x1a,
            0x0a,
            0x00,
            0x00,
            0x00,
            0x0d,
            0x49,
            0x48,
            0x44,
            0x52,
            0x00,
            0x00,
            0x00,
            0x01,
            0x00,
            0x00,
            0x00,
            0x01,
            0x08,
            0x06,
            0x00,
            0x00,
            0x00,
            0x1f,
            0x15,
            0xc4,
            0x89,
            0x00,
            0x00,
            0x00,
            0x0a,
            0x49,
            0x44,
            0x41,
            0x54,
            0x78,
            0x9c,
            0x63,
            0x00,
            0x01,
            0x00,
            0x00,
            0x05,
            0x00,
            0x01,
            0x0d,
            0x0a,
            0x2d,
            0xb4,
            0x00,
            0x00,
            0x00,
            0x00,
            0x49,
            0x45,
            0x4e,
            0x44,
            0xae,
            0x42,
            0x60,
            0x82,
          ])),
        ),
    ];
    await mountWithNavBar(
      tester,
      Scaffold(
        body: BeeAttachmentLibrary(
          items: items,
          emptyLabel: '空',
          onOpen: (_) {},
        ),
      ),
      size: const Size(398, height),
    );
    await scrollToBottomAndExpectClear(
      tester,
      lastItem: find.byType(Material).last,
      viewportHeight: height,
    );
  });
}
