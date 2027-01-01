import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'dart:ui' show Locale;
import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart'
    hide
        AgentAuthorizationPolicy,
        AgentMemoryDraft,
        AgentMemoryRecord,
        AgentMemoryRepository,
        AgentToolAuthorizationBroker,
        AgentToolAuthorizationChoice,
        AgentToolAuthorizationRequest,
        AgentToolAuthorizationRequester,
        AgentToolCallAudit,
        AgentToolPermission,
        AgentToolPermissionDescriptor,
        AgentToolPermissionStore,
        AgentToolPermissionCatalog,
        AgentNativeEventSink,
        AgentNativeFinalTextResponse,
        AgentNativeModelResponse,
        AgentNativeProtocolException,
        AgentNativeStreamEvent,
        AgentNativeTextDelta,
        AgentNativeToolCall,
        AgentNativeToolCallsResponse,
        AgentNativeToolDefinition,
        AgentNativeToolRequest,
        AgentNativeToolResult,
        AgentNativeToolStream,
        AgentNativeToolTimeoutException,
        AgentNativeToolTransport,
        AgentNativeToolUnsupportedException,
        AgentRequestNativeStreaming,
        NativeToolAgentModel,
        OpenAiCompatibleNativeToolTransport;
import 'package:beecount/agent/memory/local_agent_memory_repository.dart';
import 'package:beecount/agent/memory/agent_memory_repository.dart';
import 'package:beecount/agent/model/native_tool_agent_model.dart';
import 'package:beecount/agent/permission/agent_authorization_gate.dart';
import 'package:beecount/agent/permission/agent_tool_permission.dart';
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/permission/shared_preferences_agent_tool_permission_store.dart';
import 'package:beecount/agent/tools/local_agent_tools.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/data/db.dart' hide AgentToolCall;
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/services/ai/agent_app_facade.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:beecount/services/system/logger_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Tests the platform write result while retaining the real preferences cache.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // 固定测试 locale 为 zh:部分用例断言 resolver 的中文兜底文案。
  TestWidgetsFlutterBinding.instance.platformDispatcher.localeTestValue =
      const Locale('zh');
  SharedPreferences.setMockInitialValues({});
  late BeeDatabase db;
  late _FakeGateway gateway;

  setUp(() {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    gateway = _FakeGateway();
  });

  tearDown(() => db.close());

  test('an unsuccessful read never becomes a zero balance or a checked answer',
      () async {
    final facade = AgentAppFacade(
        memoryRepository: LocalAgentMemoryRepository(db),
        toolGateway: gateway,
        permissionStore: _MemoryPermissionStore(),
        model: _FakeModel([
          AgentTurn.toolCalls([
            AgentToolCall(
                id: 'unknown',
                name: 'get_period_overview',
                arguments: {'baseQuery': 'missing', 'answerMetric': 'expense'})
          ]),
          const AgentTurn.finalText('本月没有支出。'),
        ]));
    final events = await facade
        .processMessageEvents(message: '本月花了多少？', ledgerId: 1)
        .toList();
    final tool = events.whereType<AgentToolCompletedEvent>().single;
    expect(tool.succeeded, isFalse);
    expect(tool.queryContext, isNull);
    final reply =
        events.whereType<AgentRunCompletedEvent>().single.result.response;
    expect(reply.type, 'error');
    expect(reply.text, '账本查询未完成');
    expect(reply.queryContext, isEmpty);
    expect(reply.allowPromptSuggestions, isFalse);
  });

  test('a successful record response preserves cards and transaction ids',
      () async {
    logger.clear();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-1',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已完成'),
      ]),
      runIdFactory: () => 'run-1',
    );

    final response = await facade.processMessage(message: '午饭 35', ledgerId: 1);

    expect(response.type, 'bill_card');
    expect(response.transactionIds, [42]);
    expect(response.response.followUpSuggestions.map((item) => item.id),
        ['followup-overview', 'followup-category']);
    expect(response.response.allowPromptSuggestions, isTrue);
    expect(gateway.recordedTexts, ['午饭 35']);
    expect(
      logger.logs.any(
        (entry) =>
            entry.tag == 'AgentCore' &&
            entry.message.contains('运行结果已生成') &&
            entry.message.contains('responseType: bill_card'),
      ),
      isTrue,
    );
  });

  test('a parent category returns a receipt',
      () async {
    gateway.recordResult = const AgentRecordToolResult(
        success: true, transactionIds: [42], bills: [
      {'category': '餐饮', 'type': 'expense', 'amount': -28},
    ]);
    const source = '记一笔餐饮 28 元';
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
              id: 'ambiguous-category',
              name: 'record_transaction_from_text',
              arguments: const {'sourceText': source, 'receiptOnly': true}),
        ]),
      ]),
    );
    final l = AppLocalizationsEn();
    final response =
        await facade.processMessage(message: source, ledgerId: 1, l10n: l);
    expect(response.type, 'bill_card');
    expect(response.response.bills.single.category, '餐饮');
    expect(response.transactionIds, [42]);
    expect(gateway.recordedTexts, [source]);
  });

  test('record result without cards uses the active locale', () async {
    gateway.recordResult = const AgentRecordToolResult(
      success: true,
      transactionIds: [42],
    );
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-record-without-card',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已完成'),
      ]),
    );

    final response = await facade.processMessage(
      message: '午饭 35',
      ledgerId: 1,
      l10n: AppLocalizationsEn(),
    );

    expect(response.type, 'text');
    expect(response.text, startsWith('Created 1 transaction.'));
    expect(response.text, endsWith('已完成'));
  });

  test('uses the locally selected model-turn limit and still finalizes',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      executionSettingsStore: _FixedExecutionSettingsStore(2),
      model: _FakeModel([
        AgentTurn.toolCalls([AgentToolCall(name: 'unknown-first')]),
        AgentTurn.toolCalls([AgentToolCall(name: 'unknown-second')]),
        const AgentTurn.finalText('不应请求第三轮'),
      ]),
      runIdFactory: () => 'run-limited-turns',
    );

    final response = await facade.processMessage(message: '测试', ledgerId: 1);

    expect(response.response.text, '不应请求第三轮');
  });

  test('a fragmented native record tool call reaches the local tool', () async {
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        final hasToolResult = messages.any(
          (message) => message['role'] == 'tool',
        );
        if (hasToolResult) {
          return Stream<Map<String, dynamic>>.value({
            'choices': [
              {
                'delta': {'content': '已记录早饭 8 元。'},
              },
            ],
          });
        }
        return Stream<Map<String, dynamic>>.fromIterable([
          {
            'choices': [
              {
                'delta': {
                  'tool_calls': [
                    {
                      'index': 0,
                      'id': 'call-native-record',
                      'function': {
                        'name': 'record_transaction_from_text',
                        'arguments': '{"sourceText":"早饭花了8元"}',
                      },
                    },
                  ],
                },
              },
            ],
          },
          {
            'choices': [
              {
                'delta': {
                  'tool_calls': [
                    {
                      'index': 0,
                      'function': {'name': '', 'arguments': ''},
                    },
                  ],
                },
              },
            ],
          },
        ]);
      },
    );
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'run-native-record',
    );

    final response = await facade.processMessage(
      message: '早饭花了8元',
      ledgerId: 1,
    );

    expect(response.type, 'bill_card');
    expect(gateway.recordedTexts, ['早饭花了8元']);
  });

  test('local recording restores spacing and waits for confirmation', () async {
    SharedPreferences.setMockInitialValues({'ai_text_on_device_v1': true});
    addTearDown(() => SharedPreferences.setMockInitialValues({}));
    logger.clear();
    const text = '中午吃饭花了15';
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) =>
          Stream.value({
        'choices': [
          {
            'delta': {
              'tool_calls': [
                {
                  'index': 0,
                  'id': 'local-record',
                  'function': {
                    'name': 'record_transaction_from_text',
                    'arguments': jsonEncode({
                      'sourceText': '中午吃饭花了 15',
                      'receiptOnly': true,
                      'entry': {'amount': 15, 'type': 'expense'},
                    }),
                  },
                },
              ],
            },
            'finish_reason': 'tool_calls',
          },
        ],
      }),
    );
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore:
          _MemoryPermissionStore(permission: AgentToolPermission.ask),
      model: NativeToolAgentModel(transport: transport),
    );

    final events = <AgentRunEvent>[];
    await AIProviderManager.withTextProvider(() async {
      await for (final event
          in facade.processMessageEvents(message: text, ledgerId: 1)) {
        events.add(event);
        if (event is AgentToolAuthorizationRequestedEvent) {
          expect(event.request.arguments['sourceText'], text);
          expect(gateway.recordedTexts, isEmpty);
          expect(
            facade.resolveToolAuthorization(event.request.authorizationId,
                AgentToolAuthorizationChoice.allowOnce),
            isTrue,
          );
        }
      }
    });

    expect(
        events.whereType<AgentToolAuthorizationRequestedEvent>(), hasLength(1));
    expect(gateway.recordedTexts, [text]);
    expect(events.whereType<AgentRunCompletedEvent>().single.result.type,
        'bill_card');
    final logs = await logger.snapshotForExport();
    expect(
        logs.where((entry) => entry.tag == 'OnDeviceAI').map((e) => e.message),
        containsAllInOrder([
          startsWith('开始本机推理'),
          startsWith('推理返回工具请求'),
          '记账工具等待确认',
          '记账工具返回已保存回执',
        ]));
    final exported = LoggerService.formatExport(logs, DateTime.now());
    expect(exported, contains('[AgentCore]'));
    expect(exported, contains('[AgentNativeTools]'));
    expect(exported, contains('record_transaction_from_text'));
  });

  for (final echo in <String?>[null, '中午吃饭花了 25']) {
    test(
        'local reply requires a saved receipt when source is ${echo ?? 'absent'}',
        () async {
      SharedPreferences.setMockInitialValues({'ai_text_on_device_v1': true});
      addTearDown(() => SharedPreferences.setMockInitialValues({}));
      logger.clear();
      const text = '中午吃饭花了15';
      const claim = '✅ 记账成功。中午吃饭花了 15 元。';
      final transport = OpenAiCompatibleNativeToolTransport(
        toolStream: ({required messages, required tools, logTag}) {
          final hasResult =
              messages.any((message) => message['role'] == 'tool');
          if (echo != null && !hasResult) {
            return Stream.value({
              'choices': [
                {
                  'delta': {
                    'tool_calls': [
                      {
                        'index': 0,
                        'id': 'mismatched-source',
                        'function': {
                          'name': 'record_transaction_from_text',
                          'arguments': jsonEncode({'sourceText': echo}),
                        },
                      },
                    ],
                  },
                  'finish_reason': 'tool_calls',
                },
              ],
            });
          }
          return Stream.value({
            'choices': [
              {
                'delta': {'content': claim},
                'finish_reason': 'stop',
              },
            ],
          });
        },
      );
      final memory = LocalAgentMemoryRepository(db);
      final facade = AgentAppFacade(
        memoryRepository: memory,
        toolGateway: gateway,
        permissionStore: _MemoryPermissionStore(),
        model: NativeToolAgentModel(transport: transport),
        runIdFactory: () => 'unverified-record',
      );

      final events = await AIProviderManager.withTextProvider(
        () => facade.processMessageEvents(message: text, ledgerId: 1).toList(),
      );
      expect(events.whereType<AgentTextDeltaEvent>(), isEmpty);
      expect(events.whereType<AgentToolAuthorizationRequestedEvent>(), isEmpty);
      expect(gateway.recordedTexts, isEmpty);
      final response =
          events.whereType<AgentRunCompletedEvent>().single.result.response;
      expect(response.type, 'error');
      expect(response.text, '这笔账未写入账本，请重试。');
      final audits = await memory.listToolCalls('unverified-record');
      expect(
          audits.map((audit) => audit.status), echo == null ? [] : ['denied']);
      expect(
          logger.logs
              .where((entry) => entry.tag == 'OnDeviceAI')
              .map((entry) => entry.message),
          contains('已拦截缺少回执的记账成功答复'));
      expect(logger.exportAsText(), contains('[AgentCore]'));
    });
  }

  test('ledger query streams native answer deltas before final completion',
      () async {
    final chunks = StreamController<Map<String, dynamic>>();
    final answerStarted = Completer<void>();
    final partialReceived = Completer<void>();
    final completed = Completer<void>();
    final events = <AgentRunEvent>[];
    final transport = OpenAiCompatibleNativeToolTransport(
      toolStream: ({required messages, required tools, logTag}) {
        if (messages.any((message) => message['role'] == 'tool')) {
          answerStarted.complete();
          return chunks.stream;
        }
        return Stream<Map<String, dynamic>>.value({
          'choices': [
            {
              'delta': {
                'tool_calls': [
                  {
                    'index': 0,
                    'id': 'overview-stream',
                    'function': {
                      'name': 'get_period_overview',
                      'arguments': '{"period":"current_month"}',
                    },
                  }
                ]
              },
            }
          ],
        });
      },
    );
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: NativeToolAgentModel(transport: transport),
      runIdFactory: () => 'stream-query',
    );
    final subscription = facade
        .processMessageEvents(message: '本月支出多少？', ledgerId: 1)
        .listen((event) {
      events.add(event);
      if (event is AgentTextDeltaEvent && !partialReceived.isCompleted) {
        partialReceived.complete();
      }
    }, onDone: completed.complete, onError: completed.completeError);
    addTearDown(() async {
      facade.cancelRun('stream-query');
      await subscription.cancel();
      if (!chunks.isClosed) await chunks.close();
    });
    await answerStarted.future.timeout(const Duration(seconds: 5));
    // The next model turn reports waiting even though the local tool completed
    // too quickly to render an in-progress frame.
    chunks.add({
      'choices': [
        {
          'delta': {'reasoning_content': 'private reasoning'}
        }
      ]
    });
    chunks.add({
      'choices': [
        {
          'delta': {'content': '本月支出'}
        }
      ]
    });
    await partialReceived.future.timeout(const Duration(seconds: 5));
    expect(events.whereType<AgentToolCompletedEvent>(), hasLength(1));
    expect(events.whereType<AgentTextDeltaEvent>().single.text, '本月支出');
    expect(
        events.whereType<AgentModelActivityEvent>().map((event) => event.phase),
        [
          AgentNativeModelPhase.awaitingResponse,
          AgentNativeModelPhase.awaitingResponse,
          AgentNativeModelPhase.thinking,
          AgentNativeModelPhase.generating
        ]);
    expect(events.whereType<AgentRunCompletedEvent>(), isEmpty);
    chunks.add({
      'choices': [
        {
          'delta': {'content': '0元。'}
        }
      ]
    });
    await chunks.close();
    await completed.future.timeout(const Duration(seconds: 5));
    expect(events.whereType<AgentTextDeltaEvent>().map((event) => event.text),
        ['本月支出', '0元。']);
    expect((events.last as AgentRunCompletedEvent).result.text, '本月支出0元。');
  });

  test('unrepaired query errors do not leak misleading streamed text',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _InvalidQueryStreamingModel(),
    );
    final events = await facade
        .processMessageEvents(message: '本月餐饮按明细分类排行', ledgerId: 1)
        .toList();
    expect(events.whereType<AgentTextDeltaEvent>(), isEmpty);
    expect((events.last as AgentRunCompletedEvent).result.type, 'error');
    expect((events.last as AgentRunCompletedEvent).result.text,
        contains('查询参数未能纠正'));
  });

  test('a malformed model response creates no transaction and records failure',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _ThrowingModel(),
      runIdFactory: () => 'run-2',
    );

    final response = await facade.processMessage(message: '测试', ledgerId: 1);
    final run = await (db.select(db.agentRuns)
          ..where((item) => item.runId.equals('run-2')))
        .getSingle();

    expect(response.type, 'error');
    expect(run.status, 'failed');
    expect(gateway.recordedTexts, isEmpty);
  });

  test('unsupported native tools return a direct configuration hint', () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _UnsupportedModel(),
      runIdFactory: () => 'run-unsupported',
    );

    final response = await facade.processMessage(message: '午饭 35', ledgerId: 1);

    expect(response.type, 'error');
    expect(response.text, contains('不支持读取或操作账本所需的原生工具调用'));
    expect(response.response.action, AIResponseAction.openProviderSettings);
    expect(gateway.recordedTexts, isEmpty);
  });

  test('capability preflight blocks an incompatible model before prompting it',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      modelCapabilityLoader: () async => AgentModelCapabilities(
        text: AgentCapabilitySupport.supported,
        nativeToolCalls: AgentCapabilitySupport.unsupported,
      ),
      runIdFactory: () => 'run-capability-blocked',
    );

    final response = await facade.processMessage(message: '你好', ledgerId: 1);
    final run = await (db.select(db.agentRuns)
          ..where((item) => item.runId.equals('run-capability-blocked')))
        .getSingle();

    expect(response.type, 'error');
    expect(response.text, contains('服务商管理'));
    expect(response.response.action, AIResponseAction.openProviderSettings);
    expect(model.request, isNull);
    expect(run.status, 'failed');
  });

  test('directory tool matches do not block a final answer without tool calls',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'run-ungrounded-data',
    );

    final response =
        await facade.processMessage(message: '对比各月餐饮支出', ledgerId: 1);
    final run = await (db.select(db.agentRuns)
          ..where((item) => item.runId.equals('run-ungrounded-data')))
        .getSingle();

    expect(response.type, 'text');
    expect(response.text, '已完成');
    expect(response.response.action, isNull);
    expect(model.request?.availableToolNames, contains('get_spending_trend'));
    expect(run.status, 'completed');
    expect(run.errorMessage, isNull);
    expect(response.response.allowPromptSuggestions, isTrue);
  });

  test('category breakdown satisfies a request that also mentions a period',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'category-breakdown',
            name: 'get_category_breakdown',
            arguments: const {'period': 'current_month'},
          ),
        ]),
        const AgentTurn.finalText('本月分类占比已生成'),
      ]),
    );

    final response = await facade.processMessage(
      message: '本月各分类支出占比',
      ledgerId: 1,
    );

    expect(response.type, 'text');
    expect(response.text, '本月分类占比已生成');
  });

  test('ordinary conversation may finish without a ledger tool', () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _CapturingModel(),
    );

    final response = await facade.processMessage(message: '你好', ledgerId: 1);

    expect(response.type, 'text');
    expect(response.text, '已完成');
  });

  test(
      'without a record call the reply remains text and creates no transaction',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'run-short-record-without-tool',
    );

    final response = await facade.processMessage(message: '午饭35', ledgerId: 1);

    expect(response.type, 'text');
    expect(response.text, '已完成');
    expect(response.transactionIds, isEmpty);
    expect(response.response.action, isNull);
    expect(
      model.request?.availableToolNames,
      contains('record_transaction_from_text'),
    );
    expect(gateway.recordedTexts, isEmpty);
  });

  test('history may select a tool without making it required for current chat',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      conversationHistoryLoader: (_) async => const [
        {'role': 'user', 'content': '请记账，午饭35'},
        {'role': 'assistant', 'content': '已经记录。'},
      ],
      model: model,
    );

    final response = await facade.processMessage(
      message: '谢谢',
      ledgerId: 1,
      conversationId: 42,
    );

    expect(response.type, 'text');
    expect(response.text, '已完成');
  });

  test('loads scoped local memories into the Agent request context', () async {
    final memory = LocalAgentMemoryRepository(db);
    await memory.saveExplicit(const AgentMemoryDraft(
      ledgerId: 1,
      kind: 'explicit',
      content: '咖啡默认用微信支付',
    ));
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: memory,
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'run-3',
    );

    await facade.processMessage(message: '咖啡', ledgerId: 1);

    expect(model.request!.context['memories'], ['咖啡默认用微信支付']);
    expect(model.request!.context['currentTime'], isA<String>());
  });

  test('loads recent local memories when the user asks an equivalent question',
      () async {
    final memory = LocalAgentMemoryRepository(db);
    await memory.saveExplicit(const AgentMemoryDraft(
      ledgerId: 1,
      kind: 'explicit',
      content: '用户的身份是笑',
    ));
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: memory,
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'run-memory-recall',
    );

    await facade.processMessage(message: '我是谁', ledgerId: 1);

    expect(model.request!.context['memories'], ['用户的身份是笑']);
  });

  test('loads bounded conversation history into the Agent request context',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      conversationHistoryLoader: (conversationId) async {
        expect(conversationId, 42);
        return [
          {
            'role': 'assistant',
            'content': '上轮查询到本月支出 80 元。',
          },
          {
            'role': 'user',
            'content': 'ok',
          },
        ];
      },
      model: model,
      runIdFactory: () => 'run-history',
    );

    await facade.processMessage(
      message: '继续',
      ledgerId: 1,
      conversationId: 42,
    );

    expect(model.request!.context['recentMessages'], [
      {
        'role': 'assistant',
        'content': '上轮查询到本月支出 80 元。',
      },
      {
        'role': 'user',
        'content': 'ok',
      },
    ]);
  });

  test('sanitizes and caps conversation history before prompting the model',
      () async {
    final model = _CapturingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      conversationHistoryLoader: (_) async => [
        {'role': 'system', 'content': '不得把这条系统消息传给模型。'},
        {'role': 'user', 'content': ''},
        for (var i = 0; i < 13; i++)
          {'role': 'assistant', 'content': '第 $i 条 ${'x' * 2100}'},
        {'role': 'assistant', 'content': 123},
      ],
      model: model,
      runIdFactory: () => 'run-history-safety',
    );

    await facade.processMessage(
      message: '继续',
      ledgerId: 1,
      conversationId: 42,
    );

    final history = (model.request!.context['recentMessages']! as List)
        .cast<Map<String, Object?>>();
    expect(history, hasLength(5));
    expect(history.first['content'], startsWith('第 8 条'));
    expect((history.first['content'] as String).length, 2106);
    expect(history.last['content'], startsWith('第 12 条'));
    expect(history.where((item) => item['role'] == 'system'), isEmpty);
    expect(model.request!.context['summary'],
        contains('Incomplete historical excerpts'));
  });

  test(
      'compressed history is data-only and does not duplicate the current turn',
      () async {
    final model = _CapturingModel();
    String? summaryInput;
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      conversationHistoryLoader: (_) async => [
        for (var i = 0; i < 20; i++)
          {'role': i.isEven ? 'user' : 'assistant', 'content': 'historical $i'},
        {'role': 'user', 'content': '继续，看看餐饮趋势'},
      ],
      contextCompressor:
          AgentConversationContextCompressor(summarize: (data) async {
        summaryInput = data;
        return '历史曾要求记账；当前未授权。';
      }),
      model: model,
    );
    await facade.processMessage(
        message: '继续，看看餐饮趋势', ledgerId: 1, conversationId: 42);
    expect(model.request!.text, '继续，看看餐饮趋势');
    expect(model.request!.context['summary'], '历史曾要求记账；当前未授权。');
    expect(model.request!.context['recentMessages'] as List, hasLength(8));
    expect(summaryInput, isNot(contains('继续，看看餐饮趋势')));
    expect(gateway.recordedTexts, isEmpty);
    expect(await db.select(db.agentMemories).get(), isEmpty);
  });

  test('event stream reports tool execution before its final response',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-1',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已完成'),
      ]),
      runIdFactory: () => 'run-events',
    );

    final events = await facade
        .processMessageEvents(message: '午饭 35', ledgerId: 1)
        .toList();

    final started = events.whereType<AgentToolStartedEvent>().single;
    expect(started.toolName, 'record_transaction_from_text');
    expect(started.arguments, {'sourceText': '午饭 35'});
    expect(started.callId, 'call-1');
    final completed = events.whereType<AgentToolCompletedEvent>().single;
    expect(completed.toolName, 'record_transaction_from_text');
    expect(completed.arguments, {'sourceText': '午饭 35'});
    expect(completed.callId, 'call-1');
    expect(completed.result, isNotNull);
    expect(completed.succeeded, isTrue);
    expect(events.last, isA<AgentRunCompletedEvent>());
  });

  test('persists a failed local tool call in the run activity audit', () async {
    final memory = LocalAgentMemoryRepository(db);
    gateway.throwOnQuery = true;
    final facade = AgentAppFacade(
      memoryRepository: memory,
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'failed-query-call',
            name: 'query_transactions',
          ),
        ]),
      ]),
      runIdFactory: () => 'failed-tool-run',
    );

    final response = await facade.processMessage(
      message: '查询本月明细',
      ledgerId: 1,
    );
    final audits = await memory.listToolCalls('failed-tool-run');

    expect(response.response.type, 'error');
    expect(audits, hasLength(1));
    expect(audits.single.callId, 'failed-query-call');
    expect(audits.single.toolName, 'query_transactions');
    expect(audits.single.status, 'failed');
  });

  test('emits authorization before a write tool starts and waits for the reply',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
      ),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-authorized',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已完成'),
      ]),
      runIdFactory: () => 'run-authorized',
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );

    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    expect(requested.request.runId, 'run-authorized');
    expect(requested.request.ledgerId, 1);
    expect(requested.request.toolName, 'record_transaction_from_text');
    expect(requested.request.arguments, {'sourceText': '午饭 35'});
    expect(requested.request.authorizationId, isNot('call-authorized'));
    expect(gateway.recordedTexts, isEmpty);

    expect(
      facade.resolveToolAuthorization(
        'call-authorized',
        AgentToolAuthorizationChoice.allowOnce,
      ),
      isFalse,
    );
    expect(
      facade.resolveToolAuthorization(
        requested.request.authorizationId,
        AgentToolAuthorizationChoice.allowOnce,
      ),
      isTrue,
    );
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isA<AgentToolStartedEvent>());
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isA<AgentToolCompletedEvent>());
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isA<AgentRunCompletedEvent>());
    expect(await iterator.moveNext(), isFalse);
    expect(gateway.recordedTexts, ['午饭 35']);
    expect(
      facade.resolveToolAuthorization(
        requested.request.authorizationId,
        AgentToolAuthorizationChoice.allowOnce,
      ),
      isFalse,
    );
  });

  test('explicit memory intent reaches authorization instead of hard denial',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
      ),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-memory',
            name: 'save_explicit_memory',
            arguments: const {'content': '我喜欢喝茶'},
          ),
        ]),
        const AgentTurn.finalText('好的，我记住了。'),
      ]),
      runIdFactory: () => 'run-memory-intent',
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(
        message: '请记住我喜欢喝茶',
        ledgerId: 1,
      ),
    );

    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    expect(requested.request.toolName, 'save_explicit_memory');
    expect(requested.request.arguments, {'content': '我喜欢喝茶'});
    expect(
      facade.resolveToolAuthorization(
        requested.request.authorizationId,
        AgentToolAuthorizationChoice.allowOnce,
      ),
      isTrue,
    );

    while (await iterator.moveNext()) {
      // Drain the run so the tool result is persisted and the stream closes.
    }
    expect(gateway.savedMemories, ['我喜欢喝茶']);
  });

  test('denied authorization is audited and returned to the next model turn',
      () async {
    final model = _FakeModel([
      AgentTurn.toolCalls([
        AgentToolCall(
          id: 'call-denied',
          name: 'record_transaction_from_text',
          arguments: const {'sourceText': '午饭 35'},
        ),
      ]),
      const AgentTurn.finalText('已取消'),
    ]);
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
      ),
      model: model,
      runIdFactory: () => 'run-denied',
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );

    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    expect(
      facade.resolveToolAuthorization(
        requested.request.authorizationId,
        AgentToolAuthorizationChoice.deny,
      ),
      isTrue,
    );
    final remainingEvents = <AgentRunEvent>[];
    while (await iterator.moveNext()) {
      remainingEvents.add(iterator.current);
    }
    final audit = await (db.select(db.agentToolCalls)
          ..where((row) => row.runId.equals('run-denied')))
        .getSingle();

    expect(gateway.recordedTexts, isEmpty);
    expect(remainingEvents.whereType<AgentToolStartedEvent>(), isEmpty);
    expect(remainingEvents.whereType<AgentToolCompletedEvent>(), isEmpty);
    expect(remainingEvents.last, isA<AgentRunCompletedEvent>());
    expect(model.requests, hasLength(2));
    expect(model.requests.last.toolData, [
      {
        'id': 'call-denied',
        'name': 'record_transaction_from_text',
        'data': {'error': '用户未授权此操作。'},
      },
    ]);
    expect(audit.callId, 'call-denied');
    expect(audit.status, 'denied');
    expect(audit.detail, '用户未授权此操作。');
  });

  test('non-stream processing denies write tools without waiting for UI',
      () async {
    final model = _FakeModel([
      AgentTurn.toolCalls([
        AgentToolCall(
          id: 'call-no-ui',
          name: 'record_transaction_from_text',
          arguments: const {'sourceText': '午饭 35'},
        ),
      ]),
      const AgentTurn.finalText('未执行'),
    ]);
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
      ),
      model: model,
      runIdFactory: () => 'run-no-ui',
    );

    final response = await facade.processMessage(
      message: '午饭 35',
      ledgerId: 1,
    );
    final audit = await (db.select(db.agentToolCalls)
          ..where((row) => row.runId.equals('run-no-ui')))
        .getSingle();

    expect(response.text, '未执行');
    expect(gateway.recordedTexts, isEmpty);
    expect(model.requests.last.toolData.single['data'], {
      'error': '用户未授权此操作。',
    });
    expect(audit.status, 'denied');
  });

  test('canceling an event stream stops its pending authorization', () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
      ),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-canceled',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
          AgentToolCall(
            id: 'call-after-cancel',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已取消'),
      ]),
      runIdFactory: () => 'run-canceled',
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );

    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    final runFinished = (db.select(db.agentRuns)
          ..where((row) => row.runId.equals('run-canceled')))
        .watchSingle()
        .firstWhere((run) => run.status == 'cancelled');
    await iterator.cancel();

    expect(
      facade.resolveToolAuthorization(
        requested.request.authorizationId,
        AgentToolAuthorizationChoice.allowOnce,
      ),
      isFalse,
    );
    await runFinished.timeout(const Duration(seconds: 2));
    expect(gateway.recordedTexts, isEmpty);
  });

  test('finishing one run keeps another run authorization pending', () async {
    var runNumber = 0;
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore:
          _MemoryPermissionStore(permission: AgentToolPermission.ask),
      model: _ConcurrentModel(),
      runIdFactory: () => 'concurrent-${++runNumber}',
    );
    final first = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );
    final second = StreamIterator(
      facade.processMessageEvents(message: '晚饭 45', ledgerId: 1),
    );
    expect(await first.moveNext(), isTrue);
    expect(await second.moveNext(), isTrue);
    final firstRequest = first.current as AgentToolAuthorizationRequestedEvent;
    final secondRequest =
        second.current as AgentToolAuthorizationRequestedEvent;
    expect(firstRequest.request.authorizationId,
        isNot(secondRequest.request.authorizationId));
    expect(
        facade.resolveToolAuthorization(firstRequest.request.authorizationId,
            AgentToolAuthorizationChoice.allowOnce),
        isTrue);
    while (await first.moveNext()) {}
    final resolvedSecond = facade.resolveToolAuthorization(
        secondRequest.request.authorizationId,
        AgentToolAuthorizationChoice.allowOnce);
    while (await second.moveNext()) {}
    expect(resolvedSecond, isTrue);
    expect(gateway.recordedTexts, ['午饭 35', '晚饭 45']);
  });

  test('cancelling a pending model run blocks an always allowed write',
      () async {
    logger.clear();
    final model = _PendingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'cancel-before-policy',
    );
    final subscription = facade
        .processMessageEvents(message: '午饭 35', ledgerId: 1)
        .listen((_) {});
    await model.started.future;
    final finished = (db.select(db.agentRuns)
          ..where((row) => row.runId.equals('cancel-before-policy')))
        .watchSingle()
        .firstWhere((run) => run.status == 'cancelled');
    await subscription.cancel();
    model.pending.complete(AgentTurn.toolCalls([
      AgentToolCall(
          id: 'late-write',
          name: 'record_transaction_from_text',
          arguments: const {'sourceText': '午饭 35'}),
    ]));
    await finished.timeout(const Duration(seconds: 2));
    expect(gateway.recordedTexts, isEmpty);
    expect(model.requests, hasLength(1));
    expect(
        logger.logs.any((entry) =>
            entry.message.contains('工具开始执行') &&
            entry.message.contains('cancel-before-policy')),
        isFalse);
  });

  test('cancelling during always allow persistence blocks execution', () async {
    logger.clear();
    final persistenceStarted = Completer<void>();
    final persistenceFinished = Completer<void>();
    final model = _FakeModel([
      AgentTurn.toolCalls([
        AgentToolCall(
            id: 'pending-write',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'}),
      ]),
      const AgentTurn.finalText('已取消'),
    ]);
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(
        permission: AgentToolPermission.ask,
        onPersist: () {
          persistenceStarted.complete();
          return persistenceFinished.future;
        },
      ),
      model: model,
      runIdFactory: () => 'cancel-during-persistence',
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );
    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    expect(
        facade.resolveToolAuthorization(requested.request.authorizationId,
            AgentToolAuthorizationChoice.alwaysAllow),
        isTrue);
    await persistenceStarted.future;
    final finished = (db.select(db.agentRuns)
          ..where((row) => row.runId.equals('cancel-during-persistence')))
        .watchSingle()
        .firstWhere((run) => run.status == 'cancelled');
    await iterator.cancel();
    persistenceFinished.complete();
    await finished.timeout(const Duration(seconds: 2));
    expect(gateway.recordedTexts, isEmpty);
    expect(model.requests, hasLength(1));
    expect(
        logger.logs.any((entry) =>
            entry.message.contains('工具开始执行') &&
            entry.message.contains('cancel-during-persistence')),
        isFalse);
  });

  test('false preference write warns and authorizes only the current call',
      () async {
    SharedPreferences.setMockInitialValues({});
    SharedPreferencesStorePlatform.instance = _RejectingPreferencesPlatform();
    addTearDown(() => SharedPreferences.setMockInitialValues({}));
    logger.clear();
    var runNumber = 0;
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: SharedPreferencesAgentToolPermissionStore(
        getPreferences: SharedPreferences.getInstance,
      ),
      model: _ConcurrentModel(),
      runIdFactory: () => 'false-persistence-${++runNumber}',
    );
    final first = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );
    expect(await first.moveNext(), isTrue);
    final request = first.current as AgentToolAuthorizationRequestedEvent;
    facade.resolveToolAuthorization(request.request.authorizationId,
        AgentToolAuthorizationChoice.alwaysAllow);
    while (await first.moveNext()) {}
    expect(gateway.recordedTexts, ['午饭 35']);
    expect(
        logger.logs.any((entry) =>
            entry.level == LogLevel.warning &&
            entry.message.contains(
                'authorizationId: ${request.request.authorizationId}') &&
            entry.message.contains('persisted: false')),
        isTrue);
    expect(
        logger.logs.any((entry) =>
            entry.level == LogLevel.info &&
            entry.message.contains(
                'authorizationId: ${request.request.authorizationId}') &&
            entry.message.contains('choice: alwaysAllow') &&
            entry.message.contains('persisted: false')),
        isTrue);
    final later = StreamIterator(
      facade.processMessageEvents(message: '晚饭 45', ledgerId: 1),
    );
    expect(await later.moveNext(), isTrue);
    final laterEvent = later.current;
    // Drain the run even on regression, so database cleanup does not race it.
    facade.cancelPendingToolAuthorizations();
    while (await later.moveNext()) {}
    expect(laterEvent, isA<AgentToolAuthorizationRequestedEvent>());
    expect(gateway.recordedTexts, ['午饭 35']);
  });

  test('explicit cancellation denies pending requests and completes the run',
      () async {
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore:
          _MemoryPermissionStore(permission: AgentToolPermission.ask),
      model: _FakeModel([
        AgentTurn.toolCalls([
          AgentToolCall(
            id: 'call-explicit-cancel',
            name: 'record_transaction_from_text',
            arguments: const {'sourceText': '午饭 35'},
          ),
        ]),
        const AgentTurn.finalText('已取消'),
      ]),
    );
    final iterator = StreamIterator(
      facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
    );
    expect(await iterator.moveNext(), isTrue);
    final requested = iterator.current as AgentToolAuthorizationRequestedEvent;
    facade.cancelPendingToolAuthorizations();
    expect(
        facade.resolveToolAuthorization(requested.request.authorizationId,
            AgentToolAuthorizationChoice.allowOnce),
        isFalse);
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, isA<AgentRunCompletedEvent>());
    expect(await iterator.moveNext(), isFalse);
    expect(gateway.recordedTexts, isEmpty);
  });

  test('stopping an active run returns immediately while its model waits',
      () async {
    final model = _PendingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'stopped-active-run',
    );

    final events =
        facade.processMessageEvents(message: '本月花了多少', ledgerId: 1).toList();
    await model.started.future;
    facade.cancelActiveRuns();

    final completedEvents = await events.timeout(const Duration(seconds: 2));
    final completed = completedEvents.single as AgentRunCompletedEvent;
    final run = await (db.select(db.agentRuns)
          ..where((row) => row.runId.equals('stopped-active-run')))
        .getSingle();

    expect(completed.result.response.text, '本次操作已停止。');
    expect(run.status, 'cancelled');
    expect(gateway.recordedTexts, isEmpty);
    model.pending.complete(const AgentTurn.finalText('迟到的回复'));
  });

  test('stopping one run does not cancel another active run', () async {
    var runNumber = 0;
    final model = _RunScopedPendingModel();
    final facade = AgentAppFacade(
      memoryRepository: LocalAgentMemoryRepository(db),
      toolGateway: gateway,
      permissionStore: _MemoryPermissionStore(),
      model: model,
      runIdFactory: () => 'run-${String.fromCharCode(97 + runNumber++)}',
    );

    final first =
        facade.processMessageEvents(message: '查询一', ledgerId: 1).toList();
    final second =
        facade.processMessageEvents(message: '查询二', ledgerId: 1).toList();
    await model.waitUntilStarted('run-a');
    await model.waitUntilStarted('run-b');

    final cancelled = facade.cancelRun('run-a');
    model.complete('run-a', const AgentTurn.finalText('迟到的回复'));
    model.complete('run-b', const AgentTurn.finalText('第二个请求完成'));
    final firstEvents = await first;
    final secondEvents = await second;

    expect(cancelled, isTrue);
    expect(
      (firstEvents.single as AgentRunCompletedEvent).result.response.text,
      '本次操作已停止。',
    );
    expect(
      (secondEvents.single as AgentRunCompletedEvent).result.response.text,
      '第二个请求完成',
    );
  });

  for (final failsPersistence in [false, true]) {
    test('logs actual authorization persistence (fails: $failsPersistence)',
        () async {
      logger.clear();
      final facade = AgentAppFacade(
        memoryRepository: LocalAgentMemoryRepository(db),
        toolGateway: gateway,
        permissionStore: _MemoryPermissionStore(
          permission: AgentToolPermission.ask,
          failsPersistence: failsPersistence,
        ),
        model: _FakeModel([
          AgentTurn.toolCalls([
            AgentToolCall(
              id: 'call-persist',
              name: 'record_transaction_from_text',
              arguments: const {'sourceText': '午饭 35'},
            ),
          ]),
          const AgentTurn.finalText('已完成'),
        ]),
        runIdFactory: () => 'run-persist',
      );
      final iterator = StreamIterator(
        facade.processMessageEvents(message: '午饭 35', ledgerId: 1),
      );
      expect(await iterator.moveNext(), isTrue);
      final requested =
          iterator.current as AgentToolAuthorizationRequestedEvent;
      expect(
          logger.logs.any((entry) =>
              entry.level == LogLevel.info &&
              entry.message.contains(
                  'authorizationId: ${requested.request.authorizationId}') &&
              entry.message.contains('runId: run-persist') &&
              entry.message.contains('tool: record_transaction_from_text') &&
              entry.message.contains('arguments: {sourceText: 午饭 35}') &&
              entry.message.contains('ledgerId: 1')),
          isTrue);
      expect(
          facade.resolveToolAuthorization(requested.request.authorizationId,
              AgentToolAuthorizationChoice.alwaysAllow),
          isTrue);
      while (await iterator.moveNext()) {}
      expect(gateway.recordedTexts, ['午饭 35']);
      expect(
          logger.logs.any((entry) =>
              entry.level == LogLevel.info &&
              entry.message.contains(
                  'authorizationId: ${requested.request.authorizationId}') &&
              entry.message.contains('choice: alwaysAllow') &&
              entry.message.contains('persisted: ${!failsPersistence}')),
          isTrue);
      expect(
          logger.logs.any((entry) =>
              entry.level == LogLevel.warning &&
              entry.message.contains(
                  'authorizationId: ${requested.request.authorizationId}') &&
              entry.message.contains('disk full')),
          failsPersistence);
    });
  }
}

