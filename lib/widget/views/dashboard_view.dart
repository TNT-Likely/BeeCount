import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/currencies.dart' show getCurrencySymbol;
import '../../utils/format_money.dart' show formatMoneyCompact;
import '../widget_data_service.dart' show DashboardWidgetData;
import '../widget_spec.dart' show HWSize;
import 'recent_view.dart' show RecentWidgetRows;
import 'widget_view_style.dart';

/// 大号仪表盘。桌面原生热区将上方 82% 打开明细，底部 18% 打开支出记账。
class DashboardView extends StatelessWidget {
  /// 仪表盘只在大号规格中注册。
  final HWSize size;

  final DashboardWidgetData data;

  /// 账本自身币种,用于本月支出/收入格式化;同时作为最近交易行金额的兜底
  /// 币种(交易自身 currencyCode 缺失时用它,见
  /// `RecentTransactionRow.defaultCurrency` 文档)。
  final String defaultCurrency;

  final Color themeColor;
  final bool redForIncome;
  final bool dark;

  /// 顶部本月收支沿用速览组件的本地化标签。
  final String monthExpenseLabel;
  final String monthIncomeLabel;

  /// "最近交易"区块标题。
  final String recentLabel;

  final String uncategorizedLabel;

  /// 最近交易为空时的占位文案。
  final String noTransactionsLabel;

  /// 「记一笔」按钮文案。
  final String quickAddLabel;

  final double width;
  final double height;

  const DashboardView({
    super.key,
    this.size = HWSize.large,
    required this.data,
    required this.defaultCurrency,
    required this.themeColor,
    required this.redForIncome,
    required this.dark,
    this.monthExpenseLabel = '本月支出',
    this.monthIncomeLabel = '本月收入',
    this.recentLabel = '最近交易',
    this.uncategorizedLabel = '未分类',
    this.noTransactionsLabel = '暂无交易',
    this.quickAddLabel = '记一笔',
    this.titleLabel = '本月概览',
    this.periodLabel,
    this.referenceDate,
    this.trendLabel = '净资产趋势',
    this.trendRangeLabel = '近 30 天',
    required this.width,
    required this.height,
  });

  /// 当前图片语言的「本月概览」标题。
  final String titleLabel;

  final String? periodLabel;
  /// 交易行按这一天判断显示时间还是日期。
  final DateTime? referenceDate;
  final String trendLabel, trendRangeLabel;

  String _money(double value) =>
      '${getCurrencySymbol(defaultCurrency)}${formatMoneyCompact(value)}';

  @override
  Widget build(BuildContext context) {
    final trend = data.netWorthTrend;
    // An empty database may still return one zero-valued point per day.
    final hasTrend = trend.length >= 2 &&
        trend.any((point) =>
            point.assets != 0 || point.liabilities != 0 || point.net != 0);
    final meta = [
      if (periodLabel?.isNotEmpty == true) periodLabel!,
      defaultCurrency
    ].join(' · ');
    final expenseColor = widgetExpenseColor(redForIncome, dark: dark);
    final incomeColor = widgetIncomeColor(redForIncome, dark: dark);
    final expenseBg = Color.lerp(
      widgetCardSoft(dark),
      widgetExpenseSoft(redForIncome, dark: dark),
      0.65,
    )!;
    final incomeBg = Color.lerp(
      widgetCardSoft(dark),
      widgetIncomeSoft(redForIncome, dark: dark),
      0.65,
    )!;
    return WidgetCardSurface(
      width: width,
      height: height,
      dark: dark,
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 5),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WidgetCardHeading(
                    icon: Icons.insights_outlined,
                    title: titleLabel,
                    meta: meta,
                    dark: dark,
                    accent: themeColor,
                  ),
                  const SizedBox(height: 9),
                  Row(children: [
                    Expanded(
                      child: _metricCard(
                        monthExpenseLabel,
                        data.glance.monthExpenseTotal,
                        22,
                        expenseBg,
                        expenseColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _metricCard(
                        monthIncomeLabel,
                        data.glance.monthIncomeTotal,
                        20,
                        incomeBg,
                        incomeColor,
                      ),
                    ),
                  ]),
                  if (hasTrend) ...[
                    const SizedBox(height: 8),
                    _trendTray(trend),
                  ],
                  const SizedBox(height: 8),
                  Text(recentLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 11.5,
                          height: 1.15,
                          fontWeight: FontWeight.w600,
                          color: widgetTextPrimary(dark))),
                  const SizedBox(height: 2),
                  Expanded(
                      child: RecentWidgetRows(
                    items: data.recent.take(2).toList(),
                    defaultCurrency: defaultCurrency,
                    referenceDate: referenceDate,
                    uncategorizedLabel: uncategorizedLabel,
                    emptyLabel: noTransactionsLabel,
                    themeColor: themeColor,
                    redForIncome: redForIncome,
                    dark: dark,
                  )),
                ]),
          ),
        ),
        SizedBox(
          key: const ValueKey('dashboard-add-expense'),
          height: math.max(0.0, height * .18 - 1),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 8, 15, 13),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add_rounded,
                    size: 17, color: widgetOnAccent(themeColor)),
                const SizedBox(width: 5),
                Flexible(
                    child: Text(quickAddLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: widgetOnAccent(themeColor),
                            fontSize: 13.5,
                            height: 1.15,
                            fontWeight: FontWeight.w700))),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _metricCard(
    String label,
    double value,
    double fontSize,
    Color background,
    Color ink,
  ) =>
      Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w500,
                height: 1.15,
                color: widgetTextSecondary(dark),
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 26,
              child: WidgetCardMoney(
                amount: _money(value),
                dark: dark,
                fontSize: fontSize,
                color: ink,
              ),
            ),
          ],
        ),
      );

  Widget _trendTray(
    List<({DateTime date, double assets, double liabilities, double net})>
        trend,
  ) {
    final firstNet = trend.first.net;
    final double? pct = firstNet.abs() >= 0.01
        ? (trend.last.net - firstNet) / firstNet.abs() * 100
        : null;
    final hasDelta = pct != null && pct.isFinite;
    return Container(
      decoration: BoxDecoration(
        color: widgetCardSoft(dark),
        borderRadius: BorderRadius.circular(13),
      ),
      padding: const EdgeInsets.fromLTRB(11, 7, 11, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trendLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widgetTextSecondary(dark),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              if (hasDelta) ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 90),
                  child: WidgetCardPill(
                    label: '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}%',
                    dark: dark,
                    background: pct >= 0
                        ? widgetIncomeSoft(redForIncome, dark: dark)
                        : widgetExpenseSoft(redForIncome, dark: dark),
                    foreground: pct >= 0
                        ? widgetIncomeColor(redForIncome, dark: dark)
                        : widgetExpenseColor(redForIncome, dark: dark),
                    icon: pct >= 0
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    fontSize: 9.5,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1.5,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
              ],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Text(
                  trendRangeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widgetTextSecondary(dark),
                    fontSize: 10,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 32,
            child: WidgetSparkline(
              values: [for (final point in trend) point.net],
              color: themeColor,
              filled: true,
            ),
          ),
        ],
      ),
    );
  }
}
