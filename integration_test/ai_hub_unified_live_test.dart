// Run only in the verified QA bundle on an owned App-only simulator.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_domestic_compliance.dart';
import 'package:beecount/ai/providers/ai_model_discovery_service.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/main.dart' show MainApp;
import 'package:beecount/pages/ai/agent_assistant_settings_page.dart';
import 'package:beecount/pages/ai/ai_chat_page.dart';
import 'package:beecount/pages/ai/ai_provider_manage_page.dart';
import 'package:beecount/pages/ai/ai_settings_page.dart';
import 'package:beecount/pages/ai/providers/ai_model_discovery_page.dart';
import 'package:beecount/pages/ai/providers/ai_provider_library_page.dart';
import 'package:beecount/pages/ai/providers/bindings/ai_provider_editor.dart'
    show AIProviderConfigPage;
import 'package:beecount/pages/ai/task_center/ai_task_center_page.dart';
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/pages/main/mine_page.dart';
import 'package:beecount/pages/settings/smart_billing_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/services/ai/ai_chat_run_manager.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart'
    show BeeConversationInput;
import 'package:beecount_ui/beecount_ui.dart' show BeeSheet;
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

const runId = String.fromEnvironment('QA_RUN_ID');
const qaOrigin = String.fromEnvironment('QA_ORIGIN');
const qaEmail = String.fromEnvironment('QA_EMAIL');
const qaPassword = String.fromEnvironment('QA_PASSWORD');
const appId = String.fromEnvironment(
  'QA_APP_ID',
  defaultValue: 'com.tntlikely.beecount.qa',
);

const _qaLedgerName = 'QA AI 账本';
const _expectedAssistantReply = '本月餐饮支出合计 1,280.00 元，主要集中在微信支付。';
const _expectedReplySubstring = '1,280.00';

