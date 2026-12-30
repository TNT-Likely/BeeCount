import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/multi_select.dart';
import 'package:flutter/material.dart';

@immutable
class BeeReceiptField {
  const BeeReceiptField({required this.value, required this.label, this.key});
  final String value, label;
  final Key? key;
}

/// Modal content only. Capturing the preview and native export belong to App.
class BeeReceiptComposer extends StatelessWidget {
  const BeeReceiptComposer(
      {super.key,
      required this.title,
      required this.closeLabel,
      required this.fieldsLabel,
      required this.saveLabel,
      required this.shareLabel,
      required this.preview,
      required this.fields,
      required this.selected,
      required this.onChanged,
      required this.onClose,
      required this.onSave,
      required this.onShare,
      this.busy = false,
      this.sharing = false});
  final String title, closeLabel, fieldsLabel, saveLabel, shareLabel;
  final Widget preview;
  final List<BeeReceiptField> fields;
  final Set<String> selected;
  final ValueChanged<Set<String>>? onChanged;
  final VoidCallback? onClose, onSave;
  final ValueChanged<Rect>? onShare;
  final bool busy, sharing;
  @override
  Widget build(BuildContext context) {
    final cards = BeeCardTheme.of(context);
    return Material(
        color: cards.surface,
        child: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 8, 6),
              child: Row(children: [
                const BeeLineIcon('ReceiptText', size: 20),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600))),
                BeeIconButton(
                    key: const ValueKey('receipt-close'),
                    label: closeLabel,
                    onPressed: busy ? null : onClose,
                    icon: const BeeLineIcon('X', size: 21))
              ])),
          Expanded(
              child: ColoredBox(
                  color: cards.canvas,
                  child: LayoutBuilder(
                      builder: (context, constraints) => ClipRect(
                          child: InteractiveViewer(
                              minScale: 1,
                              maxScale: 6,
                              boundaryMargin: const EdgeInsets.all(24),
                              child: SizedBox(
                                  width: constraints.maxWidth,
                                  height: constraints.maxHeight,
                                  child: Center(
                                      child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: SizedBox(
                                                  width: 320,
                                                  child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                          boxShadow: [
                                                            BoxShadow(
                                                                color: Colors
                                                                    .black
                                                                    .withValues(
                                                                        alpha:
                                                                            .10),
                                                                blurRadius: 18,
                                                                offset:
                                                                    const Offset(
                                                                        0, 6))
                                                          ]),
                                                      child: preview))))))))))),
          Flexible(
              flex: 0,
              child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .30),
                  child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(fieldsLabel,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).hintColor)),
                            const SizedBox(height: 10),
                            BeeMultiSelect<String>(
                                selectedValues: selected,
                                options: [
                                  for (final f in fields)
                                    BeeMultiSelectOption(
                                        value: f.value,
                                        label: f.label,
                                        key: f.key)
                                ],
                                onChanged: busy ? null : onChanged)
                          ])))),
          Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: Row(children: [
                Expanded(
                    child: BeeButton(
                        key: const ValueKey('receipt-save'),
                        label: saveLabel,
                        kind: BeeButtonKind.secondary,
                        onPressed: busy ? null : onSave,
                        loading: busy && !sharing,
                        icon: const BeeLineIcon('Download', size: 18))),
                const SizedBox(width: 10),
                Expanded(
                    child: Builder(
                        builder: (buttonContext) => BeeButton(
                            key: const ValueKey('receipt-share'),
                            label: shareLabel,
                            onPressed: busy
                                ? null
                                : () => onShare?.call(_anchor(buttonContext)),
                            loading: busy && sharing,
                            icon: const BeeLineIcon('Share', size: 18)))),
              ])),
        ]));
  }

  static Rect _anchor(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}

/// A neutral preview dialog; host callbacks own regeneration and native export.
class BeeAnnualPosterPreview extends StatefulWidget {
  const BeeAnnualPosterPreview(
      {super.key,
      required this.title,
      required this.closeLabel,
      this.privacyLabel,
      required this.saveLabel,
      required this.shareLabel,
      required this.preview,
      this.onPrivacy,
      required this.onSave,
      required this.onShare,
      this.onShareAnchored,
      required this.onClose,
      this.busy = false,
      this.hideIncome = false,
      this.surfaceColor,
      this.canvasColor});
  final String title, closeLabel, saveLabel, shareLabel;
  final String? privacyLabel;
  final Widget preview;
  final VoidCallback? onPrivacy, onSave, onShare, onClose;
  final ValueChanged<Rect>? onShareAnchored;
  final bool busy, hideIncome;
  final Color? surfaceColor, canvasColor;

  @override
  State<BeeAnnualPosterPreview> createState() => _BeeAnnualPosterPreviewState();
}

