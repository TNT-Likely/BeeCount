import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../ai/core/ai_extraction_engine.dart';
import '../../../ai/core/bill_info.dart';
import '../../../ai/core/prompt_builder.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_manager.dart';
import '../../../data/db.dart';
import '../../../data/repositories/base_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../attachment_service.dart';
import '../../system/logger_service.dart';
import '../ai_bookkeeper.dart';
import '../bookkeeping_result.dart';
import 'ai_task_background_bridge.dart';
import 'ai_task_media_store.dart';
import 'ai_task_models.dart';
import 'ai_task_notifications.dart';

typedef AiTaskPostPersistCallback = Future<void> Function(
  int ledgerId, {
  required bool tags,
  required bool attachments,
});

/// AI 识别任务中心与后台串行执行引擎（Layer 2.5，严格 Local-First）。
///
/// 核心保证：
/// 1. 所有任务与待确认草稿仅存本地 SQLite，绝不进入云同步；确认入账写入正式
///    `transactions` 后再由既有同步引擎推送。
/// 2. 严格串行消费（concurrency = 1），避免端侧视觉/文本/语音模型并发加载 OOM。
/// 3. 确认入账采用 SQLite 原子条件更新 `pending -> confirming` 抢锁，杜绝双击重复记账。
/// 4. 媒体文件入队即隔离拷贝到应用私有目录，确认/忽略/过期后自动回收。
class AiTaskQueueService {
  static const _tag = 'AiTaskQueue';
  static const _uuid = Uuid();
  static const maxAutoRetries = 2;
  static const historyRetention = Duration(days: 7);

  final BeeDatabase _db;
  final BaseRepository _repo;
  final AiBookkeeper _bookkeeper;
  final AttachmentService? _attachmentService;
  final AiTaskMediaStore _mediaStore;
  final AiTaskBackgroundBridge _bgBridge;
  final AiTaskNotifications? _notifications;
  final AppLocalizations Function() _l10nResolver;
  final Future<String?> Function(AICapabilityType capability)?
      _providerLabelResolver;
  final AiTaskPostPersistCallback? _onAfterPersist;
  final bool Function() _isAppInForeground;
  final DateTime Function() _now;

  final Map<String, Completer<AiTaskWithDrafts?>> _waiters = {};
  final Set<String> _waitersWantingForegroundToast = {};
  final Set<String> _cancelledIds = {};
  final Set<String> _stagingTaskIds = {};
  final StreamController<AiTaskToastEvent> _toastController =
      StreamController<AiTaskToastEvent>.broadcast();

  bool _processing = false;
  bool _disposed = false;
  bool _recovered = false;
  String? _runningTaskId;

  AiTaskQueueService({
    required BeeDatabase db,
    required BaseRepository repository,
    required AiBookkeeper bookkeeper,
    required AppLocalizations Function() l10nResolver,
    AttachmentService? attachmentService,
    AiTaskMediaStore? mediaStore,
    AiTaskBackgroundBridge? backgroundBridge,
    AiTaskNotifications? notifications,
    Future<String?> Function(AICapabilityType capability)?
        providerLabelResolver,
    AiTaskPostPersistCallback? onAfterPersist,
    bool Function()? isAppInForeground,
    DateTime Function()? now,
  })  : _db = db,
        _repo = repository,
        _bookkeeper = bookkeeper,
        _attachmentService = attachmentService,
        _mediaStore = mediaStore ?? AiTaskMediaStore(),
        _bgBridge = backgroundBridge ?? AiTaskBackgroundBridge(),
        _notifications = notifications,
        _l10nResolver = l10nResolver,
        _providerLabelResolver = providerLabelResolver,
        _onAfterPersist = onAfterPersist,
        _isAppInForeground = isAppInForeground ?? (() => true),
        _now = now ?? DateTime.now {
    _bgBridge.bindCallbacks(onIosExpiring: _handleIosBackgroundExpiring);
  }

  /// 前台轻提示事件流（App 在前台收到后台任务完成/失败时触发顶部 BeeToast）。
  Stream<AiTaskToastEvent> get toastEvents => _toastController.stream;

  AiTaskMediaStore get mediaStore => _mediaStore;

  /// 冷启动恢复：将上次进程被杀残留的 `running` 重置回 `queued`，恢复卡住的
  /// `confirming` 草稿，清理过期历史与孤儿目录，并自动续跑队列。
  Future<void> recoverInterruptedOnStartup() async {
    if (_recovered || _disposed) return;
    _recovered = true;
    try {
      final now = _now();
      // 回执随流水提交。中断时已有流水的草稿只恢复状态，不再入账。
      final interrupted = await (_db.select(_db.aiRecognitionDrafts)
            ..where((d) => d.status.equals(AiDraftStatus.confirming)))
          .get();
      for (final draft in interrupted) {
        await _recoverConfirmation(draft.id);
      }

      // 2. 恢复异常中断的 running 任务（跳过当前进程冷启动抢先入队并正在执行的任务）
      final runningBefore = _runningTaskId;
      final stuck = await (_db.select(_db.aiRecognitionTasks)
            ..where((t) => t.status.equals(AiTaskStatus.running)))
          .get();
      for (final task in stuck) {
        if (task.id == runningBefore || task.id == _runningTaskId) continue;
        final nextRetries = task.retryCount + 1;
        if (nextRetries <= maxAutoRetries) {
          final updated = await (_db.update(_db.aiRecognitionTasks)
                ..where((t) =>
                    t.id.equals(task.id) &
                    t.status.equals(AiTaskStatus.running)))
              .write(AiRecognitionTasksCompanion(
            status: const Value(AiTaskStatus.queued),
            stage: const Value(null),
            retryCount: Value(nextRetries),
            updatedAt: Value(now),
          ));
          if (updated > 0) {
            logger.info(
                _tag, '冷启动恢复中断任务回队列: ${task.id} (retry=$nextRetries)');
          }
        } else {
          final l10n = _l10nResolver();
          final updated = await (_db.update(_db.aiRecognitionTasks)
                ..where((t) =>
                    t.id.equals(task.id) &
                    t.status.equals(AiTaskStatus.running)))
              .write(AiRecognitionTasksCompanion(
            status: const Value(AiTaskStatus.failed),
            stage: const Value(null),
            errorCode: const Value('interrupted'),
            errorMessage: Value(l10n.aiTaskErrorInterrupted),
            finishedAt: Value(now),
            updatedAt: Value(now),
          ));
          if (updated > 0) {
            logger.warning(_tag, '中断任务超过重试上限，标记失败: ${task.id}');
          }
        }
      }

      // 3. 清理超过 7 天的已处理任务与孤儿暂存目录
      await cleanupExpiredTasks();

      // 4. 若队列中仍有待执行项，自动续跑
      _kickWorker();
    } catch (e, st) {
      logger.error(_tag, '启动恢复任务队列失败', e, st);
    }
  }

  /// App 回到前台时调用：若 iOS 后台被挂起导致有积压 `queued` 任务，立刻续跑。
  void resumeQueue() {
    if (_disposed) return;
    _kickWorker();
  }