final class _FakeModel implements AgentModel {
  _FakeModel(this._turns);

  final List<AgentTurn> _turns;
  final List<AgentRequest> requests = [];

  @override
  Future<AgentTurn> nextTurn(AgentRequest request) async {
    requests.add(request);
    return _turns.removeAt(0);
  }
}

final class _ThrowingModel implements AgentModel {
  @override
  Future<AgentTurn> nextTurn(AgentRequest request) =>
      Future.error(const FormatException('bad response'));
}

final class _InvalidQueryStreamingModel implements AgentModel {
  @override
  Future<AgentTurn> nextTurn(AgentRequest request) async {
    if (request.toolData.isEmpty) {
      return AgentTurn.toolCalls([
        AgentToolCall(
            id: 'invalid',
            name: 'get_category_breakdown',
            arguments: const {
              'period': 'current_month',
              'categoryLevel': 'top'
            }),
      ]);
    }
    request.nativeStreamSink?.call(const AgentNativeTextDelta('没有子分类'));
    return const AgentTurn.finalText('没有子分类');
  }
}

final class _PendingModel implements AgentModel {
  final started = Completer<void>();
  final pending = Completer<AgentTurn>();
  final requests = <AgentRequest>[];

  @override
  Future<AgentTurn> nextTurn(AgentRequest request) {
    requests.add(request);
    if (requests.length > 1) {
      return Future.value(const AgentTurn.finalText('已取消'));
    }
    started.complete();
    return pending.future;
  }
}

