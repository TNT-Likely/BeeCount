part of '../../category_manage_page.dart';

class _CategorySortHint extends ConsumerWidget {
  const _CategorySortHint({required this.padding});
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mode = switch (ref.watch(recordingCategorySortProvider).valueOrNull) {
      RecordingCategorySort.count => l.v4RecordingCategorySortCount,
      RecordingCategorySort.recent => l.v4RecordingCategorySortRecent,
      _ => null,
    };
    if (mode == null) return const SizedBox.shrink();
    return Padding(
        padding: padding,
        child: Text(l.categorySortHint(mode),
            style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant)));
  }
}

class _CategoryOrderSheet extends StatefulWidget {
  const _CategoryOrderSheet({required this.entries, required this.onSave});
  final List<db.Category> entries;
  final Future<void> Function(List<db.Category>) onSave;

  @override
  State<_CategoryOrderSheet> createState() => _CategoryOrderSheetState();
}

class _CategoryOrderSheetState extends State<_CategoryOrderSheet> {
  late final _ordered = widget.entries.toList();
  bool _saving = false, _failed = false, _stale = false;

  void _reorder(int from, int to) {
    if (_saving || _stale) return;
    if (to > from) to--;
    if (from == to) return;
    setState(() => _ordered.insert(to, _ordered.removeAt(from)));
  }

  Future<void> _save() async {
    if (_saving || _stale) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.onSave(List.unmodifiable(_ordered));
      if (mounted && ModalRoute.of(context)!.isCurrent) {
        Navigator.pop(context);
      }
    } catch (error, stack) {
      logger.error('CategoryManage', '保存子分类顺序失败', error, stack);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _stale = error is CategoryChanged;
        _failed = !_stale;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
        canPop: !_saving,
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _CategorySortHint(padding: EdgeInsets.only(bottom: 8)),
              Flexible(
                  child: AbsorbPointer(
                      absorbing: _saving || _stale,
                      child: BeeCategoryOrderList(
                          items: [
                            for (final c in _ordered)
                              BeeManagedCategory(
                                  id: '${c.id}',
                                  name: CategoryUtils.getDisplayName(
                                      c.name, context, kind: c.kind),
                                  icon: RecordingCategoryIcon(
                                      category: c,
                                      size: 18,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface),
                                  detail: '')
                          ],
                          reorderLabel: l.categoryDetailSortTitle,
                          upLabel: l.categorySortUp,
                          downLabel: l.categorySortDown,
                          onReorder: _reorder))),
              const SizedBox(height: 12),
              if (_failed || _stale)
                Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                        liveRegion: true,
                        child: Text(
                            _stale
                                ? l.categoryQuickChanged
                                : l.categoryOrderSaveError,
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.error)))),
              BeeButton(
                  label: _failed ? l.categoryOrderRetry : l.commonSave,
                  loading: _saving,
                  onPressed: _stale ? null : _save),
            ]));
  }
}
