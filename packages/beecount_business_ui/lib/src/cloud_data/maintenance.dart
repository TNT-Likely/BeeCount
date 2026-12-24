import 'package:flutter/material.dart';
import 'package:beecount_ui/beecount_ui.dart';

class BeeMaintenanceCard extends StatelessWidget {
  const BeeMaintenanceCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) =>
      BeeSurface(padding: padding, child: child);
}

class BeeMaintenanceInfo extends StatelessWidget {
  const BeeMaintenanceInfo(
      {super.key,
      required this.title,
      required this.message,
      required this.icon});
  final String title, message;
  final Widget icon;
  @override
  Widget build(BuildContext context) => BeeMaintenanceCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          icon,
          const SizedBox(width: 10),
          Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, height: 1.5)))
        ]),
        const SizedBox(height: 10),
        Text(message,
            style: TextStyle(
                fontSize: 12, height: 1.6, color: Theme.of(context).hintColor))
      ]));
}

class BeeMaintenanceAction extends StatelessWidget {
  const BeeMaintenanceAction(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.icon,
      this.onTap,
      this.busy = false});
  final String title, subtitle, value;
  final Widget icon;
  final VoidCallback? onTap;
  final bool busy;
  @override
  Widget build(BuildContext context) => BeeSurface(
      padding: EdgeInsets.zero,
      child: InkWell(
          onTap: busy ? null : onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                icon,
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 5),
                      Text(subtitle,
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.5,
                              color: Theme.of(context).hintColor))
                    ])),
                const SizedBox(width: 10),
                if (busy)
                  const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else
                  ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(value,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600)))
              ]))));
}

class BeeMaintenanceFilterChoice {
  const BeeMaintenanceFilterChoice(
      {required this.label,
      required this.selected,
      required this.onSelected,
      this.key});
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final Key? key;
}

class BeeMaintenanceLogFilters extends StatelessWidget {
  const BeeMaintenanceLogFilters(
      {super.key,
      required this.levelLabel,
      required this.sourceLabel,
      required this.levels,
      required this.sources});
  final String levelLabel, sourceLabel;
  final List<BeeMaintenanceFilterChoice> levels, sources;
  @override
  Widget build(BuildContext context) => BeeMaintenanceCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (levels.isNotEmpty) ...[
          Text(levelLabel,
              style:
                  TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final item in levels)
              BeeChoiceChip(
                  key: item.key,
                  compact: true,
                  label: item.label,
                  selected: item.selected,
                  onSelected: item.onSelected)
          ]),
          const SizedBox(height: 14),
        ],
        Text(sourceLabel,
            style: TextStyle(fontSize: 12, color: Theme.of(context).hintColor)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          for (final item in sources)
            BeeChoiceChip(
                key: item.key,
                compact: true,
                label: item.label,
                selected: item.selected,
                onSelected: item.onSelected)
        ]),
      ]));
}

class BeeMaintenanceLogCard extends StatelessWidget {
  const BeeMaintenanceLogCard(
      {super.key,
      required this.level,
      required this.source,
      required this.time,
      required this.tag,
      required this.message,
      required this.tone,
      required this.onDetails,
      required this.onCopy,
      this.error,
      this.levelColor});
  final String level, source, time, tag, message;
  final String? error;
  final BeeTone tone;
  final Color? levelColor;
  final VoidCallback onDetails, onCopy;
  @override
  Widget build(BuildContext context) {
    final color = levelColor ?? beeToneColor(context, tone);
    final secondary = Theme.of(context).hintColor;
    final emphasized = tone == BeeTone.error || tone == BeeTone.warning;
    final icon = switch (tone) {
      BeeTone.error => 'CircleAlert',
      BeeTone.warning => 'TriangleAlert',
      _ => 'Info',
    };
    const radius = BorderRadius.all(Radius.circular(16));
    return BeeSurface(
      padding: EdgeInsets.zero,
      borderRadius: radius,
      child: InkWell(
        onTap: onDetails,
        onLongPress: onCopy,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: emphasized
                    ? color.withValues(alpha: .12)
                    : BeeCardTheme.of(context).soft,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                  child: BeeLineIcon(icon,
                      size: 17, color: emphasized ? color : secondary)),
            ),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Wrap(
                      spacing: 6,
                      runSpacing: 3,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MaintenanceBadge(label: level, color: color),
                        Text('[$tag]',
                            style: TextStyle(fontSize: 11, color: secondary)),
                        Text(source,
                            style: TextStyle(fontSize: 11, color: secondary)),
                        Text(time,
                            style: TextStyle(fontSize: 11, color: secondary)),
                      ]),
                  if (error != null) ...[
                    const SizedBox(height: 4),
                    Text(error!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 12,
                            color: beeToneColor(context, BeeTone.error))),
                  ],
                ])),
            const SizedBox(width: 3),
            Padding(
                padding: const EdgeInsets.only(top: 7),
                child: BeeLineIcon('ChevronRight', size: 15, color: secondary)),
          ]),
        ),
      ),
    );
  }
}

