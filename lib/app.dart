import 'dart:async';
import 'dart:convert';
import 'dart:ui' show DisplayFeature, FlutterView;
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart'
    show BeeCountCloudAuthService, CloudUser;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/main/home_page.dart';
import 'pages/main/analytics_page.dart';
import 'pages/main/analytics/widgets/insights_parallel_detail_host.dart';
import 'pages/account/accounts_page.dart';
import 'pages/account/overview/bindings/assets_parallel_detail_host.dart';
import 'pages/budget/budget_page.dart';
import 'pages/main/mine_page.dart';
import 'pages/settings/appearance_settings_page.dart';
import 'pages/transaction/transaction_editor_page.dart';
import 'providers.dart';
import 'l10n/app_localizations.dart';
import 'pages/shared/navigation/ledger_tab_bar.dart';
import 'pages/shared/navigation/parallel_workspace.dart';
import 'pages/shared/navigation/quick_add_actions.dart';
import 'cloud/sync_service.dart';
import 'cloud/transactions_sync_manager.dart';
import 'cloud/sync/sync_engine.dart';
import 'providers/sync_providers.dart' as sp;
import 'utils/voice_billing_helper.dart';
import 'utils/image_billing_helper.dart';
import 'pages/ai/ai_chat_page.dart';
import 'pages/ai/task_center/ai_task_center_page.dart';
import 'providers/ai_chat_providers.dart';
import 'services/ai/ai_chat_run_manager.dart';
import 'services/ai/task_center/ai_task_models.dart';
import 'services/ai/task_center/ai_task_providers.dart';
import 'services/platform/app_link_service.dart';
import 'services/platform/quick_actions_service.dart';
import 'services/billing/post_processor.dart';
import 'services/data/recurring_transaction_service.dart';
import 'services/system/logger_service.dart';
import 'services/security/app_lock_service.dart';
import 'providers/security_providers.dart';
import 'styles/header_skins.dart';

class BeeApp extends ConsumerStatefulWidget {
  const BeeApp({super.key});

  @override
  ConsumerState<BeeApp> createState() => _BeeAppState();
}

