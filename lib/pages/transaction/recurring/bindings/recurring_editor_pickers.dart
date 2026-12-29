import 'package:beecount_business_ui/beecount_business_ui.dart'
    show BeeTagData, BeeTagPicker;
import 'package:beecount_business_ui/recurring_editor.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/app_localizations.dart';

/// Same draft-until-confirm contract as the old wheel, with a wrapping heading.
Future<T?> showRecurringEditorWheel<T>(
  BuildContext context, {
  required T initial,
  required List<T> items,
  required String Function(T) labelBuilder,
  required String title,
}) {
  var selected = initial;
  final l = AppLocalizations.of(context);
  return showBeeSheet<T>(context,
      title: title,
      child: StatefulBuilder(
          builder: (context, setState) => BeeWheel<T>(
              values: items,
              value: selected,
              label: labelBuilder,
              onChanged: (value) => setState(() => selected = value))),
      footer: Row(children: [
        Expanded(
            child: BeeButton(
                label: l.commonCancel,
                kind: BeeButtonKind.secondary,
                onPressed: () => Navigator.pop(context))),
        const SizedBox(width: 8),
        Expanded(
            child: BeeButton(
                label: l.commonOk,
                onPressed: () => Navigator.pop(context, selected))),
      ]));
}

Future<DateTime?> showRecurringEditorDatePicker(
  BuildContext context, {
  required DateTime initial,
  required DateTime minDate,
  required DateTime maxDate,
}) {
  DateTime clamp(DateTime value) => value.isBefore(minDate)
      ? minDate
      : value.isAfter(maxDate)
          ? maxDate
          : value;
  var selected = clamp(initial);
  final l = AppLocalizations.of(context);
  return showBeeSheet<DateTime>(context,
      title: l.homeSelectDate,
      child: BeeRecurringEditorDateWheels(
          value: selected,
          minDate: minDate,
          maxDate: maxDate,
          onChanged: (value) => selected = value),
      footer: Row(children: [
        Expanded(
            child: BeeButton(
                label: l.commonCancel,
                kind: BeeButtonKind.secondary,
                onPressed: () => Navigator.pop(context))),
        const SizedBox(width: 8),
        Expanded(
            child: BeeButton(
                label: l.commonOk,
                onPressed: () => Navigator.pop(
                    context,
                    clamp(DateTime(
                        selected.year, selected.month, selected.day))))),
      ]));
}

Future<Set<String>?> showRecurringTagPicker(
  BuildContext context, {
  required List<BeeTagData> tags,
  required Set<String> selected,
  Offset? anchorPoint,
}) {
  final l = AppLocalizations.of(context);
  return showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    anchorPoint:
        BeeWindowScope.resolveAnchorPoint(context, explicit: anchorPoint),
    constraints: const BoxConstraints(maxWidth: 600),
    backgroundColor: BeeCardTheme.of(context).overlay,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
    builder: (context) => LayoutBuilder(
      builder: (context, constraints) {
        final availH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : BeeWindowScope.availableHeightOf(context);
        final insetsBottom = MediaQuery.viewInsetsOf(context).bottom;
        final compact = availH - insetsBottom < 500;
        return ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: availH * (insetsBottom > 0 ? .9 : .75)),
          child: BeeSheet(
            title: l.tagSelectTitle,
            child: BeeTagPicker(
              compact: compact,
              tags: tags,
              initial: selected,
              searchLabel: l.commonSearch,
              selectionLabel: l.tagSelectHint,
              allLabel: l.tagSelectAllTags,
              clearLabel: l.v4ClearSelection,
              confirmLabel: l.commonConfirm,
              countLabel: l.searchSelectedCount,
              emptyLabel: l.tagManageEmpty,
              onConfirm: (ids) => Navigator.pop(context, ids),
            ),
          ),
        );
      },
    ),
  );
}
