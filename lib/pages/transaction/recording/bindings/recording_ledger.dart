import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/db.dart';
import '../../../../data/repositories/exceptions.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/database_providers.dart';
import '../../../../services/system/logger_service.dart';

/// 直接读本地账本。启动时的默认 ID、未完成加载的 Stream 和旧缓存都不能证明账本存在。
Future<Ledger?> resolveRecordingLedger(BuildContext context, WidgetRef ref,
    {int? targetId}) async {
  final id = targetId ?? ref.read<int>(currentLedgerIdProvider);
  try {
    final ledger = await ref.read(repositoryProvider).getLedgerById(id);
    if (!context.mounted) return null;
    if (ledger == null) {
      await showRecordingLedgerError(
          context, ref, RecordingLedgerException.missing,
          saving: false, fixedTarget: targetId != null);
      return null;
    }
    if (targetId == null && id != ref.read(currentLedgerIdProvider)) {
      await showRecordingLedgerError(
          context, ref, RecordingLedgerException.changed,
          saving: false);
      return null;
    }
    return ledger;
  } catch (error, stack) {
    logger.error('Recording', '读取记账账本失败', error.runtimeType, stack);
    if (context.mounted) {
      showBeeToast(context, AppLocalizations.of(context).commonError,
          tone: BeeTone.error);
    }
    return null;
  }
}

Future<void> showRecordingLedgerError(
    BuildContext context, WidgetRef ref, RecordingLedgerException reason,
    {required bool saving, bool fixedTarget = false}) async {
  final l = AppLocalizations.of(context);
  final stage = saving ? '保存账单' : '打开记账页';
  var cause = 'ledger_${reason.name}';
  var message = l.appLinkNoLedger;
  if (reason == RecordingLedgerException.missing) {
    message = fixedTarget ? l.ledgerMissing : l.appLinkNoLedger;
    try {
      if (await ref.read(repositoryProvider).getLedgerCount() == 0) {
        message = l.autoBillingNotifyNoLedgerBody;
        cause = 'no_ledgers';
      }
    } catch (error, stack) {
      logger.error('Recording', '读取账本数量失败', error.runtimeType, stack);
      message = l.ledgerMissing;
    }
  }
  logger.warning('Recording', '$stage已拦截：$cause');
  if (context.mounted) showBeeToast(context, message, tone: BeeTone.warning);
}
