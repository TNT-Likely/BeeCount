import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

import '../../shared/money.dart';
import 'account_summary.dart';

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

    return LayoutBuilder(builder: (context, bounds) {
      final width = bounds.hasBoundedWidth
          ? bounds.maxWidth + 34
          : MediaQuery.sizeOf(context).width;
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
    });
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

/// 信用卡详情次级信息对账行 / 属性键值行。
class BeeCreditDetailRow {
  const BeeCreditDetailRow({required this.label, required this.value});
  final String label;
  final String value;
}

/// 信用卡详情页 v2 单一主数字 Hero 卡片。
/// 账单模式适用时以「本期应还」作为顶部唯一 Hero，内置默认折叠的「查看本期明细」
///（含四项构成、取现/转出标注、未出账/当前总欠款对账行与归属规则修改入口）；
/// 未设账单日/无流水时无缝回退「当前欠款」Hero + 去设置轻提示；
/// 加载态保留头部并以局部骨架占位，错误态安全回退「当前欠款」并附内联重试条。
class BeeCreditStatementHeroCard extends StatelessWidget {
  const BeeCreditStatementHeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.heroLabel,
    required this.amount,
    this.prefix,
    this.hidden = false,
    this.onPrivacy,
    this.privacyLabel,
    this.badgeLabel,
    this.badgeTone = BeeTone.neutral,
    this.cycleLabel,
    this.datesLabel,
    this.ruleTagLabel,
    this.ruleActionLabel,
    this.onRuleTap,
    this.loading = false,
    this.errorLabel,
    this.retryLabel,
    this.onRetry,
    this.fallbackPromptTitle,
    this.fallbackPromptLabel,
    this.fallbackActionLabel,
    this.onFallbackAction,
    this.showBreakdownToggle = false,
    this.expanded = false,
    this.onToggleExpanded,
    this.expandLabel,
    this.collapseLabel,
    this.breakdownRows = const [],
    this.totalLabel,
    this.totalValue,
    this.reconcileRows = const [],
    this.ruleSummaryLabel,
    this.ruleSummaryValue,
    this.ruleModifyLabel,
    this.disclaimer,
  });

  final String title;
  final String subtitle;
  final Widget icon;
  final String heroLabel;
  final String amount;
  final String? prefix;
  final bool hidden;
  final VoidCallback? onPrivacy;
  final String? privacyLabel;
  final String? badgeLabel;
  final BeeTone badgeTone;
  final String? cycleLabel;
  final String? datesLabel;
  final String? ruleTagLabel;
  final String? ruleActionLabel;
  final VoidCallback? onRuleTap;
  final bool loading;
  final String? errorLabel;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final String? fallbackPromptTitle;
  final String? fallbackPromptLabel;
  final String? fallbackActionLabel;
  final VoidCallback? onFallbackAction;
  final bool showBreakdownToggle;
  final bool expanded;
  final VoidCallback? onToggleExpanded;
  final String? expandLabel;
  final String? collapseLabel;
  final List<BeeStatementBreakdownRow> breakdownRows;
  final String? totalLabel;
  final String? totalValue;
  final List<BeeCreditDetailRow> reconcileRows;
  final String? ruleSummaryLabel;
  final String? ruleSummaryValue;
  final String? ruleModifyLabel;
  final String? disclaimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final muted = theme.hintColor;

    Widget skelBar(double widthFactor, double height, {double radius = 8}) =>
        FractionallySizedBox(
          widthFactor: widthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: cards.soft,
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
        );

    return LayoutBuilder(builder: (context, bounds) {
      final width = bounds.hasBoundedWidth
          ? bounds.maxWidth + 34
          : MediaQuery.sizeOf(context).width;
      final narrow = width <= 340;
      final heroSize = width <= 340 ? 31.0 : (width <= 380 ? 35.0 : 39.0);
      return BeeSurface(
      padding: EdgeInsets.fromLTRB(
        narrow ? 14 : 18,
        narrow ? 15 : 18,
        narrow ? 14 : 18,
        narrow ? 13 : 15,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. 顶部身份行（银行与尾号并入副标题）+ 右侧倒计时/已还清状态胶囊
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cards.soft,
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: icon,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ],
                ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 8),
                _StatementBadgePill(label: badgeLabel!, tone: badgeTone),
              ],
            ],
          ),
          const SizedBox(height: 15),

          // 2. 主数字区域（加载态局部骨架 / 正常或回退唯一 Hero）
          if (loading) ...[
            Text(
              heroLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
            const SizedBox(height: 8),
            skelBar(0.56, 38),
            const SizedBox(height: 10),
            skelBar(0.48, 12),
            const SizedBox(height: 14),
            skelBar(1.0, 44, radius: 13),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        heroLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: muted,
                        ),
                      ),
                      if (onPrivacy != null)
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            tooltip: privacyLabel,
                            onPressed: onPrivacy,
                            icon: BeeLineIcon(
                              hidden ? 'EyeOff' : 'Eye',
                              size: 14,
                              color: muted,
                            ),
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
                ),
                if (ruleActionLabel != null && onRuleTap != null)
                  TextButton.icon(
                    onPressed: onRuleTap,
                    style: TextButton.styleFrom(
                      foregroundColor: muted,
                      minimumSize: const Size(44, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: BeeLineIcon(
                      'SlidersHorizontal',
                      size: 12,
                      color: muted,
                    ),
                    label: Text(
                      ruleActionLabel!,
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            BeeMoney(
              alignment: Alignment.centerLeft,
              amount: amount,
              prefix: hidden || prefix == null || prefix!.isEmpty
                  ? null
                  : prefix,
              hidden: hidden,
              size: heroSize,
              prefixSize: 20,
              lineHeight: 1.22,
            ),
            if (datesLabel != null || ruleTagLabel != null) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (datesLabel != null)
                    Text(
                      datesLabel!,
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  if (ruleTagLabel != null)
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
                        ruleTagLabel!,
                        style: TextStyle(fontSize: 10, color: muted),
                      ),
                    ),
                ],
              ),
            ],

            // 错误态内联提示条（Hero 已回退展示当前总欠款）
            if (errorLabel != null) ...[
              const SizedBox(height: 12),
              Container(
                key: const ValueKey('credit-statement-inline-error'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: beeToneColor(context, BeeTone.error).withValues(
                    alpha: theme.brightness == Brightness.dark ? .16 : .10,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    BeeLineIcon(
                      'CircleAlert',
                      size: 15,
                      color: beeToneColor(context, BeeTone.error),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        errorLabel!,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: beeToneColor(context, BeeTone.error),
                        ),
                      ),
                    ),
                    if (retryLabel != null && onRetry != null) ...[
                      const SizedBox(width: 8),
                      BeeButton(
                        label: retryLabel!,
                        compact: true,
                        kind: BeeButtonKind.secondary,
                        onPressed: onRetry,
                      ),
                    ],
                  ],
                ),
              ),
            ],

            // 未设账单日/还款日强提示横幅（清晰说明未启用能力并一键引导至编辑页）
            if ((fallbackPromptTitle != null || fallbackPromptLabel != null) &&
                onFallbackAction != null) ...[
              const SizedBox(height: 12),
              Builder(builder: (context) {
                final dark = theme.brightness == Brightness.dark;
                final warning = beeToneColor(context, BeeTone.warning);
                final stackAction =
                    narrow || MediaQuery.textScalerOf(context).scale(12) > 15;
                final iconBadge = Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: warning.withValues(alpha: dark ? .22 : .16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: BeeLineIcon(
                    'CircleAlert',
                    size: 16,
                    color: warning,
                  ),
                );
                final textColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (fallbackPromptTitle != null)
                      Text(
                        fallbackPromptTitle!,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: warning,
                          height: 1.35,
                        ),
                      ),
                    if (fallbackPromptLabel != null) ...[
                      if (fallbackPromptTitle != null)
                        const SizedBox(height: 3),
                      Text(
                        fallbackPromptLabel!,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: .82),
                        ),
                      ),
                    ],
                  ],
                );
                final actionPill = fallbackActionLabel == null
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: warning,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              fallbackActionLabel!,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: dark
                                    ? const Color(0xff262829)
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(width: 2),
                            BeeLineIcon(
                              'ChevronRight',
                              size: 12,
                              color: dark
                                  ? const Color(0xff262829)
                                  : Colors.white,
                            ),
                          ],
                        ),
                      );
                return Material(
                  color: warning.withValues(alpha: dark ? .18 : .11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                    side: BorderSide(
                      color: warning.withValues(alpha: dark ? .42 : .32),
                      width: 1,
                    ),
                  ),
                  child: InkWell(
                    key: const ValueKey('credit-statement-fallback-prompt'),
                    onTap: onFallbackAction,
                    borderRadius: BorderRadius.circular(13),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: stackAction
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      iconBadge,
                                      const SizedBox(width: 9),
                                      Expanded(child: textColumn),
                                    ],
                                  ),
                                  if (actionPill != null) ...[
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: actionPill,
                                    ),
                                  ],
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  iconBadge,
                                  const SizedBox(width: 10),
                                  Expanded(child: textColumn),
                                  if (actionPill != null) ...[
                                    const SizedBox(width: 10),
                                    actionPill,
                                  ],
                                ],
                              ),
                      ),
                    ),
                  ),
                );
              }),
            ],

            // 3. 账单模式内置折叠「查看本期明细」
            if (showBreakdownToggle &&
                onToggleExpanded != null &&
                expandLabel != null &&
                collapseLabel != null) ...[
              const SizedBox(height: 12),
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
                              expanded ? collapseLabel! : expandLabel!,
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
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
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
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
                      if (reconcileRows.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Divider(height: 1, color: cards.divider),
                        ),
                        for (final item in reconcileRows)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: muted,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  hidden ? '••••' : item.value,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurface,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      if (ruleSummaryLabel != null &&
                          ruleSummaryValue != null) ...[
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
                                                color:
                                                    theme.colorScheme.onSurface,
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
                      if (disclaimer != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          disclaimer!,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: muted,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ],
        ],
      ),
    );
    });
  }
}

