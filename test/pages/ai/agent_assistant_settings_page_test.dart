import 'dart:convert';

import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/agent_activity_page.dart';
import 'package:beecount/pages/ai/agent_assistant_settings_page.dart';
import 'package:beecount/pages/ai/agent_memory_page.dart';
import 'package:beecount/pages/ai/agent_permissions_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/services/ai/chat_session_store.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  AIServiceProviderConfig deepSeekProvider({
    AIModelThinkingControl control = AIModelThinkingControl.toggle,
    List<AIThinkingEffort> efforts = const <AIThinkingEffort>[],
  }) =>
      AIServiceProviderConfig(
        id: 'deepseek',
        name: 'DeepSeek',
        apiKey: 'sk-test-deepseek',
        baseUrl: 'https://api.deepseek.com',
        templateId: 'deepseek',
        textModel: 'deepseek-chat',
        savedModels: [
          AIModelEntry(
            id: 'deepseek-chat',
            displayName: 'DeepSeek Chat',
            capabilities: const {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: control,
            supportedEfforts: efforts,
            verified: true,
          ),
          const AIModelEntry(
            id: 'deepseek-reasoner',
            displayName: 'DeepSeek Reasoner',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.fixedOn,
            verified: true,
          ),
        ],
        createdAt: DateTime(2026, 1, 1),
      );

  AIServiceProviderConfig bailianProvider() => AIServiceProviderConfig(
        id: 'aliyun_bailian',
        name: '阿里云百炼',
        apiKey: 'sk-test-qwen',
        baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
        templateId: 'aliyun_bailian',
        textModel: 'qwen-plus',
        savedModels: const [
          AIModelEntry(
            id: 'qwen-plus',
            displayName: 'Qwen Plus',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.toggle,
            verified: true,
          ),
          AIModelEntry(
            id: 'qwen-plain',
            displayName: 'Qwen Plain',
            capabilities: {AIModelCapability.text},
            thinkingControl: AIModelThinkingControl.unsupported,
            verified: true,
          ),
        ],
        createdAt: DateTime(2026, 1, 1),
      );

  Future<void> pumpSettingsPage(
    WidgetTester tester, {
    required _InMemoryExecutionSettingsStore store,
    ResolvedAIModelSelection? selection,
    bool overrideSelection = true,
    int? ledgerId = 1,
    List<Override> extraOverrides = const [],
    NavigatorObserver? observer,
    Locale locale = const Locale('zh'),
    Brightness brightness = Brightness.light,
    Size? surfaceSize,
    double textScale = 1.0,
  }) async {
    if (surfaceSize != null) {
      tester.view.physicalSize = surfaceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          agentExecutionSettingsStoreProvider.overrideWithValue(store),
          if (overrideSelection)
            aiResolvedSceneSelectionProvider(AICapabilityType.chat)
                .overrideWith((ref) async => selection),
          ...extraOverrides,
        ],
        child: MaterialApp(
          theme: beeTheme(brightness: brightness),
          navigatorObservers: [if (observer != null) observer],
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: ledgerId == null
              ? const AgentAssistantSettingsPage()
              : AgentAssistantSettingsPage(ledgerId: ledgerId),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollAndTap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('updates the locally stored Agent execution depth',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      maximumModelTurns: AgentExecutionSettings.standardTurns,
    );
    final ds = deepSeekProvider();

    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-chat',
        modelEntry: ds.findSavedModel('deepseek-chat'),
      ),
    );

    expect(find.text('聊天设置'), findsOneWidget);
    expect(find.text('权限'), findsOneWidget);
    expect(find.text('本地记忆'), findsOneWidget);
    expect(find.text('最近活动'), findsOneWidget);

    await scrollAndTap(tester, find.byKey(const Key('chat-settings-execution-depth')));
    await tester.tap(find.text('深入'));
    await tester.pumpAndSettle();

    expect(store.maximumModelTurns, 6);
    expect(find.text('最多 6 个模型回合'), findsOneWidget);

    // Switch to automatic mode as well.
    await scrollAndTap(tester, find.byKey(const Key('chat-settings-execution-depth')));
    await tester.tap(
      find.descendant(of: find.byType(BeeSheet), matching: find.text('自动')),
    );
    await tester.pumpAndSettle();

    expect(store.maximumModelTurns, isNull);
    expect(find.text('随问题调整，综合复盘最多 8 轮'), findsOneWidget);
  });

  testWidgets(
      'omitted ledgerId falls back to currentLedgerIdProvider for sub-pages',
      (tester) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final store = _InMemoryExecutionSettingsStore();
    final observer = _RecordingNavigatorObserver();

    await pumpSettingsPage(
      tester,
      store: store,
      selection: null,
      ledgerId: null,
      observer: observer,
      extraOverrides: [
        databaseProvider.overrideWithValue(db),
        currentLedgerIdProvider.overrideWith((ref) => 42),
      ],
    );

    await scrollAndTap(tester, find.text('本地记忆'));
    expect(find.byType(AgentMemoryPage), findsOneWidget);
    expect(
      tester.widget<AgentMemoryPage>(find.byType(AgentMemoryPage)).ledgerId,
      42,
    );
    Navigator.of(tester.element(find.byType(AgentMemoryPage))).pop();
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('最近活动'));
    expect(find.byType(AgentActivityPage), findsOneWidget);
    expect(
      tester.widget<AgentActivityPage>(find.byType(AgentActivityPage)).ledgerId,
      42,
    );
    Navigator.of(tester.element(find.byType(AgentActivityPage))).pop();
    await tester.pumpAndSettle();

    await scrollAndTap(tester, find.text('权限'));
    expect(find.byType(AgentPermissionsPage), findsOneWidget);
    expect(observer.lastRoute, isA<MaterialPageRoute<dynamic>>());
  });

  testWidgets('displays cloud, plain-chat, and on-device default model metadata',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore();
    final ds = deepSeekProvider();

    // Cloud with ledger tools
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-chat',
        modelEntry: ds.findSavedModel('deepseek-chat'),
      ),
    );
    expect(find.text('默认聊天模型'), findsOneWidget);
    expect(find.text('DeepSeek Chat'), findsOneWidget);
    expect(find.text('DeepSeek · 可调用账本工具'), findsOneWidget);
    expect(find.text('云端'), findsOneWidget);

    // Cloud plain chat only
    final bailian = bailianProvider();
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: bailian,
        modelId: 'qwen-plain',
        modelEntry: bailian.findSavedModel('qwen-plain'),
      ),
    );
    expect(find.text('Qwen Plain'), findsOneWidget);
    expect(find.text('阿里云百炼 · 仅支持普通对话'), findsOneWidget);

    // On-device
    final onDevice = AIServiceProviderConfig.onDevice('Qwen3.5 2B');
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: onDevice,
        modelId: 'Qwen3.5 2B',
        modelEntry: onDevice.findSavedModel('Qwen3.5 2B'),
      ),
    );
    expect(find.text('Qwen3.5 2B'), findsOneWidget);
    expect(find.text('本机处理，响应可能较慢'), findsOneWidget);
    expect(find.text('本机'), findsOneWidget);
  });

  testWidgets(
      'switching chat model across cloud providers records history boundary and switches followModel to off',
      (tester) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final ds = deepSeekProvider(control: AIModelThinkingControl.unsupported);
    final bailian = bailianProvider();
    SharedPreferences.setMockInitialValues({
      'ai_chat_route_migrated_v1': true,
      'ai_providers_v2': jsonEncode([ds.toJson(), bailian.toJson()]),
      'ai_capability_binding_v2': jsonEncode(
        const AICapabilityBinding(
          chatProviderId: 'deepseek',
          chatModelId: 'deepseek-chat',
          textProviderId: 'deepseek',
          visionProviderId: 'deepseek',
          speechProviderId: 'deepseek',
        ).toJson(),
      ),
    });

    final sessionStore = ChatSessionStore(db);
    final convId = await sessionStore.open(1);
    final latestMsgId = await db.into(db.messages).insert(
          MessagesCompanion.insert(
            conversationId: convId,
            role: 'user',
            content: '这个月花了多少？',
            messageType: 'text',
          ),
        );

    final store = _InMemoryExecutionSettingsStore(
      thinkingMode: AgentThinkingMode.followModel,
    );

    await pumpSettingsPage(
      tester,
      store: store,
      overrideSelection: false,
      extraOverrides: [
        databaseProvider.overrideWithValue(db),
        currentConversationIdProvider.overrideWith((ref) => convId),
      ],
    );

    expect(find.text('DeepSeek Chat'), findsOneWidget);

    // Open scene model picker
    await scrollAndTap(tester, find.byKey(const Key('chat-settings-default-model')));
    expect(find.byType(BeeSheet), findsOneWidget);

    // Pick Qwen Plus on Aliyun Bailian (cross-provider cloud switch)
    await tester.tap(
      find.byKey(const ValueKey('scene-model-aliyun_bailian-qwen-plus')),
    );
    await tester.pumpAndSettle();

    // Consent sheet appears with "带入已有对话" defaulting to OFF.
    expect(find.byKey(const ValueKey('ai-consent-include-history')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-scene-consent-agree')));
    await tester.pumpAndSettle();

    // Binding persisted to qwen-plus
    final resolved =
        await AIProviderManager.resolveSceneSelection(AICapabilityType.chat);
    expect(resolved?.provider.id, 'aliyun_bailian');
    expect(resolved?.modelId, 'qwen-plus');

    // Thinking mode gently switched from followModel -> off
    expect(store.thinkingMode, AgentThinkingMode.off);

    // History boundary recorded at latestMsgId
    final savedBoundary = await ChatSessionStore.readHistoryBoundary(convId);
    expect(savedBoundary, latestMsgId);

    // Wait for toast timer so no pending timers remain.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
      'persists thinking mode off / followModel / on and handles toggle vs effortLevels vs unsupported vs fixedOn',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      thinkingMode: AgentThinkingMode.followModel,
      thinkingEffort: AIThinkingEffort.high,
    );

    // 1. Toggle-only model: no effort row even when mode == on
    final toggleProvider = deepSeekProvider(
      control: AIModelThinkingControl.toggle,
    );
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: toggleProvider,
        modelId: 'deepseek-chat',
        modelEntry: toggleProvider.findSavedModel('deepseek-chat'),
      ),
    );

    expect(find.byKey(const Key('chat-settings-thinking-effort')), findsNothing);
    expect(find.text('跟随模型'), findsOneWidget);

    await scrollAndTap(tester, find.byKey(const Key('chat-settings-thinking-mode')));
    expect(find.byKey(const Key('thinking-mode-segmented')), findsOneWidget);
    expect(find.byKey(const Key('thinking-effort-segmented')), findsNothing);

    // Switch to off
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-mode-segmented')),
        matching: find.text('关闭'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.thinkingMode, AgentThinkingMode.off);

    // Switch to on (still no effort selector because control == toggle)
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-mode-segmented')),
        matching: find.text('开启'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.thinkingMode, AgentThinkingMode.on);
    expect(find.byKey(const Key('thinking-effort-segmented')), findsNothing);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('复杂问题可能需要更多时间'), findsOneWidget);
    expect(find.byKey(const Key('chat-settings-thinking-effort')), findsNothing);

    // 2. effortLevels model: effort row appears ONLY when mode == on
    store.thinkingMode = AgentThinkingMode.off;
    final effortProvider = deepSeekProvider(
      control: AIModelThinkingControl.effortLevels,
      efforts: AIThinkingEffort.values,
    );
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: effortProvider,
        modelId: 'deepseek-chat',
        modelEntry: effortProvider.findSavedModel('deepseek-chat'),
      ),
    );
    expect(find.text('日常查账优先响应速度'), findsOneWidget);
    expect(find.byKey(const Key('chat-settings-thinking-effort')), findsNothing);

    await scrollAndTap(tester, find.byKey(const Key('chat-settings-thinking-mode')));
    expect(find.byKey(const Key('thinking-effort-segmented')), findsNothing);

    // Enable thinking -> effort selector appears immediately
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-mode-segmented')),
        matching: find.text('开启'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.thinkingMode, AgentThinkingMode.on);
    expect(find.byKey(const Key('thinking-effort-segmented')), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-effort-segmented')),
        matching: find.text('最高'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.thinkingEffort, AIThinkingEffort.max);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('chat-settings-thinking-effort')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('chat-settings-thinking-effort')),
        matching: find.text('最高'),
      ),
      findsOneWidget,
    );

    // Tap effort row to change to 低
    await scrollAndTap(tester, find.byKey(const Key('chat-settings-thinking-effort')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-effort-segmented')),
        matching: find.text('低'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.thinkingEffort, AIThinkingEffort.low);

    // Turn thinking off -> effort row disappears
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('thinking-mode-segmented')),
        matching: find.text('关闭'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat-settings-thinking-effort')), findsNothing);

    // 3. Unsupported model: info sheet only, zero writes
    final unsupportedWritesBefore = store.thinkingWrites;
    final bailian = bailianProvider();
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: bailian,
        modelId: 'qwen-plain',
        modelEntry: bailian.findSavedModel('qwen-plain'),
      ),
    );
    expect(find.text('此模型暂不支持调节'), findsOneWidget);
    expect(find.text('不可调'), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('chat-settings-thinking-mode')));
    expect(find.byType(BeeSheet), findsOneWidget);
    expect(find.byKey(const Key('thinking-mode-segmented')), findsNothing);
    expect(store.thinkingWrites, unsupportedWritesBefore);
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();

    // 4. FixedOn model: shows active label + info sheet only, zero writes
    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: toggleProvider,
        modelId: 'deepseek-reasoner',
        modelEntry: toggleProvider.findSavedModel('deepseek-reasoner'),
      ),
    );
    expect(find.text('此模型固定开启思考，无法关闭'), findsOneWidget);
    expect(find.text('思考'), findsOneWidget);
    await scrollAndTap(tester, find.byKey(const Key('chat-settings-thinking-mode')));
    expect(find.byType(BeeSheet), findsOneWidget);
    expect(find.byKey(const Key('thinking-mode-segmented')), findsNothing);
    expect(store.thinkingWrites, unsupportedWritesBefore);
    await tester.tap(find.text('知道了'));
    await tester.pumpAndSettle();
  });

  testWidgets('persists bookkeeping thinking mode changes', (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      bookkeepingThinkingMode: AgentThinkingMode.off,
    );
    final ds = deepSeekProvider();

    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-chat',
        modelEntry: ds.findSavedModel('deepseek-chat'),
      ),
    );

    await scrollAndTap(
      tester,
      find.byKey(const Key('chat-settings-bookkeeping-thinking')),
    );
    expect(
      find.byKey(const Key('bookkeeping-thinking-segmented')),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('bookkeeping-thinking-segmented')),
        matching: find.text('开启'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.bookkeepingThinkingMode, AgentThinkingMode.on);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('bookkeeping-thinking-segmented')),
        matching: find.text('跟随模型'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.bookkeepingThinkingMode, AgentThinkingMode.followModel);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('chat-settings-bookkeeping-thinking')),
        matching: find.text('跟随模型'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('persists history context window mode selections',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      contextWindowMode: AgentContextWindowMode.auto,
    );
    final ds = deepSeekProvider();

    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-chat',
        modelEntry: ds.findSavedModel('deepseek-chat'),
      ),
    );

    for (final item in const [
      (AgentContextWindowMode.onlyCurrent, '仅本条'),
      (AgentContextWindowMode.last3Turns, '最近 3 轮'),
      (AgentContextWindowMode.last6Turns, '最近 6 轮'),
      (AgentContextWindowMode.auto, '自动'),
    ]) {
      await scrollAndTap(
        tester,
        find.byKey(const Key('chat-settings-context-window')),
      );
      expect(
        find.text('仅控制对话历史，不删除本地消息。自动模式会压缩较长的历史。'),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(ValueKey('context-window-option-${item.$1.name}')),
      );
      await tester.pumpAndSettle();

      expect(store.contextWindowMode, item.$1);
      expect(
        find.descendant(
          of: find.byKey(const Key('chat-settings-context-window')),
          matching: find.text(item.$2),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('persists generation options (stream, max tokens, timeout)',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      generationOptions: const AgentGenerationOptions(),
    );
    final ds = deepSeekProvider();

    await pumpSettingsPage(
      tester,
      store: store,
      selection: ResolvedAIModelSelection(
        scene: AICapabilityType.chat,
        provider: ds,
        modelId: 'deepseek-chat',
        modelEntry: ds.findSavedModel('deepseek-chat'),
      ),
    );

    await scrollAndTap(
      tester,
      find.byKey(const Key('chat-settings-generation-options')),
    );
    expect(find.text('只影响之后的聊天回复。模型不支持的参数会自动隐藏。'), findsOneWidget);
    expect(
      find.text('长时间思考和本机推理更适合自动超时。设置过短可能使回答中断。'),
      findsOneWidget,
    );

    // Toggle stream off
    await tester.tap(find.byKey(const Key('gen-options-stream-toggle')));
    await tester.pumpAndSettle();
    expect(store.generationOptions.streamEnabled, isFalse);

    // Select max output tokens 1,024
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('gen-options-max-tokens')),
        matching: find.text('1,024'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.generationOptions.maxOutputTokens, 1024);

    // Select timeout 60 秒
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('gen-options-timeout')),
        matching: find.text('60 秒'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.generationOptions.responseTimeoutSeconds, 60);

    // Reset max tokens and timeout back to Auto (null)
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('gen-options-max-tokens')),
        matching: find.text('自动'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.generationOptions.maxOutputTokens, isNull);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('gen-options-timeout')),
        matching: find.text('自动'),
      ),
    );
    await tester.pumpAndSettle();
    expect(store.generationOptions.responseTimeoutSeconds, isNull);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'renders responsively at 320px dark 1.4x with zero overflow in zh and en',
      (tester) async {
    final store = _InMemoryExecutionSettingsStore(
      thinkingMode: AgentThinkingMode.on,
      thinkingEffort: AIThinkingEffort.max,
      bookkeepingThinkingMode: AgentThinkingMode.followModel,
      contextWindowMode: AgentContextWindowMode.last6Turns,
      generationOptions: const AgentGenerationOptions(
        streamEnabled: true,
        maxOutputTokens: 2048,
        responseTimeoutSeconds: 120,
      ),
    );
    final effortProvider = deepSeekProvider(
      control: AIModelThinkingControl.effortLevels,
      efforts: AIThinkingEffort.values,
    );
    final selection = ResolvedAIModelSelection(
      scene: AICapabilityType.chat,
      provider: effortProvider,
      modelId: 'deepseek-chat',
      modelEntry: effortProvider.findSavedModel('deepseek-chat'),
    );

    for (final locale in const [Locale('zh'), Locale('en')]) {
      await pumpSettingsPage(
        tester,
        store: store,
        selection: selection,
        locale: locale,
        brightness: Brightness.dark,
        surfaceSize: const Size(320, 568),
        textScale: 1.4,
      );
      expect(tester.takeException(), isNull);

      // Open thinking sheet (with effort visible) at 320px dark 1.4x
      await scrollAndTap(
        tester,
        find.byKey(const Key('chat-settings-thinking-mode')),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      // Open context window sheet at 320px dark 1.4x
      await scrollAndTap(
        tester,
        find.byKey(const Key('chat-settings-context-window')),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      // Open generation options sheet at 320px dark 1.4x
      await scrollAndTap(
        tester,
        find.byKey(const Key('chat-settings-generation-options')),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      // Scroll down to footer note and verify zero overflow
      await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}

final class _RecordingNavigatorObserver extends NavigatorObserver {
  Route<dynamic>? lastRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    lastRoute = route;
  }
}

final class _InMemoryExecutionSettingsStore
    implements AgentExecutionSettingsStore {
  _InMemoryExecutionSettingsStore({
    this.maximumModelTurns,
    this.thinkingMode = AgentThinkingMode.followModel,
    this.thinkingEffort = AIThinkingEffort.high,
    this.bookkeepingThinkingMode = AgentThinkingMode.off,
    this.contextWindowMode = AgentContextWindowMode.auto,
    this.generationOptions = const AgentGenerationOptions(),
  });

  int? maximumModelTurns;
  AgentThinkingMode thinkingMode;
  AIThinkingEffort thinkingEffort;
  AgentThinkingMode bookkeepingThinkingMode;
  AgentContextWindowMode contextWindowMode;
  AgentGenerationOptions generationOptions;
  int thinkingWrites = 0;

  @override
  Future<AgentExecutionSettings> read() async => AgentExecutionSettings(
        maximumModelTurns: maximumModelTurns,
        thinkingMode: thinkingMode,
        thinkingEffort: thinkingEffort,
        bookkeepingThinkingMode: bookkeepingThinkingMode,
        contextWindowMode: contextWindowMode,
        generationOptions: generationOptions,
      );

  @override
  Future<void> setMaximumModelTurns(int value) async {
    if (value == AgentExecutionSettings.automaticChoice) {
      maximumModelTurns = null;
      return;
    }
    maximumModelTurns =
        AgentExecutionSettings(maximumModelTurns: value).maximumModelTurns;
  }

  @override
  Future<void> setThinkingMode(AgentThinkingMode mode) async {
    thinkingWrites++;
    thinkingMode = mode;
  }

  @override
  Future<void> setThinkingEffort(AIThinkingEffort effort) async {
    thinkingWrites++;
    thinkingEffort = effort;
  }

  @override
  Future<void> setBookkeepingThinkingMode(AgentThinkingMode mode) async {
    bookkeepingThinkingMode = mode;
  }

  @override
  Future<void> setContextWindowMode(AgentContextWindowMode mode) async {
    contextWindowMode = mode;
  }

  @override
  Future<void> setGenerationOptions(AgentGenerationOptions options) async {
    generationOptions = options;
  }
}
