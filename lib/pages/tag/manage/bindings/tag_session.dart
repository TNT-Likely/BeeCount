import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../cloud/sync/tag_library_sync.dart';
import '../../../../data/db.dart';
import '../../../../data/repositories/local/local_repository.dart';
import '../../../../data/tag_workflow.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';

class TagSession {
  const TagSession(this.scope, {this.cloud, this.canEdit = true});
  final String scope;
  final BeeCountCloudProvider? cloud;
  final bool canEdit;
  bool get valid => canEdit && (cloud == null || tagScope(cloud!) == scope);
}

final tagSessionProvider = FutureProvider<TagSession>((ref) async {
  final config = await ref.watch(activeCloudConfigProvider.future);
  if (config.type != CloudBackendType.beecountCloud)
    return const TagSession('local');
  final client = await ref.watch(beecountCloudProviderInstance.future);
  if (client == null || tagScope(client) == null)
    return const TagSession('', canEdit: false);
  final known =
      ref.watch(beecountCloudServerInfoProvider).valueOrNull?.capabilities ??
          await loadPersistedCloudCapabilities(client);
  return TagSession(tagScope(client)!,
      cloud: client,
      canEdit: ['tag_impact_v1', 'tag_delta_v1', 'tag_library_v1']
          .every(known.contains));
});

final tagPreferencesProvider = FutureProvider<TagPreferences>((ref) async {
  ref.watch(tagListRefreshProvider);
  final repo = ref.watch(repositoryProvider);
  final session = await ref.watch(tagSessionProvider.future);
  if (repo is! LocalRepository) return TagPreferences({}, {}, {});
  final prefs = await repo.db.readTagPreferences(session.scope);
  final rules = await repo.db.ruleCounts();
  for (final pair in rules.entries) {
    prefs.ruleCounts[pair.key] = (prefs.ruleCounts[pair.key] ?? 0) + pair.value;
  }
  return prefs;
});

final tagRefreshProvider = FutureProvider.autoDispose<void>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final session = await ref.watch(tagSessionProvider.future);
  if (repo is LocalRepository && session.valid && session.cloud != null) {
    await repo.db.syncTagPreferences(session.cloud!);
    ref.invalidate(tagPreferencesProvider);
  }
});

/// Local and remote counts are shown separately because synchronized bills
/// may occur in both. Neither preview authorizes a later, different impact.
Future<bool> confirmTagAction(
    BuildContext context, WidgetRef ref, List<Tag> tags,
    {Tag? target,
    bool clean = false,
    String? pendingId,
    Future<void> Function()? beforeCommit}) async {
  final repo = ref.read(repositoryProvider);
  final l = AppLocalizations.of(context);
  if (repo is! LocalRepository || tags.isEmpty) return false;
  final db = repo.db;
  final session = await ref.read(tagSessionProvider.future);
  if (!context.mounted) return false;
  if (!session.valid) {
    showBeeToast(context, l.tagUpgrade);
    return false;
  }
  final cloud = session.cloud;
  final impact = [
    for (final t in tags) await db.tagImpact(t.id, target: target?.id)
  ];
  if (clean && impact.any((v) => v.count != 0 || v.rules.isNotEmpty))
    throw StateError('Tag linked');
  final books = {for (final b in await repo.getAllLedgers()) b.id: b.name};
  final command = <String, dynamic>{
    'action': clean
        ? 'clean'
        : target == null
            ? 'delete'
            : 'merge',
    'ids': tags.map((t) => t.syncId).toList(),
    if (target != null) 'target': target.syncId,
  };
  final task = pendingId ?? const Uuid().v4();
  Map<String, dynamic>? remote;
  if (cloud != null) {
    if (tags.any((t) => t.syncId == null) ||
        (target != null && target.syncId == null))
      throw StateError('Missing identity');
    try {
      remote = await cloud.tagWorkflow(command);
    } catch (e) {
      if (!session.valid || e.toString().contains('HTTP 4')) rethrow;
      // A failed import preview must never queue a standalone cleanup.
      if (beforeCommit == null) await db.tagTask(session.scope, task, command);
      if (context.mounted) {
        ref.invalidate(tagPreferencesProvider);
        showBeeToast(context, l.tagRetryOnline);
      }
      return false;
    }
  }
  if (!context.mounted || !session.valid) return false;
  final details = [
    tags.map((t) => t.name).join(' · ') +
        (target == null ? '' : ' → ${target.name}'),
    if (!clean) ...[
      if (target == null) l.tagRemoveLinks,
      l.tagLocalData,
      for (final v in impact) ...[
        for (final e in v.transactions.entries)
          '${books[e.key]}  ${l.tagTransactionCount(e.value.length)}',
        for (final r in v.rules)
          '${books[r.ledgerId]} · ${r.note ?? l.tagRules} · ${r.enabled ? l.tagActive : l.tagPaused}',
        if (target != null) '${l.tagDuplicates} ${v.duplicates}',
      ],
      if (remote != null) ...[
        l.tagServerData,
        for (final row in remote['ledgers'] as List)
          '${row["name"]}  ${l.tagTransactionCount(row["count"] as int)}',
        for (final row in remote['schedules'] as List)
          '${row["name"] ?? l.tagRules} · ${row["status"] == "paused" ? l.tagPaused : l.tagActive}',
        if (target != null) '${l.tagDuplicates} ${remote["duplicates"]}',
      ]
    ]
  ];
  final confirm = await showBeeConfirm(context,
      title: clean ? l.tagClearUnusedTitle : l.tagImpact,
      message: details.join('\n'),
      confirmLabel: target == null ? l.commonDelete : l.tagMerge,
      cancelLabel: l.commonCancel,
      danger: true);
  if (!context.mounted ||
      !confirm ||
      !session.valid ||
      ref.read(tagSessionProvider).valueOrNull?.scope != session.scope)
    return false;
  if (cloud != null) {
    // Preserve an ambiguous response for explicit retry with the same receipt.
    final mutation = {
      ...command,
      'preview': remote!['preview'],
      'operation_id': task
    };
    await db.transaction(() async {
      for (final v in impact) {
        final now = await db.tagImpact(v.source.id, target: target?.id);
        if (now.revision != v.revision)
          throw StateError('Tag references changed');
      }
      await beforeCommit?.call();
      await db.tagTask(session.scope, task, mutation);
    });
    if (context.mounted) {
      ref.invalidate(tagPreferencesProvider);
      if (beforeCommit != null)
        ref.read(tagListRefreshProvider.notifier).state++;
    }
    if (!session.valid) return false;
    try {
      await cloud.tagWorkflow(mutation);
    } on CloudStorageException catch (error) {
      if (error.message.contains('HTTP 409')) {
        // The server rejected the proof. Retry must preview the new scope.
        await db.tagTask(session.scope, task, command);
        if (context.mounted) ref.invalidate(tagPreferencesProvider);
      }
      rethrow;
    }
    if (!session.valid) return false;
  }
  await db.transaction(() async {
    for (final v in impact) {
      if (cloud != null && await repo.getTagById(v.source.id) == null) continue;
      await db.applyTagImpact(v, remote: cloud != null);
    }
    await db.tagTask(session.scope, task, null);
  });
  if (context.mounted) {
    ref.read(tagListRefreshProvider.notifier).state++;
    ref.invalidate(tagRefreshProvider);
  }
  return true;
}
