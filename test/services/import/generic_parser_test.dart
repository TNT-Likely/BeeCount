import 'dart:ui';

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/services/import/parsers/generic_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final parser = GenericBillParser();

  for (final locale in const [Locale('zh'), Locale('zh', 'TW'), Locale('en')]) {
    test('自动匹配 $locale 导出的全部账单列', () {
      final l = lookupAppLocalizations(locale);
      final columns = {
        'type': l.exportCsvHeaderType,
        'category': l.exportCsvHeaderCategory,
        'sub_category': l.exportCsvHeaderSubCategory,
        'amount': l.exportCsvHeaderAmount,
        'currency': l.exportCsvHeaderCurrency,
        'account': l.exportCsvHeaderAccount,
        'from_account': l.exportCsvHeaderFromAccount,
        'to_account': l.exportCsvHeaderToAccount,
        'note': l.exportCsvHeaderNote,
        'date': l.exportCsvHeaderTime,
        'tags': l.exportCsvHeaderTags,
        'attachments': l.exportCsvHeaderAttachments,
      };
      expect(parser.mapColumns(columns.values.toList()), {
        for (final (index, key) in columns.keys.indexed) key: index,
      });
    });
  }

  test('旧格式用 Tag 作唯一分类列时保留原映射，显式标签列优先', () {
    expect(parser.mapColumns(['Tag', 'Amount']), {'category': 0, 'amount': 1});
    expect(parser.mapColumns(['Tag', 'Tags', 'Category']),
        {'tags': 1, 'category': 2});
    expect(parser.mapColumns(['Tag', '标签']), {'category': 0, 'tags': 1});
  });

  test('收支和分类的明确列优先，微信交易类型仍可作分类', () {
    expect(parser.mapColumns(['交易时间', '交易类型', '收/支']),
        {'date': 0, 'category': 1, 'type': 2});
    expect(parser.mapColumns(['交易類型', 'Category', 'Type', 'Tag']),
        {'category': 1, 'type': 2, 'tags': 3});
    expect(parser.mapColumns(['分類', '交易類型']), {'category': 0, 'type': 1});
    expect(parser.mapColumns(['交易类型', 'Tag']), {'type': 0, 'category': 1});
  });

  test('分类列只在部分行为空时仍保留明确的分类映射', () {
    const headers = ['Tag', 'Category', 'Tags'];
    final mapping = parser.mapColumns(headers, dataRows: [
      ['差旅', ' ', '报销'],
      ['差旅', '餐饮', '午餐'],
    ]);
    expect(mapping, {'category': 1, 'tags': 2});
  });

  test('仅凭转账账户列不能把旧表的 Tag 从分类改成标签', () {
    expect(parser.mapColumns(['From Account', 'To Account', 'Tag']),
        {'from_account': 0, 'to_account': 1, 'category': 2});
    expect(parser.mapColumns(['Type', 'From Account', 'Tag']),
        {'type': 0, 'from_account': 1, 'category': 2});
    expect(parser.mapColumns(['转入账户', 'Tag', '标签']),
        {'to_account': 0, 'category': 1, 'tags': 2});
  });

  test('转账类型与实际导入一致，纯转账表的 Tag 可作标签', () {
    const headers = ['類型', '轉出帳戶', '轉入帳戶', 'TAG'];
    final mapping = parser.mapColumns(headers, dataRows: [
      ['转账', 'A', 'B', '调拨'],
      ['轉帳', 'B', 'C', '調撥'],
      [' Transfer ', 'C', 'A', 'Move'],
    ]);
    expect(mapping, {'type': 0, 'from_account': 1, 'to_account': 2, 'tags': 3});
  });

  test('转账行之后出现收支或类型不明的行时，Tag 仍是分类', () {
    const headers = ['Tag', 'Type', '转出账户'];
    final transfers = List.filled(16, ['调拨', 'transfer', 'A']);
    for (final last in [
      ['餐饮', 'expense', ''],
      ['工资', '收入', ''],
      ['交通', '', ''],
      ['交通'],
      ['未知', 'other', ''],
    ]) {
      expect(parser.mapColumns(headers, dataRows: [...transfers, last]),
          {'category': 0, 'type': 1, 'from_account': 2},
          reason: last.toString());
    }
  });
}
