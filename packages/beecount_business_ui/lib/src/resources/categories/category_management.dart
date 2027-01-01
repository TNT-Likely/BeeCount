import 'package:flutter/material.dart';
import 'package:beecount_ui/beecount_ui.dart';

/// The host resolves category names, images, counts and mutations.
class BeeManagedCategory {
  const BeeManagedCategory(
      {required this.id,
      required this.name,
      required this.icon,
      required this.detail,
      this.children = const [],
      this.isDefault = false});
  final String id, name, detail;
  final Widget icon;
  final List<BeeManagedCategory> children;
  final bool isDefault;
}

class BeeCategoryManagementList extends StatefulWidget {
  const BeeCategoryManagementList(
      {super.key,
      required this.items,
      required this.onEdit,
      required this.onManageChildren,
      required this.onReorder,
      required this.manageLabel,
      required this.reorderLabel,
      this.onAddChild,
      this.addLabel,
      this.editLabel,
      this.upLabel,
      this.downLabel,
      this.sorting = false,
      this.expandedActions,
      this.reveal,
      this.search = '',
      this.empty,
      this.footer});
  final List<BeeManagedCategory> items;
  final ValueChanged<String> onEdit, onManageChildren;
  final ReorderCallback onReorder;
  final String manageLabel, reorderLabel;
  final Widget? empty, footer;
  final ValueChanged<String>? onAddChild;
  final String Function(String name)? addLabel;
  final String? editLabel, upLabel, downLabel;
  final bool sorting;
  final List<Widget> Function(String id)? expandedActions;
  final ({String parent, Set<String> children})? reveal;
  final String search;
  @override
  State<BeeCategoryManagementList> createState() =>
      _BeeCategoryManagementListState();
}

