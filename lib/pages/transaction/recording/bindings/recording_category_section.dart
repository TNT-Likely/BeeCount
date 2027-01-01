import 'dart:async';
import 'dart:math' as math;

import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/db.dart';
import '../../../../data/recording_category_usage.dart';
import '../../../../data/repositories/local/local_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../category/category_edit_page.dart';
import '../../../category/category_quick_add.dart';
import '../../../category/category_manage_page.dart';
import '../../../../providers.dart';
import '../../../../providers/recording_category_sort_provider.dart';
import '../../../../providers/shared_ledger_providers.dart';
import '../../../../services/system/logger_service.dart';
import '../../../../utils/category_utils.dart';
import '../../../../utils/shared_ledger_picker_filter.dart';
import '../../../shared/resources/bindings/recording_category_icon.dart';

final _canManageCategories =
    StreamProvider.autoDispose.family<bool, int>((ref, id) {
  final repo = ref.watch(repositoryProvider);
  return repo.watchLedger(id).map((ledger) =>
      ledger != null && (!ledger.isShared || ledger.myRole == 'owner'));
});

final recordingCategoriesProvider =
    FutureProvider.family<List<Category>, ({int ledgerId, String kind})>(
        (ref, query) async {
  ref.watch(categoryListRefreshProvider);
  ref.watch(sharedResourceRefreshProvider);
  ref.watch(syncGenerationProvider);
  final repo = ref.watch(repositoryProvider);
  final all = (await repo.getAllCategories())
      .where((category) => category.kind == query.kind)
      .toList();
  if (repo is! LocalRepository) return all;
  final scope = await repo.db.loadLedgerPickerContext(query.ledgerId);
  return repo.db.filterCategoriesForLedger(all, scope,
      kind: query.kind, topLevelOnly: false);
});

typedef _RecordingCategoryDraft = ({int ledgerId, String kind, Object session});

// Read usage once per draft and scope. The next editor (including "continue
// adding") gets a fresh snapshot. Sync can still refresh the category list.
final _categoryUsageProvider = FutureProvider.autoDispose
    .family<List<RecordingCategoryUsage>, _RecordingCategoryDraft>(
        (ref, draft) async {
  final db = ref.watch(repositoryProvider.select(
    (repo) => repo is LocalRepository ? repo.db : null,
  ));
  if (db == null) return const [];
  try {
    return await db.loadRecordingCategoryUsage(
        ledgerId: draft.ledgerId, kind: draft.kind);
  } catch (error) {
    logger.warning('Recording', '读取分类排序数据失败', error);
    return const [];
  }
});

final _orderedCategoriesProvider = Provider.autoDispose
    .family<AsyncValue<List<Category>>, _RecordingCategoryDraft>((ref, draft) {
  final categories = ref.watch(recordingCategoriesProvider(
      (ledgerId: draft.ledgerId, kind: draft.kind)));
  final sort = ref.watch(recordingCategorySortProvider.select(
      (preference) => preference.valueOrNull ?? RecordingCategorySort.custom));
  if (sort == RecordingCategorySort.custom) return categories;
  final usage = ref.watch(_categoryUsageProvider(draft));
  if (usage.isLoading && !categories.hasError) return const AsyncLoading();
  return categories.whenData((all) =>
      orderRecordingCategories(all, usage.valueOrNull ?? const [], sort));
});

/// Compact presentation when the viewport cannot accommodate a full grid tile.
class RecordingMoreCategoriesButton extends StatelessWidget {
  const RecordingMoreCategoriesButton({super.key, required this.onPressed});

  final VoidCallback onPressed;
  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).v4RecordingMoreCategories;
    return SizedBox(
      width: 80,
      height: height,
      child: Tooltip(
        message: label,
        child: InkWell(
          key: const ValueKey('recording-more-categories'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: BeeCardTheme.of(context).soft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: BeeLineIcon('Grid2x2', size: 16)),
              ),
              const SizedBox(width: 4),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }
}

/// App binding: shared-ledger filtering and image resolution stay outside the UI package.
class RecordingCategorySection extends ConsumerStatefulWidget {
  const RecordingCategorySection(
      {super.key,
      required this.ledgerId,
      required this.kind,
      required this.selectedId,
      required this.onSelected,
      this.preferredColumns = 4,
      this.moreInDetails,
      this.showAll = false});
  final int ledgerId;
  final String kind;
  final int? selectedId;
  final ValueChanged<Category> onSelected;
  final int preferredColumns;
  final ValueNotifier<VoidCallback?>? moreInDetails;
  final bool showAll;

