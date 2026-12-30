import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const window = Size(674, 840);
const bookHinge = DisplayFeature(
  bounds: Rect.fromLTRB(331, 0, 343, 840),
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.unknown,
);
const tabletopFold = DisplayFeature(
  bounds: Rect.fromLTRB(0, 420, 674, 420),
  type: DisplayFeatureType.fold,
  state: DisplayFeatureState.postureHalfOpened,
);

BeeWindowLayout resolve({
  Iterable<DisplayFeature> features = const [],
  EdgeInsets padding = EdgeInsets.zero,
  EdgeInsets insets = EdgeInsets.zero,
  TextDirection direction = TextDirection.ltr,
  Offset? anchor,
  Rect? previousPane,
  Size minimumPaneSize = Size.zero,
}) =>
    BeeWindowLayout.resolve(
      windowSize: window,
      displayFeatures: features,
      viewPadding: padding,
      viewInsets: insets,
      textDirection: direction,
      anchor: anchor,
      previousPane: previousPane,
      minimumPaneSize: minimumPaneSize,
    );

List<Rect> boundsOf(BeeWindowLayout layout) =>
    layout.panes.map((pane) => pane.bounds).toList();

void main() {
  group('BeeWindowLayout', () {
    test('uses a continuous window with no feature or a zero-width flat fold',
        () {
      final continuous = resolve();
      final flatFold = resolve(features: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(337, 0, 337, 840),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureFlat,
        ),
      ]);

      expect(continuous.windowBounds, const Rect.fromLTRB(0, 0, 674, 840));
      expect(boundsOf(continuous), [continuous.windowBounds]);
      expect(flatFold, continuous);
      expect(flatFold.hashCode, continuous.hashCode);
    });

    test('splits on vertical half-open folds even when the width is zero', () {
      const bookFold = DisplayFeature(
        bounds: Rect.fromLTRB(337, 0, 337, 840),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      );
      final layout = resolve(
        features: const [bookFold],
        anchor: const Offset(480, 320),
      );

      expect(boundsOf(layout), const [
        Rect.fromLTRB(0, 0, 337, 840),
        Rect.fromLTRB(337, 0, 674, 840),
      ]);
      expect(layout.activePane, layout.panes.last);
      expect(layout.occlusions, [bookFold.bounds]);
    });

    test('anchors on either side of an opaque hinge and follows reading order',
        () {
      final ltr = resolve(features: const [bookHinge]);
      final rtl = resolve(
        features: const [bookHinge],
        direction: TextDirection.rtl,
      );
      final right = resolve(
        features: const [bookHinge],
        anchor: const Offset(532, 224),
      );
      final onHinge = resolve(
        features: const [bookHinge],
        previousPane: const Rect.fromLTRB(343, 0, 674, 840),
        anchor: const Offset(337, 224),
      );

      const leftBounds = Rect.fromLTRB(0, 0, 331, 840);
      const rightBounds = Rect.fromLTRB(343, 0, 674, 840);
      expect(boundsOf(ltr), [leftBounds, rightBounds]);
      expect(boundsOf(rtl), [rightBounds, leftBounds]);
      expect(ltr.activePane?.bounds, leftBounds);
      expect(rtl.activePane?.bounds, rightBounds);
      expect(right.activePane?.bounds, rightBounds);
      expect(onHinge.activePane?.bounds, rightBounds);
      expect(ltr.occlusions, [bookHinge.bounds]);
    });

    test('prefers a usable pane with enough room for the current activity', () {
      const offCenter = DisplayFeature(
        bounds: Rect.fromLTRB(210, 0, 220, 840),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final fitting = resolve(
        features: const [offCenter],
        anchor: const Offset(80, 400),
        minimumPaneSize: const Size(340, 500),
      );
      final compactFallback = resolve(
        features: const [offCenter],
        anchor: const Offset(80, 400),
        minimumPaneSize: const Size(800, 500),
      );
      final staleAnchor = resolve(
        features: const [offCenter],
        anchor: const Offset(0, 920),
      );
      final retained = resolve(
        features: const [offCenter],
        anchor: const Offset(double.nan, 0),
        previousPane: const Rect.fromLTRB(0, 0, 220, 840),
      );

      expect(fitting.activePane?.bounds.left, 220);
      expect(compactFallback.activePane?.bounds.right, 210);
      expect(staleAnchor.activePane?.bounds.left, 220);
      expect(retained.activePane?.bounds.right, 210);
    });

    test('applies insets only where each pane meets the window obstructions',
        () {
      final layout = resolve(
        features: const [tabletopFold],
        padding: const EdgeInsets.fromLTRB(12, 24, 8, 16),
        insets: const EdgeInsets.only(bottom: 300),
        anchor: const Offset(240, 720),
      );
      final upper = layout.panes.first;
      final lower = layout.panes.last;

      expect(upper.safeBounds, const Rect.fromLTRB(12, 24, 666, 420));
      expect(upper.visibleBounds, upper.safeBounds);
      expect(lower.safeBounds, const Rect.fromLTRB(12, 420, 666, 824));
      expect(lower.visibleBounds, const Rect.fromLTRB(12, 420, 666, 540));
      expect(layout.activePane, lower);
      expect(
        resolve(features: const [tabletopFold]).activePane?.bounds.top,
        0,
      );
    });

    test('handles completely obscured areas without invalid rectangles', () {
      final keyboard = resolve(
        features: const [tabletopFold],
        padding: const EdgeInsets.only(top: 20),
        insets: const EdgeInsets.only(bottom: double.infinity),
      );
      final unsafe = resolve(
        padding: const EdgeInsets.only(top: 900, bottom: 16),
      );

      expect(
          keyboard.panes.every((pane) => pane.visibleBounds.isEmpty), isTrue);
      expect(keyboard.panes.every((pane) => !pane.safeBounds.isEmpty), isTrue);
      expect(unsafe.panes.single.safeBounds.height, 0);
      expect(unsafe.activePane, isNull);
    });

    test('handles intersecting and partial separators in any input order', () {
      // This bar is wider than the left pane but cannot split the full window.
      const leftBar = DisplayFeature(
        bounds: Rect.fromLTRB(-20, 200, 331, 220),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      );
      final a = resolve(features: const [leftBar, bookHinge, tabletopFold]);
      final b = resolve(features: const [tabletopFold, bookHinge, leftBar]);
      final rtl = resolve(
        features: const [tabletopFold, leftBar, bookHinge],
        direction: TextDirection.rtl,
      );

      expect(boundsOf(a), const [
        Rect.fromLTRB(0, 0, 331, 200),
        Rect.fromLTRB(343, 0, 674, 420),
        Rect.fromLTRB(0, 220, 331, 420),
        Rect.fromLTRB(0, 420, 331, 840),
        Rect.fromLTRB(343, 420, 674, 840),
      ]);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(boundsOf(rtl), unorderedEquals(boundsOf(a)));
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
      final layout = resolve(
        features: const [localCutout, localFold],
        padding: const EdgeInsets.only(top: 24),
      );

      expect(boundsOf(layout), [layout.windowBounds]);
      expect(layout.occlusions, [localCutout.bounds, localFold.bounds]);
      expect(layout.activePane?.safeBounds.top, 24);
    });

    test('ignores malformed and off-window features', () {
      final layout = resolve(features: const [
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

      expect(layout, resolve());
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

      expect(
        boundsOf(resolve(features: const [edge])),
        [const Rect.fromLTRB(20, 0, 674, 840)],
      );
      final covered = resolve(features: const [coversWindow]);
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
      }
    });

    test('resolves dual-pane metrics across phone, foldable, and iPad sizes',
        () {
      // Compact phone -> single pane
      final phone = BeeWindowLayout.resolve(windowSize: const Size(390, 844));
      expect(phone.widthClass, BeeWindowWidthClass.compact);
      expect(
        phone
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 320)
            .isDualPane,
        isFalse,
      );

      // Unfolded flat foldable 674x840 -> Home dual-pane, Insights/Assets single
      final flatFold = resolve();
      expect(flatFold.widthClass, BeeWindowWidthClass.medium);
      expect(
        flatFold
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 320)
            .isDualPane,
        isTrue,
      );
      expect(
        flatFold
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 360)
            .isDualPane,
        isFalse,
      );
      expect(
        flatFold
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 384)
            .isDualPane,
        isFalse,
      );

      // Vertical hinge 674x840 (331 | 12 | 331 -> 323 | 323 after 8dp hinge margin)
      final hinged = resolve(features: const [bookHinge]);
      expect(hinged.isPartitioned, isTrue);
      expect(hinged.hasVerticalSplit, isTrue);
      final homePhysical = hinged.resolveDualPane(
        minPrimaryWidth: 320,
        minSecondaryWidth: 320,
      );
      expect(homePhysical.isDualPane, isTrue);
      expect(homePhysical.physicalSplit, isTrue);
      expect(homePhysical.primaryBounds, const Rect.fromLTRB(0, 0, 323, 840));
      expect(
          homePhysical.secondaryBounds, const Rect.fromLTRB(351, 0, 674, 840));
      expect(
        hinged
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 360)
            .isDualPane,
        isFalse,
      );

      // iPad sizes (mini, 11", 13") -> all three dual-pane, capped at 1200dp
      for (final size in const [
        Size(744, 1133),
        Size(834, 1194),
        Size(1024, 1366),
        Size(1366, 1024),
      ]) {
        final ipad = BeeWindowLayout.resolve(windowSize: size);
        for (final minSec in const [320.0, 360.0, 384.0]) {
          final m = ipad.resolveDualPane(
            minPrimaryWidth: 320,
            minSecondaryWidth: minSec,
          );
          expect(m.isDualPane, isTrue, reason: '$size minSec=$minSec');
          expect(m.physicalSplit, isFalse);
          expect(m.maxTotalWidth, 1200);
        }
      }

      // iPad Slide Over / Split View 1/3 -> single pane
      for (final size in const [Size(320, 1024), Size(375, 1024)]) {
        final narrow = BeeWindowLayout.resolve(windowSize: size);
        expect(
          narrow
              .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 320)
              .isDualPane,
          isFalse,
        );
      }

      // Short landscape 840x337 -> height < 480 disables dual-pane tabs
      final shortLandscape =
          BeeWindowLayout.resolve(windowSize: const Size(840, 337));
      expect(
        shortLandscape
            .resolveDualPane(minPrimaryWidth: 320, minSecondaryWidth: 320)
            .isDualPane,
        isFalse,
      );
    });

    test('evaluates M1 tabletop split and degrades when IME crowds lower pane',
        () {
      final tabletop = resolve(features: const [tabletopFold]);
      expect(tabletop.hasHorizontalSplit, isTrue);
      expect(tabletop.canUseTabletopSplit(), isTrue);
      expect(tabletop.canUseTabletopSplit(enabled: false), isFalse);

      final imeCrowded = resolve(
        features: const [tabletopFold],
        insets: const EdgeInsets.only(bottom: 320),
      );
      expect(imeCrowded.canUseTabletopSplit(), isFalse);
    });

    test('parses BEECOUNT_DUAL_PANES allowlist and p1-only rollback cleanly',
        () {
      expect(BeeAdaptiveConfig.parse(''), const BeeAdaptiveConfig(
        homeDualPane: false,
        insightsDualPane: false,
        assetsDualPane: false,
        tabletopViewer: true,
      ));
      expect(BeeAdaptiveConfig.parse('none', tabletopViewer: false),
          const BeeAdaptiveConfig.p1Only());
      expect(BeeAdaptiveConfig.parse('home'), const BeeAdaptiveConfig(
        homeDualPane: true,
        insightsDualPane: false,
        assetsDualPane: false,
      ));
      expect(BeeAdaptiveConfig.parse('home, insights, assets'),
          const BeeAdaptiveConfig.all());
    });
  });

  group('BeeWindowLayout.resolveParallelLayout', () {
    test('activates continuous parallel layout on iPad Pro 11 landscape and portrait',
        () {
      // iPad Pro 11 landscape (1210 x 834)
      final landscape =
          BeeWindowLayout.resolve(windowSize: const Size(1210, 834));
      final landscapeParallel = landscape.resolveParallelLayout();
      expect(landscapeParallel.isParallel, isTrue);
      expect(landscapeParallel.physicalSplit, isFalse);
      expect(landscapeParallel.railWidth, 64);
      expect(landscapeParallel.primaryWidth, inInclusiveRange(340, 420));
      expect(landscapeParallel.secondaryWidth, greaterThanOrEqualTo(500));
      expect(landscapeParallel.railBounds, isNull);
      expect(landscapeParallel.primaryBounds, isNull);
      expect(landscapeParallel.secondaryBounds, isNull);
      expect(
        landscapeParallel.outerInset * 2 +
            landscapeParallel.railWidth +
            landscapeParallel.paneGap * 2 +
            landscapeParallel.primaryWidth +
            landscapeParallel.secondaryWidth,
        closeTo(1210, 0.001),
      );
      expect(landscapeParallel, landscape.resolveParallelLayout());
      expect(
        landscapeParallel.hashCode,
        landscape.resolveParallelLayout().hashCode,
      );

      // iPad Pro 11 portrait (834 x 1210)
      final portrait =
          BeeWindowLayout.resolve(windowSize: const Size(834, 1210));
      final portraitParallel = portrait.resolveParallelLayout();
      expect(portraitParallel.isParallel, isTrue);
      expect(portraitParallel.physicalSplit, isFalse);
      expect(portraitParallel.primaryWidth, greaterThanOrEqualTo(320));
      expect(portraitParallel.secondaryWidth, greaterThanOrEqualTo(320));
      expect(
        portraitParallel.outerInset * 2 +
            portraitParallel.railWidth +
            portraitParallel.paneGap * 2 +
            portraitParallel.primaryWidth +
            portraitParallel.secondaryWidth,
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
      expect(duo.effectiveWidth, 907);

      final parallel = duo.resolveParallelLayout();
      expect(parallel.isParallel, isTrue);
      expect(parallel.physicalSplit, isFalse);
      expect(parallel.railWidth, 64);
      expect(parallel.primaryWidth, greaterThanOrEqualTo(320));
      expect(parallel.secondaryWidth, greaterThanOrEqualTo(320));
      expect(
        parallel.outerInset * 2 +
            parallel.railWidth +
            parallel.paneGap * 2 +
            parallel.primaryWidth +
            parallel.secondaryWidth,
        closeTo(907, 0.001),
      );
    });

    test('stays single-pane on compact phones and activates at 680dp boundary',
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
      expect(boundaryParallel.primaryWidth, greaterThanOrEqualTo(280));
      expect(boundaryParallel.secondaryWidth, greaterThanOrEqualTo(280));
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
      expect(minHeightOk.resolveParallelLayout().isParallel, isTrue);
    });

    test('anchors rail, primary, and secondary clear of physical vertical hinge',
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
      expect(parallel.railBounds, isNotNull);
      expect(parallel.primaryBounds, isNotNull);
      expect(parallel.secondaryBounds, isNotNull);

      final rail = parallel.railBounds!;
      final primary = parallel.primaryBounds!;
      final secondary = parallel.secondaryBounds!;

      expect(rail.right, lessThan(primary.left));
      expect(rail.right, lessThanOrEqualTo(410 - 8));
      expect(primary.right, lessThanOrEqualTo(410 - 8));
      expect(secondary.left, greaterThanOrEqualTo(430 + 8));
      expect(rail.overlaps(verticalHinge.bounds), isFalse);
      expect(primary.overlaps(verticalHinge.bounds), isFalse);
      expect(secondary.overlaps(verticalHinge.bounds), isFalse);
      expect(primary.width, greaterThanOrEqualTo(260));
      expect(secondary.width, greaterThanOrEqualTo(280));

      // Narrow vertical-hinge foldable without enough room for rail + primary
      // degrades cleanly to single-pane.
      final narrowHinged = resolve(features: const [bookHinge]);
      expect(narrowHinged.resolveParallelLayout().isParallel, isFalse);
    });

    test('disables parallel layout on horizontal tabletop fold', () {
      final tabletop = resolve(features: const [tabletopFold]);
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

    test('supports compile-time rollback via enabled flag and BeeAdaptiveConfig',
        () {
      final ipad = BeeWindowLayout.resolve(windowSize: const Size(1210, 834));
      expect(ipad.resolveParallelLayout(enabled: false).isParallel, isFalse);
      expect(
        ipad.resolveParallelLayout(enabled: false),
        const BeeParallelLayout.single(),
      );

      expect(BeeAdaptiveConfig.parse('none').parallelWorkspace, isFalse);
      expect(BeeAdaptiveConfig.parse('off').parallelWorkspace, isFalse);
      expect(BeeAdaptiveConfig.parse('').parallelWorkspace, isFalse);
      expect(const BeeAdaptiveConfig.p1Only().parallelWorkspace, isFalse);
      expect(BeeAdaptiveConfig.parse('home').parallelWorkspace, isTrue);
      expect(BeeAdaptiveConfig.parse('all').parallelWorkspace, isTrue);
      expect(const BeeAdaptiveConfig.all().parallelWorkspace, isTrue);

      final empty = BeeWindowLayout.resolve(windowSize: Size.zero);
      expect(empty.resolveParallelLayout().isParallel, isFalse);
    });
  });

  group('BeeWindowScope', () {
    testWidgets(
        'availableWidthOf and availableHeightOf return pane MediaQuery size when insidePane is true',
        (tester) async {
      final fullLayout = BeeWindowLayout.resolve(
        windowSize: const Size(1210, 834),
        viewPadding: const EdgeInsets.only(top: 24, bottom: 20),
      );

      late double outerWidth;
      late double outerHeight;
      late double paneWidth;
      late double paneHeight;
      late double paddedPaneWidth;
      late double paddedPaneHeight;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(1210, 834),
              viewPadding: EdgeInsets.only(top: 24, bottom: 20),
            ),
            child: BeeWindowScope(
              layout: fullLayout,
              config: const BeeAdaptiveConfig.all(),
              insidePane: false,
              child: Builder(
                builder: (outerCtx) {
                  outerWidth = BeeWindowScope.availableWidthOf(outerCtx);
                  outerHeight = BeeWindowScope.availableHeightOf(outerCtx);
                  return Column(
                    children: [
                      MediaQuery(
                        data: const MediaQueryData(size: Size(390, 760)),
                        child: BeeWindowScope(
                          layout: fullLayout,
                          config: const BeeAdaptiveConfig.all(),
                          insidePane: true,
                          child: Builder(
                            builder: (paneCtx) {
                              paneWidth =
                                  BeeWindowScope.availableWidthOf(paneCtx);
                              paneHeight =
                                  BeeWindowScope.availableHeightOf(paneCtx);
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      MediaQuery(
                        data: const MediaQueryData(
                          size: Size(390, 760),
                          viewPadding: EdgeInsets.fromLTRB(8, 12, 8, 10),
                        ),
                        child: BeeWindowScope(
                          layout: fullLayout,
                          config: const BeeAdaptiveConfig.all(),
                          insidePane: true,
                          child: Builder(
                            builder: (paddedCtx) {
                              paddedPaneWidth =
                                  BeeWindowScope.availableWidthOf(paddedCtx);
                              paddedPaneHeight =
                                  BeeWindowScope.availableHeightOf(paddedCtx);
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(outerWidth, 1210);
      expect(outerHeight, 790);
      expect(paneWidth, 390);
      expect(paneHeight, 760);
      expect(paddedPaneWidth, 374);
      expect(paddedPaneHeight, 738);
    });
  });
}