class _MaintenanceBadge extends StatelessWidget {
  const _MaintenanceBadge({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: color)));
}

class BeeMaintenanceDetailRow extends StatelessWidget {
  const BeeMaintenanceDetailRow(
      {super.key, required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
            width: 60,
            child: Text('$label:',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600))),
        Expanded(
            child:
                Text(value, style: const TextStyle(fontSize: 12, height: 1.5)))
      ]));
}

class BeeMaintenanceWidgetCard extends StatelessWidget {
  const BeeMaintenanceWidgetCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.sizeLabel,
    required this.previewSize,
    required this.preview,
    this.sizeOptions,
    this.selectedSizeIndex = 0,
    this.onSizeSelected,
    this.hotzoneHint,
    this.gridLabel,
    this.whiteStage = false,
  });
  final String title, subtitle, sizeLabel;
  final Size previewSize;
  final Widget preview;
  final List<String>? sizeOptions;
  final int selectedSizeIndex;
  final ValueChanged<int>? onSizeSelected;
  final String? hotzoneHint;
  final String? gridLabel;
  final bool whiteStage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final secondary = theme.hintColor;
    final cards = BeeCardTheme.of(context);
    final hasSizeSwitcher = sizeOptions != null && sizeOptions!.length > 1;
    return BeeMaintenanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, height: 1.5, color: secondary),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hasSizeSwitcher)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: cards.soft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < sizeOptions!.length; i++)
                            _WidgetSizeOptionPill(
                              key: ValueKey('widget-size-option-$i'),
                              label: sizeOptions![i],
                              selected: i == selectedSizeIndex,
                              onTap: onSizeSelected == null
                                  ? null
                                  : () => onSizeSelected!(i),
                            ),
                        ],
                      ),
                    ),
                  ),
                _MaintenanceBadge(
                  label:
                      '$sizeLabel · ${previewSize.width.toInt()}×${previewSize.height.toInt()}',
                  color: secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color:
                  whiteStage ? (isDark ? cards.surface : Colors.white) : null,
              gradient: whiteStage
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [Color(0xFF13171D), Color(0xFF1B212A)]
                          : const [Color(0xFFECEFF4), Color(0xFFE2E7EF)],
                    ),
              border: Border.all(
                color: whiteStage
                    ? (isDark
                        ? const Color(0xFF475569)
                        : const Color(0xFFCBD5E1))
                    : (isDark
                        ? const Color(0xFF2B323D)
                        : const Color(0xFFD9E0EA)),
              ),
            ),
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth =
                      previewSize == const Size(155, 155) ? 190.0 : 400.0;
                  final width = constraints.maxWidth.clamp(0.0, maxWidth);
                  return Container(
                    width: width,
                    height: width * previewSize.height / previewSize.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: whiteStage
                          ? null
                          : [
                              BoxShadow(
                                color: isDark
                                    ? const Color(0x4D000000)
                                    : const Color(0x140F172A),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: previewSize.width,
                          height: previewSize.height,
                          child: MediaQuery(
                            data: MediaQuery.of(context)
                                .copyWith(textScaler: TextScaler.noScaling),
                            child: preview,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          if (hotzoneHint != null || gridLabel != null) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hotzoneHint != null)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1.5),
                          child: Icon(
                            Icons.touch_app_outlined,
                            size: 13,
                            color: secondary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hotzoneHint!,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Spacer(),
                if (hotzoneHint != null && gridLabel != null)
                  const SizedBox(width: 8),
                if (gridLabel != null)
                  Text(
                    gridLabel!,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: secondary,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _WidgetSizeOptionPill extends StatelessWidget {
  const _WidgetSizeOptionPill({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cards = BeeCardTheme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: selected
              ? BoxDecoration(
                  color: isDark ? const Color(0xFF363E47) : cards.surface,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: isDark
                      ? null
                      : const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                )
              : null,
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color:
                  selected ? theme.colorScheme.onSurface : theme.hintColor,
            ),
          ),
        ),
      ),
    );
  }
}

