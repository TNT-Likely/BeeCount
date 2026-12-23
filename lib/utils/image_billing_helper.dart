import 'dart:io';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../ai/providers/ai_provider_config.dart';
import '../ai/providers/ai_provider_manager.dart';
import '../l10n/app_localizations.dart';
import '../pages/ai/task_center/ai_task_center_page.dart';
import '../pages/ai/task_center/ai_task_editor_launcher.dart';
import '../pages/shared/feedback/recording_progress_dialog.dart';
import '../providers.dart';
import '../providers/gallery_billing_preferences.dart';
import '../services/ai/billing_image_service.dart';
import '../services/ai/task_center/ai_task_models.dart';
import '../services/ai/task_center/ai_task_providers.dart';
import '../services/data/tag_seed_service.dart';
import '../services/system/logger_service.dart';
import 'gallery_billing_flow.dart';

/// 图片记账入口(相册/相机)。按双开关与相册多选设置路由：
/// - 相册多图 + 前台自动入账：走多图批处理弹窗（云端并发 4、端侧视觉串行）；
/// - 相册多图 + 后台静默或待确认模式：逐张入队 [AiTaskQueueService]；
/// - 单图（相册/相机）：统一经 [AiTaskQueueService] 执行，前台等待支持 5 秒后点「转入后台」。
class ImageBillingHelper {
  /// 从相册选择图片并记账
  static Future<void> pickImageForBilling(
    BuildContext context,
    WidgetRef ref,
  ) =>
      _processImageBilling(context, ref, ImageSource.gallery);

  /// 打开相机拍照并记账
  static Future<void> openCameraForBilling(
    BuildContext context,
    WidgetRef ref,
  ) =>
      _processImageBilling(context, ref, ImageSource.camera);

