import 'dart:math' as math;
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/db.dart';
import '../../../providers.dart';
import '../../../l10n/app_localizations.dart';

/// Keeps the original immediate-result dialog contract for chat and recurring bills.
Future<int?> showLedgerSelector(
  BuildContext context, {
  int? currentLedgerId,
  List<Ledger>? candidates,
  String? title,
  Offset? anchorPoint,
}) =>
    showDialog<int>(
        context: context,
        anchorPoint:
            BeeWindowScope.resolveAnchorPoint(context, explicit: anchorPoint),
        builder: (_) => LedgerSelectorDialog(
            currentLedgerId: currentLedgerId,
            candidates: candidates,
            title: title));

class LedgerSelectorDialog extends ConsumerStatefulWidget {
  const LedgerSelectorDialog({
    super.key,
    this.currentLedgerId,
    this.candidates,
    this.title,
  });
  final int? currentLedgerId;
  final List<Ledger>? candidates;
  final String? title;
  @override
  ConsumerState<LedgerSelectorDialog> createState() =>
      _LedgerSelectorDialogState();
}

class _LedgerSelectorDialogState extends ConsumerState<LedgerSelectorDialog> {
  Future<List<Ledger>>? ledgers;
  @override
  void initState() {
    super.initState();
    if (widget.candidates == null) {
      ledgers = ref.read(repositoryProvider).getAllLedgers();
    }
  }

  Widget _picker(BuildContext context, AppLocalizations l, List<Ledger> list) =>
      SizedBox(
          height: math.min(
              400, BeeWindowScope.availableHeightOf(context) * .45),
          child: BeeLedgerPicker(
              ledgers: [
                for (final ledger in list)
                  BeeLedgerChoice(
                      id: '${ledger.id}',
                      name: ledger.name,
                      currency: ledger.currency)
              ],
              currentId: widget.currentLedgerId?.toString(),
              searchLabel: l.commonSearch,
              emptyLabel: l.ledgersEmpty,
              currentLabel: l.aiChatEmptyCurrentLedger,
              onSelected: (id) => Navigator.pop(context, int.parse(id))));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final preset = widget.candidates;
    return BeeDialog(
        title: Text(widget.title ?? l.ledgerSelectTitle),
        content: preset != null
            ? _picker(context, l, preset)
            : FutureBuilder<List<Ledger>>(
                future: ledgers,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Column(mainAxisSize: MainAxisSize.min, children: [
                      BeeStatus(
                          label: '${l.commonError}: ${snapshot.error}',
                          tone: BeeTone.error),
                      BeeButton(
                          label: l.helpCenterRetry,
                          onPressed: () => setState(() => ledgers =
                              ref.read(repositoryProvider).getAllLedgers()))
                    ]);
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return _picker(context, l, snapshot.data!);
                }));
  }
}
