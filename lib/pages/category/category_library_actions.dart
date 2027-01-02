import 'dart:async';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart'
    show BeeCountCloudProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/db.dart' as db;
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../providers/budget_providers.dart';
import '../../services/billing/post_processor.dart';
import '../../services/data/category_library.dart';
import '../../services/system/logger_service.dart';
import '../../utils/category_utils.dart';

CategoryLibrary categoryLibrary(WidgetRef ref) {
  final api = ref.read(activeCloudRuntimeProvider).valueOrNull?.provider;
  return CategoryLibrary(
      ref.read(repositoryProvider), ref.read(databaseProvider),
      cloud: api is BeeCountCloudProvider ? api : null);
}

void refreshCategoryLibrary(WidgetRef ref) {
  ref.read(categoryListRefreshProvider.notifier).state++;
  ref.invalidate(categoriesProvider);
  ref.read(statsRefreshProvider.notifier).state++;
  ref.read(budgetRefreshProvider.notifier).state++;
  final id = ref.read(currentLedgerIdProvider);
  if (id > 0) unawaited(PostProcessor.sync(ref, ledgerId: id));
}

String categoryPath(
    db.Category c, Map<int, db.Category> all, AppLocalizations l) {
  final parent = all[c.parentId];
  return [
    if (parent != null) CategoryUtils.displayName(parent.name, l, kind: c.kind),
    CategoryUtils.displayName(c.name, l, kind: c.kind)
  ].join(' › ');
}

String categoryUsageText(List<CategoryUsage> rows, AppLocalizations l) =>
    rows.map((r) => '${r.name}   ${l.tagTransactionCount(r.count)}').join('\n');

Future<List<CategoryUsage>?> confirmCategoryMove(BuildContext context,
    CategoryLibrary library, db.Category source, db.Category? target) async {
  final l = AppLocalizations.of(context);
  final state = await library.snapshot();
  final rows = await library.usage(source.id);
  if (!context.mounted) return null;
  if (!state.canMove(source)) {
    showBeeToast(context, l.categoryMoveBlocked, tone: BeeTone.error);
    return null;
  }
  final path = categoryPath(source, state.byId, l);
  final destination = [
    if (target != null) categoryPath(target, state.byId, l),
    CategoryUtils.displayName(source.name, l, kind: source.kind)
  ].join(' › ');
  final ok = await showBeeConfirm(context,
      title: l.categoryMoveTitle,
      message: [
        '$path → $destination',
        l.categoryMoveHint,
        if (rows.isNotEmpty) categoryUsageText(rows, l)
      ].join('\n\n'),
      confirmLabel: l.commonConfirm,
      cancelLabel: l.commonCancel);
  return ok ? rows : null;
}

Future<db.Category?> moveCategory(BuildContext context, WidgetRef ref,
    db.Category source, db.Category? target) async {
  final l = AppLocalizations.of(context);
  try {
    final library = categoryLibrary(ref);
    final approved =
        await confirmCategoryMove(context, library, source, target);
    if (!context.mounted || approved == null) return null;
    await library.move(source, target, approved);
    if (!context.mounted) return null;
    refreshCategoryLibrary(ref);
    return await library.repo.getCategoryById(source.id);
  } catch (e, s) {
    logger.error('CategoryMove', '调整分类归属失败', e, s);
    if (context.mounted) {
      showBeeToast(context,
          e is CategoryChanged ? l.categoryQuickChanged : l.commonFailed,
          tone: BeeTone.error);
    }
    return null;
  }
}
