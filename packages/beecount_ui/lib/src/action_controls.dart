import 'package:flutter/material.dart';

import '../beecount_ui.dart';

/// A low-emphasis action inside a header, tile or toolbar. The child can
/// include an amount or status indicator alongside its label.
class BeeInlineAction extends StatelessWidget {
  const BeeInlineAction(
      {super.key,
      required this.child,
      required this.onPressed,
      this.danger = false,
      this.accent = false,
      this.icon,
      this.tone,
      this.autofocus = false,
      this.compact = false});

  final Widget child;
  final VoidCallback? onPressed;
  final bool danger, autofocus, compact, accent;
  final Widget? icon;
  final BeeTone? tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TextButton(
      autofocus: autofocus,
      onPressed: onPressed,
      style: TextButton.styleFrom(
          foregroundColor: danger
              ? scheme.error
              : tone != null
                  ? beeToneColor(context, tone!)
                  : accent
                      ? Color.lerp(scheme.primary, scheme.onSurface, .4)
                      : scheme.onSurface,
          disabledForegroundColor: scheme.onSurface.withValues(alpha: .38),
          backgroundColor: Colors.transparent,
          minimumSize:
              const Size(BeeUiTokens.touchTarget, BeeUiTokens.touchTarget),
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 4 : 10, vertical: compact ? 2 : 6),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(BeeUiTokens.controlRadius)),
          textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: compact ? 12 : 13, fontWeight: FontWeight.w500)),
      child: icon == null
          ? child
          : Row(mainAxisSize: MainAxisSize.min, children: [
              icon!,
              const SizedBox(width: 6),
              Flexible(child: child)
            ]),
    );
  }
}

/// Consistent key geometry for the PIN and recording keypads. The host
/// supplies the already localized digit, label or accessible icon.
class BeeKeypadButton extends StatelessWidget {
  const BeeKeypadButton(
      {super.key,
      required this.child,
      required this.onPressed,
      this.pin = false,
      this.background,
      this.foreground});
  final Widget child;
  final VoidCallback? onPressed;
  final Color? background, foreground;
  final bool pin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = BeeCardTheme.of(context).surface;
    final ink = foreground ?? theme.colorScheme.onSurface;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.square(BeeUiTokens.touchTarget),
        padding:
            pin ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 8),
        backgroundColor: background ?? surface,
        foregroundColor: ink,
        iconColor: ink,
        disabledIconColor: theme.hintColor,
        disabledBackgroundColor: background?.withValues(alpha: .45) ?? surface,
        disabledForegroundColor: theme.hintColor,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(pin ? 17 : 12)),
      ),
      child: child,
    );
  }
}

/// Inline and partial loading. Retain the parent's allocated size, for
/// example a small icon slot or a determinate budget ring.
class BeeSpinner extends StatelessWidget {
  const BeeSpinner(
      {super.key,
      this.value,
      this.color,
      this.trackColor,
      this.strokeWidth = 2.5,
      this.label});
  final double? value;
  final Color? color, trackColor;
  final double strokeWidth;
  final String? label;

  @override
  Widget build(BuildContext context) => SizedBox.square(
      dimension: 24,
      child: CircularProgressIndicator(
        value: value == null
            ? null
            : value!.isFinite
                ? value!.clamp(0, 1)
                : 0,
        color: color ?? Theme.of(context).colorScheme.primary,
        backgroundColor: trackColor ??
            (value == null ? null : BeeCardTheme.of(context).soft),
        strokeWidth: strokeWidth,
        strokeCap: StrokeCap.round,
        semanticsLabel: label,
      ));
}

/// A transient action needs its own lifetime. A plain Bee toast dismisses
/// without exposing an action to keyboard and screen-reader users.
void showBeeUndo(BuildContext context,
    {required String message,
    required String undoLabel,
    required VoidCallback onUndo,
    Duration duration = const Duration(seconds: 8)}) {
  final colors = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeUiTokens.controlRadius)),
    backgroundColor: colors.inverseSurface,
    content: Text(message,
        style: TextStyle(color: colors.onInverseSurface, fontSize: 13)),
    duration: duration,
    action: SnackBarAction(
        label: undoLabel, textColor: colors.inversePrimary, onPressed: onUndo),
  ));
}
