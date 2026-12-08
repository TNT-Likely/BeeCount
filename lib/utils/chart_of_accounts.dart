import '../data/db.dart' as db;
import 'account_type_utils.dart';

enum AccountingClass {
  assets('1000', 'Assets'),
  liabilities('2000', 'Liabilities'),
  equity('3000', 'Equity'),
  revenue('4000', 'Revenue / Income'),
  expenses('5000', 'Expenses');

  final String rootCode;
  final String label;
  const AccountingClass(this.rootCode, this.label);
}

AccountingClass accountingClassForAccount(db.Account account) {
  final code = account.accountCode?.trim() ?? '';
  if (code.startsWith('2')) return AccountingClass.liabilities;
  if (code.startsWith('3')) return AccountingClass.equity;
  if (code.startsWith('4')) return AccountingClass.revenue;
  if (code.startsWith('5')) return AccountingClass.expenses;
  if (code.startsWith('1')) return AccountingClass.assets;
  if (account.type == 'equity') return AccountingClass.equity;
  return isLiabilityType(account.type)
      ? AccountingClass.liabilities
      : AccountingClass.assets;
}

class HierarchyTreeNode<T> {
  final T item;
  final int depth;
  final List<HierarchyTreeNode<T>> children;

  const HierarchyTreeNode({
    required this.item,
    required this.depth,
    required this.children,
  });
}

String defaultAccountRootCode(String type) {
  return isLiabilityType(type) ? '2000' : '1000';
}

int _baseBucketForAccountType(String type) {
  return switch (type) {
    'cash' => 1010,
    'bank_card' => 1100,
    'alipay' || 'wechat' => 1200,
    'other' => 1300,
    'real_estate' ||
    'vehicle' ||
    'investment' ||
    'insurance' ||
    'social_fund' =>
      1500,
    'credit_card' => 2010,
    'loan' => 2100,
    'equity' => 3010,
    _ => isLiabilityType(type) ? 2010 : 1010,
  };
}

String effectiveAccountCode(db.Account account) {
  final explicit = account.accountCode?.trim();
  if (explicit != null && explicit.isNotEmpty) return explicit;
  return _baseBucketForAccountType(account.type).toString();
}

String _nextChildCodeForParent(String parentCode, Set<String> usedCodes) {
  final trimmed = parentCode.trim();
  final parsed = int.tryParse(trimmed);
  if (parsed != null && trimmed.endsWith('0')) {
    var candidate = parsed + 1;
    while (usedCodes.contains(candidate.toString())) {
      candidate += 1;
    }
    return candidate.toString();
  }
  var suffix = 1;
  while (usedCodes.contains('$trimmed$suffix')) {
    suffix += 1;
  }
  return '$trimmed$suffix';
}

/// Computes hierarchical accounting codes for all [accounts], assigning
/// sequential 10-step codes (`1010`, `1020`, ...) to root accounts and
/// 1-step child codes (`1011`, `1012`, ...) under parents when `accountCode`
/// is null/empty.
Map<int, String> computeEffectiveAccountCodes(List<db.Account> accounts) {
  final codes = <int, String>{};
  final used = <String>{};
  for (final a in accounts) {
    final explicit = a.accountCode?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      codes[a.id] = explicit;
      used.add(explicit);
    }
  }

  final tree = buildAccountTree(accounts);
  final rootNextByClass = <AccountingClass, int>{
    AccountingClass.assets: 1010,
    AccountingClass.liabilities: 2010,
    AccountingClass.equity: 3010,
    AccountingClass.revenue: 4010,
    AccountingClass.expenses: 5010,
  };

  void visit(HierarchyTreeNode<db.Account> node, String? parentCode) {
    final acc = node.item;
    var code = codes[acc.id];
    if (code == null) {
      if (parentCode != null) {
        code = _nextChildCodeForParent(parentCode, used);
      } else {
        final cls = accountingClassForAccount(acc);
        var candidate = rootNextByClass[cls]!;
        while (used.contains(candidate.toString())) {
          candidate += 10;
        }
        code = candidate.toString();
        rootNextByClass[cls] = candidate + 10;
      }
      codes[acc.id] = code;
      used.add(code);
    }
    for (final child in node.children) {
      visit(child, code);
    }
  }

  for (final root in tree) {
    visit(root, null);
  }
  return codes;
}

String suggestAccountCode(
  List<db.Account> existing, {
  required String type,
  db.Account? parent,
  AccountingClass? accountingClass,
}) {
  final effectiveMap = computeEffectiveAccountCodes(existing);
  final usedCodes = effectiveMap.values.toSet();

  if (parent != null) {
    final parentCode =
        effectiveMap[parent.id] ?? effectiveAccountCode(parent);
    return _nextChildCodeForParent(parentCode, usedCodes);
  }

  var candidate = switch (accountingClass) {
    AccountingClass.assets => _baseBucketForAccountType(
        isLiabilityType(type) || type == 'equity' ? 'cash' : type),
    AccountingClass.liabilities =>
      _baseBucketForAccountType(isLiabilityType(type) ? type : 'credit_card'),
    AccountingClass.equity => 3010,
    AccountingClass.revenue => 4010,
    AccountingClass.expenses => 5010,
    null => _baseBucketForAccountType(type),
  };
  while (usedCodes.contains(candidate.toString())) {
    candidate += 10;
  }
  return candidate.toString();
}

