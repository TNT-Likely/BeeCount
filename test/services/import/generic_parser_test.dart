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

  test('转账表可以没有分类列，Tag 应识别为标签', () {
    expect(parser.mapColumns(['From Account', 'To Account', 'Tag']),
        {'from_account': 0, 'to_account': 1, 'tags': 2});
  });
}
