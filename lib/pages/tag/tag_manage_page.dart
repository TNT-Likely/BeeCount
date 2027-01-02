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
  String _sort = 'custom', _filter = 'all';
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

  Widget _tools(AppLocalizations l, {bool guide = false}) =>
      Builder(builder: (anchor) {
        Future<void> show() async {
          final box = anchor.findRenderObject()! as RenderBox;
          final action = await showBeeContextMenu<String>(context,
              anchor:
                  box.localToGlobal(Offset(box.size.width, box.size.height)),
              items: [
                BeeMenuAction(
                    value: 'share',
                    label: l.tagShare,
                    icon: const BeeLineIcon('Share2', size: 18)),
                BeeMenuAction(
                    value: 'generate',
                    label: l.tagManageGenerateDefault,
                    icon: const BeeLineIcon('Sparkles', size: 18)),
                BeeMenuAction(
                    value: 'import',
                    label: l.tagImport,
                    icon: const BeeLineIcon('Download', size: 18)),
                BeeMenuAction(
                    value: 'clear',
                    label: l.tagClearUnused,
                    icon: const BeeLineIcon('Trash2', size: 18),
                    danger: true)
              ]);
          if (!mounted || action == null || _busy) return;
          switch (action) {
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
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        tags = ref.watch(tagsWithStatsProvider);
    final prefs = ref.watch(tagPreferencesProvider).valueOrNull;
    final refresh = ref.watch(tagRefreshProvider);
    final recent =
        ref.watch(recentTagsForCurrentLedgerProvider).valueOrNull ?? <Tag>[];
    final sorts = {
      'custom': l.tagCustom,
      'count': l.tagFrequent,
      'recent': l.tagRecent,
      'name': l.tagNameLabel
    };
    return V4PageScaffold(
        body: Column(children: [
      BeePageHeader(
          title: l.tagManageTitle,
          leading: const BackButton(),
          actions: [
            BeeIconButton(
                label: l.tagAddTitle,
                icon: const BeeLineIcon('Plus'),
                onPressed: _busy ? null : () => _open(null)),
            _tools(l)
          ]),
      SizedBox(
          height: 2,
          child: _working ? const LinearProgressIndicator(minHeight: 2) : null),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Expanded(
                child: BeeSearchField(
                    controller: _search,
                    hint: l.commonSearch,
                    clearLabel: l.tagClearSearch,
                    onChanged: (_) => setState(() => _highlight = null))),
            PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                tooltip: sorts[_sort],
                initialValue: _sort,
                onSelected: (v) => setState(() {
                      _sort = v;
                      _highlight = null;
                    }),
                itemBuilder: (_) => [
                      for (final e in sorts.entries)
                        PopupMenuItem(value: e.key, child: Text(e.value))
                    ]),
          ])),
      SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final e in {
              'all': l.v4SearchAll,
              'pins': l.tagPinned,
              'rules': l.tagRules,
              'unused': l.tagUnused
            }.entries)
              Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                      showCheckmark: false,
                      label: Text(e.value),
                      selected: _filter == e.key,
                      onSelected: (_) => setState(() {
                            _filter = e.key;
                            _highlight = null;
                          })))
          ])),
      if (refresh.hasError)
        TextButton(
            onPressed: () => ref.invalidate(tagRefreshProvider),
            child: Text(l.v4RecordingRetry)),
      if (prefs != null && prefs.tasks.isNotEmpty)
        TextButton(
            onPressed: _busy ? null : () => _review(prefs),
            child: Text('${l.tagPending} · ${prefs.tasks.length}')),
      Expanded(
          child: tags.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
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
                bool pinned(Tag t) => prefs?.pins.contains(t.syncId) == true;
                int rules(Tag t) => prefs?.ruleCounts[t.syncId] ?? 0;
                final text = _search.text.trim().toLowerCase();
                final visible = rows
                    .where((r) =>
                        r.tag.name.toLowerCase().contains(text) &&
                        switch (_filter) {
                          'pins' => pinned(r.tag),
                          'rules' => rules(r.tag) > 0,
                          'unused' =>
                            r.transactionCount == 0 && rules(r.tag) == 0,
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
                if (visible.isEmpty)
                  return Center(child: BeeEmptyState(title: l.tagNoMatch));
                final canSort = _sort == 'custom' &&
                    _filter == 'all' &&
                    text.isEmpty &&
                    !_busy;
                return ReorderableListView.builder(
                    key: const PageStorageKey('tag-management-list'),
                    scrollController: _scroll,
                    buildDefaultDragHandles: false,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    itemCount: visible.length,
                    onReorder: (a, b) {
                      if (!canSort) return;
                      if (b > a) b--;
                      if (a == b ||
                          pinned(visible[a].tag) != pinned(visible[b].tag))
                        return;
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
                        if (mounted && session.cloud != null) {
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
                      final item = ListTile(
                          key: ValueKey(tag.id),
                          contentPadding: const EdgeInsets.only(left: 8),
                          selected: tag.id == _highlight,
                          selectedTileColor:
                              Theme.of(context).colorScheme.primaryContainer,
                          leading: pinned(tag)
                              ? Icon(Icons.star,
                                  color: Theme.of(context).colorScheme.primary)
                              : null,
                          title: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: BeeTag(
                                  tag: BeeTagData(
                                      '${tag.id}',
                                      tag.name,
                                      tagDetailColor(
                                          tag.color,
                                          Theme.of(context)
                                              .colorScheme
                                              .primary)),
                                  compact: true)),
                          subtitle: Text([
                            l.tagTransactionCount(row.transactionCount),
                            if (rules(tag) > 0) '${l.tagRules} ${rules(tag)}'
                          ].join(' · ')),
                          onTap: () => _open(tag),
                          trailing: PopupMenuButton<String>(
                              tooltip: '${l.commonMore} ${tag.name}',
                              enabled: !_busy,
                              onSelected: (action) =>
                                  _act(action, tag, pinned(tag)),
                              itemBuilder: (_) => [
                                    for (final e in {
                                      'pin':
                                          pinned(tag) ? l.tagUnpin : l.tagPin,
                                      'edit': l.commonEdit,
                                      if (rows.length > 1) 'merge': l.tagMerge,
                                      'delete': l.commonDelete
                                    }.entries)
                                      PopupMenuItem(
                                          value: e.key, child: Text(e.value))
                                  ]));
                      return ReorderableDelayedDragStartListener(
                          key: ValueKey('tag-${tag.id}'),
                          index: index,
                          enabled: canSort,
                          child: item);
                    });
              })),
    ]));
  }
}
