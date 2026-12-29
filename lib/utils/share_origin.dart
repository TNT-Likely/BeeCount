import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/widgets.dart';

import '../main.dart' show globalNavigatorKey;

/// Resolves a guaranteed-valid, finite, non-empty popover anchor rect for
/// `share_plus` on iPad (and large-screen iOS multitasking).
///
/// iOS throws `UIPopoverPresentationController` exceptions on iPad if
/// `sharePositionOrigin` is null, zero-sized, or out of bounds.
Rect resolveSharePositionOrigin(BuildContext? context) {
  Rect? validRect(Rect? rect) {
    if (rect == null || !rect.isFinite || rect.isEmpty) return null;
    if (rect.left < 0 || rect.top < 0) return null;
    return rect;
  }

  Rect? fromContext(BuildContext ctx) {
    final ro = ctx.findRenderObject();
    final overlay = Overlay.maybeOf(ctx, rootOverlay: true)
        ?.context
        .findRenderObject();
    final mediaSize = MediaQuery.maybeSizeOf(ctx);
    final bounds = overlay is RenderBox && overlay.hasSize && !overlay.size.isEmpty
        ? (Offset.zero & overlay.size)
        : (mediaSize != null && mediaSize.isFinite && !mediaSize.isEmpty
            ? (Offset.zero & mediaSize)
            : null);

    if (ro is RenderBox && ro.hasSize && !ro.size.isEmpty) {
      final isSubWindow = bounds == null ||
          ro.size.width < bounds.width * 0.9 ||
          ro.size.height < bounds.height * 0.9;
      if (isSubWindow) {
        final origin = overlay is RenderBox
            ? ro.localToGlobal(Offset.zero, ancestor: overlay)
            : ro.localToGlobal(Offset.zero);
        final rect = origin & ro.size;
        final clipped = bounds != null ? rect.intersect(bounds) : rect;
        final hit = validRect(clipped);
        if (hit != null) return hit;
      }
    }

    final pointer = BeeWindowScope.readOf(ctx)?.lastPointerPosition;
    if (pointer != null && pointer.isFinite) {
      final rect = Rect.fromCenter(center: pointer, width: 1, height: 1);
      final clipped = bounds != null ? rect.intersect(bounds) : rect;
      final hit = validRect(clipped);
      if (hit != null) return hit;
    }

    final activePane = BeeWindowScope.layoutOf(ctx).activePane;
    if (activePane != null && !activePane.bounds.isEmpty) {
      final hit = validRect(
        Rect.fromCenter(center: activePane.bounds.center, width: 1, height: 1),
      );
      if (hit != null) return hit;
    }

    if (bounds != null && !bounds.isEmpty) {
      final hit = validRect(
        Rect.fromCenter(center: bounds.center, width: 1, height: 1),
      );
      if (hit != null) return hit;
    }
    return null;
  }

  if (context != null && context.mounted) {
    final resolved = fromContext(context);
    if (resolved != null) return resolved;
  }
  final rootCtx = globalNavigatorKey.currentContext;
  if (rootCtx != null && rootCtx.mounted) {
    final resolved = fromContext(rootCtx);
    if (resolved != null) return resolved;
  }
  return const Rect.fromLTWH(0, 0, 1, 1);
}
