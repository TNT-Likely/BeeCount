import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

/// Fixed regions share a single layout contract. Only [category] scrolls; focus,
/// keyboard state and draft submission are supplied by the host.
///
/// Adapts across:
/// - Standard portrait / tall screens: original single-column contract
/// - Wide & short viewports (`W >= 640`, `Hbase < 480`, e.g. landscape foldable
///   or horizontal split): two-column split (left: amount + category/transfer +
///   details; right: keypad + pinned actions)
/// - Narrow & short viewports (`W < 640`, bounded height too short for fixed
///   stack): scrollable body with keypad/category toggle and pinned actions
///
/// Persistent [GlobalKey]s keep each slot's element & state (including inline
/// text focus, IME selection and category draft session) mounted across layout
/// switches without losing user input.
class RecordingFrame extends StatefulWidget {
  const RecordingFrame(
      {super.key,
      required this.amount,
      required this.category,
      required this.details,
      required this.keypad,
      required this.actions,
      this.authors,
      this.compact = false,
      this.narrow = false,
      this.keyboardVisible = false,
      this.compactSpacing = false,
      this.transparentDock = false,
      this.fitCategory = false,
      this.transfer = false,
      this.safeHeight});
  final Widget amount, category, details, keypad, actions;
  final Widget? authors;
  final bool compact,
      narrow,
      keyboardVisible,
      compactSpacing,
      transparentDock,
      fitCategory;
  final bool transfer;

  /// Keyboard-independent safe pane height (`Hbase`). Prevents IME appearance
  /// from oscillating between normal and short-screen layouts.
  final double? safeHeight;

  @override
  State<RecordingFrame> createState() => _RecordingFrameState();
}

class _RecordingFrameState extends State<RecordingFrame> {
  final _amountKey = GlobalKey();
  final _categoryKey = GlobalKey();
  final _detailsKey = GlobalKey();
  final _keypadKey = GlobalKey();
  final _actionsKey = GlobalKey();
  bool _narrowShortShowKeypad = true;

