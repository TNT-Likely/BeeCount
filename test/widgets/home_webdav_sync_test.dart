import 'dart:async';

import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/pages/cloud/cloud_service_page.dart';
import 'package:beecount/pages/cloud/cloud_sync_page.dart';
import 'package:beecount/pages/main/home/widgets/home_webdav_sync.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/budget_repository.dart';
import 'package:beecount/pages/main/home/widgets/home_header.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' hide SyncStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends LocalOnlySyncService {
  SyncStatus status = const SyncStatus(
      diff: SyncDiff.inSync, localCount: 1, localFingerprint: 'qa');
  late Completer<void> gate = Completer<void>();
  Object? statusError;
  var statusCalls = 0;
  var uploads = 0;
  var downloads = 0;
  var clears = 0;

  @override
  void clearStatusCache({int? ledgerId}) {
    clears++;
  }

  @override
  Future<SyncStatus> getStatus({required int ledgerId}) async {
    statusCalls++;
    await gate.future;
    if (statusError != null) throw statusError!;
    return status;
  }

  @override
  Future<void> uploadCurrentLedger({required int ledgerId}) async {
    uploads++;
  }

  @override
  Future<({int inserted, int deletedDup})> downloadAndRestoreToCurrentLedger(
      {required int ledgerId}) async {
    downloads++;
    return (inserted: 2, deletedDup: 0);
  }

  @override
  Future<({String? fingerprint, int? count, DateTime? exportedAt})>
      refreshCloudFingerprint({required int ledgerId}) async =>
          (fingerprint: 'qa', count: 1, exportedAt: null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l = AppLocalizationsEn();
  late _Sync sync;
  late CloudServiceConfig active;
  late CloudServiceConfig? webdav;
  const webdavConfig = CloudServiceConfig(
      type: CloudBackendType.webdav,
      name: 'QA DAV',
      webdavUrl: 'https://qa.invalid',
      webdavUsername: 'qa',
      webdavPassword: 'synthetic');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sync = _Sync();
    active = webdavConfig;
    webdav = webdavConfig;
    sync.gate = Completer<void>()..complete();
  });

  Future<void> show(WidgetTester tester,
      {Locale locale = const Locale('en')}) async {
    await tester.pumpWidget(ProviderScope(
        overrides: [
          currentLedgerIdProvider.overrideWith((ref) => 1),
          webdavConfigProvider.overrideWith((ref) async => webdav),
          activeCloudConfigProvider.overrideWith((ref) async => active),
          syncServiceProvider.overrideWithValue(sync),
        ],
        child: MaterialApp(
            theme: beeTheme(),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: HomeWebdavSyncAction()))));
    await tester.pumpAndSettle();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  Future<void> dismissDialog(WidgetTester tester) async {
    await tester.tap(find.text(l.commonOk));
    await tester.pumpAndSettle();
  }

  Future<void> tapSync(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('home-webdav-sync')));
    await tester.pump();
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('已同步时仅刷新状态，不上传或下载', (tester) async {
    await show(tester);
    await tapSync(tester);
    expect(sync.clears, 1);
    expect(sync.statusCalls, 1);
    expect(sync.uploads, 0);
    expect(sync.downloads, 0);
    expect(find.text(l.mineSyncInSyncSimple), findsOneWidget);
    await close(tester);
  });

  for (final diff in [SyncDiff.localNewer, SyncDiff.noRemote]) {
    testWidgets('$diff 复用上传流程并显示完成反馈', (tester) async {
      sync.status =
          SyncStatus(diff: diff, localCount: 1, localFingerprint: 'qa');
      await show(tester);
      await tapSync(tester);
      expect(sync.uploads, 1);
      expect(sync.downloads, 0);
      expect(find.text(l.mineUploadSuccessMessage), findsOneWidget);
      await dismissDialog(tester);
      await close(tester);
    });
  }

  testWidgets('云端较新复用下载流程并显示完成反馈', (tester) async {
    sync.status = const SyncStatus(
        diff: SyncDiff.cloudNewer, localCount: 1, localFingerprint: 'qa');
    await show(tester);
    await tapSync(tester);
    expect(sync.uploads, 0);
    expect(sync.downloads, 1);
    expect(find.text(l.mineDownloadResult(2)), findsOneWidget);
    await dismissDialog(tester);
    await close(tester);
  });

  testWidgets('检查期间阻止重复点击，离开后安全结束', (tester) async {
    sync.gate = Completer<void>();
    await show(tester);
    final action = find.byKey(const ValueKey('home-webdav-sync'));
    await tester.tap(action);
    await tester.pump();
    expect(tester.widget<BeeIconButton>(action).loading, isTrue);
    await tester.tap(action, warnIfMissed: false);
    await tester.pumpWidget(const SizedBox.shrink());
    sync.gate.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(sync.statusCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('未配置直接打开WebDAV配置而非执行其他云同步', (tester) async {
    active = CloudServiceConfig.localStorage();
    webdav = null;
    await show(tester);
    await tapSync(tester);
    expect(find.byType(CloudServicePage), findsOneWidget);
    expect(find.text(l.cloudWebdavUrlLabel), findsOneWidget);
    expect(sync.statusCalls, 0);
    expect(sync.uploads, 0);
    expect(sync.downloads, 0);
    await close(tester);
  });

  testWidgets('已保存但未启用WebDAV只打开服务页，不触发其他云同步', (tester) async {
    active = const CloudServiceConfig(
        type: CloudBackendType.supabase,
        name: 'Other cloud',
        supabaseUrl: 'https://other.invalid',
        supabaseAnonKey: 'qa');
    await show(tester);
    await tapSync(tester);
    expect(find.byType(CloudServicePage), findsOneWidget);
    expect(find.text(l.cloudWebdavUrlLabel), findsNothing);
    expect(sync.statusCalls, 0);
    expect(sync.uploads, 0);
    expect(sync.downloads, 0);
    await close(tester);
  });

  testWidgets('双方差异打开原同步页处理而不自动覆盖', (tester) async {
    sync.status = const SyncStatus(
        diff: SyncDiff.different, localCount: 1, localFingerprint: 'qa');
    await show(tester);
    await tapSync(tester);
    expect(find.byType(CloudSyncPage), findsOneWidget);
    expect(sync.uploads, 0);
    expect(sync.downloads, 0);
    await close(tester);
  });

  testWidgets('状态错误展示原因且允许重试', (tester) async {
    sync.statusError = StateError('QA network failure');
    await show(tester);
    await tapSync(tester);
    expect(find.textContaining('QA network failure'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byTooltip(l.homeWebdavSync), findsOneWidget);
    sync.statusError = null;
    await tapSync(tester);
    expect(sync.statusCalls, 2);
    await close(tester);
  });

  testWidgets('简繁英按钮语义可用', (tester) async {
    await show(tester, locale: const Locale('zh'));
    expect(find.byTooltip('WebDAV 同步'), findsOneWidget);
    await show(tester, locale: const Locale('zh', 'TW'));
    expect(find.byTooltip('WebDAV 同步'), findsOneWidget);
    await show(tester);
    expect(find.byTooltip(l.homeWebdavSync), findsOneWidget);
    await close(tester);
  });

  for (final brightness in Brightness.values) {
    for (final width in [320.0, 398.0]) {
      testWidgets('主页头部保留44px同步触控区 $width $brightness', (tester) async {
        tester.view.physicalSize = Size(width, 300);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(ProviderScope(
            overrides: [
              currentLedgerIdProvider.overrideWith((ref) => 1),
              currentLedgerProvider.overrideWith((ref) => Stream.value(Ledger(
                  id: 1,
                  name: '日常生活',
                  currency: 'CNY',
                  type: 'personal',
                  createdAt: DateTime(2026),
                  myRole: 'owner',
                  memberCount: 1,
                  isShared: false,
                  monthStartDay: 1))),
              selectedMonthProvider.overrideWith((ref) => DateTime(2026, 11)),
              monthlyTotalsProvider
                  .overrideWith((ref, params) async => (0.0, 0.0)),
              budgetOverviewProvider.overrideWith((ref) async => BudgetOverview(
                  totalBudget: null,
                  categoryBudgets: const [],
                  daysRemaining: 0,
                  dailyAvailable: 0)),
              aiAssistantEnabledProvider.overrideWith((ref) async => true),
              webdavConfigProvider.overrideWith((ref) async => webdav),
              activeCloudConfigProvider.overrideWith((ref) async => active),
              syncServiceProvider.overrideWithValue(sync),
            ],
            child: MaterialApp(
                theme: beeTheme(brightness: brightness),
                locale: const Locale('zh'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                    body: HomeHeaderBinding(
                        jumping: false,
                        onMonth: () {},
                        onLedger: () {},
                        onAI: () {},
                        onSearch: () {},
                        onTool: (_) {})))));
        await tester.pumpAndSettle();
        final action = find.byKey(const ValueKey('home-webdav-sync'));
        expect(tester.getSize(action).height, greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
        await close(tester);
      });
    }
  }
}
