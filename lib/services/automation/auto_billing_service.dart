import 'dart:async';
import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../ai/providers/ai_provider_config.dart';
import '../../utils/app_localizations_resolver.dart';
import '../../ai/providers/ai_provider_manager.dart';
import '../../providers.dart';
import '../ai/task_center/ai_task_models.dart';
import '../ai/task_center/ai_task_providers.dart';
import '../data/tag_seed_service.dart';
import '../system/logger_service.dart';
import 'auto_billing_config.dart';

/// 自动记账服务 - 通用核心逻辑
/// Android和iOS共用的OCR识别和自动记账逻辑
class AutoBillingService {
  static const _ledgerIdKey = 'current_ledger_id';
  static const _processedScreenshotsKey = 'processed_screenshots';

  final ProviderContainer _container;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // 防重复处理
  final Set<String> _processedPaths = {};
  String? _lastProcessedPath;
  int _lastProcessedTime = 0;

  AutoBillingService(this._container) {
    _initNotifications();
    _loadProcessedScreenshots();
  }

  /// 解析当前账本 ID(Provider → SharedPreferences → 数据库默认)。
  Future<int?> _resolveLedgerId() async {
    try {
      final id = _container.read(currentLedgerIdProvider);
      return id;
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    final fromPrefs = prefs.getInt(_ledgerIdKey);
    if (fromPrefs != null) return fromPrefs;
    final repo = _container.read(repositoryProvider);
    final ledgers = await repo.getAllLedgers();
    if (ledgers.isEmpty) return null;
    final fallback = ledgers.first.id;
    await prefs.setInt(_ledgerIdKey, fallback);
    return fallback;
  }

  /// 初始化通知
  Future<void> _initNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // 同 _showNotification:通知子系统任何异常都不允许影响记账主流程
    try {
      await _notificationsPlugin.initialize(initSettings);
    } catch (e) {
      logger.warning('AutoBilling', '通知初始化失败(仅影响进度通知,不影响记账): $e');
    }
  }