  Widget _buildCategorySurface(BuildContext context,
      {required bool tightLayout}) {
    final categorySlot =
        KeyedSubtree(key: _categoryKey, child: widget.category);
    final categoryContent = widget.fitCategory
        ? LayoutBuilder(builder: (context, categoryConstraints) {
            // 按分类区实际剩余高度隐藏作者头像并保留子树挂载，避免边界高度溢出或重复请求成员列表。
            final hideAuthors = widget.authors != null &&
                (tightLayout ||
                    (categoryConstraints.hasBoundedHeight &&
                        categoryConstraints.maxHeight < 24.0));
            return Column(
                key: const ValueKey('recording-content'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: categorySlot),
                  if (widget.authors != null)
                    Offstage(offstage: hideAuthors, child: widget.authors!)
                ]);
          })
        : SingleChildScrollView(
            key: const ValueKey('recording-content'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  categorySlot,
                  if (widget.authors != null)
                    Offstage(offstage: tightLayout, child: widget.authors!)
                ]));
    return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: ColoredBox(
            color: BeeCardTheme.of(context).surface, child: categoryContent));
  }

  Widget _buildWideShort(
    BuildContext context,
    BoxConstraints constraints, {
    required Widget amountSlot,
    required Widget detailsSlot,
    required Widget keypadSlot,
    required Widget actionsSlot,
  }) {
    final h = constraints.maxHeight;
    final veryTight = h < 210.0;
    final gap = h < 260.0 ? 4.0 : 6.0;
    final dockBottom = h < 260.0 ? 6.0 : 10.0;
    final keypadGap = h < 260.0 ? 4.0 : 6.0;
    final dockColor = widget.transparentDock
        ? Colors.transparent
        : BeeCardTheme.of(context).canvas;

    final leftColumn = veryTight
        ? SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                    key: const ValueKey('recording-header-gap'), height: gap),
                amountSlot,
                SizedBox(height: gap),
                detailsSlot,
                if (!widget.keyboardVisible) ...[
                  SizedBox(height: gap),
                  SizedBox(
                    height: 112,
                    child: _buildCategorySurface(context, tightLayout: true),
                  ),
                ],
                SizedBox(height: dockBottom),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                  key: const ValueKey('recording-header-gap'), height: gap),
              amountSlot,
              SizedBox(height: gap),
              Expanded(
                  child: _buildCategorySurface(context, tightLayout: true)),
              SizedBox(height: gap),
              detailsSlot,
              SizedBox(height: dockBottom),
            ],
          );

    final rightColumn = Material(
      color: dockColor,
      child: Padding(
        key: const ValueKey('recording-dock'),
        padding: EdgeInsets.fromLTRB(0, gap, 0, dockBottom),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.keyboardVisible) ...[
              Flexible(child: keypadSlot),
              SizedBox(height: keypadGap),
            ],
            actionsSlot,
          ],
        ),
      ),
    );

    return Padding(
      key: const ValueKey('recording-wide-short-layout'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 105, child: leftColumn),
          const SizedBox(width: 16),
          Expanded(flex: 95, child: rightColumn),
        ],
      ),
    );
  }

  Widget _buildNarrowShort(
    BuildContext context,
    BoxConstraints constraints, {
    required Widget amountSlot,
    required Widget detailsSlot,
    required Widget keypadSlot,
    required Widget actionsSlot,
  }) {
    final h = constraints.maxHeight;
    final showKeypad = !widget.keyboardVisible && _narrowShortShowKeypad;
    final dockColor = widget.transparentDock
        ? Colors.transparent
        : BeeCardTheme.of(context).canvas;
    // Ultra-cramped height (e.g. short landscape + 260px IME leaving < 96px):
    // make the entire frame scrollable so focused input and Save never overflow.
    if (h < 96.0) {
      return SingleChildScrollView(
        key: const ValueKey('recording-narrow-short-layout'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            amountSlot,
            const SizedBox(height: 6),
            detailsSlot,
            const SizedBox(height: 6),
            actionsSlot,
          ],
        ),
      );
    }
    // RecordingKeypad requires at least 4*32 + 3*5 = 143px.
    final maxKeypadHeight = math.max(143.0, math.min(191.0, h - 148.0));
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);

    return Column(
      key: const ValueKey('recording-narrow-short-layout'),
      children: [
        const SizedBox(key: ValueKey('recording-header-gap'), height: 4),
        Expanded(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                amountSlot,
                const SizedBox(height: 6),
                if (!showKeypad) ...[
                  SizedBox(
                    height: math.max(120.0, h - 180.0),
                    child: _buildCategorySurface(context, tightLayout: true),
                  ),
                  const SizedBox(height: 6),
                ],
                detailsSlot,
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
        Material(
          color: dockColor,
          child: Padding(
            key: const ValueKey('recording-dock'),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.keyboardVisible) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: SizedBox(
                        height: 28,
                        child: TextButton.icon(
                          key: const ValueKey('recording-short-mode-toggle'),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 0),
                            minimumSize: const Size(44, 28),
                            backgroundColor: cards.surface,
                            foregroundColor: theme.colorScheme.onSurface,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () => setState(() {
                            _narrowShortShowKeypad = !_narrowShortShowKeypad;
                          }),
                          icon: Icon(
                            showKeypad
                                ? Icons.grid_view_rounded
                                : Icons.dialpad_rounded,
                            size: 15,
                          ),
                          label: Icon(
                            showKeypad
                                ? Icons.keyboard_arrow_down_rounded
                                : Icons.keyboard_arrow_up_rounded,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showKeypad) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: maxKeypadHeight),
                      child: keypadSlot,
                    ),
                    const SizedBox(height: 4),
                  ],
                ],
                actionsSlot,
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseGap = widget.transfer
        ? 8.0
        : widget.compact && widget.narrow
            ? 6.0
            : 8.0;
    final amountSlot = KeyedSubtree(key: _amountKey, child: widget.amount);
    final detailsSlot = KeyedSubtree(key: _detailsKey, child: widget.details);
    final keypadSlot = KeyedSubtree(key: _keypadKey, child: widget.keypad);
    final actionsSlot = KeyedSubtree(key: _actionsKey, child: widget.actions);

    return LayoutBuilder(builder: (context, constraints) {
      final hasH = constraints.hasBoundedHeight;
      final hasW = constraints.hasBoundedWidth;
      final h = hasH ? constraints.maxHeight : double.infinity;
      final w = hasW ? constraints.maxWidth : double.infinity;
      final hBase = widget.safeHeight ?? h;

      // 1. Wide-short 2-column layout (e.g. 844×390, 840×337, 674×420 landscape
      //    or horizontal foldable pane).
      final useWideShort = hasW &&
          hasH &&
          w >= 640.0 &&
          (hBase < 480.0 || (!widget.keyboardVisible && h < 395.0)) &&
          h >= 120.0;
      if (useWideShort) {
        return _buildWideShort(
          context,
          constraints,
          amountSlot: amountSlot,
          detailsSlot: detailsSlot,
          keypadSlot: keypadSlot,
          actionsSlot: actionsSlot,
        );
      }

      // 2. Narrow-short fallback (e.g. narrow split pane or short cover screen
      //    where single-column fixed regions would overflow).
      final useNarrowShort = hasH &&
          ((!widget.keyboardVisible && h < 380.0) ||
              (widget.keyboardVisible && h < 190.0));
      if (useNarrowShort) {
        return _buildNarrowShort(
          context,
          constraints,
          amountSlot: amountSlot,
          detailsSlot: detailsSlot,
          keypadSlot: keypadSlot,
          actionsSlot: actionsSlot,
        );
      }

      // 3. Standard single-column contract (100% preserved for all phones,
      //    portrait cover/unfolded screens and iPad tall screens).
      // Keep the Column structure stable so inline note fields never lose focus
      // when the IME opens; compress only non-essential vertical spacing when
      // available height is tight (both with IME open and on ultra-short viewports).
      final tightLayout = hasH &&
          (widget.keyboardVisible
              ? h < (widget.compact ? 256.0 : 326.0)
              : widget.compact && widget.compactSpacing && h < 448.0);
      final ultraTightKeyboard = widget.keyboardVisible &&
          hasH &&
          h < (widget.compact ? 224.0 : 280.0);
      final gap = ultraTightKeyboard ? 1.0 : (tightLayout ? 2.0 : baseGap);
      final dockTopPadding =
          ultraTightKeyboard ? 2.0 : (tightLayout ? 4.0 : 8.0);
      final dockBottomPadding = ultraTightKeyboard ? 4.0 : 12.0;
      final keypadGap =
          tightLayout ? 2.0 : (widget.compact && widget.narrow ? 5.0 : 7.0);
      return Column(children: [
        // Separate the segmented header from every amount card in both themes.
        SizedBox(key: const ValueKey('recording-header-gap'), height: gap),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: amountSlot),
        SizedBox(height: gap),
        Expanded(
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildCategorySurface(context,
                    tightLayout: tightLayout))),
        SizedBox(height: gap),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: detailsSlot),
        Material(
            color: widget.transparentDock
                ? Colors.transparent
                : BeeCardTheme.of(context).canvas,
            child: Padding(
                key: const ValueKey('recording-dock'),
                padding: EdgeInsets.fromLTRB(
                    16, dockTopPadding, 16, dockBottomPadding),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!widget.keyboardVisible) ...[
                        keypadSlot,
                        SizedBox(height: keypadGap),
                      ],
                      actionsSlot
                    ])))
      ]);
    });
  }
}

