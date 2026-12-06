import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

import '../../shared/money.dart';

/// Credit and repayment presentation. The App supplies balances, dates and actions.
class BeeCreditCardTerms extends StatelessWidget {
  const BeeCreditCardTerms({
    super.key,
    this.usage,
    this.usageColor,
    this.estimateHint,
    this.billingLabel,
    this.paymentLabel,
    this.paymentColor,
    required this.repayLabel,
    required this.onRepay,
    this.showRepayButton = true,
  });
  final double? usage;
  final Color? usageColor, paymentColor;
  final String? estimateHint, billingLabel, paymentLabel;
  final String repayLabel;
  final VoidCallback? onRepay;
  final bool showRepayButton;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).hintColor;
    return BeeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (usage != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: usage!.clamp(0.0, 1.0),
                minHeight: 5,
                color: usageColor,
                backgroundColor: BeeCardTheme.of(context).soft,
              ),
            ),
            const SizedBox(height: 9),
          ],
          if (estimateHint != null) ...[
            Text(estimateHint!, style: TextStyle(fontSize: 11, color: muted)),
            if (billingLabel != null ||
                paymentLabel != null ||
                showRepayButton)
              const SizedBox(height: 12),
          ],
          if (billingLabel != null || paymentLabel != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BeeLineIcon('CalendarDays', size: 18),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (billingLabel != null)
                        Text(billingLabel!,
                            style: TextStyle(fontSize: 12, color: muted)),
                      if (paymentLabel != null) ...[
                        if (billingLabel != null) const SizedBox(height: 4),
                        Text(paymentLabel!,
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: paymentColor)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (showRepayButton) const SizedBox(height: 13),
          ],
          if (showRepayButton)
            BeeButton(
                label: repayLabel,
                icon: const BeeLineIcon('ArrowLeftRight', size: 18),
                kind: BeeButtonKind.secondary,
                onPressed: onRepay),
        ],
      ),
    );
  }
}

/// 账单倒计时/还清状态胶囊的视觉配色（亮/暗黑模式自适应）。
class _StatementBadgeColors {
  const _StatementBadgeColors(this.background, this.foreground);
  final Color background;
  final Color foreground;

  static _StatementBadgeColors resolve(BuildContext context, BeeTone tone) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return switch (tone) {
      BeeTone.success => _StatementBadgeColors(
          beeToneColor(context, BeeTone.success)
              .withValues(alpha: dark ? .16 : .12),
          beeToneColor(context, BeeTone.success),
        ),
      BeeTone.warning => _StatementBadgeColors(
          beeToneColor(context, BeeTone.warning)
              .withValues(alpha: dark ? .18 : .14),
          beeToneColor(context, BeeTone.warning),
        ),
      BeeTone.error => _StatementBadgeColors(
          beeToneColor(context, BeeTone.error)
              .withValues(alpha: dark ? .18 : .12),
          beeToneColor(context, BeeTone.error),
        ),
      _ => _StatementBadgeColors(
          theme.colorScheme.primary.withValues(alpha: dark ? .18 : .16),
          dark
              ? theme.colorScheme.primary
              : Color.lerp(
                  theme.colorScheme.primary,
                  theme.colorScheme.onSurface,
                  0.45,
                )!,
        ),
    };
  }
}

class _StatementBadgePill extends StatelessWidget {
  const _StatementBadgePill({required this.label, required this.tone});
  final String label;
  final BeeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = _StatementBadgeColors.resolve(context, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: colors.foreground,
        ),
      ),
    );
  }
}

/// 资产列表页信用卡行缩进扩展区的「本期应还」摘要条。
/// 金额、日期文案、倒计时胶囊和点击跳转均由上层 App 传入。
class BeeCreditStatementBanner extends StatelessWidget {
  const BeeCreditStatementBanner({
    super.key,
    required this.label,
    required this.amount,
    this.hidden = false,
    this.badgeLabel,
    this.badgeTone = BeeTone.neutral,
    this.datesLabel,
    this.actionLabel,
    this.onTap,
  });