  /// 返回当前所有受保护（活跃/待确认/异常可重跑/正在暂存落盘）任务的 ID 集合，供存储清理防护。
  Future<Set<String>> protectedMediaTaskIds() async {
    final stagingBefore = Set<String>.of(_stagingTaskIds);
    final rows = await _db.select(_db.aiRecognitionTasks).get();
    return {
      ...stagingBefore,
      for (final row in rows)
        if (AiTaskStatus.protectsMedia(row.status)) row.id,
      ..._stagingTaskIds,
    };
  }

  /// 清理超过 7 天的已终态任务及孤儿媒体目录。
  Future<void> cleanupExpiredTasks() async {
    try {
      final cutoff = _now().subtract(historyRetention);
      final expired = await (_db.select(_db.aiRecognitionTasks)
            ..where((t) =>
                t.status.isIn(const [
                  AiTaskStatus.confirmed,
                  AiTaskStatus.autoBooked,
                  AiTaskStatus.discarded,
                  AiTaskStatus.cancelled,
                ]) &
                t.updatedAt.isSmallerThanValue(cutoff)))
          .get();
      for (final task in expired) {
        await (_db.delete(_db.aiRecognitionDrafts)
              ..where((d) => d.taskId.equals(task.id)))
            .go();
        await (_db.delete(_db.aiRecognitionTasks)
              ..where((t) => t.id.equals(task.id)))
            .go();
        await _mediaStore.deleteTaskDir(task.id);
      }
      await _mediaStore.cleanupOrphanDirs(
        const {},
        resolveProtectedTaskIds: protectedMediaTaskIds,
      );
    } catch (e) {
      logger.debug(_tag, '清理过期 AI 任务失败(忽略): $e');
    }
  }

  // ============================================================
  // 入队入口（统一零网络阻塞，快照当前设置）
  // ============================================================

