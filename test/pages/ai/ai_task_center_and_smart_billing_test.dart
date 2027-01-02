import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:agentcore/agentcore.dart' as core;
import 'package:beecount/agent/memory/local_agent_memory_repository.dart';
import 'package:beecount/agent/permission/agent_tool_permission.dart';
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/tools/local_agent_tools.dart';
import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/pages/ai/ai_chat_page.dart';
import 'package:beecount/pages/ai/task_center/ai_task_center_page.dart';
import 'package:beecount/pages/main/home/widgets/home_reminders.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/pages/settings/smart_billing_page.dart';
import 'package:beecount/pages/transaction/transaction_detail_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/services/ai/agent_app_facade.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/ai_chat_run_manager.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:beecount/services/ai/task_center/ai_task_background_bridge.dart';
import 'package:beecount/services/ai/task_center/ai_task_media_store.dart';
import 'package:beecount/services/ai/task_center/ai_task_models.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount/services/ai/task_center/ai_task_queue_service.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopEngine implements AiExtractionEngine {
  @override
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext ctx, {
    Future<void> Function(String text)? onTranscribed,
  }) async =>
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
    expect(find.text('添加记账方式标签'), findsOneWidget);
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

  group('已处理任务的入账明细', () {
    Future<void> seed(String status, {int count = 2}) async {
      final automatic = status == AiTaskStatus.autoBooked;
      await db.into(db.aiRecognitionTasks).insert(
            AiRecognitionTasksCompanion.insert(
              id: status,
              sourceType: AiTaskSourceType.image,
              status: status,
              landingMode: automatic
                  ? AiTaskLandingMode.autoBook
                  : AiTaskLandingMode.review,
              targetLedgerId: ledgerId,
            ),
          );
      final otherLedger = status == AiTaskStatus.confirmed && count > 1
          ? await repo.createLedger(name: '差旅账本')
          : ledgerId;
      // 逆序写入并混入未入账行，确保按任务顺序而非交易 ID 展示。
      for (var i = count; i >= 0; i--) {
        final time = DateTime(2026, 12, 29, 10, i);
        final note = i == 0 ? '略过这笔' : '车票 $i';
        final type = i == 2 ? 'income' : 'expense';
        final billLedger = i == 2 ? otherLedger : ledgerId;
        final txId = i == 0
            ? null
            : await repo.addTransaction(
                ledgerId: billLedger,
                type: type,
                amount: i.toDouble(),
                happenedAt: time,
                note: note,
              );
        await db.into(db.aiRecognitionDrafts).insert(
              AiRecognitionDraftsCompanion.insert(
                id: '$status-$i',
                taskId: status,
                sortIndex: Value(i),
                status: txId == null ? AiDraftStatus.discarded : status,
                type: type,
                amount: i.toDouble(),
                happenedAt: time,
                note: Value(note),
                ledgerId: billLedger,
                categoryName: const Value('交通'),
                accountName: const Value('零钱'),
                confirmedTransactionId: Value(txId),
              ),
            );
      }
    }

    for (final status in [AiTaskStatus.autoBooked, AiTaskStatus.confirmed]) {
      testWidgets('$status 多笔逐项打开对应交易，返回后可继续查看', (tester) async {
        await seed(status);
        final saved = await db.select(db.transactions).get();
        await tester.pumpWidget(wrap(
          const AiTaskCenterPage(initialTab: AiTaskCenterTab.done),
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('车票 1'));
        await tester.pumpAndSettle();
        expect(find.text('本次入账 · 2 笔'), findsOneWidget);
        expect(find.textContaining('略过这笔'), findsNothing);
        expect(find.text('12-29 10:02 · 零钱'), findsOneWidget);
        expect(find.text('-1.00'), findsOneWidget);
        expect(find.text('+2.00'), findsOneWidget);
        final first = find.text('交通（车票 1）');
        final second = find.text('交通（车票 2）');
        expect(tester.getTopLeft(first).dy,
            lessThan(tester.getTopLeft(second).dy));
        for (final i in [2, 1]) {
          await tester.tap(i == 2 ? second : first);
          await tester.pumpAndSettle();
          final detail = find.byType(TransactionDetailPage);
          final page = tester.widget<TransactionDetailPage>(detail);
          final bill = saved.singleWhere((t) => t.note == '车票 $i');
          expect(page.transactionId, bill.id);
          expect(page.ledgerId, bill.ledgerId);
          expect(find.text('车票 $i'), findsWidgets);
          final backLabel =
              MaterialLocalizations.of(tester.element(detail)).backButtonTooltip;
          await tester.tap(find.descendant(
              of: detail, matching: find.byTooltip(backLabel)));
          await tester.pumpAndSettle();
          expect(find.byType(BeeSheet), findsOneWidget);
        }
        container.read(hideAmountsProvider.notifier).state = true;
        await tester.pumpAndSettle();
        expect(find.text('+2.00'), findsNothing);
        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();
        expect(find.textContaining('2.00'), findsNothing);
        expect(await db.select(db.transactions).get(), saved);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 3));
      });
    }

    testWidgets('单笔直达详情，已忽略和已取消任务没有跳转入口', (tester) async {
      await seed(AiTaskStatus.confirmed, count: 1);
      await seed(AiTaskStatus.discarded, count: 0);
      await seed(AiTaskStatus.cancelled, count: 0);
      await tester.pumpWidget(wrap(
        const AiTaskCenterPage(initialTab: AiTaskCenterTab.done),
      ));
      await tester.pumpAndSettle();
      for (final status in ['已忽略', '已取消']) {
        await tester.tap(find.text(status).last);
        await tester.pumpAndSettle();
        expect(find.byType(BeeSheet), findsNothing);
        expect(find.byType(TransactionDetailPage), findsNothing);
      }
      await tester.tap(find.textContaining('车票 1'));
      await tester.pumpAndSettle();
      expect(find.byType(BeeSheet, skipOffstage: false), findsNothing);
      expect(
          tester
              .widget<TransactionDetailPage>(find.byType(TransactionDetailPage))
              .transactionId,
          (await db.select(db.transactions).getSingle()).id);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
    });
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

  ({ProviderContainer container, AiChatRunManager manager})
      createChatScopedContainer({
    required core.AgentModel model,
    String Function()? runIdFactory,
  }) {
    final memory = LocalAgentMemoryRepository(db);
    final bookkeeper = AiBookkeeper(
      repository: repo,
      engine: _NoopEngine(),
      persister: BillCreationService(repo),
    );
    final facade = AgentAppFacade(
      model: model,
      memoryRepository: memory,
      toolGateway: BeeCountLocalAgentToolGateway(
        repository: repo,
        database: db,
        bookkeeper: bookkeeper,
        memoryRepository: memory,
      ),
      permissionStore: _InMemoryChatPermissionStore(),
      executionSettingsStore: _InMemoryChatExecutionSettingsStore(),
    );
    final chatService = AIChatService(repo: repo, agentFacade: facade);
    final selection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: AIServiceProviderConfig(
        id: 'deepseek',
        name: 'DeepSeek',
        apiKey: 'offline-key',
        baseUrl: 'https://api.deepseek.com',
        textModel: 'deepseek-chat',
        createdAt: DateTime.utc(2026),
      ),
      modelId: 'deepseek-chat',
    );
    late ProviderContainer scopedContainer;
    final manager = AiChatRunManager(
      db: db,
      repository: repo,
      chatService: chatService,
      memoryRepository: memory,
      executionSettingsStore: _InMemoryChatExecutionSettingsStore(),
      l10nResolver: () => AppLocalizationsZh(),
      backgroundBridge: AiTaskBackgroundBridge(enabled: false),
      chatSelectionResolver: () async => selection,
      isPrivacyMode: () => scopedContainer.read(hideAmountsProvider),
      runIdFactory: runIdFactory,
    );
    scopedContainer = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        aiTaskQueueServiceProvider.overrideWithValue(queue),
        aiExtractionEngineProvider.overrideWithValue(_NoopEngine()),
        aiConfigProvider.overrideWith((_) => AIConfigNotifier()),
        budgetOverviewProvider.overrideWith((_) async => null),
        aiTaskBackgroundBridgeProvider.overrideWithValue(
          AiTaskBackgroundBridge(enabled: false),
        ),
        aiChatRunManagerProvider.overrideWith((_) => manager),
      ],
    );
    return (container: scopedContainer, manager: manager);
  }

  Widget wrapScoped(
    ProviderContainer scopedContainer,
    Widget child, {
    Locale locale = const Locale('zh'),
  }) {
    return UncontrolledProviderScope(
      container: scopedContainer,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: beeTheme(),
        home: child,
      ),
    );
  }

  testWidgets('AiTaskCenterPage 四分栏展示聊天任务：进行中/待确认/异常/已处理及操作按钮',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final l = AppLocalizationsZh();
    final now = DateTime.now();
    final convRunning = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('进行中会话'),
      ),
    );
    final convWaiting = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('待确认会话'),
      ),
    );
    final convInterrupted = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('异常中断会话'),
      ),
    );
    final convCompleted = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('已完成会话'),
      ),
    );

    // 预置 1 条 interrupted 与 1 条 completed 快照，由 recoverInterruptedRuns 加载
    SharedPreferences.setMockInitialValues({
      AiChatRunManager.activeRunsPrefsKey: jsonEncode([
        AiChatRunRecord(
          runId: 'chat-run-interrupted',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convInterrupted,
          userPrompt: '查询上月房租与水电明细',
          modelLabel: 'DeepSeek · DeepSeek Chat',
          status: AiChatRunStatus.interrupted,
          unread: true,
          startedAt: now.subtract(const Duration(minutes: 10)),
          finishedAt: now.subtract(const Duration(minutes: 9)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'chat-run-completed',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convCompleted,
          userPrompt: '汇总本周餐饮开销',
          modelLabel: 'DeepSeek · DeepSeek Chat',
          status: AiChatRunStatus.completed,
          unread: true,
          startedAt: now.subtract(const Duration(minutes: 6)),
          finishedAt: now.subtract(const Duration(minutes: 5)),
        ).toSnapshotJson(),
      ]),
    });

    final runningEntered = Completer<void>();
    final runningHold = Completer<core.AgentTurn>();
    addTearDown(() {
      if (!runningHold.isCompleted) {
        runningHold.complete(const core.AgentTurn.finalText('兜底结束'));
      }
    });

    final model = _DispatchChatModel((request) async {
      if (request.text.contains('分析本月支出趋势')) {
        if (!runningEntered.isCompleted) runningEntered.complete();
        return runningHold.future;
      }
      if (request.toolData.isEmpty) {
        return core.AgentTurn.toolCalls([
          core.AgentToolCall(
            id: 'write-1',
            name: 'record_transaction_from_text',
            arguments: {'sourceText': request.text, 'receiptOnly': true},
          ),
        ]);
      }
      return const core.AgentTurn.finalText('已完成');
    });

    var seq = 0;
    final scoped = createChatScopedContainer(
      model: model,
      runIdFactory: () => 'chat-run-live-${++seq}',
    );
    addTearDown(scoped.container.dispose);

    final manager = scoped.manager;
    await manager.recoverInterruptedRuns();

    // 启动 1 条进行中（running）聊天任务
    final runningRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convRunning,
      text: '分析本月支出趋势',
      ledgerName: '默认账本',
    ))!;
    await _pumpUntil(tester, () => runningEntered.isCompleted);

    // 启动 1 条待确认（awaitingConfirmation）聊天任务
    final waitingRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convWaiting,
      text: '午餐花了 48 元，帮我记一笔',
      ledgerName: '默认账本',
    ))!;
    await _pumpUntil(
      tester,
      () =>
          manager.runById(waitingRun.runId)?.status ==
          AiChatRunStatus.awaitingConfirmation,
    );
    expect(
      manager.runById(waitingRun.runId)?.status,
      AiChatRunStatus.awaitingConfirmation,
    );
    expect(manager.summary.runningCount, 1);
    expect(manager.summary.awaitingConfirmationCount, 1);
    expect(manager.summary.interruptedCount, 1);
    expect(manager.summary.completedUnreadCount, 1);

    await tester.pumpWidget(
      wrapScoped(scoped.container, const AiTaskCenterPage()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 四分栏计数徽标均准确显示
    expect(find.text('${l.aiTaskTabPending} 1'), findsOneWidget);
    expect(find.text('${l.aiTaskTabRunning} 1'), findsOneWidget);
    expect(find.text('${l.aiTaskTabAnomaly} 1'), findsOneWidget);
    expect(find.text('${l.aiTaskTabDone} 1'), findsOneWidget);

    // 1. 默认处于「待确认」分栏：展示 awaitingConfirmation 卡片与「去确认」
    expect(
      find.byKey(ValueKey('chat-run-task-card-${waitingRun.runId}')),
      findsOneWidget,
    );
    expect(find.text(l.aiChatRunStatusWait), findsOneWidget);
    expect(find.text('午餐花了 48 元，帮我记一笔'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('chat-run-open-${waitingRun.runId}')),
        matching: find.text(l.aiChatRunGoConfirm),
      ),
      findsOneWidget,
    );

    // 2. 切到「进行中」分栏：展示 running 卡片，含「停止生成」与「回到对话」按钮
    await tester.tap(find.text('${l.aiTaskTabRunning} 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.byKey(ValueKey('chat-run-task-card-${runningRun.runId}')),
      findsOneWidget,
    );
    expect(find.text(l.aiChatRunStatusRunning), findsOneWidget);
    expect(find.text('分析本月支出趋势'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('chat-run-stop-${runningRun.runId}')),
        matching: find.text(l.aiChatRunStopAction),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('chat-run-open-${runningRun.runId}')),
        matching: find.text(l.aiChatRunReturnToChat),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chat-run-os-kill-note')),
      findsOneWidget,
    );

    // 3. 切到「异常」分栏：展示 interrupted 卡片
    await tester.tap(find.text('${l.aiTaskTabAnomaly} 1'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('chat-run-task-card-chat-run-interrupted')),
      findsOneWidget,
    );
    expect(find.text(l.aiChatRunStatusInterrupted), findsOneWidget);
    expect(find.text('查询上月房租与水电明细'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('chat-run-open-chat-run-interrupted')),
        matching: find.text(l.aiChatRunReturnToChat),
      ),
      findsOneWidget,
    );

    // 4. 切到「已处理」分栏：展示 completed 卡片与「查看回答」
    await tester.tap(find.text('${l.aiTaskTabDone} 1'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('chat-run-task-card-chat-run-completed')),
      findsOneWidget,
    );
    expect(find.text(l.aiChatRunStatusDone), findsOneWidget);
    expect(find.text('汇总本周餐饮开销'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('chat-run-open-chat-run-completed')),
        matching: find.text(l.aiChatRunViewAnswer),
      ),
      findsOneWidget,
    );

    // 5. 回到「进行中」并点击「停止生成」，验证任务真正停止并迁入「已处理」
    await tester.tap(find.text('${l.aiTaskTabRunning} 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(ValueKey('chat-run-stop-${runningRun.runId}')));
    await _pumpUntil(
      tester,
      () => manager.runById(runningRun.runId)?.status == AiChatRunStatus.stopped,
    );
    await tester.pumpAndSettle();

    expect(manager.runById(runningRun.runId)?.status, AiChatRunStatus.stopped);
    expect(find.text('${l.aiTaskTabDone} 2'), findsOneWidget);

    await manager.stopRun(waitingRun.runId);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('隐藏金额隐私模式下，任务中心聊天卡片与首页提醒条均脱敏展示 aiChatRunPrivacySummary',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final l = AppLocalizationsZh();
    const sensitivePrompt = '秘密薪资转账 88888 元给张三';
    final privacySummary = l.aiChatRunPrivacySummary('默认账本');

    SharedPreferences.setMockInitialValues({
      HomeReminderPolicy.budgetKey: true,
      HomeReminderPolicy.monthlyKey: '2026-12',
      HomeReminderPolicy.annualKey: 2026,
    });

    final convId = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('隐私对话'),
      ),
    );
    final model = _DispatchChatModel((request) async {
      if (request.toolData.isEmpty) {
        return core.AgentTurn.toolCalls([
          core.AgentToolCall(
            id: 'write-privacy',
            name: 'record_transaction_from_text',
            arguments: {'sourceText': request.text, 'receiptOnly': true},
          ),
        ]);
      }
      return const core.AgentTurn.finalText('已完成');
    });

    final scoped = createChatScopedContainer(
      model: model,
      runIdFactory: () => 'chat-run-privacy-1',
    );
    addTearDown(scoped.container.dispose);

    final manager = scoped.manager;
    final waitingRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convId,
      text: sensitivePrompt,
      ledgerName: '默认账本',
    ))!;
    await _pumpUntil(
      tester,
      () =>
          manager.runById(waitingRun.runId)?.status ==
          AiChatRunStatus.awaitingConfirmation,
    );
    expect(
      manager.runById(waitingRun.runId)?.status,
      AiChatRunStatus.awaitingConfirmation,
    );

    await tester.pumpWidget(
      wrapScoped(
        scoped.container,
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
              const Expanded(
                child: AiTaskCenterPage(initialTab: AiTaskCenterTab.pending),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeBanner = find.byKey(const ValueKey('home-ai-task-banner'));
    final taskCard =
        find.byKey(ValueKey('chat-run-task-card-${waitingRun.runId}'));
    expect(homeBanner, findsOneWidget);
    expect(taskCard, findsOneWidget);

    // 隐私模式关闭时，首页提醒条和任务中心卡片显示原始用户输入
    expect(
      find.descendant(
        of: homeBanner,
        matching: find.textContaining(sensitivePrompt),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: taskCard, matching: find.text(sensitivePrompt)),
      findsOneWidget,
    );

    // 开启隐藏金额隐私模式 -> 两者均隐藏原始 prompt 并显示 aiChatRunPrivacySummary
    scoped.container.read(hideAmountsProvider.notifier).state = true;
    await tester.pumpAndSettle();

    expect(find.textContaining(sensitivePrompt), findsNothing);
    expect(
      find.descendant(of: homeBanner, matching: find.text(privacySummary)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: taskCard, matching: find.text(privacySummary)),
      findsOneWidget,
    );

    await manager.stopRun(waitingRun.runId);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'AiTaskCenterPage 本机模型聊天卡片在简中 / 繁中 / 英文下按语言渲染路由标签，兼容剥离旧「本机 · 」前缀',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final convId = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('本机多语言'),
      ),
    );
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      AiChatRunManager.activeRunsPrefsKey: jsonEncode([
        AiChatRunRecord(
          runId: 'local-new-format',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convId,
          userPrompt: 'New format prompt',
          modelLabel: 'Qwen3.5 0.8B',
          isOnDevice: true,
          status: AiChatRunStatus.completed,
          startedAt: now.subtract(const Duration(minutes: 3)),
          finishedAt: now.subtract(const Duration(minutes: 2)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'local-legacy-prefix',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convId,
          userPrompt: 'Legacy prefix prompt',
          modelLabel: '本机 · Qwen3.5 2B',
          isOnDevice: true,
          status: AiChatRunStatus.completed,
          startedAt: now.subtract(const Duration(minutes: 5)),
          finishedAt: now.subtract(const Duration(minutes: 4)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'local-empty-name',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convId,
          userPrompt: 'Empty model name prompt',
          modelLabel: '',
          isOnDevice: true,
          status: AiChatRunStatus.completed,
          startedAt: now.subtract(const Duration(minutes: 7)),
          finishedAt: now.subtract(const Duration(minutes: 6)),
        ).toSnapshotJson(),
      ]),
    });

    final scoped = createChatScopedContainer(
      model: _DispatchChatModel((_) async => const core.AgentTurn.finalText('ok')),
    );
    addTearDown(scoped.container.dispose);
    await scoped.manager.recoverInterruptedRuns();

    final zh = AppLocalizationsZh();
    final zhTw = AppLocalizationsZhTw();
    final en = AppLocalizationsEn();

    for (final (locale, ledgerLabel, localTag, forbidSimplified) in [
      (
        const Locale('zh'),
        zh.ledgersDefaultLedgerName,
        zh.aiRouteLocalTag,
        false,
      ),
      (
        const Locale('zh', 'TW'),
        zhTw.ledgersDefaultLedgerName,
        zhTw.aiRouteLocalTag,
        true,
      ),
      (
        const Locale('en'),
        en.ledgersDefaultLedgerName,
        en.aiRouteLocalTag,
        true,
      ),
    ]) {
      await tester.pumpWidget(
        wrapScoped(
          scoped.container,
          const AiTaskCenterPage(initialTab: AiTaskCenterTab.done),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('$ledgerLabel · $localTag · Qwen3.5 0.8B'),
        findsOneWidget,
      );
      expect(
        find.text('$ledgerLabel · $localTag · Qwen3.5 2B'),
        findsOneWidget,
      );
      expect(
        find.text('$ledgerLabel · $localTag'),
        findsOneWidget,
      );
      if (forbidSimplified) {
        expect(find.textContaining('本机'), findsNothing);
      }
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AiTaskCenterPage(openedFromChat: true) 点返回对话时 pop 并回传会话 ID 不叠推新聊天页',
      (tester) async {
    final convId = await repo.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('返回目标会话'),
      ),
    );
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      AiChatRunManager.activeRunsPrefsKey: jsonEncode([
        AiChatRunRecord(
          runId: 'chat-pop-target',
          ledgerId: ledgerId,
          ledgerName: '默认账本',
          conversationId: convId,
          userPrompt: '返回已有对话测试',
          modelLabel: 'DeepSeek · DeepSeek Chat',
          status: AiChatRunStatus.completed,
          startedAt: now.subtract(const Duration(minutes: 2)),
          finishedAt: now.subtract(const Duration(minutes: 1)),
        ).toSnapshotJson(),
      ]),
    });

    final scoped = createChatScopedContainer(
      model: _DispatchChatModel((_) async => const core.AgentTurn.finalText('ok')),
    );
    addTearDown(scoped.container.dispose);
    await scoped.manager.recoverInterruptedRuns();

    await tester.pumpWidget(
      wrapScoped(
        scoped.container,
        Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: ElevatedButton(
                key: const ValueKey('push-task-center-from-chat'),
                onPressed: () => Navigator.of(ctx).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AiTaskCenterPage(
                      initialTab: AiTaskCenterTab.done,
                      openedFromChat: true,
                    ),
                  ),
                ),
                child: const Text('模拟聊天页打开任务中心'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('push-task-center-from-chat')));
    await tester.pumpAndSettle();
    expect(find.byType(AiTaskCenterPage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-run-open-chat-pop-target')));
    await tester.pumpAndSettle();

    expect(find.byType(AiTaskCenterPage), findsNothing);
    expect(find.byType(AIChatPage), findsNothing);
    expect(
      find.byKey(const ValueKey('push-task-center-from-chat')),
      findsOneWidget,
    );
    expect(scoped.container.read(pendingAiChatConversationIdProvider), convId);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}

final class _DispatchChatModel implements core.AgentModel {
  _DispatchChatModel(this._handler);

  final Future<core.AgentTurn> Function(core.AgentRequest request) _handler;

  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest request) =>
      _handler(request);
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() ready) async {
  for (var attempt = 0; attempt < 100 && !ready(); attempt++) {
    await tester.pump(const Duration(milliseconds: 20));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
  }
  expect(ready(), isTrue, reason: 'Expected state did not arrive');
}