  static Future<void> _processImageBilling(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final l10n = AppLocalizations.of(context);
    final imageService = BillingImageService();
    BillingImageFiles? images;
    final saving = ValueNotifier(false);
    NavigatorState? progressNavigator;
    DialogRoute<void>? progressRoute;
    void closeProgress() {
      final route = progressRoute;
      if (route != null && route.isActive && progressNavigator!.mounted) {
        progressNavigator.removeRoute(route);
      }
      progressRoute = null;
    }

    try {
      // 1. 选图
      final keepOriginal =
          await ref.read(attachmentKeepOriginalProvider.future);
      if (!context.mounted) return;
      final multiSelect = source == ImageSource.gallery &&
          await ref.read(galleryBillingPreferencesProvider.future);
      final selected = multiSelect
          ? await imageService.pickGalleryImages(keepOriginal: keepOriginal)
          : null;
      final File? imageFile = selected == null
          ? await imageService.pickImage(source, keepOriginal: keepOriginal)
          : selected.firstOrNull;
      if (imageFile == null) return;
      if (!context.mounted) return;

      // 2. 校验视觉能力已配置
      if (!await AIProviderManager.isCapabilityConfigured(
          AICapabilityType.vision)) {
        final onDevice =
            await AIProviderManager.isOnDeviceSelected(AICapabilityType.vision);
        if (!context.mounted) return;
        showBeeToast(context,
            onDevice ? l10n.aiOnDeviceVisionRecovery : l10n.aiNotConfiguredHint,
            tone: BeeTone.warning);
        return;
      }

      // 3. 当前账本
      final currentLedger = await ref.read(currentLedgerProvider.future);
      if (currentLedger == null) {
        if (!context.mounted) return;
        showBeeToast(context, l10n.aiOcrNoLedger, tone: BeeTone.warning);
        return;
      }

      final backgroundMode = ref.read(smartBillingBackgroundModeProvider);
      final reviewMode = ref.read(smartBillingReviewBeforeSaveProvider);
      final autoAddAttachment = ref.read(smartBillingAutoAttachmentProvider);
      final billingTypes = <String>[
        source == ImageSource.gallery
            ? TagSeedService.billingTypeImage
            : TagSeedService.billingTypeCamera,
        TagSeedService.billingTypeAi,
      ];
      final sourceType = source == ImageSource.gallery
          ? AiTaskSourceType.image
          : AiTaskSourceType.camera;

      final isMulti = selected != null && selected.length > 1;

      // 4A. 相册多图 + 前台自动入账：走多图批处理弹窗（端侧视觉串行以避免超时与内存峰值）
      if (isMulti && !backgroundMode && !reviewMode) {
        final onDeviceVision =
            await AIProviderManager.isOnDeviceSelected(AICapabilityType.vision);
        if (!context.mounted) return;
        await runGalleryBillingFlow(
          context,
          ref,
          files: selected,
          service: imageService,
          keepOriginal: keepOriginal,
          ledgerId: currentLedger.id,
          ledgerName: currentLedger.name,
          concurrency: onDeviceVision ? 1 : null,
        );
        return;
      }

      final queue = ref.read(aiTaskQueueServiceProvider);

      // 4B. 相册多图 + 后台静默或待确认模式：逐张入队至 AI 任务中心
      if (isMulti) {
        final taskIds = <String>[];
        for (final file in selected) {
          final prepared =
              await imageService.prepare(file, keepOriginal: keepOriginal);
          try {
            final taskId = await queue.enqueueImage(
              originalFile: prepared.attachment,
              recognitionFile: prepared.recognition,
              sourceType: sourceType,
              ledgerId: currentLedger.id,
              ledgerName: currentLedger.name,
              billingTypes: billingTypes,
              reviewBeforeSave: reviewMode,
              autoAddAttachment: autoAddAttachment,
              keepOriginal: keepOriginal,
            );
            taskIds.add(taskId);
          } finally {
            await prepared.dispose();
          }
        }

        if (backgroundMode) {
          if (!context.mounted) return;
          showBeeToast(
            context,
            reviewMode
                ? l10n.aiTaskToastQueuedReview
                : l10n.aiTaskToastQueuedAuto,
            tone: BeeTone.neutral,
          );
          return;
        }

        // 前台等待 + 待确认模式：统一等全部任务完成后进任务中心
        if (!context.mounted) return;
        var movedToBackground = false;
        progressNavigator = Navigator.of(context, rootNavigator: true);
        progressRoute = DialogRoute<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => RecordingProgressDialog(
            saving: saving,
            sourceLabel: l10n.galleryBatchTitle,
            ledgerName: currentLedger.name,
            onMoveToBackground: () {
              movedToBackground = true;
              for (final id in taskIds) {
                queue.detachWaiter(id);
              }
              closeProgress();
              if (context.mounted) {
                showBeeToast(
                  context,
                  l10n.aiTaskToastQueuedReview,
                  tone: BeeTone.neutral,
                );
              }
            },
          ),
        );
        progressNavigator.push(progressRoute!);

        final results = await Future.wait(taskIds.map(queue.waitForTask));
        if (movedToBackground || !context.mounted) return;
        closeProgress();

        final completed = results
            .whereType<AiTaskWithDrafts>()
            .where((item) => item.task.status != AiTaskStatus.cancelled)
            .toList();
        final pendingItems = completed
            .where((item) =>
                item.task.status == AiTaskStatus.pendingReview &&
                item.pendingDrafts.isNotEmpty)
            .toList();
        if (pendingItems.isNotEmpty) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AiTaskCenterPage(
                initialTab: AiTaskCenterTab.pending,
                focusTaskId: pendingItems.first.task.id,
              ),
            ),
          );
          return;
        }

        final failedItems = completed
            .where((item) => item.task.status == AiTaskStatus.failed)
            .toList();
        if (failedItems.isNotEmpty) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AiTaskCenterPage(
                initialTab: AiTaskCenterTab.anomaly,
                focusTaskId: failedItems.first.task.id,
              ),
            ),
          );
          return;
        }

        if (completed.any((item) => item.task.status == AiTaskStatus.noBill)) {
          showBeeToast(context, l10n.aiOcrNoBill, tone: BeeTone.warning);
        }
        return;
      }

      // 4C. 单图：准备识别图并持久化入队（将图片隔离拷贝至私有目录）
      images =
          await imageService.prepare(imageFile, keepOriginal: keepOriginal);
      final taskId = await queue.enqueueImage(
        originalFile: images.attachment,
        recognitionFile: images.recognition,
        sourceType: sourceType,
        ledgerId: currentLedger.id,
        ledgerName: currentLedger.name,
        billingTypes: billingTypes,
        reviewBeforeSave: reviewMode,
        autoAddAttachment: autoAddAttachment,
        keepOriginal: keepOriginal,
      );

      // 5A. 后台静默模式：秒返不阻塞
      if (backgroundMode) {
        if (!context.mounted) return;
        showBeeToast(
          context,
          reviewMode
              ? l10n.aiTaskToastQueuedReview
              : l10n.aiTaskToastQueuedAuto,
          tone: BeeTone.neutral,
        );
        return;
      }

      // 5B. 前台模式：弹出进度弹窗，超过 5 秒支持一键「转入后台」
      if (!context.mounted) return;
      var movedToBackground = false;
      progressNavigator = Navigator.of(context, rootNavigator: true);
      progressRoute = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => RecordingProgressDialog(
          saving: saving,
          sourceLabel: source == ImageSource.gallery
              ? l10n.smartBillingImageBilling
              : l10n.smartBillingCameraBilling,
          ledgerName: currentLedger.name,
          onMoveToBackground: () {
            movedToBackground = true;
            queue.detachWaiter(taskId);
            closeProgress();
            if (context.mounted) {
              showBeeToast(
                context,
                reviewMode
                    ? l10n.aiTaskToastQueuedReview
                    : l10n.aiTaskToastQueuedAuto,
                tone: BeeTone.neutral,
              );
            }
          },
        ),
      );
      progressNavigator.push(progressRoute!);

      final done = await queue.waitForTask(taskId);
      if (movedToBackground || !context.mounted) return;
      closeProgress();

      if (done == null || done.task.status == AiTaskStatus.cancelled) return;

      // 6. 按结果展示反馈
      if (done.task.status == AiTaskStatus.pendingReview) {
        final pending = done.pendingDrafts;
        if (pending.length == 1) {
          await AiTaskEditorLauncher.openDraftInEditor(
            context,
            ref,
            item: done,
            draft: pending.first,
          );
        } else if (pending.isNotEmpty) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AiTaskCenterPage(
                initialTab: AiTaskCenterTab.pending,
                focusTaskId: taskId,
              ),
            ),
          );
        }
        return;
      }

      if (done.task.status == AiTaskStatus.autoBooked) {
        final drafts = done.drafts;
        if (drafts.isEmpty) return;
        final first = drafts.first;
        final typeText =
            first.type == 'income' ? l10n.aiTypeIncome : l10n.aiTypeExpense;
        final total = drafts.fold<double>(0, (s, d) => s + d.amount.abs());
        final amountStr = total.toStringAsFixed(2);
        final toastText = drafts.length > 1
            ? '${l10n.aiOcrSuccess(typeText, amountStr)} × ${drafts.length}'
            : l10n.aiOcrSuccess(typeText, amountStr);
        showBeeToast(context, toastText, tone: BeeTone.success);
        return;
      }

      if (done.task.status == AiTaskStatus.noBill) {
        showBeeToast(context, l10n.aiOcrNoBill, tone: BeeTone.warning);
        return;
      }

      showBeeToast(
        context,
        done.task.errorMessage?.isNotEmpty == true
            ? l10n.aiOcrFailed(done.task.errorMessage!)
            : l10n.aiOcrCheckLog,
        tone: BeeTone.error,
      );
    } catch (e, st) {
      logger.error('ImageBilling', '图片记账异常', e, st);
      if (!context.mounted) return;
      closeProgress();
      showBeeToast(context, l10n.aiOcrFailed(e.toString()),
          tone: BeeTone.error);
    } finally {
      closeProgress();
      saving.dispose();
      await images?.dispose();
    }
  }
}
