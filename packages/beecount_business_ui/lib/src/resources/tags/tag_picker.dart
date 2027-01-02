import 'package:flutter/material.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'tag.dart';
import '../../transactions/transaction_presentation.dart';

/// Draft selection stays local unless the host supplies a controlled selection.
/// The host provides recent ordering, permissions and resource loading states.
class BeeTagPicker extends StatefulWidget {
  const BeeTagPicker(
      {super.key,
      required this.tags,
      required this.initial,
      required this.searchLabel,
      required this.clearLabel,
      required this.confirmLabel,
      required this.countLabel,
      required this.emptyLabel,
      required this.onConfirm,
      this.onCreate,
      this.createLabel,
      this.selectionLabel,
      this.selection,
      this.onSelectionChanged,
      this.recent = const [],
      this.pinned = const {},
      this.pinnedLabel,
      this.clearSearchLabel,
      this.recentLabel,
      this.allLabel,
      this.placeholder,
      this.footer,
      this.confirmEnabled = true,
      this.disabledIds = const {},
      this.compact = false});
  final List<BeeTagData> tags, recent;
  final Set<String> initial;
  final Set<String> disabledIds, pinned;
  final String? pinnedLabel, clearSearchLabel;
  final Set<String>? selection;
  final String searchLabel, clearLabel, confirmLabel, emptyLabel;
  final String Function(int) countLabel;
  final ValueChanged<Set<String>> onConfirm;
  final ValueChanged<Set<String>>? onSelectionChanged;
  final ValueChanged<String>? onCreate;
  final String? createLabel, selectionLabel, recentLabel, allLabel;
  final Widget? placeholder, footer;
  final bool confirmEnabled, compact;
  @override
  State<BeeTagPicker> createState() => _BeeTagPickerState();
}

class _BeeTagPickerState extends State<BeeTagPicker> {
  late Set<String> _localSelection = {...(widget.selection ?? widget.initial)};
  Set<String> get selected => _localSelection;
  String query = '';
  final search = TextEditingController();
  bool expanded = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BeeTagPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selection != null) _localSelection = {...widget.selection!};
  }

  void _change(Set<String> next) {
    setState(() => _localSelection = next);
    widget.onSelectionChanged?.call(Set.unmodifiable(next));
  }

  Widget _group(List<BeeTagData> items, String? label) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (label != null && !widget.compact)
          Padding(
              padding: const EdgeInsets.only(top: 9, bottom: 10),
              child: Text(label,
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor))),
        Wrap(
            spacing: 6,
            runSpacing: 0,
            children: items
                .map((t) => BeeTag(
                    tag: t,
                    selected: selected.contains(t.id),
                    choice: true,
                    enabled: !widget.disabledIds.contains(t.id),
                    onTap: () {
                      final next = {...selected};
                      if (!next.remove(t.id)) next.add(t.id);
                      _change(next);
                    }))
                .toList()),
      ]);
  @override
  Widget build(BuildContext context) {
    final items = widget.tags
        .where(
            (t) => t.label.toLowerCase().contains(query.trim().toLowerCase()))
        .toList();
    final chosen = widget.tags.where((t) => selected.contains(t.id)).toList();
    final pinned = items.where((t) => widget.pinned.contains(t.id)).toList();
    final available = items.map((t) => t.id).toSet()..removeAll(widget.pinned);
    final recent = widget.recent.where((t) => available.remove(t.id)).toList();
    final others = items.where((t) => available.contains(t.id)).toList();
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BeeSearchField(
              hint: widget.searchLabel,
              controller: search,
              clearLabel: widget.clearSearchLabel ?? widget.searchLabel,
              onChanged: (v) => setState(() => query = v)),
          SizedBox(height: widget.compact ? 6 : 13),
          if (!widget.compact)
            Row(children: [
              if (widget.selectionLabel != null)
                Expanded(
                    child: Text(widget.selectionLabel!,
                        style: TextStyle(
                            fontSize: 11, color: Theme.of(context).hintColor))),
              if (chosen.length > 2 && !widget.compact)
                BeeIconButton(
                    label: widget.countLabel(selected.length),
                    onPressed: () => setState(() => expanded = !expanded),
                    icon: BeeLineIcon(expanded ? 'ChevronUp' : 'ChevronDown',
                        size: 18)),
              Text(widget.countLabel(selected.length),
                  style: TextStyle(
                      fontSize: 11, color: Theme.of(context).hintColor)),
            ]),
          if (chosen.isNotEmpty)
            ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: expanded && !widget.compact ? 100 : 48),
                child: SingleChildScrollView(
                    scrollDirection: expanded && !widget.compact
                        ? Axis.vertical
                        : Axis.horizontal,
                    child: Wrap(spacing: 6, children: [
                      for (final tag in chosen)
                        BeeChoiceChip(
                            compact: true,
                            selected: true,
                            label: tag.label,
                            trailing: BeeLineIcon(
                                widget.disabledIds.contains(tag.id)
                                    ? 'Lock'
                                    : 'X',
                                size: 14),
                            onSelected: widget.disabledIds.contains(tag.id)
                                ? null
                                : (_) => _change({...selected}..remove(tag.id)))
                    ]))),
          SizedBox(height: widget.compact ? 4 : 8),
          Flexible(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 270),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.all(3),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            widget.placeholder ??
                                (items.isEmpty
                                    ? BeeEmptyState(title: widget.emptyLabel)
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                            if (pinned.isNotEmpty)
                                              _group(
                                                  pinned, widget.pinnedLabel),
                                            if (recent.isNotEmpty)
                                              _group(
                                                  recent, widget.recentLabel),
                                            if (others.isNotEmpty)
                                              _group(others, widget.allLabel),
                                          ])),
                            if (widget.compact) ..._footer,
                          ])))),
          SizedBox(height: widget.compact ? 8 : 21),
          Row(children: [
            Expanded(
                flex: 10,
                child: BeeButton(
                    label: widget.clearLabel,
                    kind: BeeButtonKind.secondary,
                    onPressed: () => _change({}))),
            const SizedBox(width: 8),
            Expanded(
                flex: 17,
                child: BeeButton(
                    label: widget.confirmLabel,
                    onPressed: widget.confirmEnabled
                        ? () => widget.onConfirm(Set.unmodifiable(selected))
                        : null)),
          ]),
          if (!widget.compact) ..._footer,
        ]);
  }

  List<Widget> get _footer => [
        if (widget.onCreate case final create?)
          BeeMenuRow(
              title: widget.createLabel ?? '',
              leading: const BeeLineIcon('Plus'),
              onTap: () => create(query)),
        if (widget.footer != null) widget.footer!,
      ];
}
