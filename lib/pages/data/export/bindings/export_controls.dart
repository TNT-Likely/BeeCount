import 'package:beecount_business_ui/transaction_export.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../../../data/db.dart' show Ledger;
import '../../../../data/repositories/transaction_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../shared/dialogs/app_dialogs.dart';
import '../../../shared/pickers/wheel_date_picker.dart';
import '../../../shared/selectors/ledger_selector_dialog.dart';
import '../../../../services/export/transaction_csv_export.dart';
import 'export_platform.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';

enum _ExportPeriod { all, thisMonth, lastMonth, custom }

final _exportCountProvider = StreamProvider.autoDispose
    .family<int, ({int ledgerId, TransactionDateRange? range})>((ref, scope) {
  final repo = ref.watch(repositoryProvider);
  return repo.watchTransactionCount(
      ledgerId: scope.ledgerId, range: scope.range);
});

/// Binds the CSV export scope to the repository and platform I/O.
class ExportControls extends ConsumerStatefulWidget {
  const ExportControls({super.key});
  @override
  ConsumerState<ExportControls> createState() => _ExportControlsState();
}

class _ExportControlsState extends ConsumerState<ExportControls> {
  bool exporting = false;
  double progress = 0;
  String? savedPath, errorMessage;
  int? _selectedLedgerId;
  _ExportPeriod _period = _ExportPeriod.all;
  DateTimeRange? _customDates;

  Future<void> _selectLedger(int ledgerId, List<Ledger>? candidates) async {
    if (exporting) return;
    final selected = await showLedgerSelector(
      context,
      currentLedgerId: ledgerId,
      candidates: candidates,
    );
    if (!mounted || selected == null || selected == ledgerId) return;
    setState(() {
      _selectedLedgerId = selected;
      savedPath = null;
      errorMessage = null;
    });
  }

  DateTimeRange? get _selectedDates {
    final today = DateTime.now();
    return switch (_period) {
      _ExportPeriod.all => null,
      _ExportPeriod.thisMonth => DateTimeRange(
          start: DateTime(today.year, today.month),
          end: DateTime(today.year, today.month + 1, 0)),
      _ExportPeriod.lastMonth => DateTimeRange(
          start: DateTime(today.year, today.month - 1),
          end: DateTime(today.year, today.month, 0)),
      _ExportPeriod.custom => _customDates,
    };
  }