final class _RunScopedPendingModel implements AgentModel {
  final Map<String, Completer<void>> _started = {};
  final Map<String, Completer<AgentTurn>> _pending = {};

  @override
  Future<AgentTurn> nextTurn(AgentRequest request) {
    final runId = request.scope.id;
    _started.putIfAbsent(runId, Completer<void>.new).complete();
    return _pending.putIfAbsent(runId, Completer<AgentTurn>.new).future;
  }

  Future<void> waitUntilStarted(String runId) =>
      _started.putIfAbsent(runId, Completer<void>.new).future;

  void complete(String runId, AgentTurn turn) =>
      _pending[runId]!.complete(turn);
}

final class _RejectingPreferencesPlatform
    extends InMemorySharedPreferencesStore {
  _RejectingPreferencesPlatform() : super.empty();

  bool _failed = false;

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (key == 'flutter.agent_tool_permissions_v1') {
      // Windows mutates its own cache before a failed disk write. The later
      // rollback also fails, leaving reload unable to remove this false grant.
      if (!_failed) {
        _failed = true;
        await super.setValue(valueType, key, value);
      }
      return false;
    }
    return super.setValue(valueType, key, value);
  }

  @override
  Future<bool> remove(String key) async {
    if (key == 'flutter.agent_tool_permissions_v1') return false;
    return super.remove(key);
  }
}