  Future<String> enqueueImage({
    required File originalFile,
    File? recognitionFile,
    required String sourceType,
    required int ledgerId,
    required String ledgerName,
    required List<String> billingTypes,
    required bool reviewBeforeSave,
    required bool autoAddAttachment,
    required bool keepOriginal,
  }) async {
    final id = _uuid.v4();
    _stagingTaskIds.add(id);
    try {
      final staged = await _mediaStore.stageImage(
        taskId: id,
        originalFile: originalFile,
        recognitionFile: recognitionFile,
      );
      final now = _now();
      await _db.into(_db.aiRecognitionTasks).insert(
            AiRecognitionTasksCompanion.insert(
              id: id,
              sourceType: sourceType,
              status: AiTaskStatus.queued,
              landingMode: reviewBeforeSave
                  ? AiTaskLandingMode.review
                  : AiTaskLandingMode.autoBook,
              targetLedgerId: ledgerId,
              targetLedgerName: Value(ledgerName),
              autoAddAttachment: Value(autoAddAttachment),
              keepOriginal: Value(keepOriginal),
              stagedMediaPath: Value(staged.originalPath),
              recognitionMediaPath: Value(staged.recognitionPath),
              billingTypesJson: Value(jsonEncode(billingTypes)),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } catch (_) {
      await _mediaStore.deleteTaskDir(id);
      rethrow;
    } finally {
      _stagingTaskIds.remove(id);
    }
    logger.info(_tag,
        '图片任务入队: id=$id, source=$sourceType, landing=${reviewBeforeSave ? "review" : "auto_book"}');
    _kickWorker();
    return id;
  }

  Future<String> enqueueAudio({
    required File audioFile,
    required int ledgerId,
    required String ledgerName,
    required List<String> billingTypes,
    required bool reviewBeforeSave,
  }) async {
    final id = _uuid.v4();
    _stagingTaskIds.add(id);
    try {
      final stagedPath = await _mediaStore.stageAudio(
        taskId: id,
        audioFile: audioFile,
      );
      final now = _now();
      await _db.into(_db.aiRecognitionTasks).insert(
            AiRecognitionTasksCompanion.insert(
              id: id,
              sourceType: AiTaskSourceType.voice,
              status: AiTaskStatus.queued,
              landingMode: reviewBeforeSave
                  ? AiTaskLandingMode.review
                  : AiTaskLandingMode.autoBook,
              targetLedgerId: ledgerId,
              targetLedgerName: Value(ledgerName),
              autoAddAttachment: const Value(false),
              keepOriginal: const Value(false),
              stagedMediaPath: Value(stagedPath),
              billingTypesJson: Value(jsonEncode(billingTypes)),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    } catch (_) {
      await _mediaStore.deleteTaskDir(id);
      rethrow;
    } finally {
      _stagingTaskIds.remove(id);
    }
    logger.info(_tag,
        '语音任务入队: id=$id, landing=${reviewBeforeSave ? "review" : "auto_book"}');
    _kickWorker();
    return id;
  }

  Future<String> enqueueText({
    required String text,
    required int ledgerId,
    required String ledgerName,
    required List<String> billingTypes,
    required bool reviewBeforeSave,
    String sourceType = AiTaskSourceType.shortcutText,
  }) async {
    final id = _uuid.v4();
    final now = _now();
    await _db.into(_db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: id,
            sourceType: sourceType,
            status: AiTaskStatus.queued,
            landingMode: reviewBeforeSave
                ? AiTaskLandingMode.review
                : AiTaskLandingMode.autoBook,
            targetLedgerId: ledgerId,
            targetLedgerName: Value(ledgerName),
            autoAddAttachment: const Value(false),
            keepOriginal: const Value(false),
            rawText: Value(text),
            billingTypesJson: Value(jsonEncode(billingTypes)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    logger.info(_tag,
        '文本任务入队: id=$id, source=$sourceType, landing=${reviewBeforeSave ? "review" : "auto_book"}');
    _kickWorker();
    return id;
  }

  /// 前台模式等待某任务完成（若用户中途点「转入后台」，调用 [detachWaiter]，任务继续运行）。
  ///
  /// 同步先占位再异步核对终态，确保调用方紧接着触发 [detachWaiter] 时不会竞态漏解绑。
  /// [suppressForegroundToast] 为 `false` 时，即使存在等待方且 App 在前台，仍会发出
  /// `toastEvents`（供分享/自动截图等无自带前景弹窗的渠道在前台展示轻提示，同时不重复发系统通知）。
  Future<AiTaskWithDrafts?> waitForTask(
    String taskId, {
    bool suppressForegroundToast = true,
  }) {
    if (!suppressForegroundToast) {
      _waitersWantingForegroundToast.add(taskId);
    }
    final completer =
        _waiters.putIfAbsent(taskId, () => Completer<AiTaskWithDrafts?>());
    unawaited(_completeIfAlreadyTerminal(taskId, completer));
    return completer.future;
  }

  Future<void> _completeIfAlreadyTerminal(
    String taskId,
    Completer<AiTaskWithDrafts?> completer,
  ) async {
    try {
      if (_disposed || completer.isCompleted) return;
      final existing = await getTaskWithDrafts(taskId);
      if (completer.isCompleted) return;
      if (existing != null && !AiTaskStatus.isActive(existing.task.status)) {
        if (identical(_waiters[taskId], completer)) {
          _waiters.remove(taskId);
        }
        completer.complete(existing);
      }
    } catch (_) {
      // 忽略关闭期间的查询异常
    }
  }

  /// 前台等待弹窗点「转入后台」时解绑前台 waiter，让任务完成后正常触发后台通知/顶部轻提示。
  void detachWaiter(String taskId) {
    _waitersWantingForegroundToast.remove(taskId);
    final waiter = _waiters.remove(taskId);
    if (waiter != null && !waiter.isCompleted) {
      waiter.complete(null);
    }
  }

  // ============================================================
  // 查询与响应式流
  // ============================================================

  Future<AiTaskWithDrafts?> getTaskWithDrafts(String taskId) async {
    final task = await (_db.select(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (task == null) return null;
    final drafts = await (_db.select(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(taskId))
          ..orderBy([(d) => OrderingTerm.asc(d.sortIndex)]))
        .get();
    return AiTaskWithDrafts(task: task, drafts: drafts);
  }

  Stream<List<AiTaskWithDrafts>> watchAllTasksWithDrafts() =>
      watchAllTasksWithDraftsOn(_db);

  /// 仅依赖本地数据库的任务流，避免只读状态角标时提前拉起仓储与平台桥接。
  static Stream<List<AiTaskWithDrafts>> watchAllTasksWithDraftsOn(
    BeeDatabase db,
  ) {
    final taskStream = (db.select(db.aiRecognitionTasks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
    final draftStream = (db.select(db.aiRecognitionDrafts)
          ..orderBy([(d) => OrderingTerm.asc(d.sortIndex)]))
        .watch();

    late final StreamController<List<AiTaskWithDrafts>> controller;
    List<AiRecognitionTask>? latestTasks;
    List<AiRecognitionDraft>? latestDrafts;
    StreamSubscription<List<AiRecognitionTask>>? subTasks;
    StreamSubscription<List<AiRecognitionDraft>>? subDrafts;

    void emit() {
      final tasks = latestTasks;
      final drafts = latestDrafts;
      if (tasks == null || drafts == null || controller.isClosed) return;
      final byTask = <String, List<AiRecognitionDraft>>{};
      for (final d in drafts) {
        byTask.putIfAbsent(d.taskId, () => []).add(d);
      }
      controller.add([
        for (final t in tasks)
          AiTaskWithDrafts(task: t, drafts: byTask[t.id] ?? const []),
      ]);
    }

    controller = StreamController<List<AiTaskWithDrafts>>.broadcast(
      onListen: () {
        subTasks?.cancel();
        subDrafts?.cancel();
        subTasks = taskStream.listen((v) {
          latestTasks = v;
          emit();
        }, onError: controller.addError);
        subDrafts = draftStream.listen((v) {
          latestDrafts = v;
          emit();
        }, onError: controller.addError);
      },
      onCancel: () {
        final t = subTasks;
        final d = subDrafts;
        subTasks = null;
        subDrafts = null;
        if (t != null) unawaited(t.cancel());
        if (d != null) unawaited(d.cancel());
      },
    );
    return controller.stream;
  }

  static AiTaskSummaryCounts computeSummary(List<AiTaskWithDrafts> items) {
    var pendingTasks = 0;
    var pendingDrafts = 0;
    var running = 0;
    var queued = 0;
    var failed = 0;
    var noBill = 0;
    var done = 0;
    AiRecognitionTask? activeRunning;

    for (final item in items) {
      switch (item.task.status) {
        case AiTaskStatus.pendingReview:
          final count = item.pendingDrafts.length;
          if (count > 0) {
            pendingTasks++;
            pendingDrafts += count;
          }
          break;
        case AiTaskStatus.running:
          running++;
          activeRunning ??= item.task;
          break;
        case AiTaskStatus.queued:
          queued++;
          break;
        case AiTaskStatus.failed:
          failed++;
          break;
        case AiTaskStatus.noBill:
          noBill++;
          break;
        default:
          done++;
          break;
      }
    }
    return AiTaskSummaryCounts(
      pendingTaskCount: pendingTasks,
      pendingDraftCount: pendingDrafts,
      runningCount: running,
      queuedCount: queued,
      failedCount: failed,
      noBillCount: noBill,
      doneCount: done,
      totalCount: items.length,
      activeRunningTask: activeRunning,
    );
  }

  // ============================================================
  // 串行消费循环（concurrency = 1）
  // ============================================================

  void _kickWorker() {
    if (_processing || _disposed) return;
    unawaited(_processLoop());
  }

  Future<void> _processLoop() async {
    if (_processing || _disposed) return;
    _processing = true;
    try {
      while (!_disposed) {
        final queuedList = await (_db.select(_db.aiRecognitionTasks)
              ..where((t) => t.status.equals(AiTaskStatus.queued))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
        if (queuedList.isEmpty) break;

        final next = queuedList.first;
        if (_cancelledIds.remove(next.id)) {
          await _finalizeCancelled(next.id);
          continue;
        }

        final l10n = _l10nResolver();
        await _bgBridge.startOrUpdate(
          title: l10n.aiTaskBgServiceTitle,
          body: l10n.aiTaskBgServiceBody(queuedList.length),
          pendingCount: queuedList.length,
        );

        _runningTaskId = next.id;
        try {
          await _executeTask(next);
        } finally {
          _runningTaskId = null;
        }
      }
    } finally {
      _processing = false;
      await _bgBridge.stop();
    }
  }

  Future<void> _executeTask(AiRecognitionTask task) async {
    final startedAt = _now();
    final sw = Stopwatch()..start();
    final providerLabel = await _resolveTaskProviderLabel(task.sourceType);

    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(task.id)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.running),
      stage: Value(AiTaskSourceType.isAudio(task.sourceType)
          ? AiTaskStage.transcribing
          : AiTaskStage.preparing),
      providerLabel: Value(providerLabel),
      startedAt: Value(startedAt),
      errorCode: const Value(null),
      errorMessage: const Value(null),
      updatedAt: Value(startedAt),
    ));

    String? recognizedText = task.rawText;
    try {
      if (AiTaskSourceType.isImageLike(task.sourceType) &&
          task.landingMode == AiTaskLandingMode.autoBook) {
        await _executeImageAutoBook(task, sw);
        return;
      }

      List<BillInfo> bills;

      if (AiTaskSourceType.isImageLike(task.sourceType)) {
        final imagePath = task.recognitionMediaPath ?? task.stagedMediaPath;
        if (imagePath == null || !await File(imagePath).exists()) {
          throw StateError(_l10nResolver().aiTaskErrorMediaMissing);
        }
        await _updateStage(task.id, AiTaskStage.inferring);
        bills = await _bookkeeper.extractImageBills(
          image: File(imagePath),
          ledgerId: task.targetLedgerId,
          billGuard: PromptBuilder.billGuardForImage,
        );
      } else if (AiTaskSourceType.isAudio(task.sourceType)) {
        final audioPath = task.stagedMediaPath;
        if (audioPath == null || !await File(audioPath).exists()) {
          throw StateError(_l10nResolver().aiTaskErrorMediaMissing);
        }
        final audioResult = await _bookkeeper.extractAudioBills(
          audio: File(audioPath),
          ledgerId: task.targetLedgerId,
          onTranscribed: (text) async {
            // 只发布完整转写。取消或删除后，迟到的结果不得改写任务。
            await (_db.update(_db.aiRecognitionTasks)
                  ..where((t) =>
                      t.id.equals(task.id) &
                      t.status.equals(AiTaskStatus.running)))
                .write(AiRecognitionTasksCompanion(
              stage: const Value(AiTaskStage.inferring),
              rawText: Value(text),
              updatedAt: Value(_now()),
            ));
          },
        );
        bills = audioResult.bills;
        recognizedText = audioResult.recognizedText;
      } else {
        final rawText = task.rawText?.trim() ?? '';
        if (rawText.isEmpty) {
          bills = const [];
        } else {
          await _updateStage(task.id, AiTaskStage.inferring);
          bills = await AIProviderManager.withTextProvider(() =>
              _bookkeeper.extractTextBills(
                text: rawText,
                ledgerId: task.targetLedgerId,
              ));
        }
      }

      // 识别完成后立即清理压缩识别副本，保留原图给核对/挂附件
      await _mediaStore.deleteRecognitionCopy(task.recognitionMediaPath);

      if (_cancelledIds.remove(task.id)) {
        await _finalizeCancelled(task.id);
        return;
      }

      sw.stop();
      final elapsedMs = sw.elapsedMilliseconds;

      if (bills.isEmpty) {
        final finishedAt = _now();
        await (_db.update(_db.aiRecognitionTasks)
              ..where((t) => t.id.equals(task.id)))
            .write(AiRecognitionTasksCompanion(
          status: const Value(AiTaskStatus.noBill),
          stage: const Value(null),
          recognitionMediaPath: const Value(null),
          rawText: Value(recognizedText),
          elapsedMs: Value(elapsedMs),
          finishedAt: Value(finishedAt),
          updatedAt: Value(finishedAt),
        ));
        await _finishAndNotify(task);
        return;
      }

      await _updateStage(task.id, AiTaskStage.matching);
      final billingTypes = _decodeStringList(task.billingTypesJson);

      if (task.landingMode == AiTaskLandingMode.autoBook) {
        await _persistAutoBook(
          task: task,
          bills: bills,
          billingTypes: billingTypes,
          recognizedText: recognizedText,
          elapsedMs: elapsedMs,
        );
      } else {
        await _savePendingReviewDrafts(
          task: task,
          bills: bills,
          recognizedText: recognizedText,
          elapsedMs: elapsedMs,
        );
      }
    } catch (e, st) {
      sw.stop();
      logger.error(_tag, '任务执行失败: ${task.id}', e, st);
      if (_cancelledIds.remove(task.id)) {
        await _finalizeCancelled(task.id);
        return;
      }
      if (e is AudioExtractionException &&
          e.recognizedText != null &&
          e.recognizedText!.trim().isNotEmpty) {
        recognizedText = e.recognizedText;
      }
      final cause = e is AudioExtractionException ? e.cause : e;
      final finishedAt = _now();
      await (_db.update(_db.aiRecognitionTasks)
            ..where((t) => t.id.equals(task.id)))
          .write(AiRecognitionTasksCompanion(
        status: const Value(AiTaskStatus.failed),
        stage: const Value(null),
        rawText: recognizedText != null
            ? Value(recognizedText)
            : const Value.absent(),
        elapsedMs: Value(sw.elapsedMilliseconds),
        errorCode: Value(cause.runtimeType.toString()),
        errorMessage: Value(_friendlyError(cause)),
        finishedAt: Value(finishedAt),
        updatedAt: Value(finishedAt),
      ));
      await _finishAndNotify(task);
    }
  }

  /// 图片自动入账路径：直接复用 `AiBookkeeper.fromImage` 主链路（兼顾生产与 mock 契约）。
  Future<void> _executeImageAutoBook(
    AiRecognitionTask task,
    Stopwatch sw,
  ) async {
    final imagePath = task.recognitionMediaPath ?? task.stagedMediaPath;
    if (imagePath == null || !await File(imagePath).exists()) {
      throw StateError(_l10nResolver().aiTaskErrorMediaMissing);
    }
    await _updateStage(task.id, AiTaskStage.inferring);

    final l10n = _l10nResolver();
    final billingTypes = _decodeStringList(task.billingTypesJson);
    final shouldAttach = task.autoAddAttachment &&
        task.stagedMediaPath != null &&
        await File(task.stagedMediaPath!).exists();

    final result = await _bookkeeper.fromImage(
      image: File(imagePath),
      ledgerId: task.targetLedgerId,
      billingTypes: billingTypes,
      billGuard: PromptBuilder.billGuardForImage,
      l10n: l10n,
      onSaved: shouldAttach && _attachmentService != null
          ? (txId, _) async {
              await _attachmentService.saveAttachment(
                transactionId: txId,
                sourceFile: File(task.stagedMediaPath!),
                index: 0,
                urgent: AiTaskSourceType.isBackgroundTrigger(task.sourceType),
              );
            }
          : null,
    );

    await _mediaStore.deleteRecognitionCopy(task.recognitionMediaPath);
    if (_cancelledIds.remove(task.id)) {
      await _finalizeCancelled(task.id);
      return;
    }

    sw.stop();
    final elapsedMs = sw.elapsedMilliseconds;
    final finishedAt = _now();
    if (!result.success) {
      await (_db.update(_db.aiRecognitionTasks)
            ..where((t) => t.id.equals(task.id)))
          .write(AiRecognitionTasksCompanion(
        status: const Value(AiTaskStatus.noBill),
        stage: const Value(null),
        recognitionMediaPath: const Value(null),
        elapsedMs: Value(elapsedMs),
        finishedAt: Value(finishedAt),
        updatedAt: Value(finishedAt),
      ));
      await _finishAndNotify(task);
      return;
    }

    await _recordAutoBookHistory(
      task: task,
      result: result,
      recognizedText: task.rawText,
      shouldAttach: shouldAttach,
      elapsedMs: elapsedMs,
      finishedAt: finishedAt,
    );
  }

  Future<void> _persistAutoBook({
    required AiRecognitionTask task,
    required List<BillInfo> bills,
    required List<String> billingTypes,
    required String? recognizedText,
    required int elapsedMs,
  }) async {
    final l10n = _l10nResolver();
    final shouldAttach = task.autoAddAttachment &&
        AiTaskSourceType.isImageLike(task.sourceType) &&
        task.stagedMediaPath != null &&
        await File(task.stagedMediaPath!).exists();

    final result = await _bookkeeper.persistBills(
      bills: bills,
      ledgerId: task.targetLedgerId,
      billingTypes: billingTypes,
      l10n: l10n,
      sourceText: recognizedText,
      onSaved: shouldAttach && _attachmentService != null
          ? (txId, _) async {
              await _attachmentService.saveAttachment(
                transactionId: txId,
                sourceFile: File(task.stagedMediaPath!),
                index: 0,
                urgent: AiTaskSourceType.isBackgroundTrigger(task.sourceType),
              );
            }
          : null,
    );

    final finishedAt = _now();
    if (!result.success) {
      await (_db.update(_db.aiRecognitionTasks)
            ..where((t) => t.id.equals(task.id)))
          .write(AiRecognitionTasksCompanion(
        status: const Value(AiTaskStatus.failed),
        stage: const Value(null),
        recognitionMediaPath: const Value(null),
        rawText: Value(recognizedText),
        elapsedMs: Value(elapsedMs),
        errorCode: const Value('persist_failed'),
        errorMessage: Value(l10n.aiOcrCheckLog),
        finishedAt: Value(finishedAt),
        updatedAt: Value(finishedAt),
      ));
      await _finishAndNotify(task);
      return;
    }

    await _recordAutoBookHistory(
      task: task,
      result: result,
      recognizedText: recognizedText,
      shouldAttach: shouldAttach,
      elapsedMs: elapsedMs,
      finishedAt: finishedAt,
    );
  }

  Future<void> _recordAutoBookHistory({
    required AiRecognitionTask task,
    required BookkeepingResult result,
    required String? recognizedText,
    required bool shouldAttach,
    required int elapsedMs,
    required DateTime finishedAt,
  }) async {
    // 写入已自动入账的草稿历史记录（便于近 7 天在「已处理」回看与跳详情）
    await (_db.delete(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(task.id)))
        .go();
    for (var i = 0; i < result.savedBills.length; i++) {
      final b = result.savedBills[i];
      final txId = i < result.transactionIds.length
          ? result.transactionIds[i]
          : null;
      await _db.into(_db.aiRecognitionDrafts).insert(
            AiRecognitionDraftsCompanion.insert(
              id: _uuid.v4(),
              taskId: task.id,
              sortIndex: Value(i),
              status: AiDraftStatus.autoBooked,
              type: b.type?.name ?? 'expense',
              amount: (b.amount ?? 0).abs(),
              currencyCode: Value(b.currency),
              happenedAt: b.time ?? finishedAt,
              note: Value(b.note),
              ledgerId: task.targetLedgerId,
              categoryName: Value(b.category),
              accountName: Value(b.account),
              attachSourceImage: Value(shouldAttach),
              confirmedTransactionId: Value(txId),
              rawBillJson: Value(jsonEncode(b.toJson())),
            ),
          );
    }

    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(task.id)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.autoBooked),
      stage: const Value(null),
      stagedMediaPath: const Value(null),
      recognitionMediaPath: const Value(null),
      rawText: Value(recognizedText),
      elapsedMs: Value(elapsedMs),
      finishedAt: Value(finishedAt),
      updatedAt: Value(finishedAt),
    ));
    await _mediaStore.deleteTaskDir(task.id);

    if (_onAfterPersist != null) {
      try {
        await _onAfterPersist(
          task.targetLedgerId,
          tags: true,
          attachments: shouldAttach,
        );
      } catch (e) {
        logger.warning(_tag, '自动入账后处理异常(忽略): $e');
      }
    }

    await _finishAndNotify(
      task,
      unconvertedCurrencies: result.unconvertedCurrencies,
    );
  }

  Future<void> _savePendingReviewDrafts({
    required AiRecognitionTask task,
    required List<BillInfo> bills,
    required String? recognizedText,
    required int elapsedMs,
  }) async {
    final resolvedDrafts = await _bookkeeper.resolveDraftsForReview(
      bills: bills,
      ledgerId: task.targetLedgerId,
      sourceText: recognizedText,
    );
    final finishedAt = _now();
    if (resolvedDrafts.isEmpty) {
      await (_db.update(_db.aiRecognitionTasks)
            ..where((t) => t.id.equals(task.id)))
          .write(AiRecognitionTasksCompanion(
        status: const Value(AiTaskStatus.noBill),
        stage: const Value(null),
        recognitionMediaPath: const Value(null),
        rawText: Value(recognizedText),
        elapsedMs: Value(elapsedMs),
        finishedAt: Value(finishedAt),
        updatedAt: Value(finishedAt),
      ));
      await _finishAndNotify(task);
      return;
    }

    await (_db.delete(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(task.id)))
        .go();

    for (var i = 0; i < resolvedDrafts.length; i++) {
      final d = resolvedDrafts[i];
      final warnings = List<String>.of(d.warnings);
      if (await _hasPossibleDuplicate(
        ledgerId: d.ledgerId,
        type: d.type,
        amount: d.amount,
        happenedAt: d.happenedAt,
      )) {
        warnings.add(AiDraftWarning.possibleDuplicate);
      }
      await _db.into(_db.aiRecognitionDrafts).insert(
            AiRecognitionDraftsCompanion.insert(
              id: _uuid.v4(),
              taskId: task.id,
              sortIndex: Value(i),
              status: AiDraftStatus.pending,
              type: d.type,
              amount: d.amount,
              currencyCode: Value(d.currencyCode),
              happenedAt: d.happenedAt,
              note: Value(d.note),
              ledgerId: d.ledgerId,
              categoryId: Value(d.categoryId),
              categoryName: Value(d.categoryName),
              accountId: Value(d.accountId),
              accountName: Value(d.accountName),
              toAccountId: Value(d.toAccountId),
              toAccountName: Value(d.toAccountName),
              attachSourceImage: Value(task.autoAddAttachment &&
                  AiTaskSourceType.isImageLike(task.sourceType)),
              warningsJson: Value(jsonEncode(warnings)),
              rawBillJson: Value(jsonEncode(d.bill.toJson())),
            ),
          );
    }

    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(task.id)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.pendingReview),
      stage: const Value(null),
      recognitionMediaPath: const Value(null),
      rawText: Value(recognizedText),
      elapsedMs: Value(elapsedMs),
      finishedAt: Value(finishedAt),
      updatedAt: Value(finishedAt),
    ));

    await _finishAndNotify(task);
  }

  /// 检查目标账本前后 ±10 分钟内是否已有同金额同方向的正式交易。
  Future<bool> _hasPossibleDuplicate({
    required int ledgerId,
    required String type,
    required double amount,
    required DateTime happenedAt,
  }) async {
    try {
      final start = happenedAt.subtract(const Duration(minutes: 10));
      final end = happenedAt.add(const Duration(minutes: 10));
      final nearby = await (_db.select(_db.transactions)
            ..where((t) =>
                t.ledgerId.equals(ledgerId) &
                t.type.equals(type) &
                t.happenedAt.isBiggerOrEqualValue(start) &
                t.happenedAt.isSmallerOrEqualValue(end)))
          .get();
      return nearby.any((t) => (t.amount - amount).abs() < 0.005);
    } catch (_) {
      return false;
    }
  }

  // ============================================================
  // 用户操作：确认入账 / 完整编辑器回写 / 批量确认 / 忽略 / 重试 / 取消
  // ============================================================

  /// 确认单笔草稿入账（原子 CAS 防双击重入）。返回正式交易 ID，跳过/失败返回 null。
  Future<int?> confirmDraft(String draftId) async {
    final draft = await (_db.select(_db.aiRecognitionDrafts)
          ..where((d) => d.id.equals(draftId)))
        .getSingleOrNull();
    if (draft == null) return null;

    // 原子抢锁：只有处于 pending 状态的草稿才能进入 confirming
    final claimed = await (_db.update(_db.aiRecognitionDrafts)
          ..where((d) =>
              d.id.equals(draftId) & d.status.equals(AiDraftStatus.pending)))
        .write(const AiRecognitionDraftsCompanion(
      status: Value(AiDraftStatus.confirming),
    ));
    if (claimed == 0) return draft.confirmedTransactionId;

    try {
      final task = await (_db.select(_db.aiRecognitionTasks)
            ..where((t) => t.id.equals(draft.taskId)))
          .getSingleOrNull();
      if (task == null) {
        await _recoverConfirmation(draftId);
        return null;
      }

      // 校验目标账本仍然存在
      final ledger = await _repo.getLedgerById(draft.ledgerId);
      if (ledger == null) {
        final warnings = List<String>.of(draft.warnings);
        if (!warnings.contains(AiDraftWarning.ledgerMissing)) {
          warnings.add(AiDraftWarning.ledgerMissing);
        }
        await (_db.update(_db.aiRecognitionDrafts)
              ..where((d) => d.id.equals(draftId)))
            .write(AiRecognitionDraftsCompanion(
          status: const Value(AiDraftStatus.pending),
          warningsJson: Value(jsonEncode(warnings)),
        ));
        return null;
      }

      final l10n = _l10nResolver();
      final billingTypes = _decodeStringList(task.billingTypesJson);
      final shouldAttach = draft.attachSourceImage &&
          AiTaskSourceType.isImageLike(task.sourceType) &&
          task.stagedMediaPath != null &&
          await File(task.stagedMediaPath!).exists();

      final result = await _bookkeeper.persistBills(
        bills: [draft.toBillInfo()],
        ledgerId: draft.ledgerId,
        billingTypes: billingTypes,
        l10n: l10n,
        sourceText: task.rawText,
        // 收据与流水一起提交。保存标签、图片、更新展示名称等后续步骤
        // 即使失败，也不能把已入账的草稿重新开放给下一次确认。
        commitTransaction: (insert) => _db.transaction(() async {
          final id = await insert();
          final updated = await (_db.update(_db.aiRecognitionDrafts)
                ..where((d) =>
                    d.id.equals(draftId) &
                    d.status.equals(AiDraftStatus.confirming)))
              .write(AiRecognitionDraftsCompanion(
            confirmedTransactionId: Value(id),
          ));
          if (updated != 1) throw StateError('草稿确认状态已变化');
          return id;
        }),
        onSaved: shouldAttach && _attachmentService != null
            ? (txId, _) async {
                await _attachmentService.saveAttachment(
                  transactionId: txId,
                  sourceFile: File(task.stagedMediaPath!),
                  index: 0,
                );
              }
            : null,
      );

      final txId = result.firstTransactionId;
      if (txId == null) {
        await _recoverConfirmation(draftId);
        return null;
      }

      final savedBill = result.firstBill;
      await (_db.update(_db.aiRecognitionDrafts)
            ..where((d) => d.id.equals(draftId)))
          .write(AiRecognitionDraftsCompanion(
        status: const Value(AiDraftStatus.confirmed),
        categoryName: Value(savedBill?.category ?? draft.categoryName),
        accountName: Value(savedBill?.account ?? draft.accountName),
      ));

      await _syncParentStatusAfterDraftChange(task.id);
      if (_onAfterPersist != null) {
        await _onAfterPersist(
          draft.ledgerId,
          tags: true,
          attachments: shouldAttach,
        );
      }
      return txId;
    } catch (e, st) {
      logger.error(_tag, '确认草稿入账失败: $draftId', e, st);
      await _recoverConfirmation(draftId);
      rethrow;
    }
  }

  /// 确认整个任务下（指定或全部 pending）草稿。返回成功入账笔数。
  Future<({int confirmed, int skipped})> confirmTask(
    String taskId, {
    Set<String>? onlyDraftIds,
  }) async {
    final item = await getTaskWithDrafts(taskId);
    if (item == null) return (confirmed: 0, skipped: 0);
    var confirmed = 0;
    var skipped = 0;
    for (final draft in item.pendingDrafts) {
      if (onlyDraftIds != null && !onlyDraftIds.contains(draft.id)) continue;
      final txId = await confirmDraft(draft.id);
      if (txId != null) {
        confirmed++;
      } else {
        skipped++;
      }
    }
    // 如果用户明确只勾选了部分子草稿并确认，未勾选的其余子草稿留待确认或按需丢弃由调用方控制
    return (confirmed: confirmed, skipped: skipped);
  }

  /// 一键全部确认待确认区所有有效草稿。
  Future<({int confirmed, int skipped})> confirmAllPending() async {
    final pendingTasks = await (_db.select(_db.aiRecognitionTasks)
          ..where((t) => t.status.equals(AiTaskStatus.pendingReview))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    var confirmed = 0;
    var skipped = 0;
    for (final task in pendingTasks) {
      final res = await confirmTask(task.id);
      confirmed += res.confirmed;
      skipped += res.skipped;
    }
    return (confirmed: confirmed, skipped: skipped);
  }

  /// 当用户通过完整记账页 `TransactionEditorPage` 编辑并保存了某条待确认草稿后回调。
  Future<void> markDraftConfirmedExternally({
    required String taskId,
    required String draftId,
    required int transactionId,
    String? type,
    double? amount,
    String? categoryName,
    String? accountName,
    String? note,
  }) async {
    await (_db.update(_db.aiRecognitionDrafts)
          ..where((d) => d.id.equals(draftId)))
        .write(AiRecognitionDraftsCompanion(
      status: const Value(AiDraftStatus.confirmed),
      confirmedTransactionId: Value(transactionId),
      type: type != null ? Value(type) : const Value.absent(),
      amount: amount != null ? Value(amount) : const Value.absent(),
      categoryName:
          categoryName != null ? Value(categoryName) : const Value.absent(),
      accountName:
          accountName != null ? Value(accountName) : const Value.absent(),
      note: note != null ? Value(note) : const Value.absent(),
    ));
    await _syncParentStatusAfterDraftChange(taskId);
  }

  /// 当用户对失败/未识别任务点击「手动补记」并在完整记账页保存后回调。
  Future<void> markFailedTaskResolvedManually({
    required String taskId,
    required int transactionId,
    required int ledgerId,
    required String type,
    required double amount,
    String? categoryName,
    String? accountName,
    String? note,
  }) async {
    final now = _now();
    await (_db.delete(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(taskId)))
        .go();
    await _db.into(_db.aiRecognitionDrafts).insert(
          AiRecognitionDraftsCompanion.insert(
            id: _uuid.v4(),
            taskId: taskId,
            sortIndex: const Value(0),
            status: AiDraftStatus.confirmed,
            type: type,
            amount: amount.abs(),
            happenedAt: now,
            note: Value(note),
            ledgerId: ledgerId,
            categoryName: Value(categoryName),
            accountName: Value(accountName),
            confirmedTransactionId: Value(transactionId),
          ),
        );
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.confirmed),
      stagedMediaPath: const Value(null),
      recognitionMediaPath: const Value(null),
      errorCode: const Value(null),
      errorMessage: const Value(null),
      finishedAt: Value(now),
      updatedAt: Value(now),
    ));
    await _mediaStore.deleteTaskDir(taskId);
  }

