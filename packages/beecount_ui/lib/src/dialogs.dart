import 'package:flutter/material.dart';
import '../beecount_ui.dart';

/// Edge-to-edge media or a custom panel (receipt, share card or progress).
/// The content owns its scrolling and actions. Use BeeDialog for prompts.
class BeeDialogFrame extends StatelessWidget {
  const BeeDialogFrame(
      {super.key,
      required this.child,
      this.background,
      this.inset = const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      this.fullscreen = false});
  final Widget child;
  final Color? background;
  final EdgeInsets inset;
  final bool fullscreen;
  @override
  Widget build(BuildContext context) {
    final color = background ?? BeeCardTheme.of(context).overlay;
    if (fullscreen) {
      return Dialog.fullscreen(backgroundColor: color, child: child);
    }
    return Dialog(
      backgroundColor: color,
      insetPadding: inset,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      clipBehavior: color.a == 0 ? Clip.none : Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
      child: child,
    );
  }
}

/// Card design dialog: 20 outer / 18 inner spacing, compact 16px header,
/// independently scrolling content, equal-width actions, no Material tint.
class BeeDialog extends StatelessWidget {
  const BeeDialog(
      {super.key,
      this.title,
      this.content,
      this.actions = const [],
      this.showClose = true,
      this.stackActions = false});
  final Widget? title;
  final Widget? content;
  final List<Widget> actions;
  final bool showClose, stackActions;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentCards = BeeCardTheme.ofTheme(theme);
    final cards = currentCards.surface.a < 1 || currentCards.soft.a < 1
        ? BeeCardTheme.fromBrightness(theme.brightness)
        : currentCards;
    final dialogTheme = identical(cards, currentCards)
        ? theme
        : theme.copyWith(
            dividerColor: cards.divider,
            dividerTheme: theme.dividerTheme.copyWith(color: cards.divider),
            extensions: [
              ...theme.extensions.values.where((e) => e is! BeeCardTheme),
              cards,
            ],
          );
    final accent = dialogTheme.colorScheme.primary;
    final foreground =
        ThemeData.estimateBrightnessForColor(accent) == Brightness.light
            ? const Color(0xff262829)
            : Colors.white;
    final actionTheme = dialogTheme.copyWith(
        colorScheme: dialogTheme.colorScheme.copyWith(onPrimary: foreground),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: foreground,
                minimumSize: const Size(44, 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                textStyle: dialogTheme.textTheme.labelLarge
                    ?.copyWith(fontSize: 13, fontWeight: FontWeight.w500),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13)))),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
                backgroundColor: cards.soft,
                foregroundColor: dialogTheme.colorScheme.onSurface,
                minimumSize: const Size(44, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13)))));
    return Theme(
        data: dialogTheme,
        child: Dialog(
            backgroundColor: cards.overlay,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
            child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth: 360,
                    maxHeight: MediaQuery.sizeOf(context).height * .85),
                child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (title != null || showClose)
                            Row(children: [
                              Expanded(
                                  child: DefaultTextStyle.merge(
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: dialogTheme
                                              .colorScheme.onSurface),
                                      child: title ?? const SizedBox.shrink())),
                              if (showClose)
                                SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: CloseButton(
                                        style: IconButton.styleFrom(
                                            padding: EdgeInsets.zero),
                                        onPressed: () =>
                                            Navigator.maybePop(context)))
                            ]),
                          if (content != null) ...[
                            if (title != null || showClose)
                              const SizedBox(height: 13),
                            Flexible(
                                child: SingleChildScrollView(
                                    child: DefaultTextStyle.merge(
                                        style: TextStyle(
                                            fontSize: 13,
                                            height: 1.6,
                                            color: dialogTheme
                                                .colorScheme.onSurfaceVariant),
                                        child: content!)))
                          ],
                          if (actions.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Theme(
                                data: actionTheme,
                                child: stackActions
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                            for (var i = 0;
                                                i < actions.length;
                                                i++) ...[
                                              if (i > 0)
                                                const SizedBox(height: 8),
                                              actions[i]
                                            ]
                                          ])
                                    : Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                            for (var i = 0;
                                                i < actions.length;
                                                i++) ...[
                                              if (i > 0)
                                                const SizedBox(width: 8),
                                              Expanded(child: actions[i])
                                            ]
                                          ]))
                          ],
                        ])))));
  }
}

Future<T?> showBeeDialog<T>(BuildContext context,
        {required String title,
        required Widget child,
        List<Widget> actions = const [],
        bool dismissible = true}) =>
    showBeeDialogRoute<T>(context,
        dismissible: dismissible,
        builder: (_) =>
            BeeDialog(title: Text(title), content: child, actions: actions));

/// Use for editors that already build a BeeDialog and own their draft.
Future<T?> showBeeDialogRoute<T>(BuildContext context,
    {required WidgetBuilder builder,
    bool dismissible = true,
    Color? barrierColor}) {
  // A previous editor must not regain focus and scroll the host on dismissal.
  FocusManager.instance.primaryFocus?.unfocus();
  return showDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierColor: barrierColor ?? Colors.black.withValues(alpha: .26),
      builder: builder);
}

Future<bool> showBeeConfirm(BuildContext context,
        {required String title,
        required String message,
        required String confirmLabel,
        required String cancelLabel,
        bool danger = false}) async =>
    await showBeeDialog<bool>(context,
        title: title,
        child: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(cancelLabel)),
          BeeButton(
              label: confirmLabel,
              kind: danger ? BeeButtonKind.danger : BeeButtonKind.primary,
              onPressed: () => Navigator.pop(context, true)),
        ]) ??
    false;