final class _ConcurrentModel implements AgentModel {
  @override
  Future<AgentTurn> nextTurn(AgentRequest request) async {
    if (request.toolData.isNotEmpty) return const AgentTurn.finalText('已完成');
    return AgentTurn.toolCalls([
      AgentToolCall(
        id: 'same-model-call-id',
        name: 'record_transaction_from_text',
        arguments: {'sourceText': request.text},
      ),
    ]);
  }
}

final class _UnsupportedModel implements AgentModel {
  @override
  Future<AgentTurn> nextTurn(AgentRequest request) =>
      Future.error(const AgentNativeToolUnsupportedException());
}

final class _CapturingModel implements AgentModel {
  AgentRequest? request;

  @override
  Future<AgentTurn> nextTurn(AgentRequest request) async {
    this.request = request;
    return const AgentTurn.finalText('已完成');
  }
}

final class _FakeGateway implements LocalAgentToolGateway {
  final List<String> recordedTexts = [];
  final List<String> savedMemories = [];
  bool throwOnQuery = false;
  AgentRecordToolResult recordResult = const AgentRecordToolResult(
    success: true,
    transactionIds: [42],
    bills: [
      {
        'amount': -35.0,
        'time': '2026-01-01T12:00:00.000',
        'note': '午饭',
        'type': 'expense',
        'ledgerId': 1,
      },
    ],
  );

