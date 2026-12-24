import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import '../shared/money.dart';

/// Asset-only controlled layout; original summaries keep their default layout.
class BeeAssetOverviewCard extends StatelessWidget {
  const BeeAssetOverviewCard(
      {super.key,
      required this.title,
      required this.balance,
      required this.assetsLabel,
      required this.assets,
      required this.liabilitiesLabel,
      required this.liabilities,
      required this.hidden,
      required this.privacyLabel,
      required this.onPrivacy,
      this.approximate = false,
      this.unitLabel,
      this.onUnit,
      this.currencies = const [],
      this.currency,
      this.onCurrency,
      this.footnote,
      this.onFootnote,
      this.detailLabel,
      this.onDetails,
      this.warning = false});
  final String title,
      balance,
      assetsLabel,
      assets,
      liabilitiesLabel,
      liabilities,
      privacyLabel;
  final bool hidden, approximate, warning;
  final VoidCallback onPrivacy;
  final String? unitLabel, footnote, detailLabel, currency;
  final VoidCallback? onUnit, onFootnote, onDetails;
  final List<BeeSegment<String>> currencies;
  final ValueChanged<String>? onCurrency;
  @override
  Widget build(BuildContext context) {
    final colors = BeeCardTheme.of(context), theme = Theme.of(context);
    Widget metric(String label, String value) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 11, color: theme.hintColor)),
              const SizedBox(height: 7),
              Align(
                  alignment: Alignment.centerLeft,
                  child: BeeMoney(
                      amount: value, hidden: hidden, size: 19, lineHeight: 1.2))
            ]);
    Widget link(String label, VoidCallback? callback, String icon,
            {bool warn = false}) =>
        Tooltip(
            message: label,
            child: InkWell(
                onTap: callback,
                borderRadius: BorderRadius.circular(5),
                child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (icon == 'Info') ...[
                        BeeLineIcon(icon, size: 12, color: theme.hintColor),
                        const SizedBox(width: 4)
                      ],
                      Flexible(
                          child: Text(label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: warn
                                      ? theme.colorScheme.primary
                                      : theme.hintColor))),
                      if (icon != 'Info') ...[
                        const SizedBox(width: 4),
                        BeeLineIcon(icon, size: 12, color: theme.hintColor)
                      ]
                    ]))));
    return BeeSurface(
        padding: const EdgeInsets.fromLTRB(21, 16, 21, 9),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(
                    flex: 2,
                    child: Row(children: [
                      Flexible(
                          child: Text(title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12, color: theme.hintColor))),
                      BeeIconButton(
                          label: privacyLabel,
                          icon:
                              BeeLineIcon(hidden ? 'EyeOff' : 'Eye', size: 16),
                          onPressed: onPrivacy),
                    ])),
                const SizedBox(width: 8),
                if (unitLabel != null)
                  Expanded(
                      child: Align(
                          alignment: Alignment.centerRight,
                          child: link(unitLabel!, onUnit, 'ChevronDown')))
              ]),
              Align(
                  alignment: Alignment.centerLeft,
                  child: BeeMoney(
                      amount: balance,
                      hidden: hidden,
                      prefix: approximate ? '≈' : null,
                      prefixSize: 17,
                      size: 39,
                      lineHeight: 1.15)),
              if (currencies.length > 1 &&
                  currency != null &&
                  onCurrency != null) ...[
                const SizedBox(height: 8),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                        spacing: 7,
                        children: currencies
                            .map((c) => BeeChoiceChip(
                                label: c.label,
                                selected: c.value == currency,
                                compact: true,
                                onSelected: (_) => onCurrency!(c.value)))
                            .toList()))
              ],
              const SizedBox(height: 21),
              IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    Expanded(child: metric(assetsLabel, assets)),
                    const SizedBox(width: 18),
                    VerticalDivider(
                        width: 1, thickness: 1, color: colors.divider),
                    const SizedBox(width: 18),
                    Expanded(child: metric(liabilitiesLabel, liabilities))
                  ])),
              if (footnote != null || detailLabel != null) ...[
                const SizedBox(height: 17),
                Divider(height: 1, color: colors.divider),
                Row(children: [
                  if (footnote != null)
                    Expanded(child: link(footnote!, onFootnote, 'Info'))
                  else
                    const Spacer(),
                  const SizedBox(width: 10),
                  if (detailLabel != null)
                    Expanded(
                        child: Align(
                            alignment: Alignment.centerRight,
                            child: link(detailLabel!, onDetails, 'ChevronRight',
                                warn: warning)))
                ])
              ]
            ]));
  }
}

