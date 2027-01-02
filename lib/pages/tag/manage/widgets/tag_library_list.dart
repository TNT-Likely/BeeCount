part of '../../tag_manage_page.dart';

class _LibrarySortButton extends StatelessWidget {
  const _LibrarySortButton({
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String selected;
  final Map<String, String> options;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label =
        selected == 'custom' ? l.categoryDetailSortTitle : options[selected]!;
    return PopupMenuButton<String>(
      position: PopupMenuPosition.under,
      tooltip: options[selected],
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final e in options.entries)
          PopupMenuItem(value: e.key, child: Text(e.value))
      ],
      child: Container(
        constraints: BoxConstraints(
            minHeight: 48, maxWidth: MediaQuery.sizeOf(context).width * .33),
        decoration: BoxDecoration(
            color: BeeCardTheme.of(context).surface,
            borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const BeeLineIcon('ArrowUpDown', size: 16),
          const SizedBox(width: 5),
          Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500))),
        ]),
      ),
    );
  }
}

class _LibraryFilter extends StatelessWidget {
  const _LibraryFilter({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width <= 340 ? 9 : 12,
                  vertical: 7),
              constraints: const BoxConstraints(minHeight: 32),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.primary
                    : BeeCardTheme.of(context).surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text('$label $count',
                  style: TextStyle(
                    color: selected ? scheme.onPrimary : scheme.onSurface,
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  )),
            ),
          ),
        ),
      ),
    );
  }
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({
    required this.tag,
    required this.pinned,
    required this.highlighted,
    required this.first,
    required this.last,
    required this.count,
    required this.ruleCount,
    required this.onOpen,
    required this.menu,
  });

  final BeeTagData tag;
  final bool pinned, highlighted, first, last;
  final int count, ruleCount;
  final VoidCallback onOpen;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final small = MediaQuery.sizeOf(context).width <= 340;
    final inset = small ? 12.0 : 16.0;
    const corner = Radius.circular(22);
    final metadata = [
      l.tagTransactionCount(count),
      if (ruleCount > 0) l.tagRuleCount(ruleCount),
    ].join(' · ');
    final surface = highlighted
        ? Color.alphaBlend(
            theme.colorScheme.primary.withValues(alpha: .15), cards.surface)
        : cards.surface;
    final label = Row(mainAxisSize: MainAxisSize.min, children: [
      Flexible(child: BeeTag.library(tag: tag, surface: surface)),
      if (pinned) ...[
        const SizedBox(width: 6),
        Icon(Icons.star_rounded,
            key: ValueKey('pinned-${tag.id}'),
            color: theme.brightness == Brightness.dark
                ? theme.colorScheme.primary
                : const Color(0xffc68a00),
            size: 17),
      ],
    ]);
    final stats = Text(metadata,
        key: ValueKey('tag-usage-${tag.id}'),
        style: TextStyle(
            color: theme.colorScheme.onSurfaceVariant,
            fontSize: small ? 11 : 12,
            height: 1.4,
            fontFeatures: const [FontFeature.tabularFigures()]));
    return Material(
      color: surface,
      borderRadius: BorderRadius.vertical(
          top: first ? corner : Radius.zero,
          bottom: last ? corner : Radius.zero),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        if (!first)
          Positioned(
              left: inset,
              right: inset,
              top: 0,
              child: ColoredBox(
                  color: cards.divider, child: const SizedBox(height: 1))),
        Row(children: [
          Expanded(
            child: Semantics(
              label: [tag.label, if (pinned) l.tagPinned, metadata].join('，'),
              button: true,
              onTap: onOpen,
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                child: Container(
                  constraints: BoxConstraints(minHeight: small ? 49 : 53),
                  padding: EdgeInsets.fromLTRB(inset, 8, 4, 8),
                  alignment: AlignmentDirectional.centerStart,
                  child: LayoutBuilder(builder: (context, bounds) {
                    // Only stack if the full usage count would crowd the name.
                    final measure = TextPainter(
                      text: TextSpan(
                          text: metadata,
                          style: DefaultTextStyle.of(context)
                              .style
                              .merge(stats.style)),
                      locale: Localizations.maybeLocaleOf(context),
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                      maxLines: 1,
                    )..layout();
                    final stack = measure.width + 96 > bounds.maxWidth;
                    measure.dispose();
                    if (stack) {
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [label, const SizedBox(height: 4), stats]);
                    }
                    return Row(children: [
                      Expanded(
                          child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: label)),
                      const SizedBox(width: 8),
                      stats,
                    ]);
                  }),
                ),
              ),
            ),
          ),
          menu,
          SizedBox(width: small ? 5 : 8),
        ]),
      ]),
    );
  }
}
