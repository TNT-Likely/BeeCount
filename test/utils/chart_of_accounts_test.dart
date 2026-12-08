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
    test('suggests 1010-series for assets and 2010-series for liabilities', () {
      final existing = [
        _acc(id: 1, name: 'Cash', type: 'cash', code: '1010'),
        _acc(id: 2, name: 'Card', type: 'credit_card', code: '2010'),
      ];
      expect(suggestAccountCode(existing, type: 'cash'), '1020');
      expect(suggestAccountCode(existing, type: 'credit_card'), '2020');
      expect(
        suggestAccountCode(existing, type: 'cash', parent: existing.first),
        '1020',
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

    test('suggests 4010-series for income and 5010-series for expense', () {
      final existing = [
        _cat(id: 1, name: 'Salary', kind: 'income', code: '4010'),
        _cat(id: 2, name: 'Food', kind: 'expense', code: '5010'),
      ];
      expect(suggestCategoryCode(existing, kind: 'income'), '4110');
      expect(suggestCategoryCode(existing, kind: 'expense'), '5110');
      expect(
        suggestCategoryCode(existing, kind: 'expense', parent: existing[1]),
        '5020',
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
