import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers.dart';
import '../../../providers/ai_chat_providers.dart';
import '../../../utils/app_localizations_resolver.dart';
import '../../attachment_service.dart';
import '../../billing/post_processor.dart';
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

/// AI 识别任务队列核心服务（单例，不 autoDispose）。
final aiTaskQueueServiceProvider = Provider<AiTaskQueueService>((ref) {
  final service = AiTaskQueueService(
    db: ref.watch(databaseProvider),
    repository: ref.watch(repositoryProvider),
    bookkeeper: ref.watch(aiBookkeeperProvider),
    attachmentService: ref.watch(attachmentServiceProvider),
    mediaStore: ref.watch(aiTaskMediaStoreProvider),
    backgroundBridge: AiTaskBackgroundBridge(),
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

/// 前台轻提示事件流。
final aiTaskToastEventsProvider = StreamProvider<AiTaskToastEvent>((ref) {
  return ref.watch(aiTaskQueueServiceProvider).toastEvents;
});
