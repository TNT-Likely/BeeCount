part of '../../tag_manage_page.dart';

String _sheetName(String name) {
  final chars = name.characters;
  return chars.length <= 20 ? name : '${chars.take(20)}…';
}

Future<T?> _librarySheet<T>(
  BuildContext context,
  String title,
  List<BeeMenuAction<T>> actions, {
  T? selected,
  Map<T, String>? hints,
  Widget? header,
}) =>
    showBeeSheet<T>(context, title: title, child: Builder(builder: (sheet) {
      return ListView(shrinkWrap: true, children: [
        if (header != null) header,
        for (final action in actions)
          BeeMenuRow(
            leading: action.icon,
            title: action.label,
            subtitle: hints?[action.value],
            selected: selected == action.value,
            trailing: hints?.containsKey(action.value) == true &&
                    selected != action.value
                ? const SizedBox.shrink()
                : null,
            danger: action.danger,
            divider: action != actions.last,
            onTap: () => Navigator.pop(sheet, action.value),
          ),
      ]);
    }));

Widget _tagDot(BuildContext context, Tag tag) => Center(
    child: Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tagDetailColor(
                tag.color, Theme.of(context).colorScheme.primary))));

class _TagSelectionRow extends StatelessWidget {
  const _TagSelectionRow(this.tag,
      {required this.selected, required this.onTap});

  final Tag tag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BeeMenuRow(
      title: tag.name,
      leading: _tagDot(context, tag),
      selected: selected,
      trailing: BeeLineIcon(selected ? 'CircleCheck' : 'Circle',
          size: 20,
          color: selected
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).colorScheme.outline),
      onTap: onTap);
}

Future<bool?> _selectUnused(
    BuildContext context, List<Tag> candidates, Set<Tag> selected) {
  final l = AppLocalizations.of(context);
  return showBeeSheet<bool>(context,
      title: l.tagClearUnusedTitle,
      child: StatefulBuilder(
          builder: (sheet, update) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Flexible(
                        child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: candidates.length,
                            itemBuilder: (_, index) {
                              final tag = candidates[index];
                              return _TagSelectionRow(tag,
                                  selected: selected.contains(tag),
                                  onTap: () => update(() {
                                        if (!selected.remove(tag)) {
                                          selected.add(tag);
                                        }
                                      }));
                            })),
                    const SizedBox(height: 12),
                    BeeButton(
                        label: l.tagPreview,
                        onPressed: selected.isEmpty
                            ? null
                            : () => Navigator.pop(sheet, true))
                  ])));
}

class _LibrarySortButton extends StatelessWidget {
  const _LibrarySortButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    const icon = BeeLineIcon('ArrowUpDown', size: 16);
    final width = MediaQuery.sizeOf(context).width;
    final text = TextPainter(
        text: TextSpan(
            text: label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(fontSize: 13, fontWeight: FontWeight.w500)),
        locale: Localizations.maybeLocaleOf(context),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context))
      ..layout();
    final fits = text.width + 56 <= width * .39;
    text.dispose();
    return fits
        ? BeeButton(
            label: label,
            icon: icon,
            kind: BeeButtonKind.quiet,
            onPressed: onPressed)
        : BeeIconButton(
            label: '${AppLocalizations.of(context).tagSortTitle} · $label',
            icon: icon,
            onPressed: onPressed);
  }
}
