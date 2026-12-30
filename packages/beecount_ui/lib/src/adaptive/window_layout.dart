import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/widgets.dart';

/// Standard adaptive width breakpoints (compact < 600, medium 600–839,
/// expanded >= 840) aligned with Material / Android WindowSizeClass & iPad
/// multitasking sizes.
enum BeeWindowWidthClass { compact, medium, expanded }

/// Computed layout metrics for the top-level Parallel Pages ("平行视界")
/// workspace: Left Navigation Rail + intact Primary (Master) page + independent
/// Secondary (Detail/Workspace) page, avoiding physical vertical hinges and
/// collapsing cleanly to the classic single-pane phone layout on narrow or
/// short screens.
@immutable
class BeeParallelLayout {
  const BeeParallelLayout.single()
      : isParallel = false,
        physicalSplit = false,
        railWidth = 0,
        paneGap = 0,
        outerInset = 0,
        primaryWidth = 0,
        secondaryWidth = 0,
        maxTotalWidth = double.infinity,
        railBounds = null,
        primaryBounds = null,
        secondaryBounds = null;

  const BeeParallelLayout.continuous({
    required this.railWidth,
    required this.paneGap,
    required this.outerInset,
    required this.primaryWidth,
    required this.secondaryWidth,
    required this.maxTotalWidth,
  })  : isParallel = true,
        physicalSplit = false,
        railBounds = null,
        primaryBounds = null,
        secondaryBounds = null;

  const BeeParallelLayout.physical({
    required this.railWidth,
    required this.outerInset,
    required Rect this.railBounds,
    required Rect this.primaryBounds,
    required Rect this.secondaryBounds,
  })  : isParallel = true,
        physicalSplit = true,
        paneGap = 0,
        primaryWidth = 0,
        secondaryWidth = 0,
        maxTotalWidth = double.infinity;

  final bool isParallel;
  final bool physicalSplit;
  final double railWidth;
  final double paneGap;
  final double outerInset;
  final double primaryWidth;
  final double secondaryWidth;
  final double maxTotalWidth;

  /// Root-window bounds for physical vertical-hinge foldables.
  final Rect? railBounds;
  final Rect? primaryBounds;
  final Rect? secondaryBounds;

  @override
  bool operator ==(Object other) =>
      other is BeeParallelLayout &&
      isParallel == other.isParallel &&
      physicalSplit == other.physicalSplit &&
      railWidth == other.railWidth &&
      paneGap == other.paneGap &&
      outerInset == other.outerInset &&
      primaryWidth == other.primaryWidth &&
      secondaryWidth == other.secondaryWidth &&
      maxTotalWidth == other.maxTotalWidth &&
      railBounds == other.railBounds &&
      primaryBounds == other.primaryBounds &&
      secondaryBounds == other.secondaryBounds;

  @override
  int get hashCode => Object.hash(
        isParallel,
        physicalSplit,
        railWidth,
        paneGap,
        outerInset,
        primaryWidth,
        secondaryWidth,
        maxTotalWidth,
        railBounds,
        primaryBounds,
        secondaryBounds,
      );
}

/// Computed layout metrics for a primary/secondary dual-pane presentation.
@immutable
class BeeDualPaneMetrics {
  const BeeDualPaneMetrics.single()
      : isDualPane = false,
        physicalSplit = false,
        primaryBounds = null,
        secondaryBounds = null,
        gap = 0,
        maxTotalWidth = double.infinity,
        hingeMargin = 0;

  const BeeDualPaneMetrics.physical({
    required Rect this.primaryBounds,
    required Rect this.secondaryBounds,
    this.hingeMargin = 8,
  })  : isDualPane = true,
        physicalSplit = true,
        gap = 0,
        maxTotalWidth = double.infinity;

  const BeeDualPaneMetrics.continuous({
    required this.gap,
    required this.maxTotalWidth,
  })  : isDualPane = true,
        physicalSplit = false,
        primaryBounds = null,
        secondaryBounds = null,
        hingeMargin = 0;

  final bool isDualPane;
  final bool physicalSplit;
  final Rect? primaryBounds;
  final Rect? secondaryBounds;
  final double gap;
  final double maxTotalWidth;
  final double hingeMargin;

  @override
  bool operator ==(Object other) =>
      other is BeeDualPaneMetrics &&
      isDualPane == other.isDualPane &&
      physicalSplit == other.physicalSplit &&
      primaryBounds == other.primaryBounds &&
      secondaryBounds == other.secondaryBounds &&
      gap == other.gap &&
      maxTotalWidth == other.maxTotalWidth &&
      hingeMargin == other.hingeMargin;

