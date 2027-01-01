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
import '../../services/data/seed_service.dart';
import '../../services/system/logger_service.dart';
import '../../utils/category_utils.dart';
import 'editor/bindings/category_line_icon_names.dart';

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

/// A ledger ID means the caller is recording one entry. Its draft stays in
/// the underlying route. Only a successfully saved category is returned.
Future<List<db.Category>> showCategoryQuickAdd(
    BuildContext context, db.Category parent,
    {int? ledgerId}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final saved = <db.Category>[];
  await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: BeeCardTheme.of(context).overlay,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (_) =>
          _QuickAdd(parent: parent, ledgerId: ledgerId, saved: saved));
  return saved;
}

class _QuickAdd extends ConsumerStatefulWidget {
  const _QuickAdd(
      {required this.parent, required this.ledgerId, required this.saved});
  final db.Category parent;
  final int? ledgerId;
  final List<db.Category> saved;
  @override
  ConsumerState<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends ConsumerState<_QuickAdd> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  final _chosen = <String>{};
  String? _icon, _error;
  bool _working = false, _closing = false, _icons = false;
  bool get _single => widget.ledgerId != null;
  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    if (_working || _closing) return;
    _closing = true;
    final l = AppLocalizations.of(context);
    if (_name.text.trim().isNotEmpty || _chosen.isNotEmpty) {
      final ok = await showBeeConfirm(context,
          title: l.categoryQuickDiscard,
          message: l.categoryQuickDiscardHint,
          confirmLabel: l.categoryQuickDiscardAction,
          cancelLabel: l.commonCancel);
      if (!ok || !mounted) {
        _closing = false;
        return;
      }
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _submit(List<CategoryInput> inputs, bool again) async {
    if (_working || inputs.isEmpty) return;
    final l = AppLocalizations.of(context);
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      final created = await categoryLibrary(ref)
          .add(widget.parent, inputs, ledgerId: widget.ledgerId);
      widget.saved.addAll(created);
      if (!mounted) return;
      refreshCategoryLibrary(ref);
      if (!again) {
        Navigator.pop(context);
        return;
      }
      setState(() {
        _chosen.clear();
        _name.clear();
        _icons = false;
        _icon = null;
      });
      _focus.requestFocus();
    } catch (e, s) {
      logger.error('CategoryQuickAdd', '添加子分类失败', e, s);
      if (mounted) {
        setState(() => _error =
            e is CategoryChanged ? l.categoryQuickChanged : l.commonFailed);
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final parent = widget.parent, kind = parent.kind;
    final title = CategoryUtils.displayName(parent.name, l, kind: kind);
    final incoming = ref.watch(categoriesWithCountProvider);
    final all = {
      for (final row in incoming.valueOrNull ??
          const <({db.Category category, int transactionCount})>[])
        if (row.category.kind == kind) row.category.id: row.category,
      for (final c in widget.saved) c.id: c
    };
    final existing = {for (final c in all.values) c.name: c};
    for (final c in all.values) {
      existing.putIfAbsent(
          CategoryUtils.displayName(c.name, l, kind: c.kind), () => c);
    }
    final groups = kind == 'expense'
        ? SeedService.hierarchicalExpenseCategories
        : SeedService.hierarchicalIncomeCategories;
    String localized(String key) =>
        SeedService.localizedCategoryName(key, kind, l);
    final group = groups.keys
        .where((k) => k == parent.name || localized(k) == title)
        .firstOrNull;
    final suggestions = {
      for (final k in groups[group] ?? const <String>[])
        if (localized(k).characters.length <= 10)
          localized(k): SeedService.getDefaultIcon(k)
    };
    final name = _name.text.trim();
    final conflict = existing[name];
    final names = {..._chosen, if (name.isNotEmpty) name};
    final duplicate =
        names.map((n) => existing[n]).whereType<db.Category>().firstOrNull;
    final invalid = name.characters.length > 10
        ? l.categoryNameTooLong
        : duplicate != null
            ? l.categoryQuickExisting(categoryPath(duplicate, all, l))
            : _chosen.contains(name)
                ? l.categoryNameDuplicate
                : null;
    final presets = {
      parent.icon ?? 'category',
      ...suggestions.values,
      'category',
      'label',
      'star',
      'favorite',
      'bookmark',
      'circle'
    };
    final icon = _icon ?? suggestions[name] ?? parent.icon ?? 'category';
    final inputs = <CategoryInput>[
      for (final n in names) (name: n, icon: n == name ? icon : suggestions[n])
    ];
    final valid = inputs.isNotEmpty && invalid == null && !_working;
    final color = Theme.of(context).colorScheme;
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _close();
        },
        child: BeeSheet(
            title: l.categoryChildTitle,
            onClose: _close,
            footer: Row(children: [
              if (!_single) ...[
                Expanded(
                    child: BeeButton(
                        label: l.categoryQuickContinue,
                        kind: BeeButtonKind.secondary,
                        onPressed: valid ? () => _submit(inputs, true) : null)),
                const SizedBox(width: 10),
              ],
              Expanded(
                  child: BeeButton(
                      label: _single
                          ? l.categoryQuickUse
                          : inputs.length > 1
                              ? l.categoryQuickAddMany(inputs.length)
                              : l.commonSave,
                      loading: _working,
                      onPressed: valid ? () => _submit(inputs, false) : null))
            ]),
            child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  Text(
                      '${kind == 'expense' ? l.categoryExpense : l.categoryIncome}  ›  $title',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  BeeField(
                      label: l.categoryNameLabel,
                      showLabel: false,
                      hint: l.categoryNameHint,
                      controller: _name,
                      focusNode: _focus,
                      readOnly: _working,
                      error: invalid ?? _error,
                      textInputAction: TextInputAction.done,
                      prefixIcon: IconButton(
                          tooltip: l.categoryIconLabel,
                          onPressed: _working
                              ? null
                              : () => setState(() => _icons = !_icons),
                          icon: BeeLineIcon(
                              categoryLineIconNames[icon] ?? 'Shapes',
                              size: 21)),
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) {
                        if (valid) _submit(inputs, false);
                      }),
                  if (_icons)
                    Wrap(children: [
                      for (final key in presets)
                        IconButton(
                            tooltip: key,
                            style: IconButton.styleFrom(
                                backgroundColor: key == icon
                                    ? color.primaryContainer
                                    : null),
                            isSelected: key == icon,
                            onPressed: _working
                                ? null
                                : () => setState(() {
                                      _icon = key;
                                      _icons = false;
                                    }),
                            icon: BeeLineIcon(
                                categoryLineIconNames[key] ?? 'Shapes',
                                color: color.onSurface))
                    ]),
                  if (conflict != null &&
                      conflict.parentId != parent.id &&
                      conflict.id != parent.id &&
                      !_single &&
                      _chosen.isEmpty)
                    TextButton(
                        style: TextButton.styleFrom(
                            foregroundColor: color.onSurface),
                        onPressed: _working
                            ? null
                            : () async {
                                setState(() => _working = true);
                                final result = await moveCategory(
                                    context, ref, conflict, parent);
                                if (!context.mounted) return;
                                setState(() => _working = false);
                                if (result != null) {
                                  widget.saved.add(result);
                                  Navigator.pop(context);
                                }
                              },
                        child: Text(l.categoryMoveExisting)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, children: [
                    for (final n in suggestions.keys)
                      if (existing[n]?.parentId != parent.id)
                        FilterChip(
                            label: Text(n),
                            selected: _single ? name == n : _chosen.contains(n),
                            avatar: existing.containsKey(n)
                                ? const BeeLineIcon('Folder', size: 15)
                                : null,
                            onSelected: _working
                                ? null
                                : (on) => setState(() {
                                      _error = null;
                                      if (_single || existing.containsKey(n)) {
                                        _name.text = on ? n : '';
                                        _name.selection =
                                            TextSelection.collapsed(
                                                offset: _name.text.length);
                                        _icon = null;
                                      } else if (on) {
                                        _chosen.add(n);
                                      } else {
                                        _chosen.remove(n);
                                      }
                                    }))
                  ]),
                  const SizedBox(height: 8),
                  if (widget.saved.isNotEmpty)
                    Semantics(
                        liveRegion: true,
                        child: Text(l.categoryQuickSaved(widget.saved.length),
                            style: TextStyle(color: color.onSurface)))
                  else
                    Text(l.categoryQuickHint(title),
                        style: Theme.of(context).textTheme.bodySmall),
                ]))));
  }
}
