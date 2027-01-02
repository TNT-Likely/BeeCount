import 'dart:async';

import 'package:beecount/agent/runtime/agent_execution_settings.dart';
import 'package:beecount/agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers/ai_config_providers.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/providers/sync_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cloud/sync/_fakes/fake_beecount_cloud_provider.dart';

class _TestAuthService extends FakeBeeCountCloudAuthService {
  _TestAuthService({super.userId = 'user-a'}) : super(deviceId: 'dev-a');

  final StreamController<CloudUser?> _controller =
      StreamController<CloudUser?>.broadcast();

  @override
  Stream<CloudUser?> get authStateChanges => _controller.stream;

  void switchUser(String? nextUserId) {
    setLoggedIn(userId: nextUserId, deviceId: currentDeviceId);
    _controller.add(
      nextUserId == null
          ? null
          : CloudUser(id: nextUserId, metadata: {'deviceId': currentDeviceId}),
    );
  }

  Future<void> closeStream() => _controller.close();
}

class _ProfileFakeCloudProvider extends FakeBeeCountCloudProvider {
  _ProfileFakeCloudProvider({
    super.userId = 'user-a',
    Map<String, dynamic>? initialRemoteAiConfig,
  })  : _testAuth = _TestAuthService(userId: userId),
        remoteAiConfig = initialRemoteAiConfig;

  final _TestAuthService _testAuth;
  Map<String, dynamic>? remoteAiConfig;
  bool failAiConfigPush = false;
  final List<Map<String, dynamic>> pushedAiConfigs = [];
  Future<void> Function(Map<String, dynamic> snapshot)? onPushAiConfig;

  @override
  CloudAuthService get auth => _testAuth;

  _TestAuthService get testAuth => _testAuth;

  @override
  Future<BeeCountCloudProfile> getMyProfile() async {
    return BeeCountCloudProfile(
      userId: _testAuth.currentUserId ?? '',
      themePrimaryColor: '#F5B800',
      incomeIsRed: true,
      displayName: 'Test User',
      appearance: const {
        'header_decoration_style': 'icons',
        'compact_amount': false,
        'show_transaction_time': false,
      },
      aiConfig: remoteAiConfig,
    );
  }

  @override
  Future<BeeCountCloudProfile> updateMyProfileAiConfig({
    required Map<String, dynamic> aiConfig,
  }) async {
    if (onPushAiConfig != null) {
      await onPushAiConfig!(aiConfig);
    }
    if (failAiConfigPush) {
      throw Exception('offline: failed to update ai_config');
    }
    pushedAiConfigs.add(Map<String, dynamic>.from(aiConfig));
    remoteAiConfig = Map<String, dynamic>.from(aiConfig);
    return getMyProfile();
  }

  @override
  Future<void> dispose() async {
    await _testAuth.closeStream();
  }
}

class _StaticRuntimeController extends ActiveCloudRuntimeController {
  _StaticRuntimeController(this.runtime);

  final ActiveCloudRuntime runtime;