class BeeMaintenanceGuide extends StatelessWidget {
  const BeeMaintenanceGuide({
    super.key,
    required this.title,
    required this.steps,
    this.collapsible = false,
    this.expanded = true,
    this.onToggle,
    this.toggleLabel,
    this.tip,
    this.highlighted = false,
    this.trailing,
  });
  final String title;
  final List<String> steps;
  final bool collapsible;
  final bool expanded;
  final VoidCallback? onToggle;
  final String? toggleLabel;
  final String? tip;
  final bool highlighted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.colorScheme.primary;
    final cards = BeeCardTheme.of(context);
    final showBody = !collapsible || expanded;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: collapsible ? onToggle : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (highlighted) ...[
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: isDark ? 0.22 : 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: BeeLineIcon(
                          'Smartphone',
                          size: 15,
                          color: isDark
                              ? primary
                              : Color.lerp(primary, theme.colorScheme.onSurface, 0.45),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            if (collapsible) ...[
              const SizedBox(width: 6),
              Semantics(
                button: true,
                expanded: expanded,
                child: GestureDetector(
                  key: const ValueKey('widget-guide-toggle'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onToggle,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (toggleLabel != null && toggleLabel!.isNotEmpty) ...[
                          Text(
                            toggleLabel!,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: theme.hintColor,
                            ),
                          ),
                          const SizedBox(width: 3),
                        ],
                        BeeLineIcon(
                          expanded ? 'ChevronUp' : 'ChevronDown',
                          size: 15,
                          color: theme.hintColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (showBody) ...[
          SizedBox(height: highlighted ? 12 : 16),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == steps.length - 1 ? 0 : (highlighted ? 8 : 12),
              ),
              child: Container(
                padding: highlighted
                    ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                    : EdgeInsets.zero,
                decoration: highlighted
                    ? BoxDecoration(
                        color: cards.soft.withValues(
                          alpha: isDark ? 0.65 : 0.72,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      )
                    : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: highlighted ? 22 : 24,
                      height: highlighted ? 22 : 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: highlighted ? primary : cards.soft,
                        borderRadius:
                            BorderRadius.circular(highlighted ? 7 : 8),
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              highlighted ? FontWeight.w700 : FontWeight.w600,
                          color:
                              highlighted ? theme.colorScheme.onPrimary : null,
                        ),
                      ),
                    ),
                    SizedBox(width: highlighted ? 10 : 12),
                    Expanded(
                      child: Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 13,
                          height: highlighted ? 1.5 : 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (tip != null && tip!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0x24F8C91C)
                    : const Color(0x1FF59E0B),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: BeeLineIcon(
                      'Lightbulb',
                      size: 14,
                      color: isDark
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFF92400E),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      tip!,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        color: isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );

    if (!highlighted) {
      return BeeMaintenanceCard(child: content);
    }

    return BeeSurface(
      background: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                primary.withValues(alpha: isDark ? 0.16 : 0.13),
                cards.surface,
              ),
              cards.surface,
            ],
          ),
          border: Border.all(
            color: primary.withValues(alpha: isDark ? 0.32 : 0.35),
          ),
        ),
      ),
      child: content,
    );
  }
}

class BeeMaintenanceSelectionRow extends StatelessWidget {
  const BeeMaintenanceSelectionRow(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.selected,
      required this.onChanged,
      required this.deleteLabel,
      required this.onDelete});
  final String title, subtitle, deleteLabel;
  final bool selected;
  final ValueChanged<bool?>? onChanged;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) => CheckboxListTile(
      value: selected,
      onChanged: onChanged,
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(subtitle,
          style: TextStyle(
              fontSize: 12, height: 1.5, color: Theme.of(context).hintColor)),
      secondary: BeeIconButton(
          label: deleteLabel,
          icon: const BeeLineIcon('Trash2', size: 19),
          onPressed: onDelete),
      controlAffinity: ListTileControlAffinity.leading,
      dense: true);
}