class _BeeAppState extends ConsumerState<BeeApp>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final _pages = const [
    HomePage(),
    AnalyticsPage(),
    AccountsPage(asTab: true),
    MinePage(),
  ];

  final _secondaryRoots = const [
    TransactionEditorPage(
      initialKind: 'expense',
      quickAdd: true,
      embeddedInParallelPane: true,
    ),
    InsightsParallelDetailHost(),
    AssetsParallelDetailHost(),
    AppearanceSettingsPage(showBackButton: false),
  ];

  final ParallelWorkspaceController _parallelController =
      ParallelWorkspaceController();
  bool _wasParallel = false;

  // 双击检测：记录最后一次点击的时间和索引
  DateTime? _lastTapTime;
  int? _lastTappedIndex;

  // 双击返回退出：记录最后一次返回键按下时间
  DateTime? _lastBackPressTime;

  // AppLink 监听订阅
  ProviderSubscription<AppLinkAction?>? _appLinkSubscription;
  StreamSubscription<AiTaskToastEvent>? _aiTaskToastSub;
  ProviderSubscription<AiChatRunManager>? _aiChatRunManagerSub;
  AiChatRunManager? _subscribedAiChatRunManager;
  StreamSubscription<AiChatBackgroundToastEvent>? _aiChatToastSub;
  ProviderSubscription<AsyncValue<sp.ActiveCloudRuntime?>>? _cloudRuntimeSub;
  StreamSubscription<CloudUser?>? _cloudAuthStateSub;
  bool _cloudAuthBaselineInitialized = false;
  String? _lastCloudAuthUserId;

  // 快捷操作服务
  final QuickActionsService _quickActionsService = QuickActionsService();

  // 防止 AppLink 动作重复执行（使用静态变量，跨实例共享）
  static bool _isHandlingAppLink = false;
  static DateTime? _lastAppLinkHandleTime;

  // _triggerInitialCloudSync 节流戳。app 启动期 microtask + listenManual
  // 两路都会触发,曾导致 fullPush 2-3 路并发把 sync_changes 表撑膨胀 2-2.5x
  // (详见 .docs/concurrent-fullpush-bloat.md)。5 秒内只跑第一次。
  //
  // 注意:fullPush / push 内部已经有 in-flight 单飞兜底,这里是防御性的第二
  // 层 —— 避免 trigger 内的 phase 1(syncMyProfile / storage.list / pull)
  // 重复跑浪费 HTTP。
  DateTime? _lastInitialCloudSyncTriggeredAt;

  // 记录最近一次完成周期账单扫描的本地自然日（BeeApp 挂载时 Splash 已完成当日扫描，
  // 常驻后台跨零点后切回前台 resumed 时自动补跑当日扫描）。
  DateTime _lastRecurringScanDay =
      RecurringTransactionService.dateOnly(DateTime.now());

  // 记账按钮相关状态
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;
  int? _hoveredIndex;
  OverlayEntry? _overlayEntry;
  final GlobalKey _centerButtonKey = GlobalKey();
  final GlobalKey _shellScaffoldKey = GlobalKey();
  Offset? _quickAddOrigin;
  OverlayState? _quickAddOverlayState;
  _QuickAddMetricsSnapshot? _quickAddMetricsSnapshot;
  bool _quickAddCancelled = false;
  Timer? _pollRefreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 初始化记账按钮动画控制器
    _expandController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOut,
    );

    // 后台刷新账本同步状态
    _refreshLedgersStatusInBackground();
    // 先恢复本地投票缓存，首屏渲染后延迟 2 秒再静默检查 VoxPop
    unawaited(ref.read(voxPopPollStateProvider.notifier).loadCached());
    // 延迟监听 AppLink，确保 context 可用
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupAppLinkListener();
      _setupQuickActions();
      _setupAiTaskToastListener();
      _setupAiChatToastListener();
      _setupCloudAuthListener();
      _pollRefreshTimer = Timer(const Duration(seconds: 2), () {
        if (!mounted) return;
        unawaited(ref
            .read(voxPopPollStateProvider.notifier)
            .refreshIfNeeded(locale: Localizations.localeOf(context)));
        // APK 渠道的升级提醒与投票同锚点静默检查（内部有 6 小时节流，失败静默）
        unawaited(ref.read(appUpdateStateProvider.notifier).refreshIfEligible());
      });
    });
  }

  /// 设置快捷操作
  void _setupQuickActions() {
    logger.info('QuickActions', 'BeeApp: 设置快捷操作服务...');
    _quickActionsService.onNavigate = (action) {
      if (mounted) {
        logger.info('QuickActions', 'BeeApp: 执行快捷操作 $action');
        _handleAppLinkAction(action);
      }
    };
    _quickActionsService.initialize();
    // 处理可能在初始化前就触发的快捷操作
    _quickActionsService.processPendingAction();
    logger.info('QuickActions', 'BeeApp: 快捷操作服务已设置');
  }

  void _setupAiTaskToastListener() {
    _aiTaskToastSub?.cancel();
    _aiTaskToastSub =
        ref.read(aiTaskQueueServiceProvider).toastEvents.listen((event) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      if (event.status == AiTaskStatus.pendingReview) {
        showBeeToast(
          context,
          l.aiTaskToastPendingReady(event.savedOrPendingCount),
          tone: BeeTone.neutral,
        );
      } else if (event.status == AiTaskStatus.autoBooked) {
        final amountStr = (event.firstAmount ?? 0).toStringAsFixed(2);
        showBeeToast(
          context,
          l.aiTaskToastAutoBooked(amountStr),
          tone: BeeTone.success,
        );
      } else if (event.status == AiTaskStatus.noBill) {
        showBeeToast(
          context,
          l.aiOcrNoBill,
          tone: BeeTone.warning,
          duration: const Duration(seconds: 3),
        );
      } else if (event.status == AiTaskStatus.failed) {
        final msg = event.errorMessage?.trim().isNotEmpty == true
            ? l.aiOcrFailed(event.errorMessage!.trim())
            : l.aiTaskToastFailed;
        showBeeToast(
          context,
          msg,
          tone: BeeTone.error,
          duration: const Duration(seconds: 4),
        );
      }
    });
  }

  void _setupAiChatToastListener() {
    _aiChatRunManagerSub?.close();
    _aiChatToastSub?.cancel();
    _aiChatToastSub = null;
    _subscribedAiChatRunManager = null;
    _aiChatRunManagerSub = ref.listenManual<AiChatRunManager>(
      aiChatRunManagerProvider,
      (_, manager) {
        if (identical(_subscribedAiChatRunManager, manager)) return;
        _subscribedAiChatRunManager = manager;
        _aiChatToastSub?.cancel();
        _aiChatToastSub = manager.toastEvents.listen((event) {
          if (!mounted) return;
          final tone = switch (event.status) {
            AiChatRunStatus.completed => BeeTone.success,
            AiChatRunStatus.awaitingConfirmation => BeeTone.warning,
            AiChatRunStatus.interrupted ||
            AiChatRunStatus.failed =>
              BeeTone.error,
            _ => BeeTone.neutral,
          };
          showBeeToast(
            context,
            event.message,
            tone: tone,
            duration: event.status == AiChatRunStatus.failed ||
                    event.status == AiChatRunStatus.interrupted
                ? const Duration(seconds: 4)
                : const Duration(seconds: 3),
          );
        });
      },
      fireImmediately: true,
    );
  }

  void _setupCloudAuthListener() {
    _cloudRuntimeSub?.close();
    _cloudAuthStateSub?.cancel();
    _cloudAuthStateSub = null;
    _cloudAuthBaselineInitialized = false;

    void onAuthUserResolved(String? rawUserId) {
      if (!mounted) return;
      final trimmed = rawUserId?.trim();
      final nextId = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
      if (!_cloudAuthBaselineInitialized) {
        _cloudAuthBaselineInitialized = true;
        _lastCloudAuthUserId = nextId;
        ref.read(aiChatRunManagerProvider).syncInitialUserId(nextId);
        return;
      }
      if (nextId != _lastCloudAuthUserId) {
        _lastCloudAuthUserId = nextId;
        unawaited(
          ref.read(aiChatRunManagerProvider).handleAccountChanged(nextId),
        );
      }
    }

    _cloudRuntimeSub = ref.listenManual<AsyncValue<sp.ActiveCloudRuntime?>>(
      sp.activeCloudRuntimeProvider,
      (previous, next) {
        _cloudAuthStateSub?.cancel();
        _cloudAuthStateSub = null;
        if (next.isLoading && !next.hasValue) {
          return;
        }
        final auth = next.valueOrNull?.auth;
        if (auth == null) {
          onAuthUserResolved(null);
          return;
        }
        if (auth is BeeCountCloudAuthService) {
          onAuthUserResolved(auth.currentUserId);
        } else {
          final observedAuth = auth;
          unawaited(
            observedAuth.currentUser.then((user) {
              if (!mounted) return;
              if (!identical(
                ref.read(sp.activeCloudRuntimeProvider).valueOrNull?.auth,
                observedAuth,
              )) {
                return;
              }
              onAuthUserResolved(user?.id);
            }).catchError((_) {}),
          );
        }
        _cloudAuthStateSub = auth.authStateChanges.listen((user) {
          onAuthUserResolved(user?.id);
        });
      },
      fireImmediately: true,
    );
  }

  /// 设置 AppLink 监听
  void _setupAppLinkListener() {
    logger.info('AppLink', 'BeeApp: 设置 AppLink 监听...');
    _appLinkSubscription = ref.listenManual<AppLinkAction?>(
      pendingAppLinkActionProvider,
      (previous, next) {
        logger.info('AppLink',
            'BeeApp: 监听触发 previous=$previous, next=$next, mounted=$mounted');
        if (next != null && mounted) {
          // 不在此处直接 push：冷启动 / 厂商主题变更(themeChanged)会重建页面树,
          // 此刻多半处于 inactive/hidden,push 的路由会被丢弃(deep-link「没打开」根因)。
          // 改为持久化待处理深链,等 ready + 前台 resumed 后在最终页面树上认领打开。
          _persistPendingDeepLink(
            next,
            ref.read(pendingNewTransactionTypeProvider),
            categoryId: ref.read(pendingNewTransactionCategoryIdProvider),
            page: ref.read(pendingOpenPageProvider),
            taskId: ref.read(pendingOpenTaskIdProvider),
            conversationId: ref.read(pendingAiChatConversationIdProvider),
            ledgerId: ref.read(pendingAiChatLedgerIdProvider),
          );
          ref.read(pendingAppLinkActionProvider.notifier).state = null;
          ref.read(pendingOpenTaskIdProvider.notifier).state = null;
          ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
          ref.read(pendingAiChatLedgerIdProvider.notifier).state = null;
          _drainPendingDeepLink(trigger: 'listener');
        }
      },
      fireImmediately: true,
    );
    logger.info('AppLink', 'BeeApp: AppLink 监听已设置');
  }

  /// 后台刷新账本同步状态 / 触发首次同步
  ///
  /// 坑点：syncServiceProvider 只在 cloud_sync_page 里被 watch。重启 app 后
  /// 这里是一次 ref.read，等 beecountCloudProviderInstance 异步就绪再重建时没有
  /// 监听者，provider 内部的 auto-sync 块永远跑不到 —— 用户看到"app 启动没同步本地
  /// 数据到 BeeCount Cloud"。这里 listenManual 保持 provider 活跃，并在它从占位
  /// 对象变成真正的 SyncEngine 时主动触发一次 sync。
  void _refreshLedgersStatusInBackground() {
    // 冷启动时先 eager-await beecountCloudProviderInstance 一次，强制让这个
    // FutureProvider 真正跑起来。否则只是"被定义"但没人读，
    // BeeCountCloudAuthService.initialize() 永远不会跑，session 不会从
    // SharedPreferences 恢复 —— 就是之前用户感受到的"必须打开配置保存才会
    // 登录"bug 的根因。后面的 listenManual 再做后续响应式逻辑。
    Future.microtask(() async {
      try {
        await ref.read(sp.beecountCloudProviderInstance.future);
      } catch (_) {
        // 非 BeeCount Cloud 配置或初始化失败：忽略，让下面的 listenManual 兜住。
      }
    });

    // 启动同步走 `Future.microtask` 而**不是** `addPostFrameCallback`。
    //
    // 历史:之前为了首屏更快试过 addPostFrameCallback,首帧渲染完才开始 sync,
    // 代价是 sync 完成后 bump 一堆 refresh ticker → home 已渲染好的内容触发
    // 二次 cascade rebuild,FutureProvider invalidate 走 loading→data 切换,
    // 用户感知"进首页 → 出现预算卡片 / 列表展开 → 整页刷新一遍"。
    //
    // 改回 microtask:让 sync 在首屏渲染**之前**就开始抢占主线程跑,首屏出
    // 来时 ticker bump 已经发生或正在发生,跟首屏渲染叠加成单次"加载",没
    // 有"先显示后又刷新"的二次绘制感。Phase1/Phase2 分层结构保留(下面的
    // `_triggerInitialCloudSync` 还是分层并行,避免多账本场景重复跑用户级
    // 操作),只换了 trigger 时机。
    Future.microtask(() async {
      try {
        final syncService = ref.read(syncServiceProvider);
        if (syncService is TransactionsSyncManager) {
          await syncService.refreshAllLedgersStatus();
          ref.read(ledgerListRefreshProvider.notifier).state++;
        } else if (syncService is SyncEngine) {
          _triggerInitialCloudSync(syncService);
        }
      } catch (e) {
        // 静默失败,不影响 App 启动
      }
    });

    // 持续监听 syncServiceProvider：即使第一次读到的是 LocalOnly（配置尚未加载）
    // 也能在 SyncEngine 实例就绪后再触发一次同步。
    ref.listenManual<SyncService>(
      syncServiceProvider,
      (prev, next) {
        if (prev is SyncEngine || next is! SyncEngine) return;
        _triggerInitialCloudSync(next);
      },
      fireImmediately: false,
    );
  }

  void _triggerInitialCloudSync(SyncEngine engine) {
    // 5 秒幂等节流:microtask + listenManual 在启动期可能两路都触发,这里挡掉
    // 第二次,phase 1 / phase 2 都只跑一次。详见 [_lastInitialCloudSyncTriggeredAt]。
    final now = DateTime.now();
    final last = _lastInitialCloudSyncTriggeredAt;
    if (last != null && now.difference(last).inSeconds < 5) {
      logger.info('AppStart',
          '_triggerInitialCloudSync 5 秒内已触发过(${now.difference(last).inMilliseconds}ms 前),跳过');
      return;
    }
    _lastInitialCloudSyncTriggeredAt = now;

    Future(() async {
      try {
        // 启动同步分层策略(2026-05-24 改造):
        //
        // 旧实现 `for (ledger in ledgers) { engine.sync(ledger) }` 串行 5
        // 次完整 sync,每次内部都跑 `syncMyProfile` / `storage.list` / `pull`
        // 等**用户级**操作(跟 ledgerId 无关),5 次重复浪费;且串行 HTTP 任
        // 一慢就累积卡 UI。
        //
        // 改造:
        //   Phase 1 — 用户级数据(只跑一次,跨 ledger 共享)
        //     a. syncMyProfile         HTTP profile/me
        //     b. storage.list          HTTP /sync/ledgers 拿远端账本列表
        //     c. pull                  HTTP /sync/pull 用户级 sync_changes 流
        //   Phase 2 — 每个 ledger 并行(push + 附件上下行)
        //     a. fast skip:无 unpushed change + 已在远端 → 跳
        //     b. 否则:uploadAttachments + push + downloadAttachments
        //   并发限制由 SQLite mutex 自然控制(Drift 内部排队,不会真并发写)
        final ledgers = await ref.read(repositoryProvider).getAllLedgers();
        if (ledgers.isEmpty) {
          logger.info('AppStart', '本地无账本,跳过首次同步');
          return;
        }
        logger.info('AppStart', 'BeeCount Cloud 首次同步: 本地账本数=${ledgers.length}');
        final overallStart = DateTime.now();

        // ========== Phase 1: 用户级一次性 ==========
        // a) profile + appearance + AI config + avatar
        unawaited(() async {
          try {
            await engine.syncMyProfile();
          } catch (e, st) {
            logger.warning('AppStart', 'syncMyProfile 失败', st);
            logger.warning('AppStart', 'error: $e');
          }
        }());

        // b) 远端账本列表(单次拉,所有 ledger 用同一份决定 fullPush)
        List<dynamic>? remoteLedgers;
        try {
          remoteLedgers = await engine.provider.storage.list(path: '');
          logger.info('AppStart', 'Phase1: 远端账本=${remoteLedgers.length}');
        } catch (e, st) {
          logger.warning(
              'AppStart', 'Phase1: 拉 remote_ledgers 失败,fallback', st);
          logger.warning('AppStart', 'error: $e');
        }

        // c) 用户级 sync_changes 流(只拉一次,所有 ledger 共享 cursor)
        try {
          final pulled = await engine.pull('');
          logger.info('AppStart', 'Phase1: pull(用户级) applied=$pulled');
        } catch (e, st) {
          logger.error('AppStart', 'Phase1: pull 失败', e, st);
        }

        // d) 推 user-global change(account / category / tag)。
        //    放在 Phase 2(每个 ledger 并行)之前显式跑一次,确保:
        //    1) Phase 2 并发 push 时,各 ledger 的 _push/fullPush 调
        //       pushUserGlobalEntities 都会复用这次的 in-flight,不会重复推
        //    2) 即使 Phase 2 全部 fast-skip(无 ledger-scope 待推 + 已在远端),
        //       user-global 的新增/重命名也能推上去(原来 Phase 2 skip 时会漏)
        try {
          final pushed = await engine.pushUserGlobalEntities();
          logger.info(
              'AppStart', 'Phase1: pushUserGlobalEntities pushed=$pushed');
        } catch (e, st) {
          logger.error('AppStart', 'Phase1: pushUserGlobalEntities 失败', e, st);
        }

        // ========== Phase 2: 每个 ledger 并行 push + 附件 ==========
        final remoteSyncIds = <String>{
          if (remoteLedgers != null)
            for (final r in remoteLedgers)
              if (r.path is String) r.path as String,
        };

        final pendingRecurring = await engine.pendingRecurringLedgers();
        final futures = ledgers.map((ledger) async {
          final tag = '${ledger.name}(${ledger.id})';
          try {
            final unpushed = await engine.changeTracker
                .getUnpushedChangesForLedger(ledger.id);
            final mySyncId = ledger.syncId;
            final hasSyncId = mySyncId != null && mySyncId.isNotEmpty;
            final inRemote = remoteLedgers == null ? null : hasSyncId && remoteSyncIds.contains(mySyncId);
            final action = await engine.initialUploadAction(ledger, remoteExists: inRemote);
            if (unpushed.isEmpty && inRemote == true &&
                action == InitialUploadAction.incremental && !pendingRecurring.contains(ledger.id)) {
              logger.info('AppStart', 'Phase2 skip $tag (无待推送 + 已绑定)');
              return _LedgerSyncResult.skip();
            }
            if (action != InitialUploadAction.incremental) {
              logger.info('AppStart', 'Phase2 $tag → fullPush');
              try {
                await engine.uploadAttachments(ledgerId: ledger.id);
              } catch (e, st) {
                logger.warning('AppStart', '$tag uploadAttachments 失败', st);
                logger.warning('AppStart', 'error: $e');
              }
              await engine.fullPush(ledgerId: ledger.id, resumePreparation: action == InitialUploadAction.resume);
              // 推剩余 delete change
              final extra = await engine.push(ledger.id.toString());
              try {
                await engine.downloadAttachments(ledgerId: ledger.id);
              } catch (e, st) {
                logger.warning('AppStart', '$tag downloadAttachments 失败', st);
                logger.warning('AppStart', 'error: $e');
              }
              return _LedgerSyncResult(pushed: extra + 1, pulled: 0);
            }

            // 普通 push 路径:有 unpushed 才走附件 + push
            try {
              await engine.uploadAttachments(ledgerId: ledger.id);
            } catch (e, st) {
              logger.warning('AppStart', '$tag uploadAttachments 失败', st);
              logger.warning('AppStart', 'error: $e');
            }
            final pushed = await engine.push(ledger.id.toString());
            try {
              await engine.downloadAttachments(ledgerId: ledger.id);
            } catch (e, st) {
              logger.warning('AppStart', '$tag downloadAttachments 失败', st);
              logger.warning('AppStart', 'error: $e');
            }
            logger.info('AppStart', 'Phase2 $tag done: pushed=$pushed');
            return _LedgerSyncResult(pushed: pushed, pulled: 0);
          } catch (e, st) {
            logger.error('AppStart', 'Phase2 $tag 异常', e, st);
            return _LedgerSyncResult(pushed: 0, pulled: 0);
          }
        });
        final results = await Future.wait(futures);

        final totalPushed = results.fold<int>(0, (a, b) => a + b.pushed);
        final skipped = results.where((r) => r.skipped).length;
        final totalMs = DateTime.now().difference(overallStart).inMilliseconds;
        logger.info('AppStart',
            'BeeCount Cloud 首次同步完成: synced=${ledgers.length - skipped} skipped=$skipped pushed=$totalPushed 总耗时 ${totalMs}ms');
        ref.read(syncStatusRefreshProvider.notifier).state++;
        ref.read(ledgerListRefreshProvider.notifier).state++;
      } catch (e, st) {
        logger.error('AppStart', 'BeeCount Cloud 首次同步异常', e, st);
      }
    });
  }

  /// 处理「桌面长按图标快捷项」的动作:立即执行,带 1s 防抖去重。
  /// (URL deep-link / 桌面小组件走 _persistPendingDeepLink → _drainPendingDeepLink
  ///  的「重建可恢复」路径;两条路径最终都汇到 [_openDeepLink] 统一派发。)
  void _handleAppLinkAction(AppLinkAction action) {
    // 防止重复执行（使用时间戳和标志双重检查）
    final now = DateTime.now();
    if (_isHandlingAppLink ||
        (_lastAppLinkHandleTime != null &&
            now.difference(_lastAppLinkHandleTime!) <
                const Duration(seconds: 1))) {
      logger.info('AppLink', 'BeeApp: 忽略重复的动作 $action');
      return;
    }
    _isHandlingAppLink = true;
    _lastAppLinkHandleTime = now;

    // 延迟重置标志，允许下一次动作
    Future.delayed(const Duration(seconds: 1), () {
      _isHandlingAppLink = false;
    });

    String? type;
    int? categoryId;
    String? page;
    String? taskId;
    int? conversationId;
    int? ledgerId;
    if (action == AppLinkAction.newTransaction) {
      type = ref.read(pendingNewTransactionTypeProvider) ?? 'expense';
      categoryId = ref.read(pendingNewTransactionCategoryIdProvider);
      ref.read(pendingNewTransactionTypeProvider.notifier).state = null;
      ref.read(pendingNewTransactionCategoryIdProvider.notifier).state = null;
    } else if (action == AppLinkAction.open || action == AppLinkAction.aiChat) {
      page = ref.read(pendingOpenPageProvider);
      taskId = ref.read(pendingOpenTaskIdProvider);
      conversationId = ref.read(pendingAiChatConversationIdProvider);
      ledgerId = ref.read(pendingAiChatLedgerIdProvider);
      ref.read(pendingOpenPageProvider.notifier).state = null;
      ref.read(pendingOpenTaskIdProvider.notifier).state = null;
      ref.read(pendingAiChatConversationIdProvider.notifier).state = null;
      ref.read(pendingAiChatLedgerIdProvider.notifier).state = null;
    }
    _openDeepLink(
      action,
      type,
      categoryId: categoryId,
      page: page,
      taskId: taskId,
      conversationId: conversationId,
      ledgerId: ledgerId,
    );
  }

  // ——— 深链「重建可恢复」打开 ———
  // 背景:部分厂商(如 ColorOS)在浏览器→App 拉起 deep-link 时会触发主题变更
  // (onConfigurationChanged: themeChanged),导致页面树/Activity 重建;若在重建前就
  // push,路由会被丢弃,用户看到「没打开」。做法:把待打开的深链持久化(跨重建/重置
  // 存活),等 appInitState==ready 且生命周期 resumed(前台稳定)后,在最终页面树上认领
  // 打开,认领即清除并去重,确保只打开一次。
  static const String _kPendingDeepLink = 'pending_deeplink_action';
  int? _lastDrainedDeepLinkTs;
  Timer? _drainTimer;

  void _persistPendingDeepLink(
    AppLinkAction action,
    String? type, {
    int? categoryId,
    String? page,
    String? taskId,
    int? conversationId,
    int? ledgerId,
  }) {
    SharedPreferences.getInstance().then((p) {
      p.setString(
          _kPendingDeepLink,
          jsonEncode({
            'action': action.name,
            'type': type,
            if (categoryId != null) 'categoryId': categoryId,
            if (page != null) 'page': page,
            if (taskId != null) 'taskId': taskId,
            if (conversationId != null) 'conversationId': conversationId,
            if (ledgerId != null) 'ledgerId': ledgerId,
            'ts': DateTime.now().millisecondsSinceEpoch,
          }));
    }).catchError((_) {});
  }

  void _drainPendingDeepLink({String trigger = ''}) {
    if (!mounted) return;
    if (ref.read(appInitStateProvider) != AppInitState.ready) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    // 重建有时在 resumed 之后还会再发生一次:延迟一拍再认领,只在「存活过这段缓冲期」的
    // 最终页面树上打开。若本页在缓冲期内被销毁(重建),timer 随 dispose 取消,新页面会
    // 重新排程,自然落到稳定的页面树上。
    _drainTimer?.cancel();
    _drainTimer =
        Timer(const Duration(milliseconds: 700), () => _executeDrain(trigger));
  }

  Future<void> _executeDrain(String trigger) async {
    if (!mounted) return;
    // 必须就绪 + 前台稳定:冷启动/主题变更的重建窗口(inactive/hidden)里打开会被丢弃
    if (ref.read(appInitStateProvider) != AppInitState.ready) return;
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }

    SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final raw = prefs.getString(_kPendingDeepLink);
    if (raw == null) return;

    Map<String, dynamic> data;
    try {
      data = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      await prefs.remove(_kPendingDeepLink);
      return;
    }
    final ts = (data['ts'] as num?)?.toInt() ?? 0;
    final ageMs = DateTime.now().millisecondsSinceEpoch - ts;
    // 过期(>20s)或时间异常 → 丢弃,避免历史深链在普通启动时误触发
    if (ageMs < 0 || ageMs > 20000) {
      await prefs.remove(_kPendingDeepLink);
      return;
    }
    // 同一条只认领一次(listener / resumed 多次触发去重)
    if (_lastDrainedDeepLinkTs == ts) return;

    AppLinkAction? action;
    final actionName = data['action'] as String?;
    for (final a in AppLinkAction.values) {
      if (a.name == actionName) {
        action = a;
        break;
      }
    }
    if (action == null) {
      await prefs.remove(_kPendingDeepLink);
      return;
    }

    // 认领成功:打标 + 清持久化,再打开(用根 Navigator,落在最终稳定的页面树上)
    _lastDrainedDeepLinkTs = ts;
    await prefs.remove(_kPendingDeepLink);
    if (!mounted) return;
    final type = data['type'] as String?;
    final categoryId = (data['categoryId'] as num?)?.toInt();
    final page = data['page'] as String?;
    final taskId = data['taskId'] as String?;
    final conversationId = (data['conversationId'] as num?)?.toInt();
    final ledgerId = (data['ledgerId'] as num?)?.toInt();
    logger.info('AppLink',
        'BeeApp: drain($trigger) 打开深链 $action type=$type categoryId=$categoryId page=$page taskId=$taskId conversationId=$conversationId ledgerId=$ledgerId');
    _openDeepLink(
      action,
      type,
      categoryId: categoryId,
      page: page,
      taskId: taskId,
      conversationId: conversationId,
      ledgerId: ledgerId,
    );
  }

  /// AppLink 动作的唯一派发出口:快捷项([_handleAppLinkAction])与
  /// URL deep-link / 小组件([_executeDrain])两条路径共用,避免分叉。
  ///
  /// [categoryId] 仅 [AppLinkAction.newTransaction] 使用(小组件「快速记账」
  /// 预填分类);[page] 仅 [AppLinkAction.open] 使用(小组件「净资产/预算/
  /// 最近交易」卡片点击落地页,见 [_openPageForDeepLink])。
  void _openDeepLink(
    AppLinkAction action,
    String? type, {
    int? categoryId,
    String? page,
    String? taskId,
    int? conversationId,
    int? ledgerId,
  }) {
    final nav = Navigator.of(context, rootNavigator: true);
    switch (action) {
      case AppLinkAction.voice:
        VoiceBillingHelper.startVoiceBilling(context, ref);
        break;
      case AppLinkAction.image:
        ImageBillingHelper.pickImageForBilling(context, ref);
        break;
      case AppLinkAction.camera:
        ImageBillingHelper.openCameraForBilling(context, ref);
        break;
      case AppLinkAction.aiChat:
        _openAiChatDeepLink(
          nav,
          conversationId: conversationId,
          ledgerId: ledgerId,
        );
        break;
      case AppLinkAction.newTransaction:
        if (_wasParallel) {
          ref.read(bottomTabIndexProvider.notifier).state = 0;
          ref.read(parallelSelectedTransactionIdProvider.notifier).state = null;
          if (categoryId == null && (type == null || type == 'expense')) {
            _parallelController.resetDetailToRoot(0);
          } else {
            _parallelController.openDetailInTab<void>(
              tabIndex: 0,
              builder: (_) => TransactionEditorPage(
                initialKind: type ?? 'expense',
                quickAdd: true,
                initialCategoryId: categoryId,
              ),
              replaceRoot: true,
              selectionKey: 'new_tx',
            );
          }
        } else {
          // 小组件「快速记账」点分类格携带 categoryId 时,预填该分类(见
          // TransactionEditorPage.initialCategoryId);普通「记一笔」categoryId 为 null。
          nav.push(MaterialPageRoute(
            builder: (_) => TransactionEditorPage(
              initialKind: type ?? 'expense',
              quickAdd: true,
              initialCategoryId: categoryId,
            ),
          ));
        }
        break;
      case AppLinkAction.open:
        _openPageForDeepLink(
          nav,
          page,
          taskId: taskId,
          conversationId: conversationId,
          ledgerId: ledgerId,
        );
        break;
      default:
        break;
    }
  }

  void _openAiChatDeepLink(
    NavigatorState nav, {
    int? conversationId,
    int? ledgerId,
  }) {
    if (ledgerId != null &&
        ledgerId > 0 &&
        ref.read(currentLedgerIdProvider) != ledgerId) {
      ref.read(currentLedgerIdProvider.notifier).state = ledgerId;
    }
    ref.read(pendingAiChatConversationIdProvider.notifier).state =
        conversationId;
    if (_wasParallel) {
      final activeTab = ref.read(bottomTabIndexProvider);
      _parallelController.openDetailInTab<void>(
        tabIndex: activeTab,
        builder: (_) => const AIChatPage(),
        replaceRoot: true,
        selectionKey: 'ai_chat',
      );
    } else {
      nav.push(MaterialPageRoute(builder: (_) => const AIChatPage()));
    }
  }

  /// 桌面卡片点击后，打开独立页面或切换到已有的明细、统计标签。
  void _openPageForDeepLink(
    NavigatorState nav,
    String? page, {
    String? taskId,
    int? conversationId,
    int? ledgerId,
  }) {
    final tab = AppLinkService.mainTabForOpenPage(page);
    if (tab != null) {
      nav.popUntil((route) => route.isFirst);
      ref.read(bottomTabIndexProvider.notifier).state = tab;
      return;
    }
    switch (page) {
      case 'assets':
        if (_wasParallel) {
          ref.read(bottomTabIndexProvider.notifier).state = 2;
        } else {
          nav.push(MaterialPageRoute(builder: (_) => const AccountsPage()));
        }
        break;
      case 'budget':
        if (_wasParallel) {
          ref.read(bottomTabIndexProvider.notifier).state = 0;
          _parallelController.openDetailInTab<void>(
            tabIndex: 0,
            builder: (_) => const BudgetPage(),
            replaceRoot: true,
            selectionKey: 'budget',
          );
        } else {
          nav.push(MaterialPageRoute(builder: (_) => const BudgetPage()));
        }
        break;
      case 'ai_tasks':
        if (_wasParallel) {
          final activeTab = ref.read(bottomTabIndexProvider);
          _parallelController.openDetailInTab<void>(
            tabIndex: activeTab,
            builder: (_) => AiTaskCenterPage(focusTaskId: taskId),
            replaceRoot: true,
            selectionKey: 'ai_tasks',
          );
        } else {
          nav.push(MaterialPageRoute(
              builder: (_) => AiTaskCenterPage(focusTaskId: taskId)));
        }
        break;
      case 'ai_chat':
        _openAiChatDeepLink(
          nav,
          conversationId: conversationId,
          ledgerId: ledgerId,
        );
        break;
      default:
        logger.warning('AppLink', 'open 未知 page: $page');
        break;
    }
  }

  @override
  void dispose() {
    _pollRefreshTimer?.cancel();
    _drainTimer?.cancel();
    _appLinkSubscription?.close();
    _aiTaskToastSub?.cancel();
    _aiChatRunManagerSub?.close();
    _aiChatToastSub?.cancel();
    _subscribedAiChatRunManager = null;
    _cloudAuthStateSub?.cancel();
    _cloudRuntimeSub?.close();
    _removeOverlay();
    _expandController.dispose();
    _parallelController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _quickAddOrigin = null;
    _quickAddOverlayState = null;
    _quickAddMetricsSnapshot = null;
  }

  void _cancelQuickAddGesture() {
    _quickAddCancelled = true;
    _dismissOverlay();
  }

  _QuickAddMetricsSnapshot? _currentQuickAddMetrics() {
    final view = mounted
        ? (View.maybeOf(context) ??
            WidgetsBinding.instance.platformDispatcher.views.firstOrNull)
        : WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
    return _QuickAddMetricsSnapshot.fromView(view);
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (_overlayEntry == null) return;
    final previous = _quickAddMetricsSnapshot;
    final current = _currentQuickAddMetrics();
    // iOS/iPadOS 在插入 Overlay/ModalBarrier 时会下发无实际几何变化的
    // updateViewportMetrics；仅当窗口尺寸、DPI、安全区、软键盘或折痕真的变化
    // 时才取消长按扇形，避免刚弹起就被误消。
    if (previous != null && current != null && previous == current) {
      return;
    }
    _cancelQuickAddGesture();
  }

  void _onLongPressStart(LongPressStartDetails details) {
    _quickAddCancelled = false;
    _expandController.forward();
    _showOverlay();
  }

  void _onLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (_quickAddCancelled) return;
    _updateHoveredIndex(details.globalPosition);
  }

  void _onLongPressEnd(LongPressEndDetails details) {
    if (_quickAddCancelled) {
      _quickAddCancelled = false;
      _dismissOverlay();
      return;
    }
    final centerActions = [
      SpeedDialAction(
        icon: Icons.camera_alt_rounded,
        label: AppLocalizations.of(context).fabActionCamera,
        onTap: () => ImageBillingHelper.openCameraForBilling(context, ref),
      ),
      SpeedDialAction(
        icon: Icons.photo_library_rounded,
        label: AppLocalizations.of(context).fabActionGallery,
        onTap: () => ImageBillingHelper.pickImageForBilling(context, ref),
      ),
      SpeedDialAction(
        icon: Icons.mic_rounded,
        label: AppLocalizations.of(context).fabActionVoice,
        onTap: () => VoiceBillingHelper.startVoiceBilling(context, ref),
      ),
    ];

    if (_hoveredIndex != null && _hoveredIndex! < centerActions.length) {
      final action = centerActions[_hoveredIndex!];
      if (action.enabled && action.onTap != null) {
        action.onTap!();
      }
    }

    _dismissOverlay();
  }

  void _dismissOverlay() {
    _hoveredIndex = null;
    _expandController.reverse();
    _removeOverlay();
  }

  void _showOverlay() {
    _removeOverlay();
    final RenderBox? renderBox =
        _centerButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final overlayState = _wasParallel
        ? (_parallelController.primaryOverlayKey.currentState ??
            Overlay.of(context))
        : Overlay.of(context);
    final overlayBox = overlayState.context.findRenderObject() as RenderBox?;
    final overlaySize = overlayBox?.size ?? MediaQuery.sizeOf(context);
    final globalCenter = renderBox.localToGlobal(
      Offset(renderBox.size.width / 2, renderBox.size.height / 2),
    );
    final localCenter = overlayBox != null
        ? overlayBox.globalToLocal(globalCenter)
        : globalCenter;
    final origin = BeeQuickAddFan.safeOrigin(localCenter, overlaySize);
    _quickAddOrigin = origin;
    _quickAddOverlayState = overlayState;
    _quickAddMetricsSnapshot = _currentQuickAddMetrics();

    _overlayEntry = OverlayEntry(
      builder: (context) => _SpeedDialOverlay(
        origin: origin,
        actions: [
          SpeedDialAction(
            icon: Icons.camera_alt_rounded,
            label: AppLocalizations.of(context).fabActionCamera,
            onTap: () => ImageBillingHelper.openCameraForBilling(context, ref),
          ),
          SpeedDialAction(
            icon: Icons.photo_library_rounded,
            label: AppLocalizations.of(context).fabActionGallery,
            onTap: () => ImageBillingHelper.pickImageForBilling(context, ref),
          ),
          SpeedDialAction(
            icon: Icons.mic_rounded,
            label: AppLocalizations.of(context).fabActionVoice,
            onTap: () => VoiceBillingHelper.startVoiceBilling(context, ref),
          ),
        ],
        animation: _expandAnimation,
        hoveredIndex: _hoveredIndex,
        onDismiss: _dismissOverlay,
      ),
    );

    overlayState.insert(_overlayEntry!);
  }

  void _updateHoveredIndex(Offset globalPosition) {
    final origin = _quickAddOrigin;
    if (origin == null) return;

    final overlayBox =
        _quickAddOverlayState?.context.findRenderObject() as RenderBox?;
    final localPos = overlayBox != null
        ? overlayBox.globalToLocal(globalPosition)
        : globalPosition;
    int? newHoveredIndex;
    for (var i = 0; i < BeeQuickAddFan.offsets.length; i++) {
      final center = BeeQuickAddFan.centerFor(origin, i);
      if ((localPos - center).distance <= 27) {
        newHoveredIndex = i;
        break;
      }
    }

    if (newHoveredIndex != _hoveredIndex) {
      setState(() {
        _hoveredIndex = newHoveredIndex;
      });
      _overlayEntry?.markNeedsBuild();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.inactive) {
      if (_overlayEntry != null) {
        _cancelQuickAddGesture();
      }
      // 多任务切换时显示隐私模糊屏（仅在应用锁启用时）
      if (ref.read(appLockEnabledProvider)) {
        ref.read(showPrivacyScreenProvider.notifier).state = true;
      }
    } else if (state == AppLifecycleState.paused) {
      // 系统拖拽/侧边栏弹出时，强制关闭扇形菜单
      _cancelQuickAddGesture();
      // 记录进入后台时间
      AppLockService.recordBackgroundTime();
    } else if (state == AppLifecycleState.resumed) {
      // 移除隐私模糊屏
      ref.read(showPrivacyScreenProvider.notifier).state = false;
      // 检查是否需要锁定
      _checkAppLockOnResume();
      // 跨自然日切回前台时自动补扫到期周期账单（解决常驻后台不冷启动不触发问题）
      unawaited(_scanRecurringOnResumeIfNeeded());
      final sync = ref.read(syncServiceProvider);
      if (sync is SyncEngine) unawaited(sync.retryPendingRecurring());
      // 当app从后台恢复到前台时，更新小组件数据
      _updateWidget();
      // 前台稳定后认领待处理深链(冷启动/主题变更重建后,在最终页面树上打开)
      _drainPendingDeepLink(trigger: 'resumed');
      // 回到前台自动续跑可能被 iOS 挂起的 AI 识别队列，并核查存活 AI 聊天任务
      ref.read(aiTaskQueueServiceProvider).resumeQueue();
      ref.read(aiChatRunManagerProvider).checkLiveRunsOnResume();
      // 按 3 小时节流检查进行中投票（断网静默）
      unawaited(ref
          .read(voxPopPollStateProvider.notifier)
          .refreshIfNeeded(locale: Localizations.localeOf(context)));
      // 回前台同样静默检查一次新版本（6 小时内只请求一次）
      unawaited(ref.read(appUpdateStateProvider.notifier).refreshIfEligible());
    }
  }

  Future<void> _scanRecurringOnResumeIfNeeded() async {
    if (!mounted) return;
    if (ref.read(appInitStateProvider) != AppInitState.ready) return;
    final today = RecurringTransactionService.dateOnly(DateTime.now());
    if (!today.isAfter(_lastRecurringScanDay)) return;
    _lastRecurringScanDay = today;
    try {
      final ledgerIds =
          await RecurringTransactionService.generatePendingTransactionsStatic(
        repository: ref.read(repositoryProvider),
        rescanIfBusy: true,
      );
      if (!mounted || ledgerIds.isEmpty) return;
      for (final ledgerId in ledgerIds) {
        await PostProcessor.run(ref, ledgerId: ledgerId);
        if (!mounted) return;
      }
      await _updateWidget();
    } catch (e, st) {
      logger.error('App', '恢复前台扫描周期账单失败', e, st);
    }
  }

  Future<void> _checkAppLockOnResume() async {
    final shouldLock = await AppLockService.shouldLockOnResume();
    if (shouldLock && mounted) {
      ref.read(isAppLockedProvider.notifier).state = true;
    }
  }

  Future<void> _updateWidget() => updateAppWidget(ref);

  void _handleTabTap(int index) {
    final now = DateTime.now();
    if (_lastTappedIndex == index &&
        _lastTapTime != null &&
        now.difference(_lastTapTime!) < const Duration(milliseconds: 300)) {
      if (index == 0) {
        ref.read(homeScrollToTopProvider.notifier).state++;
      }
      _lastTapTime = null;
      _lastTappedIndex = null;
    } else {
      _lastTapTime = now;
      _lastTappedIndex = index;
      ref.read(bottomTabIndexProvider.notifier).state = index;
    }
  }

  void _toggleThemeMode() {
    final isCurrentlyDark = Theme.of(context).brightness == Brightness.dark;
    ref.read(themeModeProvider.notifier).state =
        isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
  }

  void _handleParallelQuickAddTap() {
    ref.read(bottomTabIndexProvider.notifier).state = 0;
    ref.read(parallelSelectedTransactionIdProvider.notifier).state = null;
    _parallelController.resetDetailToRoot(0);
  }

  void _scheduleFoldContinuity({
    required ParallelDetailRouteRecord? detailRecord,
    required ParallelRecordingDraft? recordingDraft,
  }) {
    if (detailRecord == null && recordingDraft == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _wasParallel) return;
      final nav = Navigator.of(context);
      if (detailRecord != null) {
        nav.push(MaterialPageRoute<void>(builder: detailRecord.builder));
        return;
      }
      if (recordingDraft != null) {
        ref.read(parallelRecordingDraftProvider.notifier).state = null;
        nav.push(MaterialPageRoute<void>(
          builder: (_) => TransactionEditorPage(
            initialKind: recordingDraft.kind,
            quickAdd: true,
            initialCategoryId: recordingDraft.categoryId,
            initialAmount: recordingDraft.amount,
            initialNote: recordingDraft.note,
            initialDate: recordingDraft.date,
            initialAccountId: recordingDraft.accountId,
            initialToAccountId: recordingDraft.toAccountId,
            initialTagIds: recordingDraft.tagIds,
            initialExcludeFromStats: recordingDraft.excludeFromStats,
            initialExcludeFromBudget: recordingDraft.excludeFromBudget,
            initialCurrencyCode: recordingDraft.currencyCode,
            initialNativeAmount: recordingDraft.nativeAmount,
          ),
        ));
      }
    });
  }

  Future<void> _handleSystemBack(int activeTab, AppLocalizations l10n) async {
    if (_wasParallel) {
      final handled = await _parallelController.maybePopActiveTab(activeTab);
      if (handled || !mounted) return;
    }

    final now = DateTime.now();
    if (_lastBackPressTime == null ||
        now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      showBeeToast(context, l10n.commonPressAgainToExit);
    } else {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final idx = ref.watch(bottomTabIndexProvider);
    final l10n = AppLocalizations.of(context);
    final primaryColor = ref.watch(displaySkinPrimaryColorProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final bottomPadding = media.padding.bottom;
    // 头部皮肤可附带悬浮 tab 装饰层(如一周年皮肤),随皮肤选择联动。
    final headerSkin = headerSkinById(ref.watch(displayHeaderSkinProvider));
    final layout = BeeWindowLayout.resolve(
      windowSize: media.size,
      displayFeatures: media.displayFeatures,
      viewPadding: media.viewPadding,
      viewInsets: media.viewInsets,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
    final adaptiveConfig = BeeAdaptiveConfig.fromEnvironment();
    final parallelLayout = layout.resolveParallelLayout(
      enabled: adaptiveConfig.parallelWorkspace,
    );

    if (_wasParallel && !parallelLayout.isParallel) {
      final detailRecord = _parallelController.detailRecordForTab(idx);
      final recordingDraft =
          idx == 0 ? ref.read(parallelRecordingDraftProvider) : null;
      _parallelController.clearDetailRecord(idx);
      _scheduleFoldContinuity(
        detailRecord: detailRecord,
        recordingDraft: recordingDraft,
      );
    }
    _wasParallel = parallelLayout.isParallel;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;

        if (_overlayEntry != null) {
          _cancelQuickAddGesture();
          return;
        }

        unawaited(_handleSystemBack(idx, l10n));
      },
      child: parallelLayout.isParallel
          ? Scaffold(
              key: _shellScaffoldKey,
              resizeToAvoidBottomInset: false,
              body: ParallelWorkspace(
                layout: parallelLayout,
                currentIndex: idx,
                controller: _parallelController,
                primaryBottomBar: LedgerTabBar(
                  currentIndex: idx,
                  primaryColor: primaryColor,
                  isDark: isDark,
                  bottomPadding: 0,
                  l10n: l10n,
                  skin: headerSkin,
                  centerButtonKey: _centerButtonKey,
                  onTabTap: _handleTabTap,
                  onCenterTap: _handleParallelQuickAddTap,
                  onCenterLongPressStart: _onLongPressStart,
                  onCenterLongPressMoveUpdate: _onLongPressMoveUpdate,
                  onCenterLongPressEnd: _onLongPressEnd,
                ),
                primaryPages: _pages,
                secondaryRoots: _secondaryRoots,
              ),
            )
          : Scaffold(
              key: _shellScaffoldKey,
              extendBody: true, // 让页面内容延伸到底部栏后面
              // IndexedStack 靠 Offstage 藏起非当前页,而 **Offstage 不会停
              // Ticker** —— 五个页面的 header 皮肤会同时满帧跑,在 ProMotion
              // 机型上就是 5×120fps 的持续重绘,机器明显发烫。
              //
              // TickerMode 关掉后,非当前页的 AnimationController 被 mute(仍
              // isAnimating,只是不再 tick),切回来自动恢复。动态皮肤是最先
              // 暴露这个问题的,但收益覆盖所有页内动画。
              body: IndexedStack(
                index: idx,
                children: [
                  for (var i = 0; i < _pages.length; i++)
                    TickerMode(enabled: i == idx, child: _pages[i]),
                ],
              ),
              bottomNavigationBar: LedgerTabBar(
                currentIndex: idx,
                primaryColor: primaryColor,
                isDark: isDark,
                bottomPadding: bottomPadding,
                l10n: l10n,
                skin: headerSkin,
                centerButtonKey: _centerButtonKey,
                onTabTap: _handleTabTap,
                onCenterTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionEditorPage(
                        initialKind: 'expense',
                        quickAdd: true,
                      ),
                    ),
                  );
                },
                onCenterLongPressStart: _onLongPressStart,
                onCenterLongPressMoveUpdate: _onLongPressMoveUpdate,
                onCenterLongPressEnd: _onLongPressEnd,
              ),
              // Scaffold 随导航栏实际高度摆放按钮，避免遮挡「我的」。
              floatingActionButton: kDebugMode &&
                      !const bool.fromEnvironment('BEECOUNT_V4_RECORDING')
                  ? FloatingActionButton.small(
                      heroTag: 'themeSwitcher',
                      backgroundColor: isDark ? Colors.white : Colors.black,
                      onPressed: _toggleThemeMode,
                      child: Icon(
                        isDark ? Icons.light_mode : Icons.dark_mode,
                        color: isDark ? Colors.black : Colors.white,
                      ),
                    )
                  : null,
            ),
    );
  }
}

