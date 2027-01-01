part of '../../category_manage_page.dart';

String _sortHint(WidgetRef ref, AppLocalizations l) => l.categorySortHint(
        switch (ref.read(recordingCategorySortProvider).valueOrNull) {
      RecordingCategorySort.count => l.v4RecordingCategorySortCount,
      RecordingCategorySort.recent => l.v4RecordingCategorySortRecent,
      _ => l.v4RecordingCategorySortCustom
    });

class _CategoryGridView extends ConsumerStatefulWidget {
  final Widget tools, transferSetting;
  final List<({db.Category category, int transactionCount})>
      categoriesWithCount;
  final String kind, search;
  final bool sorting;
  final int? focusParentId;
  final VoidCallback onAddCategory;

  const _CategoryGridView({
    required this.categoriesWithCount,
    required this.kind,
    required this.search,
    required this.sorting,
    required this.focusParentId,
    required this.tools,
    required this.transferSetting,
    required this.onAddCategory,
  });

  @override
  ConsumerState<_CategoryGridView> createState() => _CategoryGridViewState();
}

class _CategoryGridViewState extends ConsumerState<_CategoryGridView> {
  List<db.Category> _flatList = [];
  Future<void> _sortWrites = Future<void>.value();
  int _pendingSortWrites = 0;

  @override
  void initState() {
    super.initState();
    if (widget.focusParentId != null) {
      _reveal = (parent: '${widget.focusParentId}', children: <String>{});
    }
    _loadData();
  }

