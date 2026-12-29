import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/widgets.dart';

/// Root-overlay coordinates for one area of the window.
@immutable
class BeeWindowPane {
  const BeeWindowPane._(this.bounds, this.safeBounds, this.visibleBounds);

  /// Physical area delimited by the window and its separating features.
  final Rect bounds;

  /// Area after applying the window's system padding. Use this for layout
  /// density so showing the keyboard does not change the form's layout mode.
  final Rect safeBounds;

  /// Area remaining with both system padding and keyboard insets applied.
  ///
  /// A parent that already resized uses the intersection with its actual
  /// bounds. Subtracting the inset from that parent a second time is unsafe.
  final Rect visibleBounds;

  @override
  bool operator ==(Object other) =>
      other is BeeWindowPane &&
      bounds == other.bounds &&
      safeBounds == other.safeBounds &&
      visibleBounds == other.visibleBounds;

  @override
  int get hashCode => Object.hash(bounds, safeBounds, visibleBounds);
}

/// Window geometry with no dependency on navigation, app state, or rendering.
///
/// Inputs and outputs are in the root overlay's logical pixels. The window
/// origin is zero. Use `MediaQueryData.viewPadding` for [resolve]'s
/// `viewPadding`, since `padding` changes when the keyboard is shown.
@immutable
class BeeWindowLayout {
  const BeeWindowLayout._(
    this.windowBounds,
    this.panes,
    this.occlusions,
    this.activePane,
  );

  final Rect windowBounds;

  /// Physical panes in top-to-bottom reading order, then left-to-right or
  /// right-to-left for panes with the same top edge.
  final List<BeeWindowPane> panes;

  /// Effective feature bounds, including localized obstructions and
  /// zero-width or zero-height half-open folds. Callers can use this list
  /// to avoid a local obstruction even if it does not divide a pane.
  final List<Rect> occlusions;

  /// Chosen pane, or null if there is no area clear of the separators and
  /// system padding.
  final BeeWindowPane? activePane;

