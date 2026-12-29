import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../shared/action_menu.dart';
import 'quick_add_fan.dart';

/// Short tap records normally. Hold 480 ms, slide and release selects a target;
/// releasing outside cancels. The visible menu also supports keyboard/screen readers.
class BeeQuickAddTrigger extends StatefulWidget {
  const BeeQuickAddTrigger(
      {super.key,
      required this.label,
      required this.menuLabel,
      required this.cancelLabel,
      required this.actions,
      required this.onTap,
      required this.onSelected,
      this.onCancel,
      this.hint = ''});
  final String label, menuLabel, cancelLabel, hint;
  final List<BeeAction> actions;
  final VoidCallback onTap;
  final ValueChanged<String> onSelected;
  final VoidCallback? onCancel;
  @override
  State<BeeQuickAddTrigger> createState() => _BeeQuickAddTriggerState();
}

class _BeeQuickAddTriggerState extends State<BeeQuickAddTrigger>
    with WidgetsBindingObserver {
  OverlayEntry? overlay;
  String? hover;
  final anchor = GlobalKey();
  BeeQuickAddFanGeometry? geometry;
  bool _gestureCancelled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    if (overlay != null) {
      _gestureCancelled = true;
      close();
      widget.onCancel?.call();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && overlay != null) {
      _gestureCancelled = true;
      close();
      widget.onCancel?.call();
    }
  }

  void close() {
    overlay?.remove();
    overlay?.dispose();
    overlay = null;
    hover = null;
    geometry = null;
  }

  Rect _resolvePaneBounds(Offset buttonCenter, Size overlaySize) {
    final layout = BeeWindowScope.layoutOf(context);
    if (layout.isPartitioned) {
      final pane = layout.paneForAnchor(buttonCenter);
      if (pane != null) return layout.hingeClearedBounds(pane);
    }
    return Offset.zero & overlaySize;
  }

  void open() {
    if (overlay != null) return;
    _gestureCancelled = false;
    final box = anchor.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final overlayState = Overlay.of(context);
    final overlayBox = overlayState.context.findRenderObject() as RenderBox?;
    final overlaySize = overlayBox?.size ?? MediaQuery.sizeOf(context);
    final globalCenter = box.localToGlobal(box.size.center(Offset.zero));
    final localCenter =
        overlayBox != null ? overlayBox.globalToLocal(globalCenter) : globalCenter;
    final paneBounds = _resolvePaneBounds(globalCenter, overlaySize);
    geometry = BeeQuickAddFan.resolveGeometry(
      anchor: localCenter,
      paneBounds: paneBounds,
      actionCount: widget.actions.length,
    );
    overlay = OverlayEntry(
        builder: (context) => BeeQuickAddFan(
            origin: geometry!.origin,
            paneBounds: geometry!.paneBounds,
            actions: widget.actions,
            title: widget.menuLabel,
            hint: widget.hint,
            cancelLabel: widget.cancelLabel,
            hoveredIndex: widget.actions.indexWhere((a) => a.id == hover),
            onSelected: (id) {
              close();
              widget.onSelected(id);
            },
            onDismiss: () {
              close();
              widget.onCancel?.call();
            }));
    overlayState.insert(overlay!);
  }

  void move(Offset position) {
    if (_gestureCancelled || geometry == null) return;
    final overlayBox = Overlay.of(context).context.findRenderObject() as RenderBox?;
    final localPos =
        overlayBox != null ? overlayBox.globalToLocal(position) : position;
    final hit = geometry!.hitTest(localPos);
    final next = (hit != null && hit < widget.actions.length)
        ? widget.actions[hit].id
        : null;
    if (hover != next) {
      hover = next;
      overlay?.markNeedsBuild();
    }
  }

  void end() {
    if (_gestureCancelled) {
      _gestureCancelled = false;
      close();
      return;
    }
    final id = hover;
    close();
    if (id == null) {
      widget.onCancel?.call();
    } else {
      widget.onSelected(id);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Semantics(
                button: true,
                label: widget.label,
                onLongPress: open,
                child: RawGestureDetector(
                    gestures: {
                      LongPressGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                                  LongPressGestureRecognizer>(
                              () => LongPressGestureRecognizer(
                                  duration: const Duration(milliseconds: 480)),
                              (instance) {
                        instance.onLongPressStart = (_) => open();
                        instance.onLongPressMoveUpdate =
                            (event) => move(event.globalPosition);
                        instance.onLongPressEnd = (_) => end();
                        instance.onLongPressCancel = () {
                          _gestureCancelled = true;
                          close();
                          widget.onCancel?.call();
                        };
                      })
                    },
                    child: GestureDetector(
                        onSecondaryTap: open,
                        child: BeeButton(
                            key: anchor,
                            label: widget.label,
                            icon: const BeeLineIcon('Plus'),
                            onPressed: widget.onTap))))),
        BeeIconButton(
            label: widget.menuLabel,
            onPressed: open,
            icon: const BeeLineIcon('Ellipsis'))
      ]);
}