class BeeAssetTypeGroup extends StatelessWidget {
  const BeeAssetTypeGroup(
      {super.key,
      required this.title,
      required this.count,
      required this.expanded,
      required this.onToggle,
      required this.children,
      this.subtotal,
      this.onSubtotal});
  final String title;
  final int count;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;
  final String? subtotal;
  final VoidCallback? onSubtotal;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BeeSurface(
          padding: EdgeInsets.zero,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                    onTap: onToggle,
                    borderRadius: BorderRadius.circular(21),
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(15, 11, 15, 7),
                        child: Row(children: [
                          Expanded(
                              child: Text('$title  $count',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context).hintColor))),
                          if (!expanded && subtotal != null)
                            Flexible(
                                child: Text(subtotal!,
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Theme.of(context).hintColor))),
                          const SizedBox(width: 7),
                          BeeLineIcon(expanded ? 'ChevronUp' : 'ChevronDown',
                              size: 13, color: Theme.of(context).hintColor)
                        ]))),
                if (expanded)
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0)
                      Padding(
                          padding: const EdgeInsets.only(left: 60, right: 15),
                          child: Divider(
                              height: 1,
                              color: BeeCardTheme.of(context).divider)),
                    children[i]
                  ]
              ])));
}

/// The App supplies every original/converted amount, missing-rate and credit
/// label. No balance, currency or credit arithmetic is performed in this row.
class BeeCompactAccountRow extends StatelessWidget {
  const BeeCompactAccountRow(
      {super.key,
      required this.name,
      required this.subtitle,
      required this.amount,
      required this.icon,
      required this.hidden,
      required this.onTap,
      required this.onEdit,
      this.converted,
      this.badge,
      this.status,
      this.progress,
      this.creditStatementBanner,
      this.creditLeft,
      this.creditRight,
      this.creditRightWarning = false,
      this.onRestore,
      this.restoreLabel,
      this.includedLabel});
  final String name, subtitle, amount;
  final Widget icon;
  final Widget? creditStatementBanner;
  final bool hidden, creditRightWarning;
  final VoidCallback onTap, onEdit;
  final String? converted,
      badge,
      status,
      creditLeft,
      creditRight,
      restoreLabel,
      includedLabel;
  final double? progress;
  final VoidCallback? onRestore;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = BeeCardTheme.of(context);
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Semantics(
          onLongPress: onEdit,
          child: InkWell(
              onTap: onTap,
              onLongPress: onEdit,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  child: LayoutBuilder(
                      builder: (context, constraints) => Row(children: [
                            ExcludeSemantics(
                                child: Container(
                                    width: 35,
                                    height: 35,
                                    decoration: BoxDecoration(
                                        color: colors.soft,
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    alignment: Alignment.center,
                                    child: icon)),
                            const SizedBox(width: 10),
                            Expanded(
                                flex: 5,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500)),
                                      if (badge != null)
                                        Container(
                                            margin:
                                                const EdgeInsets.only(top: 3),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 4, vertical: 2),
                                            decoration: BoxDecoration(
                                                color: theme.colorScheme.primary
                                                    .withValues(alpha: .12),
                                                borderRadius:
                                                    BorderRadius.circular(4)),
                                            child: Text(badge!,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontSize: 9))),
                                      if (subtitle.isNotEmpty)
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 3),
                                            child: Text(subtitle,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: theme.hintColor)))
                                    ])),
                            const SizedBox(width: 8),
                            Flexible(
                                flex: 5,
                                child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          BeeMoney(
                                              amount: amount,
                                              hidden: hidden,
                                              size: 15,
                                              lineHeight: 1.4),
                                          if (converted != null)
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 3),
                                                child: Text(
                                                    hidden
                                                        ? '••••'
                                                        : converted!,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    textAlign: TextAlign.right,
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            theme.hintColor)))
                                          else if (status != null)
                                            Text(status!,
                                                maxLines: 2,
                                                textAlign: TextAlign.right,
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: theme.hintColor))
                                        ])))
                          ]))))),
      if (creditStatementBanner != null ||
          progress != null ||
          creditLeft != null ||
          creditRight != null)
        Padding(
            padding: const EdgeInsets.fromLTRB(60, 0, 15, 12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (creditStatementBanner != null) ...[
                    creditStatementBanner!,
                    if (progress != null ||
                        creditLeft != null ||
                        creditRight != null)
                      const SizedBox(height: 8),
                  ],
                  if (progress != null) ...[
                    ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 3,
                            color: theme.colorScheme.primary,
                            backgroundColor: colors.divider)),
                    const SizedBox(height: 7)
                  ],
                  Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 3,
                      children: [
                        if (creditLeft != null)
                          Text(hidden ? '••••' : creditLeft!,
                              style: TextStyle(
                                  fontSize: 9, color: theme.hintColor)),
                        if (creditRight != null)
                          creditRightWarning
                              ? Material(
                                  key: const ValueKey(
                                      'account-credit-missing-days-tag'),
                                  color: beeToneColor(context, BeeTone.warning)
                                      .withValues(
                                          alpha: theme.brightness ==
                                                  Brightness.dark
                                              ? .18
                                              : .12),
                                  borderRadius: BorderRadius.circular(999),
                                  child: InkWell(
                                      borderRadius: BorderRadius.circular(999),
                                      onTap: onEdit,
                                      child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          child: Text(creditRight!,
                                              style: TextStyle(
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: beeToneColor(context,
                                                      BeeTone.warning))))))
                              : Text(creditRight!,
                                  style: TextStyle(
                                      fontSize: 9, color: theme.hintColor))
                      ])
                ])),
      if (onRestore != null && restoreLabel != null)
        Padding(
            padding: const EdgeInsets.fromLTRB(60, 0, 15, 9),
            child: Row(children: [
              Expanded(
                  child: Text(includedLabel ?? '',
                      style: TextStyle(fontSize: 10, color: theme.hintColor))),
              BeeButton(
                  label: restoreLabel!,
                  compact: true,
                  kind: BeeButtonKind.quiet,
                  onPressed: onRestore)
            ]))
    ]);
  }
}

