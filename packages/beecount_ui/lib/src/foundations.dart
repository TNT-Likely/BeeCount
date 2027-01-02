import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../beecount_ui.dart';

abstract final class BeeUiTokens {
  static const pageInset = 17.0;
  static const cardRadius = 22.0;
  static const controlRadius = 13.0;
  static const buttonRadius = 15.0;
  static const sheetRadius = 25.0;
  static const touchTarget = 44.0;
  static const spaces = [4.0, 6.0, 8.0, 12.0, 16.0, 20.0, 24.0, 32.0];
}

// Material stores the canvas separately from its color scheme. Floating
// surfaces (including Flutter's default reorder proxy) must stay opaque,
// even when a skin uses translucent cards on the underlying page.
ColorScheme _materialColors(BeeCardTheme cards, Brightness brightness,
    Color accent, Color ink, Color onAccent,
    {ColorScheme? host}) {
  final dark = brightness == Brightness.dark;
  return ColorScheme.fromSeed(
    brightness: brightness,
    seedColor: accent,
    primary: accent,
    onPrimary: onAccent,
    primaryContainer:
        Color.alphaBlend(accent.withValues(alpha: .16), cards.soft),
    onPrimaryContainer: ink,
    secondary: host?.secondary,
    onSecondary: host?.onSecondary,
    secondaryContainer: cards.soft,
    onSecondaryContainer: ink,
    surface: cards.overlay,
    onSurface: ink,
    onSurfaceVariant:
        Color.alphaBlend(ink.withValues(alpha: .68), cards.overlay),
    surfaceTint: Colors.transparent,
    surfaceDim: dark ? cards.canvas : cards.divider,
    surfaceBright: dark ? cards.divider : cards.overlay,
    surfaceContainerLowest: dark ? cards.canvas : cards.overlay,
    surfaceContainerLow: dark ? cards.overlay : cards.canvas,
    surfaceContainer: cards.soft,
    surfaceContainerHigh: Color.lerp(cards.soft, cards.divider, .5),
    surfaceContainerHighest: cards.divider,
    outlineVariant: cards.divider,
    error: host?.error,
    onError: host?.onError,
    errorContainer: host?.errorContainer,
    onErrorContainer: host?.onErrorContainer,
  );
}

/// Theme is assembled by the host; semantic tag/finance colors stay independent.
ThemeData beeTheme(
    {Brightness brightness = Brightness.light,
    Color accent = const Color(0xfffacb16)}) {
  final cards = BeeCardTheme.fromBrightness(brightness);
  final scheme = _materialColors(
      cards,
      brightness,
      accent,
      brightness == Brightness.light
          ? const Color(0xff262829)
          : const Color(0xffe5e7eb),
      ThemeData.estimateBrightnessForColor(accent) == Brightness.light
          ? const Color(0xff262829)
          : Colors.white);
  return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      canvasColor: cards.overlay,
      scaffoldBackgroundColor: cards.canvas,
      progressIndicatorTheme: ProgressIndicatorThemeData(
          color: accent,
          linearTrackColor: cards.soft,
          circularTrackColor: cards.soft,
          refreshBackgroundColor: cards.surface),
      appBarTheme: AppBarTheme(
          backgroundColor: cards.canvas, surfaceTintColor: Colors.transparent),
      navigationBarTheme: NavigationBarThemeData(
          backgroundColor: cards.surface,
          indicatorColor: accent.withValues(alpha: .16)),
      extensions: [cards],
      dividerColor: cards.divider,
      dividerTheme: DividerThemeData(color: cards.divider, thickness: .6),
      inputDecorationTheme: InputDecorationTheme(
          labelStyle: TextStyle(color: scheme.onSurfaceVariant),
          floatingLabelStyle:
              TextStyle(color: Color.lerp(accent, scheme.onSurface, .6)),
          filled: true,
          fillColor: cards.soft,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none)),
      textTheme: ThemeData(brightness: brightness)
          .textTheme
          .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface));
}

enum BeeButtonKind { primary, secondary, quiet, danger }