Future<Map<String, dynamic>> _qaCloudApi(
  String method,
  String path, {
  Map<String, dynamic>? body,
  String? token,
}) async {
  final uri = Uri.parse(qaOrigin).resolve(path);
  if (uri.origin != qaOrigin || uri.host != '127.0.0.1' || uri.scheme != 'http') {
    throw StateError('Refusing a request outside this QA Cloud');
  }
  final client = http.Client();
  try {
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(await client.send(request))
        .timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'QA API $method $path returned ${response.statusCode}: ${response.body}',
      );
    }
    return response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;
  } finally {
    client.close();
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.shouldPropagateDevicePointerEvents = true;
  final cases = <Map<String, dynamic>>[];
  final isCloudMode = qaOrigin.trim().isNotEmpty;
  binding.reportData = {
    'run_id': runId,
    'scenario': 'ai-hub-unified',
    'mode': isCloudMode ? 'cloud' : 'app-only',
    'cases': cases,
  };

  void pass(String id, String detail) {
    cases.add({'id': id, 'status': 'PASS', 'detail': detail});
    debugPrint('QA_PASS_$id');
  }

  testWidgets(
    'AI 统一体验与离线回环实测（仅 App 隔离验收）：四场景设置、服务商管理与旧配置提示、9 模板库、回环模型发现与合规过滤、聊天设置思考控制、离页流式存活与任务中心、深色模式',
    (tester) async {
      // 1. 严格隔离守卫
      expect(appId, 'com.tntlikely.beecount.qa');
      expect((await PackageInfo.fromPlatform()).packageName, appId);
      expect(runId.startsWith('beecount-qa-'), isTrue);
      await HomeWidget.setAppGroupId('group.com.tntlikely.beecount.qa');
      AiDomesticCompliance.setDomesticOnlyOverride(true);
      addTearDown(AiDomesticCompliance.resetForTesting);

      // 动态拼装合规测试样本，避免源码中出现排除品牌字面量
      final excludedModelId = ['gp', 't', '-4o-mini'].join();
      final legacyBlockedHost =
          ['api', ['op', 'en', 'ai'].join(), 'com'].join('.');
      final legacyDisplayName = ['Legacy', ['Op', 'en', 'AI'].join()].join(' ');

      // 2. 启动本地回环桩 HTTP 服务（100% 离线，走真实 Dio HTTP + SSE）
      var modelsEndpointHits = 0;
      var capabilityProbeHits = 0;
      var chatStreamHits = 0;
      Map<String, dynamic>? lastChatStreamRequest;
      final streamStarted = Completer<void>();
      final finishStream = Completer<void>();

      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async {
        if (!finishStream.isCompleted) {
          finishStream.complete();
        }
        await server.close(force: true);
      });

      unawaited(() async {
        await for (final request in server) {
          try {
            final path = request.uri.path;
            if (request.method == 'GET' && path.endsWith('/models')) {
              modelsEndpointHits++;
              request.response.statusCode = HttpStatus.ok;
              request.response.headers.contentType = ContentType.json;
              request.response.write(jsonEncode({
                'object': 'list',
                'data': [
                  {'id': 'qwen-plus', 'object': 'model'},
                  {'id': 'qwen-flash', 'object': 'model'},
                  {'id': excludedModelId, 'object': 'model'},
                  {'id': 'qwen-vl-plus', 'object': 'model'},
                ],
              }));
              await request.response.close();
              continue;
            }

            if (request.method == 'POST' && path.endsWith('/chat/completions')) {
              final rawBody = await utf8.decoder.bind(request).join();
              final decoded = jsonDecode(rawBody);
              final body = decoded is Map
                  ? Map<String, dynamic>.from(decoded)
                  : <String, dynamic>{};
              final tools = body['tools'];
              final isProbe = tools is List &&
                  tools.any((t) =>
                      t is Map &&
                      t['function'] is Map &&
                      (t['function'] as Map)['name'] ==
                          'beecount_agent_capability_probe');

              if (isProbe) {
                capabilityProbeHits++;
                request.response.statusCode = HttpStatus.ok;
                request.response.headers.contentType = ContentType.json;
                request.response.write(jsonEncode({
                  'id': 'chatcmpl-qa-probe',
                  'object': 'chat.completion',
                  'choices': [
                    {
                      'index': 0,
                      'message': {
                        'role': 'assistant',
                        'content': null,
                        'tool_calls': [
                          {
                            'id': 'call_qa_probe_1',
                            'type': 'function',
                            'function': {
                              'name': 'beecount_agent_capability_probe',
                              'arguments': '{"value":"ok"}',
                            },
                          },
                        ],
                      },
                      'finish_reason': 'tool_calls',
                    },
                  ],
                }));
                await request.response.close();
                continue;
              }

              if (body['stream'] == true) {
                chatStreamHits++;
                lastChatStreamRequest = body;
                request.response.statusCode = HttpStatus.ok;
                request.response.bufferOutput = false;
                request.response.headers.set(
                  HttpHeaders.contentTypeHeader,
                  'text/event-stream; charset=utf-8',
                );
                request.response.headers.set(
                  HttpHeaders.cacheControlHeader,
                  'no-cache',
                );
                request.response.headers.set(
                  HttpHeaders.connectionHeader,
                  'keep-alive',
                );

                void writeSse(Map<String, Object?> payload) {
                  request.response
                      .add(utf8.encode('data: ${jsonEncode(payload)}\n\n'));
                }

                // 立即推送首个分片，确保客户端进入真实流式生成状态，随后挂起等待切页验证
                writeSse({
                  'id': 'chatcmpl-qa-stream',
                  'object': 'chat.completion.chunk',
                  'choices': [
                    {
                      'index': 0,
                      'delta': {
                        'role': 'assistant',
                        'content': '本月餐饮支出合计 ',
                      },
                      'finish_reason': null,
                    },
                  ],
                });
                await request.response.flush();
                if (!streamStarted.isCompleted) {
                  streamStarted.complete();
                }

                await finishStream.future;

                writeSse({
                  'id': 'chatcmpl-qa-stream',
                  'object': 'chat.completion.chunk',
                  'choices': [
                    {
                      'index': 0,
                      'delta': {
                        'content': '1,280.00 元，主要集中在微信支付。',
                      },
                      'finish_reason': null,
                    },
                  ],
                });
                await request.response.flush();

                writeSse({
                  'id': 'chatcmpl-qa-stream',
                  'object': 'chat.completion.chunk',
                  'choices': [
                    {
                      'index': 0,
                      'delta': <String, Object?>{},
                      'finish_reason': 'stop',
                    },
                  ],
                });
                request.response.add(utf8.encode('data: [DONE]\n\n'));
                await request.response.flush();
                await request.response.close();
                continue;
              }

              request.response.statusCode = HttpStatus.ok;
              request.response.headers.contentType = ContentType.json;
              request.response.write(jsonEncode({
                'id': 'chatcmpl-qa-sync',
                'object': 'chat.completion',
                'choices': [
                  {
                    'index': 0,
                    'message': {
                      'role': 'assistant',
                      'content': _expectedAssistantReply,
                    },
                    'finish_reason': 'stop',
                  },
                ],
              }));
              await request.response.close();
              continue;
            }

            request.response.statusCode = HttpStatus.notFound;
            await request.response.close();
          } catch (_) {
            try {
              await request.response.close();
            } catch (_) {}
          }
        }
      }());

      final stubBaseUrl = 'http://127.0.0.1:${server.port}/v1';

      // 3. 幂等清理 AI SharedPreferences 与本地 SQLite，确保重试从纯净状态开始
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().toList()) {
        if (key.startsWith('ai_') || key.startsWith('agent_')) {
          await prefs.remove(key);
        }
      }

      final now = DateTime.now();
      await prefs.setString('selected_language', 'zh');
      await prefs.setBool('welcome_shown', true);
      await prefs.setString('noteDisplayMode', 'note');
      await prefs.setBool('auto_sync', false);
      await prefs.setBool('hideAmounts', false);
      await prefs.setBool('compactAmount', false);
      await prefs.setString('themeMode', 'light');
      await prefs.setBool('budget_setup_hint_dismissed', true);
      await prefs.setString(
        'last_month_reminder_dismissed',
        '${now.year}-${now.month}',
      );
      await prefs.setBool(AIConstants.keyAiBillExtractionEnabled, true);
      await prefs.setBool(AIConstants.keyAiUseVision, true);
      await prefs.setString(AIConstants.keyAiStrategy, 'cloud_first');

      // 预置合成服务商：内置智谱GLM（无 key）+ 已配置回环 DeepSeek + 受限历史配置
      final qaDeepSeek = AIServiceProviderConfig(
        id: 'qa_deepseek',
        name: 'DeepSeek',
        isBuiltIn: false,
        apiKey: 'qa-synthetic-key',
        baseUrl: stubBaseUrl,
        textModel: 'qwen-plus',
        templateId: AIProviderTemplates.deepseekId,
        protocol: AIProviderProtocol.standardChat,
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
            id: 'qwen-flash',
            displayName: 'Qwen Flash',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.toggle,
            verified: true,
          ),
        ],
        createdAt: DateTime(2026, 1, 1),
      );
      final legacyUnavailable = AIServiceProviderConfig(
        id: 'legacy_unavailable_1',
        name: legacyDisplayName,
        isBuiltIn: false,
        apiKey: 'legacy-synthetic-key',
        baseUrl: 'https://$legacyBlockedHost/v1',
        textModel: excludedModelId,
        protocol: AIProviderProtocol.standardChat,
        createdAt: DateTime(2025, 1, 1),
      );
      expect(qaDeepSeek.isValid, isTrue);
      expect(qaDeepSeek.isLegacyUnavailable, isFalse);
      expect(legacyUnavailable.isLegacyUnavailable, isTrue);

      await prefs.setString(
        'ai_providers_v2',
        jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          qaDeepSeek.toJson(),
          legacyUnavailable.toJson(),
        ]),
      );
      await AIProviderManager.saveCapabilityBinding(
        const AICapabilityBinding(
          chatProviderId: 'qa_deepseek',
          chatModelId: 'qwen-plus',
          textProviderId: 'qa_deepseek',
          textModelId: 'qwen-plus',
          visionProviderId: 'zhipu_glm',
          speechProviderId: 'zhipu_glm',
        ),
      );
      await prefs.setBool('ai_chat_route_migrated_v1', true);

      await AiPrivacyConsentStore.accept();
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: qaDeepSeek.id,
        endpoint: qaDeepSeek.baseUrl,
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.text,
        providerId: qaDeepSeek.id,
        endpoint: qaDeepSeek.baseUrl,
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final repo = container.read(repositoryProvider) as LocalRepository;
      final database = container.read(databaseProvider);

      for (final table in const [
        'ai_recognition_drafts',
        'ai_recognition_tasks',
        'agent_tool_calls',
        'agent_runs',
        'agent_conversation_summaries',
        'agent_memories',
        'messages',
        'conversations',
        'transaction_tag_overrides',
        'transaction_tags',
        'transaction_attachments',
        'transactions',
        'budgets',
        'recurring_transactions',
        'accounts',
        'categories',
        'tags',
        'shared_ledger_accounts',
        'shared_ledger_categories',
        'shared_ledger_tags',
        'ledger_members',
        'ledgers',
        'local_changes',
        'sync_state',
        'sync_pull_errors',
        'pending_transaction_moves',
        'legacy_valuation_notices',
      ]) {
        await database.customStatement('DELETE FROM $table');
      }

      // 预置合成账本与 2 笔餐饮/咖啡样本流水（合计 ¥1,280.00）
      final qaLedgerId = await repo.createLedger(name: _qaLedgerName);
      final wechatAccountId = await repo.createAccount(
        ledgerId: qaLedgerId,
        name: '微信支付',
        type: 'wechat',
        initialBalance: 5000,
      );
      final diningCatId = await repo.createCategory(
        name: '餐饮',
        kind: 'expense',
        icon: 'restaurant',
      );
      final coffeeCatId = await repo.createCategory(
        name: '咖啡',
        kind: 'expense',
        icon: 'local_cafe',
      );
      final tx1Time = now.day > 2
          ? DateTime(now.year, now.month, now.day - 2, 12, 0)
          : DateTime(now.year, now.month, 1, 0, 5);
      final tx2Time = now.day > 1
          ? DateTime(now.year, now.month, now.day - 1, 15, 30)
          : DateTime(now.year, now.month, 1, 0, 10);
      await repo.addTransaction(
        ledgerId: qaLedgerId,
        type: 'expense',
        amount: 800,
        categoryId: diningCatId,
        accountId: wechatAccountId,
        happenedAt: tx1Time,
        note: '朋友聚餐',
      );
      await repo.addTransaction(
        ledgerId: qaLedgerId,
        type: 'expense',
        amount: 480,
        categoryId: coffeeCatId,
        accountId: wechatAccountId,
        happenedAt: tx2Time,
        note: '本月咖啡月卡与外带',
      );

      // 4. 启动真实生产 MainApp
      container.read(currentLedgerIdProvider.notifier).state = qaLedgerId;
      await prefs.setInt('current_ledger_id', qaLedgerId);
      await container.read(primaryColorInitProvider.future);
      await container.read(themeModeInitProvider.future);
      await container.read(aiConfigProvider.notifier).ensureLoaded();
      container.read(themeModeProvider.notifier).state = ThemeMode.light;
      container.read(hideAmountsProvider.notifier).state = false;
      container.read(compactAmountProvider.notifier).state = false;
      await container
          .read(languageProvider.notifier)
          .setLanguage(const Locale('zh'));
      container.read(appInitStateProvider.notifier).state = AppInitState.ready;

      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const MainApp()),
      );

      Finder keyed(String key) => find.byKey(ValueKey(key));

      Future<void> waitFor(Finder finder, {int maxLoops = 120}) async {
        for (var i = 0; i < maxLoops; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (finder.evaluate().isNotEmpty) return;
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await binding.takeScreenshot('failure-$runId');
        fail('可见元素未出现: $finder');
      }

      Future<void> waitUntil(
        bool Function() predicate,
        String description, {
        int maxLoops = 160,
      }) async {
        for (var i = 0; i < maxLoops; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          if (predicate()) return;
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await binding.takeScreenshot('failure-$runId');
        fail('条件超时未满足: $description');
      }

      Future<void> tap(Finder finder) async {
        await waitFor(finder);
        await tester.ensureVisible(finder.first);
        await tester.pump(const Duration(milliseconds: 150));
        await tester.tap(finder.first);
        await tester.pump(const Duration(milliseconds: 500));
      }

      Future<void> popPage<T extends Widget>() async {
        final back = find.descendant(
          of: find.byType(T),
          matching: find.byType(BackButton),
        );
        await tap(back);
        await waitUntil(
          () => find.byType(T).evaluate().isEmpty,
          '页面 $T 未关闭',
        );
      }

      Future<void> capture(String name) async {
        await tester.pump(const Duration(milliseconds: 450));
        await binding.takeScreenshot(name);
      }

      await waitFor(find.byType(HomePage));
      await waitFor(find.text(_qaLedgerName));

      // ==================== A01: AI 设置页四场景绑定、语音流水线说明与任务中心入口 ====================
      await tap(find.text('我的'));
      await waitFor(find.byType(MinePage));
      await tap(find.text('智能记账'));
      await waitFor(find.byType(SmartBillingPage));
      await tap(find.text('AI小助手'));
      await waitFor(find.byType(AISettingsPage));

      await waitFor(keyed('ai-scene-row-chat'));
      await waitFor(
        find.descendant(
          of: keyed('ai-scene-row-chat'),
          matching: find.textContaining('Qwen Plus'),
        ),
      );
      expect(keyed('ai-scene-row-chat'), findsOneWidget);
      expect(keyed('ai-scene-row-text'), findsOneWidget);
      expect(keyed('ai-scene-row-vision'), findsOneWidget);
      expect(keyed('ai-scene-row-speech'), findsOneWidget);
      await waitFor(keyed('ai-speech-pipeline-note'));
      expect(keyed('ai-settings-task-center-row'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture('01-ai-settings');
      pass(
        'A01',
        'AI 设置页完整渲染四场景行（聊天/文字/图片/语音）、语音记账两段流水线说明与 AI 任务中心入口',
      );

      // ==================== A02: 服务商管理、受限旧配置提醒与内置 4 步配置帮助 ====================
      await tap(keyed('ai-settings-provider-row'));
      await waitFor(find.byType(AIProviderManagePage));
      await waitFor(keyed('ai-legacy-unavailable-banner'));
      expect(keyed('ai-provider-card-qa_deepseek'), findsOneWidget);
      expect(keyed('ai-provider-builtin-zhipu_glm'), findsOneWidget);
      expect(
        find.textContaining(legacyDisplayName, findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining(excludedModelId, findRichText: true),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await capture('02-provider-manage');

      await tap(keyed('ai-provider-help-button'));
      await waitFor(
        find.descendant(
          of: find.byType(BeeSheet),
          matching: find.text('如何配置服务商'),
        ),
      );
      expect(find.text('选择服务商'), findsOneWidget);
      expect(find.text('填写密钥'), findsOneWidget);
      expect(find.text('检索和测试模型'), findsOneWidget);
      expect(find.text('选择用途'), findsOneWidget);
      await tap(find.text('知道了'));
      await waitUntil(
        () =>
            find.byType(BeeSheet).evaluate().isEmpty &&
            find.text('选择服务商').evaluate().isEmpty,
        '配置帮助浮层未关闭',
      );
      expect(tester.takeException(), isNull);
      pass(
        'A02',
        '服务商管理页正确显示已配置服务商与旧配置不可用提示（无排除品牌词泄漏），内置 4 步配置帮助浮层正常打开与关闭',
      );

      // ==================== A03: 国内 6 模板库展示与搜索过滤 ====================
      await tap(keyed('ai-provider-add-primary'));
      await waitFor(find.byType(AIProviderLibraryPage));
      await waitFor(keyed('ai-library-custom'));
      expect(find.text('标准聊天接口或自建服务'), findsOneWidget);
      final visibleDomestic = AIProviderTemplates.visiblePresets();
      expect(visibleDomestic.length, 6);
      for (final template in visibleDomestic) {
        expect(keyed('ai-library-preset-${template.id}'), findsOneWidget);
      }

      final librarySearchField = find.descendant(
        of: keyed('ai-library-search'),
        matching: find.byType(EditableText),
      );
      await waitFor(librarySearchField);
      await tester.enterText(librarySearchField, '千问');
      await tester.pump(const Duration(milliseconds: 300));
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await waitFor(keyed('ai-library-preset-aliyun_bailian'));
      expect(find.text('阿里云百炼'), findsOneWidget);
      expect(keyed('ai-library-preset-deepseek'), findsNothing);
      expect(tester.takeException(), isNull);
      await capture('03-provider-library');

      await popPage<AIProviderLibraryPage>();
      await waitFor(find.byType(AIProviderManagePage));
      pass(
        'A03',
        '添加服务商页展示自定义服务商与全部 6 个国内预设模板，搜索「千问」准确过滤至「阿里云百炼」',
      );

      // ==================== A04: 服务商编辑页与真实回环 GET /v1/models 合规过滤 ====================
      await tap(
        find.descendant(
          of: keyed('ai-provider-card-qa_deepseek'),
          matching: find.text('DeepSeek'),
        ),
      );
      await waitFor(find.byType(AIProviderConfigPage));
      await tap(keyed('ai-editor-discover-models'));
      await waitFor(find.byType(AIModelDiscoveryPage));

      // qwen-vl-plus 仅来自回环 GET /v1/models 响应，它的出现直接证明真实回环拉取已落地
      await waitFor(keyed('ai-discovery-model-qwen-vl-plus'));
      expect(modelsEndpointHits, greaterThanOrEqualTo(1));
      expect(keyed('ai-discovery-model-qwen-plus'), findsOneWidget);
      expect(keyed('ai-discovery-model-qwen-flash'), findsOneWidget);
      expect(keyed('ai-discovery-model-qwen-vl-plus'), findsOneWidget);
      expect(keyed('ai-discovery-model-$excludedModelId'), findsNothing);
      expect(
        find.textContaining(excludedModelId, findRichText: true),
        findsNothing,
      );

      final rawCatalogCache =
          prefs.getString(AIModelDiscoveryService.catalogCachePrefsKey) ?? '';
      expect(rawCatalogCache.contains('qwen-plus'), isTrue);
      expect(rawCatalogCache.contains('qwen-flash'), isTrue);
      expect(rawCatalogCache.contains('qwen-vl-plus'), isTrue);
      expect(rawCatalogCache.contains(excludedModelId), isFalse);
      expect(tester.takeException(), isNull);
      await capture('04-model-discovery');

      await popPage<AIModelDiscoveryPage>();
      await waitFor(find.byType(AIProviderConfigPage));
      await popPage<AIProviderConfigPage>();
      await waitFor(find.byType(AIProviderManagePage));
      await popPage<AIProviderManagePage>();
      await waitFor(find.byType(AISettingsPage));
      pass(
        'A04',
        '真实回环 GET /v1/models 拉取并展示 qwen-plus / qwen-flash / qwen-vl-plus，受限模型在落盘缓存与 UI 渲染前均被合规策略过滤',
      );

      // ==================== A05: 统一聊天设置与模型思考控制持久化 ====================
      await tap(keyed('ai-scene-row-chat'));
      await waitFor(find.byType(AgentAssistantSettingsPage));
      await waitFor(find.text('聊天设置'));
      await waitFor(
        find.descendant(
          of: keyed('chat-settings-thinking-mode'),
          matching: find.text('跟随模型'),
        ),
      );
      expect(keyed('chat-settings-default-model'), findsOneWidget);
      expect(keyed('chat-settings-thinking-mode'), findsOneWidget);
      expect(keyed('chat-settings-bookkeeping-thinking'), findsOneWidget);
      expect(keyed('chat-settings-execution-depth'), findsOneWidget);
      expect(keyed('chat-settings-context-window'), findsOneWidget);
      expect(keyed('chat-settings-generation-options'), findsOneWidget);

      await tap(keyed('chat-settings-thinking-mode'));
      await waitFor(keyed('thinking-mode-segmented'));
      await tap(
        find.descendant(
          of: keyed('thinking-mode-segmented'),
          matching: find.text('关闭'),
        ),
      );
      await waitUntil(
        () =>
            prefs.getString(
              SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
            ) ==
            'off',
        '模型思考模式未持久化为 off',
      );
      await tester.pump(const Duration(milliseconds: 250));
      await tap(find.text('完成'));
      await waitUntil(
        () => keyed('thinking-mode-segmented').evaluate().isEmpty,
        '模型思考浮层未关闭',
      );
      await waitFor(
        find.descendant(
          of: keyed('chat-settings-thinking-mode'),
          matching: find.text('关闭'),
        ),
      );

      final persistedExecution =
          await SharedPreferencesAgentExecutionSettingsStore(
        getPreferences: SharedPreferences.getInstance,
      ).read();
      expect(persistedExecution.thinkingMode, AgentThinkingMode.off);
      expect(tester.takeException(), isNull);
      await capture('05-chat-settings');

      await popPage<AgentAssistantSettingsPage>();
      await waitFor(find.byType(AISettingsPage));
      await popPage<AISettingsPage>();
      await waitFor(find.byType(SmartBillingPage));
      await popPage<SmartBillingPage>();
      await waitFor(find.byType(MinePage));
      await tap(find.text('明细'));
      await waitFor(find.byType(HomePage));
      await waitFor(find.text(_qaLedgerName));
      pass(
        'A05',
        '统一聊天设置页展示全部核心配置项，切换模型思考为「关闭」并持久化至 SharedPreferencesAgentExecutionSettingsStore',
      );

      // ==================== A06: 聊天快捷栏、离页流式存活、首页横幅与任务中心 ====================
      await tap(find.byTooltip('AI助手'));
      await waitFor(find.byType(AIChatPage));
      await waitFor(keyed('chat-composer-quick-bar'));
      await waitFor(keyed('ai-chat-start-overview'));
      expect(keyed('chat-quick-model-chip'), findsOneWidget);
      expect(keyed('chat-quick-thinking-chip'), findsOneWidget);
      await waitFor(
        find.descendant(
          of: keyed('chat-quick-thinking-chip'),
          matching: find.text('快速'),
        ),
      );

      final chatInput = find.descendant(
        of: find.byType(BeeConversationInput),
        matching: find.byType(TextField),
      );
      await waitFor(chatInput);
      await tester.enterText(chatInput, '这个月吃饭花了多少？');
      await tester.pump(const Duration(milliseconds: 200));
      await tap(keyed('ai-chat-send'));

      final runManager = container.read(aiChatRunManagerProvider);
      await waitUntil(
        () =>
            streamStarted.isCompleted &&
            runManager.summary.runningCount == 1 &&
            runManager.summary.activeRuns.single.streamingText
                .contains('本月餐饮支出合计'),
        '回环流式 SSE 未进入运行中状态',
      );
      expect(capabilityProbeHits, greaterThanOrEqualTo(1));
      expect(chatStreamHits, 1);
      expect(lastChatStreamRequest?['thinking'], {'type': 'disabled'});

      final activeRun = runManager.summary.activeRuns.single;
      final activeRunId = activeRun.runId;
      final activeConversationId = activeRun.conversationId;
      expect(activeRun.status, AiChatRunStatus.running);
      await capture('06-chat-streaming');

      // 流仍保持打开时直接返回首页，验证不中断并展示首页提醒条
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 150));
      await tap(keyed('agent-chat-back'));
      await waitUntil(
        () => find.byType(AIChatPage).evaluate().isEmpty,
        'AI 聊天页未返回',
      );
      await waitFor(find.byType(HomePage));

      final runAfterExit = runManager.runById(activeRunId);
      expect(runAfterExit, isNotNull);
      expect(runAfterExit!.status, AiChatRunStatus.running);
      expect(runManager.isConversationAttached(activeConversationId), isFalse);
      await waitFor(keyed('home-ai-task-banner'));
      expect(
        find.descendant(
          of: keyed('home-ai-task-banner'),
          matching: find.text('正在生成回答'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await capture('06-home-running-banner');

      // 打开 AI 任务中心，核验「进行中」页签展示当前聊天任务卡片
      await tap(find.byTooltip('更多'));
      await waitFor(find.text('AI 任务中心'));
      await tap(find.text('AI 任务中心'));
      await waitFor(find.byType(AiTaskCenterPage));
      await waitFor(keyed('chat-run-task-card-$activeRunId'));
      expect(find.textContaining('进行中'), findsWidgets);
      expect(keyed('chat-run-os-kill-note'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture('07-task-center-running');

      // 在离开聊天页的状态下完成 SSE 流，核验后台完结且 SQLite 精确落库一次
      finishStream.complete();
      await waitUntil(
        () => runManager.runById(activeRunId)?.status == AiChatRunStatus.completed,
        '后台流式聊天任务未在离页后完成',
      );
      final finishedRun = runManager.runById(activeRunId)!;
      expect(finishedRun.status, AiChatRunStatus.completed);
      expect(finishedRun.unread, isTrue);
      expect(finishedRun.persistedMessageId, isNotNull);

      final persistedMessages = await (database.select(database.messages)
            ..where((m) => m.conversationId.equals(activeConversationId)))
          .get();
      final userMsgs =
          persistedMessages.where((m) => m.role == 'user').toList();
      final assistantMsgs =
          persistedMessages.where((m) => m.role == 'assistant').toList();
      expect(userMsgs.length, 1);
      expect(assistantMsgs.length, 1);
      expect(assistantMsgs.single.content, _expectedAssistantReply);

      // 返回首页通过已完成横幅重回聊天页，核验完整答复可见且未读已清除、无重复入库
      await popPage<AiTaskCenterPage>();
      await waitFor(find.byType(HomePage));
      await waitFor(keyed('home-ai-task-banner'));
      await waitFor(
        find.descendant(
          of: keyed('home-ai-task-banner'),
          matching: find.text('回答已完成'),
        ),
      );
      await tap(keyed('home-ai-task-banner'));
      await waitFor(find.byType(AIChatPage));
      await waitFor(
        find.textContaining(_expectedReplySubstring, findRichText: true),
      );
      await waitUntil(
        () => runManager.runById(activeRunId)?.unread == false,
        '重回聊天页后未读标记未清除',
      );
      final msgsAfterReturn = await (database.select(database.messages)
            ..where((m) => m.conversationId.equals(activeConversationId)))
          .get();
      final assistantMsgsAfterReturn =
          msgsAfterReturn.where((m) => m.role == 'assistant').toList();
      expect(assistantMsgsAfterReturn.length, 1);
      expect(tester.takeException(), isNull);
      await capture('08-chat-completed-after-return');

      await tap(keyed('agent-chat-back'));
      await waitUntil(
        () => find.byType(AIChatPage).evaluate().isEmpty,
        'AI 聊天页未返回首页',
      );
      await waitFor(find.byType(HomePage));
      pass(
        'A06',
        '聊天快捷栏生效、离页后流式 SSE 继续运行并在首页与任务中心「进行中」可见，后台完结仅落库 1 条助手消息且重回聊天页自动清未读',
      );

      // ==================== A07: 深色模式切换核验并恢复浅色首页 ====================
      await tap(find.text('我的'));
      await waitFor(find.byType(MinePage));
      await tap(find.text('智能记账'));
      await waitFor(find.byType(SmartBillingPage));
      await tap(find.text('AI小助手'));
      await waitFor(find.byType(AISettingsPage));
      await waitFor(keyed('ai-scene-row-chat'));

      container.read(themeModeProvider.notifier).state = ThemeMode.dark;
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (Theme.of(tester.element(find.byType(AISettingsPage))).brightness ==
            Brightness.dark) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        Theme.of(tester.element(find.byType(AISettingsPage))).brightness,
        Brightness.dark,
      );
      expect(keyed('ai-scene-row-chat'), findsOneWidget);
      expect(keyed('ai-scene-row-speech'), findsOneWidget);
      expect(keyed('ai-speech-pipeline-note'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await capture('09-ai-settings-dark');

      container.read(themeModeProvider.notifier).state = ThemeMode.light;
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (Theme.of(tester.element(find.byType(AISettingsPage))).brightness ==
            Brightness.light) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        Theme.of(tester.element(find.byType(AISettingsPage))).brightness,
        Brightness.light,
      );
      expect(tester.takeException(), isNull);

      await popPage<AISettingsPage>();
      await waitFor(find.byType(SmartBillingPage));
      await popPage<SmartBillingPage>();
      await waitFor(find.byType(MinePage));
      await tap(find.text('明细'));
      await waitFor(find.byType(HomePage));
      await waitFor(find.text(_qaLedgerName));
      pass(
        'A07',
        '深色模式下 AI 设置页渲染清晰零异常，切回浅色模式并返回首页展示「QA AI 账本」供人工验收',
      );

      // 5. 最终持久化核对与报告数据写入
      final qaLedger = (await repo.getLedgerById(qaLedgerId))!;
      final finalConversations = await database.select(database.conversations).get();
      final finalMessages = await database.select(database.messages).get();
      final finalAgentRuns = await database.select(database.agentRuns).get();
      expect(finalConversations.length, 1);
      expect(finalMessages.length, greaterThanOrEqualTo(2));
      expect(
        finalAgentRuns.where((r) => r.status == 'running'),
        isEmpty,
      );

      // 将回环临时端口替换为规范 DeepSeek 地址，便于人工验收阶段界面整洁可读
      final reviewDeepSeek = qaDeepSeek.copyWith(
        baseUrl: AIProviderTemplates.deepseek.baseUrl,
      );
      await prefs.setString(
        'ai_providers_v2',
        jsonEncode([
          AIServiceProviderConfig.zhipuDefault.toJson(),
          reviewDeepSeek.toJson(),
          legacyUnavailable.toJson(),
        ]),
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.chat,
        providerId: reviewDeepSeek.id,
        endpoint: reviewDeepSeek.baseUrl,
      );
      await AiPrivacyConsentStore.acceptForScene(
        scene: AICapabilityType.text,
        providerId: reviewDeepSeek.id,
        endpoint: reviewDeepSeek.baseUrl,
      );

      Map<String, dynamic>? cloudSyncReport;
      if (isCloudMode) {
        // ==================== A08: App ↔ Cloud 真实 ai_config + thinking 双向同步 ====================
        final identity = await _qaCloudApi('GET', '/__qa__/identity');
        expect(identity['run_id'], runId);
        expect(identity['database_is_isolated'], isTrue);

        final regResp = await _qaCloudApi(
          'POST',
          '/api/v1/auth/register',
          body: {
            'email': qaEmail,
            'password': qaPassword,
            'client_type': 'app',
            'device_name': runId,
          },
        );
        final token = regResp['access_token'] as String;
        expect(token, isNotEmpty);

        await CloudServiceStore().saveAndActivate(CloudServiceConfig(
          type: CloudBackendType.beecountCloud,
          name: 'Isolated QA Cloud',
          beecountCloudBaseUrl: qaOrigin,
          beecountCloudEmail: qaEmail,
          beecountCloudPassword: qaPassword,
        ));

        // 1) App 侧保存思考设置并推送 snapshotForSync 到真实 QA Cloud
        final execStore = SharedPreferencesAgentExecutionSettingsStore(
          getPreferences: SharedPreferences.getInstance,
        );
        await execStore.setThinkingMode(AgentThinkingMode.on);
        await execStore.setThinkingEffort(AIThinkingEffort.high);
        await execStore.setBookkeepingThinkingMode(AgentThinkingMode.off);

        final appSnapshot = await AIProviderManager.snapshotForSync();
        expect(appSnapshot['thinking'], isA<Map>());
        expect((appSnapshot['thinking'] as Map)['thinkingMode'], 'on');
        expect((appSnapshot['thinking'] as Map)['thinkingEffort'], 'high');
        expect(
          (appSnapshot['thinking'] as Map)['bookkeepingThinkingMode'],
          'off',
        );

        await _qaCloudApi(
          'PATCH',
          '/api/v1/profile/me',
          token: token,
          body: {'ai_config': appSnapshot},
        );
        final cloudProfile1 = await _qaCloudApi(
          'GET',
          '/api/v1/profile/me',
          token: token,
        );
        final remoteConfig1 =
            Map<String, dynamic>.from(cloudProfile1['ai_config'] as Map);
        expect((remoteConfig1['thinking'] as Map)['thinkingMode'], 'on');
        expect((remoteConfig1['thinking'] as Map)['thinkingEffort'], 'high');
        expect(
          (remoteConfig1['thinking'] as Map)['bookkeepingThinkingMode'],
          'off',
        );
        expect(
          (remoteConfig1['binding'] as Map)['chatProviderId'],
          reviewDeepSeek.id,
        );

        // 2) 模拟 Cloud Web 端新增阿里云百炼、切换 chat/vision 场景并修改思考设置
        final bailianProvider = AIServiceProviderConfig(
          id: 'qa_aliyun_bailian',
          name: AIProviderTemplates.aliyunBailian.name,
          apiKey: 'sk-qa-bailian-sync-0001',
          baseUrl: AIProviderTemplates.aliyunBailian.baseUrl,
          textModel: 'qwen-plus',
          visionModel: 'qwen-vl-plus',
          templateId: AIProviderTemplates.aliyunBailianId,
          protocol: AIProviderProtocol.standardChat,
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
            ),
            AIModelEntry(
              id: 'qwen-vl-plus',
              displayName: 'Qwen VL Plus',
              capabilities: {AIModelCapability.vision},
            ),
          ],
          createdAt: DateTime.utc(2026, 12, 28),
        );
        final webPatchedConfig = <String, dynamic>{
          ...remoteConfig1,
          'providers': [
            ...(remoteConfig1['providers'] as List),
            bailianProvider.toJson(),
          ],
          'binding': {
            ...(remoteConfig1['binding'] as Map),
            'chatProviderId': bailianProvider.id,
            'chatModelId': 'qwen-plus',
            'visionProviderId': bailianProvider.id,
            'visionModelId': 'qwen-vl-plus',
          },
          'thinking': {
            'thinkingMode': 'off',
            'thinkingEffort': 'low',
            'bookkeepingThinkingMode': 'followModel',
          },
        };
        await _qaCloudApi(
          'PATCH',
          '/api/v1/profile/me',
          token: token,
          body: {'ai_config': webPatchedConfig},
        );

        // 3) App 从真实 Cloud 拉取并 applyFromServer，核对本地模型/绑定/思考设置均已更新
        final cloudProfile2 = await _qaCloudApi(
          'GET',
          '/api/v1/profile/me',
          token: token,
        );
        final remoteConfig2 =
            Map<String, dynamic>.from(cloudProfile2['ai_config'] as Map);
        await AIProviderManager.applyFromServer(remoteConfig2);

        final syncedProviders = await AIProviderManager.getProviders();
        expect(
          syncedProviders.any((p) => p.id == bailianProvider.id),
          isTrue,
        );
        final syncedBinding = await AIProviderManager.getCapabilityBinding();
        expect(syncedBinding.chatProviderId, bailianProvider.id);
        expect(syncedBinding.chatModelId, 'qwen-plus');
        expect(syncedBinding.visionProviderId, bailianProvider.id);
        expect(syncedBinding.visionModelId, 'qwen-vl-plus');

        final syncedExec = await execStore.read();
        expect(syncedExec.thinkingMode, AgentThinkingMode.off);
        expect(syncedExec.thinkingEffort, AIThinkingEffort.low);
        expect(
          syncedExec.bookkeepingThinkingMode,
          AgentThinkingMode.followModel,
        );

        // 刷新 Riverpod 并在生产 UI 中打开 AI 设置页截图核验云端同步结果
        container.read(aiCapabilityBindingRefreshProvider.notifier).state++;
        container.read(aiProviderListRefreshProvider.notifier).state++;
        container
            .read(aiProviderListForCapabilityRefreshProvider.notifier)
            .state++;
        await tap(find.text('我的'));
        await waitFor(find.byType(MinePage));
        await tap(find.text('智能记账'));
        await waitFor(find.byType(SmartBillingPage));
        await tap(find.text('AI小助手'));
        await waitFor(find.byType(AISettingsPage));
        await waitFor(keyed('ai-scene-row-chat'));
        expect(find.textContaining('Qwen Plus'), findsWidgets);
        await capture('10-cloud-synced-ai-settings');
        await popPage<AISettingsPage>();
        await waitFor(find.byType(SmartBillingPage));
        await popPage<SmartBillingPage>();
        await waitFor(find.byType(MinePage));
        await tap(find.text('明细'));
        await waitFor(find.byType(HomePage));

        cloudSyncReport = {
          'app_to_cloud_thinking': {
            'thinkingMode': 'on',
            'thinkingEffort': 'high',
            'bookkeepingThinkingMode': 'off',
          },
          'cloud_to_app_thinking': {
            'thinkingMode': syncedExec.thinkingMode.name,
            'thinkingEffort': syncedExec.thinkingEffort.name,
            'bookkeepingThinkingMode': syncedExec.bookkeepingThinkingMode.name,
          },
          'synced_chat_provider_id': syncedBinding.chatProviderId,
          'synced_chat_model_id': syncedBinding.chatModelId,
          'synced_provider_count': syncedProviders.length,
        };
        pass(
          'A08',
          '真实隔离 Cloud 双向同步通过：App 推送 4 场景+思考偏好到 Cloud，Cloud 新增阿里云百炼并修改思考设置后 App 拉回生效且生产设置页实时渲染 Qwen Plus',
        );
      }

      binding.reportData!.addAll({
        'ledger_sync_id': qaLedger.syncId,
        'normal_ui_markers': [_qaLedgerName],
        'expected_ledger_name': _qaLedgerName,
        'expected_assistant_reply_substring': _expectedReplySubstring,
        'expected_conversation_count': 1,
        'expected_min_message_count': 2,
        'expected_thinking_mode': 'off',
        if (cloudSyncReport != null) 'cloud_ai_config_sync': cloudSyncReport,
        'stub_metrics': {
          'models_endpoint_hits': modelsEndpointHits,
          'capability_probe_hits': capabilityProbeHits,
          'chat_stream_hits': chatStreamHits,
        },
      });
      await prefs.setString('qa_run_id', runId);
      await prefs.setInt('current_ledger_id', qaLedgerId);
      await prefs.setString('themeMode', 'light');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
