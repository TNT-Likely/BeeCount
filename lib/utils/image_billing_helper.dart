import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../ai/core/bill_info.dart';
import '../ai/core/prompt_builder.dart';
import '../ai/providers/ai_provider_config.dart';
import '../ai/providers/ai_provider_factory.dart';
import '../ai/providers/ai_provider_manager.dart';
import '../config/ai_feature_flags.dart';
import '../l10n/app_localizations.dart';
import '../pages/shared/feedback/recording_progress_dialog.dart';
import '../providers.dart';
import '../providers/ai_chat_providers.dart';
import '../services/ai/billing_image_service.dart';
import '../services/attachment_service.dart';
import '../services/billing/post_processor.dart';
import '../services/data/tag_seed_service.dart';
import 'package:beecount_ui/beecount_ui.dart';

/// 图片记账入口(相册/相机)。瘦身后:UI 流程 + 兜底,业务调 [AiBookkeeper]。
class ImageBillingHelper {
  /// 从相册选择图片并自动记账
  static Future<void> pickImageForBilling(
    BuildContext context,
    WidgetRef ref,
  ) =>
      _processImageBilling(context, ref, ImageSource.gallery);

  /// 打开相机拍照并自动记账
  static Future<void> openCameraForBilling(
    BuildContext context,
    WidgetRef ref,
  ) =>
      _processImageBilling(context, ref, ImageSource.camera);

  /// Picks and confirms one or more receipt images for non-blocking background
  /// queuing without showing a blocking progress dialog.
  static Future<({List<File> files, int ledgerId, bool keepOriginal})?>
      pickAndConfirmForQueue(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final l10n = AppLocalizations.of(context);
    final imageService = BillingImageService();
    final keepOriginal = await ref.read(attachmentKeepOriginalProvider.future);
    final initialFile =
        await imageService.pickImage(source, keepOriginal: keepOriginal);
    if (initialFile == null || !context.mounted) return null;

    final confirmedFiles = AiFeatureFlags.enableReceiptConfirmDialog
        ? await _confirmImages(
            context: context,
            initialFile: initialFile,
            initialSource: source,
            imageService: imageService,
            keepOriginal: keepOriginal,
            l10n: l10n,
          )
        : [initialFile];
    if (confirmedFiles == null ||
        confirmedFiles.isEmpty ||
        !context.mounted) {
      return null;
    }

    if (!await AIProviderManager.isCapabilityConfigured(
        AICapabilityType.vision)) {
      if (!context.mounted) return null;
      showBeeToast(context, l10n.aiNotConfiguredHint, tone: BeeTone.warning);
      return null;
    }

    final currentLedger = await ref.read(currentLedgerProvider.future);
    if (currentLedger == null) {
      if (!context.mounted) return null;
      showBeeToast(context, l10n.aiOcrNoLedger, tone: BeeTone.warning);
      return null;
    }

    return (
      files: confirmedFiles,
      ledgerId: currentLedger.id,
      keepOriginal: keepOriginal,
    );
  }