  @override
  ConsumerState<RecordingCategorySection> createState() =>
      _RecordingCategorySectionState();
}

class _RecordingCategorySectionState
    extends ConsumerState<RecordingCategorySection> {
  final _draftSession = Object();
  _RecordingCategoryDraft get _draft =>
      (ledgerId: widget.ledgerId, kind: widget.kind, session: _draftSession);
  int? _expandedId;
  bool _hasExpansionOverride = false;
  final _childScroll = ScrollController();
  final _selectedChildAnchor = GlobalKey();
  int? _revealedParent, _revealedChild, _revealedChildIndex;
  bool _fallbackPending = false;
  VoidCallback? _detailsAction;

  void _placeMoreInDetails(bool show) {
    final target = widget.moreInDetails;
    if (target == null) return;
    _detailsAction = show ? _more : null;
    if (_fallbackPending || target.value == _detailsAction) return;
    // LayoutBuilder runs during layout. Update the sibling after this frame.
    _fallbackPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fallbackPending = false;
      if (mounted && widget.moreInDetails == target) {
        target.value = _detailsAction;
      }
    });
  }

  @override
  void dispose() {
    _childScroll.dispose();
    super.dispose();
  }

  void _revealChild(int parentId, int childIndex) {
    if (childIndex < 0 ||
        (_revealedParent == parentId &&
            _revealedChild == widget.selectedId &&
            _revealedChildIndex == childIndex)) {
      return;
    }
    _revealedParent = parentId;
    _revealedChild = widget.selectedId;
    _revealedChildIndex = childIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _selectedChildAnchor.currentContext;
      if (target == null) return;
      unawaited(Scrollable.ensureVisible(target,
          duration: const Duration(milliseconds: 180),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd));
    });
  }

  @override
  void didUpdateWidget(covariant RecordingCategorySection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind ||
        oldWidget.ledgerId != widget.ledgerId) {
      _expandedId = null;
      _hasExpansionOverride = false;
    }
  }

  Future<void> _quickAdd(Category parent, {BuildContext? picker}) async {
    final scope = _draft;
    if (parent.id <= 0 ||
        ref.read(_canManageCategories(scope.ledgerId)).valueOrNull != true) {
      return;
    }
    final saved = await showCategoryQuickAdd(picker ?? context, parent,
        ledgerId: scope.ledgerId);
    if (!mounted || _draft != scope || saved.isEmpty) return;
    if (picker != null) {
      if (picker.mounted) Navigator.pop(picker, saved.single);
      return;
    }
    setState(() {
      _expandedId = parent.id;
      _hasExpansionOverride = true;
    });
    widget.onSelected(saved.single);
  }

  Future<void> _manage({bool create = false}) async {
    if (ref.read(_canManageCategories(widget.ledgerId)).valueOrNull != true) {
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => create
            ? CategoryEditPage(kind: widget.kind)
            : CategoryManagePage(
                initialTabIndex: widget.kind == 'expense' ? 0 : 1)));
    if (mounted) {
      ref.invalidate(recordingCategoriesProvider(
          (ledgerId: widget.ledgerId, kind: widget.kind)));
    }
  }

  Future<void> _more({int? initialParent}) async {
    final l10n = AppLocalizations.of(context);
    final draft = _draft;
    final query = (ledgerId: widget.ledgerId, kind: widget.kind);
    final result = await showBeeSheet<Category>(
      context,
      title: l10n.v4RecordingMoreCategories,
      child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .65,
          child: Consumer(
              builder: (sheetContext, ref, _) => ref
                  .watch(_orderedCategoriesProvider(draft))
                  .when(
                      skipLoadingOnReload: true,
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, __) => BeeStatus(
                          label: l10n.v4RecordingCategoriesFailed,
                          tone: BeeTone.error,
                          action: BeeButton(
                              label: l10n.v4RecordingRetry,
                              onPressed: () => ref.invalidate(
                                  recordingCategoriesProvider(query)))),
                      data: (all) {
                        final writable = ref
                                .watch(_canManageCategories(draft.ledgerId))
                                .valueOrNull ==
                            true;
                        BeeCategoryChoice choice(Category category,
                                {bool withChildren = false}) =>
                            BeeCategoryChoice(
                                id: '${category.id}',
                                label: CategoryUtils.getDisplayName(
                                    category.name, context),
                                icon: RecordingCategoryIcon(
                                    category: category, size: 18),
                                enabled: true,
                                children: withChildren
                                    ? all
                                        .where((c) => c.parentId == category.id)
                                        .map((c) => choice(c))
                                        .toList()
                                    : const []);
                        return Column(children: [
                          Expanded(
                              child: BeeCategoryPicker(
                                  items: all
                                      .where((c) => c.level == 1)
                                      .map((c) => choice(c, withChildren: true))
                                      .toList(),
                                  parentAction: !writable
                                      ? null
                                      : (parent) => TextButton.icon(
                                          key: ValueKey(
                                              'picker-add-${parent.id}'),
                                          icon: const BeeLineIcon('Plus',
                                              size: 16),
                                          label: Text(l10n
                                              .categoryAddUnder(parent.label)),
                                          onPressed: () =>
                                              _quickAdd(all.firstWhere((c) => '${c.id}' == parent.id),
                                                  picker: sheetContext)),
                                  selected: widget.selectedId?.toString(),
                                  initialParent: initialParent?.toString(),
                                  searchLabel: l10n.searchCategoryHint,
                                  emptyLabel: l10n.categoryEmpty,
                                  confirmLabel: l10n.commonConfirm,
                                  cancelLabel: l10n.commonCancel,
                                  onConfirm: (id) => Navigator.pop(sheetContext,
                                      all.firstWhere((c) => '${c.id}' == id)),
                                  onCancel: () => Navigator.pop(sheetContext))),
                          if (!writable)
                            Text(l10n.categoryQuickOwner,
                                style:
                                    Theme.of(sheetContext).textTheme.bodySmall)
                          else
                            TextButton.icon(
                                onPressed: _manage,
                                icon: const BeeLineIcon('SlidersHorizontal',
                                    size: 18),
                                label: Text(l10n.mineCategoryManagement)),
                        ]);
                      }))),
    );
    if (result != null && mounted && _draft == draft) {
      setState(() {
        _expandedId = result.parentId;
        _hasExpansionOverride = true;
      });
      widget.onSelected(result);
    }
  }

  Widget _categoryGrid(
    BuildContext context,
    BoxConstraints box,
    List<Category> all,
    List<Category> parents,
    bool narrow,
    bool writable,
  ) {
    const denseColumns = 5;
    const horizontalPadding = 13.0;
    const childPadding = 8.0;
    const childGap = 6.0;
    const childChrome = 2 * (childGap + childPadding);
    final l10n = AppLocalizations.of(context);
    final selected = all.where((c) => c.id == widget.selectedId).firstOrNull;
    final activeParent = selected?.parentId ?? selected?.id;
    final expandedId = _hasExpansionOverride ? _expandedId : selected?.parentId;
    final expandedParent = parents.where((c) => c.id == expandedId).firstOrNull;
    final childrenByParent = <int, List<Category>>{};
    for (final category in all) {
      final parentId = category.parentId;
      if (parentId != null) {
        childrenByParent.putIfAbsent(parentId, () => []).add(category);
      }
    }
    String label(Category category) =>
        CategoryUtils.getDisplayName(category.name, context);
    final children = childrenByParent[expandedParent?.id] ?? const [];
    final childChoices = children
        .map((category) => BeeCategoryChoice(
              id: category.id.toString(),
              label: label(category),
              enabled: true,
              icon: RecordingCategoryIcon(
                category: category,
                size: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ))
        .toList();
    if (writable &&
        children.isNotEmpty &&
        expandedParent != null &&
        expandedParent.id > 0) {
      childChoices.add(BeeCategoryChoice(
          id: 'add-child',
          label: l10n.commonAdd,
          icon: const BeeLineIcon('Plus', size: 16),
          enabled: true));
    }
    final verticalPadding = narrow ? 2.0 : 10.0;
    final width = math.max(0.0, box.maxWidth - 2 * horizontalPadding);
    final useFiveColumns = widget.preferredColumns == denseColumns &&
        width >= denseColumns * kMinInteractiveDimension;
    final columns = useFiveColumns ? denseColumns : 4;
    final cellWidth = width / columns;
    final moreLabel =
        useFiveColumns ? l10n.commonMore : l10n.v4RecordingMoreCategories;
    final bound = !widget.showAll && box.hasBoundedHeight;
    final height = box.maxHeight - 2 * verticalPadding;
    var rowHeight = RecordingCategoryTile.heightFor(context, moreLabel,
        width: cellWidth, compact: narrow);
    for (final parent in parents) {
      rowHeight = math.max(
        rowHeight,
        RecordingCategoryTile.heightFor(context, label(parent),
            width: cellWidth,
            compact: narrow,
            selected: parent.id == activeParent),
      );
    }
    rowHeight = rowHeight.ceilToDouble();

    if (bound && height < rowHeight) {
      final inDetails = box.maxHeight < RecordingMoreCategoriesButton.height;
      _placeMoreInDetails(inDetails);
      return inDetails
          ? const SizedBox.shrink()
          : Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Align(
                alignment: Alignment.bottomRight,
                child: RecordingMoreCategoriesButton(onPressed: _more),
              ),
            );
    }
    _placeMoreInDetails(false);

    final childRoom = height - rowHeight - childChrome;
    final canExpand =
        !bound || childRoom >= RecordingSubcategoryGrid.minimumItemHeight;
    final showChildren = canExpand && childChoices.isNotEmpty;
    final childHeight = !showChildren || !bound
        ? 0.0
        : math.min(
            math.min(154.0, childRoom),
            RecordingSubcategoryGrid.recordingHeightFor(
                    context,
                    childChoices,
                    math.max(0.0, width - 2 * childPadding),
                    widget.selectedId?.toString())
                .ceilToDouble(),
          );
    final capacity = bound
        ? columns *
                math
                    .max(
                        1,
                        ((height -
                                    (showChildren
                                        ? childChrome + childHeight
                                        : 0)) /
                                rowHeight)
                            .floor())
                    .toInt() -
            1
        : parents.length;
    final visible = parents.take(capacity).toList();
    final keep = {activeParent, if (showChildren) expandedParent?.id};
    for (final parent in parents.where((c) => keep.contains(c.id))) {
      if (visible.contains(parent)) continue;
      final index = visible.lastIndexWhere((c) => !keep.contains(c.id));
      if (index >= 0) visible[index] = parent;
    }

    Widget tile(Category category) {
      final selected = activeParent == category.id;
      final hasChildren = childrenByParent.containsKey(category.id);
      return RecordingCategoryTile(
        compact: narrow,
        key: ValueKey('recording-category-${category.id}'),
        label: label(category),
        selected: selected,
        hasChildren: hasChildren,
        expanded: showChildren && expandedParent?.id == category.id,
        icon: RecordingCategoryIcon(
          category: category,
          size: 18,
          color: selected
              ? Theme.of(context).colorScheme.onPrimary
              : Theme.of(context).colorScheme.onSurface,
        ),
        onTap: () {
          if (!hasChildren) {
            setState(() {
              _expandedId = null;
              _hasExpansionOverride = true;
            });
            widget.onSelected(category);
          } else if (!canExpand) {
            unawaited(_more(initialParent: category.id));
          } else if (widget.selectedId == category.id &&
              expandedId == category.id) {
            setState(() {
              _expandedId = null;
              _hasExpansionOverride = true;
            });
          } else {
            setState(() {
              _expandedId = category.id;
              _hasExpansionOverride = true;
            });
            widget.onSelected(category);
          }
        },
      );
    }

    Widget childGroup() {
      final content = RecordingSubcategoryGrid(
        items: childChoices,
        selected: widget.selectedId?.toString(),
        selectedAnchorKey: _selectedChildAnchor,
        onSelected: (id) {
          if (id == 'add-child') {
            _quickAdd(expandedParent!);
            return;
          }
          widget.onSelected(children.firstWhere((c) => c.id.toString() == id));
        },
      );
      if (!widget.showAll) {
        _revealChild(expandedParent!.id,
            children.indexWhere((child) => child.id == widget.selectedId));
      }
      return Container(
        key: const ValueKey('recording-subcategory-group'),
        margin: const EdgeInsets.symmetric(vertical: childGap),
        padding: const EdgeInsets.all(childPadding),
        decoration: BoxDecoration(
          color: BeeCardTheme.of(context).soft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: widget.showAll
            ? content
            : ConstrainedBox(
                constraints:
                    BoxConstraints(maxHeight: bound ? childHeight : 154),
                child: Scrollbar(
                  controller: _childScroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    key: const ValueKey('recording-subcategories-scroll'),
                    controller: _childScroll,
                    child: content,
                  ),
                ),
              ),
      );
    }

    final entries = <Widget>[...visible.map(tile)];
    // Use only an otherwise empty slot. Full and compact grids keep every
    // visible parent and expose the same action in More.
    if (writable &&
        selected != null &&
        selected.level == 1 &&
        selected.id > 0 &&
        !childrenByParent.containsKey(selected.id) &&
        (visible.length < capacity || widget.showAll)) {
      entries.add(Semantics(
          label: l10n.categoryAddUnder(label(selected)),
          child: RecordingCategoryTile(
              key: ValueKey('recording-add-${selected.id}'),
              compact: narrow,
              label: l10n.commonAdd,
              icon: const BeeLineIcon('Plus', size: 18),
              onTap: () => _quickAdd(selected))));
    }
    if (!widget.showAll) {
      final moreTile = RecordingCategoryTile(
        compact: narrow,
        key: const ValueKey('recording-more-categories'),
        label: moreLabel,
        icon: const BeeLineIcon('Grid2x2', size: 18),
        onTap: _more,
      );
      entries.add(useFiveColumns
          ? Semantics(
              excludeSemantics: true,
              button: true,
              enabled: true,
              label: l10n.v4RecordingMoreCategories,
              onTap: _more,
              child: moreTile,
            )
          : moreTile);
    }
    final rows = <Widget>[];
    for (var i = 0; i < entries.length; i += columns) {
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          columns,
          (offset) => Expanded(
              child: i + offset < entries.length
                  ? entries[i + offset]
                  : const SizedBox.shrink()),
        ),
      );
      rows.add(bound ? SizedBox(height: rowHeight, child: row) : row);
      if (showChildren &&
          visible
              .skip(i)
              .take(columns)
              .any((c) => c.id == expandedParent?.id)) {
        rows.add(childGroup());
      }
    }
    return BeeSurface(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...rows,
          if (widget.showAll && !writable)
            Text(l10n.categoryQuickOwner)
          else if (widget.showAll)
            TextButton.icon(
              onPressed: _manage,
              icon: const Icon(Icons.tune, size: 18),
              label: Text(l10n.mineCategoryManagement),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final narrow = MediaQuery.sizeOf(context).width <= 340 &&
        MediaQuery.sizeOf(context).height -
                MediaQuery.viewPaddingOf(context).vertical <
            720;
    final query = (ledgerId: widget.ledgerId, kind: widget.kind);
    final ordered = ref.watch(_orderedCategoriesProvider(_draft));
    final writable =
        ref.watch(_canManageCategories(widget.ledgerId)).valueOrNull == true;
    return ordered.when(
      skipLoadingOnReload: true,
      loading: () {
        _placeMoreInDetails(false);
        return const BeeSurface(
            child: Center(child: CircularProgressIndicator()));
      },
      error: (_, __) {
        _placeMoreInDetails(false);
        return BeeSurface(
          child: SingleChildScrollView(
            child: Column(children: [
              Text(l10n.v4RecordingCategoriesFailed),
              TextButton(
                onPressed: () =>
                    ref.invalidate(recordingCategoriesProvider(query)),
                child: Text(l10n.v4RecordingRetry),
              ),
            ]),
          ),
        );
      },
      data: (all) {
        final parents = all.where((category) => category.level == 1).toList();
        if (parents.isEmpty) {
          _placeMoreInDetails(false);
          return BeeSurface(
            child: SingleChildScrollView(
              child: Column(children: [
                Text(l10n.categoryEmpty),
                if (!writable)
                  Text(l10n.categoryQuickOwner)
                else
                  TextButton.icon(
                    onPressed: () => _manage(create: true),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.categoryNew),
                  ),
              ]),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, box) =>
              _categoryGrid(context, box, all, parents, narrow, writable),
        );
      },
    );
  }
}
