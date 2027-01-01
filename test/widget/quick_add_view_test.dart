import 'package:beecount/widget/views/quick_add_view.dart';
import 'package:beecount/widget/views/widget_view_style.dart';
import 'package:beecount/widget/widget_data_service.dart'
    show QuickAddCategoryItem;
import 'package:beecount/widget/widget_spec.dart' show HWSize;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget card(HWSize size, List<QuickAddCategoryItem> categories,
        {required bool dark}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
          child: QuickAddView(
        size: size,
        categories: categories,
        dark: dark,
        titleLabel: 'Quick Add',
        frequentLabel: 'Frequent categories',
        emptyLabel: 'No frequent categories',
        addLabel: 'Add expense',
        themeColor: dark ? const Color(0xFF281850) : const Color(0xFFFFC35B),
        width: size == HWSize.small ? 155 : 364,
        height: size == HWSize.small ? 155 : 169,
      )),
    );

void main() {
  final items = List.generate(
      9,
      (i) => QuickAddCategoryItem(
          categoryId: i + 1,
          name: 'Category ${i + 1}',
          icon: i == 0 ? '🧋' : 'shopping_cart',
          total: i + 1.0));

  for (final size in [HWSize.small, HWSize.medium]) {
    final columns = size == HWSize.small ? 2 : 4;
    final limit = columns * 2 - 1;

    testWidgets('$size 常用分类按 2 行满格软卡排列；右下角保留记账入口和单行 emoji', (tester) async {
      await tester.pumpWidget(card(size, items, dark: false));
      expect(tester.takeException(), isNull);
      expect(find.text('Quick Add'), findsOneWidget);
      expect(
        tester.widget<WidgetCardHeading>(find.byType(WidgetCardHeading)).accent,
        const Color(0xFFFFC35B),
      );
      expect(
        find.text('Frequent categories'),
        size == HWSize.medium ? findsOneWidget : findsNothing,
      );
      expect(find.text('Add expense'), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);
      expect(find.text('No frequent categories'), findsNothing);
      for (var i = 0; i < limit; i++) {
        expect(find.text(items[i].name), findsOneWidget);
      }
      expect(find.text(items[limit].name), findsNothing);
      expect(tester.getCenter(find.text(items.first.name)).dy,
          equals(tester.getCenter(find.text(items[columns - 1].name)).dy));
      expect(tester.getCenter(find.text(items[columns].name)).dy,
          greaterThan(tester.getCenter(find.text(items.first.name)).dy));
      // CTA tile occupies bottom-right slot (row 1, last column).
      expect(tester.getCenter(find.text('Add expense')).dy,
          greaterThan(tester.getCenter(find.text(items.first.name)).dy));
      expect(tester.getCenter(find.text('Add expense')).dx,
          greaterThan(tester.getCenter(find.text(items[limit - 1].name)).dx));
      final glyphBox = find.ancestor(
          of: find.text('🧋'),
          matching: find.byWidgetPredicate(
              (w) => w is SizedBox && w.width == 18 && w.height == 18));
      expect(tester.getSize(glyphBox), const Size.square(18));
      final cta = tester.widget<Text>(find.text('Add expense'));
      expect(cta.style?.color, widgetOnAccent(const Color(0xFFFFC35B)));
    });

    testWidgets('$size 无支出时展示空态和通栏深色强调按钮', (tester) async {
      await tester.pumpWidget(card(size, [], dark: true));
      expect(tester.takeException(), isNull);
      expect(find.text('No frequent categories'), findsOneWidget);
      expect(find.text('Frequent categories'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(find.text('Add expense'), findsOneWidget);
      final cta = tester.widget<Text>(find.text('Add expense'));
      expect(cta.style?.color, widgetOnAccent(const Color(0xFF281850)));
      final ctaBox = find
          .ancestor(
            of: find.text('Add expense'),
            matching: find.byType(Container),
          )
          .first;
      final cardWidth = size == HWSize.small ? 155.0 : 364.0;
      expect(tester.getSize(ctaBox).width, greaterThan(cardWidth * 0.7));
    });

    testWidgets('$size 部分分类仅采用实际数据且右下角保持记账入口', (tester) async {
      await tester.pumpWidget(card(size, items.take(1).toList(), dark: true));
      expect(tester.takeException(), isNull);
      expect(find.text(items.first.name), findsOneWidget);
      expect(find.text(items[1].name), findsNothing);
      expect(find.text('No frequent categories'), findsNothing);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
      expect(tester.getCenter(find.text('Add expense')).dx,
          greaterThan(tester.getCenter(find.text(items.first.name)).dx));
      expect(tester.getCenter(find.text('Add expense')).dy,
          greaterThan(tester.getCenter(find.text(items.first.name)).dy));
    });
  }

  testWidgets('中号 4 个常用分类时底部记账按钮自适应通栏铺满无空缺格', (tester) async {
    await tester.pumpWidget(card(HWSize.medium, items.take(4).toList(), dark: false));
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 4; i++) {
      expect(find.text(items[i].name), findsOneWidget);
    }
    final ctaBox = find
        .ancestor(
          of: find.text('Add expense'),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getSize(ctaBox).width, greaterThan(364 * 0.8));
  });

  testWidgets('简中/繁中/英文与 1.4x 字号缩放下中/小号零溢出', (tester) async {
    final locales = [
      ('快速记账', '常用分类', '暂无常用分类', '记一笔'),
      ('快速記帳', '常用分類', '暫無常用分類', '記一筆'),
      ('Quick Add', 'Frequent categories', 'No frequent categories', 'Add expense'),
    ];
    for (final (title, freq, empty, add) in locales) {
      for (final size in [HWSize.small, HWSize.medium]) {
        for (final list in [items, const <QuickAddCategoryItem>[]]) {
          await tester.pumpWidget(MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: QuickAddView(
                  size: size,
                  categories: list,
                  dark: false,
                  titleLabel: title,
                  frequentLabel: freq,
                  emptyLabel: empty,
                  addLabel: add,
                  themeColor: const Color(0xFFF8C91C),
                  width: size == HWSize.small ? 155 : 364,
                  height: size == HWSize.small ? 155 : 169,
                ),
              ),
            ),
          ));
          expect(tester.takeException(), isNull,
              reason: 'locale=$title size=$size empty=${list.isEmpty}');
        }
      }
    }
  });
}
