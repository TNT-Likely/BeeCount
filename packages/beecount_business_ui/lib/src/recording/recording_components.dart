import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

/// Recording navigation has no draft or repository ownership.
class RecordingHeader extends StatelessWidget {
  const RecordingHeader(
      {super.key,
      required this.labels,
      required this.selectedIndex,
      required this.onChanged,
      this.backLabel,
      this.onBack,
      this.moreLabel,
      this.onMore,
      this.height = 50})
      : assert(labels.length == 3);

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final String? backLabel;
  final VoidCallback? onBack;
  final String? moreLabel;
  final VoidCallback? onMore;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
      height: height,
      child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (onBack == null)
              const SizedBox(width: 44)
            else
              BeeIconButton(
                  label: backLabel ?? '',
                  icon: const BeeLineIcon('ChevronLeft', size: 22),
                  onPressed: onBack),
            Expanded(
                child: Align(
                    alignment: Alignment.bottomCenter,
                    heightFactor: 1,
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        child: BeeSegmented<int>(
                            dense: true,
                            items: [
                              for (var i = 0; i < labels.length; i++)
                                BeeSegment(i, labels[i])
                            ],
                            value: selectedIndex,
                            onChanged: onChanged)))),
            if (onMore == null)
              const SizedBox(width: 44)
            else
              BeeIconButton(
                  label: moreLabel ?? '',
                  icon: const BeeLineIcon('Ellipsis', size: 22),
                  onPressed: onMore),
          ])));
}

/// Keep both columns tight so a short value cannot leave trailing empty space.
class RecordingConversionSummary extends StatelessWidget {
  const RecordingConversionSummary(
      {super.key,
      required this.label,
      required this.value,
      required this.onTap,
      this.isError = false});
  final String label, value;
  final VoidCallback onTap;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final compactValue = label.isEmpty;
    final valueText = Text(value,
        key: const ValueKey('recording-conversion-value'),
        maxLines: 1,
        overflow: compactValue ? TextOverflow.visible : TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: TextStyle(
            fontSize: 12,
            height: 1.2,
            color: isError ? Theme.of(context).colorScheme.error : null));
    final valueRow = Row(
        mainAxisSize: label.isEmpty ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
              child: compactValue
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: valueText)
                  : valueText),
          const SizedBox(width: 4),
          BeeLineIcon('ChevronRight',
              key: const ValueKey('recording-conversion-chevron'),
              size: 13,
              color: Theme.of(context).hintColor),
        ]);
    return InkWell(
        onTap: onTap,
        child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 18),
            child: label.isEmpty
                ? valueRow
                : Row(children: [
                    Expanded(
                        child: Text(label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 11,
                                height: 1.2,
                                color: Theme.of(context).hintColor))),
                    const SizedBox(width: 8),
                    Expanded(flex: 2, child: valueRow),
                  ])));
  }
}

class RecordingAmountCard extends StatelessWidget {
  const RecordingAmountCard(
      {super.key,
      required this.currency,
      required this.ledger,
      required this.amount,
      required this.hint,
      required this.symbol,
      this.recordedAmountHint,
      this.conversion,
      this.compact = false,
      this.singleAuxiliaryRow = false});
  final Widget currency;
  final Widget ledger;
  final String amount;
  final String hint;
  final String symbol;
  final String? recordedAmountHint;
  final Widget? conversion;
  final bool compact;
  final bool singleAuxiliaryRow;

  @override
  Widget build(BuildContext context) {
    final amountLine = FittedBox(
        alignment: Alignment.centerLeft,
        fit: BoxFit.scaleDown,
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (!compact) ...[
                Text(symbol, style: const TextStyle(fontSize: 21)),
                const SizedBox(width: 6),
              ],
              Text(amount,
                  key: const ValueKey('recording-amount'),
                  maxLines: 1,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: compact ? 28 : 33,
                      fontWeight: FontWeight.w600)),
            ]));
    final hintText = recordedAmountHint ?? hint;
    final hintStyle = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(fontSize: 11, color: Theme.of(context).hintColor);
    // 常规提示直接缩放一屏完整可见；超长精确展开串（如 1e308）改用横向滚动避免缩到无法辨认。
    Widget buildHintContent(String text) {
      final child = Text(text, maxLines: 1, style: hintStyle);
      return text.length > 40
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal, child: child)
          : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: child);
    }

    return BeeSurface(
        padding: EdgeInsets.fromLTRB(compact ? 12 : 16, compact ? 0 : 9,
            compact ? 12 : 16, compact ? 0 : 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact)
              SizedBox(
                  height: 44,
                  child: Row(children: [
                    currency,
                    const SizedBox(width: 8),
                    Expanded(child: amountLine),
                    const SizedBox(width: 8),
                    ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 92),
                        child: ledger),
                  ]))
            else ...[
              SizedBox(
                  height: 32,
                  child: Row(children: [
                    currency,
                    const SizedBox(width: 12),
                    Expanded(child: ledger)
                  ])),
              SizedBox(height: 44, child: amountLine),
            ],
            if (singleAuxiliaryRow &&
                recordedAmountHint != null &&
                conversion != null)
              SizedBox(
                height: compact ? 18 : 30,
                child: Row(children: [
                  Expanded(
                      child: Align(
                          alignment: Alignment.centerLeft,
                          child: buildHintContent(recordedAmountHint!))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Align(
                          alignment: Alignment.centerRight,
                          child: conversion!)),
                ]),
              )
            else ...[
              if (recordedAmountHint != null ||
                  (!compact && conversion == null))
                SizedBox(
                  height: compact || conversion != null ? 18 : 30,
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: buildHintContent(hintText)),
                ),
              if (conversion != null)
                SizedBox(height: compact ? 18 : 30, child: conversion),
            ],
          ],
        ));
  }
}

