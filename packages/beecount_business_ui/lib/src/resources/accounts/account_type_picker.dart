import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';

/// The app supplies localized labels, brand icons and edit restrictions.
class BeeAccountTypeGroup {
  const BeeAccountTypeGroup(
      {required this.id, required this.label, required this.choices});
  final String id, label;
  final List<BeeIconChoice<String>> choices;
}

/// Browsing a different group does not change the selected account type.
class BeeAccountTypePicker extends StatefulWidget {
  const BeeAccountTypePicker(
      {super.key,
      required this.groups,
      required this.group,
      required this.value,
      required this.onGroupChanged,
      required this.onChanged,
      this.hint});

  final List<BeeAccountTypeGroup> groups;
  final String group, value;
  final ValueChanged<String> onGroupChanged, onChanged;

  /// Optional helper hint rendered under the grid (e.g., edit-mode type
  /// switching rules).
  final String? hint;

  @override
  State<BeeAccountTypePicker> createState() => _BeeAccountTypePickerState();
}

class _BeeAccountTypePickerState extends State<BeeAccountTypePicker> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealActiveGroup());
  }

  @override
  void didUpdateWidget(covariant BeeAccountTypePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group != widget.group) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealActiveGroup());
    }
  }

  void _revealActiveGroup() {
    if (!mounted || !_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (max <= 0 || widget.groups.length <= 1) return;
    final index = widget.groups.indexWhere((g) => g.id == widget.group);
    if (index < 0) return;
    final target = (max * index / (widget.groups.length - 1)).clamp(0.0, max);
    if ((_scrollController.offset - target).abs() > 1) {
      _scrollController.jumpTo(target);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.groups.singleWhere((item) => item.id == widget.group);
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BeeSegmented<String>(
              scrollController: _scrollController,
              items: widget.groups
                  .map((item) => BeeSegment<String>(item.id, item.label))
                  .toList(),
              value: widget.group,
              onChanged: widget.onGroupChanged),
          const SizedBox(height: 12),
          LayoutBuilder(
              builder: (context, bounds) => BeeIconChoiceGrid<String>(
                  items: active.choices,
                  value: widget.value,
                  columns: bounds.maxWidth < 300 ? 3 : 4,
                  onChanged: widget.onChanged)),
          if (widget.hint?.isNotEmpty == true) ...[
            const SizedBox(height: 8),
            Text(
              widget.hint!,
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ]);
  }
}