class BeeButton extends StatelessWidget {
  const BeeButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.icon,
      this.kind = BeeButtonKind.primary,
      this.loading = false,
      this.autofocus = false,
      this.compact = false});
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final BeeButtonKind kind;
  final bool loading, compact, autofocus;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = switch (kind) {
      BeeButtonKind.primary => scheme.primary,
      BeeButtonKind.secondary => BeeCardTheme.of(context).soft,
      BeeButtonKind.quiet => Colors.transparent,
      BeeButtonKind.danger => scheme.errorContainer
    };
    final fg = switch (kind) {
      BeeButtonKind.primary => scheme.onPrimary,
      BeeButtonKind.danger => scheme.onErrorContainer,
      _ => scheme.onSurface
    };
    return Semantics(
        liveRegion: loading,
        button: true,
        enabled: !loading && onPressed != null,
        child: FilledButton(
            autofocus: autofocus,
            onPressed: loading ? null : onPressed,
            style: FilledButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                iconColor: fg,
                disabledIconColor:
                    loading ? fg : scheme.onSurface.withValues(alpha: .35),
                minimumSize: const Size(44, 44),
                disabledBackgroundColor:
                    loading ? bg : BeeCardTheme.of(context).soft,
                disabledForegroundColor:
                    loading ? fg : scheme.onSurface.withValues(alpha: .35),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: compact ? 11 : 13, fontWeight: FontWeight.w500),
                padding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 16, vertical: compact ? 4 : 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (loading)
                SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg))
              else if (icon != null)
                icon!,
              if (loading || icon != null) const SizedBox(width: 7),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ])));
  }
}

class BeeField extends StatelessWidget {
  const BeeField(
      {super.key,
      required this.label,
      this.showLabel = true,
      this.controller,
      this.initialValue,
      this.prefixText,
      this.suffixText,
      this.hintStyle,
      this.prefixIconConstraints,
      this.inline = false,
      this.textAlign = TextAlign.start,
      this.textCapitalization = TextCapitalization.none,
      this.contentPadding,
      this.minHeight,
      this.showCounter = true,
      this.onEditingComplete,
      this.hint,
      this.helper,
      this.error,
      this.enabled = true,
      this.obscure = false,
      this.onChanged,
      this.keyboardType,
      this.maxLength,
      this.maxLines = 1,
      this.minLines,
      this.textStyle,
      this.readOnly = false,
      this.autofocus = false,
      this.focusNode,
      this.prefixIcon,
      this.suffixIcon,
      this.validator,
      this.onSaved,
      this.onSubmitted,
      this.textInputAction,
      this.inputFormatters,
      this.autovalidateMode = AutovalidateMode.disabled});
  final String label;
  final TextEditingController? controller;
  final String? hint, helper, error, initialValue, prefixText, suffixText;
  final bool inline, showCounter;
  final TextStyle? hintStyle;
  final TextAlign textAlign;
  final TextCapitalization textCapitalization;
  final BoxConstraints? prefixIconConstraints;
  final EdgeInsetsGeometry? contentPadding;
  final double? minHeight;
  final VoidCallback? onEditingComplete;
  final bool enabled, obscure, showLabel;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final int? minLines;
  final TextStyle? textStyle;
  final bool readOnly, autofocus;
  final FocusNode? focusNode;
  final Widget? prefixIcon, suffixIcon;
  final FormFieldValidator<String>? validator;
  final FormFieldSetter<String>? onSaved;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode autovalidateMode;
  @override
  Widget build(BuildContext context) => Semantics(
      container: true,
      label: showLabel ? null : label,
      child: TextFormField(
          controller: controller,
          initialValue: initialValue,
          onEditingComplete: onEditingComplete,
          textAlign: textAlign,
          textCapitalization: textCapitalization,
          readOnly: readOnly,
          autofocus: autofocus,
          focusNode: focusNode,
          validator: validator,
          onSaved: onSaved,
          onFieldSubmitted: onSubmitted,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          autovalidateMode: autovalidateMode,
          enabled: enabled,
          obscureText: obscure,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLength: maxLength,
          maxLines: maxLines,
          minLines: minLines,
          style: textStyle ?? const TextStyle(fontSize: 13),
          decoration: InputDecoration(
              prefixText: prefixText,
              suffixText: suffixText,
              helperMaxLines: 3,
              errorMaxLines: 3,
              hintStyle: hintStyle,
              constraints: minHeight == null
                  ? null
                  : BoxConstraints(minHeight: minHeight!),
              counterText: showCounter ? null : '',
              isDense: inline,
              prefixIconConstraints: prefixIconConstraints,
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              labelText: showLabel ? label : null,
              floatingLabelBehavior: FloatingLabelBehavior.always,
              labelStyle: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              floatingLabelStyle: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              contentPadding: contentPadding ??
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              hintText: hint,
              hintMaxLines: inline ? 1 : null,
              helperText: helper,
              errorText: error,
              filled: !inline,
              fillColor: inline ? null : BeeCardTheme.of(context).soft,
              border: inline ? InputBorder.none : null,
              disabledBorder: inline ? InputBorder.none : null,
              enabledBorder: inline
                  ? InputBorder.none
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none),
              focusedBorder: inline
                  ? InputBorder.none
                  : OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 1.2)))));
}

