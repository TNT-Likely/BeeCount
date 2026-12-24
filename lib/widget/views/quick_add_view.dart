import 'package:flutter/material.dart';

import '../widget_data_service.dart' show QuickAddCategoryItem;
import '../widget_spec.dart' show HWSize;
import 'widget_view_style.dart';

/// 常用分类作为记账参考。原生宿主为整张卡提供一个新增支出的入口。
class QuickAddView extends StatelessWidget {
  final HWSize size;
  final List<QuickAddCategoryItem> categories;
  final Color themeColor;
  final bool dark;
  final String addLabel;
  final String titleLabel;
  final String frequentLabel;
  final String emptyLabel;
  final double width;
  final double height;

  const QuickAddView({
    super.key,
    required this.size,
    required this.categories,
    required this.themeColor,
    required this.dark,
    required this.addLabel,
    required this.width,
    required this.height,
    this.titleLabel = '快速记账',
    this.frequentLabel = '常用分类',
    this.emptyLabel = '暂无常用分类',
  });

  bool get _small => size == HWSize.small;

  @override
  Widget build(BuildContext context) {
    final columns = _small ? 2 : 4;
    final totalSlots = columns * 2;
    final ctaIndex = totalSlots - 1;
    final visible = categories.take(ctaIndex).toList();
    final gap = _small ? 6.0 : 7.0;
    return WidgetCardSurface(
      dark: dark,
      width: width,
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WidgetCardHeading(
            icon: Icons.add_circle_outline,
            title: titleLabel,
            meta: visible.isNotEmpty && !_small ? frequentLabel : null,
            dark: dark,
            compact: _small,
            accent: themeColor,
          ),
          SizedBox(height: _small ? 6 : 8),
          if (visible.isNotEmpty)
            Expanded(
              child: _filledGrid(visible, columns, gap),
            )
          else ...[
            Expanded(
              child: WidgetCardEmpty(
                icon: Icons.format_list_bulleted,
                label: emptyLabel,
                dark: dark,
                compact: _small,
              ),
            ),
            SizedBox(height: _small ? 5 : 8),
            _emptyCta(),
          ],
        ],
      ),
    );
  }

  Widget _filledGrid(
    List<QuickAddCategoryItem> visible,
    int columns,
    double gap,
  ) {
    final row1 = visible.take(columns).toList();
    final row2 = visible.length > columns
        ? visible.sublist(columns)
        : const <QuickAddCategoryItem>[];
    final ctaFlex = columns - row2.length;
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var col = 0; col < columns; col++) ...[
                if (col > 0) SizedBox(width: gap),
                Expanded(
                  child: col < row1.length
                      ? _categoryTile(row1[col])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: gap),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < row2.length; i++) ...[
                if (i > 0) SizedBox(width: gap),
                Expanded(child: _categoryTile(row2[i])),
              ],
              if (row2.isNotEmpty) SizedBox(width: gap),
              Expanded(
                flex: ctaFlex,
                child: ctaFlex == 1 ? _ctaTile() : _wideCtaTile(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _wideCtaTile() {
    final onAccent = widgetOnAccent(themeColor);
    return Container(
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: _small ? 16 : 18, color: onAccent),
            const SizedBox(width: 4),
            Text(
              addLabel,
              maxLines: 1,
              style: TextStyle(
                fontSize: _small ? 11.5 : 13,
                fontWeight: FontWeight.w700,
                height: 1.15,
                color: onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryTile(QuickAddCategoryItem item) {
    return Container(
      decoration: BoxDecoration(
        color: widgetAccentSoft(themeColor, dark),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 18,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: widgetCategoryIcon(
                icon: item.icon,
                color: widgetAccentInk(themeColor, dark),
                size: 17,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Flexible(
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: widgetTextPrimary(dark),
                fontWeight: FontWeight.w600,
                fontSize: _small ? 10 : 10.5,
                height: 1.15,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _ctaTile() {
    final onAccent = widgetOnAccent(themeColor);
    return Container(
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_rounded,
            size: _small ? 16 : 18,
            color: onAccent,
          ),
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                addLabel,
                maxLines: 1,
                style: TextStyle(
                  fontSize: _small ? 10 : 11,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCta() {
    final onAccent = widgetOnAccent(themeColor);
    return Container(
      height: _small ? 30 : 34,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: themeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 16, color: onAccent),
            const SizedBox(width: 5),
            Text(
              addLabel,
              maxLines: 1,
              style: TextStyle(
                height: 1.1,
                fontSize: _small ? 12 : 13,
                fontWeight: FontWeight.w700,
                color: onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
