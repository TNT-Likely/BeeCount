import 'package:flutter/material.dart';

import '../widget_data_service.dart' show DailyWidgetActivity;
import 'widget_view_style.dart';

enum _RhythmTrend { stable, increase, decrease }

/// 中号「消费节奏」小组件:以近 30 日支出热力格展示消费是否集中，并用最近
/// 七天与前七天的比较给出一句简短的节奏提示。
class ConsumptionRhythmView extends StatelessWidget {
  final List<DailyWidgetActivity> activity;
  final Color themeColor;
  final bool dark;
  final String titleLabel;
  final String rangeLabel;
  final String stableLabel;
  final String increaseLabel;
  final String decreaseLabel;
  final String emptyLabel;
  final String lessLabel;
  final String moreLabel;
  final double width;
  final double height;

  const ConsumptionRhythmView({
    super.key,
    required this.activity,
    required this.themeColor,
    required this.dark,
    required this.titleLabel,
    this.rangeLabel = 'Last 30 days',
    required this.stableLabel,
    required this.increaseLabel,
    required this.decreaseLabel,
    required this.emptyLabel,
    this.lessLabel = '少',
    this.moreLabel = '多',
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final days = activity.length > 30
        ? activity.sublist(activity.length - 30)
        : activity;
    final maxExpense = days.fold<double>(
        0,
        (maximum, day) =>
            day.expenseTotal > maximum ? day.expenseTotal : maximum);
    final empty = maxExpense == 0;

    return WidgetCardSurface(
      width: width,
      height: height,
      dark: dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WidgetCardHeading(
            icon: Icons.bar_chart_rounded,
            title: titleLabel,
            meta: rangeLabel,
            dark: dark,
            accent: themeColor,
          ),
          const SizedBox(height: 7),
          if (empty)
            Expanded(
              child: WidgetCardEmpty(
                icon: Icons.bar_chart_rounded,
                label: emptyLabel,
                dark: dark,
              ),
            )
          else ...[
            Expanded(
              child: _HeatMap(
                days: days,
                maxExpense: maxExpense,
                color: themeColor,
                dark: dark,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: _trendIndicator(_trend(days)),
                  ),
                ),
                _legend(),
              ],
            ),
          ],
        ],
      ),
    );
  }

  _RhythmTrend _trend(List<DailyWidgetActivity> days) {
    final recent = days
        .skip((days.length - 7).clamp(0, days.length))
        .fold<double>(0, (sum, day) => sum + day.expenseTotal);
    final previousStart = (days.length - 14).clamp(0, days.length);
    final previousEnd = (days.length - 7).clamp(0, days.length);
    final previous = days
        .sublist(previousStart, previousEnd)
        .fold<double>(0, (sum, day) => sum + day.expenseTotal);
    if (previous == 0) return _RhythmTrend.stable;
    final change = (recent - previous).abs() / previous;
    if (change < 0.1) return _RhythmTrend.stable;
    return recent > previous ? _RhythmTrend.increase : _RhythmTrend.decrease;
  }

  Widget _trendIndicator(_RhythmTrend trend) {
    final (icon, label, color) = switch (trend) {
      _RhythmTrend.decrease => (
          Icons.south_east_rounded,
          decreaseLabel,
          widgetIncomeColor(false, dark: dark),
        ),
      _RhythmTrend.increase => (
          Icons.north_east_rounded,
          increaseLabel,
          widgetExpenseColor(false, dark: dark),
        ),
      _RhythmTrend.stable => (
          Icons.horizontal_rule_rounded,
          stableLabel,
          widgetTextSecondary(dark),
        ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight:
                  trend == _RhythmTrend.stable ? FontWeight.w500 : FontWeight.w600,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _legend() {
    final emptyCell =
        dark ? const Color(0xFF2B323B) : const Color(0xFFF1F3F6);
    final warmBase = dark ? const Color(0xFF2B313A) : const Color(0xFFFEF9E7);
    final swatches = [
      emptyCell,
      Color.lerp(warmBase, themeColor, 0.30)!,
      Color.lerp(warmBase, themeColor, 0.65)!,
      themeColor,
    ];
    final labelStyle = TextStyle(
      color: widgetTextSecondary(dark),
      fontSize: 9.5,
      height: 1.1,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lessLabel, style: labelStyle),
        const SizedBox(width: 4),
        for (var i = 0; i < swatches.length; i++) ...[
          if (i > 0) const SizedBox(width: 2.5),
          SizedBox(
            width: 7,
            height: 7,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: swatches[i],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
        const SizedBox(width: 4),
        Text(moreLabel, style: labelStyle),
      ],
    );
  }
}

class _HeatMap extends StatelessWidget {
  final List<DailyWidgetActivity> days;
  final double maxExpense;
  final Color color;
  final bool dark;

  const _HeatMap({
    required this.days,
    required this.maxExpense,
    required this.color,
    required this.dark,
  });

  @override
  Widget build(BuildContext context) {
    final cells = <DailyWidgetActivity?>[...days];
    while (cells.length < 30) {
      cells.insert(0, null);
    }
    return Column(
      key: const ValueKey('widget-rhythm-grid'),
      children: [
        for (var row = 0; row < 3; row++)
          Expanded(
            child: Row(
              // 每个热力格都是无 child 的 DecoratedBox；Row 默认居中时它
              // 会按自身固有高度 0 布局。撑满交叉轴，确保离屏 PNG 中每格
              // 都拿到非零高度。
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < 10; column++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: _cell(
                        cells[row * 10 + column],
                        isLatest: row * 10 + column == 29,
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(DailyWidgetActivity? day, {required bool isLatest}) {
    final ratio =
        day == null || maxExpense == 0 ? 0.0 : day.expenseTotal / maxExpense;
    final emptyCell =
        dark ? const Color(0xFF2B323B) : const Color(0xFFF1F3F6);
    final warmBase = dark ? const Color(0xFF2B313A) : const Color(0xFFFEF9E7);
    final fill = ratio <= 0
        ? emptyCell
        : Color.lerp(warmBase, color, 0.22 + 0.78 * ratio)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(5.5),
        border: isLatest && day != null
            ? Border.all(
                color: widgetAccentInk(color, dark).withValues(alpha: 0.65),
                width: 1.1,
              )
            : null,
      ),
    );
  }
}
