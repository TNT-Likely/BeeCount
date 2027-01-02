import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import '../../transactions/transaction_presentation.dart';

/// A tag's visual pill is independent of its transparent tap target.
class BeeTag extends StatelessWidget {
  const BeeTag({
    super.key,
    required this.tag,
    this.selected = false,
    this.onTap,
    this.compact = false,
    this.choice = false,
    this.enabled = true,
  }) : _librarySurface = null;

  /// Name in a management row. The enclosing row owns the tap target.
  const BeeTag.library({super.key, required this.tag, required Color surface})
      : _librarySurface = surface,
        selected = false,
        onTap = null,
        compact = false,
        choice = false,
        enabled = true;

  final Color? _librarySurface;
  bool get _library => _librarySurface != null;

  // Keep the user's hue on the pill, adjusting only the text for contrast.
  Color _libraryText(Color fill) {
    final background =
        Color.alphaBlend(fill, _librarySurface!).computeLuminance();
    final darkText = background > .179;
    final end = darkText ? Colors.black : Colors.white;
    final base = tag.color.withValues(alpha: 1);
    for (var step = 0; step < 10; step++) {
      final ink = Color.lerp(base, end, step / 10)!;
      final ratio = (ink.computeLuminance() + .05) / (background + .05);
      if ((darkText ? 1 / ratio : ratio) >= 4.5) return ink;
    }
    return end;
  }

  final BeeTagData tag;
  final bool selected;
  final VoidCallback? onTap;

  /// Details remain 21px tall even when they link to the tag page.
  final bool compact;

  /// Explicit choice style keeps disabled picker options at the same size.
  final bool choice, enabled;

  @override
  Widget build(BuildContext context) {
    final inline = compact || (!_library && !choice && onTap == null);
    final interactive = onTap != null || choice;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fill = tag.color.withValues(alpha: dark ? .2 : .12);
    final color = _library
        ? _libraryText(fill)
        : dark
            ? Color.lerp(tag.color, Colors.white, .3)!
            : tag.color;
    Widget pill = Opacity(
      opacity: enabled ? 1 : .45,
      child: Container(
        key: const ValueKey('bee-tag-pill'),
        constraints: BoxConstraints(minHeight: inline ? 21 : 26),
        padding: EdgeInsets.symmetric(
            horizontal: inline ? 8 : 10, vertical: inline ? 2 : 3),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: selected ? color : Colors.transparent),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (!enabled || (!inline && selected)) ...[
            BeeLineIcon(enabled ? 'Check' : 'Lock', size: 11, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(tag.label,
                maxLines: inline || _library ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: _library
                        ? 13
                        : inline
                            ? 10
                            : 11,
                    height: inline ? 1.5 : 1.4,
                    fontWeight: _library
                        ? FontWeight.w500
                        : selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                    color: color)),
          ),
        ]),
      ),
    );
    if (_library) return pill;
    if (interactive) {
      pill = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Center(widthFactor: 1, heightFactor: 1, child: pill),
      );
    }
    return Semantics(
      selected: selected,
      enabled: enabled,
      button: interactive,
      child: Tooltip(
        message: tag.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(20),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: pill,
          ),
        ),
      ),
    );
  }
}