const List<Color> _fallbackAssetCompositionPalette = [
  Color(0xFF3B82F6),
  Color(0xFFEC4899),
  Color(0xFFF59E0B),
  Color(0xFF14B8A6),
  Color(0xFF8B5CF6),
  Color(0xFF84CC16),
  Color(0xFF06B6D4),
  Color(0xFF64748B),
];

String _defaultMergedOthersLabel(int count) => 'Other ($count)';

class BeeAssetAllocation {
  const BeeAssetAllocation({
    required this.label,
    required this.value,
    required this.amount,
    this.color,
    this.groupKey,
    this.groupLabel,
    this.groupColor,
  });
  final String label, amount;
  final double value;
  final Color? color;
  final String? groupKey;
  final String? groupLabel;
  final Color? groupColor;
}

class _CompositionSlice {
  const _CompositionSlice({
    required this.label,
    required this.value,
    required this.amount,
    required this.color,
  });
  final String label;
  final double value;
  final String amount;
  final Color color;
}

class _GroupAccumulator {
  _GroupAccumulator({
    required this.fallbackLabel,
    required this.firstAmount,
    this.groupLabel,
    this.groupColor,
    this.fallbackColor,
  });

  final String fallbackLabel;
  final String firstAmount;
  String? groupLabel;
  Color? groupColor;
  Color? fallbackColor;
  double value = 0;
  int count = 0;
}

