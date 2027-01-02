import 'package:beecount/theme.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    final source = brightness == Brightness.light
        ? BeeTheme.lightTheme()
        : BeeTheme.darkTheme();
    final cards = BeeCardTheme.fromBrightness(brightness);
    test('系统容器保持中性，选中态跟随皮肤，包括主动选择的紫色 $brightness', () {
      for (final accent in [
        BeeTheme.honeyGold,
        const Color(0xff26a69a),
        const Color(0xff7858c3),
      ]) {
        final app = applyBeeCardTheme(source.copyWith(
            colorScheme: source.colorScheme.copyWith(primary: accent)));
        final gallery = beeTheme(brightness: brightness, accent: accent);
        for (final theme in [app, gallery]) {
          final scheme = theme.colorScheme;
          expect(theme.canvasColor, cards.overlay);
          expect(scheme.surface, cards.overlay);
          expect(scheme.surfaceContainer, cards.soft);
          expect(scheme.surfaceContainerHighest, cards.divider);
          expect(scheme.surfaceTint, Colors.transparent);
          expect(scheme.primary, accent);
          expect(scheme.primaryContainer,
              Color.alphaBlend(accent.withValues(alpha: .16), cards.soft));
          expect(scheme.secondaryContainer, cards.soft);
        }
      }
    });

    testWidgets('没有自定义拖动浮层时 Flutter 绘制的背景也与弹窗一致 $brightness', (t) async {
      await t.pumpWidget(MaterialApp(
          theme: applyBeeCardTheme(source),
          home: Scaffold(
              body: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  itemCount: 3,
                  onReorder: (_, __) {},
                  itemBuilder: (_, i) => ReorderableDragStartListener(
                      key: ValueKey(i),
                      index: i,
                      child: ListTile(title: Text('分类$i')))))));
      await t.pumpAndSettle();
      final drag =
          await t.startGesture(t.getCenter(find.byKey(const ValueKey(0))));
      for (var i = 0; i < 8; i++) {
        await drag.moveBy(const Offset(0, 8));
        await t.pump(const Duration(milliseconds: 60));
      }
      final proxy = find.byWidgetPredicate(
          (w) => w is AnimatedPhysicalModel && w.elevation > 0);
      expect(t.widget<AnimatedPhysicalModel>(proxy).color, cards.overlay);
      await drag.up();
      await t.pumpAndSettle();
    });
  }
}