  @override
  Future<List<AgentRecurringTransactionSummary>> getRecurringTransactions(
    int ledgerId,
  ) async =>
      const [];

  @override
  Future<bool> forgetMemory({
    required int ledgerId,
    required int memoryId,
  }) async =>
      false;

  @override
  Future<AgentBudgetSummary> getBudgetStatus(int ledgerId,
          {DateTime? at}) async =>
      const AgentBudgetSummary(daysRemaining: 10, dailyAvailable: 20);

  @override
  Future<String> getLedgerCurrency(int ledgerId) async => 'CNY';

  @override
  Future<int> getLedgerMonthStartDay(int ledgerId) async => 1;

  @override
  Future<List<AgentTransactionSummary>> queryTransactions({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
  }) async {
    if (throwOnQuery) throw StateError('query failed');
    return const [];
  }

  @override
  Future<Map<String, Object?>> summarizeTransactions({
    required int ledgerId,
    required DateTime start,
    required DateTime end,
    required Set<String> types,
    required String groupBy,
    required String categoryLevel,
    required List<int> categoryIds,
    required List<String> categoryNames,
    required List<int> tagIds,
    required List<String> tagNames,
    required List<int> accountIds,
    required List<String> accountNames,
    required bool includeExcludedFromStats,
    required int groupLimit,
    Map<String, Object?> filters = const {},
  }) async {
    if (groupBy == 'details') {
      final rows =
          await queryTransactions(ledgerId: ledgerId, start: start, end: end);
      return {
        'currency': 'CNY',
        'items': rows.map((row) => row.toToolData()).toList(),
        'totalCount': rows.length
      };
    }
    return {
      'currency': 'CNY',
      'periodStart': start.toIso8601String(),
      'periodEnd': end.toIso8601String(),
      'types': types.toList(),
      'totals': const {
        'income': {'amount': 0.0, 'count': 0},
        'expense': {'amount': 0.0, 'count': 0},
        'transfer': {'amount': 0.0, 'count': 0},
      },
      'groupBy': groupBy,
      'groups': const [],
      'groupsMayOverlap': false,
      'truncated': false,
    };
  }

