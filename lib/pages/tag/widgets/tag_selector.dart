import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/database_providers.dart';
import '../../../providers/tag_providers.dart';
import '../tag_edit_page.dart';
import '../manage/bindings/tag_session.dart';

/// Real ledger resources, LRU ordering, creation permissions and draft binding.
class TagSelector extends ConsumerStatefulWidget {
  const TagSelector(
      {super.key,
      this.ledgerId,
      this.allowed,
      this.allowCreate = true,
      this.selectedTagIds = const [],
      this.onConfirm});
  final int? ledgerId;
  final Set<int>? allowed;
  final bool allowCreate;
  final List<int> selectedTagIds;
  final ValueChanged<List<int>>? onConfirm;
  static Future<List<int>?> show(BuildContext context,
          {int? ledgerId,
          Set<int>? allowed,
          bool allowCreate = true,
          List<int> selectedTagIds = const []}) =>
      showModalBottomSheet<List<int>>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: BeeCardTheme.of(context).overlay,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
          builder: (_) => TagSelector(
              ledgerId: ledgerId,
              allowed: allowed,
              allowCreate: allowCreate,
              selectedTagIds: selectedTagIds));
  @override
  ConsumerState<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends ConsumerState<TagSelector> {
  late Set<int> _selectedIds = {...widget.selectedTagIds};
  int? _loadedLedgerId;
  int _created = 0;
  Color _color(Tag tag) {
    final hex = tag.color?.replaceFirst('#', '');
    final parsed = hex == null
        ? null
        : int.tryParse(hex.length == 6 ? 'ff$hex' : hex, radix: 16);
    return parsed == null
        ? Theme.of(context).colorScheme.primary
        : Color(parsed);
  }

  BeeTagData _model(Tag tag) => BeeTagData('${tag.id}', tag.name, _color(tag));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final int ledgerId =
        widget.ledgerId ?? ref.watch<int>(currentLedgerIdProvider);
    ref.listen<int>(currentLedgerIdProvider, (prev, next) {
      if (prev != next) {
        _loadedLedgerId = null;
      }
    });
    final rawAll = widget.ledgerId == null
        ? ref.watch(tagsForCurrentLedgerProvider)
        : ref.watch(tagsForLedgerProvider(ledgerId));
    final rawRecent = widget.ledgerId == null
        ? ref.watch(recentTagsForCurrentLedgerProvider)
        : ref.watch(recentTagsForLedgerProvider(ledgerId));
    if (!rawAll.isLoading && rawAll.asData != null) {
      _loadedLedgerId = ledgerId;
    }
    // Same-ledger refresh keeps the visible tag list without flashing a spinner.
    // Across a ledger switch (including opening mid-reload), fail closed with
    // unwrapPrevious so personal tags never leak into a shared Editor ledger.
    final sameLedgerLoaded = _loadedLedgerId == ledgerId;
    final all = sameLedgerLoaded ? rawAll : rawAll.unwrapPrevious();
    final recent = sameLedgerLoaded ? rawRecent : rawRecent.unwrapPrevious();
    final owner = widget.ledgerId == null
        ? ref.watch(canCreateTagForCurrentLedgerProvider)
        : ref.watch(tagCreationAllowedProvider(ledgerId)).valueOrNull == true;
    final canCreate = widget.allowCreate && owner;
    final prefs = ref.watch(tagPreferencesProvider).valueOrNull;
    final options = (all.valueOrNull ?? const <Tag>[])
        .where((t) => widget.allowed?.contains(t.id) ?? true)
        .toList();
    final visible = all.valueOrNull?.map((tag) => tag.id).toSet();
    Widget? placeholder;
    if (all.isLoading && !all.hasValue) {
      placeholder = const Center(
          child: Padding(
              padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
    } else if (all.hasError) {
      placeholder = BeeStatus(
          label: l10n.commonError,
          tone: BeeTone.error,
          action: BeeButton(
              label: l10n.v4RecordingRetry,
              onPressed: () =>
                  ref.invalidate(tagsForLedgerProvider(ledgerId))));
    }
    return ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height *
                (MediaQuery.viewInsetsOf(context).bottom > 0 ? .9 : .75)),
        child: BeeSheet(
            title: l10n.tagSelectTitle,
            child: BeeTagPicker(
              key: ValueKey(_created),
              compact: MediaQuery.sizeOf(context).height -
                      MediaQuery.viewInsetsOf(context).bottom <
                  500,
              tags: options.map(_model).toList(),
              pinned: {
                for (final t in options)
                  if (prefs?.pins.contains(t.syncId) == true) '${t.id}'
              },
              pinnedLabel: l10n.tagPinned,
              clearSearchLabel: l10n.tagClearSearch,
              recent: (recent.valueOrNull ?? <Tag>[])
                  .where((tag) => visible?.contains(tag.id) == true)
                  .map(_model)
                  .toList(),
              recentLabel: l10n.tagSelectRecentlyUsed,
              allLabel: l10n.tagSelectAllTags,
              initial: widget.selectedTagIds.map((id) => '$id').toSet(),
              selection: _selectedIds.map((id) => '$id').toSet(),
              onSelectionChanged: (ids) =>
                  setState(() => _selectedIds = ids.map(int.parse).toSet()),
              searchLabel: l10n.commonSearch,
              selectionLabel: l10n.tagSelectHint,
              clearLabel: l10n.v4ClearSelection,
              confirmLabel: l10n.commonConfirm,
              countLabel: l10n.searchSelectedCount,
              emptyLabel: l10n.tagManageEmpty,
              placeholder: placeholder,
              confirmEnabled: visible != null,
              onConfirm: (ids) {
                // Preserve unresolved Owner synthetic IDs; remove old personal IDs
                // that the shared Editor cannot see. The same rule applies after clear.
                final selected = ids
                    .map(int.parse)
                    .where((id) => canCreate || id < 0 || visible!.contains(id))
                    .toList();
                widget.onConfirm?.call(selected);
                Navigator.of(context).pop(selected);
              },
              onCreate: canCreate ? _createNewTag : null,
              createLabel: l10n.tagSelectCreateNew,
              footer: owner
                  ? null
                  : Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(l10n.tagSelectOwnerManaged,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor))),
            )));
  }

  Future<void> _createNewTag(String query) async {
    final tag = await Navigator.push<Tag>(context,
        MaterialPageRoute(builder: (_) => TagEditPage(initialName: query)));
    if (!mounted) return;
    if (tag != null)
      setState(() {
        _selectedIds.add(tag.id);
        _created++;
      });
    ref.read(tagListRefreshProvider.notifier).state++;
  }
}
