import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' hide SyncStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beecount_ui/beecount_ui.dart';

import '../../../../cloud/sync_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../cloud/backup/cloud_backup_operations.dart';
import '../../../cloud/cloud_service_page.dart';
import '../../../cloud/cloud_sync_page.dart';

class HomeWebdavSyncAction extends ConsumerStatefulWidget {
  const HomeWebdavSyncAction({super.key});

  @override
  ConsumerState<HomeWebdavSyncAction> createState() =>
      _HomeWebdavSyncActionState();
}

class _HomeWebdavSyncActionState extends ConsumerState<HomeWebdavSyncAction> {
  bool _busy = false;

  Future<void> _open(Widget page) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
    if (!mounted) return;
    ref.invalidate(activeCloudConfigProvider);
    ref.invalidate(webdavConfigProvider);
    ref.read(syncStatusRefreshProvider.notifier).state++;
  }

  Future<void> _sync() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final ledgerId = ref.read(currentLedgerIdProvider);
      if (ledgerId == 0) {
        showBeeToast(context, AppLocalizations.of(context).aiOcrNoLedger,
            tone: BeeTone.warning);
        return;
      }
      final webdav = await ref.read(webdavConfigProvider.future);
      if (!mounted) return;
      if (webdav?.valid != true) {
        await _open(const CloudServicePage(
            initialTab: 'backup', openWebdavConfiguration: true));
        return;
      }

      final active = await ref.read(activeCloudConfigProvider.future);
      if (!mounted) return;
      if (active.type != CloudBackendType.webdav || !active.valid) {
        await _open(const CloudServicePage(initialTab: 'backup'));
        return;
      }

      final sync = ref.read(syncServiceProvider);
      sync.clearStatusCache(ledgerId: ledgerId);
      final status = await sync.getStatus(ledgerId: ledgerId);
      if (!mounted) return;
      ref.read(lastSyncStatusProvider(ledgerId).notifier).state = status;
      ref.read(syncStatusRefreshProvider.notifier).state++;
      switch (status.diff) {
        case SyncDiff.inSync:
          showBeeToast(
              context, AppLocalizations.of(context).mineSyncInSyncSimple,
              tone: BeeTone.success);
        case SyncDiff.localNewer:
        case SyncDiff.noRemote:
          await uploadCloudBackup(context, ref);
        case SyncDiff.cloudNewer:
          await downloadCloudBackup(context, ref);
        case SyncDiff.different:
        case SyncDiff.error:
        case SyncDiff.notConfigured:
        case SyncDiff.notLoggedIn:
          await _open(const CloudSyncPage());
      }
    } catch (error) {
      if (!mounted) return;
      showBeeToast(
          context, '${AppLocalizations.of(context).commonFailed}: $error',
          tone: BeeTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ledgerId = ref.watch(currentLedgerIdProvider);
    final uploading = ref.watch(uploadingLedgerIdsProvider
        .select((ledgerIds) => ledgerIds.contains(ledgerId)));
    final busy = _busy || uploading;
    return BeeIconButton(
        key: const ValueKey('home-webdav-sync'),
        label: busy ? l.cloudSyncInProgress : l.homeWebdavSync,
        icon: const BeeLineIcon('RefreshCw', size: 20),
        loading: busy,
        onPressed: busy ? null : _sync);
  }
}
