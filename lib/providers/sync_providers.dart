import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' hide SyncStatus;
import '../cloud/cloud_version_policy.dart';
import '../cloud/sync_service.dart';
import '../data/db.dart';
import 'shared_ledger_providers.dart';
import '../cloud/sync/change_tracker.dart' show ChangeTracker;
import '../cloud/sync/sync_coordinator.dart';
import '../cloud/sync/sync_engine.dart';
import '../cloud/transactions_sync_manager.dart';
import '../models/ledger_display_item.dart';
import '../ai/providers/ai_provider_manager.dart';
import 'ai_config_providers.dart';
import 'recording_category_sort_provider.dart';
import 'voice_billing_providers.dart';
import '../services/attachment_service.dart' show attachmentListRefreshProvider;
import '../services/github/github_community_models.dart'
    show kAllCommunitySkinIds;
import '../services/github/github_token_store.dart';
import '../services/system/logger_service.dart';
import '../services/ui/avatar_service.dart';
import '../models/note_history.dart';
import '../styles/header_skins.dart'
    show boundPrimaryOf, headerSkinById, kHeaderSkinNone;
import 'github_community_provider.dart';
import 'theme_providers.dart';
import 'budget_providers.dart';
import 'calendar_providers.dart';
import 'database_providers.dart';
import 'avatar_providers.dart';
import 'tag_providers.dart';
import 'ui_state_providers.dart';
import 'statistics_providers.dart';
import 'currency_providers.dart';

// 仅同步引擎装配使用。跟随当前容器的数据库，不改变业务仓储启用追踪的条件。
final _changeTrackerProvider = Provider<ChangeTracker>((ref) {
  return ChangeTracker(ref.watch(databaseProvider));
});

/// SyncEngine 对外广播事件流(PR 1 引入)。
///
/// 当前阶段:跟老的 7 个 callback 字段(`onAutoPullCompleted` 等)**并行**运行,
/// 每个 callback fire 点同时 emit 等价 [SyncEvent]。新的 UI caller 应订阅这
/// 个 provider;老 caller 暂保留(PR 2 逐个迁移,PR 3 删 callback)。
///
/// 不是 SyncEngine 模式时返空 stream,订阅者拿不到事件即可。
final StreamProvider<SyncEvent> syncEventStreamProvider =
    StreamProvider<SyncEvent>((ref) {
  final svc = ref.watch(syncServiceProvider);
  if (svc is! SyncEngine) {
    return const Stream<SyncEvent>.empty();
  }
  return svc.events;
});

final _pullBlockPreferencesProvider =
    FutureProvider((ref) => SharedPreferences.getInstance());

/// 所有账本共用当前游标的受阻信息。切换账号时同步读取新作用域，
/// 避免异步刷新期间显示上一个账号的错误或短暂恢复为已同步。
final syncPullBlockProvider = Provider<SyncPullBlock?>((ref) {
  final engine = ref.watch(syncServiceProvider);
  if (engine is! SyncEngine) return null;
  final prefs = ref.watch(_pullBlockPreferencesProvider).valueOrNull;
  if (prefs == null) return null;
  final changes =
      engine.appCursor.blockChanges.listen((_) => ref.invalidateSelf());
  final auth =
      engine.provider.auth.authStateChanges.listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  ref.onDispose(auth.cancel);
  return engine.appCursor.currentBlock(prefs);
});

// 同步状态（根据 ledgerId 与刷新 tick 缓存），避免因 UI 重建重复拉取
final syncStatusProvider =
    FutureProvider.family<SyncStatus, int>((ref, ledgerId) async {
  final sync = ref.watch(syncServiceProvider);
  // 依赖 tick，使得手动刷新时重新获取；否则保持缓存
  ref.watch(syncStatusRefreshProvider);
  ref.watch(syncStatusRefreshByLedgerProvider(ledgerId));

  final status = await sync.getStatus(ledgerId: ledgerId);

  // 写入最近一次成功值，供 UI 在刷新期间显示旧值，避免闪烁
  ref.read(lastSyncStatusProvider(ledgerId).notifier).state = status;
  return status;
});

// 最近一次同步状态缓存（按 ledgerId）
final lastSyncStatusProvider =
    StateProvider.family<SyncStatus?, int>((ref, ledgerId) => null);

/// 同步代数计数器：每次 pull 把远端变更写入本地 Drift 之后 +1。
/// 派生 Provider（首页交易列表/统计/账户等）watch 这个值，即可在增量同步
/// 完成后重新运行，UI 不再读到旧缓存。
///
/// 为什么不直接 `ref.invalidate(watchTransactionsProvider)`：Supabase Realtime
/// 通道绑在同一个 stream provider 上，invalidate 会把通道拆掉再建，反而更慢；
/// 用一个独立 bump 计数器是最便宜的信号。
final syncGenerationProvider = StateProvider<int>((ref) => 0);

/// 最近一次同步错误信息（供 UI 状态栏展示）。
/// PostProcessor / SyncEngine 的 catch 分支把错误写到这里，避免 silent swallow。
final lastSyncErrorProvider = StateProvider<String?>((ref) => null);

// 自动同步开关：值与设置
final autoSyncValueProvider = FutureProvider.autoDispose<bool>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final link = ref.keepAlive();
  ref.onDispose(() => link.close());
  return prefs.getBool('auto_sync') ?? false;
});

class AutoSyncSetter {
  AutoSyncSetter(this._ref);
  final Ref _ref;
  Future<void> set(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_sync', v);
    // 使缓存失效，触发读取最新值
    _ref.invalidate(autoSyncValueProvider);
  }
}

final autoSyncSetterProvider = Provider<AutoSyncSetter>((ref) {
  return AutoSyncSetter(ref);
});

// ====== 云服务配置 ======

final cloudServiceStoreProvider =
    Provider<CloudServiceStore>((_) => CloudServiceStore());

// 当前激活配置（Future，因需读 SharedPreferences）
final activeCloudConfigProvider =
    FutureProvider<CloudServiceConfig>((ref) async {
  final store = ref.watch(cloudServiceStoreProvider);
  return store.loadActive();
});

// Supabase配置(不管是否激活)
final supabaseConfigProvider = FutureProvider<CloudServiceConfig?>((ref) async {
  final store = ref.watch(cloudServiceStoreProvider);
  return store.loadSupabase();
});

// BeeCount Cloud 配置(不管是否激活)
final beecountCloudConfigProvider =
    FutureProvider<CloudServiceConfig?>((ref) async {
  final store = ref.watch(cloudServiceStoreProvider);
  return store.loadBeeCountCloud();
});

// WebDAV配置(不管是否激活)
final webdavConfigProvider = FutureProvider<CloudServiceConfig?>((ref) async {
  final store = ref.watch(cloudServiceStoreProvider);
  return store.loadWebdav();
});

// S3配置(不管是否激活)
final s3ConfigProvider = FutureProvider<CloudServiceConfig?>((ref) async {
  final store = ref.watch(cloudServiceStoreProvider);
  return store.loadS3();
});

typedef CloudServicesFactory
    = Future<({CloudProvider? provider, CloudAuthService? auth})> Function(
  CloudServiceConfig config,
);

final cloudServicesFactoryProvider = Provider<CloudServicesFactory>(
  (ref) => createCloudServices,
);

/// Owns the one active provider/auth/sync graph for the app.
class ActiveCloudRuntime {
  ActiveCloudRuntime({
    required this.config,
    required this.provider,
    required this.auth,
    required this.syncService,
    required this.identity,
    this.syncEngine,
  });

  CloudServiceConfig config;
  final CloudProvider? provider;
  final CloudAuthService auth;
  final SyncService syncService;
  final SyncEngine? syncEngine;
  final String identity;

  Future<void> Function()? _syncBindingsClose;
  Future<void>? _closeFuture;

  void installSyncBindings(Future<void> Function() close) {
    _syncBindingsClose = close;
  }

  void clearSyncBindings(Future<void> Function() close) {
    if (identical(_syncBindingsClose, close)) _syncBindingsClose = null;
  }

  void updateConfig(CloudServiceConfig next) {
    config = next;
    final beeAuth = auth;
    if (beeAuth is BeeCountCloudAuthService) {
      beeAuth.setRecoveryCredentials(
        email: next.beecountCloudEmail,
        password: next.beecountCloudPassword,
      );
    }
  }

  Future<void> close() => _closeFuture ??= _close();

  Future<void> _close() async {
    final closeBindings = _syncBindingsClose;
    _syncBindingsClose = null;
    try {
      await closeBindings?.call();
    } finally {
      try {
        await syncEngine?.dispose();
      } finally {
        await provider?.dispose();
      }
    }
  }

  static String identityFor(CloudServiceConfig config) {
    final fields = <String, Object?>{};
    switch (config.type) {
      case CloudBackendType.local:
      case CloudBackendType.icloud:
        break;
      case CloudBackendType.beecountCloud:
        fields['baseUrl'] = config.beecountCloudBaseUrl?.trim();
        fields['apiPrefix'] = config.beecountCloudApiPrefix?.trim();
        break;
      case CloudBackendType.supabase:
        fields['url'] = config.supabaseUrl;
        fields['anonKey'] = config.supabaseAnonKey;
        fields['bucket'] = config.supabaseBucket;
        break;
      case CloudBackendType.webdav:
        fields['url'] = config.webdavUrl;
        fields['username'] = config.webdavUsername;
        fields['password'] = config.webdavPassword;
        fields['remotePath'] = config.webdavRemotePath;
        break;
      case CloudBackendType.s3:
        fields['endpoint'] = config.s3Endpoint;
        fields['region'] = config.s3Region;
        fields['accessKey'] = config.s3AccessKey;
        fields['secretKey'] = config.s3SecretKey;
        fields['bucket'] = config.s3Bucket;
        fields['useSSL'] = config.s3UseSSL;
        fields['port'] = config.s3Port;
        break;
    }
    return sha256
        .convert(utf8.encode('${config.type.name}:${jsonEncode(fields)}'))
        .toString();
  }
}

final activeCloudRuntimeProvider =
    AsyncNotifierProvider<ActiveCloudRuntimeController, ActiveCloudRuntime?>(
  ActiveCloudRuntimeController.new,
);

/// Serializes config mutations and tears down the current runtime before swap.
class ActiveCloudRuntimeController extends AsyncNotifier<ActiveCloudRuntime?> {
  ActiveCloudRuntime? _runtime;
  late BeeDatabase _database;
  Future<void> _mutationQueue = Future<void>.value();
  bool _closing = false;

