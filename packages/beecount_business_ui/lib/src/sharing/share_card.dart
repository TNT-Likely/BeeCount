import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

@immutable
class BeeShareCardTemplate {
  const BeeShareCardTemplate(this.id, this.label);
  final String id, label;
}

/// Shared modal/page content. The host owns data, PNG capture and platform I/O.
class BeeShareCard extends StatelessWidget {
  const BeeShareCard({
    super.key,
    required this.title,
    required this.closeLabel,
    required this.saveLabel,
    required this.shareLabel,
    required this.generatingLabel,
    required this.retryLabel,
    required this.preview,
    required this.templates,
    required this.selected,
    this.onTemplate,
    this.onClose,
    this.onSave,
    this.onShare,
    this.onRetry,
    this.privacyLabel,
    this.onPrivacy,
    this.hideIncome = false,
    this.generating = false,
    this.busy = false,
    this.sharing = false,
    this.error,
  });
  final String title,
      closeLabel,
      saveLabel,
      shareLabel,
      generatingLabel,
      retryLabel;
  final Widget preview;
  final List<BeeShareCardTemplate> templates;
  final String selected;
  final ValueChanged<String>? onTemplate;
  final VoidCallback? onClose, onSave, onRetry, onPrivacy;
  final ValueChanged<Rect>? onShare;
  final String? privacyLabel, error;
  final bool hideIncome, generating, busy, sharing;

  @override
  Widget build(BuildContext context) {
    final cards = BeeCardTheme.of(context);
    return Material(
      color: cards.canvas,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(children: [
              const BeeLineIcon('Image', size: 19),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600))),
              if (privacyLabel != null)
                ConstrainedBox(
                  constraints:
                      BoxConstraints(maxWidth: constraints.maxWidth * 0.46),
                  child: TextButton.icon(
                    key: const ValueKey('share-card-privacy'),
                    style: TextButton.styleFrom(
                      backgroundColor: cards.soft,
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: generating || busy ? null : onPrivacy,
                    icon: BeeLineIcon(hideIncome ? 'EyeOff' : 'Eye', size: 15),
                    label: Text(privacyLabel!,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              BeeIconButton(
                key: const ValueKey('share-card-close'),
                label: closeLabel,
                icon: const BeeLineIcon('X', size: 21),
                onPressed: onClose,
              ),
            ]),
          ),
        ),
        if (templates.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            child: _ShareTemplateTabs(
                templates: templates,
                selected: selected,
                onTemplate: busy ? null : onTemplate),
          ),
        Expanded(
          child: ColoredBox(
            color: cards.canvas,
            child: generating
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(generatingLabel, textAlign: TextAlign.center),
                      ]),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) => ClipRect(
                      child: _ShareCardPreview(
                        viewport: constraints.biggest,
                        templates: templates,
                        selected: selected,
                        onTemplate: busy ? null : onTemplate,
                        preview: preview,
                      ),
                    ),
                  ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(children: [
              Expanded(
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
              if (onRetry != null)
                TextButton(
                    key: const ValueKey('share-card-retry'),
                    onPressed: generating || busy ? null : onRetry,
                    child: Text(retryLabel)),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: LayoutBuilder(builder: (context, constraints) {
            final buttons = [
              BeeButton(
                key: const ValueKey('share-card-save'),
                label: saveLabel,
                kind: BeeButtonKind.secondary,
                onPressed: busy || generating ? null : onSave,
                loading: busy && !sharing,
                icon: const BeeLineIcon('Download', size: 18),
              ),
              Builder(
                  builder: (buttonContext) => BeeButton(
                        key: const ValueKey('share-card-share'),
                        label: shareLabel,
                        onPressed: busy || generating || onShare == null
                            ? null
                            : () {
                                final box = buttonContext.findRenderObject()
                                    as RenderBox;
                                onShare!(
                                    box.localToGlobal(Offset.zero) & box.size);
                              },
                        loading: busy && sharing,
                        icon: const BeeLineIcon('Share', size: 18),
                      )),
            ];
            if (MediaQuery.textScalerOf(context).scale(14) > 17 &&
                constraints.maxWidth < 340) {
              return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    buttons[0],
                    const SizedBox(height: 6),
                    buttons[1]
                  ]);
            }
            return Row(children: [
              Expanded(child: buttons[0]),
              const SizedBox(width: 10),
              Expanded(child: buttons[1])
            ]);
          }),
        ),
      ]),
    );
  }
}

