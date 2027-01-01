import 'dart:io';
import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/pages/ai/chat/widgets/agent_write_confirmation.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/providers/font_scale_provider.dart';
import 'package:beecount/services/ai/ai_chat_request_options.dart';
import 'package:beecount/services/ai/ai_chat_run_manager.dart';
import 'package:beecount/services/ai/task_center/ai_task_background_bridge.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'dart:async';
import 'dart:convert';

import 'package:agentcore/agentcore.dart' as core;
import 'package:beecount/models/assistant_follow_up_metadata.dart';
import 'package:beecount/models/assistant_execution_metadata.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/agent/memory/local_agent_memory_repository.dart';
import 'package:beecount/agent/permission/shared_preferences_agent_tool_permission_store.dart';
import 'package:beecount/agent/tools/local_agent_tools.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/pages/ai/ai_chat_page.dart';
import 'package:beecount/pages/ai/chat/bindings/ai_chat_controls.dart';
import 'package:beecount/pages/ai/task_center/ai_task_center_page.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/ai_chat_service.dart';
import 'package:beecount/services/ai/agent_app_facade.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:beecount/pages/ai/chat/bindings/agent_execution_timeline.dart';
import 'package:beecount/pages/ai/chat/widgets/agent_markdown_text.dart';
import 'package:beecount/pages/ai/chat/widgets/bill_card_widget.dart';
import 'package:drift/drift.dart' hide Column, isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_agent_ui/flutter_agent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase database;
  late LocalRepository repository;

  setUp(() {
    // Permission-store futures must not retain a previous test's FakeAsync
    // zone through the shared preferences instance.
    SharedPreferences.setMockInitialValues({
      // This suite tests chat lifecycle, not legacy provider migration (which
      // schedules persistence/log timers independently of the disposed page).
      'ai_privacy_consent_version': 1,
      'ai_capability_binding_v2': '{"textProviderId":"zhipu_glm"}',
      'ai_providers_v2': jsonEncode([
        {
          'id': 'zhipu_glm',
          'name': 'Offline lifecycle fixture',
          'apiKey': 'offline-test-only',
          'baseUrl': 'https://offline.invalid',
          'textModel': 'offline-text',
        },
      ]),
    });
    database = BeeDatabase.forTesting(NativeDatabase.memory());
    repository = LocalRepository(database);
  });

  tearDown(() => database.close());

  Widget host({core.AgentModel? model, double scale = 1}) {
    final memory = LocalAgentMemoryRepository(database);
    final bookkeeper = AiBookkeeper(
      repository: repository,
      engine: const DefaultAiExtractionEngine(),
      persister: BillCreationService(repository),
    );
    final chatService = AIChatService(
      repo: repository,
      agentFacade: AgentAppFacade(
        model: model,
        conversationHistoryLoader: (id) async =>
            (await repository.watchMessages(id).first)
                .map((row) =>
                    <String, Object?>{'role': row.role, 'content': row.content})
                .toList(),
        memoryRepository: memory,
        toolGateway: BeeCountLocalAgentToolGateway(
          repository: repository,
          database: database,
          bookkeeper: bookkeeper,
          memoryRepository: memory,
        ),
        permissionStore: SharedPreferencesAgentToolPermissionStore(
          getPreferences: SharedPreferences.getInstance,
        ),
      ),
    );
    return ProviderScope(
      overrides: [
        customFontScaleProvider.overrideWith((ref) => scale),
        databaseProvider.overrideWithValue(database),
        repositoryProvider.overrideWithValue(repository),
        aiChatServiceProvider.overrideWithValue(chatService),
        if (model != null)
          aiChatTextModelConfiguredProvider.overrideWith((ref) async => true),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!),
        home: const AIChatPage(),
      ),
    );
  }

  testWidgets('回答字体只应用全局缩放一次，列表页边距对齐独立HTML', (tester) async {
    await repository.createLedger(name: 'QA 字号');
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('QA 字号')));
    await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: 'qa-font-scale',
        messageType: 'text'));
    await tester.pumpWidget(host(scale: .9));
    await tester.pumpAndSettle();
    final answer = find.byType(AgentMarkdownText);
    expect(answer, findsOneWidget);
    final style = tester.widget<AgentMarkdownText>(answer).style!;
    expect(style.fontSize, 14);
    expect(
        MediaQuery.textScalerOf(tester.element(answer)).scale(style.fontSize!),
        closeTo(12.6, .001));
    expect(tester.widget<ListView>(find.byType(ListView).first).padding,
        const EdgeInsets.symmetric(horizontal: 17, vertical: 8));
    final contract = jsonDecode(
        File('tool/design/contracts/ai-conversation-geometry.json')
            .readAsStringSync());
    expect(style.fontSize, contract['answer']['fontSize']);
    expect(
        tester.widget<ListView>(find.byType(ListView).first).padding,
        EdgeInsets.symmetric(
            horizontal:
                (contract['messages']['paddingHorizontal'] as num).toDouble(),
            vertical:
                (contract['messages']['paddingVertical'] as num).toDouble()));
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('清除历史先确认，取消不变，确认只删当前会话消息', (tester) async {
    final ledgerId = await repository.createLedger(name: 'QA 当前账本');
    final conversation = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('QA 清除')));
    final other = await repository.createConversation(
        ConversationsCompanion.insert(
            title: const Value('QA 较旧会话'), updatedAt: Value(DateTime(2020))));
    for (final pair in [(conversation, 'QA 当前消息'), (other, 'QA 保留消息')]) {
      await repository.createMessage(MessagesCompanion.insert(
          conversationId: pair.$1,
          role: 'user',
          content: pair.$2,
          messageType: 'text'));
    }
    final before = await (database.select(database.messages)
          ..where((r) => r.conversationId.equals(conversation)))
        .get();
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agent-chat-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agent-chat-clear')));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizationsZh().aiChatClearHistoryDialogContent),
        findsOneWidget);
    await tester.tap(find.text(AppLocalizationsZh().commonCancel));
    await tester.pumpAndSettle();
    expect(
        (await (database.select(database.messages)
                  ..where((r) => r.conversationId.equals(conversation)))
                .get())
            .map((r) => r.toJson())
            .toList(),
        before.map((r) => r.toJson()).toList());
    await tester.tap(find.byKey(const ValueKey('agent-chat-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('agent-chat-clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLocalizationsZh().commonConfirm));
    await tester.pumpAndSettle();
    expect(
        await (database.select(database.messages)
              ..where((r) => r.conversationId.equals(conversation)))
            .get(),
        isEmpty);
    expect(
        (await (database.select(database.messages)
                  ..where((r) => r.conversationId.equals(other)))
                .get())
            .single
            .content,
        'QA 保留消息');
    expect((await repository.getLedgerById(ledgerId))!.name, 'QA 当前账本');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('消息长按使用共享菜单，删除取消保留、确认仅删除目标', (tester) async {
    await repository.createLedger(name: 'QA 菜单账本');
    final conversation = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('QA 消息菜单')));
    final target = await repository.createMessage(MessagesCompanion.insert(
        conversationId: conversation,
        role: 'user',
        content: 'qa-menu-target',
        messageType: 'text'));
    final keep = await repository.createMessage(MessagesCompanion.insert(
        conversationId: conversation,
        role: 'user',
        content: 'qa-menu-keep',
        messageType: 'text'));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    for (final confirm in [false, true]) {
      await tester.ensureVisible(find.text('qa-menu-target'));
      await tester.longPress(find.text('qa-menu-target'));
      await tester.pumpAndSettle();
      final actions = tester.widgetList<PopupMenuItem<String>>(
          find.byType(PopupMenuItem<String>));
      expect(actions.map((item) => item.value), ['copy', 'delete']);
      expect(actions.every((item) => item.enabled), isTrue);
      await tester.tap(find.text(AppLocalizationsZh().commonDelete));
      await tester.pumpAndSettle();
      expect(find.text(AppLocalizationsZh().aiChatDeleteMessageConfirm),
          findsOneWidget);
      await tester.tap(confirm
          ? find.widgetWithText(BeeButton, AppLocalizationsZh().commonDelete)
          : find.widgetWithText(TextButton, AppLocalizationsZh().commonCancel));
      await tester.pumpAndSettle();
      final rows = await database.select(database.messages).get();
      expect(rows.any((r) => r.id == target), !confirm);
      expect(rows.any((r) => r.id == keep), true);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('离开 AI 对话页不会在 dispose 后读取 ref', (tester) async {
    await tester.pumpWidget(host());
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('加载已有长对话后会自动定位到最后一条消息', (tester) async {
    final conversationId = await repository.createConversation(
      ConversationsCompanion.insert(
        title: const Value('历史对话'),
        createdAt: Value(DateTime(2026, 9, 6)),
        updatedAt: Value(DateTime(2026, 9, 6)),
      ),
    );
    for (var index = 0; index < 40; index++) {
      await repository.createMessage(
        MessagesCompanion.insert(
          conversationId: conversationId,
          role: index.isEven ? 'user' : 'assistant',
          content: '历史消息 $index',
          messageType: 'text',
          createdAt: Value(DateTime(2026, 9, 6, 12, index)),
        ),
      );
    }

    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    final scrollable = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .singleWhere((state) => state.position.maxScrollExtent > 0);
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    expect(scrollable.position.pixels, scrollable.position.maxScrollExtent);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('账本没有流水时，空会话引导用户记下第一笔账', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    expect(find.text('暂无消息'), findsNothing);
    expect(find.text('从第一笔开始'), findsOneWidget);
    expect(find.text('记一笔午餐'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-prompt-suggestion-0')),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('当前周期已有交易时，空会话展示账本摘要', (tester) async {
    final ledgerId = await repository.createLedger(name: '当前账本');
    await database.into(database.transactions).insert(
          TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: 'expense',
            amount: 32,
            happenedAt: Value(DateTime.now()),
          ),
        );

    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    expect(find.text('想从哪笔账聊起？'), findsOneWidget);
    expect(find.text('本期累计支出'), findsOneWidget);
    expect(find.text('¥32'), findsOneWidget);
    expect(find.text('1 笔支出'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-prompt-suggestion-0')),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets('回答后追问持久化且点击进入同一只读对话，旧回复不重复展示', (tester) async {
    final ledgerId = await repository.createLedger(name: '当前账本');
    await database.into(database.transactions).insert(
        TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: 'expense',
            amount: 32,
            happenedAt: Value(DateTime.now())));
    final model = _QueryModel();
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '本月收支');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('agent-follow-up-questions'))
            .evaluate()
            .isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-follow-up-questions')),
        findsOneWidget);
    final answers = await (database.select(database.messages)
          ..where((row) => row.role.equals('assistant')))
        .get();
    final questions = AssistantFollowUpMetadata.decode(answers.single.metadata,
        ledgerId: ledgerId);
    expect(questions, hasLength(2));
    expect(AssistantExecutionMetadata.decode(answers.single.metadata),
        hasLength(1));
    await tester.ensureVisible(
        find.byKey(const ValueKey('agent-follow-up-followup-category')));
    await tester
        .tap(find.byKey(const ValueKey('agent-follow-up-followup-category')));
    await _pumpUntil(
        tester,
        () =>
            model.requests.length >= 4 &&
            find
                .byKey(const ValueKey('agent-follow-up-questions'))
                .evaluate()
                .isNotEmpty);
    await tester.pumpAndSettle();
    expect(model.requests[2].text, questions.first.prompt);
    expect(model.requests[2].scope.allowsMutations, isFalse);
    final users = await (database.select(database.messages)
          ..where((row) => row.role.equals('user')))
        .get();
    expect(users.last.content, questions.first.prompt);
    expect(find.byKey(const ValueKey('agent-follow-up-questions')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('agent-follow-up-followup-category')),
        findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-follow-up-questions')),
        findsOneWidget);
    expect(model.requests, hasLength(4)); // Restoring never calls the model.
    final container =
        ProviderScope.containerOf(tester.element(find.byType(AIChatPage)));
    container.read(currentLedgerIdProvider.notifier).state = 2;
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-follow-up-questions')),
        findsNothing); // A different ledger opens its own empty conversation.
    expect(find.byKey(const ValueKey('agent-follow-up-followup-trend')),
        findsNothing);
    expect(find.byKey(const ValueKey('agent-follow-up-followup-compare')),
        findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('最新错误回复不展示历史追问', (tester) async {
    final id = await repository.createConversation(
        ConversationsCompanion.insert(
            title: const Value('测试'),
            createdAt: Value(DateTime.now()),
            updatedAt: Value(DateTime.now())));
    const question =
        core.AgentPromptSuggestion(id: 'one', title: '继续', prompt: '本月支出多少？');
    for (final type in ['text', 'error']) {
      await repository.createMessage(MessagesCompanion.insert(
          conversationId: id,
          role: 'assistant',
          content: '回复',
          messageType: type,
          metadata: Value(jsonEncode(
              AssistantFollowUpMetadata.encode([question], ledgerId: 1))),
          createdAt: Value(DateTime.now())));
    }
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('agent-follow-up-questions')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('最新停止回复不显示分析模板，即使历史元数据里有追问', (tester) async {
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('测试')));
    await repository.createMessage(MessagesCompanion.insert(
      conversationId: id,
      role: 'assistant',
      content: '本次操作已停止。',
      messageType: 'text',
      metadata: const Value('{"analysisTemplatesAllowed":false}'),
    ));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('agent-follow-up-questions')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('分析模板仅在回答后提供，保存完整问题并进入只读对话', (tester) async {
    await repository.createLedger(name: '当前账本');
    final conversation = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('测试')));
    await repository.createMessage(MessagesCompanion.insert(
      conversationId: conversation,
      role: 'assistant',
      content: '可以继续聊聊账本。',
      messageType: 'text',
    ));
    final model = _CapturingModel();
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-prompt-suggestion-launcher')),
        findsNothing);
    expect(
        find.byKey(const ValueKey('ai-prompt-suggestion-sheet')), findsNothing);
    final health =
        find.byKey(const ValueKey('agent-follow-up-financial_health'));
    expect(find.byKey(const ValueKey('agent-follow-up-more')), findsNothing);
    await tester.ensureVisible(health);
    await tester.tap(health);
    await tester.runAsync(() async {
      // Allow SQLite work and the normal message-save/run chain to complete.
      for (var attempt = 0; attempt < 50 && model.request == null; attempt++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    final prompt = AppLocalizationsZh().agentSuggestionHealthPrompt;
    expect(model.request?.text, prompt);
    expect(model.request?.toolData, isEmpty);
    expect(model.request?.scope.allowsMutations, isFalse);
    final users = await (database.select(database.messages)
          ..where((row) => row.role.equals('user')))
        .get();
    expect(users.single.content, prompt);
    final runs = await database.select(database.agentRuns).get();
    expect(runs.single.userMessage, prompt);
    await tester.scrollUntilVisible(find.text(prompt), -200,
        scrollable: find
            .descendant(
                of: find.byType(ListView).first,
                matching: find.byType(Scrollable))
            .first);
    expect(find.text(prompt), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('原生模型查到账单就展示冻结金额，过程默认收起，正文不重复金额', (tester) async {
    await repository.createLedger(name: '当前账本');
    final initial = StreamController<Map<String, dynamic>>();
    final answer = StreamController<Map<String, dynamic>>();
    addTearDown(() async {
      await initial.close();
      await answer.close();
    });
    var modelTurns = 0;
    final transport = core.OpenAiCompatibleNativeToolTransport(
      systemPrompt: 'system',
      toolDefinitions: const [
        core.AgentNativeToolDefinition(
            name: 'get_period_overview',
            description: 'Read overview',
            parameters: {'type': 'object'})
      ],
      toolStream: ({required messages, required tools, logTag}) {
        modelTurns++;
        return modelTurns == 1 ? initial.stream : answer.stream;
      },
    );
    final model = core.NativeToolAgentModel(
        transport: transport, promptBuilder: (request) => request.text);
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(tester,
        () => modelTurns == 1 && find.text('正在处理你的问题…').evaluate().isNotEmpty);
    expect(find.text('模型正在思考…'), findsNothing);
    initial.add({
      'choices': [
        {
          'delta': {'reasoning_content': 'private reasoning'}
        }
      ]
    });
    await tester.pump();
    expect(find.text('正在处理你的问题…'), findsOneWidget);
    expect(find.textContaining('private reasoning'), findsNothing);
    initial.add({
      'choices': [
        {
          'delta': {
            'tool_calls': [
              {
                'index': 0,
                'id': 'fast-overview',
                'function': {
                  'name': 'get_period_overview',
                  'arguments':
                      '{"period":"current_month","answerMetric":"expense","rangeMode":"to_date"}'
                }
              }
            ]
          },
          'finish_reason': 'tool_calls',
        }
      ]
    });
    await _pumpUntil(
        tester,
        () =>
            modelTurns == 2 && find.text('已查 0 笔支出，整理中').evaluate().isNotEmpty);
    expect(find.text('收支概览'), findsNothing);
    expect(find.byKey(const ValueKey('agent-activity-details')), findsNothing);
    answer.add({
      'choices': [
        {
          'delta': {'reasoning': 'more private reasoning'}
        }
      ]
    });
    await tester.pump();
    expect(find.text('已查 0 笔支出，整理中'), findsOneWidget);
    expect(find.text('收支概览'), findsNothing);
    answer.add({
      'choices': [
        {
          'delta': {'content': '本月支出'}
        }
      ]
    });
    await tester.pump();
    expect(find.text('已查 0 笔支出，整理中'), findsOneWidget);
    expect(
        find.byWidgetPredicate(
            (widget) => widget is AgentMarkdownText && widget.data == '本月支出'),
        findsNothing);
    await tester.tap(find.byKey(const ValueKey('agent-activity-toggle')));
    await tester.pump();
    expect(find.text('收支概览'), findsNothing);
    answer.add({
      'choices': [
        {
          'delta': {'content': '0元。'},
          'finish_reason': 'stop'
        }
      ]
    });
    await _pumpUntil(tester, () => find.text('查账依据').evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(find.text('模型正在思考…'), findsNothing);
    expect(find.text('收支概览'), findsNothing);
    expect(find.textContaining('private reasoning'), findsNothing);
    final messages = await (database.select(database.messages)
          ..where((row) => row.role.equals('assistant')))
        .get();
    expect(messages.single.content, '本月支出0元。');
    expect(AssistantExecutionMetadata.decode(messages.single.metadata),
        hasLength(1));
    await tester.drag(find.byType(ListView).first, const Offset(0, 180));
    await tester.pumpAndSettle();
    await tester
        .ensureVisible(find.byKey(ValueKey('execution-${messages.single.id}')));
    await tester.pumpAndSettle();
    expect(
        find.byKey(ValueKey('execution-${messages.single.id}')).hitTestable(),
        findsOneWidget);
    await tester.tap(find.byKey(ValueKey('execution-${messages.single.id}')));
    await tester.pumpAndSettle();
    expect(find.textContaining('排除内部转账'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('查询回答未完成时逐段显示文本，结束后才展示继续了解', (tester) async {
    await repository.createLedger(name: '当前账本');
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentTurn.finalText('已停止'));
      }
    });
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-prompt-suggestion-launcher')),
        findsNothing);
    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
        tester,
        () => find
            .byWidgetPredicate((widget) =>
                widget is AgentMarkdownText && widget.data == '查询后的第一段文本')
            .evaluate()
            .isNotEmpty);
    expect(find.byType(AgentExecutionTimeline), findsOneWidget);
    expect(find.text('收支概览'), findsNothing);
    expect(find.byKey(const ValueKey('agent-activity-details')), findsNothing);
    expect(
        find.byKey(const ValueKey('agent-follow-up-questions')), findsNothing);
    final before = await (database.select(database.messages)
          ..where((row) => row.role.equals('assistant')))
        .get();
    expect(before, isEmpty);
    model.answer.complete(const core.AgentTurn.finalText('完整回答：本月支出0元。'));
    await _pumpUntil(
        tester,
        () => find
            .byKey(const ValueKey('agent-follow-up-questions'))
            .evaluate()
            .isNotEmpty);
    await tester.pumpAndSettle();
    expect(
        find.byWidgetPredicate((widget) =>
            widget is AgentMarkdownText && widget.data == '查询后的第一段文本'),
        findsNothing);
    expect(
        find.byKey(const ValueKey('agent-execution-timeline')), findsNothing);
    expect(find.text('查账依据'), findsOneWidget);
    expect(find.text('收支概览'), findsNothing);
    expect(
        find.byWidgetPredicate((widget) =>
            widget is AgentMarkdownText && widget.data == '完整回答：本月支出0元。'),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('回答通栏阅读，在署名行打开操作面板复制原文', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('阅读')));
    final messageId = await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: '可以通栏阅读的回答内容。',
        messageType: 'text'));
    String? copied;
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    final answer = find.byKey(ValueKey('agent-answer-$messageId'));
    final markdown =
        find.descendant(of: answer, matching: find.byType(AgentMarkdownText));
    expect(tester.getSize(answer).width, 390 - 17 * 2);
    expect(tester.getSize(markdown).width, 390 - 17 * 2);
    final menu = find.byKey(ValueKey('agent-answer-more-$messageId'));
    expect(tester.getCenter(menu).dy, lessThan(tester.getTopLeft(markdown).dy));
    expect(
        tester.getTopRight(menu).dx, closeTo(tester.getTopRight(answer).dx, 1));
    await tester.tap(menu);
    await tester.pumpAndSettle();
    final copy = find.byKey(ValueKey('agent-answer-copy-$messageId'));
    expect(find.byType(BeeSheet), findsOneWidget);
    await tester.tap(copy);
    await tester.pumpAndSettle();
    expect(copied, '可以通栏阅读的回答内容。');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('历史月报的完整回答可展开、滚动、收起和重新展开', (tester) async {
    tester.view.physicalSize = const Size(390, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final ledger = await repository.createLedger(name: '四季生活');
    final conversation = await repository.createConversation(
        ConversationsCompanion.insert(ledgerId: Value(ledger)));
    for (var i = 0; i < 20; i++) {
      await repository.createMessage(MessagesCompanion.insert(
          conversationId: conversation,
          role: 'user',
          content: '此前的对话 $i',
          messageType: 'text'));
    }
    for (final (type, amount) in [
      ('income', 22428.90),
      ('expense', 2209.40),
      ('expense', 7319.94)
    ]) {
      await repository.addTransaction(
          ledgerId: ledger,
          type: type,
          amount: amount,
          happenedAt: DateTime(2026, 10, 3));
    }
    final data = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(database),
      repositoryProvider.overrideWithValue(repository),
    ]);
    addTearDown(data.dispose);
    Future<int> saveReport(int month, String answer) async {
      final tools = LocalAgentTools(
          scope: core.AgentScope(id: 'review-$month', ledgerId: ledger),
          gateway: data.read(localAgentToolGatewayProvider));
      const tool = 'get_period_overview';
      await tools
          .build()[tool]!
          .execute(core.AgentToolCall(name: tool, arguments: {
            'period': 'custom',
            if (month == 11) 'answerMetric': 'overview',
            'start': '2026-${month.toString().padLeft(2, '0')}-01',
            'end': '2026-${(month + 1).toString().padLeft(2, '0')}-01',
          }));
      return repository.createMessage(MessagesCompanion.insert(
          conversationId: conversation,
          role: 'assistant',
          content: answer,
          messageType: 'text',
          metadata: Value(jsonEncode({
            'contextLedgerId': ledger,
            'queryContext': {
              'queries': [
                for (final query in tools.evidence.current)
                  // October was stored before the primary metric was introduced.
                  if (month == 10)
                    (Map.of(query)..remove('answerMetric'))
                  else
                    query,
              ],
              'displayRefs':
                  tools.evidence.current.map((e) => e['ref']).toList(),
              'snapshots': tools.evidence.snapshots
            }
          }))));
    }

    final november = await saveReport(11, '十一月的收支已核对。\n\n**收支构成**\n- 本月还没有账单。');
    final october = await saveReport(10, '''十月结余 12,899.56 元。

## 支出结构

| 分类 | 金额 | 占比 | 笔数 |
|---|---:|---:|---:|
| 餐饮 | 2,209.40 | 23.2% | 1 |
| 其他 | 7,319.94 | 76.8% | 1 |

- **收入**共 22,428.90 元
- **支出**共 9,529.34 元

十月的收支已核对。''');
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    Finder detail(int id) => find.descendant(
        of: find.byKey(ValueKey('agent-answer-$id')),
        matching: find.text(AppLocalizationsZh().aiChatReplyDetails));
    Future<void> toggle(int messageId) async {
      final button = detail(messageId);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    final tableAmount = find.text('2,209.40', findRichText: true);
    final lastParagraph = find.text('十月的收支已核对。', findRichText: true);
    final messageList = find.byType(ListView).first;
    Future<void> readLastParagraph() async {
      await tester.ensureVisible(lastParagraph.first);
      await tester.pumpAndSettle();
      expect(
          tester
              .getRect(messageList)
              .contains(tester.getCenter(lastParagraph.first)),
          isTrue);
    }

    expect(lastParagraph, findsNothing);
    await toggle(november);
    await toggle(october);
    expect(tableAmount, findsWidgets);
    await readLastParagraph();
    final thread = find
        .descendant(of: messageList, matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(find.text('此前的对话 0'), -420,
        scrollable: thread);
    await tester.pumpAndSettle();
    expect(detail(october), findsNothing);
    await tester.scrollUntilVisible(detail(october), 420, scrollable: thread);
    await tester.pumpAndSettle();
    expect(tableAmount, findsWidgets);
    await toggle(october);
    expect(lastParagraph, findsNothing);
    expect(find.text('本月还没有账单。', findRichText: true), findsWidgets);
    await toggle(october);
    expect(tableAmount, findsWidgets);
    await readLastParagraph();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('历史执行详情可重新展开，回到底部按钮居中悬浮且点击后消失', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('历史')));
    for (var index = 0; index < 20; index++) {
      await repository.createMessage(MessagesCompanion.insert(
          conversationId: id,
          role: index.isEven ? 'user' : 'assistant',
          content: '历史消息 $index',
          messageType: 'text'));
    }
    await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: '已完成查询。',
        messageType: 'text',
        metadata: Value(jsonEncode(AssistantExecutionMetadata.encode(const [
          AgentActivityStep(
              title: '收支概览',
              status: AgentActivityStatus.completed,
              details: ['2026/9/1—2026/10/1', '已返回 2 笔交易']),
        ])))));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.text('已完成 1 项操作'), findsOneWidget);
    expect(find.text('收支概览'), findsNothing);
    await tester.ensureVisible(find.text('已完成 1 项操作'));
    await tester.tap(find.text('已完成 1 项操作'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已返回 2 笔交易'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pumpAndSettle();
    final jump = find.byKey(const ValueKey('agent-scroll-to-latest'));
    expect(jump, findsOneWidget);
    expect(tester.getCenter(jump).dx, closeTo(195, 1));
    expect(tester.getBottomLeft(jump).dy,
        lessThan(tester.getTopLeft(find.byType(TextField).first).dy));
    await tester.tap(jump);
    await tester.pumpAndSettle();
    expect(jump, findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('记账卡片撤销后保留执行快照和推荐资格，不再次调用模型', (tester) async {
    final ledgerId = await repository.createLedger(name: '当前账本');
    final txId = await database.into(database.transactions).insert(
        TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: 'expense',
            amount: 25,
            happenedAt: Value(DateTime.now())));
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('记账')));
    final metadata = <String, Object?>{
      'bills': [
        BillInfo(
                amount: -25,
                time: DateTime.now(),
                type: BillType.expense,
                ledgerId: ledgerId)
            .toJson()
      ],
      'txIds': [txId],
      'undoneIds': <int>[],
      'analysisTemplatesAllowed': true,
      ...AssistantExecutionMetadata.encode(const [
        AgentActivityStep(title: '记录交易', status: AgentActivityStatus.completed)
      ]),
    };
    final messageId = await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: '已记账',
        messageType: 'bill_card',
        metadata: Value(jsonEncode(metadata))));
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    final receipt = find.text(AppLocalizationsZh().aiChatReceiptView);
    await tester.ensureVisible(receipt);
    await tester.tap(receipt);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('撤销'));
    await tester.tap(find.text('撤销'));
    await tester.runAsync(() => repository.watchMessages(id).firstWhere(
        (rows) => rows.any((row) =>
            (jsonDecode(row.metadata!) as Map)['undoneIds'].contains(txId))));
    await tester.pumpAndSettle();
    final updated = await repository.getMessageById(messageId);
    expect(AssistantExecutionMetadata.decode(updated!.metadata), hasLength(1));
    expect(AssistantFollowUpMetadata.allowsAnalysisTemplates(updated.metadata),
        isTrue);
    expect(await repository.getTransactionById(txId), isNull);
    expect(await database.select(database.agentRuns).get(), isEmpty);
    expect(
        find.byWidgetPredicate(
            (widget) => widget is BillCardWidget && widget.isUndone),
        findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('流式输出期间回看历史不会被后续文本或最终回答拉回底部', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await repository.createLedger(name: '当前账本');
    final id = await repository.createConversation(
        ConversationsCompanion.insert(title: const Value('流式历史')));
    for (var index = 0; index < 20; index++) {
      await repository.createMessage(MessagesCompanion.insert(
          conversationId: id,
          role: index.isEven ? 'user' : 'assistant',
          content: '历史消息 $index',
          messageType: 'text'));
    }
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentTurn.finalText('已停止'));
      }
    });
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(tester, () => model.answeringRequest != null);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.byType(ListView).first, const Offset(0, 500));
    await tester.pump(const Duration(seconds: 1));
    final controller =
        tester.widget<ListView>(find.byType(ListView).first).controller!;
    final readingOffset = controller.offset;
    expect(
        find.byKey(const ValueKey('agent-scroll-to-latest')), findsOneWidget);
    model.answeringRequest!.nativeStreamSink
        ?.call(const core.AgentNativeTextDelta('，这是后续的第二段文本。'));
    await tester.pump();
    await tester.pump();
    expect(controller.offset, closeTo(readingOffset, 2));
    model.answer.complete(const core.AgentTurn.finalText('完整流式回答：本月支出0元。'));
    await tester.runAsync(() => repository.watchMessages(id).firstWhere(
        (rows) => rows.any((row) => row.content == '完整流式回答：本月支出0元。')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(controller.position.extentAfter, greaterThan(50));
    expect(
        find.byKey(const ValueKey('agent-scroll-to-latest')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
  testWidgets('新对话保留原回答与各自草稿，历史能切回原线程', (tester) async {
    await repository.createLedger(name: '四季生活');
    final id =
        await repository.createConversation(ConversationsCompanion.insert());
    await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'user',
        content: '本月现金流',
        messageType: 'text'));
    await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: '保留的回答',
        messageType: 'text'));
    await tester.pumpWidget(host(model: _CapturingModel()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '待发送的追问');
    Future<void> open(String action) async {
      await tester.tap(find.byKey(const ValueKey('agent-chat-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('agent-chat-$action')));
      await tester.pumpAndSettle();
    }

    await open('new');
    expect(find.text('保留的回答'), findsNothing);
    expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty);
    await open('history');
    await tester.tap(find.text('本月现金流'));
    await tester.pumpAndSettle();
    expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '待发送的追问');
    expect(
        find.byWidgetPredicate(
            (w) => w is AgentMarkdownText && w.data == '保留的回答'),
        findsOneWidget);
    expect(await database.select(database.agentRuns).get(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('停止保留实际已到达的文本、草稿；生成期间旧回答仅可复制', (tester) async {
    await repository.createLedger(name: '停止测试');
    final id =
        await repository.createConversation(ConversationsCompanion.insert());
    await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'user',
        content: '之前的问题',
        messageType: 'text'));
    final before = await repository.createMessage(MessagesCompanion.insert(
        conversationId: id,
        role: 'assistant',
        content: '之前的回答',
        messageType: 'text'));
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentFinalTextTurn('晚到的片段'));
      }
    });
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '查询现金支出');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(tester, () => model.answeringRequest != null);
    await tester.enterText(find.byType(TextField).first, '留给下一轮的草稿');
    final more = find.byKey(ValueKey('agent-answer-more-$before'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(ValueKey('agent-answer-copy-$before')), findsOneWidget);
    expect(find.byKey(const ValueKey('agent-answer-repeat')), findsNothing);
    final close = find.byType(CloseButton);
    await _pumpUntil(tester, () => close.hitTestable().evaluate().isNotEmpty);
    await tester.tap(close);
    await tester.pump(const Duration(milliseconds: 400));
    final stop = find.byTooltip(AppLocalizationsZh().agentRunStop);
    await _pumpUntil(tester, () => stop.hitTestable().evaluate().isNotEmpty);
    await tester.tap(stop);
    await _pumpUntil(
        tester,
        () => find
            .text(AppLocalizationsZh().aiChatStopped)
            .evaluate()
            .isNotEmpty);
    expect(
        tester.widget<TextField>(find.byType(TextField).first).controller!.text,
        '留给下一轮的草稿');
    final reply = (await (database.select(database.messages)
              ..where((m) => m.conversationId.equals(id)))
            .get())
        .last;
    final metadata = jsonDecode(reply.metadata!);
    expect(metadata['partialText'], '查询后的第一段文本');
    expect(metadata['replyStatus'], 'stopped');
    expect(metadata['analysisTemplatesAllowed'], isFalse);
    model.answer.complete(const core.AgentFinalTextTurn('晚到的片段'));
    await tester.pumpAndSettle();
    expect(
        (await (database.select(database.messages)
                  ..where((m) => m.conversationId.equals(id)))
                .get())
            .any((m) => m.content == '晚到的片段'),
        isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('记账先展示用户原话，取消后不写入，收起授权且不可重放', (tester) async {
    await repository.createLedger(name: '一次授权');
    final model = _BookingMessageModel();
    await tester.pumpWidget(host(model: model));
    await tester.pumpAndSettle();
    const input = '午餐花了 28 元，现金付的';
    await tester.enterText(find.byType(TextField).first, input);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    final cancel = find.byKey(const ValueKey('agent-write-cancel'));
    await _pumpUntil(tester, () => cancel.evaluate().isNotEmpty);
    expect(find.text(input), findsNWidgets(2));
    expect(await database.select(database.transactions).get(), isEmpty);
    await tester.ensureVisible(cancel);
    await tester.tap(cancel);
    await _pumpUntil(
        tester,
        () => find
            .byWidgetPredicate((w) =>
                w is AgentMarkdownText &&
                w.data == AppLocalizationsZh().aiChatWriteCancelled)
            .evaluate()
            .isNotEmpty);
    await tester.pumpAndSettle();
    expect(await database.select(database.transactions).get(), isEmpty);
    final reply = (await database.select(database.messages).get()).last;
    await tester.tap(find.byKey(ValueKey('agent-answer-more-${reply.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('agent-answer-repeat')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
  for (final drag in [false, true]) {
    testWidgets('键盘打开时长复盘${drag ? '保留主动阅读的位置' : '保留结余卡在视口'}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.viewInsets = const FakeViewPadding(bottom: 310);
      addTearDown(tester.view.reset);
      await repository.createLedger(name: '复盘验收');
      final model = _StreamingQueryModel(metric: 'overview');
      await tester.pumpWidget(host(model: model));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '帮我复盘这个月的收支');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      final card = find.byKey(const ValueKey('financial-answer-overview'));
      await _pumpUntil(tester,
          () => card.evaluate().isNotEmpty && model.answeringRequest != null);
      final body = List.filled(45, '这段说明解释本期支出的变化和关注点。').join();
      model.answeringRequest!.nativeStreamSink
          ?.call(core.AgentNativeTextDelta(body));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      void expectCardHeaderInView() {
        final viewport = tester.getRect(find.byType(ListView).first);
        final top = tester.getTopLeft(card).dy;
        expect(top, greaterThanOrEqualTo(viewport.top - 2));
        expect(top + 65, lessThanOrEqualTo(viewport.bottom));
      }

      expectCardHeaderInView();
      final list = find.byType(ListView).first;
      final controller = tester.widget<ListView>(list).controller!;
      double? readingOffset;
      if (drag) {
        await tester.timedDrag(list, const Offset(0, -260),
            const Duration(milliseconds: 650));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.getTopLeft(card).dy, lessThan(tester.getRect(list).top));
        readingOffset = controller.offset;
      }
      model.answer.complete(core.AgentTurn.finalText(body));
      await _pumpUntil(tester, () => find.text('查账依据').evaluate().isNotEmpty);
      await tester.pumpAndSettle();
      if (readingOffset == null) {
        expectCardHeaderInView();
      } else {
        expect(controller.offset, closeTo(readingOffset, 2));
      }
      final jump = find.byKey(const ValueKey('agent-scroll-to-latest'));
      expect(jump.hitTestable(), findsOneWidget);
      await tester.tap(jump);
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<ListView>(find.byType(ListView).first)
              .controller!
              .position
              .extentAfter,
          lessThan(2));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }

  for (final stop in [false, true]) {
    testWidgets('核对后${stop ? '停止' : '超时'}可以原地继续，沿用旧金额和账单', (tester) async {
      final ledger = await repository.createLedger(name: '解读验收');
      Future<int> add(double amount) => database
          .into(database.transactions)
          .insert(TransactionsCompanion.insert(
              ledgerId: ledger,
              type: 'expense',
              amount: amount,
              happenedAt: Value(DateTime.now()),
              note: const Value('不应发给模型的账单备注')));
      await add(36.5);
      final model = _StreamingQueryModel(metric: 'expense');
      await tester.pumpWidget(host(model: model));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '这个月花了多少？');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await _pumpUntil(
          tester, () => find.text('查看 1 笔支出').evaluate().isNotEmpty);
      expect(model.answer.isCompleted, isFalse);
      expect(find.text('已查 1 笔支出，整理中'), findsOneWidget);
      if (stop) {
        final button = find.byTooltip(AppLocalizationsZh().agentRunStop);
        await tester.ensureVisible(button);
        await tester.tap(button);
      } else {
        model.answer
            .completeError(const core.AgentNativeToolTimeoutException());
      }
      await _pumpUntil(tester, () => find.text('继续解读').evaluate().isNotEmpty);
      final before = (await database.select(database.messages).get()).last;
      expect(before.messageType, stop ? 'text' : 'error');
      if (stop) model.answer.complete(const core.AgentTurn.finalText('迟到的输出'));
      final originalContext = jsonDecode(before.metadata!)['queryContext'];
      await add(90);
      await tester.ensureVisible(find.text('继续解读'));
      await tester.tap(find.text('继续解读'));
      await _pumpUntil(
          tester,
          () =>
              model.continued != null && find.text('继续解读').evaluate().isEmpty);
      await tester.pumpAndSettle();
      final request = model.continued!;
      expect(request.allowToolCalls, isFalse);
      expect(request.availableToolNames, isEmpty);
      final facts = request.context['frozenQueryResults'] as List;
      expect(facts.single['expense'], {'amount': 36.5, 'count': 1});
      expect(facts.single['answerMetric'], 'expense');
      expect(jsonEncode(facts), isNot(contains('不应发给模型的账单备注')));
      expect(request.context.containsKey('continueQueryContext'), isFalse);
      expect(model.overviews, 1);
      final rows = await database.select(database.messages).get();
      expect(rows, hasLength(2));
      expect(rows.last.id, before.id);
      expect(rows.last.messageType, 'text');
      expect(rows.last.content, '这次解读沿用回答时核对的账单。');
      expect(jsonDecode(rows.last.metadata!)['queryContext'], originalContext);
      expect(
          AssistantExecutionMetadata.decode(rows.last.metadata), hasLength(1));
      expect(find.text('查看 1 笔支出'), findsOneWidget);
      expect(
          find.byWidgetPredicate(
              (w) => w is AgentMarkdownText && w.data == rows.last.content),
          findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('取消混合请求中的记账时保留已完成查询及回答', (tester) async {
    await repository.createLedger(name: '混合请求');
    await tester.pumpWidget(host(model: _BookingMessageModel(withQuery: true)));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField).first, '这个月收支如何？顺便记一笔午餐 28 元');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    final cancel = find.byKey(const ValueKey('agent-write-cancel'));
    await _pumpUntil(tester, () => cancel.hitTestable().evaluate().isNotEmpty);
    await tester.tap(cancel);
    await _pumpUntil(
        tester,
        () =>
            find.byKey(const ValueKey('agent-live-answer')).evaluate().isEmpty);
    await tester.pumpAndSettle();
    final stored = (await database.select(database.messages).get()).last;
    expect(stored.content, contains(AppLocalizationsZh().aiChatWriteCancelled));
    expect(stored.content, contains('已查询本期收支'));
    expect(jsonDecode(stored.metadata!)['queryContext']['displayRefs'],
        hasLength(1));
    expect(await database.select(database.transactions).get(), isEmpty);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  ProviderContainer createLifecycleContainer({
    core.AgentModel? model,
    AiExtractionEngine? extractionEngine,
    double scale = 1,
    bool? configured,
    ResolvedAIModelSelection? resolvedSelection,
    List<Override> extraOverrides = const [],
  }) {
    final memory = LocalAgentMemoryRepository(database);
    final bookkeeper = AiBookkeeper(
      repository: repository,
      engine: extractionEngine ?? const DefaultAiExtractionEngine(),
      persister: BillCreationService(repository),
    );
    final chatService = AIChatService(
      repo: repository,
      agentFacade: AgentAppFacade(
        model: model,
        conversationHistoryLoader: (id) async =>
            (await repository.watchMessages(id).first)
                .map((row) =>
                    <String, Object?>{'role': row.role, 'content': row.content})
                .toList(),
        memoryRepository: memory,
        toolGateway: BeeCountLocalAgentToolGateway(
          repository: repository,
          database: database,
          bookkeeper: bookkeeper,
          memoryRepository: memory,
        ),
        permissionStore: SharedPreferencesAgentToolPermissionStore(
          getPreferences: SharedPreferences.getInstance,
        ),
      ),
    );
    return ProviderContainer(
      overrides: [
        customFontScaleProvider.overrideWith((ref) => scale),
        databaseProvider.overrideWithValue(database),
        repositoryProvider.overrideWithValue(repository),
        aiChatServiceProvider.overrideWithValue(chatService),
        aiTaskBackgroundBridgeProvider.overrideWithValue(
          AiTaskBackgroundBridge(enabled: false),
        ),
        if (configured != null || model != null)
          aiChatTextModelConfiguredProvider.overrideWith(
            (ref) async => configured ?? true,
          ),
        if (resolvedSelection != null)
          aiResolvedSceneSelectionProvider(AICapabilityType.chat).overrideWith(
            (ref) async => resolvedSelection,
          ),
        ...extraOverrides,
      ],
    );
  }

  Widget wrapWithContainer(
    ProviderContainer container, {
    required Widget home,
    double scale = 1,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('zh'),
    List<NavigatorObserver> navigatorObservers = const [],
  }) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        navigatorObservers: navigatorObservers,
        theme: beeTheme(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    );
  }

  testWidgets('离开 AI 对话页不中断流式回答，后台完成仅写库一次且标记未读，重进后可见并清除未读',
      (tester) async {
    await repository.createLedger(name: '退出保活');
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentTurn.finalText('兜底回答'));
      }
    });
    final container = createLifecycleContainer(model: model);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithContainer(container, home: const _NavigatorChatShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();
    expect(find.byType(AIChatPage), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
      tester,
      () =>
          model.answeringRequest != null &&
          find.byKey(const ValueKey('agent-live-answer')).evaluate().isNotEmpty,
    );

    final runManager = container.read(aiChatRunManagerProvider);
    final conversationId = container.read(currentConversationIdProvider)!;
    final activeBeforePop = runManager.activeRunForConversation(conversationId);
    expect(activeBeforePop, isNotNull);
    expect(activeBeforePop!.status, AiChatRunStatus.running);
    final runId = activeBeforePop.runId;

    // 离开 AI 对话页（Navigator pop）时运行保持 running，不得标记 cancelled
    await tester.tap(find.byKey(const ValueKey('agent-chat-back')));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(AIChatPage), findsNothing);
    expect(find.byKey(const ValueKey('open-ai-chat')), findsOneWidget);
    expect(runManager.isConversationAttached(conversationId), isFalse);
    expect(
      runManager.activeRunForConversation(conversationId)?.status,
      AiChatRunStatus.running,
    );
    expect(runManager.runById(runId)?.status, AiChatRunStatus.running);
    final dbRunWhileAway = await (database.select(database.agentRuns)
          ..where((r) => r.runId.equals(runId)))
        .getSingle();
    expect(dbRunWhileAway.status, 'running');
    expect(dbRunWhileAway.status, isNot('cancelled'));

    // 离页期间模型完成输出 -> 落库一次且标记 unread == true
    model.answer.complete(const core.AgentTurn.finalText('后台完成回答：本月支出 0 元。'));
    final finished = await tester.runAsync(() => runManager.waitForRun(runId));
    await tester.pumpAndSettle();

    expect(finished, isNotNull);
    expect(finished!.status, AiChatRunStatus.completed);
    expect(finished.unread, isTrue);
    expect(runManager.runById(runId)?.unread, isTrue);
    expect(runManager.summary.completedUnreadCount, 1);

    final assistantMessagesAfterComplete =
        await (database.select(database.messages)
              ..where((m) =>
                  m.conversationId.equals(conversationId) &
                  m.role.equals('assistant')))
            .get();
    expect(assistantMessagesAfterComplete, hasLength(1));
    expect(assistantMessagesAfterComplete.single.content, '后台完成回答：本月支出 0 元。');

    // 重新进入 AI 对话页 -> 展示已完成回答并清除未读，不重复落库
    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();

    expect(find.byType(AIChatPage), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) =>
          w is AgentMarkdownText && w.data == '后台完成回答：本月支出 0 元。'),
      findsOneWidget,
    );
    expect(runManager.runById(runId)?.unread, isFalse);
    expect(runManager.summary.completedUnreadCount, 0);
    final assistantMessagesAfterReopen =
        await (database.select(database.messages)
              ..where((m) =>
                  m.conversationId.equals(conversationId) &
                  m.role.equals('assistant')))
            .get();
    expect(assistantMessagesAfterReopen, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('待确认记账离开聊天页不自动入账，重进后仍可见确认卡且仅可批准一次',
      (tester) async {
    final ledgerId = await repository.createLedger(name: '待确认保活');
    await repository.createCategory(name: '餐饮', kind: 'expense');
    final engine = _StubBookkeepingExtractionEngine(
      bills: [
        BillInfo(
          amount: -28,
          type: BillType.expense,
          category: '餐饮',
          time: DateTime(2026, 12, 28, 12, 30),
          note: '午餐',
        ),
      ],
    );
    final model = _BookingMessageModel();
    final container = createLifecycleContainer(
      model: model,
      extractionEngine: engine,
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithContainer(container, home: const _NavigatorChatShell()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();

    const prompt = '午餐花了 28 元，现金付的';
    await tester.enterText(find.byType(TextField).first, prompt);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
      tester,
      () => find.byType(AgentWriteConfirmation).evaluate().isNotEmpty,
    );

    final runManager = container.read(aiChatRunManagerProvider);
    final conversationId = container.read(currentConversationIdProvider)!;
    final pendingRun = runManager.activeRunForConversation(conversationId);
    expect(pendingRun, isNotNull);
    expect(pendingRun!.status, AiChatRunStatus.awaitingConfirmation);
    expect(
      pendingRun.pendingAuthorization?.toolName,
      'record_transaction_from_text',
    );
    final runId = pendingRun.runId;
    expect(await database.select(database.transactions).get(), isEmpty);

    // 处于 awaitingConfirmation 时离开页面
    await tester.tap(find.byKey(const ValueKey('agent-chat-back')));
    await tester.pumpAndSettle();
    expect(find.byType(AIChatPage), findsNothing);

    // 停留等待确认不会超时自动入账
    await tester.pump(const Duration(seconds: 2));
    expect(
      runManager.activeRunForConversation(conversationId)?.status,
      AiChatRunStatus.awaitingConfirmation,
    );
    expect(
      runManager
          .activeRunForConversation(conversationId)
          ?.pendingAuthorization
          ?.toolName,
      'record_transaction_from_text',
    );
    expect(await database.select(database.transactions).get(), isEmpty);
    expect(engine.extractCalls, 0);

    // 重新打开 AI 对话页，确认卡片仍在且可批准一次
    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();

    expect(find.byType(AgentWriteConfirmation), findsOneWidget);
    expect(find.byKey(const ValueKey('agent-write-confirm')), findsOneWidget);
    expect(
      find.text(AppLocalizationsZh().aiChatRunWriteWaitNote),
      findsOneWidget,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('agent-write-confirm')),
    );
    await tester.tap(find.byKey(const ValueKey('agent-write-confirm')));
    final finished = await tester.runAsync(() => runManager.waitForRun(runId));
    await tester.pumpAndSettle();

    expect(finished?.status, AiChatRunStatus.completed);
    expect(find.byType(AgentWriteConfirmation), findsNothing);
    expect(find.byType(BillCardWidget), findsOneWidget);

    final txs = await database.select(database.transactions).get();
    expect(txs, hasLength(1));
    expect(txs.single.ledgerId, ledgerId);
    expect(txs.single.amount, closeTo(28, 0.001));
    expect(engine.extractCalls, 1);

    // 无法二次批准同一授权
    expect(
      runManager.resolveAuthorization(
        runId,
        AgentToolAuthorizationChoice.allowOnce,
        currentLedgerId: ledgerId,
      ),
      isFalse,
    );
    expect(await database.select(database.transactions).get(), hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('输入栏快捷切换打开「仅下一条消息」并应用单次覆盖，发送入队后恢复默认',
      (tester) async {
    final l = AppLocalizationsZh();
    const dsGrantKey = 'chat|deepseek|https://api.deepseek.com';
    SharedPreferences.setMockInitialValues({
      'ai_privacy_consent_version': 1,
      AiPrivacyConsentStore.sceneGrantsPrefsKey: jsonEncode({
        dsGrantKey: {
          'scene': 'chat',
          'providerId': 'deepseek',
          'endpoint': 'https://api.deepseek.com',
          'grantedAt': '2026-12-01T00:00:00.000Z',
        },
      }),
      'ai_capability_binding_v2': jsonEncode({
        'chatProviderId': 'deepseek',
        'chatModelId': 'deepseek-chat',
        'textProviderId': 'deepseek',
        'textModelId': 'deepseek-chat',
      }),
      'ai_providers_v2': jsonEncode([
        {
          'id': 'deepseek',
          'name': 'DeepSeek',
          'templateId': 'deepseek',
          'apiKey': 'offline-ds-key',
          'baseUrl': 'https://api.deepseek.com',
          'textModel': 'deepseek-chat',
          'savedModels': [
            {
              'id': 'deepseek-chat',
              'displayName': 'DeepSeek Chat',
              'capabilities': ['text', 'chatTools', 'thinking'],
              'thinkingControl': 'toggle',
              'verified': true,
            },
          ],
        },
        {
          'id': 'aliyun_bailian',
          'name': '阿里云百炼',
          'templateId': 'aliyun_bailian',
          'apiKey': 'offline-qwen-key',
          'baseUrl': 'https://dashscope.aliyuncs.com/compatible-mode/v1',
          'textModel': 'qwen-plus',
          'savedModels': [
            {
              'id': 'qwen-plus',
              'displayName': 'Qwen Plus',
              'capabilities': ['text', 'chatTools', 'thinking'],
              'thinkingControl': 'toggle',
              'verified': true,
            },
          ],
        },
      ]),
    });

    await repository.createLedger(name: '快捷切换');
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentTurn.finalText('已完成'));
      }
    });
    final container = createLifecycleContainer(model: model, configured: true);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithContainer(container, home: const AIChatPage()),
    );
    await tester.pumpAndSettle();

    final quickBar = find.byKey(const ValueKey('chat-composer-quick-bar'));
    final modelChip = find.byKey(const ValueKey('chat-quick-model-chip'));
    final thinkingChip = find.byKey(const ValueKey('chat-quick-thinking-chip'));
    expect(quickBar, findsOneWidget);
    expect(modelChip, findsOneWidget);
    expect(thinkingChip, findsOneWidget);
    expect(
      find.descendant(of: modelChip, matching: find.text('DeepSeek Chat')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: thinkingChip,
        matching: find.text(l.aiThinkingModelDefaultLabel),
      ),
      findsOneWidget,
    );

    // 1. 点击模型芯片选择一次性的其他模型（跨服务商需仅本次授权）
    await tester.tap(modelChip);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('scene-model-aliyun_bailian-qwen-plus')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('ai-scene-consent-agree')));
    await tester.pumpAndSettle();

    final runManager = container.read(aiChatRunManagerProvider);
    final conversationId = container.read(currentConversationIdProvider)!;
    expect(
      find.descendant(
        of: modelChip,
        matching: find.text('${l.aiChatOncePrefix}Qwen Plus'),
      ),
      findsOneWidget,
    );
    expect(
      runManager.nextOverrideFor(conversationId)?.selection.modelId,
      'qwen-plus',
    );
    // 默认聊天场景绑定保持不变
    expect(
      (await AIProviderManager.resolveSceneSelection(AICapabilityType.chat))
          ?.modelId,
      'deepseek-chat',
    );

    // 2. 点击思考芯片打开「仅下一条消息」面板，切换思考模式并应用
    await tester.tap(thinkingChip);
    await tester.pumpAndSettle();
    expect(find.text(l.aiChatOnceTitle), findsOneWidget);
    expect(find.text(l.aiChatOnceNote), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-once-pick-model')), findsOneWidget);

    await tester.tap(find.text(l.aiThinkingOn));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-once-apply')));
    await tester.pumpAndSettle();

    expect(find.text(l.aiChatOnceTitle), findsNothing);
    expect(
      find.descendant(
        of: modelChip,
        matching: find.text('${l.aiChatOncePrefix}Qwen Plus'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: thinkingChip,
        matching: find.text(l.aiThinkingActiveLabel),
      ),
      findsOneWidget,
    );
    expect(
      runManager.nextOverrideFor(conversationId)?.thinkingMode,
      AgentThinkingMode.on,
    );

    // 3. 发送消息入队后，一次性覆盖立即消耗并恢复默认
    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(tester, () => model.answeringRequest != null);

    expect(runManager.nextOverrideFor(conversationId), isNull);
    final activeRun = runManager.activeRunForConversation(conversationId);
    expect(activeRun, isNotNull);
    expect(activeRun!.isOneOff, isTrue);
    expect(activeRun.modelId, 'qwen-plus');
    expect(activeRun.thinkingMode, AgentThinkingMode.on);
    final runId = activeRun.runId;

    model.answer.complete(const core.AgentTurn.finalText('单次切换后的回答。'));
    await tester.runAsync(() => runManager.waitForRun(runId));
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: modelChip, matching: find.text('DeepSeek Chat')),
      findsOneWidget,
    );
    expect(find.textContaining(l.aiChatOncePrefix), findsNothing);
    expect(
      find.descendant(
        of: thinkingChip,
        matching: find.text(l.aiThinkingModelDefaultLabel),
      ),
      findsOneWidget,
    );
    final savedReply = (await (database.select(database.messages)
              ..where((m) =>
                  m.conversationId.equals(conversationId) &
                  m.role.equals('assistant')))
            .get())
        .single;
    final replyMeta = jsonDecode(savedReply.metadata!) as Map<String, dynamic>;
    expect(replyMeta['modelId'], 'qwen-plus');
    expect(replyMeta['thinkingMode'], 'on');
    expect(replyMeta['isOneOff'], isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('本机模型聊天场景渲染速度轻提示横幅并支持关闭', (tester) async {
    final l = AppLocalizationsZh();
    await repository.createLedger(name: '本机轻提示');
    final onDeviceSelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: AIServiceProviderConfig.onDevice('Qwen3.5 2B'),
      modelId: 'Qwen3.5 2B',
    );
    final container = createLifecycleContainer(
      configured: true,
      resolvedSelection: onDeviceSelection,
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithContainer(container, home: const AIChatPage()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('chat-speed-banner')), findsOneWidget);
    expect(find.text(l.aiChatSpeedBannerText), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-speed-banner-action')),
      findsOneWidget,
    );
    expect(find.text(l.aiChatSpeedBannerAction), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-speed-banner-dismiss')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('chat-speed-banner')), findsNothing);
    expect(find.text(l.aiChatSpeedBannerText), findsNothing);
    expect(
      find.byKey(const ValueKey('chat-composer-quick-bar')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('320px 窄屏深色 1.4x 字号下 AI 对话页及输入栏快捷切换无溢出',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await repository.createLedger(name: '窄屏验收');
    final convId = await repository.createConversation(
      ConversationsCompanion.insert(title: const Value('窄屏会话')),
    );
    await repository.createMessage(
      MessagesCompanion.insert(
        conversationId: convId,
        role: 'user',
        content: '帮我看看本月开销',
        messageType: 'text',
      ),
    );
    await repository.createMessage(
      MessagesCompanion.insert(
        conversationId: convId,
        role: 'assistant',
        content: '本月支出情况稳定，餐饮占比最高。',
        messageType: 'text',
      ),
    );

    // 1. 本机模型（同时展示速度提示横幅 + 快捷栏）
    final onDeviceSelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: AIServiceProviderConfig.onDevice('Qwen3.5 2B'),
      modelId: 'Qwen3.5 2B',
    );
    final localContainer = createLifecycleContainer(
      scale: 1.4,
      configured: true,
      resolvedSelection: onDeviceSelection,
    );
    addTearDown(localContainer.dispose);

    await tester.pumpWidget(
      wrapWithContainer(
        localContainer,
        home: const AIChatPage(),
        scale: 1.4,
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-speed-banner')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-composer-quick-bar')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    // 2. 长模型名 + 仅本次覆盖 + 思考强度（简中 / 繁中 / 英文）
    final longEffortProvider = AIServiceProviderConfig(
      id: 'deepseek',
      name: 'DeepSeek',
      templateId: 'deepseek',
      apiKey: 'offline-key',
      baseUrl: 'https://api.deepseek.com',
      textModel: 'deepseek-chat',
      savedModels: const [
        AIModelEntry(
          id: 'deepseek-chat',
          displayName: 'DeepSeek Chat Ultra Long Model Name',
          capabilities: {
            AIModelCapability.text,
            AIModelCapability.chatTools,
            AIModelCapability.thinking,
          },
          thinkingControl: AIModelThinkingControl.effortLevels,
          supportedEfforts: AIThinkingEffort.values,
          verified: true,
        ),
      ],
      createdAt: DateTime.utc(2026),
    );
    final cloudSelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: longEffortProvider,
      modelId: 'deepseek-chat',
      modelEntry: longEffortProvider.findSavedModel('deepseek-chat'),
    );

    // 2. 长模型名 + 仅本次覆盖（简中 / 繁中含思考强度；英文验证快速模式与面板）
    for (final (locale, mode) in const [
      (Locale('zh'), AgentThinkingMode.on),
      (
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        AgentThinkingMode.on,
      ),
      (Locale('en'), AgentThinkingMode.off),
    ]) {
      final cloudContainer = createLifecycleContainer(
        scale: 1.4,
        configured: true,
        resolvedSelection: cloudSelection,
      );
      addTearDown(cloudContainer.dispose);
      cloudContainer.read(aiChatRunManagerProvider).setNextOverride(
            convId,
            AiChatNextMessageOverride(
              selection: cloudSelection,
              thinkingMode: mode,
              thinkingEffort: AIThinkingEffort.max,
            ),
          );

      await tester.pumpWidget(
        wrapWithContainer(
          cloudContainer,
          home: const AIChatPage(),
          scale: 1.4,
          brightness: Brightness.dark,
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('chat-composer-quick-bar')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('chat-quick-model-chip')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('chat-quick-thinking-chip')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // 打开「仅下一条消息」面板同样无溢出
      await tester.tap(find.byKey(const ValueKey('chat-quick-thinking-chip')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '聊天页打开任务中心时进入遮挡态(detach)，期间完成标记未读并发提醒，点返回对话仅 pop 回到原聊天页不叠栈',
      (tester) async {
    await repository.createLedger(name: '遮挡态验收');
    final model = _StreamingQueryModel();
    addTearDown(() {
      if (!model.answer.isCompleted) {
        model.answer.complete(const core.AgentTurn.finalText('兜底完成'));
      }
    });
    final container = createLifecycleContainer(model: model);
    addTearDown(container.dispose);

    final routeObserver = container.read(aiChatRouteObserverProvider);
    final runManager = container.read(aiChatRunManagerProvider);
    final toasts = <AiChatBackgroundToastEvent>[];
    final toastSub = runManager.toastEvents.listen(toasts.add);
    addTearDown(toastSub.cancel);

    await tester.pumpWidget(
      wrapWithContainer(
        container,
        home: const _NavigatorChatShell(),
        navigatorObservers: [routeObserver],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();
    expect(find.byType(AIChatPage), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '本月支出多少？');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
      tester,
      () =>
          model.answeringRequest != null &&
          find
              .byKey(const ValueKey('chat-run-view-tasks'))
              .evaluate()
              .isNotEmpty,
    );

    final conversationId = container.read(currentConversationIdProvider)!;
    final activeRun = runManager.activeRunForConversation(conversationId)!;
    expect(runManager.isConversationAttached(conversationId), isTrue);

    // 从聊天页点击「查看任务」打开任务中心 -> 底层聊天页应 detach
    await tester.ensureVisible(find.byKey(const ValueKey('chat-run-view-tasks')));
    await tester.tap(find.byKey(const ValueKey('chat-run-view-tasks')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AiTaskCenterPage), findsOneWidget);
    expect(runManager.isConversationAttached(conversationId), isFalse);

    // 在任务中心停留期间任务完成 -> 必须标 unread 且发提醒 toast
    model.answer.complete(const core.AgentTurn.finalText('任务中心期间完成的回答。'));
    final done =
        await tester.runAsync(() => runManager.waitForRun(activeRun.runId));
    await tester.pumpAndSettle();

    expect(done?.status, AiChatRunStatus.completed);
    expect(done?.unread, isTrue);
    expect(runManager.summary.completedUnreadCount, 1);
    expect(
      toasts.any((e) =>
          e.runId == activeRun.runId && e.status == AiChatRunStatus.completed),
      isTrue,
    );

    // 切到「已处理」点击「查看回答」-> 仅 pop 回原聊天页，绝不叠推第二个 AIChatPage
    final l = AppLocalizationsZh();
    await tester.tap(find.text('${l.aiTaskTabDone} 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('chat-run-open-${activeRun.runId}')));
    await tester.pumpAndSettle();

    expect(find.byType(AiTaskCenterPage), findsNothing);
    expect(find.byType(AIChatPage), findsOneWidget);
    expect(runManager.isConversationAttached(conversationId), isTrue);
    expect(runManager.runById(activeRun.runId)?.unread, isFalse);
    expect(runManager.summary.completedUnreadCount, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      '任务中心遮挡期触发工具授权不越层弹窗，返回仅弹单层授权，外部停止自动关窗；跨账本失败重置后切回可重弹',
      (tester) async {
    final ledger1 = await repository.createLedger(name: '主账本');
    final ledger2 = await repository.createLedger(name: '次账本');
    final l = AppLocalizationsZh();

    // 场景 1：聊天页 -> 任务中心遮挡 -> 触发 save_explicit_memory 授权 -> 返回仅弹单层 -> 外部 stopRun 自动关窗
    final gate = Completer<void>();
    final memModel = _GatedMemoryToolModel(gate: gate);
    final container = createLifecycleContainer(model: memModel);
    addTearDown(container.dispose);

    final routeObserver = container.read(aiChatRouteObserverProvider);
    final runManager = container.read(aiChatRunManagerProvider);
    final toasts = <AiChatBackgroundToastEvent>[];
    final toastSub = runManager.toastEvents.listen(toasts.add);
    addTearDown(toastSub.cancel);

    await tester.pumpWidget(
      wrapWithContainer(
        container,
        home: const _NavigatorChatShell(),
        navigatorObservers: [routeObserver],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('open-ai-chat')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '请记住我每周五吃火锅');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
      tester,
      () => find
          .byKey(const ValueKey('chat-run-view-tasks'))
          .evaluate()
          .isNotEmpty,
    );

    final convId = container.read(currentConversationIdProvider)!;
    final runId = runManager.activeRunForConversation(convId)!.runId;

    // 打开任务中心遮挡聊天页
    await tester.ensureVisible(find.byKey(const ValueKey('chat-run-view-tasks')));
    await tester.tap(find.byKey(const ValueKey('chat-run-view-tasks')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AiTaskCenterPage), findsOneWidget);
    expect(runManager.isConversationAttached(convId), isFalse);

    // 释放门闸：任务进入 awaitingConfirmation（save_explicit_memory）
    gate.complete();
    await _pumpUntil(
      tester,
      () =>
          runManager.runById(runId)?.status ==
          AiChatRunStatus.awaitingConfirmation,
    );
    await tester.pump();

    // 在任务中心期间绝不越层弹出授权对话框，且发出待确认提醒
    expect(find.text(l.agentAuthorizationTitle), findsNothing);
    expect(
      toasts.any((e) =>
          e.runId == runId &&
          e.status == AiChatRunStatus.awaitingConfirmation),
      isTrue,
    );

    // 切到待确认并点「去确认」-> pop 回到既有聊天页，仅弹出一层授权弹窗
    await tester.tap(find.text('${l.aiTaskTabPending} 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('chat-run-open-$runId')));
    await tester.pumpAndSettle();

    expect(find.byType(AiTaskCenterPage), findsNothing);
    expect(find.byType(AIChatPage), findsOneWidget);
    expect(find.text(l.agentAuthorizationTitle), findsOneWidget);

    // 外部停止运行 -> 已打开的陈旧授权弹窗自动关闭，聊天页仍保持挂载
    unawaited(runManager.stopRun(runId));
    await _pumpUntil(
      tester,
      () =>
          runManager.runById(runId)?.status == AiChatRunStatus.stopped &&
          find.text(l.agentAuthorizationTitle).evaluate().isEmpty,
    );
    await tester.pumpAndSettle();

    expect(find.text(l.agentAuthorizationTitle), findsNothing);
    expect(find.byType(AIChatPage), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 场景 2：账本变化导致 resolveAuthorization 返回 false 后重置 _dialogAuthId，切回原账本能再次唤起弹窗
    final gate2 = Completer<void>()..complete();
    final memModel2 = _GatedMemoryToolModel(gate: gate2);
    final container2 = createLifecycleContainer(model: memModel2);
    addTearDown(container2.dispose);
    container2.read(currentLedgerIdProvider.notifier).state = ledger1;

    await tester.pumpWidget(
      wrapWithContainer(
        container2,
        home: const AIChatControls(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '请记住我喜欢喝美式');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await _pumpUntil(
      tester,
      () => find.text(l.agentAuthorizationTitle).evaluate().isNotEmpty,
    );
    expect(find.text(l.agentAuthorizationTitle), findsOneWidget);

    final runManager2 = container2.read(aiChatRunManagerProvider);
    final conv2 = container2.read(currentConversationIdProvider)!;
    final run2Id = runManager2.activeRunForConversation(conv2)!.runId;

    // 弹窗打开期间切换账本 -> 点击允许一次将因跨账本校验返回 false 并重置 _dialogAuthId
    container2.read(currentLedgerIdProvider.notifier).state = ledger2;
    await tester.pump();
    await tester.tap(find.text(l.agentAuthorizationAllowOnce));
    await tester.pumpAndSettle();

    // 在 ledger2 上不重复死循环弹窗，授权仍处于挂起状态
    expect(find.text(l.agentAuthorizationTitle), findsNothing);
    expect(
      runManager2.runById(run2Id)?.pendingAuthorization,
      isNotNull,
    );

    // 切回原账本 ledger1 -> 弹窗可再次唤起并成功批准
    container2.read(currentLedgerIdProvider.notifier).state = ledger1;
    await tester.pumpAndSettle();
    expect(find.text(l.agentAuthorizationTitle), findsOneWidget);

    await tester.tap(find.text(l.agentAuthorizationAllowOnce));
    final finished2 =
        await tester.runAsync(() => runManager2.waitForRun(run2Id));
    await tester.pumpAndSettle();
    expect(finished2?.status, AiChatRunStatus.completed);
    expect(find.text(l.agentAuthorizationTitle), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('本机模型实时运行头部在简中 / 繁中 / 英文下按语言渲染路由标签且剥离旧「本机 · 」前缀',
      (tester) async {
    final ledgerId = await repository.createLedger(name: '多语言本机头部');
    final convId = await repository.createConversation(
      ConversationsCompanion.insert(
        ledgerId: Value(ledgerId),
        title: const Value('本机会话'),
      ),
    );
    final onDeviceSelection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: AIServiceProviderConfig.onDevice('Qwen3.5 0.8B'),
      modelId: 'Qwen3.5 0.8B',
    );

    for (final (locale, expectedTag, expectNoSimplified) in [
      (const Locale('zh'), AppLocalizationsZh().aiRouteLocalTag, false),
      (
        const Locale('zh', 'TW'),
        AppLocalizationsZhTw().aiRouteLocalTag,
        true,
      ),
      (const Locale('en'), AppLocalizationsEn().aiRouteLocalTag, true),
    ]) {
      final model = _StreamingQueryModel();
      addTearDown(() {
        if (!model.answer.isCompleted) {
          model.answer.complete(const core.AgentTurn.finalText('ok'));
        }
      });
      final container = createLifecycleContainer(
        model: model,
        configured: true,
        resolvedSelection: onDeviceSelection,
      );
      addTearDown(container.dispose);

      // 预置一条带历史旧前缀「本机 · Qwen3.5 0.8B」的活跃或终态快照测试剥离兼容性
      await tester.pumpWidget(
        wrapWithContainer(
          container,
          home: AIChatPage(initialConversationId: convId),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '本月支出多少？');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await _pumpUntil(
        tester,
        () =>
            model.answeringRequest != null &&
            find.byKey(const ValueKey('agent-live-answer')).evaluate().isNotEmpty,
      );

      final liveHeader = find.byKey(const ValueKey('agent-live-answer'));
      expect(
        find.descendant(of: liveHeader, matching: find.text(expectedTag)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: liveHeader, matching: find.text('Qwen3.5 0.8B')),
        findsOneWidget,
      );
      if (expectNoSimplified) {
        expect(
          find.descendant(
            of: liveHeader,
            matching: find.textContaining('本机'),
          ),
          findsNothing,
        );
      }

      final active = container
          .read(aiChatRunManagerProvider)
          .activeRunForConversation(convId);
      if (active != null) {
        unawaited(
          container.read(aiChatRunManagerProvider).stopRun(active.runId),
        );
        await _pumpUntil(
          tester,
          () =>
              container
                  .read(aiChatRunManagerProvider)
                  .runById(active.runId)
                  ?.status ==
              AiChatRunStatus.stopped,
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    // 同时验证历史已落库的旧前缀「本机 · Qwen3.5 0.8B」在繁中/英文 live 气泡头部被剥离
    for (final (locale, expectedTag) in [
      (const Locale('zh', 'TW'), AppLocalizationsZhTw().aiRouteLocalTag),
      (const Locale('en'), AppLocalizationsEn().aiRouteLocalTag),
    ]) {
      final legacyConv = await repository.createConversation(
        ConversationsCompanion.insert(
          ledgerId: Value(ledgerId),
          title: const Value('Legacy local header'),
        ),
      );
      final now = DateTime.now();
      SharedPreferences.setMockInitialValues({
        'ai_privacy_consent_version': 1,
        AiChatRunManager.activeRunsPrefsKey: jsonEncode([
          AiChatRunRecord(
            runId: 'legacy-header-${locale.languageCode}',
            ledgerId: ledgerId,
            ledgerName: 'Default Ledger',
            conversationId: legacyConv,
            userPrompt: 'Check monthly summary',
            modelLabel: '本机 · Qwen3.5 0.8B',
            isOnDevice: true,
            status: AiChatRunStatus.stopped,
            startedAt: now,
            finishedAt: now,
          ).toSnapshotJson(),
        ]),
      });
      final legacyContainer = createLifecycleContainer(
        configured: true,
        resolvedSelection: onDeviceSelection,
      );
      addTearDown(legacyContainer.dispose);
      await legacyContainer
          .read(aiChatRunManagerProvider)
          .recoverInterruptedRuns();

      await tester.pumpWidget(
        wrapWithContainer(
          legacyContainer,
          home: AIChatPage(initialConversationId: legacyConv),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();

      final liveHeader = find.byKey(const ValueKey('agent-live-answer'));
      expect(liveHeader, findsOneWidget);
      expect(
        find.descendant(of: liveHeader, matching: find.text(expectedTag)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: liveHeader, matching: find.text('Qwen3.5 0.8B')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: liveHeader, matching: find.textContaining('本机')),
        findsNothing,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}

final class _NavigatorChatShell extends StatelessWidget {
  const _NavigatorChatShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          key: const ValueKey('open-ai-chat'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AIChatPage()),
          ),
          child: const Text('打开 AI 助手'),
        ),
      ),
    );
  }
}

final class _StubBookkeepingExtractionEngine implements AiExtractionEngine {
  _StubBookkeepingExtractionEngine({required this.bills});

  final List<BillInfo> bills;
  int extractCalls = 0;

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
  }) async {
    extractCalls++;
    return bills;
  }

  @override
  Future<String?> speechToText(File audio) async => null;
}

final class _StreamingQueryModel implements core.AgentModel {
  _StreamingQueryModel({this.metric});
  final String? metric;
  final answer = Completer<core.AgentTurn>();
  core.AgentRequest? answeringRequest;
  core.AgentRequest? continued;
  int overviews = 0;
  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest request) async {
    if (request.context.containsKey('frozenQueryResults')) {
      continued = request;
      return const core.AgentTurn.finalText('这次解读沿用回答时核对的账单。');
    }
    if (request.toolData.isEmpty) {
      overviews++;
      return core.AgentTurn.toolCalls([
        core.AgentToolCall(
            id: 'overview',
            name: 'get_period_overview',
            arguments: {
              'period': 'current_month',
              if (metric != null) 'answerMetric': metric
            }),
      ]);
    }
    answeringRequest = request;
    request.nativeStreamSink
        ?.call(const core.AgentNativeTextDelta('查询后的第一段文本'));
    return answer.future;
  }
}

final class _QueryModel implements core.AgentModel {
  final requests = <core.AgentRequest>[];
  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest request) async {
    requests.add(request);
    if (request.toolData.isNotEmpty) {
      return const core.AgentTurn.finalText('已查询');
    }
    return core.AgentTurn.toolCalls([
      core.AgentToolCall(
          id: 'read',
          name: request.text.contains('一级分类')
              ? 'get_category_breakdown'
              : 'get_period_overview',
          arguments: {
            'period': 'current_month',
            if (request.text.contains('一级分类')) 'categoryLevel': 'top'
          })
    ]);
  }
}

Future<void> _pumpUntil(WidgetTester tester, bool Function() ready) async {
  for (var attempt = 0; attempt < 100 && !ready(); attempt++) {
    await tester.pump(const Duration(milliseconds: 20));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
  }
  expect(ready(), isTrue, reason: 'Expected conversation state did not arrive');
}

final class _CapturingModel implements core.AgentModel {
  core.AgentRequest? request;
  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest value) async {
    request = value;
    return const core.AgentTurn.finalText('未执行查询');
  }
}

final class _BookingMessageModel implements core.AgentModel {
  _BookingMessageModel({this.withQuery = false});
  final bool withQuery;
  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest r) async =>
      r.toolData.isEmpty
          ? core.AgentTurn.toolCalls([
              if (withQuery)
                core.AgentToolCall(
                    id: 'overview',
                    name: 'get_period_overview',
                    arguments: {'period': 'current_month'}),
              core.AgentToolCall(
                  id: 'write',
                  name: 'record_transaction_from_text',
                  arguments: {'sourceText': r.text, 'receiptOnly': true})
            ])
          : core.AgentFinalTextTurn(withQuery ? '已查询本期收支' : '操作已结束');
}

final class _GatedMemoryToolModel implements core.AgentModel {
  _GatedMemoryToolModel({required this.gate});
  final Completer<void> gate;

  @override
  Future<core.AgentTurn> nextTurn(core.AgentRequest r) async {
    if (r.toolData.isEmpty) {
      await gate.future;
      return core.AgentTurn.toolCalls([
        core.AgentToolCall(
          id: 'mem-1',
          name: 'save_explicit_memory',
          arguments: const {'content': '每周五吃火锅'},
        ),
      ]);
    }
    return const core.AgentFinalTextTurn('已为你记住。');
  }
}
