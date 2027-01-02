import 'dart:io';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ai/core/bill_info.dart';
import '../ai/core/prompt_builder.dart';
import '../l10n/app_localizations.dart';
import '../pages/shared/branding/bee_artwork.dart';
import '../providers.dart';
import '../providers/ai_chat_providers.dart';
import '../services/ai/billing_image_service.dart';
import '../services/ai/bookkeeping_result.dart';
import '../services/ai/gallery_batch.dart';
import '../services/attachment_service.dart';
import '../services/billing/post_processor.dart';
import '../services/data/tag_seed_service.dart';

Future<void> runGalleryBillingFlow(
  BuildContext context,
  WidgetRef ref, {
  required List<File> files,
  required BillingImageService service,
  required bool keepOriginal,
  required int ledgerId,
  required String ledgerName,
  int? concurrency,
}) async {
  final l = AppLocalizations.of(context),
      nav = Navigator.of(context, rootNavigator: true);
  final books = ref.read(aiBookkeeperProvider),
      attachments = ref.read(attachmentServiceProvider);
  final attach = ref.read(smartBillingAutoAttachmentProvider);
  final outcomes = <int, GalleryOutcome<BookkeepingResult>>{};
  final attachmentFailures = <int>{};
  var pending = List.generate(files.length, (i) => i);
  while (pending.isNotEmpty) {
    if (!context.mounted) return;
    final retrying = outcomes.isNotEmpty;
    final total = pending.length;
    final status = ValueNotifier((done: 0, saving: false));
    final progress = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: ValueListenableBuilder(
          valueListenable: status,
          builder: (_, state, __) {
            final title = state.saving
                ? l.recordingProgressSaving
                : retrying
                    ? l.galleryRetrying
                    : l.recordingProgressRecognizing;
            final count = state.done == 0 && !retrying && !state.saving
                ? l.gallerySelected(total)
                : l.galleryProgress(state.done, total);
            final detail = state.saving
                ? l.recordingProgressSavingDetail
                : l.recordingProgressRecognizingDetail;
            return _GalleryDialog(
              ledgerName: ledgerName,
              title: title,
              description: retrying && !state.saving && total == 1
                  ? l.galleryRetryDetail(pending.single + 1)
                  : '$count · $detail',
              progress: state.done == 0 ? null : state.done / total,
            );
          },
        ),
      ),
    );
    nav.push(progress);
    try {
      Future<List<BillInfo>> recognizeImage(int i) async {
        status.value = (done: status.value.done, saving: false);
        final prepared =
            await service.prepare(files[i], keepOriginal: keepOriginal);
        try {
          return await books.extractImageBills(
              image: prepared.recognition,
              ledgerId: ledgerId,
              billGuard: PromptBuilder.billGuardForImage);
        } finally {
          await prepared.dispose();
        }
      }

      Future<BookkeepingResult> saveImageBills(int i, List<BillInfo> bills) {
        status.value = (done: status.value.done, saving: true);
        return books.persistBills(
            bills: bills,
            ledgerId: ledgerId,
            billingTypes: [
              TagSeedService.billingTypeImage,
              TagSeedService.billingTypeAi
            ],
            l10n: l,
            onSaved: attach
                ? (tx, _) async {
                    try {
                      final file = await attachments.saveAttachment(
                          transactionId: tx,
                          sourceFile: files[i],
                          index: 0);
                      if (file == null) attachmentFailures.add(i);
                    } catch (_) {
                      attachmentFailures.add(i);
                    }
                  }
                : null);
      }

      void updateProgress(int n) =>
          status.value = (done: n, saving: status.value.saving);

      final pass = concurrency == null
          ? await runGalleryBatch<List<BillInfo>, BookkeepingResult>(
              indices: pending,
              recognize: recognizeImage,
              save: saveImageBills,
              onProgress: updateProgress,
            )
          : await runGalleryBatch<List<BillInfo>, BookkeepingResult>(
              indices: pending,
              recognize: recognizeImage,
              save: saveImageBills,
              onProgress: updateProgress,
              concurrency: concurrency,
            );
      for (final item in pass) {
        outcomes[item.index] = item;
      }
      if (context.mounted && pass.any((r) => r.value?.success == true)) {
        await PostProcessor.run(ref,
            ledgerId: ledgerId, tags: true, attachments: attach);
      }
    } finally {
      if (nav.mounted && progress.isActive) nav.removeRoute(progress);
      status.dispose();
    }
    if (!context.mounted) return;
    final retry =
        outcomes.values.where((r) => r.retryable).map((r) => r.index).toList();
    final saved =
        outcomes.values.fold<int>(0, (n, r) => n + (r.value?.savedCount ?? 0));
    final successful =
        outcomes.values.where((r) => r.value?.success == true).length;
    final issues = <String>[];
    for (final item in outcomes.values) {
      final v = item.value;
      final issue = item.retryable
          ? l.galleryRecognitionFailed
          : v == null || v.failedCount > 0
              ? l.aiOcrCheckLog
              : !v.success
                  ? l.aiOcrNoBill
                  : null;
      if (issue != null) issues.add(l.galleryImageIssue(item.index + 1, issue));
      if (attachmentFailures.contains(item.index)) {
        issues.add(
            l.galleryImageIssue(item.index + 1, l.galleryAttachmentFailed));
      }
    }
    final currencies = {
      for (final item in outcomes.values) ...?item.value?.unconvertedCurrencies
    };
    final again = await showBeeDialogRoute<bool>(context,
        builder: (ctx) => _GalleryDialog(
              ledgerName: ledgerName,
              title: issues.isEmpty ? l.galleryComplete : l.galleryResult,
              description: [
                l.gallerySummary(successful, files.length, saved),
                ...issues,
                if (currencies.isNotEmpty)
                  l.aiBillingRateMissingHint(currencies.join(', ')),
              ].join('\n'),
              footer: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  BeeButton(
                      label: l.commonClose,
                      kind: BeeButtonKind.secondary,
                      onPressed: () => Navigator.pop(ctx, false)),
                  if (retry.isNotEmpty)
                    BeeButton(
                        label: retry.length == 1
                            ? l.galleryRetryOne(retry.single + 1)
                            : l.galleryRetry,
                        onPressed: () => Navigator.pop(ctx, true)),
                ],
              ),
            ));
    if (again != true) return;
    pending = retry;
  }
}

class _GalleryDialog extends StatelessWidget {
  const _GalleryDialog({
    required this.ledgerName,
    required this.title,
    required this.description,
    this.progress,
    this.footer,
  });

  final String ledgerName, title, description;
  final double? progress;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BeeDialogFrame(
        background: Colors.transparent,
        inset: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
        child: SingleChildScrollView(
          child: RecordingProgressCard(
            title: title,
            description: description,
            contextLabel: '${l.galleryBatchTitle} · $ledgerName',
            contextIcon: const BeeLineIcon('Images', size: 12),
            mark:
                BeeIcon(color: Theme.of(context).colorScheme.primary, size: 40),
            progress: progress,
            footer: footer,
          ),
        ));
  }
}