class _ShareCardPreview extends StatefulWidget {
  const _ShareCardPreview(
      {required this.viewport,
      required this.preview,
      required this.templates,
      required this.selected,
      this.onTemplate});
  final Size viewport;
  final Widget preview;
  final List<BeeShareCardTemplate> templates;
  final String selected;
  final ValueChanged<String>? onTemplate;
  @override
  State<_ShareCardPreview> createState() => _ShareCardPreviewState();
}

class _ShareCardPreviewState extends State<_ShareCardPreview>
    with SingleTickerProviderStateMixin {
  final transform = TransformationController();
  late final AnimationController _zoomAnim = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 180));
  Animation<Matrix4>? _zoomTween;
  Offset? _doubleTapPosition;

  @override
  void initState() {
    super.initState();
    _zoomAnim.addListener(() {
      final tween = _zoomTween;
      if (tween != null) transform.value = tween.value;
    });
  }

  @override
  void didUpdateWidget(covariant _ShareCardPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _zoomAnim.stop();
      transform.value = Matrix4.identity();
    }
  }

  @override
  void dispose() {
    _zoomAnim.dispose();
    transform.dispose();
    super.dispose();
  }

  void _toggleDoubleTapZoom() {
    final w = widget.viewport.width, h = widget.viewport.height;
    if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return;
    final current = transform.value.getMaxScaleOnAxis();
    final Matrix4 target;
    if (current > 1.05) {
      target = Matrix4.identity();
    } else {
      const scale = 2.4;
      final focal = _doubleTapPosition ?? Offset(w / 2, h / 2);
      final dx = (w / 2 - focal.dx * scale).clamp(w * (1 - scale), 0.0);
      final dy = (h / 2 - focal.dy * scale).clamp(h * (1 - scale), 0.0);
      target = Matrix4.diagonal3Values(scale, scale, 1)
        ..setTranslationRaw(dx, dy, 0);
    }
    _zoomTween = Matrix4Tween(begin: transform.value, end: target).animate(
        CurvedAnimation(parent: _zoomAnim, curve: Curves.easeOutCubic));
    _zoomAnim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.viewport.width, h = widget.viewport.height;
    final body = (w.isFinite && h.isFinite && w > 0 && h > 0)
        ? SizedBox(
            width: w,
            height: h,
            child: Center(
                child: Padding(
                    padding: const EdgeInsets.all(8), child: widget.preview)))
        : Center(
            child: Padding(
                padding: const EdgeInsets.all(8), child: widget.preview));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
      onDoubleTap: _toggleDoubleTapZoom,
      child: InteractiveViewer(
        transformationController: transform,
        minScale: 1,
        maxScale: 6,
        boundaryMargin: const EdgeInsets.all(24),
        onInteractionEnd: (details) {
          if (transform.value.getMaxScaleOnAxis() > 1.01 ||
              widget.templates.length < 2) {
            return;
          }
          final velocity = details.velocity.pixelsPerSecond.dx;
          if (velocity.abs() < 100) return;
          final current =
              widget.templates.indexWhere((t) => t.id == widget.selected);
          final next = current + (velocity < 0 ? 1 : -1);
          if (next >= 0 && next < widget.templates.length) {
            widget.onTemplate?.call(widget.templates[next].id);
          }
        },
        child: body,
      ),
    );
  }
}

class _ShareTemplateTabs extends StatelessWidget {
  const _ShareTemplateTabs(
      {required this.templates, required this.selected, this.onTemplate});
  final List<BeeShareCardTemplate> templates;
  final String selected;
  final ValueChanged<String>? onTemplate;
  @override
  Widget build(BuildContext context) {
    final colors = BeeCardTheme.of(context);
    return DecoratedBox(
        decoration: BoxDecoration(
            color: colors.soft, borderRadius: BorderRadius.circular(11)),
        child: SizedBox(
            height: 44,
            child: Row(children: [
              for (final template in templates)
                Expanded(
                    child: Semantics(
                        selected: selected == template.id,
                        inMutuallyExclusiveGroup: true,
                        child: InkWell(
                            key: ValueKey('share-card-template-${template.id}'),
                            onTap: onTemplate == null
                                ? null
                                : () => onTemplate!(template.id),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 3, vertical: 4),
                                child: Material(
                                    color: selected == template.id
                                        ? colors.surface
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(9),
                                    child: Center(
                                        child: Text(template.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: selected == template.id
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                    : Theme.of(context)
                                                        .hintColor))))))))
            ])));
  }
}
