part of 'category_management.dart';

/// Reuses the management list's drag target. Only the handle starts a drag,
/// leaving the row available for scrolling on small screens.
class _CategoryDragHandle extends StatelessWidget {
  const _CategoryDragHandle({
    required this.id,
    required this.index,
    required this.label,
    this.compact = false,
  });
  final String id, label;
  final int index;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final soft = BeeCardTheme.of(context).soft;
    final theme = Theme.of(context);
    final dragging =
        context.findAncestorWidgetOfExactType<_CategoryDragCard>() != null;
    final grip = Container(
        width: 32,
        height: compact ? 36 : 38,
        decoration: BoxDecoration(
            color: dragging
                ? Color.alphaBlend(
                    theme.colorScheme.primary.withValues(alpha: .23), soft)
                : soft,
            borderRadius: BorderRadius.circular(10)),
        alignment: Alignment.center,
        child: BeeLineIcon('GripVertical',
            size: compact ? 19 : 20,
            color: dragging ? theme.colorScheme.onSurface : theme.hintColor));
    return Semantics(
        label: label,
        child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: ReorderableDragStartListener(
                key: ValueKey('category-reorder-$id'),
                index: index,
                child: Container(
                    width: compact ? 44 : 48,
                    height: compact ? 48 : 60,
                    color: Colors.transparent,
                    alignment: Alignment.center,
                    child: grip))));
  }
}

class _CategoryDragCard extends StatelessWidget {
  const _CategoryDragCard(this.child, this.animation);
  final Widget child;
  final Animation<double> animation;
  @override
  Widget build(BuildContext context) {
    final cards = BeeCardTheme.of(context);
    return AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (context, row) => Material(
            key: const ValueKey('category-order-drag'),
            color: cards.overlay,
            elevation: 4 * Curves.easeInOut.transform(animation.value),
            shadowColor: Colors.black38,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BeeUiTokens.controlRadius),
                side: BorderSide(color: cards.divider)),
            child: row));
  }
}

class BeeCategoryOrderList extends StatelessWidget {
  const BeeCategoryOrderList(
      {super.key,
      required this.items,
      required this.reorderLabel,
      required this.upLabel,
      required this.downLabel,
      required this.onReorder});
  final List<BeeManagedCategory> items;
  final String reorderLabel, upLabel, downLabel;
  final ReorderCallback onReorder;

  @override
  Widget build(BuildContext context) {
    final cards = BeeCardTheme.of(context);
    final colors = Theme.of(context).colorScheme;
    return ReorderableListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        buildDefaultDragHandles: false,
        itemCount: items.length,
        onReorder: onReorder,
        proxyDecorator: (child, index, animation) =>
            _CategoryDragCard(child, animation),
        itemBuilder: (context, index) {
          final item = items[index];
          Widget arrow(String label, String icon, VoidCallback? onPressed) =>
              IconButton(
                  tooltip: label,
                  style: IconButton.styleFrom(
                      minimumSize: const Size(44, 48),
                      foregroundColor: colors.onSurfaceVariant,
                      disabledForegroundColor:
                          colors.onSurface.withValues(alpha: .2)),
                  onPressed: onPressed,
                  icon: BeeLineIcon(icon, size: 17));
          return Column(
              key: ValueKey(item.id),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (index > 0)
                  Divider(height: 1, indent: 46, color: cards.divider),
                ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 59),
                    child: Row(children: [
                      Container(
                          height: 34,
                          width: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: cards.soft,
                              borderRadius: BorderRadius.circular(12)),
                          child: item.icon),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(item.name,
                              style: TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: colors.onSurface))),
                      arrow(
                          upLabel,
                          'ArrowUp',
                          index == 0
                              ? null
                              : () => onReorder(index, index - 1)),
                      arrow(
                          downLabel,
                          'ArrowDown',
                          index == items.length - 1
                              ? null
                              : () => onReorder(index, index + 2)),
                      _CategoryDragHandle(
                          id: item.id,
                          index: index,
                          label: '$reorderLabel ${item.name}',
                          compact: true)
                    ])),
              ]);
        });
  }
}
