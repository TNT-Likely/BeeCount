import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _window = Size(674, 840);
const _bookHinge = DisplayFeature(
  bounds: Rect.fromLTRB(331, 0, 343, 840),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.unknown,
);
const _tabletopFold = DisplayFeature(
  bounds: Rect.fromLTRB(0, 420, 674, 420),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

BeeWindowLayout _resolve({
  Size size = _window,
  Iterable<DisplayFeature> features = const [],
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets insets = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
}) =>
    BeeWindowLayout.resolve(
      windowSize: size,
      displayFeatures: features,
      viewPadding: padding,
      viewInsets: insets,
      textDirection: direction,
    );

List<Rect> _boundsOf(BeeWindowLayout layout) =>
    layout.panes.map((pane) => pane.bounds).toList();

void main() {
  group('BeeWindowLayout.resolve', () {
    test('uses a continuous window with no feature or a zero-width flat fold',
        () {
      final continuous = _resolve();
      final flatFold = _resolve(features: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(337, 0, 337, 840),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureFlat,
        ),
      ]);

      expect(continuous.windowBounds, const Rect.fromLTRB(0, 0, 674, 840));
      expect(_boundsOf(continuous), [continuous.windowBounds]);
      expect(continuous.isPartitioned, isFalse);
      expect(continuous.hasVerticalSplit, isFalse);
      expect(continuous.hasHorizontalSplit, isFalse);
      expect(continuous.activePane, continuous.panes.single);
      expect(flatFold, continuous);
      expect(flatFold.hashCode, continuous.hashCode);
    });

    test('splits on vertical half-open folds even when the width is zero', () {
      const bookFold = DisplayFeature(
        bounds: Rect.fromLTRB(337, 0, 337, 840),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      );
      final layout = _resolve(features: const [bookFold]);

      expect(_boundsOf(layout), const [
        Rect.fromLTRB(0, 0, 337, 840),
        Rect.fromLTRB(337, 0, 674, 840),
      ]);
      expect(layout.isPartitioned, isTrue);
      expect(layout.hasVerticalSplit, isTrue);
      expect(layout.hasHorizontalSplit, isFalse);
      expect(layout.activePane, layout.panes.first);
      expect(layout.occlusions, [bookFold.bounds]);
    });

    test('splits across an opaque hinge and follows LTR/RTL reading order', () {
      final ltr = _resolve(features: const [_bookHinge]);
      final rtl = _resolve(
        features: const [_bookHinge],
        direction: TextDirection.rtl,
      );

      const leftBounds = Rect.fromLTRB(0, 0, 331, 840);
      const rightBounds = Rect.fromLTRB(343, 0, 674, 840);
      expect(_boundsOf(ltr), [leftBounds, rightBounds]);
      expect(_boundsOf(rtl), [rightBounds, leftBounds]);
      expect(ltr.hasVerticalSplit, isTrue);
      expect(rtl.hasVerticalSplit, isTrue);
      expect(ltr.activePane?.bounds, leftBounds);
      expect(rtl.activePane?.bounds, rightBounds);
      expect(ltr.occlusions, [_bookHinge.bounds]);
    });

    test('selects the largest non-empty safe-area pane as activePane', () {
      const offCenter = DisplayFeature(
        bounds: Rect.fromLTRB(210, 0, 220, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final layout = _resolve(features: const [offCenter]);

      expect(_boundsOf(layout), const [
        Rect.fromLTRB(0, 0, 210, 840),
        Rect.fromLTRB(220, 0, 674, 840),
      ]);
      expect(layout.activePane?.bounds, const Rect.fromLTRB(220, 0, 674, 840));
    });

    test('applies safe and visible insets only where each pane meets edges',
        () {
      final layout = _resolve(
        features: const [_tabletopFold],
        padding: const EdgeInsets.fromLTRB(12, 24, 8, 16),
        insets: const EdgeInsets.only(bottom: 300),
      );
      final upper = layout.panes.first;
      final lower = layout.panes.last;

      expect(layout.hasHorizontalSplit, isTrue);
      expect(upper.safeBounds, const Rect.fromLTRB(12, 24, 666, 420));
      expect(upper.visibleBounds, upper.safeBounds);
      expect(lower.safeBounds, const Rect.fromLTRB(12, 420, 666, 824));
      expect(lower.visibleBounds, const Rect.fromLTRB(12, 420, 666, 540));
      // Lower safe height (404) > upper safe height (396), so lower is active.
      expect(layout.activePane, lower);
      expect(
        _resolve(features: const [_tabletopFold]).activePane?.bounds.top,
        0,
      );
    });

    test('handles completely obscured areas without invalid rectangles', () {
      final keyboard = _resolve(
        features: const [_tabletopFold],
        padding: const EdgeInsets.only(top: 20),
        insets: const EdgeInsets.only(bottom: double.infinity),
      );
      final unsafe = _resolve(
        padding: const EdgeInsets.only(top: 900, bottom: 16),
      );

      expect(
        keyboard.panes.every((pane) => pane.visibleBounds.isEmpty),
        isTrue,
      );
      expect(
        keyboard.panes.every((pane) => !pane.safeBounds.isEmpty),
        isTrue,
      );
      expect(unsafe.panes.single.safeBounds.height, 0);
      expect(unsafe.activePane, isNull);
    });

    test('handles intersecting and partial separators in any input order', () {
      const leftBar = DisplayFeature(
        bounds: Rect.fromLTRB(-20, 200, 331, 220),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final a = _resolve(features: const [leftBar, _bookHinge, _tabletopFold]);
      final b = _resolve(features: const [_tabletopFold, _bookHinge, leftBar]);
      final rtl = _resolve(
        features: const [_tabletopFold, leftBar, _bookHinge],
        direction: TextDirection.rtl,
      );

      expect(_boundsOf(a), const [
        Rect.fromLTRB(0, 0, 331, 200),
        Rect.fromLTRB(343, 0, 674, 420),
        Rect.fromLTRB(0, 220, 331, 420),
        Rect.fromLTRB(0, 420, 331, 840),
        Rect.fromLTRB(343, 420, 674, 840),
      ]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(_boundsOf(rtl), unorderedEquals(_boundsOf(a)));
      expect(a.occlusions, contains(const Rect.fromLTRB(0, 200, 331, 220)));
    });

    test('keeps localized obstructions without partitioning the window', () {
      const localCutout = DisplayFeature(
        bounds: Rect.fromLTRB(20, 0, 48, 24),
        type: DisplayFeatureType.cutout,
        state: DisplayFeatureState.unknown,
      );
      const localFold = DisplayFeature(
        bounds: Rect.fromLTRB(300, 20, 300, 120),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      );
      final layout = _resolve(
        features: const [localCutout, localFold],
        padding: const EdgeInsets.only(top: 24),
      );

      expect(_boundsOf(layout), [layout.windowBounds]);
      expect(layout.isPartitioned, isFalse);
      expect(layout.occlusions, [localCutout.bounds, localFold.bounds]);
      expect(layout.activePane?.safeBounds.top, 24);
    });

    test('ignores malformed and off-window features', () {
      final layout = _resolve(features: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(double.nan, 0, 340, 840),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
        DisplayFeature(
          bounds: Rect.fromLTRB(800, 0, 801, 840),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
        DisplayFeature(
          bounds: Rect.fromLTRB(400, 0, 350, 840),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.unknown,
        ),
        DisplayFeature(
          bounds: Rect.fromLTRB(200, 300, 200, 300),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ]);

      expect(layout, _resolve());
    });

    test('permits edge coverage and returns no pane for a covered window', () {
      const edge = DisplayFeature(
        bounds: Rect.fromLTRB(-20, 0, 20, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      const coversWindow = DisplayFeature(
        bounds: Rect.fromLTRB(-20, 0, 700, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );

      final edged = _resolve(features: const [edge]);
      expect(_boundsOf(edged), [const Rect.fromLTRB(20, 0, 674, 840)]);
      expect(edged.isPartitioned, isTrue);

      final covered = _resolve(features: const [coversWindow]);
      expect(covered.panes, isEmpty);
      expect(covered.activePane, isNull);
      expect(covered.occlusions, [covered.windowBounds]);
    });

    test('returns no pane for zero, negative, or unbounded dimensions', () {
      for (final size in const [
        Size.zero,
        Size(-1, 800),
        Size(double.infinity, 800),
        Size(400, double.nan),
      ]) {
        final layout = BeeWindowLayout.resolve(windowSize: size);
        expect(layout.panes, isEmpty);
        expect(layout.activePane, isNull);
        expect(layout.windowBounds, Rect.zero);
      }
    });

    test('insets hingeClearedBounds and hingeClearedSafeBounds on interior edges only',
        () {
      final hinged = _resolve(
        features: const [_bookHinge],
        padding: const EdgeInsets.fromLTRB(10, 24, 10, 16),
      );
      expect(
        hinged.hingeClearedBounds(hinged.panes[0], hingeMargin: 8),
        const Rect.fromLTRB(0, 0, 323, 840),
      );
      expect(
        hinged.hingeClearedBounds(hinged.panes[1], hingeMargin: 8),
        const Rect.fromLTRB(351, 0, 674, 840),
      );
      expect(
        hinged.hingeClearedSafeBounds(hinged.panes[0], hingeMargin: 8),
        const Rect.fromLTRB(10, 24, 323, 824),
      );
      expect(
        hinged.hingeClearedSafeBounds(hinged.panes[1], hingeMargin: 8),
        const Rect.fromLTRB(351, 24, 664, 824),
      );
    });
  });

  group('BeeAdaptiveConfig.parse', () {
    test('parses enabled and rollback tokens cleanly', () {
      expect(
        BeeAdaptiveConfig.parse('all'),
        const BeeAdaptiveConfig(parallelWorkspace: true),
      );
      expect(
        BeeAdaptiveConfig.parse('home'),
        const BeeAdaptiveConfig(parallelWorkspace: true),
      );
      expect(BeeAdaptiveConfig.parse('  ALL  ').parallelWorkspace, isTrue);

      for (final raw in const ['', '   ', 'none', 'NONE', 'off', 'false', ' False ']) {
        final parsed = BeeAdaptiveConfig.parse(raw);
        expect(parsed, const BeeAdaptiveConfig.disabled(), reason: 'raw="$raw"');
        expect(parsed.parallelWorkspace, isFalse, reason: 'raw="$raw"');
        expect(
          parsed.hashCode,
          const BeeAdaptiveConfig.disabled().hashCode,
          reason: 'raw="$raw"',
        );
      }
    });
  });

  group('BeeWindowLayout.resolveParallelLayout', () {
    test('resolves exact 50:50 continuous layout on iPad Pro 11 landscape (1210x834)',
        () {
      final landscape =
          BeeWindowLayout.resolve(windowSize: const Size(1210, 834));
      final parallel = landscape.resolveParallelLayout();

      expect(parallel.isParallel, isTrue);
      expect(parallel.physicalSplit, isFalse);
      expect(parallel.outerInset, 12);
      expect(parallel.paneGap, 12);
      expect(parallel.primaryWidth, 587);
      expect(parallel.secondaryWidth, 587);
      expect(parallel.primaryBounds, isNull);
      expect(parallel.secondaryBounds, isNull);
      expect(
        parallel.outerInset * 2 +
            parallel.paneGap +
            parallel.primaryWidth +
            parallel.secondaryWidth,
        closeTo(1210, 0.001),
      );
      expect(parallel, landscape.resolveParallelLayout());
      expect(parallel.hashCode, landscape.resolveParallelLayout().hashCode);

      // Wider iPad Pro 13 (1366x1024) caps at maxTotalWidth (1220) with 50:50 panes.
      final wideIpad =
          BeeWindowLayout.resolve(windowSize: const Size(1366, 1024));
      final wideParallel = wideIpad.resolveParallelLayout();
      expect(wideParallel.isParallel, isTrue);
      expect(wideParallel.outerInset, 12);
      expect(wideParallel.paneGap, 12);
      expect(wideParallel.maxTotalWidth, 1220);
      expect(wideParallel.primaryWidth, 592);
      expect(wideParallel.secondaryWidth, 592);
    });

    test('resolves exact 50:50 continuous layout on iPad Pro 11 portrait (834x1210)',
        () {
      final portrait =
          BeeWindowLayout.resolve(windowSize: const Size(834, 1210));
      final parallel = portrait.resolveParallelLayout();

      expect(parallel.isParallel, isTrue);
      expect(parallel.physicalSplit, isFalse);
      expect(parallel.outerInset, 10);
      expect(parallel.paneGap, 10);
      expect(parallel.primaryWidth, 402);
      expect(parallel.secondaryWidth, 402);
      expect(
        parallel.outerInset * 2 +
            parallel.paneGap +
            parallel.primaryWidth +
            parallel.secondaryWidth,
        closeTo(834, 0.001),
      );
    });

    test('respects right safe-area padding on unfolded iPhone Duo (951x669)',
        () {
      final duo = BeeWindowLayout.resolve(
        windowSize: const Size(951, 669),
        viewPadding: const EdgeInsets.only(right: 44),
      );
      expect(duo.activePane?.safeBounds.width, 907);

      final parallel = duo.resolveParallelLayout();
      expect(parallel.isParallel, isTrue);
      expect(parallel.physicalSplit, isFalse);
      expect(parallel.outerInset, 10);
      expect(parallel.paneGap, 10);
      expect(parallel.primaryWidth, 438.5);
      expect(parallel.secondaryWidth, 438.5);
      expect(
        parallel.outerInset * 2 +
            parallel.paneGap +
            parallel.primaryWidth +
            parallel.secondaryWidth,
        closeTo(907, 0.001),
      );
    });

    test('stays single-pane on compact phones and activates exact 50:50 at 680dp boundary',
        () {
      for (final size in const [
        Size(393, 852),
        Size(600, 840),
        Size(679, 840),
      ]) {
        final compact = BeeWindowLayout.resolve(windowSize: size);
        final parallel = compact.resolveParallelLayout();
        expect(parallel.isParallel, isFalse, reason: '$size');
        expect(parallel.physicalSplit, isFalse, reason: '$size');
        expect(parallel, const BeeParallelLayout.single(), reason: '$size');
      }

      final boundary =
          BeeWindowLayout.resolve(windowSize: const Size(680, 840));
      final boundaryParallel = boundary.resolveParallelLayout();
      expect(boundaryParallel.isParallel, isTrue);
      expect(boundaryParallel.physicalSplit, isFalse);
      expect(boundaryParallel.outerInset, 8);
      expect(boundaryParallel.paneGap, 8);
      expect(boundaryParallel.primaryWidth, 328);
      expect(boundaryParallel.secondaryWidth, 328);
    });

    test('disables parallel layout on short landscape screens (height < 480)',
        () {
      for (final size in const [
        Size(840, 337),
        Size(844, 390),
        Size(840, 479),
      ]) {
        final shortScreen = BeeWindowLayout.resolve(windowSize: size);
        expect(
          shortScreen.resolveParallelLayout().isParallel,
          isFalse,
          reason: '$size should stay single-pane',
        );
      }

      final minHeightOk =
          BeeWindowLayout.resolve(windowSize: const Size(840, 480));
      final minHeightParallel = minHeightOk.resolveParallelLayout();
      expect(minHeightParallel.isParallel, isTrue);
      expect(minHeightParallel.physicalSplit, isFalse);
      expect(minHeightParallel.primaryWidth, 405);
      expect(minHeightParallel.secondaryWidth, 405);
    });

    test('splits cleanly across physical vertical hinge with >= 280dp per pane',
        () {
      const verticalHinge = DisplayFeature(
        bounds: Rect.fromLTRB(410, 0, 430, 760),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final foldable = BeeWindowLayout.resolve(
        windowSize: const Size(840, 760),
        displayFeatures: const [verticalHinge],
      );
      expect(foldable.hasVerticalSplit, isTrue);

      final parallel = foldable.resolveParallelLayout(hingeMargin: 8);
      expect(parallel.isParallel, isTrue);
      expect(parallel.physicalSplit, isTrue);
      expect(parallel.primaryBounds, isNotNull);
      expect(parallel.secondaryBounds, isNotNull);

      final primary = parallel.primaryBounds!;
      final secondary = parallel.secondaryBounds!;

      expect(primary.right, lessThanOrEqualTo(410 - 8));
      expect(secondary.left, greaterThanOrEqualTo(430 + 8));
      expect(primary.overlaps(verticalHinge.bounds), isFalse);
      expect(secondary.overlaps(verticalHinge.bounds), isFalse);
      expect(primary.overlaps(secondary), isFalse);
      expect(primary.width, greaterThanOrEqualTo(280));
      expect(secondary.width, greaterThanOrEqualTo(280));
      expect(primary, const Rect.fromLTRB(6, 6, 402, 754));
      expect(secondary, const Rect.fromLTRB(438, 6, 834, 754));

      // Narrow physical vertical-hinge foldable where each half is < 280dp
      // degrades cleanly to single-pane.
      const narrowHinge = DisplayFeature(
        bounds: Rect.fromLTRB(285, 0, 295, 760),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final narrowFoldable = BeeWindowLayout.resolve(
        windowSize: const Size(580, 760),
        displayFeatures: const [narrowHinge],
      );
      expect(narrowFoldable.resolveParallelLayout(hingeMargin: 8).isParallel,
          isFalse);

      // Short physical vertical-hinge foldable (height < 480) stays single-pane.
      const shortHinge = DisplayFeature(
        bounds: Rect.fromLTRB(410, 0, 430, 479),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final shortFoldable = BeeWindowLayout.resolve(
        windowSize: const Size(840, 479),
        displayFeatures: const [shortHinge],
      );
      expect(shortFoldable.resolveParallelLayout(hingeMargin: 8).isParallel,
          isFalse);
    });

    test('disables parallel layout on horizontal tabletop fold', () {
      final tabletop = _resolve(features: const [_tabletopFold]);
      expect(tabletop.hasHorizontalSplit, isTrue);
      expect(tabletop.resolveParallelLayout().isParallel, isFalse);

      // Even on a wide window, a horizontal fold stays non-parallel.
      final wideTabletop = BeeWindowLayout.resolve(
        windowSize: const Size(960, 840),
        displayFeatures: const [
          DisplayFeature(
            bounds: Rect.fromLTRB(0, 415, 960, 425),
            type: DisplayFeatureType.hinge,
            state: DisplayFeatureState.postureHalfOpened,
          ),
        ],
      );
      expect(wideTabletop.hasHorizontalSplit, isTrue);
      expect(wideTabletop.resolveParallelLayout().isParallel, isFalse);
    });

    test('supports compile-time rollback via enabled flag and BeeAdaptiveConfig.disabled',
        () {
      final ipad = BeeWindowLayout.resolve(windowSize: const Size(1210, 834));
      const disabled = BeeAdaptiveConfig.disabled();

      expect(disabled.parallelWorkspace, isFalse);
      expect(ipad.resolveParallelLayout(enabled: false).isParallel, isFalse);
      expect(
        ipad.resolveParallelLayout(enabled: disabled.parallelWorkspace),
        const BeeParallelLayout.single(),
      );

      final empty = BeeWindowLayout.resolve(windowSize: Size.zero);
      expect(empty.resolveParallelLayout().isParallel, isFalse);
    });
  });
}