final class _InMemoryChatPermissionStore implements AgentToolPermissionStore {
  @override
  Future<AgentToolPermission?> permissionFor(String toolName) async {
    if (AgentToolPermissionCatalog.find(toolName)?.mutatesLocalData == false) {
      return AgentToolPermission.alwaysAllow;
    }
    return AgentToolPermission.ask;
  }

  @override
  Future<Map<String, AgentToolPermission>> readAll() async => const {};

  @override
  Future<void> restoreDefaults() async {}

  @override
  Future<void> setPermission(
    String toolName,
    AgentToolPermission permission,
  ) async {}
}

final class _InMemoryChatExecutionSettingsStore
    implements AgentExecutionSettingsStore {
  AgentExecutionSettings _settings = AgentExecutionSettings();

  @override
  Future<AgentExecutionSettings> read() async => _settings;

  @override
  Future<void> setMaximumModelTurns(int value) async {
    _settings = _settings.copyWith(maximumModelTurns: value);
  }

  @override
  Future<void> setThinkingMode(AgentThinkingMode mode) async {
    _settings = _settings.copyWith(thinkingMode: mode);
  }

  @override
  Future<void> setThinkingEffort(AIThinkingEffort effort) async {
    _settings = _settings.copyWith(thinkingEffort: effort);
  }

  @override
  Future<void> setBookkeepingThinkingMode(AgentThinkingMode mode) async {
    _settings = _settings.copyWith(bookkeepingThinkingMode: mode);
  }

  @override
  Future<void> setContextWindowMode(AgentContextWindowMode mode) async {
    _settings = _settings.copyWith(contextWindowMode: mode);
  }

  @override
  Future<void> setGenerationOptions(AgentGenerationOptions options) async {
    _settings = _settings.copyWith(generationOptions: options);
  }
}
