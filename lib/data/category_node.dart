import 'db.dart';
import 'repositories/base_repository.dart';

/// 分类树节点
/// 用于在 UI 层组织和展示分类的层级结构
class CategoryNode {
  final Category category;
  final List<Category> children;

  CategoryNode({
    required this.category,
    this.children = const [],
  });

  bool get hasChildren => children.isNotEmpty;
  bool get isTopLevel => category.level == 1;
}

/// 分类层级构建器
/// 将扁平的分类列表转换为树形结构
class CategoryHierarchy {
  /// 构建分类树
  static List<CategoryNode> buildHierarchy(List<Category> allCategories) {
    // 分组：一级分类和二级分类
    final topLevel = <Category>[];
    final subCategories = <int, List<Category>>{}; // parentId -> children

    for (final cat in allCategories) {
      if (cat.level == 1 || cat.parentId == null) {
        topLevel.add(cat);
      } else if (cat.parentId != null) {
        subCategories.putIfAbsent(cat.parentId!, () => []).add(cat);
      }
    }

    // 按 sortOrder 排序
    topLevel.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (final children in subCategories.values) {
      children.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    // 构建节点
    return topLevel.map((cat) {
      final children = subCategories[cat.id] ?? [];
      return CategoryNode(
        category: cat,
        children: children,
      );
    }).toList();
  }

  /// 获取所有一级分类（不包含子分类）
  static List<Category> getTopLevelOnly(List<Category> allCategories) {
    return allCategories
        .where((c) => c.level == 1 || c.parentId == null)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  /// 获取指定父分类的所有子分类
  static List<Category> getSubCategoriesOf(
    List<Category> allCategories,
    int parentId,
  ) {
    return allCategories
        .where((c) => c.parentId == parentId)
        .toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  /// 一级和二级均可用于记账，保留用户的分类排序。
  static List<Category> getUsableCategories(List<Category> allCategories) {
    return [...allCategories]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  /// 根据实际写入的账本选择分类树。共享账本成员使用 Owner 的本地镜像。
  static Future<List<Category>> forLedger(
      BaseRepository repository, Ledger? ledger) async {
    if (ledger != null && ledger.isShared && ledger.myRole != 'owner') {
      final shared = await repository.getSharedSyntheticCategoriesForLedger(ledger.id);
      return getUsableCategories(shared.values.toList());
    }
    return repository.getAllCategories();
  }

  /// 获取指定类型的可用分类
  ///
  /// [kind] 分类类型：'expense' 或 'income'
  static List<Category> getUsableCategoriesByKind(
    List<Category> allCategories,
    String kind,
  ) {
    final filtered = allCategories.where((c) => c.kind == kind).toList();
    return getUsableCategories(filtered);
  }
}
