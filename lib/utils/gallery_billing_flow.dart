import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ai/core/bill_info.dart';
import '../ai/core/prompt_builder.dart';
import '../l10n/app_localizations.dart';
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
  required int concurrency,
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
    final completed = ValueNotifier<int>(0);
    final progress = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
            canPop: false,
            child: AlertDialog(
                title: Text(l.galleryBatchTitle),
                content: ValueListenableBuilder<int>(
                    valueListenable: completed,
                    builder: (_, done, __) => Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ledgerName),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                  value: done / pending.length),
                              const SizedBox(height: 8),
                              Text(l.galleryProgress(done, pending.length))
                            ])))));
    nav.push(progress);
    try {
      final pass = await runGalleryBatch<List<BillInfo>, BookkeepingResult>(
          indices: pending,
          concurrency: concurrency,
          recognize: (i) async {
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
          },
          save: (i, bills) => books.persistBills(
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
                            transactionId: tx, sourceFile: files[i], index: 0);
                        if (file == null) attachmentFailures.add(i);
                      } catch (_) {
                        attachmentFailures.add(i);
                      }
                    }
                  : null),
          onProgress: (n) => completed.value = n);
      for (final item in pass) {
        outcomes[item.index] = item;
      }
      if (context.mounted && pass.any((r) => r.value?.success == true)) {
        await PostProcessor.run(ref,
            ledgerId: ledgerId, tags: true, attachments: attach);
      }
    } finally {
      if (nav.mounted && progress.isActive) nav.removeRoute(progress);
      completed.dispose();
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
    final again = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text(l.galleryBatchTitle),
                scrollable: true,
                content: Text([
                  l.gallerySummary(successful, files.length, saved),
                  ...issues,
                  if (currencies.isNotEmpty)
                    l.aiBillingRateMissingHint(currencies.join(', '))
                ].join('\n')),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l.commonClose)),
                  if (retry.isNotEmpty)
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l.galleryRetry))
                ]));
    if (again != true) return;
    pending = retry;
  }
}