List<HierarchyTreeNode<db.Account>> buildAccountTree(
    List<db.Account> accounts) {
  final byId = {for (final a in accounts) a.id: a};
  final childrenMap = <int?, List<db.Account>>{};
  for (final account in accounts) {
    final pid = account.parentId;
    final validParent = pid != null && pid != account.id && byId.containsKey(pid)
        ? pid
        : null;
    childrenMap.putIfAbsent(validParent, () => []).add(account);
  }

  int compareAccounts(db.Account a, db.Account b) {
    final explicitA = a.accountCode?.trim();
    final explicitB = b.accountCode?.trim();
    if (explicitA != null &&
        explicitA.isNotEmpty &&
        explicitB != null &&
        explicitB.isNotEmpty) {
      final codeA = int.tryParse(explicitA) ?? 999999;
      final codeB = int.tryParse(explicitB) ?? 999999;
      final codeCmp = codeA.compareTo(codeB);
      if (codeCmp != 0) return codeCmp;
    }
    final sortCmp = a.sortOrder.compareTo(b.sortOrder);
    if (sortCmp != 0) return sortCmp;
    return a.id.compareTo(b.id);
  }

  final visited = <int>{};
  List<HierarchyTreeNode<db.Account>> buildChildren(int? parentId, int depth) {
    final list = List<db.Account>.from(childrenMap[parentId] ?? const [])
      ..sort(compareAccounts);
    final nodes = <HierarchyTreeNode<db.Account>>[];
    for (final item in list) {
      if (!visited.add(item.id)) continue;
      nodes.add(HierarchyTreeNode<db.Account>(
        item: item,
        depth: depth,
        children: buildChildren(item.id, depth + 1),
      ));
    }
    return nodes;
  }

  return buildChildren(null, 0);
}

String effectiveCategoryCode(db.Category category) {
  final explicit = category.categoryCode?.trim();
  if (explicit != null && explicit.isNotEmpty) return explicit;
  return category.kind == 'income' ? '4010' : '5010';
}

/// Computes hierarchical accounting codes for all [categories] of a kind,
/// assigning `4010`, `4020`, ... (income) or `5010`, `5020`, ... (expense) to
/// level-1 categories, and `4011`, `4012`, ... / `5011`, `5012`, ... to children.
Map<int, String> computeEffectiveCategoryCodes(
    List<db.Category> categories) {
  final codes = <int, String>{};
  final usedByKind = <String, Set<String>>{'income': {}, 'expense': {}};
  for (final c in categories) {
    final explicit = c.categoryCode?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      codes[c.id] = explicit;
      usedByKind.putIfAbsent(c.kind, () => {}).add(explicit);
    }
  }

  final nextRootByKind = <String, int>{'income': 4010, 'expense': 5010};
  for (final kind in ['income', 'expense']) {
    final kindCats = categories.where((c) => c.kind == kind).toList();
    final tree = buildCategoryTree(kindCats);
    final used = usedByKind[kind]!;

    void visit(HierarchyTreeNode<db.Category> node, String? parentCode) {
      final cat = node.item;
      var code = codes[cat.id];
      if (code == null) {
        if (parentCode != null) {
          code = _nextChildCodeForParent(parentCode, used);
        } else {
          var candidate = nextRootByKind[kind] ?? 5010;
          while (used.contains(candidate.toString())) {
            candidate += 10;
          }
          code = candidate.toString();
          nextRootByKind[kind] = candidate + 10;
        }
        codes[cat.id] = code;
        used.add(code);
      }
      for (final child in node.children) {
        visit(child, code);
      }
    }

    for (final root in tree) {
      visit(root, null);
    }
  }
  return codes;
}

String suggestCategoryCode(
  List<db.Category> existing, {
  required String kind,
  db.Category? parent,
}) {
  final kindCats = existing.where((c) => c.kind == kind).toList();
  final effectiveMap = computeEffectiveCategoryCodes(kindCats);
  final usedCodes = effectiveMap.values.toSet();

  if (parent != null) {
    final parentCode =
        effectiveMap[parent.id] ?? effectiveCategoryCode(parent);
    return _nextChildCodeForParent(parentCode, usedCodes);
  }

  var candidate = kind == 'income' ? 4010 : 5010;
  while (usedCodes.contains(candidate.toString())) {
    candidate += 10;
  }
  return candidate.toString();
}

List<HierarchyTreeNode<db.Category>> buildCategoryTree(
    List<db.Category> categories) {
  final byId = {for (final c in categories) c.id: c};
  final childrenMap = <int?, List<db.Category>>{};
  for (final cat in categories) {
    final pid = cat.parentId;
    final validParent =
        pid != null && pid != cat.id && byId.containsKey(pid) ? pid : null;
    childrenMap.putIfAbsent(validParent, () => []).add(cat);
  }

  int compareCategories(db.Category a, db.Category b) {
    final explicitA = a.categoryCode?.trim();
    final explicitB = b.categoryCode?.trim();
    if (explicitA != null &&
        explicitA.isNotEmpty &&
        explicitB != null &&
        explicitB.isNotEmpty) {
      final codeA = int.tryParse(explicitA) ?? 999999;
      final codeB = int.tryParse(explicitB) ?? 999999;
      final codeCmp = codeA.compareTo(codeB);
      if (codeCmp != 0) return codeCmp;
    }
    final sortCmp = a.sortOrder.compareTo(b.sortOrder);
    if (sortCmp != 0) return sortCmp;
    return a.id.compareTo(b.id);
  }

  final visited = <int>{};
  List<HierarchyTreeNode<db.Category>> buildChildren(int? parentId, int depth) {
    final list = List<db.Category>.from(childrenMap[parentId] ?? const [])
      ..sort(compareCategories);
    final nodes = <HierarchyTreeNode<db.Category>>[];
    for (final item in list) {
      if (!visited.add(item.id)) continue;
      nodes.add(HierarchyTreeNode<db.Category>(
        item: item,
        depth: depth,
        children: buildChildren(item.id, depth + 1),
      ));
    }
    return nodes;
  }

  return buildChildren(null, 0);
}