/// Colorful donut and ranked legend for positive asset positions.
class BeeAssetComposition extends StatefulWidget {
  const BeeAssetComposition({
    super.key,
    required this.items,
    required this.hidden,
    this.note,
    this.totalLabel,
    this.totalAmount,
    this.formatAmount,
    this.mergedOthersLabelBuilder,
    this.mergedOthersColor = const Color(0xFF94A3B8),
    this.maxDirectSlices = 6,
    this.groupMode = false,
    this.groupCountSubtitleBuilder,
  });
  final List<BeeAssetAllocation> items;
  final bool hidden;
  final String? note;
  final String? totalLabel;
  final String? totalAmount;
  final String Function(double value)? formatAmount;
  final String Function(int count)? mergedOthersLabelBuilder;
  final Color mergedOthersColor;
  final int maxDirectSlices;
  final bool groupMode;
  final String Function(int count)? groupCountSubtitleBuilder;

  @override
  State<BeeAssetComposition> createState() => _BeeAssetCompositionState();
}

class _BeeAssetCompositionState extends State<BeeAssetComposition> {
  int? selected;

  List<_CompositionSlice> _buildSlices() {
    final positive = widget.items
        .where((item) => item.value.isFinite && item.value > 0)
        .toList(growable: false);
    if (positive.isEmpty) return const [];

    if (widget.groupMode) {
      final groups = <String, _GroupAccumulator>{};
      for (final item in positive) {
        final key = item.groupKey ?? item.label;
        final acc = groups.putIfAbsent(
          key,
          () => _GroupAccumulator(
            fallbackLabel: item.label,
            firstAmount: item.amount,
            groupLabel: item.groupLabel,
            groupColor: item.groupColor,
            fallbackColor: item.color,
          ),
        );
        acc.groupLabel ??= item.groupLabel;
        acc.groupColor ??= item.groupColor;
        acc.fallbackColor ??= item.color;
        acc.value += item.value;
        acc.count += 1;
      }
      final sortedGroups = groups.values.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return [
        for (var i = 0; i < sortedGroups.length; i++)
          _CompositionSlice(
            label: sortedGroups[i].groupLabel ?? sortedGroups[i].fallbackLabel,
            value: sortedGroups[i].value,
            amount: widget.formatAmount?.call(sortedGroups[i].value) ??
                (sortedGroups[i].count == 1
                    ? sortedGroups[i].firstAmount
                    : sortedGroups[i].value.toStringAsFixed(2)),
            color: sortedGroups[i].groupColor ??
                sortedGroups[i].fallbackColor ??
                _fallbackAssetCompositionPalette[
                    i % _fallbackAssetCompositionPalette.length],
          ),
      ];
    }

    final sorted = List<BeeAssetAllocation>.of(positive)
      ..sort((a, b) => b.value.compareTo(a.value));
    final limit = widget.maxDirectSlices < 1 ? 1 : widget.maxDirectSlices;

    if (sorted.length <= limit + 1) {
      return [
        for (var i = 0; i < sorted.length; i++)
          _CompositionSlice(
            label: sorted[i].label,
            value: sorted[i].value,
            amount: sorted[i].amount,
            color: sorted[i].color ??
                _fallbackAssetCompositionPalette[
                    i % _fallbackAssetCompositionPalette.length],
          ),
      ];
    }

    final top = sorted.take(limit).toList(growable: false);
    final rest = sorted.skip(limit).toList(growable: false);
    final restSum = rest.fold<double>(0.0, (sum, item) => sum + item.value);
    final mergedLabel =
        (widget.mergedOthersLabelBuilder ?? _defaultMergedOthersLabel)(
      rest.length,
    );
    final mergedAmount =
        widget.formatAmount?.call(restSum) ?? restSum.toStringAsFixed(2);

    return [
      for (var i = 0; i < top.length; i++)
        _CompositionSlice(
          label: top[i].label,
          value: top[i].value,
          amount: top[i].amount,
          color: top[i].color ??
              _fallbackAssetCompositionPalette[
                  i % _fallbackAssetCompositionPalette.length],
        ),
      _CompositionSlice(
        label: mergedLabel,
        value: restSum,
        amount: mergedAmount,
        color: widget.mergedOthersColor,
      ),
    ];
  }