  @override
  int get hashCode => Object.hash(
        isDualPane,
        physicalSplit,
        primaryBounds,
        secondaryBounds,
        gap,
        maxTotalWidth,
        hingeMargin,
      );
}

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

  /// True when display features divide the window into multiple panes or trim
  /// an edge of the window with an opaque feature.
  bool get isPartitioned =>
      panes.length > 1 ||
      (activePane != null && activePane!.bounds != windowBounds);

  /// True when exactly two panes sit side-by-side across a vertical hinge/fold.
  bool get hasVerticalSplit {
    if (panes.length != 2) return false;
    final a = panes[0].bounds;
    final b = panes[1].bounds;
    return (a.top - b.top).abs() < 1 &&
        (a.bottom - b.bottom).abs() < 1 &&
        (a.right <= b.left || b.right <= a.left);
  }

  /// True when exactly two panes are stacked across a horizontal fold/hinge
  /// (tabletop posture).
  bool get hasHorizontalSplit {
    if (panes.length != 2) return false;
    final a = panes[0].bounds;
    final b = panes[1].bounds;
    return (a.left - b.left).abs() < 1 &&
        (a.right - b.right).abs() < 1 &&
        a.bottom <= b.top;
  }

  /// Primary pane in reading / top-to-bottom order for a 2-pane split, or the
  /// active pane otherwise.
  BeeWindowPane? get primarySplitPane =>
      (hasVerticalSplit || hasHorizontalSplit) ? panes.first : activePane;

  /// Secondary pane in reading / top-to-bottom order for a 2-pane split.
  BeeWindowPane? get secondarySplitPane =>
      (hasVerticalSplit || hasHorizontalSplit) ? panes.last : null;

  /// Keyboard-independent usable width of the active pane (or window).
  double get effectiveWidth =>
      activePane?.safeBounds.width ?? windowBounds.width;

  /// Keyboard-independent usable height of the active pane (or window).
  double get effectiveHeight =>
      activePane?.safeBounds.height ?? windowBounds.height;

  /// Width class of the active pane (or continuous window).
  BeeWindowWidthClass get widthClass {
    final w = effectiveWidth;
    if (w >= 840) return BeeWindowWidthClass.expanded;
    if (w >= 600) return BeeWindowWidthClass.medium;
    return BeeWindowWidthClass.compact;
  }

  /// Returns [pane.bounds] inset by [hingeMargin] ONLY on interior edges that
  /// adjoin a separating display feature (never outer window edges).
  Rect hingeClearedBounds(BeeWindowPane pane, {double hingeMargin = 8}) {
    if (hingeMargin <= 0 || pane.bounds == windowBounds) return pane.bounds;
    final b = pane.bounds;
    final left = b.left > windowBounds.left ? b.left + hingeMargin : b.left;
    final top = b.top > windowBounds.top ? b.top + hingeMargin : b.top;
    final right =
        b.right < windowBounds.right ? b.right - hingeMargin : b.right;
    final bottom =
        b.bottom < windowBounds.bottom ? b.bottom - hingeMargin : b.bottom;
    if (right <= left || bottom <= top) return b;
    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Returns [pane.safeBounds] intersected with [hingeClearedBounds].
  Rect hingeClearedSafeBounds(BeeWindowPane pane, {double hingeMargin = 8}) =>
      _within(hingeClearedBounds(pane, hingeMargin: hingeMargin),
          pane.safeBounds);

  /// Finds the pane containing or closest to [anchor], falling back to
  /// [activePane].
  BeeWindowPane? paneForAnchor(Offset? anchor) {
    if (anchor == null ||
        !anchor.isFinite ||
        !windowBounds.contains(anchor) ||
        panes.isEmpty) {
      return activePane;
    }
    return _select(panes, anchor, activePane?.bounds, Size.zero) ?? activePane;
  }

  /// Evaluates whether the top-level app shell should render the Parallel Pages
  /// ("平行视界") workspace: Left Navigation Rail + intact Primary page +
  /// independent Secondary sub-page Navigator.
  ///
  /// - Requires [minHeight] (default 480dp) so landscape short phones keep the
  ///   single-pane short-screen layout.
  /// - On physical vertical-hinge foldables, anchors the rail and primary page
  ///   strictly inside the left physical half (clear of the hinge) and the
  ///   secondary page strictly inside the right physical half.
  /// - On continuous wide windows (iPad portrait/landscape, unfolded iPhone Duo
  ///   and Android foldables), activates at [minContinuousWidth] (default 680dp).
  BeeParallelLayout resolveParallelLayout({
    double minContinuousWidth = 680,
    double minHeight = 480,
    double maxTotalWidth = 1220,
    double hingeMargin = 8,
    bool enabled = true,
  }) {
    if (!enabled || windowBounds.isEmpty) {
      return const BeeParallelLayout.single();
    }
    if (hasVerticalSplit) {
      final p0 = panes[0];
      final p1 = panes[1];
      final c0 = hingeClearedSafeBounds(p0, hingeMargin: hingeMargin);
      final c1 = hingeClearedSafeBounds(p1, hingeMargin: hingeMargin);
      const railW = 56.0;
      const inset = 6.0;
      const railGap = 6.0;
      final leftAvail = c0.width - inset - railW - railGap;
      final rightAvail = c1.width - inset;
      if (leftAvail >= 260 &&
          rightAvail >= 280 &&
          math.min(c0.height, c1.height) >= minHeight) {
        final top = math.max(c0.top, c1.top) + inset;
        final bottom = math.min(c0.bottom, c1.bottom) - inset;
        if (bottom - top >= minHeight - inset * 2) {
          final railRect = Rect.fromLTRB(
            c0.left + inset,
            top,
            c0.left + inset + railW,
            bottom,
          );
          final primaryRect = Rect.fromLTRB(
            railRect.right + railGap,
            top,
            c0.right,
            bottom,
          );
          final secondaryRect = Rect.fromLTRB(
            c1.left,
            top,
            c1.right - inset,
            bottom,
          );
          return BeeParallelLayout.physical(
            railWidth: railW,
            outerInset: inset,
            railBounds: railRect,
            primaryBounds: primaryRect,
            secondaryBounds: secondaryRect,
          );
        }
      }
      return const BeeParallelLayout.single();
    }
    if (!isPartitioned && activePane != null) {
      final safe = activePane!.safeBounds;
      if (safe.width >= minContinuousWidth && safe.height >= minHeight) {
        final cappedWidth = math.min(safe.width, maxTotalWidth);
        final outerInset = cappedWidth >= 960
            ? 12.0
            : cappedWidth >= 780
                ? 10.0
                : 8.0;
        final railW = cappedWidth >= 900
            ? 64.0
            : cappedWidth >= 780
                ? 58.0
                : 56.0;
        final paneGap = cappedWidth >= 960
            ? 12.0
            : cappedWidth >= 780
                ? 10.0
                : 8.0;
        final railGap = paneGap;
        final panesAvail =
            cappedWidth - outerInset * 2 - railW - railGap - paneGap;
        if (panesAvail >= 560) {
          final minPane = panesAvail >= 640 ? 320.0 : 280.0;
          final maxLeft = math.min(420.0, panesAvail - minPane);
          final primaryW = (panesAvail * 0.455)
              .clamp(minPane, math.max(minPane, maxLeft))
              .toDouble();
          final secondaryW = panesAvail - primaryW;
          return BeeParallelLayout.continuous(
            railWidth: railW,
            paneGap: paneGap,
            outerInset: outerInset,
            primaryWidth: primaryW,
            secondaryWidth: secondaryW,
            maxTotalWidth: maxTotalWidth,
          );
        }
      }
    }
    return const BeeParallelLayout.single();
  }

  /// Evaluates whether a page can present a dual-pane layout either across a
  /// vertical physical hinge or on a continuous wide window (unfolded foldable,
  /// iPad portrait/landscape, tablet/desktop).
  BeeDualPaneMetrics resolveDualPane({
    required double minPrimaryWidth,
    required double minSecondaryWidth,
    double minHeight = 480,
    double gap = 16,
    double maxTotalWidth = 1200,
    double hingeMargin = 8,
    bool enabled = true,
  }) {
    if (!enabled || windowBounds.isEmpty) {
      return const BeeDualPaneMetrics.single();
    }
    if (hasVerticalSplit) {
      final p0 = panes[0];
      final p1 = panes[1];
      final c0 = hingeClearedBounds(p0, hingeMargin: hingeMargin);
      final c1 = hingeClearedBounds(p1, hingeMargin: hingeMargin);
      final s0 = _within(c0, p0.safeBounds);
      final s1 = _within(c1, p1.safeBounds);
      if (s0.width >= minPrimaryWidth &&
          s1.width >= minSecondaryWidth &&
          math.min(s0.height, s1.height) >= minHeight) {
        return BeeDualPaneMetrics.physical(
          primaryBounds: c0,
          secondaryBounds: c1,
          hingeMargin: hingeMargin,
        );
      }
      return const BeeDualPaneMetrics.single();
    }
    if (!isPartitioned && activePane != null) {
      final safe = activePane!.safeBounds;
      if (safe.width >= minPrimaryWidth + gap + minSecondaryWidth &&
          safe.height >= minHeight) {
        return BeeDualPaneMetrics.continuous(
          gap: gap,
          maxTotalWidth: maxTotalWidth,
        );
      }
    }
    return const BeeDualPaneMetrics.single();
  }

  /// Evaluates whether a horizontal half-opened fold has enough clear upper and
  /// lower room (not occluded by the IME) for tabletop split mode (e.g. M1
  /// attachment preview above, controls below).
  bool canUseTabletopSplit({
    double minUpperHeight = 140,
    double minLowerHeight = 132,
    double hingeMargin = 8,
    bool enabled = true,
  }) {
    if (!enabled || !hasHorizontalSplit) return false;
    final upper = hingeClearedSafeBounds(panes[0], hingeMargin: hingeMargin);
    final lowerBounds = hingeClearedBounds(panes[1], hingeMargin: hingeMargin);
    final lowerVisible = _within(lowerBounds, panes[1].visibleBounds);
    return upper.height >= minUpperHeight &&
        lowerVisible.height >= minLowerHeight;
  }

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