  @override
  Future<ActiveCloudRuntime?> build() async => runtime;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  SharedPreferencesAgentExecutionSettingsStore createExecutionStore() =>
      SharedPreferencesAgentExecutionSettingsStore(
        getPreferences: SharedPreferences.getInstance,
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AIProviderManager.onConfigChanged = null;
  });

  tearDown(() {
    AIProviderManager.onConfigChanged = null;
  });

  group('AiConfigSyncCoordinator 离线 dirty 标记与在途推送保护', () {
    test(
      '离线修改思考偏好/服务商（推送失败）-> dirty 置 true -> 重连下行旧 ai_config 跳过覆盖并补推最新快照 -> 补推成功后 dirty 清除',
      () async {
        final store = createExecutionStore();
        final pushedSnapshots = <Map<String, dynamic>>[];
        var offline = true;
        var remoteAppliedCount = 0;

        final coordinator = AiConfigSyncCoordinator(
          pushAiConfig: (snapshot) async {
            if (offline) {
              throw Exception('network unreachable');
            }
            pushedSnapshots.add(snapshot);
            return true;
          },
          onRemoteApplied: () => remoteAppliedCount++,
          readAccountScope: () => 'server1#userA',
        );

        // 绑定 AIProviderManager.onConfigChanged，验证真实写入路径（思考偏好 + 服务商）
        Future<bool>? lastPushFuture;
        AIProviderManager.onConfigChanged = () {
          lastPushFuture = coordinator.onLocalConfigChanged();
        };

        // 1. 离线修改思考偏好并添加服务商
        await store.setThinkingMode(AgentThinkingMode.on);
        expect(await lastPushFuture, isFalse);
        await store.setThinkingEffort(AIThinkingEffort.max);
        expect(await lastPushFuture, isFalse);
        await store.setBookkeepingThinkingMode(AgentThinkingMode.followModel);
        expect(await lastPushFuture, isFalse);
        await AIProviderManager.addProvider(
          name: 'Offline DeepSeek',
          apiKey: 'sk-offline-key',
          baseUrl: 'https://api.deepseek.com/v1',
          textModel: 'deepseek-chat',
        );
        expect(await lastPushFuture, isFalse);

        // 离线推送失败后：dirty 持久化为 true，且未推送到云端
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isTrue);
        expect(await coordinator.isDirty(), isTrue);
        expect(coordinator.isPushInFlight, isFalse);
        expect(pushedSnapshots, isEmpty);

        // 2. 模拟 App 重启后重连（全新 coordinator 实例仅凭持久化 prefs 恢复 dirty 状态）
        offline = false;
        final restartedCoordinator = AiConfigSyncCoordinator(
          pushAiConfig: (snapshot) async {
            pushedSnapshots.add(snapshot);
            return true;
          },
          onRemoteApplied: () => remoteAppliedCount++,
          readAccountScope: () => 'server1#userA',
        );
        expect(await restartedCoordinator.isDirty(), isTrue);

        // 3. 服务端下行旧版 ai_config（思考模式仍是旧值 off，不含离线新增服务商）
        final staleRemoteConfig = <String, dynamic>{
          'providers': [AIServiceProviderConfig.zhipuDefault.toJson()],
          'thinking': {
            'thinkingMode': 'off',
            'thinkingEffort': 'low',
            'bookkeepingThinkingMode': 'off',
          },
        };
        final outcome =
            await restartedCoordinator.handleRemoteAiConfig(staleRemoteConfig);

        // 必须跳过覆盖、未触发远端 UI 刷新、立即补推本机最新快照并清除 dirty
        expect(outcome, AiConfigRemoteApplyOutcome.skippedDirty);
        expect(remoteAppliedCount, 0);
        expect(pushedSnapshots, hasLength(1));

        final pushedThinking =
            pushedSnapshots.single['thinking'] as Map<String, dynamic>;
        expect(pushedThinking['thinkingMode'], 'on');
        expect(pushedThinking['thinkingEffort'], 'max');
        expect(pushedThinking['bookkeepingThinkingMode'], 'followModel');
        final pushedProviders = pushedSnapshots.single['providers'] as List;
        expect(
          pushedProviders.any(
            (p) => p is Map && p['name'] == 'Offline DeepSeek',
          ),
          isTrue,
        );

        // 本机状态保持离线修改结果未被旧值覆盖
        final localSettings = await store.read();
        expect(localSettings.thinkingMode, AgentThinkingMode.on);
        expect(localSettings.thinkingEffort, AIThinkingEffort.max);
        expect(
          localSettings.bookkeepingThinkingMode,
          AgentThinkingMode.followModel,
        );
        final localProviders = await AIProviderManager.getProviders();
        expect(
          localProviders.any((p) => p.name == 'Offline DeepSeek'),
          isTrue,
        );

        // 补推成功后 dirty 已清除
        expect(await restartedCoordinator.isDirty(), isFalse);
        expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isFalse);
      },
    );

    test('当前未连接云端（push 返回 false）时保留 ai_config_sync_dirty_v1 = true',
        () async {
      final store = createExecutionStore();
      final coordinator = AiConfigSyncCoordinator(
        pushAiConfig: (_) async => false,
      );

      await store.setThinkingMode(AgentThinkingMode.on);
      final pushed = await coordinator.onLocalConfigChanged();

      expect(pushed, isFalse);
      expect(await coordinator.isDirty(), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isTrue);
    });

    test('推送在途期间收到旧版下行回声不会覆盖本机最新状态，也不触发重复补推', () async {
      final store = createExecutionStore();
      final pushStarted = Completer<void>();
      final finishPush = Completer<bool>();
      final pushedSnapshots = <Map<String, dynamic>>[];
      var remoteAppliedCount = 0;

      final coordinator = AiConfigSyncCoordinator(
        pushAiConfig: (snapshot) async {
          pushedSnapshots.add(snapshot);
          if (!pushStarted.isCompleted) pushStarted.complete();
          return finishPush.future;
        },
        onRemoteApplied: () => remoteAppliedCount++,
      );

      // 本地修改思考模式为 on，发起推送并悬停在途
      await store.setThinkingMode(AgentThinkingMode.on);
      final pushFuture = coordinator.onLocalConfigChanged();
      await pushStarted.future;

      expect(coordinator.isPushInFlight, isTrue);

      // 在途期间服务端发回旧版回声（off）
      final outcome = await coordinator.handleRemoteAiConfig({
        'thinking': {
          'thinkingMode': 'off',
          'thinkingEffort': 'low',
        },
      });

      expect(outcome, AiConfigRemoteApplyOutcome.skippedInFlight);
      expect(remoteAppliedCount, 0);
      expect(pushedSnapshots, hasLength(1));
      expect((await store.read()).thinkingMode, AgentThinkingMode.on);

      // 放行在途推送成功，dirty 清除
      finishPush.complete(true);
      expect(await pushFuture, isTrue);
      expect(coordinator.isPushInFlight, isFalse);
      expect(await coordinator.isDirty(), isFalse);
      expect((await store.read()).thinkingMode, AgentThinkingMode.on);
    });

    test(
      '推送期间再次发生本地修改时，前一次旧推送成功不会提前清除 dirty 标记，且后续会补推最新快照',
      () async {
        final store = createExecutionStore();
        final push1Started = Completer<void>();
        final push1Finish = Completer<bool>();
        final push2Started = Completer<void>();
        final push2Finish = Completer<bool>();
        final pushedSnapshots = <Map<String, dynamic>>[];

        final coordinator = AiConfigSyncCoordinator(
          pushAiConfig: (snapshot) async {
            pushedSnapshots.add(snapshot);
            if (pushedSnapshots.length == 1) {
              push1Started.complete();
              return push1Finish.future;
            }
            push2Started.complete();
            return push2Finish.future;
          },
        );

        // 第 1 次本地修改：thinkingMode = on
        await store.setThinkingMode(AgentThinkingMode.on);
        final firstPushFuture = coordinator.onLocalConfigChanged();
        await push1Started.future;
        expect(coordinator.localMutationGen, 1);

        // 第 1 次推送在途期间发生第 2 次本地修改：thinkingMode = off
        await store.setThinkingMode(AgentThinkingMode.off);
        final secondPushFuture = coordinator.onLocalConfigChanged();
        expect(coordinator.localMutationGen, 2);

        // 第 1 次旧推送成功返回
        push1Finish.complete(true);
        await push2Started.future;

        // 关键断言：前一次旧推送成功时，因为 localMutationGen 已递增，绝不能清除 dirty！
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isTrue);
        expect(await coordinator.isDirty(), isTrue);
        expect(pushedSnapshots, hasLength(2));
        expect(
          (pushedSnapshots[0]['thinking'] as Map<String, dynamic>)['thinkingMode'],
          'on',
        );
        expect(
          (pushedSnapshots[1]['thinking'] as Map<String, dynamic>)['thinkingMode'],
          'off',
        );

        // 场景 A：第 2 次推送失败 -> dirty 仍保留 true
        push2Finish.complete(false);
        expect(await firstPushFuture, isFalse);
        expect(await secondPushFuture, isFalse);
        expect(await coordinator.isDirty(), isTrue);
        expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isTrue);
        expect(coordinator.isPushInFlight, isFalse);
      },
    );

    test('推送期间再次发生本地修改且第二次推送成功后，dirty 才被清除', () async {
      final store = createExecutionStore();
      final push1Started = Completer<void>();
      final push1Finish = Completer<bool>();
      final push2Started = Completer<void>();
      final push2Finish = Completer<bool>();
      final pushedSnapshots = <Map<String, dynamic>>[];

      final coordinator = AiConfigSyncCoordinator(
        pushAiConfig: (snapshot) async {
          pushedSnapshots.add(snapshot);
          if (pushedSnapshots.length == 1) {
            push1Started.complete();
            return push1Finish.future;
          }
          push2Started.complete();
          return push2Finish.future;
        },
      );

      await store.setThinkingMode(AgentThinkingMode.on);
      final pushFuture = coordinator.onLocalConfigChanged();
      await push1Started.future;

      await store.setThinkingEffort(AIThinkingEffort.max);
      unawaited(coordinator.onLocalConfigChanged());

      push1Finish.complete(true);
      await push2Started.future;
      expect(await coordinator.isDirty(), isTrue);

      push2Finish.complete(true);
      expect(await pushFuture, isTrue);
      expect(await coordinator.isDirty(), isFalse);
      expect(
        (pushedSnapshots.last['thinking'] as Map<String, dynamic>)['thinkingEffort'],
        'max',
      );
    });

    test('非 dirty 状态下正常下行远端 ai_config 照常应用并触发刷新回调', () async {
      final store = createExecutionStore();
      var pushCalls = 0;
      var remoteAppliedCount = 0;

      final coordinator = AiConfigSyncCoordinator(
        pushAiConfig: (_) async {
          pushCalls++;
          return true;
        },
        onRemoteApplied: () => remoteAppliedCount++,
      );

      expect(await coordinator.isDirty(), isFalse);

      final outcome = await coordinator.handleRemoteAiConfig({
        'providers': [
          AIServiceProviderConfig.zhipuDefault.toJson(),
          {
            'id': 'remote_openai',
            'name': 'Remote OpenAI',
            'isBuiltIn': false,
            'apiKey': 'sk-remote-123',
            'baseUrl': 'https://api.openai.com/v1',
            'textModel': 'gpt-4o',
            'visionModel': '',
            'audioModel': '',
          },
        ],
        'thinking': {
          'thinkingMode': 'on',
          'thinkingEffort': 'high',
          'bookkeepingThinkingMode': 'followModel',
        },
      });

      expect(outcome, AiConfigRemoteApplyOutcome.applied);
      expect(pushCalls, 0);
      expect(remoteAppliedCount, 1);

      final localSettings = await store.read();
      expect(localSettings.thinkingMode, AgentThinkingMode.on);
      expect(localSettings.thinkingEffort, AIThinkingEffort.high);
      expect(
        localSettings.bookkeepingThinkingMode,
        AgentThinkingMode.followModel,
      );
      final providers = await AIProviderManager.getProviders();
      expect(providers.any((p) => p.id == 'remote_openai'), isTrue);
    });

    test('登出/切号场景：clearDirty 与账号范围校验避免账号 A 的 dirty 污染账号 B', () async {
      final store = createExecutionStore();
      var currentAccount = 'server1#userA';
      final pushedSnapshots = <Map<String, dynamic>>[];

      final coordinator = AiConfigSyncCoordinator(
        pushAiConfig: (snapshot) async {
          pushedSnapshots.add(snapshot);
          return false; // 模拟账号 A 离线
        },
        readAccountScope: () => currentAccount,
      );

      await store.setThinkingMode(AgentThinkingMode.on);
      await coordinator.onLocalConfigChanged();
      expect(await coordinator.isDirty(), isTrue);

      // 场景 1：显式登出 -> 立即清理 dirty
      await coordinator.clearDirty();
      expect(await coordinator.isDirty(), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isFalse);
      expect(
        prefs.getString(AiConfigSyncCoordinator.dirtyAccountPrefsKey),
        isNull,
      );

      // 场景 2：账号 A 离线修改后直接切号到账号 B（模拟重启后会话已变）
      await coordinator.onLocalConfigChanged();
      expect(await coordinator.isDirty(), isTrue);

      currentAccount = 'server1#userB';
      var bAppliedCount = 0;
      final bPushed = <Map<String, dynamic>>[];
      final coordinatorB = AiConfigSyncCoordinator(
        pushAiConfig: (snapshot) async {
          bPushed.add(snapshot);
          return true;
        },
        onRemoteApplied: () => bAppliedCount++,
        readAccountScope: () => currentAccount,
      );

      // 账号 B 收到自己的云端配置时，自动丢弃账号 A 遗留的 dirty 并正常应用 B 的配置
      final outcome = await coordinatorB.handleRemoteAiConfig({
        'thinking': {
          'thinkingMode': 'off',
          'thinkingEffort': 'low',
        },
      });
      expect(outcome, AiConfigRemoteApplyOutcome.applied);
      expect(bAppliedCount, 1);
      expect(bPushed, isEmpty);
      expect(await coordinatorB.isDirty(), isFalse);
      expect((await store.read()).thinkingMode, AgentThinkingMode.off);
    });
  });

  group('reconcileProfileToServer 与 dirty 标记联动', () {
    Future<void> runReconcile(
      BeeCountCloudProvider cloud, {
      AiConfigSyncCoordinator? coordinator,
    }) {
      return reconcileProfileToServer(
        cloudProviderFuture: Future.value(cloud),
        currentThemeColor: const Color(0xFFF5B800),
        currentIncomeIsRed: true,
        currentHeaderStyle: 'icons',
        currentCompactAmount: false,
        currentShowTransactionTime: false,
        currentDisplayName: 'Test User',
        currentHeaderSkin: 'none',
        currentNoteDisplayMode: 'category',
        currentNoteHistoryScope: 'allCategories',
        currentNoteHistorySort: 'frequency',
        currentNoteHistoryLimit: 20,
        aiConfigCoordinator: coordinator,
      );
    }

    test('本地 dirty=true 时，即使服务端 aiConfig 非空也必须推送本机最新快照并清除 dirty',
        () async {
      final store = createExecutionStore();
      await store.setThinkingMode(AgentThinkingMode.on);
      await store.setThinkingEffort(AIThinkingEffort.max);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AiConfigSyncCoordinator.dirtyPrefsKey, true);

      final cloud = _ProfileFakeCloudProvider(
        userId: 'user-a',
        initialRemoteAiConfig: {
          'providers': [AIServiceProviderConfig.zhipuDefault.toJson()],
          'thinking': {'thinkingMode': 'off'},
        },
      );

      await runReconcile(cloud);

      expect(cloud.pushedAiConfigs, hasLength(1));
      final pushedThinking =
          cloud.pushedAiConfigs.single['thinking'] as Map<String, dynamic>;
      expect(pushedThinking['thinkingMode'], 'on');
      expect(pushedThinking['thinkingEffort'], 'max');
      expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isFalse);
    });

    test('本地 dirty=true 但推送失败时，reconcileProfileToServer 保留 dirty=true',
        () async {
      final store = createExecutionStore();
      await store.setThinkingMode(AgentThinkingMode.on);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AiConfigSyncCoordinator.dirtyPrefsKey, true);

      final cloud = _ProfileFakeCloudProvider(
        userId: 'user-a',
        initialRemoteAiConfig: {
          'thinking': {'thinkingMode': 'off'},
        },
      )..failAiConfigPush = true;

      await runReconcile(cloud);

      expect(cloud.pushedAiConfigs, isEmpty);
      expect(prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey), isTrue);
    });

    test('非 dirty 且服务端 aiConfig 非空时，reconcileProfileToServer 不覆盖服务端',
        () async {
      final store = createExecutionStore();
      await store.setThinkingMode(AgentThinkingMode.on);

      final cloud = _ProfileFakeCloudProvider(
        userId: 'user-a',
        initialRemoteAiConfig: {
          'thinking': {'thinkingMode': 'off'},
        },
      );

      await runReconcile(cloud);

      expect(cloud.pushedAiConfigs, isEmpty);
    });

    test('非 dirty 且服务端 aiConfig 为空、本地有有效服务商时仍照常补推', () async {
      await AIProviderManager.addProvider(
        name: 'Local Valid',
        apiKey: 'sk-valid-key',
        baseUrl: 'https://api.example.com/v1',
        textModel: 'model-x',
      );

      final cloud = _ProfileFakeCloudProvider(
        userId: 'user-a',
        initialRemoteAiConfig: null,
      );

      await runReconcile(cloud);

      expect(cloud.pushedAiConfigs, hasLength(1));
      final providers = cloud.pushedAiConfigs.single['providers'] as List;
      expect(
        providers.any((p) => p is Map && p['name'] == 'Local Valid'),
        isTrue,
      );
    });
  });

  group('syncServiceProvider 端到端接线验证', () {
    setUp(() {
      for (final channel in [
        'dev.fluttercommunity.plus/connectivity',
        'dev.fluttercommunity.plus/connectivity_status',
      ]) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          MethodChannel(channel),
          (_) async => null,
        );
      }
    });

    tearDown(() {
      for (final channel in [
        'dev.fluttercommunity.plus/connectivity',
        'dev.fluttercommunity.plus/connectivity_status',
      ]) {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(MethodChannel(channel), null);
      }
    });

    Future<void> waitUntil(FutureOr<bool> Function() predicate) async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (!await predicate()) {
        if (DateTime.now().isAfter(deadline)) {
          fail('Timed out waiting for sync provider condition');
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    test('离线修改 -> 重连下行旧配置补推 -> 正常下行刷新 UI -> 登出清理 dirty', () async {
      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final cloud = _ProfileFakeCloudProvider(
        userId: 'user-a',
        initialRemoteAiConfig: {
          'thinking': {'thinkingMode': 'off', 'thinkingEffort': 'low'},
        },
      );
      final engine = SyncEngine(
        db: db,
        provider: cloud,
        changeTracker: tracker,
        repo: repo,
      );
      final config = CloudServiceConfig(
        type: CloudBackendType.beecountCloud,
        name: 'Test Cloud',
        beecountCloudBaseUrl: 'https://fake.test',
      );
      final runtime = ActiveCloudRuntime(
        config: config,
        provider: cloud,
        auth: cloud.auth,
        syncService: engine,
        syncEngine: engine,
        identity: ActiveCloudRuntime.identityFor(config),
      );
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerIdProvider.overrideWith((ref) => 0),
          activeCloudRuntimeProvider
              .overrideWith(() => _StaticRuntimeController(runtime)),
          beecountCloudProviderInstance.overrideWith((ref) async => cloud),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await runtime.close();
        await db.close();
      });

      await container.read(activeCloudRuntimeProvider.future);
      expect(container.read(syncServiceProvider), same(engine));

      // 等初始 bootstrap syncMyProfile 应用远端初始值（thinkingMode = off）
      final store = createExecutionStore();
      await waitUntil(
        () async =>
            (await store.read()).thinkingMode == AgentThinkingMode.off &&
            container.read(aiProviderListRefreshProvider) > 0,
      );
      final initialRefreshCount =
          container.read(aiCapabilityBindingRefreshProvider);
      final initialListRefresh = container.read(aiProviderListRefreshProvider);

      // 1. 断网后修改本机思考偏好为 on -> 推送失败，dirty 保持 true
      cloud.failAiConfigPush = true;
      await store.setThinkingMode(AgentThinkingMode.on);
      final prefs = await SharedPreferences.getInstance();
      await waitUntil(
        () => prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey) == true,
      );
      expect(cloud.pushedAiConfigs, isEmpty);

      // 2. 恢复网络，但服务端仍返回旧值 off -> 下行跳过覆盖并补推本机 on，随后清除 dirty
      cloud.failAiConfigPush = false;
      await engine.syncMyProfile();
      await waitUntil(
        () =>
            cloud.pushedAiConfigs.isNotEmpty &&
            prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey) == false,
      );
      expect((await store.read()).thinkingMode, AgentThinkingMode.on);
      expect(
        container.read(aiProviderListRefreshProvider),
        initialListRefresh,
        reason: '补推本地修改时，旧下行未应用，管理列表不应刷新',
      );
      expect(
        (cloud.pushedAiConfigs.last['thinking']
            as Map<String, dynamic>)['thinkingMode'],
        'on',
      );

      // 3. 非 dirty 状态收到远端新值 followModel -> 正常应用并触发 UI provider 刷新
      cloud.remoteAiConfig = {
        'thinking': {'thinkingMode': 'followModel', 'thinkingEffort': 'high'},
      };
      await engine.syncMyProfile();
      await waitUntil(
        () async =>
            (await store.read()).thinkingMode ==
                AgentThinkingMode.followModel &&
            container.read(aiCapabilityBindingRefreshProvider) >
                initialRefreshCount,
      );
      expect((await store.read()).thinkingEffort, AIThinkingEffort.high);
      expect(
        container.read(aiProviderListRefreshProvider),
        initialListRefresh + 1,
        reason: '应用一次远端配置后，管理列表应收到一次刷新',
      );

      // 4. 离线修改产生 dirty 后执行登出 -> authStateChanges 立即清理 dirty
      cloud.failAiConfigPush = true;
      await store.setThinkingEffort(AIThinkingEffort.max);
      await waitUntil(
        () => prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey) == true,
      );

      cloud.testAuth.switchUser(null);
      await waitUntil(
        () => prefs.getBool(AiConfigSyncCoordinator.dirtyPrefsKey) == false,
      );
    });
  });
}