/// Fixed form above the keypad. Slots keep data and editing in the host app.
class RecordingDetailsCard extends StatelessWidget {
  const RecordingDetailsCard(
      {super.key,
      required this.note,
      required this.date,
      required this.tags,
      required this.attachment,
      this.account,
      this.noteToggle,
      this.categoryAction,
      this.noteExpanded = true});
  final Widget note, date, tags, attachment;
  final Widget? account, noteToggle;
  final Widget? categoryAction;
  final bool noteExpanded;

  @override
  Widget build(BuildContext context) => BeeSurface(
      key: const ValueKey('recording-details'),
      borderRadius: BorderRadius.circular(noteExpanded ? 18 : 15),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (noteExpanded) ...[
          SizedBox(
              height: 44,
              child: Row(children: [
                Expanded(child: note),
                if (noteToggle != null) noteToggle!,
                attachment,
              ])),
          Divider(
              height: 1,
              thickness: .6,
              color: Theme.of(context).dividerColor.withValues(alpha: .2)),
        ],
        SizedBox(
            height: 44,
            child: Row(children: [
              if (!noteExpanded && noteToggle != null) noteToggle!,
              if (account != null) Expanded(child: account!),
              if (account != null || (!noteExpanded && noteToggle != null))
                const SizedBox(width: 4),
              if (categoryAction == null) date else Flexible(child: date),
              const SizedBox(width: 4),
              if (noteExpanded || account == null || categoryAction != null)
                Expanded(child: tags)
              else
                tags,
              if (!noteExpanded) attachment,
              if (categoryAction != null) categoryAction!,
            ])),
      ]));
}

/// The app resolves built-in/custom images; this tile only handles presentation.
class RecordingCategoryTile extends StatelessWidget {
  const RecordingCategoryTile(
      {super.key,
      required this.label,
      required this.icon,
      required this.onTap,
      this.selected = false,
      this.expanded = false,
      this.hasChildren = false,
      this.compact = false});
  final bool compact;
  final String label;
  final Widget icon;
  final VoidCallback? onTap;
  final bool selected;
  final bool expanded;
  final bool hasChildren;

  static const _iconExtent = 34.0;
  static const _labelGap = 4.0;
  static double _minimumHeight(bool compact) => compact ? 61 : 64;
  static double _verticalPadding(bool compact) => compact ? 3 : 6;
  static TextStyle? _labelStyle(
          BuildContext context, bool compact, bool selected) =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: compact ? 10 : 11,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400);

  static double heightFor(
    BuildContext context,
    String label, {
    required double width,
    required bool compact,
    bool selected = false,
  }) {
    final defaults = DefaultTextStyle.of(context);
    var style = defaults.style.merge(_labelStyle(context, compact, selected));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior: defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      maxLines: 1,
      ellipsis: '\u2026',
    )..layout(maxWidth: width);
    final height = _verticalPadding(compact) * 2 +
        _iconExtent +
        _labelGap +
        painter.height;
    painter.dispose();
    return height > _minimumHeight(compact) ? height : _minimumHeight(compact);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
        selected: selected,
        enabled: onTap != null,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: _minimumHeight(compact)),
              child: Padding(
                  padding:
                      EdgeInsets.symmetric(vertical: _verticalPadding(compact)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: _iconExtent,
                          height: _iconExtent,
                          decoration: BoxDecoration(
                              color: selected
                                  ? theme.colorScheme.primary
                                  : BeeCardTheme.of(context).soft,
                              borderRadius: BorderRadius.circular(12)),
                          child: Stack(children: [
                            Center(child: icon),
                            if (hasChildren)
                              Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Icon(
                                      expanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      size: 13,
                                      color: selected
                                          ? theme.colorScheme.onPrimary
                                          : theme
                                              .colorScheme.onSurfaceVariant)),
                          ])),
                      const SizedBox(height: _labelGap),
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _labelStyle(context, compact, selected)),
                    ],
                  ))),
        ));
  }
}

class RecordingSubcategoryChip extends StatelessWidget {
  const RecordingSubcategoryChip(
      {super.key,
      required this.label,
      required this.icon,
      required this.selected,
      required this.onTap,
      this.detail,
      this.inlineDetail,
      this.wrapLabel = false});
  final String label;
  final Widget icon;
  final bool selected;
  final String? detail;
  final String? inlineDetail;
  final bool wrapLabel;
  final VoidCallback? onTap;