class _BeeCategoryManagementListState extends State<BeeCategoryManagementList> {
  final _expanded = <String>{};
  late final _scroll = ScrollController();
  String? _pending;
  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(covariant BeeCategoryManagementList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.search != oldWidget.search && _scroll.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
      });
    }
    if (widget.reveal != oldWidget.reveal) _reveal();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _reveal() {
    final requested = widget.reveal;
    if (requested == null) {
      _pending = null;
      return;
    }
    _expanded.add(requested.parent);
    _pending = requested.parent;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pending == null || !_scroll.hasClients) return;
      final index = widget.items.indexWhere((c) => c.id == _pending);
      if (index >= 0) {
        _scroll
            .jumpTo((index * 71.0).clamp(0, _scroll.position.maxScrollExtent));
      }
    });
  }

  Color _chipColor(BuildContext context, bool highlighted) {
    final soft = BeeCardTheme.of(context).soft;
    if (!highlighted) return soft;
    // The host customizes primary, while primaryContainer can retain the
    // Material default even when a different skin is active.
    return Color.alphaBlend(
        Theme.of(context).colorScheme.primary.withValues(alpha: .16), soft);
  }

  Widget _chip(
          BuildContext context, String label, Widget icon, VoidCallback onTap,
          {bool highlighted = false, String? detail}) =>
      Semantics(
          button: true,
          label: detail == null ? label : '$label, $detail',
          onTap: onTap,
          child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: onTap,
              child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: ExcludeSemantics(
                          child: Material(
                              color: _chipColor(context, highlighted),
                              borderRadius: BorderRadius.circular(11),
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 9),
                                  child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                            width: 15, height: 15, child: icon),
                                        const SizedBox(width: 6),
                                        Flexible(
                                            child: Text(label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontSize: 12))),
                                        if (detail != null) ...[
                                          const SizedBox(width: 4),
                                          Flexible(
                                              child: Text(detail,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      color: Theme.of(context)
                                                          .hintColor)))
                                        ]
                                      ]))))))));

  @override
  Widget build(BuildContext context) => ReorderableListView.builder(
      padding: EdgeInsets.fromLTRB(
          17, 8, 17, 24 + MediaQuery.paddingOf(context).bottom),
      scrollController: _scroll,
      buildDefaultDragHandles: false,
      itemCount: widget.items.length,
      onReorder: widget.onReorder,
      header: widget.items.isEmpty ? widget.empty : null,
      footer: widget.footer,
      itemBuilder: (context, index) {
        final item = widget.items[index];
        final matches = widget.search.isNotEmpty &&
            item.children
                .any((c) => c.name.toLowerCase().contains(widget.search));
        final expanded =
            !widget.sorting && (_expanded.contains(item.id) || matches);
        final editable = widget.onAddChild != null;
        void toggle() {
          if (widget.sorting) return;
          if (!editable && item.children.isEmpty) {
            widget.onEdit(item.id);
            return;
          }
          setState(() =>
              expanded ? _expanded.remove(item.id) : _expanded.add(item.id));
        }

        final color = Theme.of(context).colorScheme.onSurface;
        return Padding(
            key: ValueKey(item.id),
            padding: EdgeInsets.zero,
            child: Builder(builder: (anchor) {
              if (_pending == item.id &&
                  (widget.reveal?.children.isEmpty == true ||
                      item.children.any(
                          (c) => widget.reveal!.children.contains(c.id)))) {
                _pending = null;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!anchor.mounted || !_scroll.hasClients) return;
                  final target = anchor.findRenderObject();
                  if (target != null && target.attached) {
                    _scroll.position.ensureVisible(target,
                        alignment: .15,
                        duration: const Duration(milliseconds: 200));
                  }
                });
              }
              return BeeSurface(
                  borderRadius: BorderRadius.vertical(
                      top: index == 0 ? const Radius.circular(22) : Radius.zero,
                      bottom: index == widget.items.length - 1
                          ? const Radius.circular(22)
                          : Radius.zero),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Row(children: [
                      InkWell(
                          onTap: toggle,
                          excludeFromSemantics: true,
                          child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                      color: BeeCardTheme.of(context).soft,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Center(child: item.icon)))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: InkWell(
                              onTap: widget.sorting ? null : toggle,
                              child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [
                                          Flexible(
                                              child: Text(item.name,
                                                  style: TextStyle(
                                                      fontSize: 14,
                                                      color: color))),
                                          if (!widget.sorting &&
                                              (editable ||
                                                  item.children
                                                      .isNotEmpty)) ...[
                                            const SizedBox(width: 6),
                                            BeeLineIcon(
                                                expanded
                                                    ? 'ChevronUp'
                                                    : 'ChevronDown',
                                                size: 14)
                                          ]
                                        ]),
                                        const SizedBox(height: 3),
                                        Text(item.detail,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Theme.of(context)
                                                    .hintColor)),
                                      ])))),
                      if (item.isDefault) const BeeLineIcon('Check', size: 15),
                      if (!widget.sorting) ...[
                        if (editable)
                          IconButton(
                              key: ValueKey('category-add-${item.id}'),
                              tooltip: widget.addLabel?.call(item.name),
                              constraints: const BoxConstraints(
                                  minWidth: 44, minHeight: 44),
                              onPressed: () => widget.onAddChild!(item.id),
                              padding: EdgeInsets.zero,
                              icon: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                      color: BeeCardTheme.of(context).soft,
                                      borderRadius: BorderRadius.circular(11)),
                                  child: const Center(
                                      child: BeeLineIcon('Plus', size: 18)))),
                        IconButton(
                            tooltip: widget.editLabel == null
                                ? null
                                : '${widget.editLabel} ${item.name}',
                            onPressed: () => widget.onEdit(item.id),
                            icon: BeeLineIcon(
                                editable ? 'PencilLine' : 'ChevronRight',
                                size: 17)),
                      ] else ...[
                        IconButton(
                            tooltip: widget.upLabel,
                            onPressed: index > 0
                                ? () => widget.onReorder(index, index - 1)
                                : null,
                            icon: const BeeLineIcon('ArrowUp', size: 17)),
                        IconButton(
                            tooltip: widget.downLabel,
                            onPressed: index < widget.items.length - 1
                                ? () => widget.onReorder(index, index + 2)
                                : null,
                            icon: const BeeLineIcon('ArrowDown', size: 17)),
                      ],
                      if (widget.sorting || !editable)
                        Semantics(
                            label: '${widget.reorderLabel} ${item.name}',
                            child: MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: ReorderableDragStartListener(
                                    key:
                                        ValueKey('category-reorder-${item.id}'),
                                    index: index,
                                    // The complete trailing area accepts a drag.
                                    // Do not add a long-press Tooltip here: it
                                    // competes with holding and moving the handle.
                                    child: SizedBox(
                                        width: 48,
                                        height: 60,
                                        child: ColoredBox(
                                            color: Colors.transparent,
                                            child: Center(
                                                child: Container(
                                                    width: 32,
                                                    height: 38,
                                                    decoration: BoxDecoration(
                                                        color: BeeCardTheme.of(
                                                                context)
                                                            .soft,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10)),
                                                    child: Center(
                                                        child: BeeLineIcon(
                                                            'GripVertical',
                                                            size: 20,
                                                            color: Theme.of(context)
                                                                .hintColor))))))))),
                    ]),
                    if (expanded)
                      Padding(
                          padding: const EdgeInsets.fromLTRB(42, 0, 0, 10),
                          child: Align(
                              alignment: Alignment.centerLeft,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (item.children.isNotEmpty)
                                      Wrap(
                                          spacing: 6,
                                          runSpacing: 2,
                                          children: [
                                            ...item.children.map((child) => _chip(
                                                context,
                                                child.name,
                                                child.icon,
                                                () => widget.onEdit(child.id),
                                                detail: editable
                                                    ? child.detail
                                                    : null,
                                                highlighted: widget
                                                            .reveal?.children
                                                            .contains(
                                                                child.id) ==
                                                        true ||
                                                    (widget.search.isNotEmpty &&
                                                        child.name
                                                            .toLowerCase()
                                                            .contains(
                                                                widget.search)))),
                                          ]),
                                    Wrap(
                                        spacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          ...?widget.expandedActions
                                              ?.call(item.id),
                                          if (!editable ||
                                              item.children.isNotEmpty)
                                            _chip(
                                                context,
                                                widget.manageLabel,
                                                const BeeLineIcon('Settings2',
                                                    size: 15),
                                                () => widget
                                                    .onManageChildren(item.id)),
                                        ])
                                  ]))),
                    if (index < widget.items.length - 1)
                      Padding(
                          padding: const EdgeInsets.only(left: 46),
                          child: Divider(
                              height: 1,
                              thickness: .6,
                              color: Theme.of(context).dividerColor)),
                  ]));
            }));
      });
}

