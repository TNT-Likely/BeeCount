import 'dart:async';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart'
    show CloudStorageException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/db.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../cloud/sync/tag_library_sync.dart';
import 'manage/bindings/tag_session.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import 'detail/bindings/tag_detail.dart' show tagDetailColor;
import 'manage/bindings/tag_library_data.dart';
import 'manage/bindings/tag_library_files.dart';
import '../../services/billing/post_processor.dart';
import '../../services/export/config_export_service.dart';
import '../../services/system/logger_service.dart';
import 'tag_detail_page.dart';
import 'tag_edit_page.dart';

part 'manage/bindings/tag_library_actions.dart';
part 'manage/widgets/tag_library_list.dart';
part 'manage/widgets/tag_library_sheets.dart';

class TagManagePage extends ConsumerStatefulWidget {
  const TagManagePage({super.key, this.files = const TagLibraryFiles()});
  final TagLibraryFiles files;
  @override
  ConsumerState<TagManagePage> createState() => _TagManagePageState();
}

class _TagManagePageState extends ConsumerState<TagManagePage>
    with _TagLibraryActions {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  int? _highlight;
  bool _arranging = false;
  String _sort = 'custom', _filter = 'all';
  void _changeView({String? filter, String? sort}) {
    setState(() {
      _highlight = null;
      _sort = sort ?? _sort;
      _filter = filter ?? _filter;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Tag? tag) async {
    if (tag != null) {
      await Navigator.push(
          context,
          MaterialPageRoute<void>(
              builder: (_) => TagDetailPage(
                  tagId: tag.id, tagName: tag.name, allLedgers: true)));
      return;
    }
    final result = await Navigator.push<Tag>(
        context,
        MaterialPageRoute(
            builder: (_) => TagEditPage(initialName: _search.text)));
    if (!mounted || result == null) return;
    setState(() {
      _search.clear();
      _highlight = result.id;
      _filter = 'all';
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _rowMenu(Tag tag, bool pinned, bool canMerge) async {
    final l = AppLocalizations.of(context);
    final action = await _librarySheet(context, _sheetName(tag.name), [
      _action('pin', pinned ? l.tagUnpin : l.tagPin, 'Star'),
      _action('edit', l.tagEditTitle, 'PencilLine'),
      if (canMerge) _action('merge', l.tagMergeInto, 'GitMerge'),
      _action('delete', l.tagDeleteConfirmTitle, 'Trash2', danger: true),
    ]);
    if (mounted && action != null && !_busy) await _act(action, tag, pinned);
  }

  BeeMenuAction<String> _action(String value, String label, String icon,
          {bool danger = false}) =>
      BeeMenuAction(
          value: value,
          label: label,
          danger: danger,
          icon: BeeLineIcon(icon,
              size: 19,
              color: danger ? Theme.of(context).colorScheme.error : null));

  Future<void> _sortMenu() async {
    final l = AppLocalizations.of(context);
    final choice = await _librarySheet(
        context,
        l.tagSortTitle,
        [
          _action('custom', l.tagSortCustom, 'Layers'),
          _action('count', l.tagFrequent, 'ChartColumn'),
          _action('recent', l.tagRecent, 'Clock'),
          _action('name', l.tagSortName, 'List'),
          _action('arrange', l.tagAdjustOrder, 'ArrowUpDown'),
          _action('pins', l.tagManagePins, 'Star'),
        ],
        selected: _sort,
        hints: {
          'custom': l.tagSortCustomHint,
          'count': l.tagSortFrequentHint,
          'recent': l.tagSortRecentHint,
          'name': l.tagSortNameHint
        });
    if (!mounted || choice == null || _busy) return;
    switch (choice) {
      case 'pins':
        await _managePins();
      case 'arrange':
        _search.clear();
        _arranging = true;
        _changeView(sort: 'custom', filter: 'all');
      default:
        if (choice != _sort) _changeView(sort: choice);
    }
  }

  Future<void> _managePins() async {
    final l = AppLocalizations.of(context);
    await showBeeSheet<void>(context, title: l.tagManagePins,
        child: Consumer(builder: (sheet, ref, _) {
      final rows = ref.watch(tagsWithStatsProvider).valueOrNull ?? [];
      final prefs = ref.watch(tagPreferencesProvider).valueOrNull;
      return ListView.builder(
          shrinkWrap: true,
          itemCount: rows.length,
          itemBuilder: (_, i) {
            final tag = rows[i].tag;
            final pinned = prefs?.pins.contains(tag.syncId) == true;
            return _TagSelectionRow(tag, selected: pinned, onTap: () {
              if (mounted && prefs != null) _act('pin', tag, pinned);
            });
          });
    }),
        footer: Builder(
            builder: (sheet) => BeeButton(
                label: l.commonFinish, onPressed: () => Navigator.pop(sheet))));
  }

  Widget _tools(AppLocalizations l, {bool guide = false}) {
    Future<void> show() async {
      final action = await _librarySheet(context, l.v4TagToolsTitle, [
        if (!guide) _action('sort', l.tagSortAndPin, 'ArrowUpDown'),
        _action('share', l.tagShare, 'Share2'),
        _action('import', l.tagImport, 'Download'),
        _action('generate', l.tagManageGenerateDefault, 'Sparkles'),
        _action('clear', l.tagClearUnused, 'Trash2', danger: true)
      ]);
      if (!mounted || action == null || _busy) return;
      switch (action) {
        case 'sort':
          await _sortMenu();
        case 'share':
          await _share();
        case 'generate':
          await _generate();
        case 'import':
          await _import();
        case 'clear':
          await _clear();
      }
    }

    return guide
        ? BeeMenuRow(
            title: l.v4TagToolsTitle,
            subtitle: l.v4TagToolsHint,
            leading: const BeeLineIcon('Settings2'),
            onTap: _busy ? null : show)
        : BeeIconButton(
            label: l.commonMore,
            icon: const BeeLineIcon('Ellipsis'),
            onPressed: _busy ? null : show);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        tags = ref.watch(tagsWithStatsProvider);
    final prefs = ref.watch(tagPreferencesProvider).valueOrNull;
    final refresh = ref.watch(tagRefreshProvider);
    final recent =
        ref.watch(recentTagsForCurrentLedgerProvider).valueOrNull ?? <Tag>[];
    final cards = BeeCardTheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width <= 340;
    final inset = compact ? 12.0 : 17.0;
    final all = tags.valueOrNull ?? const <({Tag tag, int transactionCount})>[];
    bool pinned(Tag t) => prefs?.pins.contains(t.syncId) == true;
    int rules(Tag t) => prefs?.ruleCounts[t.syncId] ?? 0;
    bool unused(({Tag tag, int transactionCount}) r) =>
        r.transactionCount == 0 && rules(r.tag) == 0;
    final filters = {
      'all': (l.v4SearchAll, all.length),
      'pins': (l.tagPinned, all.where((r) => pinned(r.tag)).length),
      'rules': (l.tagRules, all.where((r) => rules(r.tag) > 0).length),
      'unused': (l.tagUnused, all.where(unused).length),
    };
    final sortLabel = switch (_sort) {
      'count' => l.tagFrequent,
      'recent' => l.tagRecent,
      'name' => l.tagSortName,
      _ => l.categoryDetailSortTitle
    };
    return V4PageScaffold(
        body: Column(children: [
      if (_arranging)
        BeePageHeader(title: l.tagAdjustOrder, actions: [
          BeeButton(
              label: l.commonFinish,
              kind: BeeButtonKind.quiet,
              onPressed: () => setState(() => _arranging = false))
        ])
      else
        BeePageHeader(
            title: l.tagManageTitle,
            onBack: () => Navigator.maybePop(context),
            actions: [
              BeeIconButton(
                  label: l.tagAddTitle,
                  icon: DecoratedBox(
                      decoration: BoxDecoration(
                          color: scheme.primary, shape: BoxShape.circle),
                      child: Padding(
                          padding: const EdgeInsets.all(5),
                          child: BeeLineIcon('Plus',
                              size: 19, color: scheme.onPrimary))),
                  onPressed: _busy ? null : () => _open(null)),
              _tools(l)
            ]),
      SizedBox(
          height: 2,
          child: _working
              ? BeeProgress.bar(semanticsLabel: l.tagManageTitle)
              : null),
      if (all.isNotEmpty && !_arranging) ...[
        Padding(
            padding: EdgeInsets.fromLTRB(inset, 1, inset, 5),
            child: Row(children: [
              Expanded(
                  child: BeeSearchField(
                      controller: _search,
                      fillColor: cards.surface,
                      hint: l.tagSearchHint,
                      clearLabel: l.tagClearSearch,
                      onChanged: (_) => _changeView())),
              const SizedBox(width: 9),
              _LibrarySortButton(
                  label: sortLabel, onPressed: _busy ? null : _sortMenu),
            ])),
        Align(
            alignment: AlignmentDirectional.centerStart,
            child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: inset),
                child: Row(children: [
                  for (final e in filters.entries) ...[
                    if (e.key != 'all') SizedBox(width: compact ? 5 : 7),
                    _LibraryFilter(
                        key: ValueKey('tag-filter-${e.key}'),
                        label: e.value.$1,
                        count: e.value.$2,
                        selected: _filter == e.key,
                        onTap: () => _changeView(filter: e.key)),
                  ],
                ]))),
      ],
      if (refresh.hasError)
        BeeButton(
            label: l.v4RecordingRetry,
            kind: BeeButtonKind.quiet,
            onPressed: () => ref.invalidate(tagRefreshProvider)),
      if (prefs != null && prefs.tasks.isNotEmpty)
        BeeButton(
            label: '${l.tagPending} · ${prefs.tasks.length}',
            kind: BeeButtonKind.quiet,
            onPressed: _busy ? null : () => _review(prefs)),
      Expanded(
          child: tags.when(
              skipLoadingOnReload: true,
              loading: () => Padding(
                  padding: EdgeInsets.symmetric(horizontal: inset),
                  child: BeeSkeleton(label: l.tagManageTitle)),
              error: (_, __) => Center(
                  child: BeeStatus(
                      label: l.commonError,
                      tone: BeeTone.error,
                      action: BeeButton(
                          label: l.v4RecordingRetry,
                          onPressed: () =>
                              ref.invalidate(tagsWithStatsProvider)))),
              data: (rows) {
                if (rows.isEmpty) {
                  return ListView(
                      padding: EdgeInsets.fromLTRB(17, 17, 17,
                          17 + MediaQuery.paddingOf(context).bottom),
                      children: [
                        BeeEmptyState(
                            title: l.tagManageEmpty,
                            message: l.tagManageEmptyHint,
                            action: BeeButton(
                                label: l.tagManageGenerateDefault,
                                onPressed: _busy ? null : _generate)),
                        _tools(l, guide: true)
                      ]);
                }
                final text = _search.text.trim().toLowerCase();
                final visible = rows
                    .where((r) =>
                        r.tag.name.toLowerCase().contains(text) &&
                        switch (_filter) {
                          'pins' => pinned(r.tag),
                          'rules' => rules(r.tag) > 0,
                          'unused' => unused(r),
                          _ => true
                        })
                    .toList();
                int rank(Tag t) {
                  final index = recent.indexWhere((v) => v.id == t.id);
                  return index < 0 ? recent.length : index;
                }

                visible.sort((a, b) {
                  if (a.tag.id == _highlight) return -1;
                  if (b.tag.id == _highlight) return 1;
                  final order = switch (_sort) {
                    'count' => b.transactionCount.compareTo(a.transactionCount),
                    'recent' => rank(a.tag).compareTo(rank(b.tag)),
                    'name' => a.tag.name.compareTo(b.tag.name),
                    _ => pinned(a.tag) == pinned(b.tag)
                        ? a.tag.sortOrder.compareTo(b.tag.sortOrder)
                        : pinned(a.tag)
                            ? -1
                            : 1
                  };
                  return order != 0 ? order : a.tag.id.compareTo(b.tag.id);
                });
                if (visible.isEmpty) {
                  return ListView(padding: EdgeInsets.all(inset), children: [
                    BeeEmptyState(
                        title: l.tagNoMatch,
                        action: text.isNotEmpty &&
                                !all.any(
                                    (r) => r.tag.name.toLowerCase() == text)
                            ? BeeButton(
                                label: l.tagAddTitle,
                                onPressed: () => _open(null))
                            : null)
                  ]);
                }
                final canSort = _sort == 'custom' &&
                    _filter == 'all' &&
                    text.isEmpty &&
                    !_busy;
                return ReorderableListView.builder(
                    key: const PageStorageKey('tag-management-list'),
                    scrollController: _scroll,
                    buildDefaultDragHandles: false,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(inset, 6, inset,
                        20 + MediaQuery.paddingOf(context).bottom),
                    itemCount: visible.length,
                    onReorder: (a, b) {
                      if (!canSort) return;
                      if (b > a) b--;
                      if (a == b ||
                          pinned(visible[a].tag) != pinned(visible[b].tag)) {
                        return;
                      }
                      visible.insert(b, visible.removeAt(a));
                      setState(() => _highlight = null);
                      _run(() async {
                        final session =
                            await ref.read(tagSessionProvider.future);
                        if (!mounted || session.scope.isEmpty) return;
                        final repo =
                            ref.read(repositoryProvider) as LocalRepository;
                        await repo.db.saveTagOrder(
                            session.scope, visible.map((e) => e.tag).toList(),
                            push: session.cloud != null);
                        if (context.mounted && session.cloud != null) {
                          ref.invalidate(tagRefreshProvider);
                          showBeeToast(context, l.tagPendingOrder);
                        }
                        if (mounted) {
                          _refresh();
                          _sync();
                        }
                      }, l.tagChanged);
                    },
                    itemBuilder: (_, index) {
                      final row = visible[index], tag = row.tag;
                      final item = _LibraryRow(
                          tag: BeeTagData('${tag.id}', tag.name,
                              tagDetailColor(tag.color, scheme.primary)),
                          first: index == 0,
                          last: index == visible.length - 1,
                          pinned: pinned(tag),
                          highlighted: tag.id == _highlight,
                          count: row.transactionCount,
                          ruleCount: rules(tag),
                          onOpen: () => _open(tag),
                          menu: _arranging
                              ? ReorderableDragStartListener(
                                  index: index,
                                  enabled: canSort,
                                  child: Semantics(
                                      label: l.tagAdjustOrder,
                                      child: const SizedBox.square(
                                          dimension: 44,
                                          child: Center(
                                              child: BeeLineIcon('GripVertical',
                                                  size: 19)))))
                              : BeeIconButton(
                                  icon: const BeeLineIcon('Ellipsis', size: 18),
                                  label: '${l.commonMore} ${tag.name}',
                                  onPressed: _busy
                                      ? null
                                      : () => _rowMenu(
                                          tag, pinned(tag), rows.length > 1)));
                      return ReorderableDelayedDragStartListener(
                          key: ValueKey('tag-${tag.id}'),
                          index: index,
                          enabled: canSort && !_arranging,
                          child: item);
                    });
              })),
    ]));
  }
}
