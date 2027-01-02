import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart' as core;
import 'package:beecount/agent/memory/agent_memory_repository.dart';
import 'package:beecount/agent/memory/local_agent_conversation_summary_store.dart';
import 'package:beecount/agent/memory/local_agent_memory_repository.dart';
import 'package:beecount/agent/model/native_tool_agent_model.dart';
import 'package:beecount/agent/permission/agent_tool_permission.dart';
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/tools/local_agent_tools.dart';
import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/data/db.dart' hide AgentToolCall;
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/services/ai/agent_app_facade.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/ai_chat_request_options.dart';
import 'package:beecount/services/ai/ai_chat_run_manager.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:beecount/services/ai/chat_receipt_store.dart';
import 'package:beecount/services/ai/chat_session_store.dart';
import 'package:beecount/services/ai/task_center/ai_task_background_bridge.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryPermissionStore implements AgentToolPermissionStore {
  _InMemoryPermissionStore({
    this.defaultPermission = AgentToolPermission.ask,
    Map<String, AgentToolPermission>? overrides,
  }) : _values = Map<String, AgentToolPermission>.of(overrides ?? const {});

  final AgentToolPermission defaultPermission;
  final Map<String, AgentToolPermission> _values;

  @override
  Future<AgentToolPermission?> permissionFor(String toolName) async {
    if (_values.containsKey(toolName)) return _values[toolName];
    if (AgentToolPermissionCatalog.find(toolName)?.mutatesLocalData == false) {
      return AgentToolPermission.alwaysAllow;
    }
    return defaultPermission;
  }

  @override
  Future<Map<String, AgentToolPermission>> readAll() async => Map.of(_values);

  @override
  Future<void> restoreDefaults() async => _values.clear();

  @override
  Future<void> setPermission(
    String toolName,
    AgentToolPermission permission,
  ) async {
    _values[toolName] = permission;
  }
}

class _FixedExecutionSettingsStore implements AgentExecutionSettingsStore {
  _FixedExecutionSettingsStore([AgentExecutionSettings? initial])
      : _settings = initial ?? AgentExecutionSettings();

  AgentExecutionSettings _settings;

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

class _StubExtractionEngine implements AiExtractionEngine {
  _StubExtractionEngine({this.bills = const []});

  final List<BillInfo> bills;

  @override
  Future<List<BillInfo>> extractFromImage(
    image,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      const [];

  @override
  Future<AudioExtractionResult> extractFromAudio(
    audio,
    AiExtractionContext ctx, {
    Future<void> Function(String text)? onTranscribed,
  }) async =>
      const AudioExtractionResult();

  @override
  Future<List<BillInfo>> extractFromText(
    String text,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      bills;

  @override
  Future<String?> speechToText(audio) async => null;
}

class _CapturingAgentModel implements core.AgentModel {
  _CapturingAgentModel(this._turns);

  final List<core.AgentTurn> _turns;
  final List<core.AgentRequest> requests = [];

  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest request) async {
    requests.add(request);
    final idx = requests.length - 1;
    if (idx < _turns.length) return _turns[idx];
    return const core.AgentTurn.finalText('已完成');
  }
}

ResolvedAIModelSelection _cloudSelection({
  String providerId = 'deepseek',
  String providerName = 'DeepSeek',
  String modelId = 'deepseek-chat',
}) {
  final provider = AIServiceProviderConfig(
    id: providerId,
    name: providerName,
    apiKey: 'test-key',
    baseUrl: 'https://api.deepseek.com/v1',
    textModel: modelId,
    createdAt: DateTime.utc(2026),
  );
  return ResolvedAIModelSelection(
    scene: AICapabilityType.chat,
    provider: provider,
    modelId: modelId,
  );
}

ResolvedAIModelSelection _onDeviceSelection() {
  final provider = AIServiceProviderConfig.onDevice('Qwen3.5 2B');
  return ResolvedAIModelSelection(
    scene: AICapabilityType.chat,
    provider: provider,
    modelId: 'Qwen3.5 2B',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh');
  });

