part of '../../category_manage_page.dart';

mixin _CategoryManagementActions on ConsumerState<CategoryManagePage> {
  TabController get _tabController;
  bool _sorting = false, _searching = false;
  String _query = '';

  void _addCategory({String? kind}) async {
    final categoryKind =
        kind ?? (_tabController.index == 0 ? 'expense' : 'income');
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryEditPage(kind: categoryKind),
      ),
    );
    // 无需手动刷新，Repository 层会自动处理
  }

  /// 构建美化的更多菜单
  Widget _buildMoreMenu(
          BuildContext context, AppLocalizations l10n, Color primaryColor,
          {bool guide = false}) =>
      guide
          ? BeeMenuRow(
              title: l10n.v4CategoryToolsTitle,
              subtitle: l10n.v4CategoryToolsHint,
              leading: const BeeLineIcon('Settings2', size: 21),
              onTap: _showCategoryTools)
          : BeeIconButton(
              label: l10n.commonMore,
              icon: const BeeLineIcon('Settings2', size: 21),
              onPressed: _showCategoryTools);

  Future<void> _showCategoryTools() async {
    final l = AppLocalizations.of(context);
    final choice = await showBeeDialog<String>(context,
        title: l.v4CategoryToolsTitle,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.categoryReorderTip,
              style:
                  TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          const SizedBox(height: 12),
          BeeActionMenu(actions: [
            BeeAction(
                id: 'share',
                label: l.categoryShare,
                icon: const BeeLineIcon('Share2')),
            BeeAction(
                id: 'sort',
                label: l.categoryDetailSortTitle,
                icon: const BeeLineIcon('ArrowUpDown')),
            BeeAction(
                id: 'import',
                label: l.categoryImport,
                icon: const BeeLineIcon('Download')),
            BeeAction(
                id: 'generate_default',
                label: l.categoryGenerateDefault,
                icon: const BeeLineIcon('Sparkles')),
            BeeAction(
                id: 'clear_unused',
                label: l.categoryClearUnused,
                icon: const BeeLineIcon('Trash2'),
                danger: true),
          ], onSelected: (id) => Navigator.pop(context, id)),
        ]));
    if (!mounted) return;
    switch (choice) {
      case 'share':
        await _shareCategories();
        break;
      case 'sort':
        setState(() {
          _sorting = true;
          _searching = false;
          _query = '';
        });
        break;
      case 'import':
        await _importCategories();
        break;
      case 'generate_default':
        await _generateDefaultCategories();
        break;
      case 'clear_unused':
        await _clearUnusedCategories();
        break;
    }
  }

  Future<void> _generateDefaultCategories() async {
    final l10n = AppLocalizations.of(context);
    final kind = _tabController.index == 0 ? 'expense' : 'income';
    final kindName =
        kind == 'expense' ? l10n.categoryExpense : l10n.categoryIncome;
    final useHierarchical = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var selectedMode = false;
        return StatefulBuilder(
          builder: (context, setDialogState) => BeeDialog(
            title: Text('${l10n.categoryGenerateDefault} · $kindName'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BeeRadioTile<bool>(
                  value: false,
                  groupValue: selectedMode,
                  label: l10n.categoryGenerateDefaultFlat,
                  onChanged: (value) =>
                      setDialogState(() => selectedMode = value),
                ),
                BeeRadioTile<bool>(
                  value: true,
                  groupValue: selectedMode,
                  label: l10n.categoryGenerateDefaultHierarchical,
                  onChanged: (value) =>
                      setDialogState(() => selectedMode = value),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.categoryGenerateDefaultHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            actions: [
              BeeButton(
                  label: l10n.commonCancel,
                  kind: BeeButtonKind.secondary,
                  onPressed: () => Navigator.pop(dialogContext)),
              BeeButton(
                  label: l10n.commonConfirm,
                  onPressed: () => Navigator.pop(dialogContext, selectedMode)),
            ],
          ),
        );
      },
    );
    if (useHierarchical == null || !mounted) return;

    try {
      final library = categoryLibrary(ref);
      final plan = SeedService.planDefaults(
          await library.repo.getAllCategories(), l10n, kind, useHierarchical);
      if (!mounted) return;
      if (plan.entries.isEmpty) {
        showBeeToast(context, l10n.categoryGenerateDefaultNoChanges);
        return;
      }
      final approved = await _preview([
        for (final e in plan.entries)
          [if (e.parent != null) e.parent!, e.name].join(' › ')
      ], plan.skipped);
      if (!approved || !mounted) return;
      final createdCount =
          await library.db.transaction(() => SeedService.addDefaultCategories(
                repository: library.repo,
                approved: plan,
                l10n: l10n,
                kind: kind,
                hierarchical: useHierarchical,
              ));
      if (!mounted) return;
      if (createdCount == 0) {
        showBeeToast(context, l10n.categoryGenerateDefaultNoChanges);
        return;
      }

      refreshCategoryLibrary(ref);
      showBeeToast(context, l10n.categoryGenerateDefaultSuccess(createdCount),
          tone: BeeTone.success);
    } catch (e) {
      logger.error('CategoryManage', '生成默认分类失败: $e');
      if (!mounted) return;
      showBeeToast(context, l10n.categoryGenerateDefaultFailed,
          tone: BeeTone.error);
    }
  }

  /// 分享分类
  Future<void> _shareCategories() async {
    final l10n = AppLocalizations.of(context);

    // 选择分享范围
    final scope = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (context) => BeeDialog(
        title: Text(l10n.categoryShareScopeTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BeeMenuRow(
              leading: const BeeLineIcon('ListFilter'),
              title: _tabController.index == 0
                  ? l10n.categoryShareScopeExpense
                  : l10n.categoryShareScopeIncome,
              onTap: () => Navigator.pop(context, 'current'),
            ),
            BeeMenuRow(
              leading: const BeeLineIcon('Layers'),
              title: l10n.categoryShareScopeAll,
              onTap: () => Navigator.pop(context, 'all'),
            ),
          ],
        ),
        actions: [
          BeeButton(
              label: l10n.commonCancel,
              kind: BeeButtonKind.secondary,
              onPressed: () => Navigator.pop(context)),
        ],
      ),
    );

    if (scope == null || !mounted) return;

    try {
      final repo = ref.read(repositoryProvider);

      // 确定过滤类型
      String? filterKind;
      if (scope == 'current') {
        filterKind = _tabController.index == 0 ? 'expense' : 'income';
      }

      // 生成文件名
      final timestamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .split('.')
          .first;
      final fileName = 'beecount_categories_$timestamp.zip';

      String outputPath;
      if (Platform.isAndroid) {
        final downloadPath = '/storage/emulated/0/Download/BeeCount';
        final dir = Directory(downloadPath);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
        outputPath = '$downloadPath/$fileName';
      } else {
        final tempDir = await getTemporaryDirectory();
        outputPath = '${tempDir.path}/$fileName';
      }

      // 导出分类包
      await CategoryPackageService.exportPackage(
        repository: repo,
        outputPath: outputPath,
        filterKind: filterKind,
      );

      if (!mounted) return;

      if (Platform.isAndroid) {
        showBeeToast(
            context,
            l10n.categoryShareSuccess(
                outputPath.replaceAll('/storage/emulated/0/', '')),
            tone: BeeTone.success);
      } else {
        await SharePlus.instance.share(ShareParams(
          files: [XFile(outputPath)],
          subject: l10n.categoryShareSubject,
          sharePositionOrigin: resolveSharePositionOrigin(context),
        ));
      }
    } catch (e) {
      logger.error('CategoryManage', '分享分类失败: $e');
      if (!mounted) return;
      showBeeToast(context, l10n.categoryShareFailed, tone: BeeTone.error);
    }
  }

  /// 导入分类
  Future<void> _importCategories() async {
    final l10n = AppLocalizations.of(context);

    try {
      // 选择文件
      FilePickerResult? result;
      try {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['zip'],
        );
      } catch (e) {
        result = await FilePicker.platform.pickFiles(type: FileType.any);
      }

      if (result == null || result.files.isEmpty || !mounted) return;

      final filePath = result.files.first.path;
      if (filePath == null) {
        showBeeToast(context, l10n.configImportNoFilePath);
        return;
      }

      // 验证文件扩展名
      final fileName = filePath.toLowerCase();
      if (!fileName.endsWith('.zip')) {
        showBeeToast(context, l10n.categoryImportInvalidFile,
            tone: BeeTone.error);
        return;
      }

      if (!mounted) return;

      // 选择导入模式
      final mode = await showDialog<String>(
        context: context,
        builder: (context) => BeeDialog(
          title: Text(l10n.categoryImportModeTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BeeMenuRow(
                leading: const BeeLineIcon('GitMerge'),
                title: l10n.categoryImportModeMerge,
                subtitle: l10n.categoryImportModeMergeDesc,
                onTap: () => Navigator.pop(context, 'merge'),
              ),
              BeeMenuRow(
                leading: const BeeLineIcon('RefreshCw'),
                title: l10n.categoryImportModeOverwrite,
                subtitle: l10n.categoryImportModeOverwriteDesc,
                onTap: () => Navigator.pop(context, 'overwrite'),
              ),
            ],
          ),
          actions: [
            BeeButton(
                label: l10n.commonCancel,
                kind: BeeButtonKind.secondary,
                onPressed: () => Navigator.pop(context)),
          ],
        ),
      );

      if (mode == null || !mounted) return;

      final plan = await CategoryPackageService.prepareImport(
          filePath: filePath,
          library: categoryLibrary(ref),
          overwrite: mode == 'overwrite');
      if (!mounted) return;
      final approved = await _preview(plan.additions(l10n), plan.retained(l10n),
          removed: plan.deletions(l10n));
      if (!approved || !mounted) return;
      final importResult = await plan.apply();
      if (!mounted) return;
      showBeeToast(
          context,
          l10n.categoryImportSuccessDetail(
            importResult.imported,
            importResult.skipped,
            importResult.iconsImported,
          ),
          tone: BeeTone.success);
      refreshCategoryLibrary(ref);
    } catch (e) {
      logger.error('CategoryManage', '导入分类失败: $e');
      if (!mounted) return;
      showBeeToast(context, l10n.categoryImportFailed, tone: BeeTone.error);
    }
  }

  Future<bool> _preview(List<String> added, List<String> skipped,
      {List<String> removed = const []}) async {
    final l = AppLocalizations.of(context);
    return await showBeeDialog<bool>(context,
            title: l.categoryImportPreview,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final section in [
                (l.categoryPreviewAdd, added),
                (l.categoryPreviewSkip, skipped),
                (l.categoryClearUnusedListTitle, removed)
              ])
                if (section.$2.isNotEmpty) ...[
                  Text('${section.$1} · ${section.$2.length}',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: section.$2 == removed
                              ? Theme.of(context).colorScheme.error
                              : null)),
                  const SizedBox(height: 6),
                  Text(section.$2.join('、')),
                  const SizedBox(height: 12),
                ]
            ]),
            actions: [
              BeeButton(
                  label: l.commonCancel,
                  kind: BeeButtonKind.secondary,
                  onPressed: () => Navigator.pop(context)),
              BeeButton(
                  label: l.commonConfirm,
                  kind: removed.isNotEmpty
                      ? BeeButtonKind.danger
                      : BeeButtonKind.primary,
                  onPressed: () => Navigator.pop(context, true))
            ]) ??
        false;
  }

  Future<void> _clearUnusedCategories() async {
    final l = AppLocalizations.of(context), library = categoryLibrary(ref);
    final kind = _tabController.index == 0 ? 'expense' : 'income';
    try {
      final state = await library.snapshot();
      if (!mounted) return;
      final choices = state.all
          .where((c) => c.kind == kind && !state.protectedIds.contains(c.id))
          .toList();
      final protected = state.all
          .where((c) =>
              c.kind == kind &&
              (state.rules.contains(c.id) ||
                  state.budgets.contains(c.id) ||
                  state.drafts.contains(c.id)))
          .toList();
      if (choices.isEmpty && protected.isEmpty) {
        showBeeToast(context, l.categoryClearUnusedEmpty);
        return;
      }
      final selected = <int>{};
      final approved = await showDialog<bool>(
          context: context,
          builder: (ctx) => StatefulBuilder(
              builder: (ctx, change) => BeeDialog(
                      title: Text(l.categoryClearUnusedTitle),
                      content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${kind == 'expense' ? l.categoryExpense : l.categoryIncome} · ${l.categoryClearScope}'),
                            const SizedBox(height: 8),
                            for (final c in choices)
                              CheckboxListTile(
                                  key: ValueKey('category-clean-${c.id}'),
                                  contentPadding: EdgeInsets.zero,
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  dense: true,
                                  title: Text(categoryPath(c, state.byId, l)),
                                  value: selected.contains(c.id),
                                  onChanged: (v) => change(() {
                                        final family =
                                            state.family(c.id).map((c) => c.id);
                                        if (v == true) {
                                          selected.addAll(family);
                                        } else {
                                          selected.removeAll(family);
                                          selected.remove(c.parentId);
                                        }
                                      })),
                            if (protected.isNotEmpty) ...[
                              Text(l.categoryProtected,
                                  style: Theme.of(ctx).textTheme.bodySmall),
                              Text(protected
                                  .map((c) => categoryPath(c, state.byId, l))
                                  .join('、'))
                            ],
                          ]),
                      actions: [
                        BeeButton(
                            label: l.commonCancel,
                            kind: BeeButtonKind.secondary,
                            onPressed: () => Navigator.pop(ctx)),
                        BeeButton(
                            label: selected.isEmpty
                                ? l.commonDelete
                                : '${l.commonDelete} (${selected.length})',
                            kind: BeeButtonKind.danger,
                            onPressed: selected.isEmpty
                                ? null
                                : () => Navigator.pop(ctx, true))
                      ])));
      if (approved != true || !mounted) return;
      final rows = choices.where((c) => selected.contains(c.id)).toList();
      await library.remove(rows);
      if (!mounted) return;
      refreshCategoryLibrary(ref);
      showBeeToast(context, l.categoryClearUnusedSuccess(rows.length),
          tone: BeeTone.success);
    } catch (e, s) {
      logger.error('CategoryManage', '清理分类失败', e, s);
      if (mounted) {
        showBeeToast(
            context,
            e is CategoryChanged
                ? l.categoryQuickChanged
                : l.categoryClearUnusedFailed,
            tone: BeeTone.error);
      }
    }
  }

  /// 构建转账图标设置区域
  Future<db.Category>? _transferCategoryFuture;

  Widget _buildTransferIconSetting(
          BuildContext context, AppLocalizations l10n, Color primaryColor) =>
      FutureBuilder<db.Category>(
          future: _transferCategoryFuture ??=
              ref.read(repositoryProvider).getTransferCategory(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const SizedBox.shrink();
            final category = snapshot.requireData;
            return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: BeeSurface(
                    padding: EdgeInsets.zero,
                    child: BeeMenuRow(
                        title: l10n.transferIconSettings,
                        subtitle: l10n.transferIconSettingsDesc,
                        leading: RecordingCategoryIcon(
                            category: category,
                            size: 22,
                            color: Theme.of(context).colorScheme.onSurface),
                        onTap: () async {
                          await Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => CategoryEditPage(
                                  category: category, kind: 'transfer')));
                          if (mounted) {
                            setState(() => _transferCategoryFuture = ref
                                .read(repositoryProvider)
                                .getTransferCategory());
                          }
                        })));
          });
}