  @override
  void didUpdateWidget(_CategoryGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.search != oldWidget.search) _reveal = null;
    if (widget.categoriesWithCount != oldWidget.categoriesWithCount ||
        widget.kind != oldWidget.kind) {
      _loadData();
    }
  }

  void _loadData() {
    final flatList = widget.categoriesWithCount
        .map((row) => row.category)
        .where((c) => c.kind == widget.kind && c.level == 1)
        .toList()
      ..sort((a, b) => a.sortOrder != b.sortOrder
          ? a.sortOrder.compareTo(b.sortOrder)
          : a.id.compareTo(b.id));
    // A database snapshot from an earlier drop must not undo a later drop
    // that is still waiting to be persisted. Keep current IDs in their local
    // order, while accepting updated names, icons, counts and newly added rows.
    if (_pendingSortWrites > 0) {
      final incoming = {for (final item in flatList) item.id: item};
      final ordered = <db.Category>[];
      for (final item in _flatList) {
        final updated = incoming.remove(item.id);
        if (updated != null) ordered.add(updated);
      }
      ordered.addAll(incoming.values);
      flatList
        ..clear()
        ..addAll(ordered);
    }
    _flatList = flatList;
  }

  @override
  Widget build(BuildContext context) {
    final topLevelCategories = _flatList;
    final l = AppLocalizations.of(context);
    final byId = {
      for (final row in widget.categoriesWithCount)
        row.category.id: row.category
    };
    final counts = {
      for (final row in widget.categoriesWithCount)
        row.category.id: row.transactionCount
    };
    final groups = <int, List<db.Category>>{};
    for (final c in byId.values) {
      if (c.parentId != null) groups.putIfAbsent(c.parentId!, () => []).add(c);
    }
    for (final children in groups.values) {
      children.sort((a, b) => a.sortOrder != b.sortOrder
          ? a.sortOrder.compareTo(b.sortOrder)
          : a.id.compareTo(b.id));
    }
    String name(db.Category c) =>
        CategoryUtils.getDisplayName(c.name, context, kind: c.kind);
    bool matches(db.Category c) =>
        name(c).toLowerCase().contains(widget.search);
    BeeManagedCategory data(db.Category c,
            {List<BeeManagedCategory> children = const []}) =>
        BeeManagedCategory(
            id: '${c.id}',
            name: name(c),
            icon: RecordingCategoryIcon(
                category: c,
                size: 19,
                color: Theme.of(context).colorScheme.onSurface),
            detail: [
              if (children.isNotEmpty) l.categoryChildCount(children.length),
              if (c.parentId == null)
                l.tagTransactionCount(counts[c.id] ?? 0)
              else
                '· ${counts[c.id] ?? 0}'
            ].join(' · '),
            children: children);
    final items = <BeeManagedCategory>[];
    for (final c in topLevelCategories) {
      final children = groups[c.id] ?? [];
      if (matches(c) ||
          children.any(matches) ||
          (_reveal?.children.isNotEmpty == true &&
              _reveal?.parent == '${c.id}')) {
        items.add(
            data(c, children: children.map((child) => data(child)).toList()));
      }
    }
    return BeeCategoryManagementList(
        sorting: widget.sorting,
        search: widget.search,
        reveal: _reveal,
        reorderLabel: l.categoryDetailSortTitle,
        manageLabel: l.categoryManageChildren,
        addLabel: l.categoryAddUnder,
        editLabel: l.commonEdit,
        upLabel: l.categorySortUp,
        downLabel: l.categorySortDown,
        empty: Padding(
            padding: const EdgeInsets.symmetric(vertical: 36),
            child: BeeStatus(
                label: l.categoryEmpty,
                action: widget.search.isEmpty
                    ? BeeButton(
                        label: l.categoryNew, onPressed: widget.onAddCategory)
                    : null)),
        items: items,
        onEdit: (id) => _onEditCategory(byId[int.parse(id)]!),
        onAddChild: (id) => _onAddSubCategory(byId[int.parse(id)]!),
        onManageChildren: (id) => _showSubcategoryDialog(byId[int.parse(id)]!),
        expandedActions: (id) {
          final c = byId[int.parse(id)]!;
          final children = groups[c.id] ?? [];
          final direct = counts[c.id]! -
              children.fold<int>(0, (v, child) => v + counts[child.id]!);
          Widget action(String title, VoidCallback tap) => TextButton(
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  textStyle: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(fontSize: 12, fontWeight: FontWeight.w500)),
              onPressed: tap,
              child: Text(title));
          return [
            if (direct > 0)
              action(
                  '${l.analyticsCategoryUnspecified} ${l.tagTransactionCount(direct)}',
                  () => _openGroupAction(() => _history(c))),
            action(l.categoryMoveExisting,
                () => _openGroupAction(() => _moveIn(c))),
            if (children.length > 1)
              action(
                  l.categoryDetailSortTitle, () => _sortChildren(c, children))
          ];
        },
        onReorder: (oldIndex, newIndex) =>
            _onReorderTopLevel(oldIndex, newIndex, topLevelCategories),
        footer: widget.search.isEmpty && !widget.sorting
            ? Column(children: [widget.transferSetting, widget.tools])
            : null);
  }

  ({String parent, Set<String> children})? _reveal;
  Timer? _highlight;

  @override
  void dispose() {
    _highlight?.cancel();
    super.dispose();
  }

  void _showSaved(db.Category parent, List<db.Category> added) {
    if (!mounted || added.isEmpty) return;
    setState(() => _reveal =
        (parent: '${parent.id}', children: {for (final c in added) '${c.id}'}));
    _highlight?.cancel();
    _highlight = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _reveal = null);
    });
  }

  bool _opening = false;
  Future<void> _openGroupAction(Future<void> Function() action) async {
    if (_opening) return;
    _opening = true;
    try {
      await action();
    } catch (e, s) {
      logger.error('CategoryManage', '读取分类信息失败', e, s);
      if (mounted) {
        showBeeToast(context, AppLocalizations.of(context).commonFailed,
            tone: BeeTone.error);
      }
    } finally {
      _opening = false;
    }
  }

  Future<void> _history(db.Category parent) async {
    final l = AppLocalizations.of(context);
    final current = ref.read(currentLedgerIdProvider);
    final rows = await categoryLibrary(ref).usage(parent.id);
    if (!mounted) return;
    final local = rows.where((r) => r.ledgerId == current).firstOrNull;
    final mode = await showBeeSheet<String>(context,
        title: '${parent.name} · ${l.analyticsCategoryUnspecified}',
        child: SingleChildScrollView(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.categoryActionScope),
          const SizedBox(height: 12),
          Text(rows.isEmpty
              ? l.ledgersRecords('0')
              : categoryUsageText(rows, l)),
          const SizedBox(height: 12),
          if (local != null)
            BeeMenuRow(
                title: l.categoryHistoryPick,
                subtitle: local.name,
                leading: const BeeLineIcon('ListChecks'),
                onTap: () => Navigator.pop(context, 'pick')),
          if (rows.isNotEmpty)
            BeeMenuRow(
                title: l.categoryHistoryAll,
                leading: const BeeLineIcon('ArrowLeftRight'),
                onTap: () => Navigator.pop(context, 'all')),
        ])));
    if (!mounted ||
        mode == null ||
        current != ref.read(currentLedgerIdProvider)) {
      return;
    }
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => mode == 'pick'
                ? SearchPage(
                    initialBatchMode: true,
                    initialFilter: TransactionSearchFilter(
                        category: parent, kind: parent.kind, directOnly: true))
                : CategoryMigrationPage(preselectedFromCategory: parent)));
  }

  Future<void> _moveIn(db.Category parent) async {
    final l = AppLocalizations.of(context);
    final state = await categoryLibrary(ref).snapshot();
    if (!mounted) return;
    final candidates = state.all
        .where((c) =>
            c.kind == parent.kind &&
            c.id != parent.id &&
            c.parentId != parent.id)
        .toList();
    var q = '';
    final picked =
        await showBeeSheet<db.Category>(context, title: l.categoryMoveExisting,
            child: StatefulBuilder(builder: (ctx, change) {
      final visible = candidates
          .where(
              (c) => categoryPath(c, state.byId, l).toLowerCase().contains(q))
          .toList();
      return Column(mainAxisSize: MainAxisSize.min, children: [
        BeeSearchField(
            hint: l.searchCategoryHint,
            onChanged: (v) => change(() => q = v.trim().toLowerCase())),
        Flexible(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: visible.length,
                itemBuilder: (_, i) {
                  final c = visible[i];
                  return ListTile(
                      leading: RecordingCategoryIcon(category: c, size: 20),
                      enabled: state.canMove(c),
                      title: Text(categoryPath(c, state.byId, l)),
                      subtitle: Text(state.canMove(c)
                          ? l.tagTransactionCount(state.counts[c.id] ?? 0)
                          : l.categoryMoveBlocked),
                      onTap: () => Navigator.pop(ctx, c));
                })),
        if (visible.isEmpty) BeeStatus(label: l.categoryEmpty),
      ]);
    }));
    if (!mounted || picked == null) return;
    final moved = await moveCategory(context, ref, picked, parent);
    if (mounted && moved != null) {
      _showSaved(parent, [moved]);
      showBeeToast(context, l.commonSaved, tone: BeeTone.success);
    }
  }

  Future<void> _sortChildren(
      db.Category parent, List<db.Category> entries) async {
    final l = AppLocalizations.of(context);
    final ordered = entries.toList();
    final hint = _sortHint(ref, l);
    final save = await showBeeSheet<bool>(context,
        title: '${parent.name} · ${l.categoryDetailSortTitle}',
        child: StatefulBuilder(builder: (ctx, change) {
      void move(int from, int to) => change(() {
            ordered.insert(to, ordered.removeAt(from));
          });
      return Column(mainAxisSize: MainAxisSize.min, children: [
        Text(hint, style: Theme.of(ctx).textTheme.bodySmall),
        Flexible(
            child: ReorderableListView.builder(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                itemCount: ordered.length,
                onReorder: (i, j) => move(i, i < j ? j - 1 : j),
                itemBuilder: (_, i) {
                  final c = ordered[i];
                  return Row(key: ValueKey(c.id), children: [
                    Expanded(
                        child: Text(CategoryUtils.getDisplayName(c.name, ctx,
                            kind: c.kind))),
                    IconButton(
                        tooltip: l.categorySortUp,
                        onPressed: i == 0 ? null : () => move(i, i - 1),
                        icon: const BeeLineIcon('ArrowUp', size: 17)),
                    IconButton(
                        tooltip: l.categorySortDown,
                        onPressed: i == ordered.length - 1
                            ? null
                            : () => move(i, i + 1),
                        icon: const BeeLineIcon('ArrowDown', size: 17)),
                    ReorderableDragStartListener(
                        index: i,
                        child: const SizedBox(
                            width: 44,
                            height: 52,
                            child: Center(
                                child: BeeLineIcon('GripVertical', size: 19)))),
                  ]);
                })),
        BeeButton(
            label: l.commonSave, onPressed: () => Navigator.pop(ctx, true))
      ]);
    }));
    if (!mounted || save != true) return;
    try {
      await categoryLibrary(ref).reorder(ordered);
      if (mounted) refreshCategoryLibrary(ref);
    } catch (e) {
      if (mounted) {
        showBeeToast(context,
            e is CategoryChanged ? l.categoryQuickChanged : l.commonFailed,
            tone: BeeTone.error);
      }
    }
  }

  Future<void> _onReorderTopLevel(
      int oldIndex, int newIndex, List<db.Category> topLevelCategories) {
    if (oldIndex < 0 ||
        oldIndex >= topLevelCategories.length ||
        newIndex < 0 ||
        newIndex > topLevelCategories.length) {
      return Future<void>.value();
    }
    if (oldIndex < newIndex) newIndex -= 1;
    if (oldIndex == newIndex) return Future<void>.value();

    final reorderedItems = List<db.Category>.from(topLevelCategories);
    final movedItem = reorderedItems.removeAt(oldIndex);
    reorderedItems.insert(newIndex, movedItem);
    setState(() => _flatList = reorderedItems);

    final library = categoryLibrary(ref);
    final activeLedgerId = ref.read(currentLedgerIdProvider);

    _pendingSortWrites++;
    var failed = false;

    // Keep accepted drops in order even if a first database write is slow.
    // The repository stays valid after this page is closed; WidgetRef does not.
    _sortWrites = _sortWrites.then((_) async {
      await library.reorder(reorderedItems);
      if (!mounted) return;
      ref.read(categoryListRefreshProvider.notifier).state++;
      ref.invalidate(categoriesProvider);
      if (activeLedgerId > 0) {
        unawaited(PostProcessor.sync(ref, ledgerId: activeLedgerId));
      }
      // categoriesWithCountProvider already watches the database. Invalidating
      // its subscription here needlessly rebuilds the reorderable subtree.
    }).catchError((Object error, StackTrace stack) {
      failed = true;
      logger.error('CategoryManage', '保存分类排序失败', error, stack);
      if (mounted) {
        showBeeToast(context, AppLocalizations.of(context).commonFailed,
            tone: BeeTone.error);
      }
    }).whenComplete(() {
      _pendingSortWrites--;
      if (mounted && failed && _pendingSortWrites == 0) setState(_loadData);
    });
    return _sortWrites;
  }

  /// 显示子分类对话框
  Future<void> _showSubcategoryDialog(db.Category parentCategory) async {
    await showDialog(
      context: context,
      builder: (dialogContext) => _SubcategoryDialog(
        parentCategory: parentCategory,
        categoriesWithCount: widget.categoriesWithCount,
        onSubCategoryTap: (cat) {
          Navigator.pop(dialogContext);
          _onEditCategory(cat);
        },
        onAddSubCategory: () {
          Navigator.pop(dialogContext);
          _onAddSubCategory(parentCategory);
        },
        onEditParentCategory: () {
          Navigator.pop(dialogContext);
          _onEditCategory(parentCategory);
        },
      ),
    );
  }

  Future<void> _onEditCategory(db.Category category) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryEditPage(
          category: category,
          kind: category.kind,
        ),
      ),
    );
  }

  Future<void> _onAddSubCategory(db.Category parent) async {
    final saved = await showCategoryQuickAdd(context, parent);
    _showSaved(parent, saved);
    if (mounted && saved.isNotEmpty) {
      showBeeToast(context,
          AppLocalizations.of(context).categoryQuickSaved(saved.length),
          tone: BeeTone.success);
    }
  }
}