  /// 仅提取账单草稿（不直接入库），用于交易编辑器内人工确认后再提交。
  static Future<List<BillInfo>?> extractOnlyForDraft(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final l10n = AppLocalizations.of(context);
    final imageService = BillingImageService();
    final List<BillingImageFiles> preparedImages = [];
    final saving = ValueNotifier(false);
    final cancelToken = CancelToken();
    var cancelled = false;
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
      final keepOriginal =
          await ref.read(attachmentKeepOriginalProvider.future);
      final initialFile =
          await imageService.pickImage(source, keepOriginal: keepOriginal);
      if (initialFile == null || !context.mounted) return null;

      final confirmedFiles = AiFeatureFlags.enableReceiptConfirmDialog
          ? await _confirmImages(
              context: context,
              initialFile: initialFile,
              initialSource: source,
              imageService: imageService,
              keepOriginal: keepOriginal,
              l10n: l10n,
            )
          : [initialFile];
      if (confirmedFiles == null || confirmedFiles.isEmpty || !context.mounted) {
        return null;
      }

      if (!await AIProviderManager.isCapabilityConfigured(
          AICapabilityType.vision)) {
        if (!context.mounted) return null;
        showBeeToast(context, l10n.aiNotConfiguredHint, tone: BeeTone.warning);
        return null;
      }

      final currentLedger = await ref.read(currentLedgerProvider.future);
      if (currentLedger == null) {
        if (!context.mounted) return null;
        showBeeToast(context, l10n.aiOcrNoLedger, tone: BeeTone.warning);
        return null;
      }
      if (!context.mounted) return null;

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
          onCancel: () {
            cancelled = true;
            if (!cancelToken.isCancelled) {
              cancelToken.cancel('User cancelled');
            }
            closeProgress();
          },
        ),
      );
      progressNavigator.push(progressRoute!);

      final bookkeeper = ref.read(aiBookkeeperProvider);
      final extracted = <BillInfo>[];
      for (final file in confirmedFiles) {
        if (cancelled || cancelToken.isCancelled) break;
        saving.value = false;
        final prepared =
            await imageService.prepare(file, keepOriginal: keepOriginal);
        preparedImages.add(prepared);
        final bills = await bookkeeper.extractImageBills(
          image: prepared.recognition,
          ledgerId: currentLedger.id,
          billGuard: PromptBuilder.billGuardForImage,
          cancelToken: cancelToken,
        );
        extracted.addAll(bills);
      }

      if (!context.mounted) return null;
      closeProgress();
      if (cancelled) {
        showBeeToast(context, l10n.commonCancel);
        return null;
      }
      if (extracted.isEmpty) {
        showBeeToast(context, l10n.aiOcrNoBill, tone: BeeTone.warning);
        return null;
      }
      return extracted;
    } on AIException catch (e) {
      if (!context.mounted) return null;
      closeProgress();
      if (e.code == AIExceptionCode.cancelled || cancelled) {
        showBeeToast(context, l10n.commonCancel);
      } else {
        showBeeToast(context, l10n.aiOcrFailed(e.message), tone: BeeTone.error);
      }
      return null;
    } catch (e) {
      if (!context.mounted) return null;
      closeProgress();
      if (cancelled) {
        showBeeToast(context, l10n.commonCancel);
      } else {
        showBeeToast(context, l10n.aiOcrFailed(e.toString()),
            tone: BeeTone.error);
      }
      return null;
    } finally {
      closeProgress();
      saving.dispose();
      for (final img in preparedImages) {
        await img.dispose();
      }
    }
  }

  static Future<void> _processImageBilling(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final l10n = AppLocalizations.of(context);
    final imageService = BillingImageService();
    final List<BillingImageFiles> preparedImages = [];
    final saving = ValueNotifier(false);
    final cancelToken = CancelToken();
    var cancelled = false;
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
      final initialFile =
          await imageService.pickImage(source, keepOriginal: keepOriginal);
      if (initialFile == null) return;
      if (!context.mounted) return;

      // 2. 确认步骤：预览图片，支持「取消」或「继续添加」
      final confirmedFiles = AiFeatureFlags.enableReceiptConfirmDialog
          ? await _confirmImages(
              context: context,
              initialFile: initialFile,
              initialSource: source,
              imageService: imageService,
              keepOriginal: keepOriginal,
              l10n: l10n,
            )
          : [initialFile];
      if (confirmedFiles == null || confirmedFiles.isEmpty) return;
      if (!context.mounted) return;

      // 3. AI vision 兜底
      if (!await AIProviderManager.isCapabilityConfigured(
          AICapabilityType.vision)) {
        if (!context.mounted) return;
        showBeeToast(context, l10n.aiNotConfiguredHint, tone: BeeTone.warning);
        return;
      }

      // 4. 当前账本
      final currentLedger = await ref.read(currentLedgerProvider.future);
      if (currentLedger == null) {
        if (!context.mounted) return;
        showBeeToast(context, l10n.aiOcrNoLedger, tone: BeeTone.warning);
        return;
      }

      if (!context.mounted) return;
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
          onCancel: () {
            cancelled = true;
            if (!cancelToken.isCancelled) {
              cancelToken.cancel('User cancelled');
            }
            closeProgress();
          },
        ),
      );
      progressNavigator.push(progressRoute!);

      // 5. 委托 AiBookkeeper(自动查 categories/accounts + 多笔保存)
      final autoAddAttachment = ref.read(smartBillingAutoAttachmentProvider);
      final billingTypes = <String>[
        source == ImageSource.gallery
            ? TagSeedService.billingTypeImage
            : TagSeedService.billingTypeCamera,
        TagSeedService.billingTypeAi,
      ];

      final attachmentService = ref.read(attachmentServiceProvider);
      final bookkeeper = ref.read(aiBookkeeperProvider);

      int totalSavedCount = 0;
      int totalFailedCount = 0;
      double totalAbsAmount = 0;
      String? firstBillType;
      final unconvertedCurrencies = <String>{};

      for (final file in confirmedFiles) {
        if (cancelled || cancelToken.isCancelled) break;
        saving.value = false;
        final prepared =
            await imageService.prepare(file, keepOriginal: keepOriginal);
        preparedImages.add(prepared);

        final result = await bookkeeper.fromImage(
          image: prepared.recognition,
          ledgerId: currentLedger.id,
          billGuard: PromptBuilder.billGuardForImage,
          billingTypes: billingTypes,
          l10n: l10n,
          cancelToken: cancelToken,
          onSaving: () => saving.value = true,
          onSaved: autoAddAttachment
              ? (txId, _) => attachmentService.saveAttachment(
                    transactionId: txId,
                    sourceFile: prepared.attachment,
                    index: 0,
                  )
              : null,
        );

        totalSavedCount += result.savedCount;
        totalFailedCount += result.failedCount;
        totalAbsAmount += result.totalAbsAmount;
        firstBillType ??= result.firstBill?.type?.name;
        unconvertedCurrencies.addAll(result.unconvertedCurrencies);
      }

      if (!context.mounted) return;
      closeProgress();

      if (totalSavedCount > 0) {
        await PostProcessor.run(
          ref,
          ledgerId: currentLedger.id,
          tags: true,
          attachments: autoAddAttachment,
        );
        if (!context.mounted) return;
      }

      if (cancelled) {
        showBeeToast(context, l10n.commonCancel);
        return;
      }

      // 6. 提示用户
      if (totalSavedCount == 0) {
        showBeeToast(context,
            totalFailedCount > 0 ? l10n.aiOcrCheckLog : l10n.aiOcrNoBill,
            tone: BeeTone.warning);
        return;
      }

      final typeText =
          firstBillType == 'income' ? l10n.aiTypeIncome : l10n.aiTypeExpense;
      final amountStr = totalAbsAmount.toStringAsFixed(2);
      final toastText = totalSavedCount > 1
          ? '${l10n.aiOcrSuccess(typeText, amountStr)} × $totalSavedCount'
          : l10n.aiOcrSuccess(typeText, amountStr);
      showBeeToast(
          context,
          unconvertedCurrencies.isEmpty
              ? toastText
              : '$toastText\n${l10n.aiBillingRateMissingHint(unconvertedCurrencies.join('、'))}',
          tone: unconvertedCurrencies.isEmpty
              ? BeeTone.success
              : BeeTone.warning);
    } on AIException catch (e) {
      if (!context.mounted) return;
      closeProgress();
      if (e.code == AIExceptionCode.cancelled || cancelled) {
        showBeeToast(context, l10n.commonCancel);
      } else {
        showBeeToast(context, l10n.aiOcrFailed(e.message), tone: BeeTone.error);
      }
    } catch (e) {
      if (!context.mounted) return;
      closeProgress();
      if (cancelled) {
        showBeeToast(context, l10n.commonCancel);
      } else {
        showBeeToast(context, l10n.aiOcrFailed(e.toString()),
            tone: BeeTone.error);
      }
    } finally {
      closeProgress();
      saving.dispose();
      for (final img in preparedImages) {
        await img.dispose();
      }
    }
  }

  static Future<List<File>?> _confirmImages({
    required BuildContext context,
    required File initialFile,
    required ImageSource initialSource,
    required BillingImageService imageService,
    required bool keepOriginal,
    required AppLocalizations l10n,
  }) {
    final files = <File>[initialFile];
    return showDialog<List<File>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          Future<void> addFrom(ImageSource src) async {
            final extra =
                await imageService.pickImage(src, keepOriginal: keepOriginal);
            if (extra != null && ctx.mounted) {
              setState(() => files.add(extra));
            }
          }

          final theme = Theme.of(ctx);
          final cards = BeeCardTheme.fromBrightness(theme.brightness);
          return BeeDialog(
            title: Text('Confirm Receipt (${files.length})'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 220,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: files.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: cards.soft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.file(
                              files[i],
                              height: 220,
                              width: files.length == 1 ? 240 : 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                          if (files.length > 1)
                            Positioned(
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () => setState(() => files.removeAt(i)),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.scrim
                                        .withValues(alpha: 0.65),
                                    shape: BoxShape.circle,
                                  ),
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    Icons.close,
                                    color: theme.colorScheme.onInverseSurface,
                                    size: 16,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => addFrom(ImageSource.camera),
                        icon: const BeeLineIcon('Camera', size: 16),
                        label: Text(l10n.aiReceiptAddPhoto),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => addFrom(ImageSource.gallery),
                        icon: const BeeLineIcon('Images', size: 16),
                        label: Text(l10n.aiReceiptAddMore),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, null),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, List<File>.from(files)),
                child: Text(l10n.commonConfirm),
              ),
            ],
          );
        },
      ),
    );
  }
}