  @override
  Future<ActiveCloudRuntime?> build() async {
    _database = ref.read(databaseProvider);
    ref.onDispose(() {
      _closing = true;
      final old = _runtime;
      _runtime = null;
      if (old != null) unawaited(old.close());
    });
    try {
      final config = await ref.read(cloudServiceStoreProvider).loadActive();
      final runtime = await _open(config);
      if (_closing) {
        await runtime.close();
        return null;
      }
      _runtime = runtime;
      return runtime;
    } catch (error, stack) {
      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<bool> activate(CloudBackendType type) => _enqueue(() async {
        await _ensureReady();
        final store = ref.read(cloudServiceStoreProvider);
        final success = await store.activate(type);
        if (!success) return false;
        await _refreshConfigProviders(type);
        await _install(await store.loadActive());
        return true;
      });

  Future<void> saveAndActivate(CloudServiceConfig config) => _enqueue(() async {
        await _ensureReady();
        await ref.read(cloudServiceStoreProvider).saveAndActivate(config);
        await _refreshConfigProviders(config.type);
        await _install(await ref.read(cloudServiceStoreProvider).loadActive());
      });

  Future<void> saveOnly(CloudServiceConfig config) => _enqueue(() async {
        await _ensureReady();
        final store = ref.read(cloudServiceStoreProvider);
        await store.saveOnly(config);
        _invalidateConfigFor(config.type);
        final activeConfig = await store.loadActive();
        if (activeConfig.type == config.type) {
          ref.invalidate(activeCloudConfigProvider);
          final refreshed = await ref.read(activeCloudConfigProvider.future);
          await _install(refreshed);
        }
      });

  Future<void> reloadActive() => _enqueue(() async {
        await _ensureReady();
        final config = await ref.read(cloudServiceStoreProvider).loadActive();
        await _refreshConfigProviders(config.type);
        await _install(config);
      });

  Future<void> _ensureReady() async {
    if (_runtime != null) return;
    try {
      await ref.read(activeCloudRuntimeProvider.future);
    } catch (_) {
      // An invalid active configuration must not block save/activate from
      // repairing it. _install will reopen the runtime with the new config.
      if (_closing) rethrow;
      return;
    }
    if (_runtime == null || _closing) {
      throw StateError('Active cloud runtime is unavailable');
    }
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = Completer<T>();
    _mutationQueue = _mutationQueue.catchError((_) {}).then((_) async {
      try {
        result.complete(await operation());
      } catch (error, stack) {
        result.completeError(error, stack);
      }
    });
    return result.future;
  }

  Future<void> _refreshConfigProviders(CloudBackendType type) async {
    ref.invalidate(activeCloudConfigProvider);
    _invalidateConfigFor(type);
    await ref.read(activeCloudConfigProvider.future);
  }

  void _invalidateConfigFor(CloudBackendType type) {
    switch (type) {
      case CloudBackendType.local:
      case CloudBackendType.icloud:
        break;
      case CloudBackendType.beecountCloud:
        ref.invalidate(beecountCloudConfigProvider);
        break;
      case CloudBackendType.supabase:
        ref.invalidate(supabaseConfigProvider);
        break;
      case CloudBackendType.webdav:
        ref.invalidate(webdavConfigProvider);
        break;
      case CloudBackendType.s3:
        ref.invalidate(s3ConfigProvider);
        break;
    }
  }

  Future<void> _install(CloudServiceConfig config) async {
    final old = _runtime;
    if (old != null && old.identity == ActiveCloudRuntime.identityFor(config)) {
      old.updateConfig(config);
      state = AsyncData(old);
      return;
    }

    if (old?.syncEngine != null) {
      await GitHubTokenStore.setSyncedWithCloud(false);
    }

    state = const AsyncLoading();
    _runtime = null;
    try {
      await old?.close();
      final next = await _open(config);
      if (_closing) {
        await next.close();
        return;
      }
      _runtime = next;
      state = AsyncData(next);
    } catch (error, stack) {
      state = AsyncError(error, stack);
      Error.throwWithStackTrace(error, stack);
    }
  }

  Future<ActiveCloudRuntime> _open(CloudServiceConfig config) async {
    await ref.read(activeCloudConfigProvider.future);
    final db = _database;
    final repo = ref.read(repositoryProvider);

    if (!config.valid || config.type == CloudBackendType.local) {
      return ActiveCloudRuntime(
        config: config,
        provider: null,
        auth: NoopAuthService(),
        syncService: LocalOnlySyncService(),
        identity: ActiveCloudRuntime.identityFor(config),
      );
    }

    final services = await ref.read(cloudServicesFactoryProvider)(config);
    final provider = services.provider;
    final auth = services.auth ?? NoopAuthService();
    if (provider == null) {
      return ActiveCloudRuntime(
        config: config,
        provider: null,
        auth: auth,
        syncService: LocalOnlySyncService(),
        identity: ActiveCloudRuntime.identityFor(config),
      );
    }

    try {
      if (provider is BeeCountCloudProvider) {
        final beeAuth = provider.auth;
        if (beeAuth is BeeCountCloudAuthService) {
          beeAuth.setRecoveryCredentials(
            email: config.beecountCloudEmail,
            password: config.beecountCloudPassword,
          );
        }
        try {
          // Local-First: read the already-restored local session without
          // blocking runtime startup on a network token refresh or login.
          final user = beeAuth is BeeCountCloudAuthService
              ? beeAuth.cachedCurrentUser
              : await beeAuth.currentUser;
          if (user != null) {
            logger.info(
                'CloudSync', 'BeeCount Cloud session ready: ${user.email}');
          } else if ((config.beecountCloudEmail ?? '').isNotEmpty) {
            logger.info('CloudSync', 'BeeCount Cloud 未登录,等首次 API 触发恢复');
          }
        } catch (error, stack) {
          logger.warning(
              'CloudSync', 'BeeCount Cloud 初始 currentUser 失败: $error', stack);
        }
        final engine = SyncEngine(
          db: db,
          provider: provider,
          changeTracker: ref.read(_changeTrackerProvider),
          repo: repo,
        );
        return ActiveCloudRuntime(
          config: config,
          provider: provider,
          auth: beeAuth,
          syncService: engine,
          syncEngine: engine,
          identity: ActiveCloudRuntime.identityFor(config),
        );
      }

      return ActiveCloudRuntime(
        config: config,
        provider: provider,
        auth: auth,
        syncService: TransactionsSyncManager(
          config: config,
          db: db,
          repo: repo,
          provider: provider,
        ),
        identity: ActiveCloudRuntime.identityFor(config),
      );
    } catch (_) {
      await provider.dispose();
      rethrow;
    }
  }
}

final authServiceProvider = FutureProvider<CloudAuthService>((ref) async {
  final runtime = await ref.watch(activeCloudRuntimeProvider.future);
  return runtime?.auth ?? NoopAuthService();
});

// 防重入锁：避免 Provider 重建导致多个自动同步并发执行
bool _autoSyncInProgress = false;

/// `ai_config` 远端下行事件的处理结果。
enum AiConfigRemoteApplyOutcome {
  /// 本地非 dirty 且无在途推送，已将远端 `ai_config` 应用到本地并触发刷新回调。
  applied,

  /// 当前存在在途推送（或会话已切换），跳过远端旧快照覆盖。
  skippedInFlight,

  /// 存在持久化本地未同步修改，跳过远端旧快照覆盖并立即触发本机最新快照补推。
  skippedDirty,
}

/// `ai_config` 同步协调器：维护本地持久化离线脏标记与在途推送保护。
///
/// 职责边界：
/// - 本地 `AIProviderManager.onConfigChanged` 触发时，同步递增变更代数
///   [_localMutationGen]、持久化 [dirtyPrefsKey] 为 `true` 并串行推送最新快照；
/// - 仅在推送成功且推送结束后 `_localMutationGen` 未再次递增（无并发新修改）、
///   且未发生登出/切号时，才将 [dirtyPrefsKey] 置为 `false`；
/// - 远端 `ProfileField.aiConfig` 下行到达时，若存在在途推送或本地 dirty，
///   严禁用远端旧快照覆盖本机修改；若非在途则立即补推本机最新快照。
class AiConfigSyncCoordinator {
  AiConfigSyncCoordinator({
    required Future<bool> Function(Map<String, dynamic> snapshot) pushAiConfig,
    Future<SharedPreferences> Function()? getPreferences,
    Future<Map<String, dynamic>> Function()? snapshotForSync,
    Future<void> Function(Map<String, dynamic> config)? applyFromServer,
    void Function()? onRemoteApplied,
    String? Function()? readAccountScope,
  })  : _pushAiConfig = pushAiConfig,
        _getPreferences = getPreferences ?? SharedPreferences.getInstance,
        _snapshotForSync = snapshotForSync ?? AIProviderManager.snapshotForSync,
        _applyFromServer = applyFromServer ?? AIProviderManager.applyFromServer,
        _onRemoteApplied = onRemoteApplied,
        _readAccountScope = readAccountScope;

  /// 本地持久化脏标记 key（`bool`）。
  static const String dirtyPrefsKey = 'ai_config_sync_dirty_v1';

  /// 脏标记归属账号范围 key（避免账号 A 离线修改在切号后污染账号 B）。
  static const String dirtyAccountPrefsKey = 'ai_config_sync_dirty_account_v1';

  final Future<bool> Function(Map<String, dynamic> snapshot) _pushAiConfig;
  final Future<SharedPreferences> Function() _getPreferences;
  final Future<Map<String, dynamic>> Function() _snapshotForSync;
  final Future<void> Function(Map<String, dynamic> config) _applyFromServer;
  final void Function()? _onRemoteApplied;
  final String? Function()? _readAccountScope;

  int _localMutationGen = 0;
  int _sessionEpoch = 0;
  bool _pushInFlight = false;
  Object? _activePushToken;
  Future<bool>? _activePushFuture;
  bool? _dirtyInMemory;
  String? _dirtyInMemoryScope;
  Future<void> _prefsWriteQueue = Future<void>.value();

  /// 当前本地变更代数（仅递增）。
  int get localMutationGen => _localMutationGen;

  /// 当前是否存在正在推送到云端的 `ai_config` 请求。
  bool get isPushInFlight => _pushInFlight;

  Future<void> _enqueuePrefsWrite(Future<void> Function() op) {
    final next = _prefsWriteQueue.then((_) => op());
    _prefsWriteQueue =
        next.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return next;
  }

  bool _accountChanged(String? expectedScope) {
    final reader = _readAccountScope;
    if (reader == null) return false;
    return reader() != expectedScope;
  }

  Future<void> _clearStaleAccountDirty() {
    _dirtyInMemory = false;
    _dirtyInMemoryScope = null;
    final epoch = _sessionEpoch;
    final gen = _localMutationGen;
    return _enqueuePrefsWrite(() async {
      if (_sessionEpoch != epoch || _localMutationGen != gen) return;
      try {
        final prefs = await _getPreferences();
        await prefs.setBool(dirtyPrefsKey, false);
        await prefs.remove(dirtyAccountPrefsKey);
      } catch (e, st) {
        logger.warning('CloudSync', 'AI 配置清理跨账号脏标记失败: $e', st);
      }
    });
  }

  /// 检查当前账号下是否存在未推送的本地 `ai_config` 修改。
  ///
  /// 若持久化脏标记归属其他账号/云实例，自动清理并返回 `false`。
  Future<bool> isDirty() async {
    await _prefsWriteQueue;
    final currentScope = _readAccountScope?.call();
    if (_dirtyInMemory == true) {
      if (_dirtyInMemoryScope != null &&
          currentScope != null &&
          _dirtyInMemoryScope != currentScope) {
        await _clearStaleAccountDirty();
        return false;
      }
      return true;
    }
    final prefs = await _getPreferences();
    if (prefs.getBool(dirtyPrefsKey) != true) return false;
    final storedScope = prefs.getString(dirtyAccountPrefsKey);
    if (storedScope != null &&
        storedScope.isNotEmpty &&
        currentScope != null &&
        storedScope != currentScope) {
      await _clearStaleAccountDirty();
      return false;
    }
    return true;
  }

  /// 若持久化脏标记归属其他账号/云实例，立即清理以免跨账号污染。
  Future<void> clearDirtyIfAccountMismatch() async {
    final currentScope = _readAccountScope?.call();
    if (currentScope == null) return;
    await _prefsWriteQueue;
    final prefs = await _getPreferences();
    if (prefs.getBool(dirtyPrefsKey) != true) return;
    final storedScope = prefs.getString(dirtyAccountPrefsKey);
    if (storedScope != null &&
        storedScope.isNotEmpty &&
        storedScope != currentScope) {
      await _clearStaleAccountDirty();
    }
  }

  /// 登出或切号时清理本地脏标记，并使上一会话的在途推送脱离当前协调器状态。
  Future<void> clearDirty() {
    _sessionEpoch++;
    _dirtyInMemory = false;
    _dirtyInMemoryScope = null;
    _pushInFlight = false;
    _activePushToken = null;
    _activePushFuture = null;
    final epoch = _sessionEpoch;
    final gen = _localMutationGen;
    return _enqueuePrefsWrite(() async {
      if (_sessionEpoch != epoch || _localMutationGen != gen) return;
      try {
        final prefs = await _getPreferences();
        await prefs.setBool(dirtyPrefsKey, false);
        await prefs.remove(dirtyAccountPrefsKey);
      } catch (e, st) {
        logger.warning('CloudSync', 'AI 配置清除脏标记失败: $e', st);
      }
    });
  }

  /// 本地 `ai_config` 发生变化时调用：
  /// 同步递增 [_localMutationGen]、持久化 dirty=true 并触发推送。
  Future<bool> onLocalConfigChanged() {
    final scope = _readAccountScope?.call();
    if (_readAccountScope != null && scope == null) {
      return Future<bool>.value(false);
    }
    final gen = ++_localMutationGen;
    final epoch = _sessionEpoch;
    _dirtyInMemory = true;
    _dirtyInMemoryScope = scope;
    final dirtyWritten = _enqueuePrefsWrite(() async {
      if (_sessionEpoch != epoch || _localMutationGen < gen) return;
      try {
        final prefs = await _getPreferences();
        await prefs.setBool(dirtyPrefsKey, true);
        if (scope != null && scope.isNotEmpty) {
          await prefs.setString(dirtyAccountPrefsKey, scope);
        } else {
          await prefs.remove(dirtyAccountPrefsKey);
        }
      } catch (e, st) {
        logger.warning('CloudSync', 'AI 配置写入脏标记失败: $e', st);
      }
    });
    final existing = _activePushFuture;
    if (existing != null) {
      return Future.wait<Object?>([dirtyWritten, existing])
          .then((results) => results[1] as bool);
    }
    return _startPushDrain(epoch: epoch, expectedScope: scope);
  }

  /// 补推本地最新 `snapshotForSync()` 到云端。
  ///
  /// 默认仅在本地为 dirty 时推送；[force] 为 true 时用于服务端 `ai_config` 为空的
  /// 首次对账上传。若已有在途推送，直接复用在途 Future 避免并发乱序覆盖。
  Future<bool> pushPending({bool force = false}) async {
    final existing = _activePushFuture;
    if (existing != null) {
      return existing;
    }
    if (!force && !await isDirty()) {
      return false;
    }
    final concurrent = _activePushFuture;
    if (concurrent != null) {
      return concurrent;
    }
    final scope = _readAccountScope?.call();
    if (_readAccountScope != null && scope == null) {
      return false;
    }
    return _startPushDrain(epoch: _sessionEpoch, expectedScope: scope);
  }

  Future<bool> _startPushDrain({
    required int epoch,
    required String? expectedScope,
  }) {
    final token = Object();
    _pushInFlight = true;
    _activePushToken = token;
    final future = _drainPush(
      epoch: epoch,
      expectedScope: expectedScope,
      token: token,
    );
    _activePushFuture = future;
    return future;
  }

  Future<bool> _drainPush({
    required int epoch,
    required String? expectedScope,
    required Object token,
  }) async {
    try {
      while (true) {
        await _prefsWriteQueue;
        if (_sessionEpoch != epoch || _accountChanged(expectedScope)) {
          return false;
        }
        final genAtStart = _localMutationGen;
        final snapshot = await _snapshotForSync();
        if (_sessionEpoch != epoch || _accountChanged(expectedScope)) {
          return false;
        }
        final pushed = await _pushAiConfig(snapshot);
        if (!pushed) {
          return false;
        }
        if (_sessionEpoch != epoch || _accountChanged(expectedScope)) {
          return false;
        }
        if (_localMutationGen != genAtStart) {
          // 推送在途期间发生新的本地修改：不清除 dirty，继续串行补推最新快照。
          continue;
        }
        _dirtyInMemory = false;
        _dirtyInMemoryScope = null;
        await _enqueuePrefsWrite(() async {
          if (_sessionEpoch != epoch || _localMutationGen != genAtStart) {
            return;
          }
          try {
            final prefs = await _getPreferences();
            await prefs.setBool(dirtyPrefsKey, false);
            await prefs.remove(dirtyAccountPrefsKey);
          } catch (e, st) {
            logger.warning('CloudSync', 'AI 配置清除脏标记失败: $e', st);
          }
        });
        if (_localMutationGen != genAtStart &&
            _sessionEpoch == epoch &&
            !_accountChanged(expectedScope)) {
          continue;
        }
        return true;
      }
    } catch (e, st) {
      logger.warning('CloudSync', 'AI 配置推送失败 (non-blocking): $e', st);
      return false;
    } finally {
      if (identical(_activePushToken, token)) {
        _pushInFlight = false;
        _activePushToken = null;
        _activePushFuture = null;
      }
    }
  }

  /// 处理来自 `syncMyProfile` 或 WS `profile_change` 的远端 `ai_config` 下行。
  Future<AiConfigRemoteApplyOutcome> handleRemoteAiConfig(
    Map<String, dynamic> remoteConfig,
  ) async {
    if (isPushInFlight) {
      logger.info(
        'CloudSync',
        'skip server ai_config while local push is in flight',
      );
      return AiConfigRemoteApplyOutcome.skippedInFlight;
    }
    final genBefore = _localMutationGen;
    final epochBefore = _sessionEpoch;
    final dirty = await isDirty();

    if (isPushInFlight) {
      logger.info(
        'CloudSync',
        'skip server ai_config: local push started during dirty check',
      );
      return AiConfigRemoteApplyOutcome.skippedInFlight;
    }
    if (dirty || _dirtyInMemory == true || _localMutationGen != genBefore) {
      logger.info(
        'CloudSync',
        'skip server ai_config because local ai_config is dirty; pushing local snapshot',
      );
      await pushPending();
      return AiConfigRemoteApplyOutcome.skippedDirty;
    }
    if (_sessionEpoch != epochBefore) {
      return AiConfigRemoteApplyOutcome.skippedInFlight;
    }

    await _applyFromServer(remoteConfig);
    try {
      _onRemoteApplied?.call();
    } catch (e, st) {
      logger.warning('CloudSync', 'AI 配置 apply 后 UI bump 失败: $e', st);
    }
    return AiConfigRemoteApplyOutcome.applied;
  }
}

AiConfigSyncCoordinator? _activeAiConfigSyncCoordinator;
BeeCountCloudProvider? _activeAiConfigCloudProvider;

String? _aiConfigAccountScopeForCloud(
  BeeCountCloudProvider cloud, {
  String? fallbackUserId,
}) {
  final auth = cloud.auth;
  final authUserId =
      auth is BeeCountCloudAuthService ? auth.currentUserId : null;
  final userId = (authUserId != null && authUserId.isNotEmpty)
      ? authUserId
      : (fallbackUserId != null && fallbackUserId.isNotEmpty
          ? fallbackUserId
          : null);
  if (userId == null) return null;
  final base = (cloud.baseUrl ?? '').trim().replaceAll(RegExp(r'/+$'), '');
  final prefix = (cloud.apiPrefix ?? '/api/v1')
      .split('/')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('/');
  return sha256.convert(utf8.encode('$base/$prefix#$userId')).toString();
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final runtimeAsync = ref.watch(activeCloudRuntimeProvider);
  if (!runtimeAsync.hasValue || runtimeAsync.value == null) {
    return LocalOnlySyncService();
  }
  final runtime = runtimeAsync.value!;
  final engine = runtime.syncEngine;
  if (engine != null) {
    final db = ref.read(databaseProvider);
    var closed = false;

    final aiConfigCoordinator = AiConfigSyncCoordinator(
      pushAiConfig: (snapshot) async {
        if (closed) return false;
        final cloud = await ref.read(beecountCloudProviderInstance.future);
        if (cloud == null || closed) return false;
        await cloud.updateMyProfileAiConfig(aiConfig: snapshot);
        logger.info('CloudSync', 'AI 配置已推送到 server');
        return true;
      },
      onRemoteApplied: () {
        if (closed) return;
        ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
        ref
            .read(aiProviderListForCapabilityRefreshProvider.notifier)
            .state++;
        ref.read(aiProviderListRefreshProvider.notifier).state++;
        ref.invalidate(aiConfigProvider);
        ref.invalidate(aiAssistantEnabledProvider);
        // 用 reload() 重读本地 prefs 而非 invalidate：后者会重建 notifier,
        // 期间设置页会短暂闪回默认值；reload 原地刷新更平滑。
        ref.read(voiceBillingSettingsProvider.notifier).reload();
      },
      readAccountScope: () => _aiConfigAccountScopeForCloud(engine.provider),
    );
    _activeAiConfigSyncCoordinator = aiConfigCoordinator;
    _activeAiConfigCloudProvider = engine.provider;

    // 登出/切号清理 ai_config 脏标记与 GitHub 云同步标记，避免账号 A 状态污染账号 B。
    var githubPushInFlight = 0;
    var githubSessionEpoch = 0;
    Future<void> githubPushQueue = Future<void>.value();
    Future<void> pendingGitHubRemoteApply = Future<void>.value();

    final cloudAuth = runtime.auth;
    var lastAuthUserId = cloudAuth is BeeCountCloudAuthService
        ? cloudAuth.currentUserId
        : null;
    final authStateSub = cloudAuth.authStateChanges.listen((user) {
      final nextUserId = user?.id;
      if (lastAuthUserId != null && nextUserId != lastAuthUserId) {
        githubSessionEpoch++;
        unawaited(aiConfigCoordinator.clearDirty());
        unawaited(GitHubTokenStore.setSyncedWithCloud(false));
      } else if (nextUserId == null) {
        githubSessionEpoch++;
        unawaited(GitHubTokenStore.setSyncedWithCloud(false));
      } else {
        unawaited(aiConfigCoordinator.clearDirtyIfAccountMismatch());
      }
      lastAuthUserId = nextUserId;
    });

    // 版本匹配守护：仅在触发必须档（低于 min 版本）时暂停云同步，本地记账不受影响。
    engine.versionGuard = () async {
      final runtimeBlock = ref.read(cloudVersionRuntimeBlockProvider);
      if (runtimeBlock != null && runtimeBlock.isBlocking) {
        return runtimeBlock;
      }
      try {
        return await ref
            .read(cloudVersionCompatibilityProvider.future)
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        return null;
      }
    };
    engine.onUpgradeRequired = (compatibility) {
      ref.read(cloudVersionRuntimeBlockProvider.notifier).state = compatibility;
    };

    // PR 2/3:订阅 SyncEvent stream 替代 7 个 callback 绑定。
    //
    // SyncEngine 完全不知道 Riverpod / widget 存在,只往 events stream 写;
    // 本 listener 把事件 dispatch 到对应的 provider bump / invalidate。
    //
    // 直接订阅 `engine.events` 而不是走 [syncEventStreamProvider] —— 否则会跟
    // syncServiceProvider 形成循环依赖(syncEventStreamProvider 需要 watch
    // syncServiceProvider 拿 engine,syncServiceProvider 又 listen
    // syncEventStreamProvider,运行时 Riverpod 抛 CircularDependencyError)。
    // syncEventStreamProvider 仍然存在,留给 UI/测试直接订阅 SyncEvent 用,
    // 跟本 listener 互不冲突。
    //
    // 历史背景(原 callback 注释保留意图):
    //   - PullCompleted:每次 auto-pull 都 fire(含空 pull),用于刷新各域 tick;
    //     `sharedResourceRefreshProvider` 故意不在这里 bump 避免 home 全局刷新,
    //     它走单独的 SharedResourceChanged event。
    //   - SharedResourceChanged:Owner 共享资源(分类/账户/标签)变了,Editor 端
    //     SharedLedger* 镜像表已更新,UI 应重建。
    //   - AvatarChanged:只在真下载新头像时 fire,不是每次 pull 都触发,避免
    //     冷启动头像闪一下。
    //   - ProfileFieldApplied:server 下来的 theme/income/appearance/aiConfig
    //     回写本地 Riverpod state + SharedPreferences。
    final eventSub = engine.events.listen((event) {
      switch (event) {
        case PullCompleted(:final applied):
          // pulled=0 是大量"空 sync"场景的常态:WS 重连、connectivity 恢复、
          // 自我推送回声被过滤掉、profile_change 触发的 pull、新设备首次绑定
          // 后又被触发的 sync 等等。这些场景下没有任何实质数据变化,如果照样
          // bump 一堆 refresh tick → home/统计/预算/StreamBuilder 全部 cascade
          // rebuild,体感就是"莫名其妙首页全量刷一次"。
          //
          // 真有数据被 apply 时(applied > 0)才走完整刷新链。
          if (applied == 0) break;
          // 同步 bump — 跟 PR3 前的 onAutoPullCompleted callback 等价。配合
          // SyncEngine 的 broadcast(sync: true),listener 收到 emit 后立即同步
          // 执行 state 变更,Flutter framework 把所有 markNeedsBuild 合并到当前
          // 帧的同一次 rebuild,不会跨帧 cascade。
          ref.read(syncStatusRefreshProvider.notifier).state++;
          ref.read(ledgerListRefreshProvider.notifier).state++;
          // currentLedgerProvider 已是 StreamProvider(Drift watch 自动推送),
          // 此 invalidate 仅作防御性重订阅(如流曾进入 error 态),正常路径冗余无害。
          ref.invalidate(currentLedgerProvider);
          ref.read(syncGenerationProvider.notifier).state++;
          ref.read(statsRefreshProvider.notifier).state++;
          ref.read(budgetRefreshProvider.notifier).state++;
          ref.read(tagListRefreshProvider.notifier).state++;
          ref.read(calendarRefreshProvider.notifier).state++;
          ref.read(attachmentListRefreshProvider.notifier).state++;
          // 切到 Stream 模式 — 否则 Drift 已更新但 TransactionList 仍用
          // Splash 阶段 cache 住的 accountName。不清 cachedTransactionsProvider:
          // 切到 stream 模式后 cache 不再被读取,留旧值给到 stream 推送之前
          // 平滑过渡。
          ref.read(homeSwitchToStreamProvider.notifier).state++;
        case PushCompleted(:final pushed):
          // 本地变更已上传到 server:同步状态从「本地有更新」→「已同步」。
          // 只 bump syncStatusRefresh —— 「我的」页和账本卡片的同步状态都走
          // syncStatusProvider 单独获取(见 ledger_card 注释),它 watch
          // syncStatusRefresh 即会重算。push 不改本地展示数据,不需要账本列表
          // /统计等全域 cascade。
          if (pushed > 0) {
            ref.read(syncStatusRefreshProvider.notifier).state++;
          }
        case SharedResourceChanged():
          ref.read(sharedResourceRefreshProvider.notifier).state++;
        case AvatarChanged():
          ref.read(avatarRefreshProvider.notifier).state++;
        case ProfileFieldApplied(:final field, :final value):
          switch (field) {
            case ProfileField.themeColor:
              _applyThemeColorFromServer(ref, value as String);
            case ProfileField.incomeColor:
              _applyIncomeColorFromServer(ref, value as bool);
            case ProfileField.appearance:
              final appearance = value as Map<String, dynamic>;
              if (appearance.isNotEmpty) {
                _applyAppearanceFromServer(ref, appearance);
              }
              unawaited(ref
                  .read(recordingCategorySortProvider.notifier)
                  .applyCloudAppearance(engine.provider, appearance));
            case ProfileField.displayName:
              _applyDisplayNameFromServer(ref, value as String);
            case ProfileField.primaryCurrency:
              unawaited(_applyBaseCurrencyFromServer(ref, value as String));
            case ProfileField.aiConfig:
              unawaited(aiConfigCoordinator.handleRemoteAiConfig(
                  value as Map<String, dynamic>));
            case ProfileField.githubCommunity:
              if (githubPushInFlight > 0) {
                logger.info(
                  'CloudSync',
                  'skip server github_community while local push is in flight',
                );
                break;
              }
              final applyFuture = ref
                  .read(githubCommunityProvider.notifier)
                  .applyFromServer(value as Map<String, dynamic>?);
              pendingGitHubRemoteApply = pendingGitHubRemoteApply
                  .catchError((_) {})
                  .then((_) => applyFuture);
              unawaited(applyFuture);
          }
      }
    });

    // 让 SyncEngine 在 WS 重连 / 网络恢复触发 auto sync 时能拿到当前 ledgerId
    engine.ledgerIdResolver = () {
      final id = ref.read(currentLedgerIdProvider);
      return id > 0 ? id.toString() : '';
    };

    // AI 配置变更时标记本地持久化脏状态并推到 server（含在途保护与并发修改代数校验）。
    // 包含 providers / binding / custom_prompt / strategy / 语音 / 思考偏好等；
    // 调用在 AIProviderManager / 思考设置 / 语音设置的 save 点。
    void onAiConfigChanged() {
      unawaited(aiConfigCoordinator.onLocalConfigChanged());
    }

    AIProviderManager.onConfigChanged = onAiConfigChanged;

    // GitHub 社区只读令牌 / 荣誉档案 / 展示偏好变更时，异步串行推送到 BeeCount Cloud。
    void onGitHubCommunityChanged({required bool cleared}) {
      if (closed) return;
      final epoch = githubSessionEpoch;
      githubPushInFlight++;
      githubPushQueue = githubPushQueue.catchError((_) {}).then((_) async {
        try {
          if (closed || githubSessionEpoch != epoch) return;
          final cloud = await ref.read(beecountCloudProviderInstance.future);
          if (cloud == null || closed || githubSessionEpoch != epoch) return;
          if (cleared) {
            await cloud.updateMyProfileGitHubCommunity(
              githubCommunity: const <String, dynamic>{},
            );
            if (closed || githubSessionEpoch != epoch) return;
            await GitHubTokenStore.setSyncedWithCloud(true);
            logger.info('CloudSync', 'GitHub 社区配置已从云端清空');
            return;
          }
          final snapshot = await GitHubTokenStore.snapshotForSync();
          if (snapshot == null || closed || githubSessionEpoch != epoch) return;
          await cloud.updateMyProfileGitHubCommunity(
            githubCommunity: snapshot,
          );
          if (closed || githubSessionEpoch != epoch) return;
          await GitHubTokenStore.setSyncedWithCloud(true);
          logger.info('CloudSync', 'GitHub 社区配置已推送到 server');
        } catch (e, st) {
          logger.warning(
            'CloudSync',
            'GitHub 社区配置推送失败 (non-blocking): $e',
            st,
          );
        } finally {
          githubPushInFlight--;
        }
      });
      unawaited(githubPushQueue);
    }

    GitHubCommunityNotifier.onCommunityChanged = onGitHubCommunityChanged;

    engine.startListeningRealtime();

    // §7 共享账本兜底:切账本时(尤其是切回共享账本时)触发一次 sync。
    // 用户报告"切到自己账本再切回来 WS 不同步" — 实际可能 WS 还在但
    // pull 漏了或某次 ws 推送漏了。这里 ref.listen 切账本就主动同步,
    // 跟 _scheduleAutoSync 的 2 秒防抖叠加可以兜住绝大多数边界。
    ref.listen<int>(currentLedgerIdProvider, (prev, next) {
      if (prev == next || next <= 0) return;
      logger.info('SyncProvider',
          'ledger switched $prev → $next, schedule auto sync as fallback');
      engine.triggerAutoSync(reason: 'ledger_switched');
    });

    // 反应式同步触发器:监听 local_changes 表,任何 mutation 写进未推送
    // 行都会自动调度 sync。把"是否触发同步"的责任完全转移到"是否记录
    // 变更"——后者是数据层的天然职责。详见 sync_coordinator.dart 的注释。
    final coordinator = SyncCoordinator(db: db, engine: engine);
    coordinator.start();

    // 监听网络连接状态：从"无网"恢复时触发一次 sync 把离线累积的
    // local_changes 推出去。SyncEngine 内部有 2 秒防抖，WS 重连和 connectivity
    // 恢复几乎同时命中时最终只会触发 1 次 sync。
    Timer? connectivityDebounce;
    final connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (!online) {
        logger.info('SyncProvider', 'connectivity 变为离线, 不触发 sync');
        return;
      }
      // 这里也加一层防抖：WiFi ↔ 移动网络快速切换时 OS 会连打多条事件。
      connectivityDebounce?.cancel();
      connectivityDebounce = Timer(const Duration(milliseconds: 500), () {
        logger.info('SyncProvider', 'connectivity 恢复, 触发 auto sync');
        engine.triggerAutoSync(reason: 'connectivity_restored');
        unawaited(aiConfigCoordinator.pushPending());
      });
    });

    // Runtime 关闭时先停止触发源，再关闭 engine 和 provider。
    Future<void>? closeFuture;
    Future<void> closeBindings() => closeFuture ??= () async {
          if (closed) return;
          closed = true;
          if (identical(_activeAiConfigSyncCoordinator, aiConfigCoordinator)) {
            _activeAiConfigSyncCoordinator = null;
            _activeAiConfigCloudProvider = null;
          }
          if (identical(AIProviderManager.onConfigChanged, onAiConfigChanged)) {
            AIProviderManager.onConfigChanged = null;
          }
          if (identical(
            GitHubCommunityNotifier.onCommunityChanged,
            onGitHubCommunityChanged,
          )) {
            GitHubCommunityNotifier.onCommunityChanged = null;
          }
          connectivityDebounce?.cancel();
          coordinator.dispose();
          await Future.wait<void>([
            eventSub.cancel(),
            authStateSub.cancel(),
            connectivitySubscription.cancel(),
          ]);
        }();
    runtime.installSyncBindings(closeBindings);
    ref.onDispose(() {
      unawaited(closeBindings().whenComplete(
        () => runtime.clearSyncBindings(closeBindings),
      ));
    });

    // Profile（含头像）同步和 ledger 同步解耦：新设备首次登录时，用户可能还
    // 没有任何 ledger，`engine.sync(ledgerId)` 因此会被短路，之前的头像同步
    // 代码夹在 sync() 内部永远跑不到。这里直接 fire-and-forget 拉一次 profile。
    // pull 完成后调一次 reconcileProfileToServer,把"server 上缺而本地有"的
    // 字段补推上去(theme / income / appearance / ai_config) —— 用户之前
    // 一直用 A,升级到带同步的版本时本地早就有配置,server 却是空的。
    Future(() async {
      await aiConfigCoordinator.clearDirtyIfAccountMismatch();
      if (closed) return;
      // avatar bump 走 engine.onAvatarChanged 回调,不再用 changed 兜底
      // (changed=true 包含 theme/income/appearance/ai 等任意字段被 apply,
      // 不只是头像,会引发头像组件无谓重渲)。
      await engine.syncMyProfile();
      if (closed) return;
      await pendingGitHubRemoteApply.catchError((_) {});
      if (closed) return;
      await reconcileProfileToServer(
        cloudProviderFuture: ref.read(beecountCloudProviderInstance.future),
        currentThemeColor: ref.read(primaryColorProvider),
        currentIncomeIsRed: ref.read(incomeExpenseColorSchemeProvider),
        currentHeaderStyle: ref.read(headerDecorationStyleProvider),
        currentCompactAmount: ref.read(compactAmountProvider),
        currentShowTransactionTime: ref.read(showTransactionTimeProvider),
        currentDisplayName: ref.read(displayNameProvider),
        currentHeaderSkin: ref.read(headerSkinProvider),
        currentNoteDisplayMode: ref.read(noteDisplayModeProvider),
        currentNoteHistoryScope: ref.read(noteHistoryScopeProvider).name,
        currentNoteHistorySort: ref.read(noteHistorySortProvider).name,
        currentNoteHistoryLimit: ref.read(noteHistoryLimitProvider),
        currentRecordingCategorySort:
            ref.read(recordingCategorySortProvider.notifier).configuredSort?.name,
        aiConfigCoordinator: aiConfigCoordinator,
      );
    });

    Future<Set<String>> registeredLedgerSyncIds() async =>
        (await db.select(db.ledgers).get())
            .map((ledger) => ledger.syncId)
            .whereType<String>()
            .where((syncId) => syncId.isNotEmpty)
            .toSet();

    // 只水合本次发现的账本。全局历史重放会覆盖其他账本已确认的新状态，
    // 而 server 过滤掉本设备回声后，重放也无法补回本设备的最新写入。
    Future<void> hydrateNewLedgers(Set<String> existingSyncIds) async {
      final newSyncIds =
          (await registeredLedgerSyncIds()).difference(existingSyncIds);
      if (existingSyncIds.isEmpty && newSyncIds.isNotEmpty) {
        // With no previously registered ledger, consume the account's ordinary
        // delta first. A subsequent scoped snapshot can supply history omitted
        // by device filtering and is authoritative for its own ledger.
        try {
          await engine.pull('');
        } catch (e, st) {
          logger.warning('SyncProvider', '首次拉取增量失败，继续恢复账本快照: $e', st);
        }
      }
      for (final syncId in newSyncIds) {
        try {
          final hydrated = await engine.hydrateLedgerFromServer(syncId);
          logger.info('SyncProvider', '新账本 $syncId 水合 $hydrated 条交易/预算');
        } catch (e, st) {
          logger.warning('SyncProvider', '新账本 $syncId 水合失败: $e', st);
        }
      }
    }

    // Bootstrap 串行：必须等 `syncLedgersFromServer` 完成（把 A 的账本 2/3/…
    // 插入到 B 本地 ledgers 表）之后，再触发 `engine.sync()` 的 pull。否则
    // pull 到的 tx change 里的 ledger_id 在 B 本地还找不到对应的 ledger 行，
    // 就会被 fallback 成错位的 int id，导致"A 的账本 2 历史交易拉到 B 后
    // 挂到错位或不存在的账本"。
    final currentLedgerId = ref.read(currentLedgerIdProvider);
    logger.info('SyncProvider', 'SyncEngine 就绪, ledgerId=$currentLedgerId');
    if (currentLedgerId > 0 && !_autoSyncInProgress) {
      _autoSyncInProgress = true;
      Future(() async {
        try {
          // Step 1: 先拉账本列表，保证所有 A 的账本已经在 B 本地落库
          try {
            final existingSyncIds = await registeredLedgerSyncIds();
            final newLedgerCount = await engine.syncLedgersFromServer();
            if (newLedgerCount > 0) {
              ref.read(ledgerListRefreshProvider.notifier).state++;
              logger.info('SyncProvider', '从 server 拉回 $newLedgerCount 个新账本');
              await hydrateNewLedgers(existingSyncIds);
            }
          } catch (e, st) {
            logger.warning('SyncProvider', 'syncLedgersFromServer 失败: $e', st);
          }

          // Step 2: 账本就绪后再跑全量同步。sync() 的 pull 里每条 tx change
          // 都能按 ledger_sync_id / 本地 id fallback 正确映射。
          logger.info('SyncProvider', '开始自动同步 ledger=$currentLedgerId');
          final result =
              await engine.sync(ledgerId: currentLedgerId.toString());
          if (result.hasError) {
            logger.error('SyncProvider', '自动同步返回错误: ${result.error}');
          } else {
            logger.info('SyncProvider',
                '自动同步成功: pushed=${result.pushed}, pulled=${result.pulled}');
          }
          ref.read(syncStatusRefreshProvider.notifier).state++;
          ref.read(ledgerListRefreshProvider.notifier).state++;
          ref.read(syncGenerationProvider.notifier).state++;
          ref.read(statsRefreshProvider.notifier).state++;
          ref.read(budgetRefreshProvider.notifier).state++;
          ref.read(tagListRefreshProvider.notifier).state++;
          ref.read(calendarRefreshProvider.notifier).state++;
          ref.read(homeSwitchToStreamProvider.notifier).state++;
          ref.read(cachedTransactionsProvider.notifier).state = null;
          // 不再无条件 bump avatarRefreshProvider — engine.onAvatarChanged
          // 只在真下载头像时触发,避免每次 bootstrap 闪一次头像。
          ref.read(lastSyncErrorProvider.notifier).state = result.error;
        } catch (e, st) {
          logger.error('SyncProvider', '自动同步异常', e, st);
          ref.read(lastSyncErrorProvider.notifier).state = e.toString();
        } finally {
          _autoSyncInProgress = false;
        }
      });
    } else if (currentLedgerId > 0 && _autoSyncInProgress) {
      logger.info('SyncProvider', '自动同步已在执行中，跳过重复触发');
    } else {
      // 没有 current ledger（一般不会发生）。单独拉一次账本列表兜底。
      Future(() async {
        try {
          final existingSyncIds = await registeredLedgerSyncIds();
          final inserted = await engine.syncLedgersFromServer();
          if (inserted > 0) {
            ref.read(ledgerListRefreshProvider.notifier).state++;
            logger.info('SyncProvider', '从 server 拉回 $inserted 个新账本');
            await hydrateNewLedgers(existingSyncIds);
          }
        } catch (e, st) {
          logger.warning('SyncProvider', 'syncLedgersFromServer 失败: $e', st);
        }
      });
    }

    return engine;
  }