  static TextStyle? _labelStyle(BuildContext context, bool selected) =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400);

  static TextSpan _labelText(
          BuildContext context, String label, String? inlineDetail,
          {TextStyle? style}) =>
      TextSpan(
        text: label,
        style: style,
        children: [
          if (inlineDetail != null)
            TextSpan(
              text: '\u00a0$inlineDetail',
              style:
                  TextStyle(fontSize: 10, color: Theme.of(context).hintColor),
            ),
        ],
      );

  /// Measures the same caption shown by the chip, including an inline detail.
  static TextPainter labelPainter(BuildContext context, String label,
      {String? inlineDetail, bool selected = false, int? maxLines}) {
    final defaults = DefaultTextStyle.of(context);
    var style = defaults.style.merge(_labelStyle(context, selected));
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return TextPainter(
      text: _labelText(context, label, inlineDetail, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textHeightBehavior: defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
      maxLines: maxLines,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detailText = detail;
    final labelRow = Row(mainAxisSize: MainAxisSize.min, children: [
      icon,
      const SizedBox(width: 5),
      Flexible(
          child: Text.rich(_labelText(context, label, inlineDetail),
              maxLines: wrapLabel ? null : 1,
              overflow:
                  wrapLabel ? TextOverflow.visible : TextOverflow.ellipsis,
              style: _labelStyle(context, selected))),
    ]);
    final content = detailText == null
        ? labelRow
        : Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              labelRow,
              const SizedBox(height: 2),
              Text(detailText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 10, height: 1.2, color: theme.hintColor)),
            ],
          );
    final radius = BorderRadius.circular(12);
    return Semantics(
      selected: selected,
      enabled: onTap != null,
      button: true,
      child: Material(
        color: selected ? BeeCardTheme.of(context).surface : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: wrapLabel ? 6 : 7, vertical: 7),
              child: content),
        ),
      ),
    );
  }
}

/// All four operators are directly available; calculation stays in the app.
class RecordingKeypad extends StatelessWidget {
  const RecordingKeypad(
      {super.key,
      required this.onDigit,
      required this.onOperator,
      required this.onBackspace,
      required this.onClear,
      required this.deleteLabel,
      this.compact = false});
  final bool compact;
  final ValueChanged<String> onDigit;
  final ValueChanged<String> onOperator;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BeeCardTheme.of(context);
    const keys = [
      '7',
      '8',
      '9',
      '÷',
      '4',
      '5',
      '6',
      '×',
      '1',
      '2',
      '3',
      '-',
      '.',
      '0',
      '⌫',
      '+'
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final defaultKeyHeight = compact ? 44.0 : 46.0;
      final keyHeight = constraints.hasBoundedHeight
          ? ((constraints.maxHeight - 15.0) / 4.0)
              .clamp(32.0, defaultKeyHeight)
          : defaultKeyHeight;
      final compactFont = keyHeight < 38.0;
      return Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
              4,
              (row) => Padding(
                    padding: EdgeInsets.only(bottom: row == 3 ? 0 : 5),
                    child: Row(
                        children: List.generate(4, (column) {
                      final value = keys[row * 4 + column];
                      final op = column == 3;
                      return Expanded(
                          child: Padding(
                        padding: EdgeInsets.only(right: column == 3 ? 0 : 5),
                        child: Semantics(
                          label: value == '⌫' ? deleteLabel : value,
                          excludeSemantics: true,
                          onTap: () => value == '⌫'
                              ? onBackspace()
                              : op
                                  ? onOperator(value)
                                  : onDigit(value),
                          onLongPress: value == '⌫' ? onClear : null,
                          button: true,
                          child: Material(
                            color: op
                                ? Color.alphaBlend(
                                    theme.colorScheme.primary
                                        .withValues(alpha: .12),
                                    colors.surface)
                                : colors.surface,
                            elevation: .3,
                            shadowColor: Colors.black.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              key: ValueKey('recording-key-$value'),
                              borderRadius: BorderRadius.circular(12),
                              onLongPress: value == '⌫' ? onClear : null,
                              onTap: () => value == '⌫'
                                  ? onBackspace()
                                  : op
                                      ? onOperator(value)
                                      : onDigit(value),
                              child: SizedBox(
                                  height: keyHeight,
                                  child: Center(
                                      child: value == '⌫'
                                          ? BeeLineIcon('Delete',
                                              size: compactFont ? 18 : 20)
                                          : Text(value == '-' ? '−' : value,
                                              style: TextStyle(
                                                  color: op
                                                      ? Color.lerp(
                                                          theme.colorScheme
                                                              .primary,
                                                          theme.colorScheme
                                                              .onSurface,
                                                          .42)
                                                      : theme.colorScheme
                                                          .onSurface,
                                                  fontSize: compactFont
                                                      ? (op ? 21 : 19)
                                                      : (op
                                                          ? 25
                                                          : compact
                                                              ? 23
                                                              : 24),
                                                  fontWeight:
                                                      FontWeight.w500)))),
                            ),
                          ),
                        ),
                      ));
                    })),
                  )));
    });
  }
}