  @override
  void didUpdateWidget(covariant BeeAssetComposition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.groupMode != widget.groupMode ||
        oldWidget.maxDirectSlices != widget.maxDirectSlices) {
      selected = null;
    } else if (selected != null) {
      final slices = _buildSlices();
      if (slices.isEmpty || selected! < 0 || selected! >= slices.length) {
        selected = null;
      }
    }
  }

  void _handleDonutTap(
    Offset localPosition,
    double donutSize,
    List<_CompositionSlice> slices,
    double total,
    int? activeIndex,
  ) {
    final center = Offset(donutSize / 2, donutSize / 2);
    final offset = localPosition - center;
    final distance = offset.distance;
    const selectedStroke = 20.0;
    final radius = (donutSize - selectedStroke - 2) / 2;
    final innerHitRadius = math.max(0.0, radius - 12);
    final outerHitRadius = donutSize / 2;

    if (distance < innerHitRadius || distance > outerHitRadius) {
      if (selected != null) {
        setState(() => selected = null);
      }
      return;
    }

    final angle =
        (math.atan2(offset.dy, offset.dx) + math.pi / 2 + math.pi * 2) %
            (math.pi * 2);
    final fraction = angle / (math.pi * 2);
    var acc = 0.0;
    var hit = slices.length - 1;
    for (var i = 0; i < slices.length; i++) {
      acc += slices[i].value / total;
      if (fraction < acc) {
        hit = i;
        break;
      }
    }
    setState(() {
      selected = activeIndex == hit ? null : hit;
    });
  }

  @override
  Widget build(BuildContext context) {
    final slices = _buildSlices();
    final total = slices.fold<double>(0.0, (sum, item) => sum + item.value);
    if (slices.isEmpty || !total.isFinite || total <= 0) {
      return const SizedBox.shrink();
    }

    final activeIndex =
        selected != null && selected! >= 0 && selected! < slices.length
            ? selected
            : null;
    final pick = activeIndex != null ? slices[activeIndex] : null;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trackColor = BeeCardTheme.of(context).soft;
    final unselectedAmount = widget.hidden
        ? '••••'
        : (widget.totalAmount ??
            widget.formatAmount?.call(total) ??
            total.toStringAsFixed(2));
    final centerCaption = pick?.label ?? widget.totalLabel;
    final centerMainText =
        pick != null ? (widget.hidden ? '••••' : pick.amount) : unselectedAmount;
    final centerSubText = pick != null
        ? '${(pick.value / total * 100).toStringAsFixed(1)}%'
        : (widget.groupMode && widget.groupCountSubtitleBuilder != null
            ? widget.groupCountSubtitleBuilder!(slices.length)
            : null);

    final donutSemanticLabel = [
      if (pick != null)
        '${pick.label} $centerMainText $centerSubText'
      else ...[
        if (widget.totalLabel != null) widget.totalLabel!,
        centerMainText,
        if (centerSubText != null) centerSubText,
      ],
      for (final s in slices)
        '${s.label} ${(s.value / total * 100).toStringAsFixed(1)}%',
    ].join(', ');

    return LayoutBuilder(builder: (context, constraints) {
      final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 340.0;
      final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
      final stacked = maxWidth < 260 || (textScale >= 1.5 && maxWidth < 320);
      final donutSize = stacked
          ? math.min(132.0, math.max(96.0, maxWidth))
          : (maxWidth < 310 ? 116.0 : 132.0);
      final holePadding = donutSize < 124 ? 22.0 : 23.0;
      final holeWidth = math.max(36.0, donutSize - holePadding * 2);

      final donut = Semantics(
        key: const Key('asset-composition-donut'),
        label: donutSemanticLabel,
        image: true,
        excludeSemantics: true,
        child: SizedBox(
          width: donutSize,
          height: donutSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) => _handleDonutTap(
                  details.localPosition,
                  donutSize,
                  slices,
                  total,
                  activeIndex,
                ),
                child: SizedBox.expand(
                  child: CustomPaint(
                    painter: _AssetCompositionDonutPainter(
                      slices: slices,
                      total: total,
                      trackColor: trackColor,
                      selected: activeIndex,
                    ),
                  ),
                ),
              ),
              IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.all(holePadding),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: holeWidth),
                        child: Column(
                          key: const Key('asset-composition-center'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (centerCaption != null &&
                                centerCaption.isNotEmpty)
                              Text(
                                centerCaption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: theme.hintColor,
                                  height: 1.2,
                                ),
                              ),
                            if (centerCaption != null &&
                                centerCaption.isNotEmpty)
                              const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                centerMainText,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                  letterSpacing: -0.2,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            if (centerSubText != null &&
                                centerSubText.isNotEmpty) ...[
                              const SizedBox(height: 1),
                              Text(
                                centerSubText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: pick != null ? 10 : 9.5,
                                  fontWeight: pick != null
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: pick?.color ?? theme.hintColor,
                                  fontFeatures: pick != null
                                      ? const [FontFeature.tabularFigures()]
                                      : null,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      final legend = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < slices.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == slices.length - 1 ? 0 : 2),
              child: Semantics(
                key: Key('asset-composition-legend-$i'),
                selected: activeIndex == i,
                child: Material(
                  color: activeIndex == i
                      ? theme.colorScheme.primary
                          .withValues(alpha: isDark ? 0.18 : 0.13)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(7),
                    onTap: () => setState(() {
                      selected = activeIndex == i ? null : i;
                    }),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3.5,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: slices[i].color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              slices[i].label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: activeIndex == i
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${(slices[i].value / total * 100).toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                              color: activeIndex == i
                                  ? theme.colorScheme.onSurface
                                  : theme.hintColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          if (stacked)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: donut),
                const SizedBox(height: 10),
                legend,
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                donut,
                SizedBox(width: maxWidth < 310 ? 8 : 12),
                Expanded(child: legend),
              ],
            ),
          if (widget.note != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.note!,
              style: TextStyle(fontSize: 10, color: theme.hintColor),
            ),
          ],
        ],
      );
    });
  }
}