  return runtime.syncService;
});

/// 已初始化的 BeeCountCloudProvider 实例
/// 用于 SyncEngine 和其他需要直接访问 BeeCount Cloud API 的场景
final beecountCloudProviderInstance =
    FutureProvider<BeeCountCloudProvider?>((ref) async {
  final runtime = await ref.watch(activeCloudRuntimeProvider.future);
  final provider = runtime?.provider;
  return provider is BeeCountCloudProvider ? provider : null;
});

/// 当前运行的 App 版本号（独立成 Provider 以便测试覆盖）。
final currentAppVersionProvider = FutureProvider<String?>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    final version = info.version.trim();
    return version.isEmpty ? null : version;
  } catch (_) {
    return null;
  }
});

String _cloudServerInfoPrefsKey(BeeCountCloudProvider cloud) {
  final base = (cloud.baseUrl ?? '').trim().replaceAll(RegExp(r'/+$'), '');
  final prefix = (cloud.apiPrefix ?? '/api/v1')
      .split('/')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('/');
  return 'beecount_cloud_server_info.$base/$prefix';
}

String _cloudCapabilitiesPrefsKey(BeeCountCloudProvider cloud) {
  final base = (cloud.baseUrl ?? '').trim().replaceAll(RegExp(r'/+$'), '');
  final prefix = (cloud.apiPrefix ?? '/api/v1')
      .split('/')
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .join('/');
  return 'beecount_cloud_capabilities.$base/$prefix';
}

