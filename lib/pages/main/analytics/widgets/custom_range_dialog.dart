import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../styles/tokens.dart';
import '../../../shared/pickers/wheel_date_picker.dart';
import '../bindings/analytics_data.dart';

typedef _RangePreset = ({String id, String label, CustomDateRange range});

Future<CustomDateRange?> showCustomRangeDialog(
  BuildContext context, {
  required CustomDateRange initial,
  DateTime? clock,
}) =>
    showDialog<CustomDateRange>(
      context: context,
      builder: (_) => _CustomRangeDialog(initial: initial, clock: clock),
    );

List<_RangePreset> _buildPresets(AppLocalizations l, DateTime today) {
  DateTime subMonths(DateTime base, int months) {
    final targetMonth = base.month - months;
    final y = base.year + ((targetMonth - 1) ~/ 12);
    final m = ((targetMonth - 1) % 12) + 1;
    final lastDay = DateTime(y, m + 1, 0).day;
    return DateTime(y, m, base.day.clamp(1, lastDay));
  }

  final qStartMonth = ((today.month - 1) ~/ 3) * 3 + 1;
  final thisQStart = DateTime(today.year, qStartMonth, 1);
  final prevQStart = DateTime(today.year, qStartMonth - 3, 1);
  final prevQEnd = DateTime(today.year, qStartMonth, 0);
  final sixMonthsStart = subMonths(today, 6);
  final oneYearStart =
      DateTime(today.year - 1, today.month, today.day).add(const Duration(days: 1));

  return [
    (
      id: '7d',
      label: l.v4InsightsPresetLast7Days,
      range: (start: today.subtract(const Duration(days: 6)), end: today),
    ),
    (
      id: '30d',
      label: l.v4InsightsPresetLast30Days,
      range: (start: today.subtract(const Duration(days: 29)), end: today),
    ),
    (
      id: 'this_q',
      label: l.v4InsightsPresetThisQuarter,
      range: (start: thisQStart, end: today),
    ),
    (
      id: 'prev_q',
      label: l.v4InsightsPresetLastQuarter,
      range: (start: prevQStart, end: prevQEnd),
    ),
    (
      id: '6m',
      label: l.v4InsightsPresetLast6Months,
      range: (start: sixMonthsStart, end: today),
    ),
    (
      id: '1y',
      label: l.v4InsightsPresetLastYear,
      range: (start: oneYearStart, end: today),
    ),
  ];
}

class _CustomRangeDialog extends StatefulWidget {
  const _CustomRangeDialog({required this.initial, this.clock});
  final CustomDateRange initial;
  final DateTime? clock;

  @override
  State<_CustomRangeDialog> createState() => _CustomRangeDialogState();
}

class _CustomRangeDialogState extends State<_CustomRangeDialog> {
  late DateTime _start = DateUtils.dateOnly(widget.initial.start);
  late DateTime _end = DateUtils.dateOnly(widget.initial.end);

  DateTime get _today => DateUtils.dateOnly(widget.clock ?? DateTime.now());

  String _isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate(bool isStart) async {
    final picked = await showWheelDatePicker(
      context,
      initial: isStart ? _start : _end,
      mode: WheelDatePickerMode.ymd,
      minDate: DateTime(2000, 1, 1),
      maxDate: _today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      final date = DateUtils.dateOnly(picked);
      if (isStart) {
        _start = date;
      } else {
        _end = date;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final accent = theme.colorScheme.primary;
    final today = _today;
    final presets = _buildPresets(l, today);

    final invalidOrder = _start.isAfter(_end);
    final futureDate = _end.isAfter(today);
    final valid = !invalidOrder && !futureDate;
    final days = valid ? _end.difference(_start).inDays + 1 : 0;
    final bucket = valid ? customRangeBucket(_start, _end) : 'day';

    final String feedbackText;
    if (invalidOrder) {
      feedbackText = l.v4InsightsCustomInvalidOrder;
    } else if (futureDate) {
      feedbackText = l.v4InsightsCustomFutureDate;
    } else {
      feedbackText = switch (bucket) {
        'day' => l.v4InsightsCustomHintDay(days),
        'month' => l.v4InsightsCustomHintMonth(days),
        _ => l.v4InsightsCustomHintYear(days),
      };
    }

    Widget dateTile({
      required Key key,
      required String label,
      required DateTime value,
      required VoidCallback onTap,
    }) =>
        Expanded(
          child: Material(
            color: cards.soft,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: key,
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: theme.hintColor),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _isoDate(value),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

    return BeeDialog(
      title: Text(l.v4InsightsCustomRangeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.v4InsightsCustomPresets,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, bounds) {
              const gap = 7.0;
              final cols = bounds.maxWidth < 250 ? 2 : 3;
              final width = (bounds.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final preset in presets)
                    SizedBox(
                      width: width,
                      child: _PresetChip(
                        key: ValueKey('custom-range-preset-${preset.id}'),
                        label: preset.label,
                        selected: DateUtils.isSameDay(
                                _start, preset.range.start) &&
                            DateUtils.isSameDay(_end, preset.range.end),
                        accent: accent,
                        soft: cards.soft,
                        onTap: () => setState(() {
                          _start = preset.range.start;
                          _end = preset.range.end;
                        }),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            l.v4InsightsCustomDates,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              dateTile(
                key: const ValueKey('custom-range-start-date'),
                label: l.v4InsightsCustomStartDate,
                value: _start,
                onTap: () => _pickDate(true),
              ),
              const SizedBox(width: 8),
              dateTile(
                key: const ValueKey('custom-range-end-date'),
                label: l.v4InsightsCustomEndDate,
                value: _end,
                onTap: () => _pickDate(false),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            key: const ValueKey('custom-range-feedback'),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
            decoration: BoxDecoration(
              color: valid
                  ? cards.soft
                  : BeeTokens.error(context).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              feedbackText,
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                fontWeight: valid ? FontWeight.w400 : FontWeight.w500,
                color: valid ? theme.hintColor : BeeTokens.error(context),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('custom-range-apply'),
          onPressed: valid
              ? () => Navigator.pop<CustomDateRange>(
                    context,
                    (start: _start, end: _end),
                  )
              : null,
          child: Text(l.v4InsightsCustomApply),
        ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.soft,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final Color accent, soft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? accent.withValues(alpha: 0.16) : soft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(
            color: selected ? accent : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