class BeeSegment<T> {
  const BeeSegment(this.value, this.label, {this.enabled = true});
  final bool enabled;
  final T value;
  final String label;
}

class BeeSegmented<T> extends StatelessWidget {
  const BeeSegmented(
      {super.key,
      required this.items,
      required this.value,
      required this.onChanged,
      this.dense = false,
      this.scrollController});
  final List<BeeSegment<T>> items;
  final T value;
  final ValueChanged<T>? onChanged;

  /// Compact editor toolbars keep the same selection style in a 42px track.
  final bool dense;
  final ScrollController? scrollController;
  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, bounds) {
        final style =
            Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 13);
        double widest = 0;
        for (final item in items) {
          final painter = TextPainter(
              text: TextSpan(text: item.label, style: style),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context))
            ..layout();
          if (painter.width > widest) widest = painter.width;
          painter.dispose();
        }
        final compactEqual = items.length >= 4 &&
            bounds.hasBoundedWidth &&
            (widest + 24) * items.length + 8 > bounds.maxWidth &&
            (widest + 12) * items.length + 8 <= bounds.maxWidth;
        final horizontalPad = compactEqual ? 6.0 : 12.0;
        final equal = bounds.hasBoundedWidth &&
            (widest + horizontalPad * 2) * items.length + 8 <= bounds.maxWidth;
        Widget segment(BeeSegment<T> item) {
          final enabled = onChanged != null && item.enabled;
          return Semantics(
              selected: item.value == value,
              enabled: enabled,
              inMutuallyExclusiveGroup: true,
              child: Opacity(
                  opacity: enabled ? 1 : .45,
                  child: Material(
                      color: item.value == value
                          ? BeeCardTheme.of(context).surface
                          : Colors.transparent,
                      elevation: dense && item.value == value ? 1 : 0,
                      shadowColor: Colors.black12,
                      borderRadius: BorderRadius.circular(9),
                      child: InkWell(
                          splashFactory: NoSplash.splashFactory,
                          highlightColor: Colors.transparent,
                          onTap: enabled ? () => onChanged!(item.value) : null,
                          borderRadius: BorderRadius.circular(9),
                          child: ConstrainedBox(
                              constraints:
                                  BoxConstraints(minHeight: dense ? 34 : 44),
                              child: Center(
                                  child: Padding(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: horizontalPad,
                                          vertical: dense ? 0 : 8),
                                      child: Text(item.label,
                                          style: dense
                                              ? style.copyWith(
                                                  fontWeight:
                                                      item.value == value
                                                          ? FontWeight.w500
                                                          : FontWeight.w400,
                                                  color: item.value == value
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .onSurface
                                                      : Theme.of(context)
                                                          .hintColor)
                                              : style,
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow.ellipsis))))))));
        }

        final row = Row(
            mainAxisSize: equal ? MainAxisSize.max : MainAxisSize.min,
            children: items
                .map((item) => equal
                    ? Expanded(child: segment(item))
                    : ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth: bounds.hasBoundedWidth
                                ? bounds.maxWidth - 8
                                : double.infinity),
                        child: IntrinsicWidth(child: segment(item))))
                .toList());
        return DecoratedBox(
            decoration: BoxDecoration(
                color: BeeCardTheme.of(context).soft,
                borderRadius: BorderRadius.circular(13)),
            child: Padding(
                padding: const EdgeInsets.all(4),
                child: equal
                    ? row
                    : SingleChildScrollView(
                        controller: scrollController,
                        scrollDirection: Axis.horizontal,
                        child: row)));
      });
}

