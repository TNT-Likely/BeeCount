import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers.dart';
import '../../../providers/ai_chat_providers.dart';
import '../../../utils/app_localizations_resolver.dart';
import '../../attachment_service.dart';
import '../../billing/post_processor.dart';
import '../ai_chat_run_manager.dart';
import 'ai_task_background_bridge.dart';
import 'ai_task_media_store.dart';
import 'ai_task_models.dart';
import 'ai_task_notifications.dart';
import 'ai_task_queue_service.dart';

/// 通知点击回调桥接（由 App 顶层注入，将通知 payload 路由到 AppLinkService）。
final aiTaskNotificationPayloadHandlerProvider =
    StateProvider<void Function(String payload)?>((ref) => null);

/// 全局任务中心通知服务。
final aiTaskNotificationsProvider = Provider<AiTaskNotifications>((ref) {
  return AiTaskNotifications(
    onSelectPayload: (payload) {
      ref.read(aiTaskNotificationPayloadHandlerProvider)?.call(payload);
    },
  );
});

/// 任务媒体暂存存储（同时供存储空间管理扫描使用）。
final aiTaskMediaStoreProvider = Provider<AiTaskMediaStore>((ref) {
  return AiTaskMediaStore();
});

/// 识别队列与后台 AI 聊天共用的引用计数后台保活桥接（单例，不 autoDispose）。
final aiTaskBackgroundBridgeProvider = Provider<AiTaskBackgroundBridge>((ref) {
  return AiTaskBackgroundBridge();
});

/// AI 识别任务队列核心服务（单例，不 autoDispose）。
final aiTaskQueueServiceProvider = Provider<AiTaskQueueService>((ref) {
  final service = AiTaskQueueService(
    db: ref.watch(databaseProvider),
    repository: ref.watch(repositoryProvider),
    bookkeeper: ref.watch(aiBookkeeperProvider),
    attachmentService: ref.watch(attachmentServiceProvider),
    mediaStore: ref.watch(aiTaskMediaStoreProvider),
    backgroundBridge: ref.watch(aiTaskBackgroundBridgeProvider),
    notifications: ref.watch(aiTaskNotificationsProvider),
    l10nResolver: () => resolveAppLocalizations(ref.read(languageProvider)),
    isAppInForeground: () {
      final state = WidgetsBinding.instance.lifecycleState;
      return state == null || state == AppLifecycleState.resumed;
    },
    onAfterPersist: (ledgerId, {required tags, required attachments}) async {
      await PostProcessor.runC(
        ref.container,
        ledgerId: ledgerId,
        tags: tags,
        attachments: attachments,
      );
      ref.read(statsRefreshProvider.notifier).state++;
      ref.invalidate(countsForLedgerProvider(ledgerId));
    },
  );
  ref.onDispose(service.dispose);
  return service;
});

/// 全部任务 + 草稿的响应式流（遵循 Local-First 原则：不加 autoDispose，避免切页闪屏）。
/// 仅监听本地数据库表，不提前拉起队列服务、仓储日志与平台保活桥接。
final aiTasksStreamProvider = StreamProvider<List<AiTaskWithDrafts>>((ref) {
  final db = ref.watch(databaseProvider);
  return AiTaskQueueService.watchAllTasksWithDraftsOn(db);
});

/// 聚合后的任务计数摘要（首页状态条、我的角标、智能记账页入口实时复用）。
final aiTaskSummaryProvider = Provider<AiTaskSummaryCounts>((ref) {
  final items = ref.watch(aiTasksStreamProvider).valueOrNull;
  if (items == null) return AiTaskSummaryCounts.empty;
  return AiTaskQueueService.computeSummary(items);
});

/// 识别任务队列 + AI 后台对话任务的统一提醒摘要（首页、我的、智能记账、任务中心共用）。
class AiAttentionSummary {
  const AiAttentionSummary({
    required this.taskSummary,
    required this.chatSummary,
  });

  final AiTaskSummaryCounts taskSummary;
  final AiChatRunsSummary chatSummary;

  int get awaitingConfirmationCount =>
      taskSummary.pendingDraftCount + chatSummary.awaitingConfirmationCount;

  int get runningCount => taskSummary.activeCount + chatSummary.runningCount;

  int get anomalyCount => taskSummary.anomalyCount + chatSummary.anomalyCount;

  int get completedUnreadChatCount => chatSummary.completedUnreadCount;

  int get attentionCount =>
      taskSummary.pendingDraftCount +
      taskSummary.anomalyCount +
      chatSummary.awaitingConfirmationCount +
      chatSummary.anomalyCount +
      chatSummary.completedUnreadCount;

  bool get hasAttention => taskSummary.hasAttention || chatSummary.hasAttention;

  bool get hasHomeBanner =>
      taskSummary.hasHomeBanner || chatSummary.hasHomeBanner;

  int get totalTrackedCount =>
      taskSummary.totalCount + chatSummary.allTrackedRuns.length;

  static const empty = AiAttentionSummary(
    taskSummary: AiTaskSummaryCounts.empty,
    chatSummary: AiChatRunsSummary.empty,
  );
}

/// 统一聚合摘要 Provider（保持 Home / Mine / SmartBilling / TaskCenter 100% 一致）。
final aiAttentionSummaryProvider = Provider<AiAttentionSummary>((ref) {
  final taskSummary = ref.watch(aiTaskSummaryProvider);
  final chatSummary = ref.watch(aiChatRunsSummaryProvider);
  return AiAttentionSummary(
    taskSummary: taskSummary,
    chatSummary: chatSummary,
  );
});

/// 前台轻提示事件流。
final aiTaskToastEventsProvider = StreamProvider<AiTaskToastEvent>((ref) {
  return ref.watch(aiTaskQueueServiceProvider).toastEvents;
});