class _BeeAnnualPosterPreviewState extends State<BeeAnnualPosterPreview>
    with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _zoomAnim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180));
  Animation<Matrix4>? _zoomTween;
  Offset? _doubleTapPosition;

  @override
  void initState() {
    super.initState();
    _zoomAnim.addListener(() {
      final tween = _zoomTween;
      if (tween != null) _transform.value = tween.value;
    });
  }

  @override
  void dispose() {
    _zoomAnim.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _toggleDoubleTapZoom(Size viewport) {
    final current = _transform.value.getMaxScaleOnAxis();
    final Matrix4 target;
    if (current > 1.05) {
      target = Matrix4.identity();
    } else {
      const scale = 2.6;
      final focal =
          _doubleTapPosition ?? Offset(viewport.width / 2, viewport.height / 2);
      final dx = (viewport.width / 2 - focal.dx * scale)
          .clamp(viewport.width * (1 - scale), 0.0);
      final dy = (viewport.height / 2 - focal.dy * scale)
          .clamp(viewport.height * (1 - scale), 0.0);
      target = Matrix4.diagonal3Values(scale, scale, 1)
        ..setTranslationRaw(dx, dy, 0);
    }
    _zoomTween = Matrix4Tween(begin: _transform.value, end: target).animate(
        CurvedAnimation(parent: _zoomAnim, curve: Curves.easeOutCubic));
    _zoomAnim.forward(from: 0);
  }

  static Rect _anchor(BuildContext context) {
    final box = context.findRenderObject() as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final cards = BeeCardTheme.of(context);
    final surface = widget.surfaceColor ?? cards.overlay;
    final canvas = widget.canvasColor ?? cards.canvas;
    return Dialog(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .92,
                child: Column(children: [
                  Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                      child: LayoutBuilder(
                          builder: (context, constraints) => Row(children: [
                                Expanded(
                                    child: Text(widget.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600))),
                                if (widget.privacyLabel != null)
                                  ConstrainedBox(
                                      constraints: BoxConstraints(
                                          maxWidth:
                                              constraints.maxWidth * 0.48),
                                      child: TextButton.icon(
                                          key: const ValueKey(
                                              'annual-poster-privacy'),
                                          style: TextButton.styleFrom(
                                              backgroundColor: cards.soft,
                                              foregroundColor: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 6),
                                              minimumSize: const Size(0, 34),
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap),
                                          onPressed: widget.busy
                                              ? null
                                              : widget.onPrivacy,
                                          icon: BeeLineIcon(
                                              widget.hideIncome
                                                  ? 'EyeOff'
                                                  : 'Eye',
                                              size: 15),
                                          label: Text(widget.privacyLabel!,
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis))),
                                BeeIconButton(
                                    label: widget.closeLabel,
                                    onPressed:
                                        widget.busy ? null : widget.onClose,
                                    icon: const BeeLineIcon('X', size: 21))
                              ]))),
                  Expanded(
                      child: ColoredBox(
                          color: canvas,
                          child: Stack(fit: StackFit.expand, children: [
                            LayoutBuilder(
                                builder: (context, constraints) =>
                                    GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onDoubleTapDown: (details) =>
                                            _doubleTapPosition =
                                                details.localPosition,
                                        onDoubleTap: () => _toggleDoubleTapZoom(
                                            constraints.biggest),
                                        child: ClipRect(
                                            child: InteractiveViewer(
                                                key: const ValueKey(
                                                    'annual-poster-viewer'),
                                                transformationController:
                                                    _transform,
                                                minScale: .8,
                                                maxScale: 6,
                                                boundaryMargin:
                                                    const EdgeInsets.all(24),
                                                child: SizedBox(
                                                    width: constraints.maxWidth,
                                                    height:
                                                        constraints.maxHeight,
                                                    child: Center(
                                                        child: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .all(8),
                                                            child: widget
                                                                .preview))))))),
                            if (widget.busy)
                              Positioned.fill(
                                  child: ColoredBox(
                                      color:
                                          Colors.black.withValues(alpha: .16),
                                      child: const Center(
                                          child: CircularProgressIndicator())))
                          ]))),
                  Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                      child: Row(children: [
                        Expanded(
                            child: BeeButton(
                                key: const ValueKey('annual-poster-save'),
                                label: widget.saveLabel,
                                kind: BeeButtonKind.secondary,
                                onPressed: widget.busy ? null : widget.onSave,
                                icon: const BeeLineIcon('Download', size: 18))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Builder(
                                builder: (buttonContext) => BeeButton(
                                    key: const ValueKey('annual-poster-share'),
                                    label: widget.shareLabel,
                                    onPressed: widget.busy
                                        ? null
                                        : () {
                                            if (widget.onShareAnchored !=
                                                null) {
                                              widget.onShareAnchored!(
                                                  _anchor(buttonContext));
                                            } else {
                                              widget.onShare?.call();
                                            }
                                          },
                                    icon:
                                        const BeeLineIcon('Share', size: 18))))
                      ])),
                ]))));
  }
}