/// Adapts original platform actions/animation to the shared controlled fan.
class _SpeedDialOverlay extends StatelessWidget {
  const _SpeedDialOverlay(
      {required this.origin,
      required this.actions,
      required this.animation,
      required this.hoveredIndex,
      this.onDismiss});
  final Offset origin;
  final List<SpeedDialAction> actions;
  final Animation<double> animation;
  final int? hoveredIndex;
  final VoidCallback? onDismiss;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AnimatedBuilder(
        animation: animation,
        builder: (context, _) => BeeQuickAddFan(
            origin: origin,
            progress: animation.value,
            hoveredIndex: hoveredIndex,
            title: l.widgetQuickEntryTitle,
            hint: l.v4QuickAddSlideHint,
            cancelLabel: l.commonClose,
            actions: [
              for (var i = 0; i < actions.length && i < 3; i++)
                BeeAction(
                    id: '$i',
                    label: actions[i].label,
                    icon: BeeLineIcon(['Camera', 'Images', 'Mic'][i], size: 24))
            ],
            disabled: {
              for (var i = 0; i < actions.length; i++)
                if (!actions[i].enabled) '$i'
            },
            onDismiss: () => onDismiss?.call(),
            onSelected: (id) {
              final action = actions[int.parse(id)];
              onDismiss?.call();
              if (action.enabled) action.onTap?.call();
            }));
  }
}