/// The host owns parent actions and the dialog scroll boundary.
/// All child names, original/custom icons, counts and edit callbacks are supplied.
class BeeCategoryChildrenGrid extends StatelessWidget {
  const BeeCategoryChildrenGrid({
    super.key,
    required this.items,
    required this.emptyLabel,
    required this.onEdit,
  });
  final List<BeeManagedCategory> items;
  final String emptyLabel;
  final ValueChanged<String> onEdit;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final scaler = MediaQuery.textScalerOf(context);
        final height = 51 + scaler.scale(12) * 2.8 + scaler.scale(10) * 1.4;
        return Column(mainAxisSize: MainAxisSize.min, children: [
          if (items.isEmpty)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(emptyLabel,
                    style: TextStyle(
                        fontSize: 13, color: Theme.of(context).hintColor)))
          else
            GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: bounds.maxWidth < 300 ? 3 : 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    mainAxisExtent: height),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Semantics(
                      button: true,
                      label: '${item.name}，${item.detail}',
                      child: InkWell(
                          onTap: () => onEdit(item.id),
                          borderRadius: BorderRadius.circular(13),
                          child: ExcludeSemantics(
                              child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Column(children: [
                                    Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                            color:
                                                BeeCardTheme.of(context).soft,
                                            borderRadius:
                                                BorderRadius.circular(12)),
                                        padding: const EdgeInsets.all(8),
                                        child: item.icon),
                                    const SizedBox(height: 5),
                                    Text(item.name,
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12, height: 1.4)),
                                    Text(item.detail,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 10,
                                            height: 1.4,
                                            color: Theme.of(context).hintColor))
                                  ])))));
                }),
        ]);
      });
}
