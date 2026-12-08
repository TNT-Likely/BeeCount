import 'package:beecount/data/db.dart';
import 'package:beecount/utils/chart_of_accounts.dart';
import 'package:flutter_test/flutter_test.dart';

Account _acc({
  required int id,
  required String name,
  String type = 'cash',
  String? code,
  int? parentId,
  int level = 1,
}) {
  return Account(
    id: id,
    ledgerId: 1,
    name: name,
    type: type,
    currency: 'USD',
    initialBalance: 0,
    createdAt: null,
    updatedAt: null,
    sortOrder: id,
    creditLimit: null,
    billingDay: null,
    paymentDueDay: null,
    bankName: null,
    cardLastFour: null,
    note: null,
    syncId: null,
    hidden: false,
    accountCode: code,
    parentId: parentId,
    level: level,
  );
}

Category _cat({
  required int id,
  required String name,
  String kind = 'expense',
  String? code,
  int? parentId,
  int level = 1,
}) {
  return Category(
    id: id,
    name: name,
    kind: kind,
    icon: null,
    sortOrder: id,
    parentId: parentId,
    level: level,
    iconType: 'material',
    customIconPath: null,
    communityIconId: null,
    syncId: null,
    categoryCode: code,
  );
}

void main() {
  group('Chart of Accounts helpers', () {
    test('suggests 1010-series for assets and 1011 for child accounts', () {
      final existing = [
        _acc(id: 1, name: 'Cash', type: 'cash', code: '1010'),
        _acc(id: 2, name: 'Card', type: 'credit_card', code: '2010'),
      ];
      expect(suggestAccountCode(existing, type: 'cash'), '1020');
      expect(suggestAccountCode(existing, type: 'credit_card'), '2020');
      expect(
        suggestAccountCode(existing, type: 'cash', parent: existing.first),
        '1011',
      );
    });

    test('builds cycle-safe account tree ordered by accountCode', () {
      final accounts = [
        _acc(id: 1, name: 'Cash', type: 'cash', code: '1000'),
        _acc(
          id: 2,
          name: 'Petty Cash',
          type: 'cash',
          code: '1010',
          parentId: 1,
          level: 2,
        ),
        _acc(id: 3, name: 'Credit Card', type: 'credit_card', code: '2000'),
      ];
      final tree = buildAccountTree(accounts);
      expect(tree.length, 2);
      expect(tree[0].item.name, 'Cash');
      expect(tree[0].children.single.item.name, 'Petty Cash');
      expect(tree[1].item.name, 'Credit Card');
    });

    test('suggests 4010-series for income, 4011 for child under 4010', () {
      final existing = [
        _cat(id: 1, name: 'Salary', kind: 'income'),
        _cat(id: 2, name: 'Base Salary', kind: 'income', parentId: 1, level: 2),
        _cat(id: 3, name: 'Food', kind: 'expense'),
      ];
      final computed = computeEffectiveCategoryCodes(existing);
      expect(computed[1], '4010');
      expect(computed[2], '4011');
      expect(computed[3], '5010');
      expect(suggestCategoryCode(existing, kind: 'income'), '4020');
      expect(suggestCategoryCode(existing, kind: 'expense'), '5020');
      expect(
        suggestCategoryCode(existing, kind: 'income', parent: existing[0]),
        '4012',
      );
    });

    test('supports deep 5-level numbering (4010 -> 4011 -> 40111 -> 401111)', () {
      final cats = [
        _cat(id: 1, name: 'Salary', kind: 'income'),
        _cat(id: 2, name: 'Base Salary', kind: 'income', parentId: 1, level: 2),
        _cat(id: 3, name: 'Q1 Base', kind: 'income', parentId: 2, level: 3),
        _cat(id: 4, name: 'Jan Base', kind: 'income', parentId: 3, level: 4),
      ];
      final computed = computeEffectiveCategoryCodes(cats);
      expect(computed[1], '4010');
      expect(computed[2], '4011');
      expect(computed[3], '40111');
      expect(computed[4], '401111');
      expect(
        suggestCategoryCode(cats, kind: 'income', parent: cats[3]),
        '4011111',
      );
    });

    test('builds category tree with parent-child nesting', () {
      final cats = [
        _cat(id: 1, name: 'Food', kind: 'expense', code: '5000'),
        _cat(
          id: 2,
          name: 'Coffee',
          kind: 'expense',
          code: '5010',
          parentId: 1,
          level: 2,
        ),
      ];
      final tree = buildCategoryTree(cats);
      expect(tree.length, 1);
      expect(tree.single.item.name, 'Food');
      expect(tree.single.children.single.item.name, 'Coffee');
    });
  });
}