/// 读取本地持久化的服务端版本信息快照（离线兜底，零网络）。
Future<BeeCountCloudServerVersion?> loadPersistedCloudServerInfo(
    BeeCountCloudProvider cloud) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_cloudServerInfoPrefsKey(cloud));
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    final parsed = BeeCountCloudServerVersion.fromJson(
      Map<String, dynamic>.from(decoded),
    );
    return parsed.version.isEmpty ? null : parsed;
  } catch (_) {
    return null;
  }
}

/// 读取本地持久化的服务端能力集合（离线/重启秒用，零网络）。
Future<Set<String>> loadPersistedCloudCapabilities(
    BeeCountCloudProvider cloud) async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(_cloudCapabilitiesPrefsKey(cloud)) ?? const [])
      .toSet();
}

/// BeeCount Cloud 公开 `/version` 完整信息（版本号、App 最低/推荐版本与能力）。
///
/// 仅在切换云服务实例、手动「重新检测」或云同步页下拉刷新时重新探测，
/// 不再跟随每次本地记账递增的 [syncStatusRefreshProvider] 重复发请求；
/// 断网或请求失败时自动回落到本地持久化快照。
final beecountCloudServerInfoProvider =
    FutureProvider<BeeCountCloudServerVersion?>((ref) async {
  final cloud = await ref.watch(beecountCloudProviderInstance.future);
  if (cloud == null) return null;
  try {
    final info = await cloud.fetchServerVersion().timeout(
          const Duration(seconds: 6),
        );
    if (info.version.isNotEmpty) {
      final baseUrl = cloud.baseUrl;
      if (baseUrl != null && baseUrl.isNotEmpty) {
        await CloudServiceStore.recordCloudRecurringSupport(
          baseUrl: baseUrl,
          apiPrefix: cloud.apiPrefix ?? '/api/v1',
          supported: info.capabilities.contains('recurring_rules_v1'),
        );
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cloudServerInfoPrefsKey(cloud),
        jsonEncode(info.toJson()),
      );
      await prefs.setStringList(
        _cloudCapabilitiesPrefsKey(cloud),
        info.capabilities.toList(),
      );
    }
    return info.version.isEmpty ? null : info;
  } catch (_) {
    return loadPersistedCloudServerInfo(cloud);
  }
});