class RecordingActions extends StatelessWidget {
  const RecordingActions(
      {super.key,
      required this.saveLabel,
      required this.onEquals,
      required this.onSave,
      this.saveNextLabel,
      this.onSaveNext,
      this.showSaveNext = false,
      this.saving = false});
  final String saveLabel;
  final String? saveNextLabel;
  final VoidCallback onEquals;
  final VoidCallback? onSave, onSaveNext;
  final bool showSaveNext, saving;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = BeeCardTheme.of(context);
    Widget action(String key, Widget child, VoidCallback? callback,
            {Color? background, Color? foreground}) =>
        SizedBox(
            height: 44,
            child: FilledButton(
                key: ValueKey(key),
                onPressed: callback,
                style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: background ?? colors.surface,
                    foregroundColor: foreground ?? theme.colorScheme.onSurface,
                    iconColor: foreground ?? theme.colorScheme.onSurface,
                    disabledIconColor: theme.hintColor,
                    disabledBackgroundColor:
                        background?.withValues(alpha: .45) ?? colors.surface,
                    disabledForegroundColor: theme.hintColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
                child: child));
    return Row(children: [
      if (showSaveNext) ...[
        Expanded(
            flex: 100,
            child: action(
                'recording-save-next',
                Text(saveNextLabel ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
                onSaveNext)),
        const SizedBox(width: 6)
      ],
      Expanded(
          flex: 75,
          child: action('recording-equals',
              const Text('=', style: TextStyle(fontSize: 23)), onEquals,
              background: Color.alphaBlend(
                  theme.colorScheme.primary.withValues(alpha: .12),
                  colors.surface),
              foreground: Color.lerp(theme.colorScheme.primary,
                  theme.colorScheme.onSurface, .42))),
      const SizedBox(width: 6),
      Expanded(
          flex: 160,
          child: action(
              'recording-save',
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (saving)
                  const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else
                  const BeeLineIcon('Check', size: 17),
                const SizedBox(width: 5),
                Flexible(
                    child: Text(saveLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w500)))
              ]),
              onSave,
              background: theme.colorScheme.primary,
              foreground: theme.colorScheme.onPrimary))
    ]);
  }
}

