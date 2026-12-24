import 'package:flutter/material.dart';

import '../widget_spec.dart' show HWSize;
import 'widget_view_style.dart';

/// 收支速览只展示调用方已经按账本币种格式化的金额。
class GlanceView extends StatelessWidget {
  final HWSize size;
  final String todayExpense;
  final String todayIncome;
  final String monthExpense;
  final String monthIncome;
  final Color themeColor;
  final bool redForIncome;
  final bool dark;
  final String titleLabel;
  final String monthSuffix;
  final String todayLabel;
  final String todayExpenseLabel;
  final String todayIncomeLabel;
  final String monthExpenseLabel;
  final String monthIncomeLabel;
  final String? periodLabel;
  final String? currencyCode;
  final double width;
  final double height;
  final bool isolatePreviewTypography;

  const GlanceView.medium({
    super.key,
    required this.todayExpense,
    required this.todayIncome,
    required this.monthExpense,
    required this.monthIncome,
    required this.themeColor,
    required this.redForIncome,
    required this.dark,
    this.monthSuffix = '月',
    required this.todayExpenseLabel,
    required this.todayIncomeLabel,
    required this.monthExpenseLabel,
    required this.monthIncomeLabel,
    required this.width,
    required this.height,
    this.titleLabel = '收支速览',
    this.todayLabel = '今日',
    this.periodLabel,
    this.currencyCode,
    this.isolatePreviewTypography = false,
  }) : size = HWSize.medium;

  const GlanceView.small({
    super.key,
    required this.todayExpense,
    required this.monthExpense,
    required this.monthIncome,
    required this.themeColor,
    required this.redForIncome,
    required this.dark,
    required this.todayLabel,
    required this.todayExpenseLabel,
    required this.monthExpenseLabel,
    required this.monthIncomeLabel,
    required this.width,
    required this.height,
    this.todayIncome = '',
    this.titleLabel = '',
    this.monthSuffix = '',
    this.todayIncomeLabel = '',
    this.isolatePreviewTypography = false,
  })  : size = HWSize.small,
        periodLabel = null,
        currencyCode = null;

  @override
  Widget build(BuildContext context) {
    final small = size == HWSize.small;
    // Android's 2:1 launcher uses a 182dp canvas to center the 169dp artwork.
    final cardHeight = small || height <= 169 ? height : 169.0;
    final surface = WidgetCardSurface(
      width: width,
      height: cardHeight,
      dark: dark,
      padding: small ? const EdgeInsets.all(11) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WidgetCardHeading(
            icon: Icons.dashboard_outlined,
            title: titleLabel.isEmpty ? todayLabel : titleLabel,
            meta: small
                ? null
                : [
                    periodLabel ?? '${DateTime.now().month}$monthSuffix',
                    if (currencyCode?.isNotEmpty == true) currencyCode!,
                  ].join(' · '),
            dark: dark,
            compact: small,
            accent: themeColor,
          ),
          SizedBox(height: small ? 6 : 8),
          Expanded(child: small ? _compact() : _grid()),
        ],
      ),
    );
    final canvas = SizedBox(
      width: width,
      height: height,
      child: Center(child: surface),
    );
    return isolatePreviewTypography
        ? DefaultTextStyle(style: const TextStyle(), child: canvas)
        : canvas;
  }

  Widget _label(String text, double fontSize, {int? maxLines = 1}) => Text(
        text,
        maxLines: maxLines,
        overflow:
            maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
        style: TextStyle(
          color: widgetTextSecondary(dark),
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          height: 1.15,
        ),
      );

  Widget _compact() {
    final expenseColor = widgetExpenseColor(redForIncome, dark: dark);
    final incomeColor = widgetIncomeColor(redForIncome, dark: dark);
    final heroBg = Color.lerp(
      widgetCardSoft(dark),
      widgetExpenseSoft(redForIncome, dark: dark),
      0.70,
    )!;

    Widget mini(String label, String value, Color color) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: widgetCardSoft(dark),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: WidgetOverflowClip(
                    alignment: Alignment.topLeft,
                    child: _label(label, 8.5, maxLines: null),
                  ),
                ),
                const SizedBox(height: 2),
                WidgetCardMoney(
                  amount: value,
                  dark: dark,
                  fontSize: 12.5,
                  color: color,
                ),
              ],
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 115,
          child: Container(
            decoration: BoxDecoration(
              color: heroBg,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _label(todayExpenseLabel, 10),
                const SizedBox(height: 2),
                Flexible(
                  child: WidgetCardMoney(
                    amount: todayExpense,
                    dark: dark,
                    fontSize: 23,
                    color: expenseColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Expanded(
          flex: 95,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              mini(monthExpenseLabel, monthExpense, expenseColor),
              const SizedBox(width: 5),
              mini(monthIncomeLabel, monthIncome, incomeColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _grid() {
    final expenseColor = widgetExpenseColor(redForIncome, dark: dark);
    final incomeColor = widgetIncomeColor(redForIncome, dark: dark);
    final expenseHeroBg = Color.lerp(
      widgetCardSoft(dark),
      widgetExpenseSoft(redForIncome, dark: dark),
      0.65,
    )!;
    final incomeHeroBg = Color.lerp(
      widgetCardSoft(dark),
      widgetIncomeSoft(redForIncome, dark: dark),
      0.65,
    )!;

    Widget heroTile(String label, String value, Color tintBg, Color ink) =>
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: tintBg,
              borderRadius: BorderRadius.circular(13),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Expanded(child: _label(label, 11)),
                    const SizedBox(width: 4),
                    Container(
                      width: 17,
                      height: 17,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ink.withValues(alpha: 0.14),
                      ),
                      child: Icon(Icons.add_rounded, size: 12, color: ink),
                    ),
                  ],
                ),
                Flexible(
                  child: WidgetCardMoney(
                    amount: value,
                    dark: dark,
                    fontSize: 23,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
        );

    Widget monthTile(String label, String value, Color ink) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: widgetCardSoft(dark),
              borderRadius: BorderRadius.circular(13),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: _label(label, 10.5),
                    ),
                  ),
                  const SizedBox(width: 4),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.52),
                    child: WidgetCardMoney(
                      amount: value,
                      dark: dark,
                      fontSize: 15.5,
                      color: ink,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 132,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heroTile(
                todayExpenseLabel,
                todayExpense,
                expenseHeroBg,
                expenseColor,
              ),
              const SizedBox(width: 7),
              heroTile(
                todayIncomeLabel,
                todayIncome,
                incomeHeroBg,
                incomeColor,
              ),
            ],
          ),
        ),
        const SizedBox(height: 7),
        Expanded(
          flex: 88,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              monthTile(monthExpenseLabel, monthExpense, expenseColor),
              const SizedBox(width: 7),
              monthTile(monthIncomeLabel, monthIncome, incomeColor),
            ],
          ),
        ),
      ],
    );
  }
}