  late BeeDatabase db;
  late LocalRepository repo;
  late LocalAgentMemoryRepository memoryRepo;
  late ChatSessionStore sessionStore;
  late int ledgerId;
  late int conversationId;
  late DateTime clock;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime(2026, 12, 28, 12, 0);
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    memoryRepo = LocalAgentMemoryRepository(db);
    sessionStore = ChatSessionStore(db);
    ledgerId = await repo.createLedger(name: '日常账本');
    await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createAccount(ledgerId: ledgerId, name: '微信零钱');
    conversationId = await sessionStore.open(ledgerId);
  });

  tearDown(() async {
    await db.close();
  });

  AiChatRunManager createManager({
    required core.AgentModel model,
    AiExtractionEngine? extractionEngine,
    AgentToolPermissionStore? permissionStore,
    AgentExecutionSettingsStore? settingsStore,
    AiTaskBackgroundBridge? bridge,
    Future<ResolvedAIModelSelection?> Function()? selectionResolver,
    String? Function()? currentUserIdResolver,
    AiChatAfterBillPersistedCallback? onAfterBillPersisted,
    String Function()? runIdFactory,
  }) {
    final bookkeeper = AiBookkeeper(
      repository: repo,
      engine: extractionEngine ?? _StubExtractionEngine(),
      persister: BillCreationService(repo),
    );
    final gateway = BeeCountLocalAgentToolGateway(
      repository: repo,
      database: db,
      bookkeeper: bookkeeper,
      memoryRepository: memoryRepo,
    );
    final facade = AgentAppFacade(
      memoryRepository: memoryRepo,
      toolGateway: gateway,
      permissionStore: permissionStore ?? _InMemoryPermissionStore(),
      executionSettingsStore: settingsStore ?? _FixedExecutionSettingsStore(),
      scopedConversationHistoryLoader: sessionStore.modelHistory,
      boundaryTimestampLoader: sessionStore.messageCreatedAt,
      contextCompressor: core.AgentConversationContextCompressor(
        store: LocalAgentConversationSummaryStore(db),
      ),
      model: model,
      now: () => clock,
    );
    final chatService = AIChatService(repo: repo, agentFacade: facade);
    return AiChatRunManager(
      db: db,
      repository: repo,
      chatService: chatService,
      memoryRepository: memoryRepo,
      executionSettingsStore: settingsStore ?? _FixedExecutionSettingsStore(),
      l10nResolver: () => AppLocalizationsZh(),
      backgroundBridge: bridge ?? AiTaskBackgroundBridge(enabled: false),
      currentUserIdResolver: currentUserIdResolver,
      chatSelectionResolver:
          selectionResolver ?? () async => _cloudSelection(),
      onAfterBillPersisted: onAfterBillPersisted,
      runIdFactory: runIdFactory,
      now: () => clock,
      snapshotThrottle: const Duration(milliseconds: 50),
      snapshotCharThreshold: 10,
    );
  }

  test('OpenCode 在同一对话多次请求时稳定路由，切换对话或账号后隔离', () async {
    final config = _cloudSelection().provider.copyWith(
          baseUrl: 'https://opencode.ai/inference/go/v1',
        );
    final selection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: config,
      modelId: config.textModel,
    );
    final sessions = <String?>[];
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        final client = AIProviderFactory.createDio(config);
        sessions.add(client.options.headers['x-opencode-session'] as String?);
        client.close(force: true);
        return Stream.value({
          'choices': [
            {
              'delta': {'content': '已完成'},
              'finish_reason': 'stop',
            }
          ],
        });
      },
    );
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      selectionResolver: () async => selection,
    );
    addTearDown(manager.dispose);

    Future<void> send(int id) async {
      final run = await manager.startRun(
        ledgerId: ledgerId,
        conversationId: id,
        text: '查看本月支出',
      );
      final result = await manager.waitForRun(run!.runId);
      expect(result?.status, AiChatRunStatus.completed);
    }

    await send(conversationId);
    await send(conversationId);
    final other = await sessionStore.start(ledgerId, conversationId);
    await send(other);
    await manager.handleAccountChanged('another-account');
    await send(other);
    expect(sessions, hasLength(4));
    expect(sessions.first, isNotEmpty);
    expect(sessions[1], sessions.first);
    expect(sessions[2], isNot(sessions.first));
    expect(sessions[3], isNot(sessions[2]));
  });

  test(
      '1. 离开聊天(detachConversation)不中断请求，完成后仅写库一次且标记 unread，返回后清除未读',
      () async {
    final chunks = StreamController<Map<String, dynamic>>();
    final streamOpened = Completer<void>();
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        if (!streamOpened.isCompleted) streamOpened.complete();
        return chunks.stream;
      },
    );
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'run-bg-1',
    );
    addTearDown(() async {
      manager.dispose();
      if (!chunks.isClosed) await chunks.close();
    });

    final toasts = <AiChatBackgroundToastEvent>[];
    final toastSub = manager.toastEvents.listen(toasts.add);
    addTearDown(toastSub.cancel);

    manager.attachConversation(conversationId);
    final started = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '本月花了多少？',
    );
    expect(started, isNotNull);
    expect(started!.runId, 'run-bg-1');
    expect(manager.summary.runningCount, 1);

    // 单会话并发保护：同一会话运行中不允许再起第二个 run
    final duplicate = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '第二个问题',
    );
    expect(duplicate, isNull);

    await streamOpened.future.timeout(const Duration(seconds: 5));

    // 用户返回首页：移除页面监听，绝不取消正在执行的流
    manager.detachConversation(conversationId);
    expect(manager.activeRunForConversation(conversationId)?.status,
        AiChatRunStatus.running);

    chunks.add({
      'choices': [
        {
          'delta': {'content': '本月共支出 128.00 元。'},
          'finish_reason': 'stop',
        }
      ],
    });
    await chunks.close();

    final done =
        await manager.waitForRun('run-bg-1').timeout(const Duration(seconds: 5));
    expect(done, isNotNull);
    expect(done!.status, AiChatRunStatus.completed);
    expect(done.unread, isTrue);
    expect(done.persistedMessageId, isNotNull);
    expect(manager.summary.completedUnreadCount, 1);
    expect(manager.summary.hasAttention, isTrue);
    expect(toasts, hasLength(1));
    expect(toasts.single.conversationId, conversationId);

    // 验证 SQLite 中仅落库 1 条 assistant 回复
    final msgs = await (db.select(db.messages)
          ..where((m) => m.conversationId.equals(conversationId))
          ..orderBy([(m) => OrderingTerm.asc(m.id)]))
        .get();
    final assistantMsgs = msgs.where((m) => m.role == 'assistant').toList();
    expect(assistantMsgs, hasLength(1));
    expect(assistantMsgs.single.content, '本月共支出 128.00 元。');

    // 用户重新回到对话 -> 消除未读
    manager.attachConversation(conversationId);
    expect(manager.runById('run-bg-1')?.unread, isFalse);
    expect(manager.summary.completedUnreadCount, 0);
  });

  test(
      '2. stopRun 显式停止：保留已到达部分内容、丢弃迟到片段，且不覆盖已入账回执',
      () async {
    // 子场景 A：流式文本中途停止 -> 保留部分文本并丢弃迟到 chunk
    final chunks = StreamController<Map<String, dynamic>>();
    final firstDelta = Completer<void>();
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) => chunks.stream,
    );
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'run-stop-partial',
    );
    addTearDown(() async {
      manager.dispose();
      if (!chunks.isClosed) await chunks.close();
    });

    manager.addListener(() {
      final run = manager.runById('run-stop-partial');
      if (run != null &&
          run.streamingText.contains('已收到前半段') &&
          !firstDelta.isCompleted) {
        firstDelta.complete();
      }
    });

    final started = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '帮我分析今年消费趋势',
    );
    expect(started, isNotNull);

    chunks.add({
      'choices': [
        {
          'delta': {'content': '已收到前半段分析内容'},
        }
      ],
    });
    await firstDelta.future.timeout(const Duration(seconds: 5));

    await manager.stopRun('run-stop-partial');

    // 迟到 chunk 必须被完全丢弃
    chunks.add({
      'choices': [
        {
          'delta': {'content': '迟到片段不应出现'},
        }
      ],
    });
    await Future<void>.delayed(const Duration(milliseconds: 20));

    final stopped = manager.runById('run-stop-partial');
    expect(stopped?.status, AiChatRunStatus.stopped);
    expect(stopped?.streamingText, '已收到前半段分析内容');
    expect(stopped?.streamingText, isNot(contains('迟到片段')));

    final savedMsg = await repo.getMessageById(stopped!.persistedMessageId!);
    expect(savedMsg, isNotNull);
    final savedMeta = jsonDecode(savedMsg!.metadata!) as Map<String, dynamic>;
    expect(savedMeta['replyStatus'], 'stopped');
    expect(savedMeta['partialText'], '已收到前半段分析内容');

    // 子场景 B：若已提交账单回执后立即点击停止 -> 保留原账单回执不被覆盖
    final conv2 = await sessionStore.start(ledgerId, conversationId);
    final afterRecordChunks = StreamController<Map<String, dynamic>>();
    final secondTurnReached = Completer<void>();
    final transport2 = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        if (messages.any((m) => m['role'] == 'tool')) {
          if (!secondTurnReached.isCompleted) secondTurnReached.complete();
          return afterRecordChunks.stream;
        }
        return Stream.value({
          'choices': [
            {
              'delta': {
                'tool_calls': [
                  {
                    'index': 0,
                    'id': 'call-rec-1',
                    'function': {
                      'name': 'record_transaction_from_text',
                      'arguments': jsonEncode({'sourceText': '午饭 35 元'}),
                    },
                  }
                ]
              },
              'finish_reason': 'tool_calls',
            }
          ],
        });
      },
    );
    final manager2 = createManager(
      model: NativeToolAgentModel(transport: transport2),
      extractionEngine: _StubExtractionEngine(bills: [
        BillInfo(
          amount: -35,
          type: BillType.expense,
          category: '餐饮',
          account: '微信零钱',
          time: clock,
          note: '午饭',
        ),
      ]),
      permissionStore: _InMemoryPermissionStore(
        overrides: {
          'record_transaction_from_text': AgentToolPermission.alwaysAllow,
        },
      ),
      runIdFactory: () => 'run-stop-after-receipt',
    );
    addTearDown(() async {
      manager2.dispose();
      if (!afterRecordChunks.isClosed) await afterRecordChunks.close();
    });

    await manager2.startRun(
      ledgerId: ledgerId,
      conversationId: conv2,
      text: '午饭 35 元',
    );
    await secondTurnReached.future.timeout(const Duration(seconds: 5));

    // 此时账单已落库并写入 agentReceipt，再点停止绝不能覆盖回执
    await manager2.stopRun('run-stop-after-receipt');

    final stopped2 = manager2.runById('run-stop-after-receipt');
    expect(stopped2?.status, AiChatRunStatus.stopped);
    expect(stopped2?.persistedMessageId, isNotNull);
    final receiptMsg = await repo.getMessageById(stopped2!.persistedMessageId!);
    expect(receiptMsg?.messageType, 'bill_card');
    final allConv2Msgs = await (db.select(db.messages)
          ..where((m) =>
              m.conversationId.equals(conv2) & m.role.equals('assistant')))
        .get();
    expect(allConv2Msgs, hasLength(1));
    expect(allConv2Msgs.single.messageType, 'bill_card');
  });

  test(
      '3. 离开期间触发写账授权 -> 挂起 awaitingConfirmation 不自动入账，返回确认后执行一次；拒绝则保留只读结果',
      () async {
    var postPersistCount = 0;
    final authWaiting = Completer<void>();
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        if (messages.any((m) => m['role'] == 'tool')) {
          return Stream.value({
            'choices': [
              {
                'delta': {'content': '已经为你记录好了。'},
                'finish_reason': 'stop',
              }
            ],
          });
        }
        return Stream.value({
          'choices': [
            {
              'delta': {
                'tool_calls': [
                  {
                    'index': 0,
                    'id': 'call-write-1',
                    'function': {
                      'name': 'record_transaction_from_text',
                      'arguments': jsonEncode({'sourceText': '买咖啡花了 28 元'}),
                    },
                  }
                ]
              },
              'finish_reason': 'tool_calls',
            }
          ],
        });
      },
    );

    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      extractionEngine: _StubExtractionEngine(bills: [
        BillInfo(
          amount: -28,
          type: BillType.expense,
          category: '餐饮',
          account: '微信零钱',
          time: clock,
          note: '咖啡',
        ),
      ]),
      permissionStore: _InMemoryPermissionStore(
        defaultPermission: AgentToolPermission.ask,
      ),
      onAfterBillPersisted: (_) async => postPersistCount++,
      runIdFactory: () => 'run-write-confirm',
    );
    addTearDown(manager.dispose);

    final toasts = <AiChatBackgroundToastEvent>[];
    final sub = manager.toastEvents.listen(toasts.add);
    addTearDown(sub.cancel);

    manager.addListener(() {
      final run = manager.runById('run-write-confirm');
      if (run?.status == AiChatRunStatus.awaitingConfirmation &&
          !authWaiting.isCompleted) {
        authWaiting.complete();
      }
    });

    // 用户离开对话页面
    manager.detachConversation(conversationId);
    await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '买咖啡花了 28 元',
    );

    await authWaiting.future.timeout(const Duration(seconds: 5));

    final waiting = manager.runById('run-write-confirm')!;
    expect(waiting.status, AiChatRunStatus.awaitingConfirmation);
    expect(waiting.pendingAuthorization?.toolName,
        'record_transaction_from_text');
    expect(waiting.isWriteAttempt, isTrue);
    expect(manager.summary.awaitingConfirmationCount, 1);
    expect(manager.summary.mostUrgentRun?.runId, 'run-write-confirm');
    // 未确认前绝不入账
    await Future<void>.delayed(Duration.zero);
    expect(toasts.any((t) => t.status == AiChatRunStatus.awaitingConfirmation),
        isTrue);
    expect(await db.select(db.transactions).get(), isEmpty);

    // 跨账本误点确认被拦截
    expect(
      manager.resolveAuthorization(
        'run-write-confirm',
        AgentToolAuthorizationChoice.allowOnce,
        currentLedgerId: ledgerId + 99,
      ),
      isFalse,
    );
    expect(await db.select(db.transactions).get(), isEmpty);

    // 回到原账本与原对话并确认 -> 执行一次并触发后处理
    manager.attachConversation(conversationId);
    expect(
      manager.resolveAuthorization(
        'run-write-confirm',
        AgentToolAuthorizationChoice.allowOnce,
        currentLedgerId: ledgerId,
      ),
      isTrue,
    );

    final done = await manager
        .waitForRun('run-write-confirm')
        .timeout(const Duration(seconds: 5));
    expect(done?.status, AiChatRunStatus.completed);
    final txs = await db.select(db.transactions).get();
    expect(txs, hasLength(1));
    expect(txs.single.amount, closeTo(28, 0.001));
    expect(postPersistCount, 1);

    // 子场景 B：拒绝写账后保留只读查询结果
    final convDecline = await sessionStore.start(ledgerId, conversationId);
    final declineAuthWait = Completer<void>();
    var step = 0;
    const mixedPrompt = '查一下本月支出，顺便记一笔奶茶 18 元';
    final declineModel = _CapturingAgentModel([
      core.AgentTurn.toolCalls([
        core.AgentToolCall(
          id: 'read-1',
          name: 'get_period_overview',
          arguments: const {'period': 'current_month'},
        ),
      ]),
      core.AgentTurn.toolCalls([
        core.AgentToolCall(
          id: 'write-2',
          name: 'record_transaction_from_text',
          arguments: const {'sourceText': mixedPrompt},
        ),
      ]),
      const core.AgentTurn.finalText('本月支出为 28 元。'),
    ]);
    final managerDecline = createManager(
      model: declineModel,
      permissionStore: _InMemoryPermissionStore(
        defaultPermission: AgentToolPermission.ask,
      ),
      runIdFactory: () => 'run-write-decline-${++step}',
    );
    addTearDown(managerDecline.dispose);

    managerDecline.addListener(() {
      final run = managerDecline.activeRunForConversation(convDecline);
      if (run?.status == AiChatRunStatus.awaitingConfirmation &&
          !declineAuthWait.isCompleted) {
        declineAuthWait.complete();
      }
    });

    final startedDecline = await managerDecline.startRun(
      ledgerId: ledgerId,
      conversationId: convDecline,
      text: mixedPrompt,
    );
    await declineAuthWait.future.timeout(const Duration(seconds: 5));

    expect(
      managerDecline.resolveAuthorization(
        startedDecline!.runId,
        AgentToolAuthorizationChoice.deny,
      ),
      isTrue,
    );

    final declineDone = await managerDecline
        .waitForRun(startedDecline.runId)
        .timeout(const Duration(seconds: 5));
    expect(declineDone?.status, AiChatRunStatus.completed);
    // 仍只有前面那 1 笔咖啡，拒绝的奶茶未入账，且只读结果保留
    expect(await db.select(db.transactions).get(), hasLength(1));
    final reply = await repo.getMessageById(declineDone!.persistedMessageId!);
    expect(reply?.content, contains('已取消'));
    expect(reply?.content, contains('本月支出为 28 元'));
  });

  test(
      '4. 模拟系统终止(OS kill)：recoverInterruptedRuns 标记 interrupted、保留部分内容、对账 agent_runs、绝不自动重放，且已有回执拒绝重试',
      () async {
    // 构造两条上次进程被杀时的活跃快照：
    // 1) 普通只读流式任务，已收到部分文本，尚未落库
    // 2) 写账任务，但在被杀前其实已经把账单回执写入了 SQLite
    final source1 = await repo.createMessage(
      MessagesCompanion.insert(
        conversationId: conversationId,
        role: 'user',
        content: '帮我复盘本月支出',
        messageType: 'text',
        metadata: Value(jsonEncode({'contextLedgerId': ledgerId})),
      ),
    );
    await memoryRepo.createRun(
      runId: 'killed-read-run',
      ledgerId: ledgerId,
      userMessage: '帮我复盘本月支出',
    );

    final conv2 = await sessionStore.start(ledgerId, conversationId);
    final source2 = await repo.createMessage(
      MessagesCompanion.insert(
        conversationId: conv2,
        role: 'user',
        content: '记一笔打车 45 元',
        messageType: 'text',
        metadata: Value(jsonEncode({'contextLedgerId': ledgerId})),
      ),
    );
    final txId = await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 45,
      happenedAt: clock,
      note: '打车',
    );
    final srcRow2 = (await repo.getMessageById(source2))!;
    await ChatReceiptStore(db).save(
      srcRow2,
      jsonDecode(srcRow2.metadata!) as Map<String, dynamic>,
      await AiBookkeeper(
        repository: repo,
        engine: _StubExtractionEngine(),
        persister: BillCreationService(repo),
      ).persistBills(
        bills: [
          BillInfo(
            amount: -45,
            type: BillType.expense,
            category: '餐饮',
            account: '微信零钱',
            time: clock,
            note: '打车',
          ),
        ],
        ledgerId: ledgerId,
        billingTypes: const ['ai'],
        l10n: AppLocalizationsZh(),
      ),
      ledgerId,
      AppLocalizationsZh(),
    );
    expect(txId, greaterThan(0));
    await memoryRepo.createRun(
      runId: 'killed-committed-write',
      ledgerId: ledgerId,
      userMessage: '记一笔打车 45 元',
    );

    // 另插入一条孤立的 running agent_runs 行
    await memoryRepo.createRun(
      runId: 'orphan-db-run',
      ledgerId: ledgerId,
      userMessage: '孤立运行记录',
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AiChatRunManager.activeRunsPrefsKey,
      jsonEncode([
        AiChatRunRecord(
          runId: 'killed-read-run',
          ledgerId: ledgerId,
          ledgerName: '日常账本',
          conversationId: conversationId,
          sourceMessageId: source1,
          userPrompt: '帮我复盘本月支出',
          status: AiChatRunStatus.running,
          streamingText: '本月餐饮支出占比较高，具体为…',
          startedAt: clock.subtract(const Duration(minutes: 2)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'killed-committed-write',
          ledgerId: ledgerId,
          ledgerName: '日常账本',
          conversationId: conv2,
          sourceMessageId: source2,
          userPrompt: '记一笔打车 45 元',
          isWriteAttempt: true,
          status: AiChatRunStatus.running,
          startedAt: clock.subtract(const Duration(minutes: 1)),
        ).toSnapshotJson(),
      ]),
    );

    // 模拟冷启动后的全新 Manager 实例
    final model = _CapturingAgentModel([
      const core.AgentTurn.finalText('手动重试后的完整复盘'),
    ]);
    final freshManager = createManager(
      model: model,
      runIdFactory: () => 'manual-retry-run',
    );
    addTearDown(freshManager.dispose);

    await freshManager.recoverInterruptedRuns();

    // 绝不自动重放任何请求
    expect(model.requests, isEmpty);

    // 只读被杀任务 -> interrupted + 保留部分文本 + 写入中断气泡
    final recoveredRead = freshManager.runById('killed-read-run')!;
    expect(recoveredRead.status, AiChatRunStatus.interrupted);
    expect(recoveredRead.streamingText, '本月餐饮支出占比较高，具体为…');
    expect(recoveredRead.canRetry, isTrue);
    expect(recoveredRead.persistedMessageId, isNotNull);
    final interruptedMsg =
        await repo.getMessageById(recoveredRead.persistedMessageId!);
    expect(interruptedMsg?.messageType, 'error');
    final meta = jsonDecode(interruptedMsg!.metadata!) as Map<String, dynamic>;
    expect(meta['replyStatus'], 'interrupted');
    expect(meta['partialText'], '本月餐饮支出占比较高，具体为…');

    // 已落回执的写账任务 -> 自动修正为 completed，拒绝重试
    final recoveredWrite = freshManager.runById('killed-committed-write')!;
    expect(recoveredWrite.status, AiChatRunStatus.completed);
    expect(recoveredWrite.canRetry, isFalse);
    expect(await freshManager.retryRun('killed-committed-write'), isNull);

    // SQLite agent_runs 均已对账，无残留 running
    final dbRuns = await db.select(db.agentRuns).get();
    final byId = {for (final r in dbRuns) r.runId: r.status};
    expect(byId['killed-read-run'], 'interrupted');
    expect(byId['killed-committed-write'], 'completed');
    expect(byId['orphan-db-run'], 'interrupted');

    // 即使某条非写标记的 interrupted 任务在源消息上已有回执，retryRun 也必须拒绝
    final receiptProtectedSource = source2;
    await prefs.setString(
      AiChatRunManager.activeRunsPrefsKey,
      jsonEncode([
        AiChatRunRecord(
          runId: 'interrupted-with-receipt',
          ledgerId: ledgerId,
          conversationId: conv2,
          sourceMessageId: receiptProtectedSource,
          userPrompt: '记一笔打车 45 元',
          isWriteAttempt: false,
          status: AiChatRunStatus.interrupted,
          startedAt: clock,
          finishedAt: clock,
        ).toSnapshotJson(),
      ]),
    );
    final freshManager2 = createManager(model: model);
    addTearDown(freshManager2.dispose);
    await freshManager2.recoverInterruptedRuns();
    expect(await freshManager2.retryRun('interrupted-with-receipt'), isNull);

    // 手动重试只读中断任务 -> 正常执行
    final retried = await freshManager.retryRun('killed-read-run');
    expect(retried, isNotNull);
    final retriedDone = await freshManager
        .waitForRun(retried!.runId)
        .timeout(const Duration(seconds: 5));
    expect(retriedDone?.status, AiChatRunStatus.completed);
    expect(model.requests, hasLength(1));
    expect(model.requests.single.scope.allowsMutations, isFalse);
  });

  test('5. 清空/删除会话(cancelRunsForConversation)立即取消活跃任务并阻止迟到写回',
      () async {
    final chunks = StreamController<Map<String, dynamic>>();
    final streamOpened = Completer<void>();
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        if (!streamOpened.isCompleted) streamOpened.complete();
        return chunks.stream;
      },
    );
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'run-clear-conv',
    );
    addTearDown(() async {
      manager.dispose();
      if (!chunks.isClosed) await chunks.close();
    });

    await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '清空前发出的问题',
    );
    await streamOpened.future.timeout(const Duration(seconds: 5));

    // 用户清空当前对话
    await manager.cancelRunsForConversation(conversationId);
    await repo.deleteMessagesByConversation(conversationId);

    // 流迟到吐出内容并结束，绝不可写回任何消息
    chunks.add({
      'choices': [
        {
          'delta': {'content': '迟到的幽灵回复'},
          'finish_reason': 'stop',
        }
      ],
    });
    await chunks.close();
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(manager.activeRunForConversation(conversationId), isNull);
    final remaining = await (db.select(db.messages)
          ..where((m) => m.conversationId.equals(conversationId)))
        .get();
    expect(remaining, isEmpty);
  });

  test('6. cancelAllCloudRuns 在登出时取消全部云端任务，但不影响本机任务', () async {
    final convLocal = await db
        .into(db.conversations)
        .insert(ConversationsCompanion.insert(ledgerId: Value(ledgerId)));
    expect(convLocal, isNot(conversationId));
    final cloudChunks = StreamController<Map<String, dynamic>>();
    final localChunks = StreamController<Map<String, dynamic>>();
    final cloudStarted = Completer<void>();
    final localStarted = Completer<void>();

    var callCount = 0;
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        callCount++;
        if (callCount == 1) {
          if (!cloudStarted.isCompleted) cloudStarted.complete();
          return cloudChunks.stream;
        }
        if (!localStarted.isCompleted) localStarted.complete();
        return localChunks.stream;
      },
    );
    var runSeq = 0;
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'run-mixed-${++runSeq}',
    );
    addTearDown(() async {
      manager.dispose();
      if (!cloudChunks.isClosed) unawaited(cloudChunks.close());
      if (!localChunks.isClosed) unawaited(localChunks.close());
    });

    final cloudRun = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '云端问题',
      requestOptions: AiChatRequestOptions(selection: _cloudSelection()),
    );
    await cloudStarted.future.timeout(const Duration(seconds: 5));

    final localRun = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convLocal,
      text: '本机问题',
      requestOptions: AiChatRequestOptions(selection: _onDeviceSelection()),
    );
    await localStarted.future.timeout(const Duration(seconds: 5));

    expect(cloudRun!.isOnDevice, isFalse);
    expect(localRun!.isOnDevice, isTrue);

    await manager.cancelAllCloudRuns();

    expect(manager.runById(cloudRun.runId)?.status, AiChatRunStatus.stopped);
    expect(manager.runById(localRun.runId)?.status, AiChatRunStatus.running);

    // 本机任务仍能正常完成落库
    localChunks.add({
      'choices': [
        {
          'delta': {'content': '本机模型正常答复'},
          'finish_reason': 'stop',
        }
      ],
    });
    await localChunks.close();
    final localDone = await manager
        .waitForRun(localRun.runId)
        .timeout(const Duration(seconds: 5));
    expect(localDone?.status, AiChatRunStatus.completed);
    final localReply = await repo.getMessageById(localDone!.persistedMessageId!);
    expect(localReply?.content, '本机模型正常答复');
  });

  test(
      '7. 跨服务商历史边界(afterMessageId / excludePriorHistory / contextWindowMode) 排除旧消息、摘要与记忆',
      () async {
    // 准备 4 轮旧历史 + 一条本地记忆 + 一条旧会话摘要
    Future<int> addMsg(String role, String content) => repo.createMessage(
          MessagesCompanion.insert(
            conversationId: conversationId,
            role: role,
            content: content,
            messageType: 'text',
            metadata: Value(jsonEncode({'contextLedgerId': ledgerId})),
            createdAt: Value(clock),
          ),
        );

    await addMsg('user', '第1轮问题');
    await addMsg('assistant', '第1轮回答');
    await addMsg('user', '第2轮问题');
    await addMsg('assistant', '第2轮回答');
    await addMsg('user', '第3轮问题');
    final boundaryMsgId = await addMsg('assistant', '第3轮回答');
    clock = clock.add(const Duration(seconds: 1));
    await addMsg('user', '第4轮新问题');
    await addMsg('assistant', '第4轮新回答');

    // 验证 ChatSessionStore.modelHistory 支持 afterMessageId & contextWindowMode
    final onlyCurrent = await sessionStore.modelHistory(
      conversationId,
      contextWindowMode: AgentContextWindowMode.onlyCurrent,
    );
    expect(onlyCurrent, isEmpty);

    final last3 = await sessionStore.modelHistory(
      conversationId,
      contextWindowMode: AgentContextWindowMode.last3Turns,
    );
    expect(last3.map((m) => m['content']), [
      '第2轮问题',
      '第2轮回答',
      '第3轮问题',
      '第3轮回答',
      '第4轮新问题',
      '第4轮新回答',
    ]);

    // 持久化跨服务商边界并验证 modelHistory 自动排除 id <= boundaryMsgId
    await ChatSessionStore.saveHistoryBoundary(conversationId, boundaryMsgId);
    expect(await ChatSessionStore.readHistoryBoundary(conversationId),
        boundaryMsgId);
    final afterBoundary = await sessionStore.modelHistory(conversationId);
    expect(afterBoundary.map((m) => m['content']), ['第4轮新问题', '第4轮新回答']);

    // 插入一条早于边界时间的记忆 & 一条旧摘要，验证 AgentAppFacade 不泄漏
    await memoryRepo.saveExplicit(const AgentMemoryDraft(
      ledgerId: 1,
      kind: 'explicit',
      content: '旧服务商期间保存的敏感记忆',
    ));
    // 将记忆 createdAt 调整到边界消息之前，确保稳定可复现
    await (db.update(db.agentMemories)).write(AgentMemoriesCompanion(
      createdAt: Value(clock.subtract(const Duration(hours: 1))),
    ));
    await LocalAgentConversationSummaryStore(db).save(
      conversationId.toString(),
      ledgerId.toString(),
      const core.AgentConversationSummary(
        coveredMessages: 2,
        prefixDigest:
            '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
        text: '旧服务商期间生成的历史摘要',
      ),
    );

    final model = _CapturingAgentModel([
      const core.AgentTurn.finalText('边界后回答'),
      const core.AgentTurn.finalText('仅本条回答'),
    ]);
    final facade = AgentAppFacade(
      memoryRepository: memoryRepo,
      toolGateway: BeeCountLocalAgentToolGateway(
        repository: repo,
        database: db,
        bookkeeper: AiBookkeeper(
          repository: repo,
          engine: _StubExtractionEngine(),
          persister: BillCreationService(repo),
        ),
        memoryRepository: memoryRepo,
      ),
      permissionStore: _InMemoryPermissionStore(),
      scopedConversationHistoryLoader: sessionStore.modelHistory,
      boundaryTimestampLoader: sessionStore.messageCreatedAt,
      contextCompressor: core.AgentConversationContextCompressor(
        store: LocalAgentConversationSummaryStore(db),
      ),
      model: model,
      now: () => clock,
    );

    // 带历史边界：仅包含边界后的消息，不包含旧消息、旧摘要或边界前记忆
    await facade.processMessage(
      message: '新问题A',
      ledgerId: ledgerId,
      conversationId: conversationId,
      requestOptions: AiChatRequestOptions(
        selection: _cloudSelection(),
        historyBoundaryMessageId: boundaryMsgId,
      ),
    );
    final req1 = model.requests[0];
    final recent1 = (req1.context['recentMessages'] as List)
        .cast<Map<String, Object?>>()
        .map((m) => m['content'])
        .toList();
    expect(recent1, ['第4轮新问题', '第4轮新回答']);
    expect(req1.context['summary'], isNull);
    expect(req1.context['memories'], isEmpty);

    // excludePriorHistory=true：历史、摘要、记忆全部为空
    await facade.processMessage(
      message: '仅本条测试',
      ledgerId: ledgerId,
      conversationId: conversationId,
      requestOptions: AiChatRequestOptions(
        selection: _cloudSelection(),
        excludePriorHistory: true,
      ),
    );
    final req2 = model.requests[1];
    expect(req2.context['recentMessages'], isEmpty);
    expect(req2.context['summary'], isNull);
    expect(req2.context['memories'], isEmpty);
  });

  test('8. 引用计数 AiTaskBackgroundBridge 仅在所有调用方均释放租约后才调用平台 stop',
      () async {
    final calls = <({String method, Map<String, Object?>? args})>[];
    final bridge = AiTaskBackgroundBridge(
      enabled: true,
      channelInvoker: (method, args) async {
        calls.add((method: method, args: args));
      },
    );

    await bridge.acquire(
      'task_queue',
      title: 'BeeCount AI',
      body: '识别中',
      pendingCount: 2,
    );
    expect(bridge.isActive, isTrue);
    expect(bridge.activeLeaseCount, 1);
    expect(calls.last.method, 'startOrUpdate');
    expect(calls.last.args?['pendingCount'], 2);

    await bridge.acquire(
      'chat:run-1',
      title: 'BeeCount AI',
      body: '正在生成回答',
      pendingCount: 1,
    );
    expect(bridge.activeLeaseCount, 2);
    expect(calls.last.method, 'startOrUpdate');
    expect(calls.last.args?['pendingCount'], 3);

    // 识别队列结束调用 stop() -> 因为聊天租约仍在，绝不可触发平台 stop
    await bridge.stop();
    expect(bridge.isActive, isTrue);
    expect(bridge.activeLeaseCount, 1);
    expect(bridge.activeOwners, {'chat:run-1'});
    expect(calls.where((c) => c.method == 'stop'), isEmpty);
    expect(calls.last.method, 'startOrUpdate');
    expect(calls.last.args?['pendingCount'], 1);

    // 聊天租约也释放 -> 现在才调用平台 stop
    await bridge.release('chat:run-1');
    expect(bridge.isActive, isFalse);
    expect(bridge.activeLeaseCount, 0);
    expect(calls.last.method, 'stop');
  });

  test('9. 临时模型覆盖仅在成功入队后消耗，且受限旧配置在校验与运行层直接安全失败不发请求',
      () async {
    final model = _CapturingAgentModel([
      const core.AgentTurn.finalText('临时覆盖回答'),
    ]);
    final manager = createManager(
      model: model,
      runIdFactory: () => 'run-oneoff-1',
    );
    addTearDown(manager.dispose);

    final overrideSelection = _cloudSelection(
      providerId: 'aliyun_bailian',
      providerName: '阿里云百炼',
      modelId: 'qwen-plus',
    );
    manager.setNextOverride(
      conversationId,
      AiChatNextMessageOverride(
        selection: overrideSelection,
        thinkingMode: AgentThinkingMode.on,
        thinkingEffort: AIThinkingEffort.high,
        excludePriorHistory: true,
      ),
    );

    // 空白文本入队失败 -> 不消耗临时覆盖
    expect(
      await manager.startRun(
        ledgerId: ledgerId,
        conversationId: conversationId,
        text: '   ',
      ),
      isNull,
    );
    expect(manager.nextOverrideFor(conversationId), isNotNull);

    // 正常入队成功 -> 消耗临时覆盖并锁定本次运行元数据
    final started = await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '复杂月度复盘',
    );
    expect(started, isNotNull);
    expect(started!.isOneOff, isTrue);
    expect(started.providerId, 'aliyun_bailian');
    expect(started.modelId, 'qwen-plus');
    expect(started.thinkingMode, AgentThinkingMode.on);
    expect(manager.nextOverrideFor(conversationId), isNull);

    await manager.waitForRun(started.runId).timeout(const Duration(seconds: 5));

    // 受限旧配置：国区隔离模式下不调用模型直接安全失败
    AiDomesticCompliance.setDomesticOnlyOverride(true);
    addTearDown(AiDomesticCompliance.resetForTesting);
    final legacyProvider = AIServiceProviderConfig(
      id: 'legacy_blocked',
      name: 'OpenAI',
      apiKey: 'sk-legacy',
      baseUrl: 'https://api.openai.com/v1',
      textModel: 'gpt-4o',
      createdAt: DateTime.utc(2025),
    );
    expect(legacyProvider.isLegacyUnavailable, isTrue);
    final legacySelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: legacyProvider,
      modelId: 'gpt-4o',
    );

    final validation = await AIChatService.validateTextService(
      l10n: AppLocalizationsZh(),
      selection: legacySelection,
    );
    expect(validation.isValid, isFalse);

    final modelNeverCalled = _CapturingAgentModel([]);
    final facade = AgentAppFacade(
      memoryRepository: memoryRepo,
      toolGateway: BeeCountLocalAgentToolGateway(
        repository: repo,
        database: db,
        bookkeeper: AiBookkeeper(
          repository: repo,
          engine: _StubExtractionEngine(),
          persister: BillCreationService(repo),
        ),
        memoryRepository: memoryRepo,
      ),
      permissionStore: _InMemoryPermissionStore(),
      model: modelNeverCalled,
    );
    final legacyResp = await facade.processMessage(
      message: '测试受限配置',
      ledgerId: ledgerId,
      l10n: AppLocalizationsZh(),
      requestOptions: AiChatRequestOptions(selection: legacySelection),
    );
    expect(legacyResp.type, 'error');
    expect(legacyResp.response.action, AIResponseAction.openProviderSettings);
    expect(modelNeverCalled.requests, isEmpty);
  });

  test(
      '10. handleAccountChanged 切号/登出完全隔离：停止云端与本机活跃任务、释放租约、拒绝待决授权、清空历史快照/草稿/覆盖并重写持久化',
      () async {
    var activeUser = 'user-A';
    final convLocal = await db
        .into(db.conversations)
        .insert(ConversationsCompanion.insert(ledgerId: Value(ledgerId)));
    final convAuth = await db
        .into(db.conversations)
        .insert(ConversationsCompanion.insert(ledgerId: Value(ledgerId)));
    final convCompleted = await db
        .into(db.conversations)
        .insert(ConversationsCompanion.insert(ledgerId: Value(ledgerId)));

    final cloudChunks = StreamController<Map<String, dynamic>>();
    final localChunks = StreamController<Map<String, dynamic>>();
    final cloudStarted = Completer<void>();
    final localStarted = Completer<void>();
    final authWaiting = Completer<void>();

    var callIndex = 0;
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        callIndex++;
        if (callIndex == 1) {
          // Completed terminal run for user-A.
          return Stream.value({
            'choices': [
              {
                'delta': {'content': '账号A的私密账单回复'},
                'finish_reason': 'stop',
              }
            ],
          });
        }
        if (callIndex == 2) {
          if (!cloudStarted.isCompleted) cloudStarted.complete();
          return cloudChunks.stream;
        }
        if (callIndex == 3) {
          if (!localStarted.isCompleted) localStarted.complete();
          return localChunks.stream;
        }
        return Stream.value({
          'choices': [
            {
              'delta': {
                'tool_calls': [
                  {
                    'index': 0,
                    'id': 'call-auth-a',
                    'function': {
                      'name': 'record_transaction_from_text',
                      'arguments': jsonEncode({'sourceText': '记一笔私密支出 999 元'}),
                    },
                  }
                ]
              },
              'finish_reason': 'tool_calls',
            }
          ],
        });
      },
    );

    final bridgeCalls = <String>[];
    final bridge = AiTaskBackgroundBridge(
      enabled: true,
      channelInvoker: (method, _) async => bridgeCalls.add(method),
    );
    var runSeq = 0;
    final manager = createManager(
      model: NativeToolAgentModel(transport: transport),
      bridge: bridge,
      currentUserIdResolver: () => activeUser,
      runIdFactory: () => 'run-iso-${++runSeq}',
    );
    addTearDown(() async {
      manager.dispose();
      if (!cloudChunks.isClosed) unawaited(cloudChunks.close());
      if (!localChunks.isClosed) unawaited(localChunks.close());
    });

    manager.addListener(() {
      final run = manager.activeRunForConversation(convAuth);
      if (run?.status == AiChatRunStatus.awaitingConfirmation &&
          !authWaiting.isCompleted) {
        authWaiting.complete();
      }
    });

    // 1. 账号 A 完成一条历史记录（带明文 prompt / liveResponse）
    final completedRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convCompleted,
      text: '账号A机密账单汇总',
      ledgerName: '账号A私人账本',
    ))!;
    await manager
        .waitForRun(completedRun.runId)
        .timeout(const Duration(seconds: 5));

    // 2. 账号 A 启动云端 + 本机活跃任务 + 待确认授权任务
    final cloudRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '账号A云端活跃问题',
      requestOptions: AiChatRequestOptions(selection: _cloudSelection()),
    ))!;
    await cloudStarted.future.timeout(const Duration(seconds: 5));

    final localRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convLocal,
      text: '账号A本机活跃问题',
      requestOptions: AiChatRequestOptions(selection: _onDeviceSelection()),
    ))!;
    await localStarted.future.timeout(const Duration(seconds: 5));

    final authRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: convAuth,
      text: '记一笔私密支出 999 元',
    ))!;
    await authWaiting.future.timeout(const Duration(seconds: 5));

    // 设置草稿、一次性覆盖、历史边界
    manager.saveDraft(conversationId, '账号A未发送草稿');
    manager.setNextOverride(
      conversationId,
      AiChatNextMessageOverride(
        selection: _cloudSelection(),
        thinkingMode: AgentThinkingMode.on,
      ),
    );
    await manager.setConversationHistoryBoundary(conversationId, 42);
    expect(bridge.isActive, isTrue);
    expect(manager.allRuns, hasLength(4));

    // 3. 切换到账号 B -> 彻底隔离
    activeUser = 'user-B';
    await manager.handleAccountChanged('user-B');

    expect(manager.currentUserId, 'user-B');
    expect(manager.allRuns, isEmpty);
    expect(manager.summary.allTrackedRuns, isEmpty);
    expect(manager.summary.hasHomeBanner, isFalse);
    expect(manager.runById(completedRun.runId), isNull);
    expect(manager.runById(cloudRun.runId), isNull);
    expect(manager.runById(localRun.runId), isNull);
    expect(manager.runById(authRun.runId), isNull);
    expect(manager.activeRunForConversation(conversationId), isNull);
    expect(manager.activeRunForConversation(convLocal), isNull);
    expect(manager.activeRunForConversation(convAuth), isNull);
    expect(manager.draftFor(conversationId), isEmpty);
    expect(manager.nextOverrideFor(conversationId), isNull);
    expect(manager.historyBoundaryFor(conversationId), isNull);
    expect(bridge.isActive, isFalse);
    expect(bridge.activeLeaseCount, 0);
    expect(bridgeCalls.last, 'stop');

    // SQLite 中原活跃任务全部标记 cancelled，待决授权已拒绝无交易入库
    final dbRuns = await db.select(db.agentRuns).get();
    final statusById = {for (final r in dbRuns) r.runId: r.status};
    expect(statusById[cloudRun.runId], 'cancelled');
    expect(statusById[localRun.runId], 'cancelled');
    expect(statusById[authRun.runId], 'cancelled');
    expect(await db.select(db.transactions).get(), isEmpty);

    // 持久化快照已重写清空，不再残留账号 A 明文
    final prefs = await SharedPreferences.getInstance();
    final persistedRaw = prefs.getString(AiChatRunManager.activeRunsPrefsKey);
    expect(persistedRaw, isNotNull);
    expect(jsonDecode(persistedRaw!), isEmpty);
    expect(persistedRaw, isNot(contains('账号A')));

    // 迟到的云端与本机流内容不得写回或重新出现
    cloudChunks.add({
      'choices': [
        {
          'delta': {'content': '账号A迟到云端回复'},
          'finish_reason': 'stop',
        }
      ],
    });
    localChunks.add({
      'choices': [
        {
          'delta': {'content': '账号A迟到本机回复'},
          'finish_reason': 'stop',
        }
      ],
    });
    await cloudChunks.close();
    await localChunks.close();
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(manager.allRuns, isEmpty);
    final localMsgs = await (db.select(db.messages)
          ..where((m) =>
              m.conversationId.equals(convLocal) & m.role.equals('assistant')))
        .get();
    expect(localMsgs, isEmpty);

    // 4. 登出（nextUserId = null）同样清空账号 B 记录
    final bModel = _CapturingAgentModel([
      const core.AgentTurn.finalText('账号B回答'),
    ]);
    final bManager = createManager(
      model: bModel,
      currentUserIdResolver: () => 'user-B',
      runIdFactory: () => 'run-user-b-1',
    );
    addTearDown(bManager.dispose);
    final bRun = (await bManager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '账号B问题',
    ))!;
    expect(bRun.userId, 'user-B');
    await bManager.waitForRun(bRun.runId).timeout(const Duration(seconds: 5));
    expect(bManager.allRuns, hasLength(1));

    await bManager.handleAccountChanged(null);
    expect(bManager.currentUserId, isNull);
    expect(bManager.allRuns, isEmpty);
    expect(bManager.summary.allTrackedRuns, isEmpty);
  });

  test('11. userId 过滤隔离：allRuns / summary / recoverInterruptedRuns 严格隔离跨账号与离线记录',
      () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AiChatRunManager.activeRunsPrefsKey,
      jsonEncode([
        AiChatRunRecord(
          runId: 'snap-user-a',
          userId: 'user-A',
          ledgerId: ledgerId,
          ledgerName: 'A账本',
          conversationId: conversationId,
          userPrompt: '账号A私密问题',
          status: AiChatRunStatus.completed,
          unread: true,
          startedAt: clock.subtract(const Duration(minutes: 5)),
          finishedAt: clock.subtract(const Duration(minutes: 4)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'snap-user-b',
          userId: 'user-B',
          ledgerId: ledgerId,
          ledgerName: 'B账本',
          conversationId: conversationId,
          userPrompt: '账号B问题',
          status: AiChatRunStatus.running,
          startedAt: clock.subtract(const Duration(minutes: 3)),
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'snap-offline',
          userId: null,
          ledgerId: ledgerId,
          ledgerName: '单机账本',
          conversationId: conversationId,
          userPrompt: '未登录单机问题',
          status: AiChatRunStatus.completed,
          unread: true,
          startedAt: clock.subtract(const Duration(minutes: 2)),
          finishedAt: clock.subtract(const Duration(minutes: 1)),
        ).toSnapshotJson(),
      ]),
    );

    // 账号 B 恢复：仅恢复 user-B 记录，忽略 user-A 与离线单机记录
    final managerB = createManager(
      model: _CapturingAgentModel([]),
      currentUserIdResolver: () => 'user-B',
    );
    addTearDown(managerB.dispose);
    await managerB.recoverInterruptedRuns();

    expect(managerB.allRuns.map((r) => r.runId), ['snap-user-b']);
    expect(managerB.summary.allTrackedRuns.map((r) => r.runId), ['snap-user-b']);
    expect(managerB.summary.interruptedCount, 1);
    expect(managerB.summary.completedUnreadCount, 0);
    expect(managerB.runById('snap-user-a'), isNull);
    expect(managerB.runById('snap-offline'), isNull);

    // 重置快照后测试离线未登录状态（userId == null）：仅恢复离线单机记录
    await prefs.setString(
      AiChatRunManager.activeRunsPrefsKey,
      jsonEncode([
        AiChatRunRecord(
          runId: 'snap-user-a',
          userId: 'user-A',
          ledgerId: ledgerId,
          conversationId: conversationId,
          userPrompt: '账号A私密问题',
          status: AiChatRunStatus.completed,
          unread: true,
          startedAt: clock,
          finishedAt: clock,
        ).toSnapshotJson(),
        AiChatRunRecord(
          runId: 'snap-offline',
          userId: null,
          ledgerId: ledgerId,
          conversationId: conversationId,
          userPrompt: '未登录单机问题',
          status: AiChatRunStatus.completed,
          unread: true,
          startedAt: clock,
          finishedAt: clock,
        ).toSnapshotJson(),
      ]),
    );
    final managerOffline = createManager(
      model: _CapturingAgentModel([]),
      currentUserIdResolver: () => null,
    );
    addTearDown(managerOffline.dispose);
    await managerOffline.recoverInterruptedRuns();

    expect(managerOffline.allRuns.map((r) => r.runId), ['snap-offline']);
    expect(managerOffline.summary.completedUnreadCount, 1);
    expect(managerOffline.runById('snap-user-a'), isNull);

    // 动态切换 resolver（未调用 handleAccountChanged）时查询与摘要同样立即隔离
    String? dynamicUser = 'user-A';
    final dynamicManager = createManager(
      model: _CapturingAgentModel([const core.AgentTurn.finalText('A回答')]),
      currentUserIdResolver: () => dynamicUser,
      runIdFactory: () => 'run-dyn-a',
    );
    addTearDown(dynamicManager.dispose);
    await dynamicManager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: 'A的动态测试',
    );
    await dynamicManager
        .waitForRun('run-dyn-a')
        .timeout(const Duration(seconds: 5));
    expect(dynamicManager.allRuns, hasLength(1));
    expect(dynamicManager.summary.allTrackedRuns, hasLength(1));

    dynamicUser = 'user-B';
    expect(dynamicManager.allRuns, isEmpty);
    expect(dynamicManager.summary.allTrackedRuns, isEmpty);
    expect(dynamicManager.runById('run-dyn-a'), isNull);
    expect(dynamicManager.latestRunForConversation(conversationId), isNull);
  });

  test('12. 本机模型 _formatModelLabel 不硬编码简体「本机」并兼容剥离历史旧前缀', () async {
    final model = _CapturingAgentModel([
      const core.AgentTurn.finalText('本机回答 1'),
      const core.AgentTurn.finalText('本机回答 2'),
    ]);
    var seq = 0;
    final manager = createManager(
      model: model,
      runIdFactory: () => 'run-local-label-${++seq}',
    );
    addTearDown(manager.dispose);

    // 1. 有模型名称的本机模型：仅存显示名，不含硬编码「本机 · 」
    final namedRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '测试本机标签',
      requestOptions: AiChatRequestOptions(selection: _onDeviceSelection()),
    ))!;
    expect(namedRun.isOnDevice, isTrue);
    expect(namedRun.modelLabel, 'Qwen3.5 2B');
    expect(namedRun.modelLabel, isNot(contains('本机')));
    final namedDone = await manager
        .waitForRun(namedRun.runId)
        .timeout(const Duration(seconds: 5));
    final savedMsg = await repo.getMessageById(namedDone!.persistedMessageId!);
    final savedMeta = jsonDecode(savedMsg!.metadata!) as Map<String, dynamic>;
    expect(savedMeta['modelLabel'], 'Qwen3.5 2B');
    expect(savedMeta['isOnDevice'], isTrue);

    // 2. 空模型名称的本机模型：返回空串而非「本机」，且不写入空 modelLabel
    final emptySelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: AIServiceProviderConfig.onDevice(''),
      modelId: '',
    );
    final emptyRun = (await manager.startRun(
      ledgerId: ledgerId,
      conversationId: conversationId,
      text: '测试空名本机标签',
      requestOptions: AiChatRequestOptions(selection: emptySelection),
    ))!;
    expect(emptyRun.isOnDevice, isTrue);
    expect(emptyRun.modelLabel, '');
    final emptyDone = await manager
        .waitForRun(emptyRun.runId)
        .timeout(const Duration(seconds: 5));
    final emptyMsg = await repo.getMessageById(emptyDone!.persistedMessageId!);
    final emptyMeta = jsonDecode(emptyMsg!.metadata!) as Map<String, dynamic>;
    expect(emptyMeta.containsKey('modelLabel'), isFalse);

    // 3. 兼容剥离历史旧前缀
    expect(
      AiChatRunManager.stripLegacyLocalModelPrefix('本机 · Qwen3.5 0.8B'),
      'Qwen3.5 0.8B',
    );
    expect(AiChatRunManager.stripLegacyLocalModelPrefix('本机'), '');
    expect(
      AiChatRunManager.stripLegacyLocalModelPrefix('本機 · Qwen3.5 0.8B'),
      'Qwen3.5 0.8B',
    );
    expect(
      AiChatRunManager.stripLegacyLocalModelPrefix('On-Device · Qwen3.5 0.8B'),
      'Qwen3.5 0.8B',
    );
    expect(
      AiChatRunManager.stripLegacyLocalModelPrefix('Qwen3.5 0.8B'),
      'Qwen3.5 0.8B',
    );
  });
}