  Future<void> _selectPeriod(
      _ExportPeriod period, DateTimeRange? selectedDates) async {
    if (exporting) return;
    DateTimeRange? customDates;
    if (period == _ExportPeriod.custom) {
      final today = DateUtils.dateOnly(DateTime.now());
      customDates = await showBeeDialogRoute<DateTimeRange>(context,
          builder: (_) => _CustomExportRangeDialog(
                initial: selectedDates ??
                    DateTimeRange(
                        start: DateTime(today.year, today.month), end: today),
              ));
      if (!mounted || customDates == null) return;
    } else if (period == _period) {
      return;
    }
    setState(() {
      _period = period;
      _customDates = customDates;
      savedPath = null;
      errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final platform = ref.watch(transactionExportPlatformProvider);
    final currentLedgerId = ref.watch(currentLedgerIdProvider);
    final ledgerId = _selectedLedgerId ?? currentLedgerId;
    final ledgerList = ref.watch(ledgersStreamProvider);
    final ledgers = ledgerList.valueOrNull;
    final ledger = ledgers?.where((item) => item.id == ledgerId).firstOrNull;
    final selectedDates = _selectedDates;
    final range = selectedDates == null
        ? null
        : (
            start: selectedDates.start,
            endExclusive: DateUtils.addDaysToDate(selectedDates.end, 1),
          );
    final countProvider =
        _exportCountProvider((ledgerId: ledgerId, range: range));
    final transactionCount = ledger == null ? null : ref.watch(countProvider);
    final count = transactionCount?.valueOrNull;
    final String actionLabel;
    String? actionHint;
    VoidCallback? onExport;
    if (ledgers == null && ledgerList.hasError) {
      actionLabel = l.exportRetryCount;
      actionHint = l.commonError;
      onExport = () => ref.invalidate(ledgersStreamProvider);
    } else if (ledger == null && ledgers != null) {
      actionLabel = l.ledgerSelectTitle;
      if (ledgers.isEmpty) actionHint = l.ledgersEmpty;
    } else if (transactionCount?.hasError == true) {
      actionLabel = l.exportRetryCount;
      actionHint = l.exportCountFailed;
      onExport = () => ref.invalidate(countProvider);
    } else if (count == null) {
      actionLabel = l.exportCountingTransactions;
    } else {
      actionLabel = platform.shareAfterSave
          ? l.exportCountedShareButton(count)
          : l.exportCountedButton(count);
      if (count == 0) actionHint = l.exportEmptyRange;
      onExport = () => _export(ledgerId, range);
    }
    final labels = {
      _ExportPeriod.all: l.exportAllDates,
      _ExportPeriod.thisMonth: l.exportThisMonth,
      _ExportPeriod.lastMonth: l.exportLastMonth,
      _ExportPeriod.custom: l.exportCustomDates,
    };
    final formatDate = MaterialLocalizations.of(context).formatCompactDate;
    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(title: l.exportTitle, showBack: true),
      Expanded(
          child: BeePageBody(eager: true, children: [
        BeeTransactionExport(
            description: l.exportDescription,
            ledgerLabel: l.configIncludeLedgers,
            ledgerName: ledger?.name,
            onLedgerTap: () => _selectLedger(ledgerId, ledgers),
            scopeControl: BeeSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.exportDateRange,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in labels.entries)
                        BeeChoiceChip(
                          label: entry.value,
                          selected: _period == entry.key,
                          onSelected: exporting
                              ? null
                              : (_) => _selectPeriod(entry.key, selectedDates),
                        ),
                    ],
                  ),
                  if (selectedDates != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${formatDate(selectedDates.start)} – ${formatDate(selectedDates.end)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            fieldLabels: exportCsvHeaders(l),
            actionLabel: actionLabel,
            actionHint: actionHint,
            exporting: exporting,
            progress: progress,
            savedMessage:
                savedPath == null ? null : l.exportSavedTo(savedPath!),
            errorTitle: l.exportFailedTitle,
            errorMessage: errorMessage,
            onExport: onExport),
      ]))
    ]));
  }

  Future<void> _export(int ledgerId, TransactionDateRange? range) async {
    if (exporting) return;
    final repo = ref.read(repositoryProvider);
    final platform = ref.read(transactionExportPlatformProvider);
    final l = AppLocalizations.of(context);
    setState(() {
      exporting = true;
      progress = 0;
      savedPath = null;
      errorMessage = null;
    });
    try {
      final directory = await platform.exportDirectory();
      final csv = await buildTransactionExportCsv(
          repo: repo,
          ledgerId: ledgerId,
          l10n: l,
          range: range,
          onProgress: (value) {
            if (mounted) setState(() => progress = value);
          });
      final ts = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final path = p.join(directory, 'beecount_$ts.csv');
      await platform.writeCsv(path, csv);
      if (!mounted) return;
      setState(() {
        savedPath = path;
        progress = 1;
      });
      if (platform.shareAfterSave) {
        // Preserve iOS system sharing, including its original dismiss behavior.
        await platform.shareCsv(path, l.exportShareText);
        if (!mounted) return;
        await AppDialog.info(context,
            title: l.exportSuccessTitle,
            message: l.exportSuccessMessageIOS(path));
      } else {
        await AppDialog.info(context,
            title: l.exportSuccessTitle,
            message: l.exportSuccessMessageAndroid(path));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => errorMessage = error.toString());
      await AppDialog.error(context,
          title: l.exportFailedTitle, message: error.toString());
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }
}

class _CustomExportRangeDialog extends StatefulWidget {
  const _CustomExportRangeDialog({required this.initial});

  final DateTimeRange initial;

  @override
  State<_CustomExportRangeDialog> createState() =>
      _CustomExportRangeDialogState();
}

class _CustomExportRangeDialogState extends State<_CustomExportRangeDialog> {
  late DateTime _start = widget.initial.start;
  late DateTime _end = widget.initial.end;

  Future<void> _pickDate({required bool start}) async {
    final date = await showWheelDatePicker(
      context,
      initial: start ? _start : _end,
    );
    if (date == null || !mounted) return;
    setState(() {
      if (start) {
        _start = date;
      } else {
        _end = date;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final formatDate = MaterialLocalizations.of(context).formatCompactDate;
    final valid = !_end.isBefore(_start);
    return BeeDialog(
      showClose: false,
      title: Text(l.exportCustomDateRangeTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BeeMenuRow(
              title: l.searchStartDate,
              subtitle: formatDate(_start),
              onTap: () => _pickDate(start: true),
            ),
            const BeeDivider(),
            BeeMenuRow(
              title: l.searchEndDate,
              subtitle: formatDate(_end),
              onTap: () => _pickDate(start: false),
            ),
            if (!valid)
              Text(
                l.v4InsightsCustomInvalidOrder,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        BeeButton(
            label: l.commonCancel,
            kind: BeeButtonKind.secondary,
            onPressed: () => Navigator.pop(context)),
        BeeButton(
          label: l.commonConfirm,
          onPressed: valid
              ? () => Navigator.pop(
                  context, DateTimeRange(start: _start, end: _end))
              : null,
        ),
      ],
    );
  }
}