/// Legacy sheet still shares the controlled keypad; it owns no arithmetic,
/// double-tap timer, persistence, date picker, sound or haptic side effects.
class RecordingLegacyKeypad extends StatelessWidget {
  const RecordingLegacyKeypad(
      {super.key,
      required this.onDigit,
      required this.onBackspace,
      required this.onOperator,
      required this.onToggleFirst,
      required this.onToggleSecond,
      required this.onDate,
      required this.dateLabel,
      required this.timeLabel,
      required this.onFinish,
      required this.finishLabel,
      required this.doubleTapLabel,
      this.firstMultiplies = false,
      this.secondDivides = false,
      this.calculating = false,
      this.enabled = true,
      this.saving = false,
      this.continueAdding = false});
  final ValueChanged<String> onDigit, onOperator;
  final VoidCallback onBackspace,
      onToggleFirst,
      onToggleSecond,
      onDate,
      onFinish;
  final String dateLabel, finishLabel, doubleTapLabel;
  final String? timeLabel;
  final bool firstMultiplies,
      secondDivides,
      calculating,
      enabled,
      saving,
      continueAdding;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), text = Theme.of(context).textTheme;
    final dark = theme.brightness == Brightness.dark;
    final primaryText = dark ? Colors.white : const Color(0xff111827);
    final hint = dark ? Colors.white54 : const Color(0xff9ca3af);
    final keyColor = dark ? Colors.black : Colors.white;
    final secondary = dark ? const Color(0xff2c2c2e) : Colors.grey.shade100;
    final disabled = dark ? const Color(0xff1c1c1e) : Colors.grey.shade300;
    Widget key(Widget child, VoidCallback? tap,
            {Color? color, VoidCallback? alternate}) =>
        Expanded(
            child: Padding(
                padding: const EdgeInsets.all(6),
                child: Material(
                    color: color ?? keyColor,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                        onTap: tap,
                        onDoubleTap: alternate,
                        onLongPress: alternate,
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                            height: 60,
                            child: Center(
                                child: FittedBox(
                                    fit: BoxFit.scaleDown, child: child)))))));
    Widget digit(String value) => key(
        Text(value,
            style: text.titleMedium?.copyWith(
                color: primaryText, fontSize: 18, fontWeight: FontWeight.w600)),
        () => onDigit(value));
    Widget operator(
        String first, String second, bool active, VoidCallback toggle) {
      TextStyle style(bool current) =>
          (text.titleMedium ?? const TextStyle()).copyWith(
              color: current ? primaryText : hint,
              fontSize: current ? 18 : 14,
              fontWeight: FontWeight.w600);
      return key(
          Text.rich(TextSpan(children: [
            TextSpan(text: first, style: style(!active)),
            TextSpan(
                text: '/',
                style: style(false).copyWith(fontWeight: FontWeight.w400)),
            TextSpan(text: second, style: style(active))
          ])),
          () => onOperator(active ? second : first),
          color: secondary, alternate: () {
        toggle();
        onOperator(active ? first : second);
      });
    }

    final finishColor = enabled ? Colors.white : hint;
    final finish = saving
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
        : calculating
            ? Text('=',
                style: TextStyle(
                    color: finishColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w700))
            : continueAdding
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(finishLabel,
                        style: TextStyle(
                            color: finishColor,
                            fontSize: 15,
                            height: 1.1,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(doubleTapLabel,
                        style: TextStyle(
                            color: enabled ? Colors.white70 : hint,
                            fontSize: 9,
                            height: 1,
                            fontWeight: FontWeight.w500))
                  ])
                : Text(finishLabel,
                    style: TextStyle(
                        color: finishColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700));
    return Column(children: [
      Row(children: [
        digit('7'),
        digit('8'),
        digit('9'),
        key(
            timeLabel == null
                ? Text(dateLabel,
                    style: text.labelMedium?.copyWith(
                        color: primaryText, fontWeight: FontWeight.w600))
                : Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(dateLabel,
                        style: text.labelSmall?.copyWith(
                            color: primaryText, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(timeLabel!,
                        style: text.labelSmall?.copyWith(
                            color: hint, fontWeight: FontWeight.w500))
                  ]),
            onDate,
            color: secondary)
      ]),
      const SizedBox(height: 2),
      Row(children: [
        digit('4'),
        digit('5'),
        digit('6'),
        operator('+', '×', firstMultiplies, onToggleFirst)
      ]),
      const SizedBox(height: 2),
      Row(children: [
        digit('1'),
        digit('2'),
        digit('3'),
        operator('-', '÷', secondDivides, onToggleSecond)
      ]),
      const SizedBox(height: 2),
      Row(children: [
        digit('.'),
        digit('0'),
        key(Icon(Icons.backspace_outlined, color: primaryText), onBackspace),
        key(finish, enabled ? onFinish : null,
            color: enabled ? theme.colorScheme.primary : disabled)
      ])
    ]);
  }
}