  /// Resolves geometry without choosing app-specific width or height classes.
  ///
  /// [minimumPaneSize] is measured against the keyboard-independent safe
  /// bounds. If no pane fits, the caller can use a smaller layout in the
  /// selected usable pane. An [anchor] inside the window prefers its closest
  /// pane. Ties prefer overlap with [previousPane], then larger safe area, then
  /// reading order. Keep the root navigator and overlays in the full window.
  static BeeWindowLayout resolve({
    required Size windowSize,
    Iterable<DisplayFeature> displayFeatures = const <DisplayFeature>[],
    EdgeInsets viewPadding = EdgeInsets.zero,
    EdgeInsets viewInsets = EdgeInsets.zero,
    TextDirection textDirection = TextDirection.ltr,
    Offset? anchor,
    Rect? previousPane,
    Size minimumPaneSize = Size.zero,
  }) {
    if (!windowSize.isFinite || windowSize.isEmpty) {
      return const BeeWindowLayout._(Rect.zero, [], [], null);
    }
    final window = Offset.zero & windowSize;
    final occlusions = <Rect>{};
    final separators = <Rect>{};
    for (final feature in displayFeatures) {
      final bounds = feature.bounds;
      if (!bounds.isFinite ||
          bounds.width < 0 ||
          bounds.height < 0 ||
          bounds.width == 0 && bounds.height == 0) {
        continue;
      }
      final clipped = bounds.intersect(window);
      final visibleArea = !clipped.isEmpty;
      final clippedVerticalLine =
          bounds.width == 0 && clipped.width == 0 && clipped.height > 0;
      final clippedHorizontalLine =
          bounds.height == 0 && clipped.height == 0 && clipped.width > 0;
      if (!visibleArea &&
          !((clippedVerticalLine || clippedHorizontalLine) &&
              feature.state == DisplayFeatureState.postureHalfOpened)) {
        continue;
      }
      occlusions.add(clipped);
      if (feature.type != DisplayFeatureType.cutout) {
        separators.add(clipped);
      }
    }

    final safe = _inset(window, viewPadding, EdgeInsets.zero);
    final visible = _inset(window, viewPadding, viewInsets);
    int compare(Rect a, Rect b) => _compareBounds(a, b, textDirection);
    final orderedSeparators = separators.toList()
      ..sort((a, b) => _compareBounds(a, b, TextDirection.ltr));
    final zones = _split(window, orderedSeparators)..sort(compare);
    final panes = [
      for (final zone in zones)
        BeeWindowPane._(
          zone,
          _within(zone, safe),
          _within(zone, visible),
        ),
    ];
    final inWindowAnchor =
        anchor != null && window.contains(anchor) ? anchor : null;
    return BeeWindowLayout._(
      window,
      List.unmodifiable(panes),
      List.unmodifiable(occlusions.toList()..sort(compare)),
      _select(panes, inWindowAnchor, previousPane, minimumPaneSize),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BeeWindowLayout &&
      windowBounds == other.windowBounds &&
      listEquals(panes, other.panes) &&
      listEquals(occlusions, other.occlusions) &&
      activePane == other.activePane;

  @override
  int get hashCode => Object.hash(
        windowBounds,
        Object.hashAll(panes),
        Object.hashAll(occlusions),
        activePane,
      );
}

List<Rect> _split(Rect window, List<Rect> separators) {
  var zones = [window];
  // A partial feature can begin to span a pane after another split.
  // Repeat until no pane shrinks or splits. Every boundary comes from the
  // window or a feature, and every resulting pane is inside its input pane.
  bool changed;
  do {
    changed = false;
    for (final separator in separators) {
      final next = <Rect>[];
      for (final zone in zones) {
        // Keep zero-width or zero-height folds eligible. The Flutter splitter
        // checks that the feature spans the width or height of this pane.
        final overlap = zone.intersect(separator);
        if (overlap.width < 0 || overlap.height < 0) {
          next.add(zone);
          continue;
        }
        final parts = DisplayFeatureSubScreen.subScreensInBounds(
          zone,
          [separator],
        ).toList();
        if (parts.length != 1 || parts.single != zone) changed = true;
        next.addAll(parts);
      }
      zones = next;
    }
  } while (changed);
  return zones;
}

int _compareBounds(Rect a, Rect b, TextDirection direction) {
  final top = a.top.compareTo(b.top);
  if (top != 0) return top;
  final start = direction == TextDirection.ltr
      ? a.left.compareTo(b.left)
      : b.right.compareTo(a.right);
  if (start != 0) return start;
  final bottom = a.bottom.compareTo(b.bottom);
  if (bottom != 0) return bottom;
  return direction == TextDirection.ltr
      ? a.right.compareTo(b.right)
      : b.left.compareTo(a.left);
}

Rect _inset(Rect rect, EdgeInsets padding, EdgeInsets insets) {
  // Flutter treats these as distances from window edges. Their union is
  // the larger value on each edge.
  double union(double a, double b) =>
      math.max(a.isNaN ? 0.0 : a, b.isNaN ? 0.0 : b);
  final left = (rect.left + union(padding.left, insets.left))
      .clamp(rect.left, rect.right);
  final top =
      (rect.top + union(padding.top, insets.top)).clamp(rect.top, rect.bottom);
  return Rect.fromLTRB(
    left,
    top,
    (rect.right - union(padding.right, insets.right)).clamp(left, rect.right),
    (rect.bottom - union(padding.bottom, insets.bottom))
        .clamp(top, rect.bottom),
  );
}

Rect _within(Rect outer, Rect rect) => Rect.fromLTRB(
      rect.left.clamp(outer.left, outer.right),
      rect.top.clamp(outer.top, outer.bottom),
      rect.right.clamp(outer.left, outer.right),
      rect.bottom.clamp(outer.top, outer.bottom),
    );

BeeWindowPane? _select(
  List<BeeWindowPane> panes,
  Offset? anchor,
  Rect? previousPane,
  Size minimumSize,
) {
  final usable = panes.where((p) => !p.safeBounds.isEmpty);
  final fits = usable.where((pane) =>
      pane.safeBounds.width >= minimumSize.width &&
      pane.safeBounds.height >= minimumSize.height);
  if (previousPane != null &&
      (!previousPane.isFinite || previousPane.isEmpty)) {
    previousPane = null;
  }
  BeeWindowPane? best;
  var bestDistance = double.infinity;
  var bestOverlap = -1.0;
  var bestArea = -1.0;
  for (final pane in fits.isNotEmpty ? fits : usable) {
    final distance =
        anchor == null ? 0.0 : _distanceSquared(anchor, pane.bounds);
    final overlap =
        previousPane == null ? 0.0 : _area(previousPane.intersect(pane.bounds));
    final area = _area(pane.safeBounds);
    if (best == null ||
        distance < bestDistance ||
        distance == bestDistance &&
            (overlap > bestOverlap ||
                overlap == bestOverlap && area > bestArea)) {
      best = pane;
      bestDistance = distance;
      bestOverlap = overlap;
      bestArea = area;
    }
  }
  return best;
}

double _distanceSquared(Offset p, Rect r) {
  final dx = p.dx - p.dx.clamp(r.left, r.right);
  final dy = p.dy - p.dy.clamp(r.top, r.bottom);
  return dx * dx + dy * dy;
}

double _area(Rect rect) => rect.isEmpty ? 0.0 : rect.width * rect.height;