class _AssetCompositionDonutPainter extends CustomPainter {
  const _AssetCompositionDonutPainter({
    required this.slices,
    required this.total,
    required this.trackColor,
    required this.selected,
  });

  final List<_CompositionSlice> slices;
  final double total;
  final Color trackColor;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const baseStroke = 16.0;
    const selectedStroke = 20.0;
    final radius = (size.shortestSide - selectedStroke - 2) / 2;
    if (radius <= 0) return;
    final arcRect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawCircle(
      center,
      radius,
      paint
        ..color = trackColor
        ..strokeWidth = baseStroke,
    );

    if (slices.isEmpty || !total.isFinite || total <= 0) return;

    if (slices.length == 1) {
      final isSelected = selected == 0;
      canvas.drawCircle(
        center,
        radius,
        paint
          ..color = slices.first.color
          ..strokeWidth = isSelected ? selectedStroke : baseStroke,
      );
      return;
    }

    const gap = 0.032;
    final arcs = <({double start, double sweep, Color color, bool isSelected})>[];
    var start = -math.pi / 2;
    for (var i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final fullSweep = (slice.value / total) * math.pi * 2;
      final effectiveGap = math.min(gap, fullSweep * 0.45);
      final drawStart = start + effectiveGap / 2;
      final drawSweep = math.max(0.018, fullSweep - effectiveGap);
      final isSelected = selected == i;
      final isDimmed = selected != null && !isSelected;
      arcs.add((
        start: drawStart,
        sweep: drawSweep,
        color: isDimmed ? slice.color.withValues(alpha: 0.36) : slice.color,
        isSelected: isSelected,
      ));
      start += fullSweep;
    }