  /// 忽略整个待确认任务（及其未确认草稿）并清理暂存媒体。
  Future<void> discardTask(String taskId) async {
    final now = _now();
    await (_db.update(_db.aiRecognitionDrafts)
          ..where((d) =>
              d.taskId.equals(taskId) & d.status.equals(AiDraftStatus.pending)))
        .write(const AiRecognitionDraftsCompanion(
      status: Value(AiDraftStatus.discarded),
    ));
    final allDrafts = await (_db.select(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(taskId)))
        .get();
    final anyConfirmed = allDrafts.any((d) =>
        d.status == AiDraftStatus.confirmed ||
        d.status == AiDraftStatus.autoBooked);
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      status: Value(anyConfirmed ? AiTaskStatus.confirmed : AiTaskStatus.discarded),
      stagedMediaPath: const Value(null),
      recognitionMediaPath: const Value(null),
      updatedAt: Value(now),
    ));
    await _mediaStore.deleteTaskDir(taskId);
  }

  /// 忽略多笔任务中的某一条草稿。
  Future<void> discardDraft(String draftId) async {
    final draft = await (_db.select(_db.aiRecognitionDrafts)
          ..where((d) => d.id.equals(draftId)))
        .getSingleOrNull();
    if (draft == null) return;
    await (_db.update(_db.aiRecognitionDrafts)
          ..where((d) => d.id.equals(draftId)))
        .write(const AiRecognitionDraftsCompanion(
      status: Value(AiDraftStatus.discarded),
    ));
    await _syncParentStatusAfterDraftChange(draft.taskId);
  }

  /// 重新识别失败或未检测到账单的任务。
  Future<bool> retryTask(
    String taskId, {
    bool? reviewBeforeSave,
  }) async {
    final task = await (_db.select(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (task == null) return false;

    if (AiTaskSourceType.isImageLike(task.sourceType) ||
        AiTaskSourceType.isAudio(task.sourceType)) {
      final path = task.stagedMediaPath;
      if (path == null || !await File(path).exists()) {
        return false;
      }
    }

    final now = _now();
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.queued),
      stage: const Value(null),
      landingMode: reviewBeforeSave == null
          ? const Value.absent()
          : Value(reviewBeforeSave
              ? AiTaskLandingMode.review
              : AiTaskLandingMode.autoBook),
      errorCode: const Value(null),
      errorMessage: const Value(null),
      finishedAt: const Value(null),
      updatedAt: Value(now),
    ));
    _kickWorker();
    return true;
  }

  /// 取消排队中或进行中的任务。
  Future<void> cancelTask(String taskId) async {
    final task = await (_db.select(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .getSingleOrNull();
    if (task == null) return;
    if (task.status == AiTaskStatus.queued) {
      await _finalizeCancelled(taskId);
    } else if (task.status == AiTaskStatus.running) {
      _cancelledIds.add(taskId);
      // 提前更新阶段给用户反馈，待当前推理返回后丢弃结果
      await _finalizeCancelled(taskId);
    }
  }

  /// 永久删除单条任务记录（如异常记录）并回收暂存媒体。
  Future<void> deleteTask(String taskId) async {
    await (_db.delete(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(taskId)))
        .go();
    await (_db.delete(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .go();
    await _mediaStore.deleteTaskDir(taskId);
  }

  /// 清空「已处理」历史记录。
  Future<void> clearHistory() async {
    final doneTasks = await (_db.select(_db.aiRecognitionTasks)
          ..where((t) => t.status.isIn(const [
                AiTaskStatus.confirmed,
                AiTaskStatus.autoBooked,
                AiTaskStatus.discarded,
                AiTaskStatus.cancelled,
              ])))
        .get();
    for (final t in doneTasks) {
      await (_db.delete(_db.aiRecognitionDrafts)
            ..where((d) => d.taskId.equals(t.id)))
          .go();
      await (_db.delete(_db.aiRecognitionTasks)
            ..where((row) => row.id.equals(t.id)))
          .go();
      await _mediaStore.deleteTaskDir(t.id);
    }
  }

  // ============================================================
  // 内部辅助
  // ============================================================

  Future<void> _syncParentStatusAfterDraftChange(String taskId) async {
    final drafts = await (_db.select(_db.aiRecognitionDrafts)
          ..where((d) => d.taskId.equals(taskId)))
        .get();
    final hasPending = drafts.any((d) =>
        d.status == AiDraftStatus.pending ||
        d.status == AiDraftStatus.confirming);
    if (hasPending) return;

    final anyConfirmed = drafts.any((d) =>
        d.status == AiDraftStatus.confirmed ||
        d.status == AiDraftStatus.autoBooked);
    final now = _now();
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      status:
          Value(anyConfirmed ? AiTaskStatus.confirmed : AiTaskStatus.discarded),
      stagedMediaPath: const Value(null),
      recognitionMediaPath: const Value(null),
      updatedAt: Value(now),
    ));
    await _mediaStore.deleteTaskDir(taskId);
  }

  Future<void> _finalizeCancelled(String taskId) async {
    final now = _now();
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      status: const Value(AiTaskStatus.cancelled),
      stage: const Value(null),
      stagedMediaPath: const Value(null),
      recognitionMediaPath: const Value(null),
      finishedAt: Value(now),
      updatedAt: Value(now),
    ));
    await _mediaStore.deleteTaskDir(taskId);
    final resolved = await getTaskWithDrafts(taskId);
    _completeWaiter(taskId, resolved);
  }

  Future<void> _recoverConfirmation(String draftId) async {
    final drafts = _db.aiRecognitionDrafts;
    final draft = await (_db.select(drafts)
          ..where((d) => d.id.equals(draftId)))
        .getSingleOrNull();
    if (draft == null || draft.status != AiDraftStatus.confirming) return;
    final saved = draft.confirmedTransactionId != null;
    final changed = await (_db.update(drafts)
          ..where((d) =>
              d.id.equals(draftId) &
              d.status.equals(AiDraftStatus.confirming) &
              (saved
                  ? d.confirmedTransactionId.isNotNull()
                  : d.confirmedTransactionId.isNull())))
        .write(AiRecognitionDraftsCompanion(
      status: Value(saved ? AiDraftStatus.confirmed : AiDraftStatus.pending),
    ));
    if (changed == 1 && saved) {
      await _syncParentStatusAfterDraftChange(draft.taskId);
    }
  }

  Future<void> _updateStage(String taskId, String stage) async {
    await (_db.update(_db.aiRecognitionTasks)
          ..where((t) => t.id.equals(taskId)))
        .write(AiRecognitionTasksCompanion(
      stage: Value(stage),
      updatedAt: Value(_now()),
    ));
  }

  Future<void> _finishAndNotify(
    AiRecognitionTask task, {
    List<String> unconvertedCurrencies = const [],
  }) async {
    final resolved = await getTaskWithDrafts(task.id);
    final allowForegroundToast =
        _waitersWantingForegroundToast.remove(task.id);
    final hadWaiter = _completeWaiter(task.id, resolved);
    await _notifyCompletion(
      task,
      resolved,
      unconvertedCurrencies: unconvertedCurrencies,
      suppressBackgroundNotify: hadWaiter,
      allowForegroundToastWhenSuppressed: allowForegroundToast,
    );
  }

  bool _completeWaiter(String taskId, AiTaskWithDrafts? result) {
    final waiter = _waiters.remove(taskId);
    if (waiter != null && !waiter.isCompleted) {
      waiter.complete(result);
      return true;
    }
    return false;
  }

  void _handleIosBackgroundExpiring() {
    final activeId = _runningTaskId;
    if (activeId == null) return;
    // 发一条轻通知提醒用户回前台续跑（队列状态仍安全持久在 SQLite）
    final notifications = _notifications;
    if (notifications != null) {
      final l10n = _l10nResolver();
      unawaited(notifications.showResult(
        l10n: l10n,
        title: l10n.aiTaskNotifyIosPausedTitle,
        body: l10n.aiTaskNotifyIosPausedBody,
        taskId: activeId,
      ));
    }
  }

  Future<void> _notifyCompletion(
    AiRecognitionTask originalTask,
    AiTaskWithDrafts? resolved, {
    List<String> unconvertedCurrencies = const [],
    bool suppressBackgroundNotify = false,
    bool allowForegroundToastWhenSuppressed = false,
  }) async {
    if (resolved == null) return;
    if (suppressBackgroundNotify && !allowForegroundToastWhenSuppressed) return;
    final task = resolved.task;
    final l10n = _l10nResolver();
    final firstDraft = resolved.drafts.isNotEmpty ? resolved.drafts.first : null;
    final count = task.status == AiTaskStatus.pendingReview
        ? resolved.pendingDrafts.length
        : resolved.drafts.length;

    final inForeground = _isAppInForeground();
    final isBackgroundTrigger =
        AiTaskSourceType.isBackgroundTrigger(task.sourceType);

    if (inForeground && !_toastController.isClosed) {
      _toastController.add(AiTaskToastEvent(
        taskId: task.id,
        status: task.status,
        sourceType: task.sourceType,
        savedOrPendingCount: count,
        firstAmount: firstDraft?.amount,
        firstNote: firstDraft?.note,
        firstType: firstDraft?.type,
        unconvertedCurrencies: unconvertedCurrencies,
        errorMessage: task.errorMessage,
      ));
    }

    if (suppressBackgroundNotify) return;

    if ((!inForeground || isBackgroundTrigger) && _notifications != null) {
      late final String title;
      late final String body;
      if (task.status == AiTaskStatus.pendingReview) {
        title = l10n.aiTaskNotifyPendingTitle(count);
        body = firstDraft != null
            ? l10n.aiTaskNotifyPendingBody(
                firstDraft.amount.toStringAsFixed(2),
                firstDraft.note?.isNotEmpty == true
                    ? firstDraft.note!
                    : (firstDraft.categoryName ?? l10n.aiTaskCenterTitle),
              )
            : l10n.aiTaskNotifyTapToReview;
      } else if (task.status == AiTaskStatus.autoBooked) {
        title = count > 1
            ? l10n.autoBillingNotifySuccessMultiTitle(count)
            : l10n.autoBillingNotifySuccessSingleTitle(
                (firstDraft?.amount ?? 0).toStringAsFixed(2));
        body = firstDraft?.note?.isNotEmpty == true
            ? l10n.autoBillingNotifySuccessSingleBodyNote(firstDraft!.note!)
            : l10n.autoBillingNotifySuccessSingleBodyDefault;
      } else if (task.status == AiTaskStatus.noBill) {
        title = l10n.autoBillingNotifyNoBillTitle;
        body = l10n.autoBillingNotifyNoBillBody;
      } else {
        title = l10n.autoBillingNotifyRecognizeFailedTitle;
        body = task.errorMessage?.isNotEmpty == true
            ? task.errorMessage!
            : l10n.autoBillingNotifyRecognizeFailedBody;
      }
      await _notifications.showResult(
        l10n: l10n,
        title: title,
        body: body,
        taskId: task.id,
      );
    }
  }

  Future<String?> _resolveTaskProviderLabel(String sourceType) async {
    if (AiTaskSourceType.isImageLike(sourceType)) {
      return _resolveProviderLabel(AICapabilityType.vision);
    }
    if (AiTaskSourceType.isAudio(sourceType)) {
      final speechLabel = await _resolveProviderLabel(AICapabilityType.speech);
      final textLabel = await _resolveProviderLabel(AICapabilityType.text);
      if (speechLabel == null || speechLabel.isEmpty) return textLabel;
      if (textLabel == null || textLabel.isEmpty || textLabel == speechLabel) {
        return speechLabel;
      }
      final prefix = '${_l10nResolver().aiRouteLocalTag} · ';
      if (speechLabel.startsWith(prefix) && textLabel.startsWith(prefix)) {
        return '$speechLabel + ${textLabel.substring(prefix.length)}';
      }
      return '$speechLabel → $textLabel';
    }
    return _resolveProviderLabel(AICapabilityType.text);
  }

  Future<String?> _resolveProviderLabel(AICapabilityType capability) async {
    if (_providerLabelResolver != null) {
      return _providerLabelResolver(capability);
    }
    try {
      final selection =
          await AIProviderManager.resolveSceneSelection(capability);
      if (selection != null && selection.isOnDevice) {
        return '${_l10nResolver().aiRouteLocalTag} · ${selection.displayName}';
      }
      return selection?.provider.name;
    } catch (_) {
      return null;
    }
  }

  static List<String> _decodeStringList(String jsonStr) {
    try {
      final list = jsonDecode(jsonStr);
      if (list is List) return list.map((e) => e.toString()).toList();
    } catch (_) {}
    return const [];
  }

  static String _friendlyError(Object error) {
    final text = error.toString();
    if (text.startsWith('Exception: ')) return text.substring(11);
    if (text.startsWith('Bad state: ')) return text.substring(11);
    return text.length > 180 ? '${text.substring(0, 180)}…' : text;
  }

  void dispose() {
    _disposed = true;
    for (final c in _waiters.values) {
      if (!c.isCompleted) c.complete(null);
    }
    _waiters.clear();
    _waitersWantingForegroundToast.clear();
    unawaited(_toastController.close());
  }
}
