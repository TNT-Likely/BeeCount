import 'dart:math' as math;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart' show immutable, listEquals;
import 'package:flutter/widgets.dart';

/// Compile-time allowlist for instant rollback (`--dart-define=BEECOUNT_DUAL_PANES=none`).
@immutable
class BeeAdaptiveConfig {
  const BeeAdaptiveConfig({this.parallelWorkspace = true});

  const BeeAdaptiveConfig.disabled() : parallelWorkspace = false;

  factory BeeAdaptiveConfig.fromEnvironment() {
    const raw = String.fromEnvironment(
      'BEECOUNT_DUAL_PANES',
      defaultValue: 'all',
    );
    return BeeAdaptiveConfig.parse(raw);
  }

  factory BeeAdaptiveConfig.parse(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty ||
        trimmed == 'none' ||
        trimmed == 'off' ||
        trimmed == 'false') {
      return const BeeAdaptiveConfig.disabled();
    }
    return const BeeAdaptiveConfig(parallelWorkspace: true);
  }

  final bool parallelWorkspace;

  @override
  bool operator ==(Object other) =>
      other is BeeAdaptiveConfig &&
      parallelWorkspace == other.parallelWorkspace;

  @override
  int get hashCode => parallelWorkspace.hashCode;
}

/// Computed layout metrics for BeeCount's Parallel Pages ("真·平行视界") shell:
/// strictly symmetric 50:50 Primary (Master + floating LedgerTabBar) &
/// Secondary (full-height Workspace/Detail) panes with zero side/top chrome.
@immutable
class BeeParallelLayout {
  const BeeParallelLayout.single()
      : isParallel = false,
        physicalSplit = false,
        paneGap = 0,
        outerInset = 0,
        primaryWidth = 0,
        secondaryWidth = 0,
        maxTotalWidth = double.infinity,
        primaryBounds = null,
        secondaryBounds = null;

  const BeeParallelLayout.continuous({
    required this.paneGap,
    required this.outerInset,
    required this.primaryWidth,
    required this.secondaryWidth,
    required this.maxTotalWidth,
  })  : isParallel = true,
        physicalSplit = false,
        primaryBounds = null,
        secondaryBounds = null;

