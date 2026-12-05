import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../cloud/sync_service.dart';
import '../../../cloud/transactions_sync_manager.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../../services/billing/post_processor.dart';
import '../../shared/dialogs/app_dialogs.dart';
import '../sync_preview_dialog.dart';

Future<void> uploadCloudBackup(BuildContext context, WidgetRef ref) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final sync = ref.read(syncServiceProvider);
  final ledgerId = ref.read(currentLedgerIdProvider);
  final uploadingIds = container.read(uploadingLedgerIdsProvider);
  container.read(uploadingLedgerIdsProvider.notifier).state = {
    ...uploadingIds,
    ledgerId
  };

  try {
    await sync.uploadCurrentLedger(ledgerId: ledgerId);
    if (!context.mounted) return;

    container.read(ledgerListRefreshProvider.notifier).state++;
    await AppDialog.info(context,
        title: AppLocalizations.of(context).mineUploadSuccess,
        message: AppLocalizations.of(context).mineUploadSuccessMessage);
    Future(() async {
      try {
        await sync.refreshCloudFingerprint(ledgerId: ledgerId);
      } catch (_) {}
      try {
        const maxAttempts = 6;
        var delay = const Duration(milliseconds: 500);
        for (var i = 0; i < maxAttempts; i++) {
          final stNow = await sync.getStatus(ledgerId: ledgerId);
          if (stNow.diff == SyncDiff.inSync) {
            container.read(lastSyncStatusProvider(ledgerId).notifier).state =
                stNow;
            break;
          }
          if (i < maxAttempts - 1) {
            await Future.delayed(delay);
            delay *= 2;
          }
        }
        container.read(syncStatusRefreshProvider.notifier).state++;
        container.read(ledgerListRefreshProvider.notifier).state++;
      } catch (_) {}
    });
  } catch (e) {
    if (!context.mounted) return;
    await AppDialog.info(context,
        title: AppLocalizations.of(context).commonFailed, message: '$e');
  } finally {
    final uploadingIds = container.read(uploadingLedgerIdsProvider);
    container.read(uploadingLedgerIdsProvider.notifier).state =
        uploadingIds.where((id) => id != ledgerId).toSet();
  }
}

Future<void> downloadCloudBackup(BuildContext context, WidgetRef ref) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final sync = ref.read(syncServiceProvider);
  final ledgerId = ref.read(currentLedgerIdProvider);
  try {
    final syncManager = sync is TransactionsSyncManager ? sync : null;

    if (syncManager != null) {
      final previewResult = await syncManager.downloadAndPreview(
        ledgerId: ledgerId,
      );

      if (!context.mounted) return;

      if (previewResult == null) {
        await AppDialog.info(context,
            title: AppLocalizations.of(context).mineDownloadComplete,
            message: AppLocalizations.of(context).mineDownloadResult(0));
      } else if (previewResult.preview != null) {
        final preview = previewResult.preview!;
        if (preview.isEmpty) {
          await AppDialog.info(context,
              title: AppLocalizations.of(context).mineDownloadComplete,
              message: AppLocalizations.of(context).syncPreviewEmpty);
        } else {
          final primaryColor = container.read(primaryColorProvider);
          final selected = await showSyncPreviewDialog(
            context,
            preview: preview,
            primaryColor: primaryColor,
          );

          if (selected != null && selected.isNotEmpty && context.mounted) {
            final result = await syncManager.applyPreviewChanges(
              ledgerId: ledgerId,
              selectedChanges: selected,
              importData: previewResult.importData,
            );

            if (!context.mounted) return;
            await AppDialog.info(context,
                title: AppLocalizations.of(context).mineDownloadComplete,
                message: AppLocalizations.of(context)
                    .syncPreviewApplied(result.totalCount));

            PostProcessor.runAfterDownloadC(container);
          }
        }
      } else {
        final confirmed = await AppDialog.confirm<bool>(
              context,
              title: AppLocalizations.of(context).syncPreviewOldFormat,
              message: AppLocalizations.of(context).syncPreviewOldFormatMessage,
            ) ??
            false;

        if (confirmed && context.mounted) {
          final res = await syncManager.restoreLegacyBackupToCurrentLedger(
              ledgerId: ledgerId);
          if (!context.mounted) return;
          await AppDialog.info(context,
              title: AppLocalizations.of(context).mineDownloadComplete,
              message: AppLocalizations.of(context)
                  .mineDownloadResult(res.inserted));
          PostProcessor.runAfterDownloadC(container);
        }
      }
    } else {
      final res =
          await sync.downloadAndRestoreToCurrentLedger(ledgerId: ledgerId);
      if (!context.mounted) return;
      await AppDialog.info(context,
          title: AppLocalizations.of(context).mineDownloadComplete,
          message:
              AppLocalizations.of(context).mineDownloadResult(res.inserted));
      PostProcessor.runAfterDownloadC(container);
    }
  } catch (e) {
    if (!context.mounted) return;
    await AppDialog.error(context,
        title: AppLocalizations.of(context).commonFailed, message: '$e');
  }
}