/// BeeCount Cloud 服务端版本号。Mine 页面 / 云同步页都能直接用;失败就
/// null,UI 自己隐藏。非 BeeCount Cloud 模式直接 null。
final beecountCloudServerVersionProvider = FutureProvider<String?>((ref) async {
  final info = await ref.watch(beecountCloudServerInfoProvider.future);
  return info == null || info.version.isEmpty ? null : info.version;
});

/// 实时同步收到服务端 HTTP 426 时写入的覆盖态，在重新检测通过后清除。
final cloudVersionRuntimeBlockProvider =
    StateProvider<CloudVersionCompatibility?>((ref) => null);

/// 统一的 App ↔ Cloud 版本匹配状态。
final cloudVersionCompatibilityProvider =
    FutureProvider<CloudVersionCompatibility>((ref) async {
  final runtimeBlock = ref.watch(cloudVersionRuntimeBlockProvider);
  final appVersion = await ref.watch(currentAppVersionProvider.future);
  final server = await ref.watch(beecountCloudServerInfoProvider.future);
  final evaluated = evaluateCloudVersionCompatibility(
    appVersion: appVersion,
    server: server,
  );
  if (runtimeBlock != null && runtimeBlock.isBlocking) {
    return runtimeBlock;
  }
  return evaluated;
});

