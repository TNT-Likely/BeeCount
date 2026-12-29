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
  });
}
