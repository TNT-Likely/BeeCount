import 'dart:async';
import 'dart:convert';

import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../cloud/recurring/cloud_recurring_rules.dart';
import '../../../cloud/sync/sync_engine.dart';
import '../../../data/db.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';
import '../../shared/selectors/ledger_selector_dialog.dart';
import 'cloud_rule_editor.dart';
import 'bindings/recurring_editor_controls.dart';
import '../../../services/data/recurring_transaction_service.dart';

final _storedCloudDraftsProvider = FutureProvider.autoDispose
    .family<List<RuleJson>, String>((ref, keyPrefix) async {
  final prefs = await SharedPreferences.getInstance();
  return [
    for (final key
        in prefs.getKeys().where((key) => key.startsWith('$keyPrefix.')))
      jsonDecode(prefs.getString(key)!) as RuleJson,
  ];
});

class CloudRecurringPage extends ConsumerStatefulWidget {
  const CloudRecurringPage({super.key});
  @override
  ConsumerState<CloudRecurringPage> createState() => _CloudRecurringPageState();
}

class _CloudRecurringPageState extends ConsumerState<CloudRecurringPage>
    with WidgetsBindingObserver {
  int? selected;
  bool busy = false;
  late final Timer timer;
  int get ledgerId => selected ?? ref.read(currentLedgerIdProvider);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // If a cached CloudRuleBook or prior error is already retained in
      // Riverpod, kick off an immediate background refresh/retry without
      // replacing an already rendered list with a spinner.
      final state = ref.read(cloudRuleBookProvider(ledgerId));
      if (state.hasValue || state.hasError) {
        refresh();
      }
    });
    timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!busy &&
          ModalRoute.of(context)?.isCurrent == true &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        refresh();
      }
    });
  }

  void refresh() {
    final _ = ref.refresh(cloudRuleBookProvider(ledgerId));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) refresh();
  }

  @override
  void dispose() {
    timer.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> edit(CloudRuleBook book,
      {CloudRule? row, RuleJson? draft}) async {
    final savedLedger = await Navigator.push<int>(
        context,
        MaterialPageRoute<int>(
            builder: (_) =>
                CloudRuleEditor(book: book, row: row, draft: draft)));
    if (mounted) {
      setState(() => selected = savedLedger ?? selected);
      ref.invalidate(_storedCloudDraftsProvider);
      refresh();
    }
  }

  Future<void> run(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      if (mounted) {
        showBeeToast(context, cloudRuleError(context, e), tone: BeeTone.error);
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        refresh();
      }
    }
  }

  Future<void> adopt(CloudRuleBook book, RecurringTransaction local) async {
    final l = AppLocalizations.of(context);
    final choice = await showBeeDialog<String>(context,
        title: l.cloudRecurringReview,
        child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.cloudRecurringLink),
          for (final row in book.rules.where((r) => r.canEdit))
            BeeMenuRow(
                title: '${row.name} · ${row.tx['amount']}',
                onTap: () => Navigator.pop(context, row.id)),
          BeeMenuRow(
              title: l.cloudRecurringCreateSeparate,
              onTap: () => Navigator.pop(context, 'create')),
        ])));
    if (choice == null || !mounted) return;
    final db = ref.read(databaseProvider);
    final repo = ref.read(repositoryProvider);
    final sync = ref.read(syncServiceProvider);
    if (sync is! SyncEngine) throw StateError(l.cloudRecurringSyncFirst);
    await sync.pushUserGlobalEntities();
    final target = book.rules.where((r) => r.id == choice).firstOrNull;
    if (choice != 'create' && target == null) {
      throw StateError(l.cloudRecurringConflict);
    }
    final handoff =
        await RecurringHandoff.prepare(db, repo, book, local, target: target);
    final overlaps = handoff.overlaps.toList();
    final deleted =
        (handoff.preview['deleted_transactions'] as List? ?? const []).toSet();
    if (!mounted) return;
    if (overlaps.isNotEmpty &&
        await showBeeConfirm(context,
                title: l.cloudRecurringReview,
                message: [
                  if (deleted.isNotEmpty) l.cloudRecurringDeletedHistory,
                  if (overlaps.any((tx) => !deleted.contains(tx.syncId)))
                    l.cloudRecurringKeepCloud,
                  for (final tx in overlaps)
                    '${ruleDate(tx.happenedAt)} · ${tx.amount}'
                ].join('\n'),
                confirmLabel: l.commonOk,
                cancelLabel: l.commonCancel) !=
            true) {
      return;
    }
    await handoff.finish(db, distinct: choice == 'create');
    await sync.uploadCurrentLedger(ledgerId: local.ledgerId);
    await sync.pull(local.ledgerId.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final int id = selected ?? ref.watch(currentLedgerIdProvider);
    final data = ref.watch(cloudRuleBookProvider(id));
    final cached = ref.watch(cachedCloudRuleBookProvider(id)).asData?.value;
    ref.listen(pendingRecurringProvider(id), (previous, next) {
      if (previous?.hasValue == true &&
          next.hasValue &&
          previous!.requireValue.length > next.requireValue.length) {
        ref.invalidate(cloudRuleBookProvider(id));
      }
    });
    // A dependency reload can carry the previous account's AsyncValue.
    // A rejected read must take the error branch rather than show its snapshot.
    final book = data.asData?.value ??
        (data.isLoading && !data.hasError ? cached : null);
    final old = (ref.watch(pendingRecurringProvider(id)).valueOrNull ?? [])
        .where((r) =>
            r.cloudHandoffScope == null || r.cloudHandoffScope == book?.scope)
        .toList();
    Widget buildBody() {
      if (book == null) {
        return data.when(
          skipLoadingOnReload: true,
          loading: () => const Align(
              alignment: Alignment.topCenter, child: BeeProgress.bar()),
          error: (e, _) => BeeEmptyState(
              title: cloudRuleError(context, e),
              action: BeeButton(label: l.v4RecordingRetry, onPressed: refresh)),
          data: (_) => const SizedBox.shrink(),
        );
      }
      final activeBook = book;
      final drafts = ref
          .watch(_storedCloudDraftsProvider(activeBook.draftKey))
          .valueOrNull;
      return ListView(
          padding: EdgeInsets.fromLTRB(
              17, 17, 17, 17 + MediaQuery.paddingOf(context).bottom),
          children: [
            BeeRecurringUsageNotice(
                title: activeBook.ledger.name,
                description: activeBook.offline
                    ? l.cloudRecurringCached
                    : activeBook.schedulerEnabled
                        ? l.cloudRecurringOwner
                        : l.cloudRecurringPausedService),
            for (final draft in drafts ?? const <RuleJson>[])
              BeeMenuRow(
                  title: l.cloudRecurringDraft,
                  subtitle: draft['data']['name'].toString(),
                  trailing: BeeIconButton(
                      label: l.commonRemove,
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove(
                            '${activeBook.draftKey}.${draft['record_id'] ?? draft['client_id']}');
                        if (mounted) {
                          ref.invalidate(
                              _storedCloudDraftsProvider(activeBook.draftKey));
                        }
                      }),
                  onTap: () => edit(activeBook,
                      draft: draft,
                      row: activeBook.rules
                          .where((r) => r.id == draft['record_id'])
                          .firstOrNull)),
            if (old.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(l.cloudRecurringPending)),
            for (final local in old)
              BeeMenuRow(
                  title: local.note ??
                      (local.type == 'transfer'
                          ? l.transferTitle
                          : local.type == 'income'
                              ? l.categoryIncome
                              : l.categoryExpense),
                  subtitle: [
                    '${local.amount} · ${ruleDate(local.startDate)}',
                    if (local.cloudHandoffIssue == 'similar')
                      l.cloudRecurringSimilar,
                    if (local.cloudHandoffIssue == 'history')
                      l.cloudRecurringManualReview,
                    if (local.cloudHandoffIssue == 'invalid')
                      l.cloudRecurringInvalid
                  ].join('\n'),
                  trailing: local.cloudHandoffIssue == null
                      ? Text(l.cloudRecurringWaiting,
                          style: Theme.of(context).textTheme.bodySmall)
                      : BeeButton(
                          label: l.cloudRecurringReview,
                          kind: BeeButtonKind.quiet,
                          compact: true,
                          onPressed: busy ||
                                  activeBook.offline ||
                                  !activeBook.canCreate
                              ? null
                              : () => run(() => adopt(activeBook, local)))),
            if (activeBook.rules.isEmpty && old.isEmpty)
              BeeEmptyState(
                  title: l.recurringTransactionEmpty,
                  action: activeBook.canCreate
                      ? BeeButton(
                          label: l.recurringTransactionAdd,
                          onPressed: () => edit(activeBook))
                      : null),
            for (final row in activeBook.rules)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: BeeRecurringBillCard(
                      title: row.name,
                      ledger: activeBook.ledger.name,
                      frequency: recurringEditorIntervalLabel(
                          l,
                          RecurringFrequency.fromString(
                              row.config['frequency'] as String),
                          row.config['interval'] as int),
                      icon: const BeeLineIcon('Repeat2'),
                      amount: Text([
                        row.tx['amount'],
                        activeBook.currencyFor(row.tx),
                      ].where((value) => value != null).join(' ')),
                      note: row.displayNote,
                      enabled:
                          row.status == 'active' || row.status == 'executing',
                      toggleLabel: l.recurringTransactionTitle,
                      busy: busy ||
                          (!activeBook.offline && row.status == 'executing'),
                      nextRunCaption: l.cloudRecurringOwner,
                      nextRunLabel: row.status == 'paused'
                          ? l.v4RecurringStatusPaused
                          : row.next?.substring(0, 10) ??
                              l.v4RecurringStatusCompleted,
                      onOpen:
                          row.canEdit ? () => edit(activeBook, row: row) : null,
                      onToggle: !row.canEdit ||
                              activeBook.offline ||
                              row.status == 'completed'
                          ? null
                          : (v) => run(() async {
                                await activeBook.change({
                                  'action': v ? 'resume' : 'pause',
                                  'record_id': row.id,
                                  'expected_revision': row.revision,
                                  'confirm': true
                                });
                              }))),
          ]);
    }

    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(
          title: l.recurringTransactionTitle,
          showBack: true,
          actions: [
            BeeIconButton(
                label: l.ledgerSelectTitle,
                icon: const BeeLineIcon('BookOpen'),
                onPressed: busy
                    ? null
                    : () async {
                        final next = await showLedgerSelector(context,
                            currentLedgerId: id);
                        if (mounted && next != null) {
                          setState(() => selected = next);
                          final nextState =
                              ref.read(cloudRuleBookProvider(next));
                          if (nextState.hasValue || nextState.hasError) {
                            final _ = ref.refresh(cloudRuleBookProvider(next));
                          }
                        }
                      }),
            BeeIconButton(
                label: l.recurringTransactionAdd,
                icon: const BeeLineIcon('Plus'),
                onPressed: book != null && book.canCreate && !busy
                    ? () => edit(book)
                    : null),
          ]),
      Expanded(child: buildBody())
    ]));
  }
}

String cloudRuleError(BuildContext context, Object error) {
  final l = AppLocalizations.of(context);
  if (error is StateError && error.message == 'HISTORY_CONFLICT') {
    return l.cloudRecurringManualReview;
  }
  if (error is RecurringRuleException) {
    if (error.message.contains('HISTORY_CONFLICT') ||
        error.message.contains('Already synchronized copies')) {
      return l.cloudRecurringManualReview;
    }
    if (error.status == 409) return l.cloudRecurringConflict;
    if (error.status == 404) return l.cloudRecurringUpgrade;
  }
  return '${l.commonError}: $error';
}