const _kCloudVersionDismissedPairsKey = 'cloud_version_dismissed_pairs_v1';

class CloudVersionDismissedNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_kCloudVersionDismissedPairsKey) ?? const [])
        .toSet();
  }

  Future<void> dismiss(String pairKey) async {
    final current = state.valueOrNull ?? await future;
    if (current.contains(pairKey)) return;
    final next = {...current, pairKey};
    state = AsyncData(next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kCloudVersionDismissedPairsKey, next.toList());
  }
}

final cloudVersionDismissedPairsProvider =
    AsyncNotifierProvider<CloudVersionDismissedNotifier, Set<String>>(
  CloudVersionDismissedNotifier.new,
);

/// 清除 426 运行时阻断并重新探测 Cloud `/version`，返回最新匹配结果。
Future<CloudVersionCompatibility> recheckCloudVersionCompatibility(
  WidgetRef ref,
) async {
  ref.read(cloudVersionRuntimeBlockProvider.notifier).state = null;
  ref.invalidate(beecountCloudServerInfoProvider);
  ref.invalidate(cloudVersionCompatibilityProvider);
  return ref.read(cloudVersionCompatibilityProvider.future);
}

/// 双向对齐 profile:server 上缺失但本地有的字段,把本地推上去。
/// 解决"用户一直在用 A,但 AI 配置 / 主题 / 外观早就设好了,server 从未收到过"
/// 这个"初次开启跨设备同步时对端啥都没有"的坑。
///
/// 运行时机:
///   1. Bootstrap 完成 syncMyProfile 之后 —— 首次开启云同步,自动推上去
///   2. 云同步页下拉深度检测时 —— 用户手动触发,也做一次对账
///
/// 规则:只推 server 为空但本地非默认的字段。不强制覆盖 —— 如果双方都有值,
/// 以 server 为权威(syncMyProfile 里的 apply 已经把 server 值落到本地了)。
///
/// 参数 [read] 接受 Ref.read 或 WidgetRef.read(两者签名相同,共用实现),
/// 这样 bootstrap FutureProvider 和 UI 下拉刷新都能调。
Future<void> reconcileProfileToServer({
  required Future<BeeCountCloudProvider?> cloudProviderFuture,
  required Color currentThemeColor,
  required bool currentIncomeIsRed,
  required String currentHeaderStyle,
  required bool currentCompactAmount,
  required bool currentShowTransactionTime,
  required String currentDisplayName,
  required String currentHeaderSkin,
  required String currentNoteDisplayMode,
  required String currentNoteHistoryScope,
  required String currentNoteHistorySort,
  required int currentNoteHistoryLimit,
  String? currentRecordingCategorySort,
  AiConfigSyncCoordinator? aiConfigCoordinator,
}) async {
  try {
    final cloud = await cloudProviderFuture;
    if (cloud == null) return;
    final profile = await cloud.getMyProfile();

    // theme_primary_color
    if (profile.themePrimaryColor == null ||
        profile.themePrimaryColor!.isEmpty) {
      try {
        final hex =
            // ignore: deprecated_member_use
            '#${currentThemeColor.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
        await cloud.updateMyProfileThemeColor(hex: hex);
        logger.info('CloudSync', 'reconcile: pushed theme_primary_color=$hex');
      } catch (e, st) {
        logger.warning('CloudSync', 'reconcile theme 推送失败: $e', st);
      }
    }

    // income_is_red
    if (profile.incomeIsRed == null) {
      try {
        await cloud.updateMyProfileIncomeColorScheme(
            incomeIsRed: currentIncomeIsRed);
        logger.info(
            'CloudSync', 'reconcile: pushed income_is_red=$currentIncomeIsRed');
      } catch (e, st) {
        logger.warning('CloudSync', 'reconcile income 推送失败: $e', st);
      }
    }

    // A sort-only patch can arrive before initial appearance reconciliation.
    final remoteAppearance = profile.appearance;
    const sortKey = RecordingCategorySortPreference.preferenceKey;
    if (remoteAppearance == null ||
        remoteAppearance.keys.every((key) => key == sortKey)) {
      try {
        final sort = remoteAppearance?[sortKey] ?? currentRecordingCategorySort;
        final appearance = <String, dynamic>{
          'header_decoration_style': currentHeaderStyle,
          'compact_amount': currentCompactAmount,
          'show_transaction_time': currentShowTransactionTime,
          'header_skin': currentHeaderSkin,
          'note_display_mode': currentNoteDisplayMode,
          'note_history_scope': currentNoteHistoryScope,
          'note_history_sort': currentNoteHistorySort,
          'note_history_limit': currentNoteHistoryLimit,
          if (sort != null) sortKey: sort,
        };
        await cloud.updateMyProfileAppearance(appearance: appearance);
        logger.info('CloudSync', 'reconcile: pushed appearance=$appearance');
      } catch (e, st) {
        logger.warning('CloudSync', 'reconcile appearance 推送失败: $e', st);
      }
    }

    // display_name：server 没有但本地已设 → 补推(首次绑定 cloud 时本地昵称
    // 不会因 value 未变而触发 listener push，靠这里兜底)。
    if ((profile.displayName == null || profile.displayName!.isEmpty) &&
        currentDisplayName.trim().isNotEmpty) {
      try {
        await cloud.updateMyProfileDisplayName(
            displayName: currentDisplayName.trim());
        logger.info('CloudSync',
            'reconcile: pushed display_name=${currentDisplayName.trim()}');
      } catch (e, st) {
        logger.warning('CloudSync', 'reconcile display_name 推送失败: $e', st);
      }
    }

    // ai_config
    // 两种情况需要补推：
    // 1. 本地存在未推送的离线修改（ai_config_sync_dirty_v1 == true）：即使服务端
    //    aiConfig 非空也必须将本机最新快照推送到服务端，成功后清除 dirty 标记；
    // 2. 服务端 aiConfig 为空且本地有有效服务商配置（首次开启同步兼容兜底）。
    try {
      final coordinator = aiConfigCoordinator ??
          (identical(_activeAiConfigCloudProvider, cloud)
              ? _activeAiConfigSyncCoordinator
              : null) ??
          AiConfigSyncCoordinator(
            pushAiConfig: (snapshot) async {
              await cloud.updateMyProfileAiConfig(aiConfig: snapshot);
              return true;
            },
            readAccountScope: () => _aiConfigAccountScopeForCloud(
              cloud,
              fallbackUserId: profile.userId,
            ),
          );
      final isLocalDirty =
          coordinator.isPushInFlight || await coordinator.isDirty();
      if (isLocalDirty) {
        final pushed = await coordinator.pushPending();
        if (pushed) {
          logger.info(
              'CloudSync', 'reconcile: pushed dirty ai_config and cleared dirty');
        }
      } else if (profile.aiConfig == null || profile.aiConfig!.isEmpty) {
        final snapshot = await AIProviderManager.snapshotForSync();
        // 只在本地有实际内容时推 —— 新用户 providers 里只有默认 GLM 且
        // apiKey 为空,推上去也是空壳子,跳过避免污染。
        final providers = snapshot['providers'] as List? ?? const [];
        final hasAnyValidProvider = providers.any(
            (p) => p is Map && (p['apiKey'] as String?)?.isNotEmpty == true);
        if (hasAnyValidProvider) {
          final pushed = await coordinator.pushPending(force: true);
          if (pushed) {
            logger.info('CloudSync',
                'reconcile: pushed ai_config (providers=${providers.length})');
          }
        }
      }
    } catch (e, st) {
      logger.warning('CloudSync', 'reconcile ai_config 推送失败: $e', st);
    }

    // github_community：服务端支持该字段（hasGitHubCommunityField == true）、
    // 服务端为空、且本机尚未与云端同步过（防止误将对端解绑的旧 Token 重新推回）
    // 且本机已有 Token 时，自动补推上云并置 hasSyncedWithCloud = true。
    if (profile.hasGitHubCommunityField &&
        (profile.githubCommunity == null ||
            profile.githubCommunity!.isEmpty)) {
      try {
        final alreadySynced = await GitHubTokenStore.hasSyncedWithCloud();
        if (!alreadySynced) {
          final snapshot = await GitHubTokenStore.snapshotForSync();
          if (snapshot != null && snapshot.isNotEmpty) {
            await cloud.updateMyProfileGitHubCommunity(
              githubCommunity: snapshot,
            );
            await GitHubTokenStore.setSyncedWithCloud(true);
            logger.info('CloudSync', 'reconcile: pushed github_community');
          }
        }
      } catch (e, st) {
        logger.warning(
            'CloudSync', 'reconcile github_community 推送失败: $e', st);
      }
    }

    // avatar —— 首次上传的坑:老用户本地早就有头像,但 server 上是空的,
    // 之前 reconcile 完全没碰头像逻辑,只 syncMyProfile 里单向下载。
    // 规则:server 没 avatarUrl 且本地存在 avatar 文件 → 上传。避免覆盖 server
    // 更新的头像(server 有就跳过,以 server 为权威)。
    if (profile.avatarUrl == null || profile.avatarUrl!.isEmpty) {
      try {
        final localPath = await AvatarService.getAvatarPath();
        if (localPath != null && await File(localPath).exists()) {
          final bytes = await File(localPath).readAsBytes();
          if (bytes.isNotEmpty) {
            final fileName = localPath.split('/').last;
            final mimeType = fileName.toLowerCase().endsWith('.png')
                ? 'image/png'
                : 'image/jpeg';
            final result = await cloud.uploadMyAvatar(
              bytes: bytes,
              fileName: fileName,
              mimeType: mimeType,
            );
            await AvatarService.setStoredRemoteVersion(result.avatarVersion);
            logger.info('CloudSync',
                'reconcile: pushed avatar server_version=${result.avatarVersion}');
          }
        }
      } catch (e, st) {
        logger.warning('CloudSync', 'reconcile avatar 推送失败: $e', st);
      }
    }
  } catch (e, st) {
    logger.warning('CloudSync', 'reconcileProfileToServer 失败: $e', st);
  }
}