class _SubcategoryDialog extends ConsumerStatefulWidget {
  final db.Category parentCategory;
  final List<({db.Category category, int transactionCount})>
      categoriesWithCount;
  final Function(db.Category) onSubCategoryTap;
  final VoidCallback onAddSubCategory;
  final VoidCallback onEditParentCategory;

  const _SubcategoryDialog({
    required this.parentCategory,
    required this.categoriesWithCount,
    required this.onSubCategoryTap,
    required this.onAddSubCategory,
    required this.onEditParentCategory,
  });

  @override
  ConsumerState<_SubcategoryDialog> createState() => _SubcategoryDialogState();
}

class _SubcategoryDialogState extends ConsumerState<_SubcategoryDialog> {
  late List<({db.Category category, int transactionCount})> _subCategories;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    // Local-First: seed immediately from parent's in-memory snapshot so the
    // dialog renders with zero spinner, then refresh quietly from repository.
    _subCategories = _deriveSubCategories();
    unawaited(_loadSubCategories());
  }

  @override
  void didUpdateWidget(covariant _SubcategoryDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoriesWithCount != widget.categoriesWithCount ||
        oldWidget.parentCategory.id != widget.parentCategory.id) {
      _subCategories = _deriveSubCategories();
    }
  }

  List<({db.Category category, int transactionCount})> _deriveSubCategories() {
    final rows = widget.categoriesWithCount
        .where((item) => item.category.parentId == widget.parentCategory.id)
        .toList()
      ..sort((a, b) => a.category.sortOrder.compareTo(b.category.sortOrder));
    return rows;
  }

  Future<void> _loadSubCategories() async {
    if (_loadFailed && mounted) {
      setState(() => _loadFailed = false);
    }
    try {
      final repo = ref.read(repositoryProvider);
      final subCategories =
          await repo.getSubCategories(widget.parentCategory.id);
      final countById = {
        for (final item in widget.categoriesWithCount)
          item.category.id: item.transactionCount
      };
      final result = [
        for (final subCat in subCategories)
          (category: subCat, transactionCount: countById[subCat.id] ?? 0)
      ];
      if (mounted) {
        setState(() {
          _subCategories = result;
          _loadFailed = false;
        });
      }
    } catch (error) {
      logger.error('CategoryManage', '加载二级分类失败: $error');
      if (mounted) {
        setState(() => _loadFailed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BeeDialog(
        title: Row(children: [
          SizedBox(
              width: 32,
              height: 32,
              child: RecordingCategoryIcon(
                  category: widget.parentCategory,
                  size: 22,
                  color: Theme.of(context).colorScheme.onSurface)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(CategoryUtils.getDisplayName(
                  widget.parentCategory.name, context))),
        ]),
        content: _loadFailed
            ? BeeStatus(
                label: l.commonError,
                tone: BeeTone.error,
                action: BeeButton(
                    label: l.helpCenterRetry, onPressed: _loadSubCategories))
            : BeeCategoryChildrenGrid(
                items: [
                    for (final row in _subCategories)
                      BeeManagedCategory(
                          id: '${row.category.id}',
                          name: CategoryUtils.getDisplayName(
                              row.category.name, context),
                          icon: RecordingCategoryIcon(
                              category: row.category,
                              size: 20,
                              color: Theme.of(context).colorScheme.onSurface),
                          detail: l.ledgersRecords('${row.transactionCount}'))
                  ],
                emptyLabel: l.categoryEmpty,
                onEdit: (id) => widget.onSubCategoryTap(_subCategories
                    .firstWhere((row) => row.category.id == int.parse(id))
                    .category)),
        actions: [
          BeeButton(
              label: l.commonAdd,
              kind: BeeButtonKind.secondary,
              icon: const BeeLineIcon('Plus', size: 16),
              onPressed: widget.onAddSubCategory),
          BeeButton(
              label: l.commonEdit,
              kind: BeeButtonKind.secondary,
              icon: const BeeLineIcon('PencilLine', size: 16),
              onPressed: widget.onEditParentCategory),
        ]);
  }
}