  @override
  Future<AgentRecordToolResult> recordTransaction({
    required int ledgerId,
    required String text,
    int? sourceMessageId,
    BillInfo? entry,
    AppLocalizations? l10n,
  }) async {
    recordedTexts.add(text);
    return recordResult;
  }

  @override
  Future<int> saveExplicitMemory({
    required int? ledgerId,
    required String content,
  }) async {
    savedMemories.add(content);
    return 1;
  }
}

final class _MemoryPermissionStore implements AgentToolPermissionStore {
  _MemoryPermissionStore({
    this.permission = AgentToolPermission.alwaysAllow,
    this.failsPersistence = false,
    this.onPersist,
  });

  final AgentToolPermission permission;
  final bool failsPersistence;
  final Future<void> Function()? onPersist;

  @override
  Future<AgentToolPermission?> permissionFor(String toolName) async =>
      AgentToolPermissionCatalog.find(toolName) == null ? null : permission;

  @override
  Future<Map<String, AgentToolPermission>> readAll() async => {
        for (final descriptor in AgentToolPermissionCatalog.descriptors)
          descriptor.toolName: permission,
      };

  @override
  Future<void> restoreDefaults() async {}

  @override
  Future<void> setPermission(
    String toolName,
    AgentToolPermission permission,
  ) async {
    if (failsPersistence) throw StateError('disk full');
    await onPersist?.call();
  }
}

final class _FixedExecutionSettingsStore
    implements AgentExecutionSettingsStore {
  _FixedExecutionSettingsStore(this.maximumModelTurns);

  final int maximumModelTurns;

  @override
  Future<AgentExecutionSettings> read() async =>
      AgentExecutionSettings(maximumModelTurns: maximumModelTurns);

  @override
  Future<void> setMaximumModelTurns(int value) async {}

  @override
  Future<void> setThinkingMode(AgentThinkingMode mode) async {}

  @override
  Future<void> setThinkingEffort(AIThinkingEffort effort) async {}

  @override
  Future<void> setBookkeepingThinkingMode(AgentThinkingMode mode) async {}

  @override
  Future<void> setContextWindowMode(AgentContextWindowMode mode) async {}

  @override
  Future<void> setGenerationOptions(AgentGenerationOptions options) async {}
}