// ==================== /profile/me 拉下来的值回写本地的工具函数 ====================
//
// 下面三个函数都由 SyncEngine 的 onThemeColorApplied / onIncomeColorApplied /
// onAppearanceApplied 回调触发:先比对当前值,不同才写。写 Riverpod state 会
// 触发 theme_providers 里的 ref.listen,那段 listener 原本会推送回 server ——
// "写了相同值不再触发" 的保证由 Riverpod 自己给,StateProvider 收到相同值不
// 会 notify。所以只要我们正确跳过"相同值",就不会产生 echo 循环。

// ==================== 主题色的「同批结算」 ====================
//
// 一次 syncMyProfile 会**连着** emit theme_color 和 appearance 两个事件
// (见 sync_engine_profile.dart)。如果两边各自立刻写一次 primaryColorProvider,
// 用户就会看到主题色先跳到 server 存的颜色、再跳到皮肤语义算出的颜色 ——
// 这就是「开启 BeeCount Cloud 时主题色闪烁」。绑定配色的皮肤会闪,
// **不绑定配色的皮肤(极光等经典款)一样会闪**,因为第二跳来自「上一款皮肤
// 是绑定色款 → 恢复用户手选色」这条分支。
//
// 所以下行不再逐字段写颜色:各字段只登记意图,然后在一个 microtask 里统一
// 算出最终颜色、只写一次。emit 是同步连发的,后一个事件的分发 microtask 排在
// 结算 microtask 之前,结算时能读到已经更新好的 header_skin。

/// 本批 server 推来的 theme_primary_color(null = 这批没带)。
Color? _pendingServerTheme;

/// 本批里皮肤是否**从**自带配色的款式切走了 —— 切走要恢复用户手选色。
bool _skinLeftBoundPalette = false;
bool _themeSettleScheduled = false;

/// 结算优先级:皮肤自带配色 > server 的 theme_color > 本地记的用户手选色。
///
/// server 值排在 userChosen 前面是有意的:对端把皮肤从绑定色款换成普通款时,
/// 它推上来的 theme_color 就是**它那边**的用户手选色,比本机记忆更新。
@visibleForTesting
Color? resolvePrimaryFromSync({
  required Color? boundPrimary,
  required Color? serverTheme,
  required Color userChosen,
  required bool leftBoundPalette,
}) {
  if (boundPrimary != null) return boundPrimary;
  if (serverTheme != null) return serverTheme;
  return leftBoundPalette ? userChosen : null;
}

void _scheduleThemeSettle(Ref ref) {
  if (_themeSettleScheduled) return;
  _themeSettleScheduled = true;
  scheduleMicrotask(() {
    _themeSettleScheduled = false;
    final server = _pendingServerTheme;
    final left = _skinLeftBoundPalette;
    _pendingServerTheme = null;
    _skinLeftBoundPalette = false;
    try {
      final bound = boundPrimaryOf(ref.read(effectiveHeaderSkinProvider));
      // 本地颜色还在推往 server 的路上时,server 这一份多半就是我们**还没
      // 覆盖掉的旧值** —— 采信它就会「跳到旧色,等 push 落地再跳回来」闪一下。
      // 用户刚做出的选择比它可信。绑定色皮肤不受影响:那种情况下颜色由皮肤
      // 决定,压根不看 server。
      final serverUsable = bound != null || !isThemePushInFlight;
      if (!serverUsable && server != null) {
        logger.info('profile_sync',
            'skip server theme while local push in flight: $server');
      }
      final next = resolvePrimaryFromSync(
        boundPrimary: bound,
        serverTheme: serverUsable ? server : null,
        userChosen: ref.read(userChosenPrimaryProvider),
        leftBoundPalette: left,
      );
      if (next == null) return;
      if (ref.read(primaryColorProvider) == next) return; // 同值不写 → 无 echo
      // 包起来:这个值来自 server,写入触发的 listener 不该再推回去。
      // 不包的话两端在途的 push 会交替触发,颜色无限横跳。
      runApplyingFromServer(
          () => ref.read(primaryColorProvider.notifier).state = next);
      logger.info('profile_sync', 'settled primary color from sync: $next');
    } catch (e, st) {
      logger.warning('profile_sync', 'settle primary color failed: $e', st);
    }
  });
}

void _applyThemeColorFromServer(Ref ref, String hex) {
  try {
    final normalized = hex.startsWith('#') ? hex : '#$hex';
    final code = int.tryParse(normalized.substring(1), radix: 16);
    if (code == null) return;
    _pendingServerTheme = Color(0xFF000000 | code);
    _scheduleThemeSettle(ref);
  } catch (e, st) {
    logger.warning('profile_sync', 'apply theme color failed: $e', st);
  }
}

void _applyIncomeColorFromServer(Ref ref, bool incomeIsRed) {
  final current = ref.read(incomeExpenseColorSchemeProvider);
  if (current == incomeIsRed) return;
  runApplyingFromServer(() =>
      ref.read(incomeExpenseColorSchemeProvider.notifier).state = incomeIsRed);
  logger.info(
      'profile_sync', 'applied income_is_red from server: $incomeIsRed');
}

void _applyDisplayNameFromServer(Ref ref, String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return; // v1 不下空,避免清空对端本地昵称
  final current = ref.read(displayNameProvider);
  if (current == trimmed) return; // 相同值不写,StateProvider 不 notify → 无 echo
  // 「同值不写」只挡得住单端回声;两端各有一次在途 push 时仍会交替触发,
  // 所以还要抑制这次写入产生的上行(见 runApplyingFromServer)。
  runApplyingFromServer(
      () => ref.read(displayNameProvider.notifier).state = trimmed);
  logger.info('profile_sync', 'applied display_name from server: $trimmed');
}

Future<void> _applyBaseCurrencyFromServer(Ref ref, String code) async {
  try {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return; // server 不下空,这里再兜一层
    final current = ref.read(baseCurrencyProvider);
    if (current == normalized) return; // 相同值不写,StateProvider 不 notify → 无 echo
    // primaryCurrency 回流:写 provider + prefs。同值不写挡单端回声,
    // runApplyingFromServer 再挡「两端在途 push 交替触发」的回环。
    runApplyingFromServer(
        () => ref.read(baseCurrencyProvider.notifier).state = normalized);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('baseCurrency', normalized);
    logger.info(
        'profile_sync', 'applied primary_currency from server: $normalized');
  } catch (e, st) {
    logger.warning('profile_sync', 'apply primary currency failed: $e', st);
  }
}

/// appearance 整包下行。**整个函数体都在 [runApplyingFromServer] 里** ——
/// 这里写的每一个 provider 都有个 listener 会把新值推回 server,不抑制就是
/// 「下行触发上行」的回环,和主题色横跳同源。
void _applyAppearanceFromServer(Ref ref, Map<String, dynamic> appearance) =>
    runApplyingFromServer(() => _applyAppearanceFields(ref, appearance));