  final String label;
  final String amount;
  final bool hidden;
  final String? badgeLabel;
  final BeeTone badgeTone;
  final String? datesLabel;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final muted = theme.hintColor;
    return Material(
      color: cards.soft,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                runSpacing: 4,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        hidden ? '••••' : amount,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  if (badgeLabel != null)
                    _StatementBadgePill(label: badgeLabel!, tone: badgeTone),
                ],
              ),
              if (datesLabel != null || actionLabel != null) ...[
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    if (datesLabel != null)
                      Text(
                        datesLabel!,
                        style: TextStyle(fontSize: 10, color: muted),
                      ),
                    if (actionLabel != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            actionLabel!,
                            style: TextStyle(fontSize: 10, color: muted),
                          ),
                          BeeLineIcon('ChevronRight', size: 11, color: muted),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 信用卡本期账单明细的单个条目（支持可选缩进子标注，如取现/转出）。
class BeeStatementBreakdownRow {
  const BeeStatementBreakdownRow({
    required this.label,
    required this.value,
    this.valueTone,
    this.subLabel,
    this.subBadge,
    this.subValue,
  });

  final String label;
  final String value;
  final BeeTone? valueTone;
  final String? subLabel;
  final String? subBadge;
  final String? subValue;
}

/// 账户详情页的「本期账单 / 本期应还」专属卡片。
/// 纯受控展示组件：账期计算、口径配置、隐私状态与折叠展开回调由上层 App 持有。
class BeeCreditStatementCard extends StatelessWidget {
  const BeeCreditStatementCard({
    super.key,
    required this.title,
    required this.amount,
    this.prefix,
    this.hidden = false,
    this.cycleLabel,
    this.datesLabel,
    this.badgeLabel,
    this.badgeTone = BeeTone.neutral,
    this.unbilledHint,
    this.ruleActionLabel,
    this.onRuleTap,
    required this.expanded,
    required this.onToggleExpanded,
    required this.expandLabel,
    required this.collapseLabel,
    required this.breakdownRows,
    this.totalLabel,
    this.totalValue,
    this.ruleSummaryLabel,
    this.ruleSummaryValue,
    this.ruleModifyLabel,
    this.disclaimer,
  });

  final String title;
  final String amount;
  final String? prefix;
  final bool hidden;
  final String? cycleLabel;
  final String? datesLabel;
  final String? badgeLabel;
  final BeeTone badgeTone;
  final String? unbilledHint;
  final String? ruleActionLabel;
  final VoidCallback? onRuleTap;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final String expandLabel;
  final String collapseLabel;
  final List<BeeStatementBreakdownRow> breakdownRows;
  final String? totalLabel;
  final String? totalValue;
  final String? ruleSummaryLabel;
  final String? ruleSummaryValue;
  final String? ruleModifyLabel;
  final String? disclaimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final muted = theme.hintColor;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width <= 340;

    return BeeSurface(
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 14 : 18,
        vertical: narrow ? 14 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (cycleLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cards.soft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              cycleLabel!,
                              style: TextStyle(fontSize: 10, color: muted),
                            ),
                          ),
                      ],
                    ),
                    if (datesLabel != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        datesLabel!,
                        style: TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ],
                ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 8),
                _StatementBadgePill(label: badgeLabel!, tone: badgeTone),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: BeeMoney(
                  alignment: Alignment.centerLeft,
                  amount: amount,
                  prefix: hidden || prefix == null || prefix!.isEmpty
                      ? null
                      : prefix,
                  hidden: hidden,
                  size: width <= 380 ? 29 : 33,
                  prefixSize: 18,
                  lineHeight: 1.25,
                ),
              ),
              if (ruleActionLabel != null && onRuleTap != null)
                TextButton.icon(
                  onPressed: onRuleTap,
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: BeeLineIcon(
                    'SlidersHorizontal',
                    size: 13,
                    color: muted,
                  ),
                  label: Text(
                    ruleActionLabel!,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),
            ],
          ),
          if (unbilledHint != null) ...[
            const SizedBox(height: 4),
            Text(
              unbilledHint!,
              style: TextStyle(fontSize: 11, color: muted, height: 1.4),
            ),
          ],
          const SizedBox(height: 10),
          Material(
            color: cards.soft,
            borderRadius: BorderRadius.circular(13),
            child: InkWell(
              key: const ValueKey('credit-statement-toggle'),
              onTap: onToggleExpanded,
              borderRadius: BorderRadius.circular(13),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      BeeLineIcon(
                        'ReceiptText',
                        size: 14,
                        color: theme.colorScheme.onSurface,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          expanded ? collapseLabel : expandLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      BeeLineIcon(
                        expanded ? 'ChevronUp' : 'ChevronDown',
                        size: 15,
                        color: muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: 10),
            Container(
              key: const ValueKey('credit-statement-breakdown'),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              decoration: BoxDecoration(
                color: cards.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final row in breakdownRows) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              row.label,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hidden ? '••••' : row.value,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: row.valueTone == null
                                  ? theme.colorScheme.onSurface
                                  : beeToneColor(context, row.valueTone!),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (row.subLabel != null)
                      Container(
                        margin: const EdgeInsets.only(left: 4, bottom: 5),
                        padding: const EdgeInsets.only(
                          left: 10,
                          top: 2,
                          bottom: 3,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: theme.colorScheme.primary,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 5,
                                runSpacing: 3,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    row.subLabel!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: muted,
                                    ),
                                  ),
                                  if (row.subBadge != null)
                                    _StatementBadgePill(
                                      label: row.subBadge!,
                                      tone: BeeTone.neutral,
                                    ),
                                ],
                              ),
                            ),
                            if (row.subValue != null) ...[
                              const SizedBox(width: 8),
                              Text(
                                hidden ? '••••' : row.subValue!,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: muted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                  if (totalLabel != null && totalValue != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Divider(height: 1, color: cards.divider),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              totalLabel!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            hidden ? '••••' : totalValue!,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (ruleSummaryLabel != null && ruleSummaryValue != null) ...[
                    const SizedBox(height: 8),
                    Material(
                      color: cards.surface,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        key: const ValueKey('credit-statement-rule-link'),
                        onTap: onRuleTap,
                        borderRadius: BorderRadius.circular(10),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 40),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: muted,
                                      ),
                                      children: [
                                        TextSpan(text: ruleSummaryLabel),
                                        TextSpan(
                                          text: ruleSummaryValue,
                                          style: TextStyle(
                                            color: theme.colorScheme.onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (ruleModifyLabel != null &&
                                    onRuleTap != null) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    ruleModifyLabel!,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: muted,
                                    ),
                                  ),
                                  BeeLineIcon(
                                    'ChevronRight',
                                    size: 12,
                                    color: muted,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (disclaimer != null) ...[
              const SizedBox(height: 8),
              Text(
                disclaimer!,
                style: TextStyle(fontSize: 10.5, color: muted, height: 1.5),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// 信用卡本期账单局部加载占位卡片（不阻塞上方总欠款卡片）。
class BeeCreditStatementSkeleton extends StatelessWidget {
  const BeeCreditStatementSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final soft = BeeCardTheme.of(context).soft;
    Widget bar(double widthFactor, double height, {double radius = 8}) =>
        FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );
    return BeeSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          bar(0.45, 14),
          const SizedBox(height: 6),
          bar(0.68, 11),
          const SizedBox(height: 14),
          bar(0.52, 34),
          const SizedBox(height: 12),
          bar(1.0, 44, radius: 13),
        ],
      ),
    );
  }
}
