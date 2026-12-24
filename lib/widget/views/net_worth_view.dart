import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../utils/account_type_utils.dart'
    show getIconForAccountType, isAssetType;
import '../../utils/currencies.dart' show getCurrencySymbol;
import '../../utils/format_money.dart' show formatMoneyCompact;
import '../widget_data_service.dart' show NetWorthAccountItem;
import '../widget_spec.dart' show HWSize;
import 'widget_view_style.dart';

/// Net worth, its history and the account balances in the selected ledger.
class NetWorthView extends StatelessWidget {
  const NetWorthView({
    super.key,
    required this.size,
    required this.netWorth,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.baseCurrency,
    required this.trend,
    this.topAccounts = const [],
    required this.themeColor,
    required this.redForIncome,
    required this.dark,
    required this.netWorthLabel,
    required this.totalAssetsLabel,
    required this.totalLiabilitiesLabel,
    this.noAccountsLabel = '暂无账户',
    this.rangeLabel = '',
    this.accountsLabel = '',
    this.hasAccounts,
    required this.width,
    required this.height,
  });

  final HWSize size;
  final double netWorth, totalAssets, totalLiabilities;
  final String baseCurrency;
  final List<({DateTime date, double assets, double liabilities, double net})>
      trend;
  final List<NetWorthAccountItem> topAccounts;
  final Color themeColor;
  final bool redForIncome, dark;

  /// Account details are optional for small and medium cards. A zero balance
  /// alone cannot distinguish an existing account from an empty ledger.
  final bool? hasAccounts;
  final String netWorthLabel, totalAssetsLabel, totalLiabilitiesLabel;
  final String noAccountsLabel, rangeLabel, accountsLabel;
  final double width, height;

  String _money(double value, [String? currency]) =>
      '${getCurrencySymbol(currency ?? baseCurrency)}${formatMoneyCompact(value)}';

  double? get _change {
    if (trend.length < 2 || trend.first.net.abs() < 0.01) return null;
    return (trend.last.net - trend.first.net) / trend.first.net.abs() * 100;
  }