void _applyAppearanceFields(Ref ref, Map<String, dynamic> appearance) {
  final headerStyle = appearance['header_decoration_style'] as String?;
  if (headerStyle != null && headerStyle.isNotEmpty) {
    final current = ref.read(headerDecorationStyleProvider);
    if (current != headerStyle) {
      ref.read(headerDecorationStyleProvider.notifier).state = headerStyle;
    }
  }
  final compact = appearance['compact_amount'] as bool?;
  if (compact != null) {
    final current = ref.read(compactAmountProvider);
    if (current != compact) {
      ref.read(compactAmountProvider.notifier).state = compact;
    }
  }
  final skinAnim = appearance['skin_animation'] as bool?;
  if (skinAnim != null) {
    final current = ref.read(skinAnimationEnabledProvider);
    if (current != skinAnim) {
      ref.read(skinAnimationEnabledProvider.notifier).state = skinAnim;
    }
  }
  final showTime = appearance['show_transaction_time'] as bool?;
  if (showTime != null) {
    final current = ref.read(showTransactionTimeProvider);
    if (current != showTime) {
      ref.read(showTransactionTimeProvider.notifier).state = showTime;
    }
  }
  final skin = appearance['header_skin'] as String?;
  if (skin != null && skin.isNotEmpty) {
    final current = ref.read(headerSkinProvider);
    // server 上可能还存着**已下架**的皮肤 id(老版本设备推的,或者本机升级前
    // 推的)。认不出来就当没收到:写进去只会让本地又回到失效状态,和启动校正
    // 的降级来回打架 —— 本地降级成 none 推上去、server 又把旧 id 推下来。
    if (skin != kHeaderSkinNone && headerSkinById(skin) == null) {
      logger.info(
          'profile_sync', 'ignore unknown header_skin from server: $skin');
    } else if (kAllCommunitySkinIds.contains(skin) &&
        ref.read(githubCommunityProvider).initialized &&
        !ref.read(githubCommunityProvider).isCommunitySkinUnlocked(skin)) {
      logger.info(
          'profile_sync', 'ignore locked community header_skin from server: $skin');
    } else if (current != skin) {
      // 这里**只换皮肤 + 登记颜色意图**,颜色本身交给 _scheduleThemeSettle
      // 统一结算 —— 直接调 applyHeaderSkinWith 会和同批的 theme_color 事件
      // 各写一次 primaryColorProvider,用户看到主题色闪两下。
      final prevBound =
          ref.read(headerSkinsEnabledProvider) ? boundPrimaryOf(current) : null;
      if (ref.read(headerSkinsEnabledProvider) &&
          prevBound == null &&
          boundPrimaryOf(skin) != null) {
        // 离开自由配色前记住用户当前的颜色,换回普通皮肤时才恢复得对
        ref.read(userChosenPrimaryProvider.notifier).state =
            ref.read(primaryColorProvider);
      }
      if (prevBound != null) _skinLeftBoundPalette = true;
      ref.read(headerSkinProvider.notifier).state = skin;
      _scheduleThemeSettle(ref);
    }
  }
  final noteMode = appearance['note_display_mode'] as String?;
  if (noteMode != null && noteMode.isNotEmpty) {
    final current = ref.read(noteDisplayModeProvider);
    if (current != noteMode) {
      ref.read(noteDisplayModeProvider.notifier).state = noteMode;
    }
  }
  final noteHistoryScope = appearance['note_history_scope'] as String?;
  if (noteHistoryScope != null && noteHistoryScope.isNotEmpty) {
    try {
      final current = ref.read(noteHistoryScopeProvider);
      final next = NoteHistoryScope.values.byName(noteHistoryScope);
      if (current != next) {
        ref.read(noteHistoryScopeProvider.notifier).state = next;
      }
    } on ArgumentError {
      logger.warning('profile_sync',
          'ignored unknown note_history_scope=$noteHistoryScope');
    }
  }
  final noteHistorySort = appearance['note_history_sort'] as String?;
  if (noteHistorySort != null && noteHistorySort.isNotEmpty) {
    try {
      final current = ref.read(noteHistorySortProvider);
      final next = NoteHistorySort.values.byName(noteHistorySort);
      if (current != next) {
        ref.read(noteHistorySortProvider.notifier).state = next;
      }
    } on ArgumentError {
      logger.warning(
          'profile_sync', 'ignored unknown note_history_sort=$noteHistorySort');
    }
  }
  final noteHistoryLimit = appearance['note_history_limit'];
  if (noteHistoryLimit is int &&
      noteHistoryLimit >= noteHistoryMinLimit &&
      noteHistoryLimit <= noteHistoryMaxLimit) {
    final current = ref.read(noteHistoryLimitProvider);
    if (current != noteHistoryLimit) {
      ref.read(noteHistoryLimitProvider.notifier).state = noteHistoryLimit;
    }
  }
  logger.info('profile_sync', 'applied appearance from server: $appearance');
}

// 用于触发设置页同步状态的刷新（每次 +1 即可触发 FutureBuilder 重新获取）
final syncStatusRefreshProvider = StateProvider<int>((ref) => 0);

/// 按账本触发同步状态刷新（用于远端增量拉取后的局部刷新）
final syncStatusRefreshByLedgerProvider =
    StateProvider.family<int, int>((ref, _) => 0);

/// 按账本触发页面数据刷新（减少全局刷新带来的闪烁）
final ledgerDataRefreshByLedgerProvider =
    StateProvider.family<int, int>((ref, _) => 0);

/// 按账本记录"远端变更应用中"状态，用于页面局部防闪渲染
final remoteApplyInProgressByLedgerProvider =
    StateProvider.family<bool, int>((ref, _) => false);

/// 待重试的头像上传本地路径
final pendingAvatarUploadPathProvider = StateProvider<String?>((ref) => null);

/// 最近一次头像上传失败信息（用于云同步页提示）
final pendingAvatarUploadErrorProvider = StateProvider<String?>((ref) => null);

/// 当前用户云端资料
final cloudMyProfileProvider =
    FutureProvider<BeeCountCloudProfile?>((ref) async {
  ref.watch(syncStatusRefreshProvider);
  final config = await ref.watch(activeCloudConfigProvider.future);
  if (!config.valid || config.type != CloudBackendType.beecountCloud) {
    return null;
  }
  // TODO(cloud-v2): 在 Phase 2 通过 SyncEngine 获取用户资料
  return null;
});

// ====== 账本同步相关 ======

/// 刷新账本列表的触发器
final ledgerListRefreshProvider = StateProvider<int>((ref) => 0);

/// 当前正在上传的账本ID集合
final uploadingLedgerIdsProvider = StateProvider<Set<int>>((ref) => {});

/// 本地账本列表（快速，仅本地）
final localLedgersProvider =
    FutureProvider<List<LedgerDisplayItem>>((ref) async {
  // 监听刷新触发器（账本列表和统计信息）
  ref.watch(ledgerListRefreshProvider);
  ref.watch(statsRefreshProvider); // 监听统计刷新，确保自动记账后刷新

  try {
    final repo = ref.watch(repositoryProvider);

    // 获取账户功能开启状态
    final accountFeatureEnabled =
        await ref.watch(accountFeatureEnabledProvider.future);

    final localLedgers = await repo.getAllLedgers();

    final result = <LedgerDisplayItem>[];
    for (final ledger in localLedgers) {
      final stats = await repo.getLedgerStats(
        ledgerId: ledger.id,
        accountFeatureEnabled: accountFeatureEnabled,
      );

      result.add(LedgerDisplayItem.fromLocal(
        id: ledger.id,
        name: ledger.name,
        currency: ledger.currency,
        createdAt: ledger.createdAt,
        transactionCount: stats.transactionCount,
        balance: stats.balance,
        isShared: ledger.isShared,
        memberCount: ledger.memberCount,
        myRole: ledger.myRole,
      ));
    }

    return result;
  } catch (e, stackTrace) {
    logger.error('LocalLedgers', '获取本地账本列表失败', e, stackTrace);
    return [];
  }
});

/// 远程账本列表（慢速，网络请求）
///
/// 调用 BeeCount Cloud 的 `/read/ledgers` 取 server 上当前用户所有账本，再
/// 跟本地 Drift ledgers 表按 `syncId` 对齐，把**已经在本地存在**的那部分过滤
/// 掉，只把**纯远程**的账本作为 remote-only 展示在账本页。
///
/// 这样自动 bootstrap 拉不下来的账本（网络抖动 / 竞态 / 后续新建等），
/// 用户点一下列表里的 "远程账本" 就能手动恢复。
final remoteLedgersProvider =
    FutureProvider<List<LedgerDisplayItem>>((ref) async {
  // 监听刷新触发器
  ref.watch(ledgerListRefreshProvider);

  final activeAsync = ref.watch(activeCloudConfigProvider);
  if (!activeAsync.hasValue) return const [];
  final config = activeAsync.value!;
  if (!config.valid || config.type != CloudBackendType.beecountCloud) {
    return const [];
  }

  final providerAsync = ref.watch(beecountCloudProviderInstance);
  if (!providerAsync.hasValue || providerAsync.value == null) {
    return const [];
  }
  final cloudProvider = providerAsync.value!;

  // 未登录不查（readLedgers 会 401）；已持久化 session 时直接放行，避免额外等一次 token 续期
  try {
    final auth = cloudProvider.auth;
    final user = auth is BeeCountCloudAuthService
        ? (auth.cachedCurrentUser ?? await auth.currentUser)
        : await auth.currentUser;
    if (user == null) return const [];
  } catch (_) {
    return const [];
  }

  try {
    final remote = await cloudProvider.readLedgers();

    // 本地已有的 syncId 集合，用来过滤掉"已下载过"的账本
    final repo = ref.read(repositoryProvider);
    final localLedgers = await repo.getAllLedgers();
    final localSyncIds = <String>{
      for (final l in localLedgers)
        if (l.syncId != null && l.syncId!.isNotEmpty) l.syncId!,
    };

    final out = <LedgerDisplayItem>[];
    for (final r in remote) {
      if (r.ledgerId.isEmpty) continue;
      if (localSyncIds.contains(r.ledgerId)) continue;
      // 共享账本不出现在"远端账本"列表 — 远端账本是单人账本的备份恢复
      // 概念,共享账本是动态成员关系,只能通过"加入共享账本"流程进入。
      // Editor "仅删除本地"等同于退出账本(走 DELETE /members/self),
      // 不应再显示让用户重复"恢复",会绕开 server 的 membership 校验。
      if (r.isShared) continue;
      out.add(LedgerDisplayItem.fromRemote(
        remoteSyncId: r.ledgerId,
        name: r.ledgerName.isEmpty ? '(unnamed)' : r.ledgerName,
        currency: r.currency,
        updatedAt: r.updatedAt ?? DateTime.now(),
        transactionCount: r.transactionCount,
        balance: r.incomeTotal - r.expenseTotal,
      ));
    }
    return out;
  } catch (e, st) {
    logger.warning(
        'SyncProvider', 'remoteLedgersProvider: readLedgers 失败: $e', st);
    return const [];
  }
});

/// 账本列表（带刷新支持）- 兼容旧代码
final allLedgersProvider = FutureProvider<List<LedgerDisplayItem>>((ref) async {
  // 监听刷新触发器
  ref.watch(ledgerListRefreshProvider);

  try {
    final repo = ref.watch(repositoryProvider);
    final localLedgers = await repo.getAllLedgers();

    final result = <LedgerDisplayItem>[];
    for (final ledger in localLedgers) {
      final stats = await repo.getLedgerStats(
        ledgerId: ledger.id,
        accountFeatureEnabled: false,
      );

      result.add(LedgerDisplayItem.fromLocal(
        id: ledger.id,
        name: ledger.name,
        currency: ledger.currency,
        createdAt: ledger.createdAt,
        transactionCount: stats.transactionCount,
        balance: stats.balance,
        isShared: ledger.isShared,
        memberCount: ledger.memberCount,
        myRole: ledger.myRole,
      ));
    }

    return result;
  } catch (e, stackTrace) {
    logger.error('AllLedgers', '获取账本列表失败', e, stackTrace);
    return [];
  }
});
