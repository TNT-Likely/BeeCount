import 'db.dart' show Category;
import 'repositories/base_repository.dart';

typedef CategoryRollup = ({
  int? id,
  String name,
  String? icon,
  Category? category,
  double total,
  double directTotal,
  List<({int id, Category? category, String name, double total})> subCategories,
});

extension CategoryRollupRepository on BaseRepository {
  Future<List<CategoryRollup>> categoryRollups({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) async {
    final (totals, local, shared) = await (
      totalsByCategoryWithHierarchy(
          ledgerId: ledgerId, type: type, start: start, end: end),
      getAllCategories(),
      getSharedSyntheticCategoriesForLedger(ledgerId),
    ).wait;
    final categories = {
      for (final category in local) category.id: category,
      ...shared,
    };
    final groups = <int?,
        ({
      String name,
      String? icon,
      double total,
      double directTotal,
      List<({int id, Category? category, String name, double total})> children,
    })>{};
    for (final item in totals) {
      final candidate = item.level == 2 ? categories[item.parentId] : null;
      final parent =
          candidate?.level == 1 && candidate?.kind == type ? candidate : null;
      final id = parent?.id ?? item.id;
      final group = groups[id] ??
          (
            name: parent?.name ?? item.name,
            icon: parent == null ? item.icon : parent.icon,
            total: 0.0,
            directTotal: 0.0,
            children: <({
              int id,
              Category? category,
              String name,
              double total
            })>[],
          );
      final isChild = parent != null && item.id != null;
      if (isChild) {
        group.children.add((
          id: item.id!,
          category: categories[item.id],
          name: item.name,
          total: item.total,
        ));
      }
      groups[id] = (
        name: group.name,
        icon: group.icon,
        total: group.total + item.total,
        directTotal: group.directTotal + (isChild ? 0 : item.total),
        children: group.children,
      );
    }
    return groups.entries.map((entry) {
      final group = entry.value;
      return (
        id: entry.key,
        name: group.name,
        icon: group.icon,
        category: categories[entry.key],
        total: group.total,
        directTotal: group.directTotal,
        subCategories: group.children
          ..sort((a, b) => b.total.compareTo(a.total)),
      );
    }).toList()
      ..sort((a, b) => b.total.compareTo(a.total));
  }

  Future<List<({int? id, String name, String? icon, double total})>>
      totalsByTopCategory({
    required int ledgerId,
    required String type,
    required DateTime start,
    required DateTime end,
  }) async {
    final totals = await categoryRollups(
        ledgerId: ledgerId, type: type, start: start, end: end);
    return totals
        .map((c) => (id: c.id, name: c.name, icon: c.icon, total: c.total))
        .toList();
  }
}