class BeeMenuRow extends StatelessWidget {
  const BeeMenuRow(
      {super.key,
      required this.title,
      this.subtitle,
      this.leading,
      this.trailing,
      this.onTap,
      this.onLongPress,
      this.enabled = true,
      this.selected = false,
      this.danger = false,
      this.divider = false});
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap, onLongPress;
  final bool enabled, selected, danger, divider;
  @override
  Widget build(BuildContext context) => Semantics(
      container: true,
      button: onTap != null || onLongPress != null,
      selected: selected,
      enabled: enabled,
      child: Opacity(
          opacity: enabled ? 1 : .45,
          child: InkWell(
              onTap: enabled ? onTap : null,
              onLongPress: enabled ? onLongPress : null,
              child: Container(
                  constraints: const BoxConstraints(minHeight: 53),
                  decoration: BoxDecoration(
                      border: divider
                          ? Border(
                              bottom: BorderSide(
                                  color: Theme.of(context).dividerColor,
                                  width: .6))
                          : null),
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  child: Row(children: [
                    if (leading != null) ...[
                      SizedBox(width: 28, child: leading!),
                      const SizedBox(width: 10)
                    ],
                    Expanded(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(title,
                              style: TextStyle(
                                  fontSize: 14,
                                  color: danger
                                      ? Theme.of(context).colorScheme.error
                                      : null)),
                          if (subtitle != null)
                            Text(subtitle!,
                                style: TextStyle(
                                    fontSize: 11,
                                    color: Theme.of(context).hintColor)),
                        ])),
                    const SizedBox(width: 8),
                    if (trailing != null)
                      trailing!
                    else if (selected)
                      const BeeLineIcon('Check', size: 18)
                    else if (onTap != null)
                      const BeeLineIcon('ChevronRight', size: 16),
                  ])))));
}

/// Quiet label above a settings or information group.
class BeeSectionLabel extends StatelessWidget {
  const BeeSectionLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
      child: Text(label,
          style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)));
}

class BeeSection extends StatelessWidget {
  const BeeSection(
      {super.key, required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
            child: Row(children: [
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600))),
              if (action != null) action!
            ])),
        child,
      ]);
}

enum BeeTone { neutral, success, warning, error, busy }

Color beeToneColor(BuildContext context, BeeTone tone) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (tone) {
    BeeTone.success => dark ? const Color(0xff8bd4aa) : const Color(0xff38845c),
    BeeTone.warning => dark ? const Color(0xfff5d580) : const Color(0xff88620c),
    BeeTone.error => dark ? const Color(0xffffb3b3) : const Color(0xffb54242),
    _ => Theme.of(context).colorScheme.onSurface
  };
}

class BeeStatus extends StatelessWidget {
  const BeeStatus(
      {super.key,
      required this.label,
      this.detail,
      this.tone = BeeTone.neutral,
      this.action,
      this.icon,
      this.onDismiss,
      this.dismissLabel,
      this.detailMaxLines,
      this.detailOverflow});
  final String label;
  final String? detail;

  /// Detail line limit; null keeps the existing wrapping behavior.
  final int? detailMaxLines;
  final TextOverflow? detailOverflow;
  final BeeTone tone;
  final Widget? action, icon;
  final VoidCallback? onDismiss;
  final String? dismissLabel;
  @override
  Widget build(BuildContext context) {
    final color = beeToneColor(context, tone);
    return Semantics(
        liveRegion: true,
        child: Row(children: [
          if (icon != null)
            icon!
          else if (tone == BeeTone.busy)
            const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2))
          else
            BeeLineIcon(
                switch (tone) {
                  BeeTone.success => 'CircleCheck',
                  BeeTone.error => 'CircleAlert',
                  _ => 'Info'
                },
                color: color,
                size: 20),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 13,
                        height: 1.5)),
                if (detail != null)
                  Text(detail!,
                      maxLines: detailMaxLines,
                      overflow: detailOverflow,
                      style: TextStyle(
                          fontSize: 11, color: Theme.of(context).hintColor))
              ])),
          if (action != null) action!,
          if (onDismiss != null)
            BeeIconButton(
                label: dismissLabel ??
                    MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const BeeLineIcon('X', size: 16),
                onPressed: onDismiss),
        ]));
  }
}

class BeeEmptyState extends StatelessWidget {
  const BeeEmptyState(
      {super.key, required this.title, this.message, this.icon, this.action});
  final String title;
  final String? message;
  final Widget? icon, action;
  @override
  Widget build(BuildContext context) {
    final content = Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          icon ?? const BeeLineIcon('ReceiptText', size: 36),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16)),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!,
                textAlign: TextAlign.center,
                style:
                    TextStyle(color: Theme.of(context).hintColor, fontSize: 12))
          ],
          if (action != null) ...[const SizedBox(height: 12), action!],
        ]));
    return LayoutBuilder(builder: (context, constraints) {
      if (!constraints.hasBoundedHeight) return content;
      return SingleChildScrollView(
          child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(child: content)));
    });
  }
}