  /// 加载已处理的截图列表
  Future<void> _loadProcessedScreenshots() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_processedScreenshotsKey) ?? [];
    _processedPaths.addAll(list);

    // 只保留最近N个，避免内存占用过大
    if (_processedPaths.length > AutoBillingConfig.maxProcessedCache) {
      final toRemove =
          _processedPaths.length - AutoBillingConfig.maxProcessedCache;
      _processedPaths.removeAll(_processedPaths.take(toRemove));
      await _saveProcessedScreenshots();
      logger.debug('AutoBilling', '清理已处理缓存',
          '移除=$toRemove, 保留=${AutoBillingConfig.maxProcessedCache}');
    }
  }

  /// 保存已处理的截图列表
  Future<void> _saveProcessedScreenshots() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _processedScreenshotsKey, _processedPaths.toList());
  }

  /// 标记截图已处理
  Future<void> _markAsProcessed(String path) async {
    _processedPaths.add(path);
    await _saveProcessedScreenshots();
  }

  /// 检查截图是否已处理
  bool _isProcessed(String path) {
    return _processedPaths.contains(path);
  }

  /// 核心：处理截图并自动记账
  /// [imagePath] 截图文件路径
  /// [recognitionImagePath] 可选的识别副本路径，附件仍保存 [imagePath]。
  /// [showNotification] 是否显示通知（默认true）
  /// [sourceType] 来源渠道（screenshot / share）
  /// 返回：交易记录ID，失败或进入待确认区返回null
  Future<int?> processScreenshot(
    String imagePath, {
    String? recognitionImagePath,
    bool showNotification = true,
    String sourceType = AiTaskSourceType.screenshot,
  }) async {
    final totalStartTime = DateTime.now().millisecondsSinceEpoch;
    print('📸 [AutoBilling] 开始处理截图: $imagePath');
    logger.info('AutoBilling', '开始处理截图', imagePath);

    // 防重复处理: 已处理过的跳过
    if (_isProcessed(imagePath)) {
      print('⚠️ [AutoBilling] 截图已处理过，跳过');
      logger.warning('AutoBilling', '截图已处理过，跳过', imagePath);
      return null;
    }

    // 防重复处理: 配置时间窗口内相同路径只处理一次
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastProcessedPath == imagePath &&
        (now - _lastProcessedTime) < AutoBillingConfig.duplicateCheckWindow) {
      final timeDiff = now - _lastProcessedTime;
      print('⚠️ [AutoBilling] 重复截图，跳过处理 (${timeDiff}ms前已处理)');
      logger.warning('AutoBilling', '重复截图，跳过处理', '${timeDiff}ms前已处理');
      return null;
    }

    _lastProcessedPath = imagePath;
    _lastProcessedTime = now;

    const notificationId = 1001;
    // 最终结果(成功/失败)用独立 ID,避免 iOS 把它当成对 1001 的静默更新
    const resultNotificationId = 1101;

    try {
      // 检查文件是否存在
      final file = File(imagePath);

      // 如果文件不存在,可能需要短暂等待
      // (无障碍服务直接截图时文件已就绪,ContentObserver 可能需要等待)
      if (!await file.exists()) {
        logger.info('AutoBilling', '文件尚未就绪，开始等待',
            '路径=$imagePath, 超时=${AutoBillingConfig.fileWaitTimeout}ms');

        if (showNotification) {
          final l10n =
              resolveAppLocalizations(null);
          await _showNotification(
            id: notificationId,
            title: l10n.autoBillingNotifyDetectedTitle,
            body: l10n.autoBillingNotifyWaitingFileBody,
          );
        }

        final waitStartTime = DateTime.now().millisecondsSinceEpoch;
        var waitTime = 0;
        final maxWait = AutoBillingConfig.fileWaitTimeout;

        while (waitTime < maxWait) {
          if (await file.exists() && await file.length() > 0) {
            print('✅ 文件已就绪，等待时间=${waitTime}ms');
            logger.info('AutoBilling', '文件就绪', '等待时间=${waitTime}ms');
            break;
          }
          await Future.delayed(Duration(milliseconds: AutoBillingConfig.fileCheckInterval));
          waitTime = DateTime.now().millisecondsSinceEpoch - waitStartTime;
        }

        if (!await file.exists() || await file.length() == 0) {
          logger.error('AutoBilling', '截图文件等待超时',
              '路径=$imagePath, 等待时间=${waitTime}ms, 文件存在=${await file.exists()}');
          if (showNotification) {
            final l10n =
                resolveAppLocalizations(null);
            await _showFinalNotification(
              progressId: notificationId,
              finalId: resultNotificationId,
              title: l10n.autoBillingNotifyFileUnavailableTitle,
              body: l10n.autoBillingNotifyFileUnavailableBody,
            );
          }
          return null;
        }
      } else {
        print('✅ 文件已就绪,无需等待');
        logger.debug('AutoBilling', '文件已就绪，无需等待');
      }

      // 兜底:AI vision 未配置 → 系统通知告警,引导用户去设置(后台路径无 UI
      // context,只能 push 系统通知。点击跳转由 deep link 处理,这里先不带
      // payload)
      if (!await AIProviderManager.isCapabilityConfigured(
          AICapabilityType.vision)) {
        logger.warning('AutoBilling', 'AI vision 未配置,跳过自动记账');
        if (showNotification) {
          final l10n = resolveAppLocalizations(null);
          await _showFinalNotification(
            progressId: notificationId,
            finalId: resultNotificationId,
            title: l10n.aiNotConfiguredNotificationTitle,
            body: l10n.aiNotConfiguredNotificationBody,
          );
        }
        return null;
      }

      // 更新通知：开始识别
      if (showNotification) {
        final l10n =
            resolveAppLocalizations(null);
        await _showNotification(
          id: notificationId,
          title: l10n.autoBillingNotifyRecognizingScreenshotTitle,
          body: l10n.autoBillingNotifyVisionAnalyzingBody,
        );
      }

      // AI 视觉识别 + 多笔保存(全部委托 AiBookkeeper)
      final ledgerId = await _resolveLedgerId();
      if (ledgerId == null) {
        logger.error('AutoBilling', '无可用账本');
        if (showNotification) {
          final l10n =
              resolveAppLocalizations(null);
          await _showFinalNotification(
            progressId: notificationId,
            finalId: resultNotificationId,
            title: l10n.autoBillingNotifyNoLedgerTitle,
            body: l10n.autoBillingNotifyNoLedgerBody,
          );
        }
        await _markAsProcessed(imagePath);
        return null;
      }

      final aiStartTime = DateTime.now().millisecondsSinceEpoch;
      logger.info('AutoBilling', '入队 AI 视觉识别任务');

      final prefs = await SharedPreferences.getInstance();
      final bool reviewMode =
          prefs.getBool(SmartBillingPrefKeys.reviewBeforeSave) ??
              (_container.read(smartBillingReviewBeforeSaveProvider) == true);
      final bool autoAddAttachment =
          prefs.getBool(SmartBillingPrefKeys.autoAttachment) ??
              (_container.read(smartBillingAutoAttachmentProvider) == true);
      final bool keepOriginal =
          prefs.getBool('attachment_keep_original') ?? false;
      final ledger =
          await _container.read(repositoryProvider).getLedgerById(ledgerId);
      final queue = _container.read(aiTaskQueueServiceProvider);
      final taskId = await queue.enqueueImage(
        originalFile: file,
        recognitionFile:
            recognitionImagePath == null ? null : File(recognitionImagePath),
        sourceType: sourceType,
        ledgerId: ledgerId,
        ledgerName: ledger?.name ?? '',
        billingTypes: const [
          TagSeedService.billingTypeImage,
          TagSeedService.billingTypeAi,
        ],
        reviewBeforeSave: reviewMode,
        autoAddAttachment: autoAddAttachment,
        keepOriginal: keepOriginal,
      );
      final done = await queue.waitForTask(
        taskId,
        suppressForegroundToast: false,
      );

      final aiElapsed = DateTime.now().millisecondsSinceEpoch - aiStartTime;
      logger.info('AutoBilling', 'AI 视觉任务完成',
          'taskId=$taskId, 耗时=${aiElapsed}ms, status=${done?.task.status}');

      // 不管成败,这张截图都不再处理
      await _markAsProcessed(imagePath);

      if (showNotification && Platform.isAndroid) {
        try {
          await _notificationsPlugin.cancel(notificationId);
        } catch (_) {}
      }

      if (done == null) return null;
      final l10n = resolveAppLocalizations(null);

      if (done.task.status == AiTaskStatus.pendingReview) {
        final pending = done.pendingDrafts;
        if (showNotification) {
          final first = pending.isNotEmpty ? pending.first : null;
          await _container.read(aiTaskNotificationsProvider).showResult(
                l10n: l10n,
                title: l10n.aiTaskNotifyPendingTitle(pending.length),
                body: first != null
                    ? l10n.aiTaskNotifyPendingBody(
                        first.amount.toStringAsFixed(2),
                        first.note?.isNotEmpty == true
                            ? first.note!
                            : (first.categoryName ?? l10n.aiTaskCenterTitle),
                      )
                    : l10n.aiTaskNotifyTapToReview,
                taskId: taskId,
              );
        }
        return null;
      }

      if (done.task.status != AiTaskStatus.autoBooked) {
        if (showNotification) {
          final isNoBill = done.task.status == AiTaskStatus.noBill;
          await _container.read(aiTaskNotificationsProvider).showResult(
                l10n: l10n,
                title: isNoBill
                    ? l10n.autoBillingNotifyNoBillTitle
                    : l10n.autoBillingNotifyRecognizeFailedTitle,
                body: isNoBill
                    ? l10n.autoBillingNotifyNoBillBody
                    : (done.task.errorMessage?.isNotEmpty == true
                        ? done.task.errorMessage!
                        : l10n.autoBillingNotifyRecognizeFailedBody),
                taskId: taskId,
              );
        }
        return null;
      }

      final drafts = done.drafts;
      final total = drafts.fold<double>(0, (s, d) => s + d.amount.abs());
      final firstTxId =
          drafts.isNotEmpty ? drafts.first.confirmedTransactionId : null;

      if (showNotification) {
        final firstNote = drafts.isNotEmpty ? drafts.first.note : null;
        await _container.read(aiTaskNotificationsProvider).showResult(
              l10n: l10n,
              title: drafts.length > 1
                  ? l10n.autoBillingNotifySuccessMultiTitle(drafts.length)
                  : l10n.autoBillingNotifySuccessSingleTitle(
                      total.toStringAsFixed(2)),
              body: drafts.length > 1
                  ? l10n.autoBillingNotifySuccessMultiBody(
                      total.toStringAsFixed(2))
                  : (firstNote != null && firstNote.isNotEmpty
                      ? l10n.autoBillingNotifySuccessSingleBodyNote(firstNote)
                      : l10n.autoBillingNotifySuccessSingleBodyDefault),
              taskId: taskId,
            );
      }
      logger.info('AutoBilling', '自动记账成功',
          'firstTxId=$firstTxId, 笔数=${drafts.length}, 总金额=$total');
      return firstTxId;
    } catch (e, stackTrace) {
      print('❌ 处理截图失败: $e');
      logger.error('AutoBilling', '处理截图失败', {
        'path': imagePath,
        'error': e.toString(),
        'stage': '未知阶段',
      }, stackTrace);
      if (showNotification) {
        try {
          final l10n =
              resolveAppLocalizations(null);
          await _showFinalNotification(
            progressId: notificationId,
            finalId: resultNotificationId,
            title: l10n.autoBillingNotifyRecognizeFailedTitle,
            body: l10n.autoBillingNotifyRecognizeFailedBody,
          );
        } catch (_) {}
      }
      return null;
    } finally {
      final totalElapsed =
          DateTime.now().millisecondsSinceEpoch - totalStartTime;
      print('⏱️ [性能] 整个流程完成, 总耗时=${totalElapsed}ms');
    }
  }

  /// 核心：直接处理文本并自动记账(快捷指令推荐方式)
  /// [text] 快捷指令传递的识别文本
  /// [showNotification] 是否显示通知（默认true）
  /// 返回：交易记录ID，失败返回null
  Future<int?> processText(
    String text, {
    bool showNotification = true,
  }) async {
    final totalStartTime = DateTime.now().millisecondsSinceEpoch;
    print('📝 [AutoBilling] 开始处理文本: $text');

    try {
      const notificationId = 1002;
      const resultNotificationId = 1102;
      final l10n = resolveAppLocalizations(null);

      // 兜底:AI text 未配置 → 系统通知,引导用户去配置
      if (!await AIProviderManager.isCapabilityConfigured(
          AICapabilityType.text)) {
        logger.warning('AutoBilling', 'AI text 未配置,跳过文本记账');
        if (showNotification) {
          await _showNotification(
            id: notificationId,
            title: l10n.aiNotConfiguredNotificationTitle,
            body: l10n.aiNotConfiguredNotificationBody,
          );
        }
        return null;
      }

      // 显示"正在识别"通知
      if (showNotification) {
        await _showNotification(
          id: notificationId,
          title: l10n.autoBillingNotifyRecognizingTextTitle,
          body: l10n.autoBillingNotifyTextAnalyzingBody,
        );
      }

      // AI 文本提取 + 多笔保存(全部委托 AiBookkeeper)
      final ledgerId = await _resolveLedgerId();
      if (ledgerId == null) {
        if (showNotification) {
          await _showFinalNotification(
            progressId: notificationId,
            finalId: resultNotificationId,
            title: l10n.autoBillingNotifyNoLedgerTitle,
            body: l10n.autoBillingNotifyNoLedgerBody,
          );
        }
        return null;
      }

      final prefs = await SharedPreferences.getInstance();
      final bool reviewMode =
          prefs.getBool(SmartBillingPrefKeys.reviewBeforeSave) ??
              (_container.read(smartBillingReviewBeforeSaveProvider) == true);
      final ledger =
          await _container.read(repositoryProvider).getLedgerById(ledgerId);
      final queue = _container.read(aiTaskQueueServiceProvider);
      final taskId = await queue.enqueueText(
        text: text,
        ledgerId: ledgerId,
        ledgerName: ledger?.name ?? '',
        billingTypes: const [
          TagSeedService.billingTypeImage, // 通知文本场景沿用 image 标签习惯
          TagSeedService.billingTypeAi,
        ],
        reviewBeforeSave: reviewMode,
        sourceType: AiTaskSourceType.shortcutText,
      );
      final done = await queue.waitForTask(
        taskId,
        suppressForegroundToast: false,
      );
      if (showNotification && Platform.isAndroid) {
        try {
          await _notificationsPlugin.cancel(notificationId);
        } catch (_) {}
      }
      if (done == null) return null;

      if (done.task.status == AiTaskStatus.pendingReview) {
        final pending = done.pendingDrafts;
        if (showNotification) {
          final first = pending.isNotEmpty ? pending.first : null;
          await _container.read(aiTaskNotificationsProvider).showResult(
                l10n: l10n,
                title: l10n.aiTaskNotifyPendingTitle(pending.length),
                body: first != null
                    ? l10n.aiTaskNotifyPendingBody(
                        first.amount.toStringAsFixed(2),
                        first.note?.isNotEmpty == true
                            ? first.note!
                            : (first.categoryName ?? l10n.aiTaskCenterTitle),
                      )
                    : l10n.aiTaskNotifyTapToReview,
                taskId: taskId,
              );
        }
        return null;
      }

      if (done.task.status != AiTaskStatus.autoBooked) {
        if (showNotification) {
          final isNoBill = done.task.status == AiTaskStatus.noBill;
          await _container.read(aiTaskNotificationsProvider).showResult(
                l10n: l10n,
                title: isNoBill
                    ? l10n.autoBillingNotifyNoBillTitle
                    : l10n.autoBillingNotifyRecognizeFailedTitle,
                body: isNoBill
                    ? l10n.autoBillingNotifyNoAmountBody
                    : (done.task.errorMessage?.isNotEmpty == true
                        ? done.task.errorMessage!
                        : l10n.autoBillingNotifyRecognizeFailedBody),
                taskId: taskId,
              );
        }
        return null;
      }

      final drafts = done.drafts;
      final total = drafts.fold<double>(0, (s, d) => s + d.amount.abs());
      final firstTxId =
          drafts.isNotEmpty ? drafts.first.confirmedTransactionId : null;
      if (showNotification) {
        final firstNote = drafts.isNotEmpty ? drafts.first.note : null;
        await _container.read(aiTaskNotificationsProvider).showResult(
              l10n: l10n,
              title: drafts.length > 1
                  ? l10n.autoBillingNotifySuccessMultiTitle(drafts.length)
                  : l10n.autoBillingNotifySuccessSingleTitle(
                      total.toStringAsFixed(2)),
              body: drafts.length > 1
                  ? l10n.autoBillingNotifySuccessMultiBody(
                      total.toStringAsFixed(2))
                  : (firstNote != null && firstNote.isNotEmpty
                      ? l10n.autoBillingNotifySuccessSingleBodyNote(firstNote)
                      : l10n.autoBillingNotifySuccessSingleBodyDefault),
              taskId: taskId,
            );
      }
      return firstTxId;
    } catch (e) {
      logger.error('AutoBilling', '文本处理失败', e);
      if (showNotification) {
        final l10n =
            resolveAppLocalizations(null);
        await _showNotification(
          id: 1002,
          title: l10n.autoBillingNotifyProcessFailedTitle,
          body: l10n.autoBillingNotifyProcessFailedBody(e.toString()),
        );
      }
      return null;
    } finally {
      final totalElapsed =
          DateTime.now().millisecondsSinceEpoch - totalStartTime;
      logger.debug('AutoBilling', '文本处理完成', '总耗时=${totalElapsed}ms');
    }
  }

  /// 显示通知。
  ///
  /// 通知失败**绝不向外抛**:通知只是进度提示,记账主流程不能因它中断。
  /// iOS 27 起对未授权通知的应用调 show() 会抛 PlatformException(Error 2003,
  /// "Source is not authorized"),而 iOS ≤26 同场景是静默不弹 —— 不隔离的话
  /// 截图还没进 AI 识别就在"开始识别"通知处整链失败(#322)。
  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    final l10n = resolveAppLocalizations(null);
    // 显式确保渠道存在并刷新本地化名字/描述(缺失时创建,已存在时刷新,
    // 见 notification_android._ensureChannel 注释);不能用
    // channelAction: update——渠道不存在时插件会跳过创建,通知被系统
    // 静默丢弃(全新安装首条通知丢失,QA 实测 numPostedByApp=0)。
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    try {
      await androidPlugin?.createNotificationChannel(AndroidNotificationChannel(
        'screenshot_ocr',
        l10n.autoBillingChannelName,
        description: l10n.autoBillingChannelDescription,
        importance: Importance.high,
      ));
    } catch (e) {
      logger.warning('AutoBilling', '通知渠道创建失败(不影响记账): $e');
    }
    final androidDetails = AndroidNotificationDetails(
      'screenshot_ocr',
      l10n.autoBillingChannelName,
      channelDescription: l10n.autoBillingChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notificationsPlugin.show(id, title, body, details);
    } catch (e) {
      logger.warning('AutoBilling',
          '通知发送失败(未授权通知时属预期,不中断记账流程): $e');
    }
  }

  /// 显示「最终结果」通知。
  ///
  /// iOS 上,**用同一 ID 重复 `show()` 只会静默更新通知中心条目,不会重新弹
  /// banner**。所以「正在识别 → 成功/失败」如果共用 ID,用户只能看到第一条
  /// banner,直到进通知中心才看到结果。
  ///
  /// 这个方法用**新 ID** 发结果通知,iOS 把它当作新通知重新弹 banner。
  /// 不 cancel 旧的「正在识别」—— 实测在 AppIntent background-launch 状态下
  /// cancel + show 紧挨着的组合 iOS 会把它当成一次「替换」处理,banner 不弹;
  /// 留着旧的反而能保证新的作为独立通知正常弹出(旧的在结果通知出现后用户可自
  /// 行清理或自然过期)。
  Future<void> _showFinalNotification({
    required int progressId,
    required int finalId,
    required String title,
    required String body,
  }) async {
    await _showNotification(id: finalId, title: title, body: body);
  }

  /// 释放资源(AI 服务无 native handle,不需要 dispose,保留方法以备后续添加)
  void dispose() {}
}
