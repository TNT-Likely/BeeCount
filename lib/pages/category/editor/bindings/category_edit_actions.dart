part of '../../category_edit_page.dart';

mixin _CategoryEditActions on ConsumerState<CategoryEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _nameFocus = FocusNode();
  Timer? _debounce;
  bool _busy = false,
      _picking = false,
      _duplicate = false,
      _isSubCategory = false;
  String? _conflictPath;
  String _icon = 'category';
  String? _customPath;
  bool _newImage = false;
  Future<String?>? _resolvedIcon;
  BeeCategoryIconSource _iconSource = BeeCategoryIconSource.preset;
  db.Category? _parent;
  bool get isEditing => widget.category != null;
  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _icon = categoryLineIconNames.containsKey(category?.icon)
        ? category!.icon!
        : 'category';
    _iconSource = category?.iconType == 'custom'
        ? BeeCategoryIconSource.custom
        : BeeCategoryIconSource.preset;
    _customPath = category?.customIconPath;
    _resolvePreview();
    _isSubCategory =
        category != null ? category.level == 2 : widget.parentCategory != null;
    _parent = widget.parentCategory;
    if (!isEditing && _parent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _nameFocus.requestFocus();
      });
    }
    if (_isSubCategory && category?.parentId != null) {
      ref
          .read(repositoryProvider)
          .getCategoryById(category!.parentId!)
          .then((v) {
        if (mounted && _parent == null) setState(() => _parent = v);
      });
    }
    _nameController.addListener(() {
      _debounce?.cancel();
      if (_duplicate && mounted) {
        setState(() {
          _duplicate = false;
          _conflictPath = null;
        });
      }
      _debounce = Timer(const Duration(milliseconds: 500), _checkDuplicate);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameFocus.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _resolvePreview() {
    final path = _customPath;
    _resolvedIcon = path == null
        ? null
        : path.startsWith('/')
            ? Future.value(path)
            : ref.read(categoryIconServiceProvider).resolveIconPath(path);
  }

  Future<void> _checkDuplicate() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _busy) return;
    try {
      final rows = await ref.read(repositoryProvider).getAllCategories();
      if (!mounted || name != _nameController.text.trim()) return;
      final match = rows
          .where((c) =>
              c.kind == widget.kind &&
              c.name == name &&
              c.id != widget.category?.id)
          .firstOrNull;
      setState(() {
        _duplicate = match != null;
        _conflictPath = match == null
            ? null
            : categoryPath(match, {for (final c in rows) c.id: c},
                AppLocalizations.of(context));
      });
    } catch (e, s) {
      logger.error('CategoryEditPage', '分类重名检查失败', e, s);
    }
  }

  Future<void> _message(String title, String message) =>
      showBeeDialog<void>(context,
          title: title,
          child: Text(message),
          actions: [
            BeeButton(
                label: AppLocalizations.of(context).commonOk,
                onPressed: () => Navigator.pop(context))
          ]);
  Future<void> _selectParent() async {
    final repo = ref.read(repositoryProvider), l = AppLocalizations.of(context);
    final future = () async {
      final categories = await repo.getAllCategories();
      final counts = await repo.getAllCategoryTransactionCounts();
      var all = categories
          .where((c) =>
              c.kind == widget.kind && c.level == 1 && c.parentId == null)
          .toList();
      if (repo is LocalRepository) {
        final scope = await repo.db.loadLedgerPickerContext(null);
        all = await repo.db
            .filterCategoriesForLedger(all, scope, topLevelOnly: true);
      }
      return [
        for (final c in all)
          (
            category: c,
            count: counts[c.id] ?? 0,
            enabled: true,
          )
      ];
    }();
    final selected = await showBeeSheet<db.Category>(context,
        title: l.categorySelectParentTitle,
        child: SizedBox(
            height: MediaQuery.sizeOf(context).height * .6,
            child: FutureBuilder(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return BeeStatus(
                        label: l.v4RecordingCategoriesFailed,
                        tone: BeeTone.error,
                        action: BeeButton(
                            label: l.commonClose,
                            onPressed: () => Navigator.pop(context)));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return BeeCategoryPicker(
                      immediate: true,
                      selected: _parent == null ? null : '${_parent!.id}',
                      items: [
                        for (final row in snapshot.data!)
                          BeeCategoryChoice(
                              id: '${row.category.id}',
                              label: CategoryUtils.getDisplayName(
                                  row.category.name, context),
                              icon:
                                  RecordingCategoryIcon(category: row.category),
                              enabled: row.enabled,
                              detail: row.count > 0
                                  ? l.tagTransactionCount(row.count)
                                  : null)
                      ],
                      searchLabel: l.searchCategoryHint,
                      emptyLabel: l.categoryEmpty,
                      confirmLabel: l.commonConfirm,
                      cancelLabel: l.commonCancel,
                      onConfirm: (id) => Navigator.pop(
                          context,
                          snapshot.data!
                              .firstWhere((row) => '${row.category.id}' == id)
                              .category),
                      onCancel: () => Navigator.pop(context));
                })));
    if (mounted && selected != null) setState(() => _parent = selected);
  }

  Future<void> _pickIcon() async {
    if (_picking || _busy) return;
    setState(() => _picking = true);
    final l = AppLocalizations.of(context);
    try {
      final file = await ref
          .read(categoryIconPickerProvider)
          .pick(context, ref.read(primaryColorProvider));
      if (file == null || !mounted) return;
      await ref.read(categoryIconServiceProvider).validateImage(file);
      if (!mounted) return;
      setState(() {
        _customPath = file.path;
        _newImage = true;
        _iconSource = BeeCategoryIconSource.custom;
        _resolvePreview();
      });
    } catch (e, s) {
      logger.error('CategoryEditPage', '选择自定义分类图标失败', e, s);
      if (mounted) await _message(l.categoryCustomIconError, '$e');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _saveCategory() async {
    if (_busy || _picking || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final l = AppLocalizations.of(context);
    if (_isSubCategory && _parent == null) {
      await _message(l.categoryParentRequiredTitle, l.categoryParentRequired);
      return;
    }
    if (_iconSource == BeeCategoryIconSource.custom && _customPath == null) {
      await _message(l.categorySaveError, l.categoryCustomIconRequired);
      return;
    }
    // Guard before the first await, including the final uniqueness check.
    setState(() => _busy = true);
    final repo = ref.read(repositoryProvider),
        database = ref.read(databaseProvider);
    final service = ref.read(categoryIconServiceProvider);
    final name = _nameController.text.trim();
    try {
      if (await repo.isCategoryNameDuplicate(
          name: name, kind: widget.kind, excludeId: widget.category?.id)) {
        if (mounted) {
          setState(() => _duplicate = true);
          await _message(l.categorySaveError, l.categoryNameDuplicate);
        }
        return;
      }
      if (!mounted) return;
      final library = categoryLibrary(ref);
      final target = _isSubCategory ? _parent : null;
      final moving = isEditing && widget.category!.parentId != target?.id;
      final approved = moving
          ? await confirmCategoryMove(
              context, library, widget.category!, target)
          : null;
      if (!mounted || (moving && approved == null)) return;
      final savedId = await database.transaction(() async {
        if (isEditing &&
            !CategoryLibrary.same(
                await repo.getCategoryById(widget.category!.id),
                widget.category!)) {
          throw const CategoryChanged();
        }
        if (moving) {
          await library.move(widget.category!, target, approved!);
        } else if (target != null) {
          await library.checkParent(target, widget.kind);
        }
        final id = widget.category?.id ??
            (_isSubCategory
                ? await repo.createSubCategory(
                    parentId: _parent!.id,
                    sortOrder: CategoryLibrary.nextOrder(
                        await repo.getSubCategories(_parent!.id)),
                    name: name,
                    kind: widget.kind,
                    icon: _icon)
                : await repo.createCategory(
                    name: name,
                    kind: widget.kind,
                    icon: _icon,
                    sortOrder: CategoryLibrary.nextOrder(
                        await repo.getTopLevelCategories(widget.kind))));
        if (_iconSource == BeeCategoryIconSource.custom && _newImage) {
          // Promotion may remove the temporary crop; retain its saved path for a
          // retry if a later database operation rolls back. Never remove old or
          // shared cached icons here; storage GC handles unreferenced files.
          _customPath = await service.saveCustomIcon(File(_customPath!), id);
          _newImage = false;
          _resolvePreview();
        }
        if (isEditing) {
          await repo.updateCategory(id, name: name, icon: _icon);
        }
        await repo.updateCategoryIcon(id,
            iconType: _iconSource == BeeCategoryIconSource.custom
                ? 'custom'
                : 'material',
            icon: _icon,
            customIconPath: _iconSource == BeeCategoryIconSource.custom
                ? _customPath
                : null);
        return id;
      });
      if (!mounted) return;
      _refresh();
      if (!isEditing) widget.onCreated?.call(savedId);
      showBeeToast(context,
          isEditing ? l.categoryUpdated(name) : l.categoryCreated(name),
          tone: BeeTone.success);
      Navigator.pop(context, true);
    } catch (e, s) {
      logger.error('CategoryEditPage', '保存分类失败', e, s);
      if (mounted) {
        await _message(l.categorySaveError,
            e is CategoryChanged ? l.categoryQuickChanged : '$e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _refresh() {
    refreshCategoryLibrary(ref);
    if (widget.kind == 'transfer') ref.invalidate(transferCategoryProvider);
  }

  Future<void> _deleteCategory() async {
    if (!isEditing || _busy || _picking) return;
    setState(() => _busy = true);
    final l = AppLocalizations.of(context), library = categoryLibrary(ref);
    final c = widget.category!;
    try {
      final state = await library.snapshot();
      if (!mounted) return;
      if (!CategoryLibrary.same(state.byId[c.id], c)) {
        throw const CategoryChanged();
      }
      final family = state.family(c.id);
      final count =
          family.fold<int>(0, (n, row) => n + (state.counts[row.id] ?? 0));
      if (state.protectedIds.contains(c.id)) {
        final reasons = [
          if (count > 0) l.categoryCannotDeleteMessage(count),
          for (final row in family)
            if (state.budgets.contains(row.id) ||
                state.rules.contains(row.id) ||
                state.drafts.contains(row.id))
              [
                categoryPath(row, state.byId, l),
                if (state.budgets.contains(row.id)) l.budgetTitle,
                if (state.rules.contains(row.id)) l.recurringTransactionTitle,
                if (state.drafts.contains(row.id)) l.categoryPendingDraft
              ].join(' · ')
        ];
        await _message(l.categoryCannotDelete,
            reasons.isEmpty ? l.categoryCannotDelete : reasons.join('\n'));
        return;
      }
      final confirmed = await showBeeConfirm(context,
          title: l.categoryDeleteConfirmTitle,
          message: [
            l.categoryDeleteConfirmMessage(categoryPath(c, state.byId, l)),
            for (final child in family)
              if (child.id != c.id) categoryPath(child, state.byId, l)
          ].join('\n'),
          confirmLabel: l.commonDelete,
          cancelLabel: l.commonCancel,
          danger: true);
      if (!confirmed || !mounted) return;
      await library.remove(family);
      if (!mounted) return;
      _refresh();
      showBeeToast(context, l.categoryDeleted(widget.category!.name),
          tone: BeeTone.success);
      Navigator.pop(context, true);
    } catch (e, s) {
      logger.error('CategoryEditPage', '删除分类失败', e, s);
      if (mounted) {
        await _message(l.categoryDeleteError,
            e is CategoryChanged ? l.categoryQuickChanged : '$e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