class BeeProgress extends StatelessWidget {
  const BeeProgress(
      {super.key,
      required this.value,
      required this.label,
      this.trailing,
      this.semanticsLabel})
      : _bar = false,
        height = 5,
        color = null,
        trackColor = null;
  const BeeProgress.bar(
      {super.key,
      this.value,
      this.semanticsLabel,
      this.height = 2,
      this.color,
      this.trackColor})
      : _bar = true,
        label = '',
        trailing = null;
  final bool _bar;
  final double height;
  final Color? color, trackColor;
  final double? value;
  final String label;
  final String? trailing;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) => Column(children: [
        if (!_bar) ...[
          Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
            if (trailing != null)
              Text(trailing!, style: const TextStyle(fontSize: 12))
          ]),
          const SizedBox(height: 8),
        ],
        LinearProgressIndicator(
            color: color ?? Theme.of(context).colorScheme.primary,
            backgroundColor: trackColor ?? BeeCardTheme.of(context).soft,
            value: value == null
                ? null
                : value!.isFinite
                    ? value!.clamp(0, 1)
                    : 0,
            semanticsLabel: semanticsLabel ?? label,
            borderRadius: BorderRadius.circular(4),
            minHeight: height)
      ]);
}

class BeeSheet extends StatelessWidget {
  const BeeSheet(
      {super.key,
      required this.title,
      required this.child,
      this.footer,
      this.onClose});
  final String title;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onClose;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentCards = BeeCardTheme.ofTheme(theme);
    final cards = currentCards.surface.a < 1 || currentCards.soft.a < 1
        ? BeeCardTheme.fromBrightness(theme.brightness)
        : currentCards;
    final sheetTheme = identical(cards, currentCards)
        ? theme
        : theme.copyWith(
            dividerColor: cards.divider,
            dividerTheme: theme.dividerTheme.copyWith(color: cards.divider),
            extensions: [
              ...theme.extensions.values.where((e) => e is! BeeCardTheme),
              cards,
            ],
          );
    return Theme(
        data: sheetTheme,
        child: SafeArea(
            top: false,
            child: Padding(
                padding: EdgeInsets.fromLTRB(
                    20, 10, 20, 12 + MediaQuery.viewInsetsOf(context).bottom),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                          child: Container(
                              width: 32,
                              height: 4,
                              decoration: BoxDecoration(
                                  color: sheetTheme.dividerColor,
                                  borderRadius: BorderRadius.circular(2)))),
                      Row(children: [
                        Expanded(
                            child: Text(title,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600))),
                        CloseButton(onPressed: onClose)
                      ]),
                      Flexible(child: child),
                      if (footer != null) ...[
                        const SizedBox(height: 12),
                        footer!
                      ],
                    ]))));
  }
}

Future<T?> showBeeSheet<T>(BuildContext context,
        {required String title, required Widget child, Widget? footer}) =>
    showBeeSheetRoute<T>(context,
        builder: (_) => BeeSheet(title: title, footer: footer, child: child));

/// For stateful pickers that already own a BeeSheet and its draft.
Future<T?> showBeeSheetRoute<T>(BuildContext context,
    {required WidgetBuilder builder,
    bool draggable = true,
    bool showHandle = false,
    double? maxWidth}) {
  FocusManager.instance.primaryFocus?.unfocus();
  const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)));
  return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      enableDrag: draggable,
      showDragHandle: showHandle,
      useSafeArea: true,
      backgroundColor: BeeCardTheme.of(context).overlay,
      constraints: BoxConstraints(
          maxWidth: maxWidth ?? double.infinity,
          maxHeight: MediaQuery.sizeOf(context).height * .9),
      shape: shape,
      // The route keeps its opening color. Paint the current surface on its
      // Material so an already visible sheet follows the theme of its contents.
      builder: (sheetContext) => Ink(
          decoration: ShapeDecoration(
              shape: shape, color: BeeCardTheme.of(sheetContext).overlay),
          child: builder(sheetContext)));
}

/// The host keeps the selected value; a sheet can hold a draft until Confirm.
class BeeWheel<T> extends StatefulWidget {
  const BeeWheel(
      {super.key,
      required this.values,
      required this.value,
      required this.label,
      required this.onChanged});
  final List<T> values;
  final T value;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  @override
  State<BeeWheel<T>> createState() => _BeeWheelState<T>();
}