/// 信用卡详情页 v2 合并次级卡（「额度与账户」/「账户信息」）。
/// 默认折叠：仅展示单行标题 + 已用比例 + 4px 进度条，零多余货币数字与常驻脚注；
/// 展开后统一呈现信用额度、估算可用、当前总欠款、可选还款日/备注、净资产/关联账本与精简脚注。
class BeeCreditSecondaryCard extends StatelessWidget {
  const BeeCreditSecondaryCard({
    super.key,
    required this.title,
    required this.expanded,
    required this.onToggleExpanded,
    this.usagePercentLabel,
    this.usage,
    this.usageColor,
    this.hidden = false,
    this.creditLimitLabel,
    this.creditLimitValue,
    this.availableLabel,
    this.availableValue,
    this.detailRows = const [],
    this.conversion,
    this.properties = const [],
    this.footnote,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final String? usagePercentLabel;
  final double? usage;
  final Color? usageColor;
  final bool hidden;
  final String? creditLimitLabel;
  final String? creditLimitValue;
  final String? availableLabel;
  final String? availableValue;
  final List<BeeCreditDetailRow> detailRows;
  final Widget? conversion;
  final List<BeeAccountProperty> properties;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final muted = theme.hintColor;

    return LayoutBuilder(builder: (context, bounds) {
      final width = bounds.hasBoundedWidth
          ? bounds.maxWidth + 34
          : MediaQuery.sizeOf(context).width;
      final narrow = width <= 340;
      return BeeSurface(
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 13 : 16,
        vertical: narrow ? 11 : 13,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            key: const ValueKey('credit-secondary-toggle'),
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (usagePercentLabel != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      usagePercentLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        color: muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const SizedBox(width: 4),
                  BeeLineIcon(
                    expanded ? 'ChevronUp' : 'ChevronDown',
                    size: 15,
                    color: muted,
                  ),
                ],
              ),
            ),
          ),
          if (usage != null && !hidden) ...[
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: usage!.clamp(0.0, 1.0),
                minHeight: 4,
                color: usageColor,
                backgroundColor: cards.soft,
              ),
            ),
          ],
          if (expanded) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: cards.divider),
            const SizedBox(height: 12),
            Container(
              key: const ValueKey('credit-secondary-body'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (creditLimitLabel != null && creditLimitValue != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                creditLimitLabel!,
                                style: TextStyle(fontSize: 11, color: muted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hidden ? '••••' : creditLimitValue!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (availableLabel != null &&
                            availableValue != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  availableLabel!,
                                  style: TextStyle(fontSize: 11, color: muted),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  hidden ? '••••' : availableValue!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (final row in detailRows)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Text(
                            row.label,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              row.value,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (conversion != null) conversion!,
                  if (properties.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Divider(height: 1, color: cards.divider),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < properties.length; i++) ...[
                          if (i > 0) const SizedBox(width: 7),
                          Expanded(
                            child: InkWell(
                              onTap: properties[i].onPressed,
                              splashFactory: NoSplash.splashFactory,
                              highlightColor: Colors.transparent,
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(minHeight: 44),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      properties[i].label,
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: muted,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      children: [
                                        if (properties[i].icon != null) ...[
                                          properties[i].icon!,
                                          const SizedBox(width: 3),
                                        ],
                                        Flexible(
                                          child: Text(
                                            properties[i].value,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        if (properties[i].onPressed != null)
                                          BeeLineIcon(
                                            'ChevronRight',
                                            size: 10,
                                            color: muted,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                  if (footnote != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      footnote!,
                      style: TextStyle(
                        fontSize: 10.5,
                        color: muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
    });
  }
}
