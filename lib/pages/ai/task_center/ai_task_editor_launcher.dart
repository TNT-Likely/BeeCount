import 'dart:io';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../../services/ai/task_center/ai_task_models.dart';
import '../../../services/ai/task_center/ai_task_providers.dart';
import '../../../services/data/tag_seed_service.dart';
import '../../transaction/transaction_editor_page.dart';

/// 供任务中心与前台待确认流程复用：打开预填好的完整记账页 [TransactionEditorPage]。
class AiTaskEditorLauncher {
  /// 打开待确认草稿进入完整记账页；用户点「保存」即原子标记草稿为已确认。
  static Future<void> openDraftInEditor(
    BuildContext context,
    WidgetRef ref, {
    required AiTaskWithDrafts item,
    required AiRecognitionDraft draft,
  }) async {
    final targetLedger =
        await resolveRecordingLedger(context, ref, targetId: draft.ledgerId);
    if (!context.mounted || targetLedger == null) return;
    final l10n = AppLocalizations.of(context);
    final task = item.task;
    final tagIds = await _resolveDefaultTagIds(ref, item.billingTypes, l10n);
    final attachments = _resolveStagedImageAttachment(
      task.stagedMediaPath,
      attach: draft.attachSourceImage &&
          AiTaskSourceType.isImageLike(task.sourceType),
    );
    if (!context.mounted) return;
    final repo = ref.read(repositoryProvider);
    if (ref.read(currentLedgerIdProvider) != targetLedger.id) {
      ref.read(currentLedgerIdProvider.notifier).state = targetLedger.id;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageCtx) => TransactionEditorPage(
          initialKind: draft.type,
          initialCategoryId: draft.categoryId,
          initialAmount: draft.amount,
          initialDate: draft.happenedAt,
          initialNote: draft.note,
          initialAccountId: draft.accountId,
          initialToAccountId: draft.toAccountId,
          initialTagIds: tagIds.isEmpty ? null : tagIds,
          initialCurrencyCode: draft.currencyCode,
          initialAttachments: attachments,
          topBanner: _buildSourceBanner(pageCtx, task),
          onTransactionSaved: (
            txId, {
            required kind,
            required amount,
            required categoryName,
            required accountId,
            required note,
            required ledgerId,
          }) async {
            final accountName = accountId == null
                ? null
                : (await repo.getAccount(accountId))?.name;
            await ref
                .read(aiTaskQueueServiceProvider)
                .markDraftConfirmedExternally(
                  taskId: task.id,
                  draftId: draft.id,
                  transactionId: txId,
                  type: kind,
                  amount: amount,
                  categoryName: categoryName,
                  accountName: accountName,
                  note: note,
                );
          },
        ),
      ),
    );
  }

  /// 对失败或未检测到账单的任务点击「手动补记」：带暂存原图与原文直达完整记账页。
  static Future<void> openManualBookInEditor(
    BuildContext context,
    WidgetRef ref, {
    required AiTaskWithDrafts item,
  }) async {
    final targetLedger = await resolveRecordingLedger(context, ref,
        targetId: item.task.targetLedgerId);
    if (!context.mounted || targetLedger == null) return;
    final l10n = AppLocalizations.of(context);
    final task = item.task;
    final tagIds = await _resolveDefaultTagIds(ref, item.billingTypes, l10n);
    final attachments = _resolveStagedImageAttachment(
      task.stagedMediaPath,
      attach: task.autoAddAttachment &&
          AiTaskSourceType.isImageLike(task.sourceType),
    );
    if (!context.mounted) return;
    final repo = ref.read(repositoryProvider);
    if (ref.read(currentLedgerIdProvider) != targetLedger.id) {
      ref.read(currentLedgerIdProvider.notifier).state = targetLedger.id;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageCtx) => TransactionEditorPage(
          initialKind: 'expense',
          initialDate: task.createdAt,
          initialNote: task.rawText?.trim().isNotEmpty == true
              ? task.rawText!.trim()
              : null,
          initialTagIds: tagIds.isEmpty ? null : tagIds,
          initialAttachments: attachments,
          topBanner: _buildSourceBanner(pageCtx, task),
          onTransactionSaved: (
            txId, {
            required kind,
            required amount,
            required categoryName,
            required accountId,
            required note,
            required ledgerId,
          }) async {
            final accountName = accountId == null
                ? null
                : (await repo.getAccount(accountId))?.name;
            await ref
                .read(aiTaskQueueServiceProvider)
                .markFailedTaskResolvedManually(
                  taskId: task.id,
                  transactionId: txId,
                  ledgerId: ledgerId,
                  type: kind,
                  amount: amount,
                  categoryName: categoryName,
                  accountName: accountName,
                  note: note,
                );
          },
        ),
      ),
    );
  }

  /// 全屏缩放查看原始凭证图片。
  static Future<void> showOriginalImagePreview(
    BuildContext context, {
    required String imagePath,
    String? caption,
  }) async {
    final file = File(imagePath);
    if (!await file.exists() || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const BeeLineIcon('X',
                          size: 22, color: Colors.white),
                      tooltip: l10n.commonClose,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        caption ?? l10n.aiTaskEvidenceImageTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.file(file, fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget? _buildSourceBanner(
    BuildContext context,
    AiRecognitionTask task,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final isImage = AiTaskSourceType.isImageLike(task.sourceType) &&
        task.stagedMediaPath != null &&
        File(task.stagedMediaPath!).existsSync();
    final rawText = task.rawText?.trim();
    if (!isImage && (rawText == null || rawText.isEmpty)) return null;

    final iconName = AiTaskSourceType.isAudio(task.sourceType)
        ? 'Mic'
        : (isImage ? 'Image' : 'FileText');
    final text = AiTaskSourceType.isAudio(task.sourceType) && rawText != null
        ? l10n.aiTaskEditorBannerVoice(rawText)
        : isImage
            ? l10n.aiTaskEditorBannerImage(sourceLabel(l10n, task.sourceType))
            : l10n.aiTaskEditorBannerText(rawText ?? '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          children: [
            BeeLineIcon(
              iconName,
              size: 15,
              color: Color.lerp(accent, theme.colorScheme.onSurface, 0.42),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (isImage) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => showOriginalImagePreview(
                  context,
                  imagePath: task.stagedMediaPath!,
                  caption: sourceLabel(l10n, task.sourceType),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.aiTaskActionViewOriginal,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color:
                        Color.lerp(accent, theme.colorScheme.onSurface, 0.42),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Future<List<int>> _resolveDefaultTagIds(
    WidgetRef ref,
    List<String> billingTypes,
    AppLocalizations l10n,
  ) async {
    if (!ref.read(smartBillingAutoTagsProvider) || billingTypes.isEmpty) {
      return const [];
    }
    try {
      final repo = ref.read(repositoryProvider);
      final names = TagSeedService.getBillingTagNames(billingTypes, l10n);
      final ids = <int>[];
      for (final name in names) {
        final existing = await repo.getTagByName(name);
        if (existing != null) {
          ids.add(existing.id);
        } else {
          final id = await repo.createTag(
            name: name,
            color: TagSeedService.getRandomColor(),
          );
          ids.add(id);
        }
      }
      return ids;
    } catch (_) {
      return const [];
    }
  }

  static List<File>? _resolveStagedImageAttachment(
    String? path, {
    required bool attach,
  }) {
    if (!attach || path == null || path.isEmpty) return null;
    final f = File(path);
    if (!f.existsSync()) return null;
    return [f];
  }

  static String sourceLabel(AppLocalizations l10n, String sourceType) =>
      switch (sourceType) {
        AiTaskSourceType.image => l10n.aiTaskSourceImage,
        AiTaskSourceType.camera => l10n.aiTaskSourceCamera,
        AiTaskSourceType.voice => l10n.aiTaskSourceVoice,
        AiTaskSourceType.screenshot => l10n.aiTaskSourceScreenshot,
        AiTaskSourceType.share => l10n.aiTaskSourceShare,
        AiTaskSourceType.shortcutText => l10n.aiTaskSourceShortcut,
        _ => l10n.aiTaskSourceImage,
      };
}