  const BeeParallelLayout.physical({
    required this.outerInset,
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
  final double paneGap;
  final double outerInset;
  final double primaryWidth;
  final double secondaryWidth;
  final double maxTotalWidth;

  /// Root-window bounds for physical vertical-hinge foldables.
  final Rect? primaryBounds;
  final Rect? secondaryBounds;

  @override
  bool operator ==(Object other) =>
      other is BeeParallelLayout &&
      isParallel == other.isParallel &&
      physicalSplit == other.physicalSplit &&
      paneGap == other.paneGap &&
      outerInset == other.outerInset &&
      primaryWidth == other.primaryWidth &&
      secondaryWidth == other.secondaryWidth &&
      maxTotalWidth == other.maxTotalWidth &&
      primaryBounds == other.primaryBounds &&
      secondaryBounds == other.secondaryBounds;

  @override
  int get hashCode => Object.hash(
        isParallel,
        physicalSplit,
        paneGap,
        outerInset,
        primaryWidth,
        secondaryWidth,
        maxTotalWidth,
        primaryBounds,
        secondaryBounds,
      );
}

/// Root-overlay coordinates for one area of the window.
@immutable
class BeeWindowPane {
  const BeeWindowPane._(this.bounds, this.safeBounds, this.visibleBounds);

  final Rect bounds;
  final Rect safeBounds;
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

/// Pure window geometry resolver for foldables, iPad, and phones.
@immutable
class BeeWindowLayout {
  const BeeWindowLayout._(
    this.windowBounds,
    this.panes,
    this.occlusions,
    this.activePane,
  );

  final Rect windowBounds;
  final List<BeeWindowPane> panes;
  final List<Rect> occlusions;
  final BeeWindowPane? activePane;

  bool get isPartitioned =>
      panes.length > 1 ||
      (activePane != null && activePane!.bounds != windowBounds);

  bool get hasVerticalSplit {
    if (panes.length != 2) return false;
    final a = panes[0].bounds;
    final b = panes[1].bounds;
    return (a.top - b.top).abs() < 1 &&
        (a.bottom - b.bottom).abs() < 1 &&
        (a.right <= b.left || b.right <= a.left);
  }

  bool get hasHorizontalSplit {
    if (panes.length != 2) return false;
    final a = panes[0].bounds;
    final b = panes[1].bounds;
    return (a.left - b.left).abs() < 1 &&
        (a.right - b.right).abs() < 1 &&
        a.bottom <= b.top;
  }

  /// Insets [pane.bounds] by [hingeMargin] only on interior hinge edges.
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

  Rect hingeClearedSafeBounds(BeeWindowPane pane, {double hingeMargin = 8}) =>
      _within(hingeClearedBounds(pane, hingeMargin: hingeMargin),
          pane.safeBounds);

  /// Evaluates whether the top-level shell activates symmetric 50:50 Parallel
  /// Pages ("真·平行视界"):
  /// - Requires [minHeight] (default 480dp) so short landscape phones stay
  ///   single-pane.
  /// - On physical vertical-hinge foldables, fills the left and right physical
  ///   halves cleanly clear of the hinge (requiring `>= 280dp` per half).
  /// - On continuous wide windows (iPad portrait/landscape, unfolded iPhone Duo
  ///   and flat Android foldables), activates at [minContinuousWidth] (default
  ///   680dp) with exact 50:50 primary/secondary widths.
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
      final c0 = hingeClearedSafeBounds(panes[0], hingeMargin: hingeMargin);
      final c1 = hingeClearedSafeBounds(panes[1], hingeMargin: hingeMargin);
      const inset = 6.0;
      final leftAvail = c0.width - inset;
      final rightAvail = c1.width - inset;
      if (leftAvail >= 280 &&
          rightAvail >= 280 &&
          math.min(c0.height, c1.height) >= minHeight) {
        final top = math.max(c0.top, c1.top) + inset;
        final bottom = math.min(c0.bottom, c1.bottom) - inset;
        if (bottom - top >= minHeight - inset * 2) {
          return BeeParallelLayout.physical(
            outerInset: inset,
            primaryBounds: Rect.fromLTRB(c0.left + inset, top, c0.right, bottom),
            secondaryBounds:
                Rect.fromLTRB(c1.left, top, c1.right - inset, bottom),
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
        final paneGap = cappedWidth >= 960
            ? 12.0
            : cappedWidth >= 780
                ? 10.0
                : 8.0;
        final panesAvail = cappedWidth - outerInset * 2 - paneGap;
        if (panesAvail >= 560) {
          final primaryW = panesAvail / 2;
          final secondaryW = panesAvail - primaryW;
          return BeeParallelLayout.continuous(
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

  static BeeWindowLayout resolve({
    required Size windowSize,
    Iterable<DisplayFeature> displayFeatures = const <DisplayFeature>[],
    EdgeInsets viewPadding = EdgeInsets.zero,
    EdgeInsets viewInsets = EdgeInsets.zero,
    TextDirection textDirection = TextDirection.ltr,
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
    final active = panes
        .where((p) => !p.safeBounds.isEmpty)
        .fold<BeeWindowPane?>(null, (best, pane) {
      if (best == null) return pane;
      return _area(pane.safeBounds) > _area(best.safeBounds) ? pane : best;
    });
    return BeeWindowLayout._(
      window,
      List.unmodifiable(panes),
      List.unmodifiable(occlusions.toList()..sort(compare)),
      active,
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
  bool changed;
  do {
    changed = false;
    for (final separator in separators) {
      final next = <Rect>[];
      for (final zone in zones) {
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

double _area(Rect rect) => rect.isEmpty ? 0.0 : rect.width * rect.height;
