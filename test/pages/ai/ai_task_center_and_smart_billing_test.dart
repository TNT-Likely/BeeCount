import 'dart:io';

import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/pages/ai/task_center/ai_task_center_page.dart';
import 'package:beecount/pages/main/home/widgets/home_reminders.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/pages/settings/smart_billing_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/task_center/ai_task_background_bridge.dart';
import 'package:beecount/services/ai/task_center/ai_task_media_store.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount/services/ai/task_center/ai_task_queue_service.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopEngine implements AiExtractionEngine {
  @override
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext ctx,
  ) async =>
      const AudioExtractionResult();

  @override
  Future<List<BillInfo>> extractFromImage(
    File image,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      const [];

  @override
  Future<List<BillInfo>> extractFromText(
    String text,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      [
        BillInfo(
          amount: -36.8,
          type: BillType.expense,
          category: '餐饮',
          time: DateTime(2026, 12, 14, 12, 18),
          note: '松林面馆',
        ),
      ];

  @override
  Future<String?> speechToText(File audio) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late LocalRepository repo;
  late Directory tempDir;
  late AiTaskQueueService queue;
  late ProviderContainer container;
  late int ledgerId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('beecount-widget-test-');
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    ledgerId = await repo.createLedger(name: '默认账本');
    await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createCategory(name: '其他', kind: 'expense');

    final bookkeeper = AiBookkeeper(
      repository: repo,
      engine: _NoopEngine(),
      persister: BillCreationService(repo),
    );
    queue = AiTaskQueueService(
      db: db,
      repository: repo,
      bookkeeper: bookkeeper,
      mediaStore: AiTaskMediaStore(supportDirectory: () async => tempDir),
      backgroundBridge: AiTaskBackgroundBridge(enabled: false),
      l10nResolver: () => AppLocalizationsZh(),
      providerLabelResolver: (_) async => '本机 · Qwen3.5 2B',
    );
    container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        aiTaskQueueServiceProvider.overrideWithValue(queue),
        aiExtractionEngineProvider.overrideWithValue(_NoopEngine()),
        aiConfigProvider.overrideWith((_) => AIConfigNotifier()),
        budgetOverviewProvider.overrideWith((_) async => null),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    queue.dispose();
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Widget wrap(Widget child, {Locale locale = const Locale('zh')}) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: beeTheme(),
        home: child,
      ),
    );
  }

  testWidgets('SmartBillingPage 按 5 组重组，双开关默认关闭，使用指南手风琴默认展开',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrap(const SmartBillingPage()));
    await tester.pumpAndSettle();

    expect(find.text('AI 与任务'), findsOneWidget);
    expect(find.text('AI 任务中心'), findsOneWidget);
    expect(find.text('识别与入账方式'), findsOneWidget);
    expect(find.text('后台静默执行'), findsOneWidget);
    expect(find.text('识别结果先进入待确认区'), findsOneWidget);
    expect(find.textContaining('前台识别 · 自动入账（默认）'), findsOneWidget);

    // 往下滚验证系统自动化触发、单卡记账偏好及默认展开的使用指南
    await tester.scrollUntilVisible(
      find.text('语音触发方式'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('系统自动化触发'), findsOneWidget);
    expect(find.text('记账偏好'), findsOneWidget);
    expect(find.text('自动关联标签'), findsOneWidget);
    expect(find.text('语音触发方式'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('图片记账'),
      260,
      scrollable: find.byType(Scrollable).first,
    );
    // 手风琴默认展开，直接能看到引导行
    expect(find.text('使用指南'), findsOneWidget);
    expect(find.text('触发方式说明'), findsOneWidget);
    expect(find.text('图片记账'), findsOneWidget);
    expect(find.text('拍照记账'), findsOneWidget);
    expect(find.text('语音记账'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('HomeReminders 无任务时不显示 AI 条，有待确认任务时显示并可点击',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      HomeReminderPolicy.budgetKey: true,
      HomeReminderPolicy.monthlyKey: '2026-12',
      HomeReminderPolicy.annualKey: 2026,
    });
    var tapped = false;

    await tester.pumpWidget(wrap(
      Scaffold(
        body: HomeReminders(
          now: DateTime(2026, 12, 14),
          onMonthly: (_) {},
          onAnnual: (_) {},
          onBudget: () {},
          onAiTasks: () => tapped = true,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-ai-task-banner')), findsNothing);

    // 入队 1 笔待确认账单
    final id = await queue.enqueueText(
      text: '松林面馆36.8',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    await queue.waitForTask(id);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-ai-task-banner')), findsOneWidget);
    expect(find.text('1 笔 AI 账单待确认'), findsOneWidget);
    await tester.tap(find.text('去确认'));
    await tester.pump();
    expect(tapped, isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('AiTaskCenterPage 展示待确认草稿并可一键确认入账（简中 / 繁中 / 英文）',
      (tester) async {
    final id = await queue.enqueueText(
      text: '松林面馆 36.8',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    await queue.waitForTask(id);

    await tester.pumpWidget(wrap(const AiTaskCenterPage()));
    await tester.pumpAndSettle();

    expect(find.text('AI 任务中心'), findsOneWidget);
    expect(find.textContaining('36.80'), findsOneWidget);
    expect(find.text('确认入账'), findsOneWidget);

    await tester.tap(find.text('确认入账'));
    await tester.pumpAndSettle();

    final txs = await db.select(db.transactions).get();
    expect(txs.length, 1);
    expect(txs.first.amount, closeTo(36.8, 0.001));

    // 简验证繁中与英文无报错溢出
    for (final locale in const [
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      Locale('en'),
    ]) {
      await tester.pumpWidget(wrap(const AiTaskCenterPage(), locale: locale));
      await tester.pumpAndSettle();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('首页、我的与智能记账入口的异常与待确认计数与任务中心严格一致并实时刷新',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      HomeReminderPolicy.budgetKey: true,
      HomeReminderPolicy.monthlyKey: '2026-12',
      HomeReminderPolicy.annualKey: 2026,
    });
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    // 写入 1 条 failed + 1 条 no_bill（任务中心「异常 2」）
    await db.into(db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: 'anom-failed-1',
            sourceType: 'image',
            status: 'failed',
            landingMode: 'auto_book',
            targetLedgerId: ledgerId,
          ),
        );
    await db.into(db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: 'anom-nobill-1',
            sourceType: 'voice',
            status: 'no_bill',
            landingMode: 'auto_book',
            targetLedgerId: ledgerId,
          ),
        );

    await tester.pumpWidget(wrap(
      Scaffold(
        body: Column(
          children: [
            HomeReminders(
              now: DateTime(2026, 12, 14),
              onMonthly: (_) {},
              onAnnual: (_) {},
              onBudget: () {},
              onAiTasks: () {},
            ),
            const Expanded(child: MinePage()),
          ],
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // 首页和我的均显示 2（与任务中心 anomalyCount=2 一致，不再停留在 failedCount=1）
    expect(find.text('2 项 AI 识别未完成'), findsOneWidget);
    expect(find.text('2 项未完成'), findsOneWidget);

    // 再新增 1 笔待确认任务：首页与我的实时同步展示待确认 + 异常组合态
    final pendingId = await queue.enqueueText(
      text: '松林面馆 36.8',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    await queue.waitForTask(pendingId);
    await tester.pumpAndSettle();

    expect(find.text('1 笔 AI 账单待确认'), findsOneWidget);
    expect(find.text('另有 2 项识别异常 · 点击核对'), findsOneWidget);
    expect(find.text('1 待确认 · 2 异常'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('开启「识别结果先进入待确认区」后说明文案明确统一进入任务中心待确认区',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(wrap(const SmartBillingPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('识别结果先进入待确认区'));
    await tester.pumpAndSettle();

    expect(find.textContaining('统一进入任务中心待确认区'), findsOneWidget);
    expect(find.textContaining('单笔打开完整记账页'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