  Widget _caption(String text, {double fontSize = 10.5, FontWeight? weight}) =>
      Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: weight,
          color: widgetTextSecondary(dark),
        ),
      );

  Widget _deltaBadge(
    double change, {
    required bool small,
    Alignment alignment = Alignment.centerLeft,
  }) {
    final positive = change >= 0;
    final deltaColor = positive
        ? widgetIncomeColor(redForIncome, dark: dark)
        : widgetExpenseColor(redForIncome, dark: dark);
    final deltaSoft = positive
        ? widgetIncomeSoft(redForIncome, dark: dark)
        : widgetExpenseSoft(redForIncome, dark: dark);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: deltaSoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  positive ? Icons.trending_up : Icons.trending_down,
                  size: 12,
                  color: deltaColor,
                ),
                const SizedBox(width: 2.5),
                Text(
                  '${positive ? '+' : ''}${change.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: small ? 10 : 10.5,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    fontFeatures: const [kWidgetTabularFeature],
                    color: deltaColor,
                  ),
                ),
              ],
            ),
          ),
          if (rangeLabel.isNotEmpty) _caption(' · $rangeLabel', fontSize: 10),
        ],
      ),
    );
  }

  Widget _hero(bool small) {
    final change = hasAccounts == false ? null : _change;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WidgetCardMoney(
          amount: _money(netWorth),
          dark: dark,
          fontSize: small ? 25 : 28,
        ),
        if (change != null) ...[
          const SizedBox(height: 4),
          _deltaBadge(change, small: small),
        ] else if (rangeLabel.isNotEmpty &&
            hasAccounts != false &&
            trend.length > 1) ...[
          const SizedBox(height: 3),
          _caption(rangeLabel, fontSize: 10),
        ],
      ],
    );
  }

  Widget _largeHero() {
    final change = hasAccounts == false ? null : _change;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: WidgetCardMoney(
            amount: _money(netWorth),
            dark: dark,
            fontSize: 29,
          ),
        ),
        if (change != null) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.48),
            child: _deltaBadge(
              change,
              small: false,
              alignment: Alignment.centerRight,
            ),
          ),
        ] else if (rangeLabel.isNotEmpty &&
            hasAccounts != false &&
            trend.length > 1) ...[
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * 0.42),
            child: _caption(rangeLabel, fontSize: 10.5),
          ),
        ],
      ],
    );
  }

  Widget _metricTile({
    required String label,
    required double value,
    required double ratio,
    required Color fillColor,
    required bool medium,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: widgetCardSoft(dark),
          borderRadius: BorderRadius.circular(11),
        ),
        padding: medium
            ? const EdgeInsets.symmetric(horizontal: 9, vertical: 6)
            : const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (medium)
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(width * 0.21, 44),
                    ),
                    child: _caption(label, fontSize: 10),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: WidgetCardMoney(
                      amount: _money(value),
                      dark: dark,
                      fontSize: 13.5,
                      alignment: Alignment.centerRight,
                    ),
                  ),
                ],
              )
            else ...[
              _caption(label, fontSize: 10.5),
              const SizedBox(height: 2),
              WidgetCardMoney(
                amount: _money(value),
                dark: dark,
                fontSize: 16,
              ),
            ],
            const SizedBox(height: 4),
            WidgetProgressBar(
              fraction: ratio,
              fillColor: fillColor,
              dark: dark,
              height: 3.5,
            ),
          ],
        ),
      ),
    );
  }

  Widget _metrics({required bool medium}) {
    final assetsAbs = totalAssets.abs();
    final liabilitiesAbs = totalLiabilities.abs();
    final denom = math.max(assetsAbs + liabilitiesAbs, 1.0);
    final assetsRatio =
        assetsAbs == 0 ? 0.0 : (assetsAbs / denom).clamp(0.08, 1.0);
    final liabilitiesRatio =
        liabilitiesAbs == 0 ? 0.0 : (liabilitiesAbs / denom).clamp(0.08, 1.0);
    return Row(
      children: [
        _metricTile(
          label: totalAssetsLabel,
          value: totalAssets,
          ratio: assetsRatio,
          fillColor: widgetIncomeColor(redForIncome, dark: dark),
          medium: medium,
        ),
        const SizedBox(width: 8),
        _metricTile(
          label: totalLiabilitiesLabel,
          value: totalLiabilities,
          ratio: liabilitiesRatio,
          fillColor: widgetExpenseColor(redForIncome, dark: dark),
          medium: medium,
        ),
      ],
    );
  }

  Widget _account(NetWorthAccountItem item) {
    final amount = item.convertedBalance == null
        ? _money(item.balance, item.account.currency)
        : _money(item.convertedBalance!);
    final asset = isAssetType(item.account.type);
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color:
                asset ? widgetAccentSoft(themeColor, dark) : widgetCardSoft(dark),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Icon(
            getIconForAccountType(item.account.type),
            size: 13.5,
            color: asset
                ? widgetAccentInk(themeColor, dark)
                : widgetTextSecondary(dark),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            item.account.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: widgetTextPrimary(dark),
            ),
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width * .43),
          child: WidgetCardMoney(
            amount: amount,
            dark: dark,
            fontSize: 14.5,
            alignment: Alignment.centerRight,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final small = size == HWSize.small;
    final medium = size == HWSize.medium;
    final large = size == HWSize.large;
    final showTrend = hasAccounts != false && trend.length >= 2;
    final chart = WidgetSparkline(
      values: [for (final p in trend) p.net],
      color: themeColor,
      filled: true,
      strokeWidth: small ? 2 : 2.5,
    );
    final empty = WidgetCardEmpty(
      icon: Icons.account_balance_wallet_outlined,
      label: noAccountsLabel,
      dark: dark,
      compact: small,
    );

    return WidgetCardSurface(
      dark: dark,
      width: width,
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WidgetCardHeading(
            icon: Icons.account_balance_wallet_outlined,
            title: netWorthLabel,
            dark: dark,
            meta: baseCurrency,
            compact: small,
            accent: themeColor,
          ),
          SizedBox(height: small ? 6 : 8),
          if (medium)
            Expanded(
              child: Row(
                children: [
                  Expanded(flex: 3, child: _hero(false)),
                  if (showTrend) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: chart,
                      ),
                    ),
                  ],
                ],
              ),
            )
          else if (small) ...[
            _hero(true),
            const SizedBox(height: 6),
            Expanded(
              child: showTrend
                  ? chart
                  : hasAccounts == false
                      ? empty
                      : const SizedBox.shrink(),
            ),
          ] else ...[
            _largeHero(),
            if (showTrend) ...[
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: widgetCardSoft(dark),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: chart,
                ),
              ),
            ],
          ],
          if (!small) ...[
            const SizedBox(height: 8),
            _metrics(medium: medium),
          ],
          if (large) ...[
            const SizedBox(height: 9),
            if (topAccounts.isEmpty)
              if (showTrend)
                SizedBox(height: 50, child: empty)
              else
                Expanded(child: empty)
            else ...[
              if (accountsLabel.isNotEmpty) ...[
                _caption(accountsLabel, fontSize: 10.5, weight: FontWeight.w600),
                const SizedBox(height: 4),
              ],
              for (final (index, item) in topAccounts.take(4).indexed) ...[
                if (index > 0)
                  Container(height: 1, color: widgetDivider(dark)),
                SizedBox(height: 27, child: _account(item)),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