class _BeeWheelState<T> extends State<BeeWheel<T>> {
  late FixedExtentScrollController controller;
  int get index => widget.values.isEmpty
      ? 0
      : widget.values.indexOf(widget.value).clamp(0, widget.values.length - 1);
  @override
  void initState() {
    super.initState();
    controller = FixedExtentScrollController(initialItem: index);
  }

  bool _syncing = false;
  @override
  void didUpdateWidget(covariant BeeWheel<T> old) {
    super.didUpdateWidget(old);
    if (widget.values.isNotEmpty &&
        controller.hasClients &&
        controller.selectedItem != index) {
      _syncing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (controller.hasClients) controller.jumpToItem(index);
        _syncing = false;
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _move(int delta) {
    if (!controller.hasClients || widget.values.isEmpty) return;
    final target =
        (controller.selectedItem + delta).clamp(0, widget.values.length - 1);
    controller.animateToItem(target,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 150),
        curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) => widget.values.isEmpty
      ? const SizedBox.shrink()
      : SizedBox(
          height: 220,
          child: Focus(
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    _move(1);
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    _move(-1);
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: CupertinoPicker(
                  scrollController: controller,
                  itemExtent: 44,
                  onSelectedItemChanged: (i) {
                    if (!_syncing && widget.values[i] != widget.value) {
                      widget.onChanged(widget.values[i]);
                    }
                  },
                  children: widget.values
                      .asMap()
                      .entries
                      .map((e) => GestureDetector(
                          onTap: () => controller.animateToItem(e.key,
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 150),
                              curve: Curves.easeOut),
                          child: Center(
                              child: Text(widget.label(e.value),
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface)))))
                      .toList())));
}

class BeeNavItem {
  const BeeNavItem({required this.label, required this.icon});
  final String label;
  final Widget icon;
}

class BeeBottomBar extends StatelessWidget {
  const BeeBottomBar(
      {super.key,
      required this.items,
      required this.index,
      required this.onChanged,
      this.onRecordLongPress});
  final List<BeeNavItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback? onRecordLongPress;
  @override
  Widget build(BuildContext context) => SafeArea(
      top: false,
      child: Padding(
          padding: const EdgeInsets.fromLTRB(17, 6, 17, 8),
          child: Material(
              color: BeeCardTheme.of(context).surface,
              borderRadius: BorderRadius.circular(30),
              child: Row(
                  children: items
                      .asMap()
                      .entries
                      .map((e) => Expanded(
                          child: Semantics(
                              selected: e.key == index,
                              child: InkWell(
                                  splashFactory: NoSplash.splashFactory,
                                  highlightColor: Colors.transparent,
                                  onTap: () => onChanged(e.key),
                                  onLongPress: e.key == items.length ~/ 2
                                      ? onRecordLongPress
                                      : null,
                                  borderRadius: BorderRadius.circular(28),
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            e.value.icon,
                                            const SizedBox(height: 2),
                                            Text(e.value.label,
                                                style: TextStyle(
                                                    fontSize: 10,
                                                    color: e.key == index
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .primary
                                                        : null))
                                          ]))))))
                      .toList()))));
}

/// Shared by the real App and component previews; the source keeps platform typography.
ThemeData applyBeeCardTheme(ThemeData source) {
  final cards = BeeCardTheme.fromBrightness(source.brightness);
  final contrast =
      ThemeData.estimateBrightnessForColor(source.colorScheme.primary) ==
              Brightness.light
          ? const Color(0xff25282c)
          : Colors.white;
  return source.copyWith(
    canvasColor: cards.overlay,
    cardColor: cards.overlay,
    scaffoldBackgroundColor: cards.canvas,
    dividerColor: cards.divider,
    dividerTheme:
        source.dividerTheme.copyWith(color: cards.divider, thickness: .6),
    extensions: [
      ...source.extensions.values.where((e) => e is! BeeCardTheme),
      cards
    ],
    colorScheme: _materialColors(cards, source.brightness,
        source.colorScheme.primary, source.colorScheme.onSurface, contrast,
        host: source.colorScheme),
    progressIndicatorTheme: ProgressIndicatorThemeData(
        color: source.colorScheme.primary,
        linearTrackColor: cards.soft,
        circularTrackColor: cards.soft,
        refreshBackgroundColor: cards.surface),
    appBarTheme: source.appBarTheme.copyWith(
        backgroundColor: cards.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: source.colorScheme.primary,
            foregroundColor: contrast,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15)))),
    cardTheme: source.cardTheme.copyWith(
        color: cards.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
    dialogTheme: source.dialogTheme.copyWith(
        backgroundColor: cards.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
  );
}