    for (final arc in arcs) {
      if (arc.isSelected) continue;
      paint
        ..color = arc.color
        ..strokeWidth = baseStroke;
      canvas.drawArc(arcRect, arc.start, arc.sweep, false, paint);
    }
    for (final arc in arcs) {
      if (!arc.isSelected) continue;
      paint
        ..color = arc.color
        ..strokeWidth = selectedStroke;
      canvas.drawArc(arcRect, arc.start, arc.sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AssetCompositionDonutPainter old) {
    if (old.trackColor != trackColor ||
        old.selected != selected ||
        old.total != total ||
        old.slices.length != slices.length) {
      return true;
    }
    for (var i = 0; i < slices.length; i++) {
      if (old.slices[i].value != slices[i].value ||
          old.slices[i].color != slices[i].color) {
        return true;
      }
    }
    return false;
  }
}

class BeeAssetAccountToolbar extends StatelessWidget {
  const BeeAssetAccountToolbar(
      {super.key,
      required this.items,
      required this.value,
      required this.onChanged,
      required this.searchLabel,
      required this.onSearch,
      required this.orderLabel,
      required this.onOrder});
  final List<BeeSegment<String>> items;
  final String value, searchLabel, orderLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch, onOrder;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 13, bottom: 8),
      child: LayoutBuilder(builder: (context, bounds) {
        final tabs =
            BeeUnderlineTabs(items: items, value: value, onChanged: onChanged);
        final actions = Row(mainAxisSize: MainAxisSize.min, children: [
          BeeIconButton(
              label: searchLabel,
              icon: const BeeLineIcon('Search', size: 17),
              onPressed: onSearch),
          BeeIconButton(
              label: orderLabel,
              icon: const RotatedBox(
                  quarterTurns: 1,
                  child: BeeLineIcon('ArrowRightLeft', size: 17)),
              onPressed: onOrder)
        ]);
        return MediaQuery.textScalerOf(context).scale(13) > 16 &&
                bounds.maxWidth < 370
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                    tabs,
                    Align(alignment: Alignment.centerRight, child: actions)
                  ])
            : Row(children: [
                Expanded(child: tabs),
                const SizedBox(width: 4),
                actions
              ]);
      }));
}

/// Mini chart shared by the live asset page and Flutter component acceptance.
/// The host supplies the real series, selected month and formatted amount.
class BeeAssetTrendPreview extends StatelessWidget {
  const BeeAssetTrendPreview(
      {super.key,
      required this.values,
      required this.labels,
      required this.selected,
      required this.pointLabel,
      required this.amount,
      required this.hidden,
      required this.onSelected,
      required this.detailLabel,
      required this.onDetails});
  final List<double> values;
  final List<String> labels;
  final int selected;
  final String pointLabel, amount, detailLabel;
  final bool hidden;
  final ValueChanged<int> onSelected;
  final VoidCallback onDetails;
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Expanded(
              child: Text('$pointLabel · ${hidden ? '••••' : amount}',
                  maxLines: 2,
                  style: TextStyle(
                      fontSize: 10, color: Theme.of(context).hintColor))),
          BeeButton(
              label: detailLabel,
              compact: true,
              kind: BeeButtonKind.quiet,
              onPressed: onDetails)
        ]),
        SizedBox(
            height: 80,
            child: LayoutBuilder(
                builder: (context, bounds) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: values.isEmpty
                        ? null
                        : (details) => onSelected((details.localPosition.dx /
                                bounds.maxWidth *
                                (values.length - 1))
                            .round()
                            .clamp(0, values.length - 1)),
                    child: BeeLineChart(
                        values: values,
                        xLabels: labels,
                        highlightIndex: selected,
                        onSwipeLeft: () {},
                        onSwipeRight: () {},
                        showGrid: true,
                        showDots: false,
                        annotate: false,
                        hideAmounts: hidden,
                        themeColor: Theme.of(context).colorScheme.primary,
                        minimal: true,
                        interactive: false,
                        isDark: Theme.of(context).brightness == Brightness.dark,
                        whiteBg:
                            Theme.of(context).brightness != Brightness.dark))))
      ]);
}