class _QuickAddMetricsSnapshot {
  const _QuickAddMetricsSnapshot({
    required this.physicalSize,
    required this.devicePixelRatio,
    required this.viewPadding,
    required this.viewInsets,
    required this.displayFeatures,
  });

  final Size physicalSize;
  final double devicePixelRatio;
  final EdgeInsets viewPadding;
  final EdgeInsets viewInsets;
  final List<DisplayFeature> displayFeatures;

  static _QuickAddMetricsSnapshot? fromView(FlutterView? view) {
    if (view == null) return null;
    final pad = view.viewPadding;
    final insets = view.viewInsets;
    return _QuickAddMetricsSnapshot(
      physicalSize: view.physicalSize,
      devicePixelRatio: view.devicePixelRatio,
      viewPadding: EdgeInsets.fromLTRB(
        pad.left,
        pad.top,
        pad.right,
        pad.bottom,
      ),
      viewInsets: EdgeInsets.fromLTRB(
        insets.left,
        insets.top,
        insets.right,
        insets.bottom,
      ),
      displayFeatures: List<DisplayFeature>.unmodifiable(view.displayFeatures),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _QuickAddMetricsSnapshot &&
        other.physicalSize == physicalSize &&
        other.devicePixelRatio == devicePixelRatio &&
        other.viewPadding == viewPadding &&
        other.viewInsets == viewInsets &&
        listEquals(other.displayFeatures, displayFeatures);
  }

  @override
  int get hashCode => Object.hash(
        physicalSize,
        devicePixelRatio,
        viewPadding,
        viewInsets,
        Object.hashAll(displayFeatures),
      );
}

/// `_triggerInitialCloudSync` Phase2 单 ledger 处理结果。
class _LedgerSyncResult {
  const _LedgerSyncResult({required this.pushed, required this.pulled})
      : skipped = false;
  const _LedgerSyncResult.skip()
      : pushed = 0,
        pulled = 0,
        skipped = true;
  final int pushed;
  final int pulled;
  final bool skipped;
}
