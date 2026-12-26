import 'dart:convert';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/report/annual/annual_story_page.dart';
import 'package:beecount/pages/report/annual/bindings/annual_story_data.dart';
import 'package:beecount/pages/report/annual_report_page.dart';
import 'package:beecount/providers.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late int ledgerId;
  final after = DateTime(2025, 3);
  setUp(() async {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    final repo = LocalRepository(db);
    ledgerId = await repo.createLedger(name: 'PRIVATE_LEDGER', currency: 'CNY');
    await repo.updateLedger(id: ledgerId, monthStartDay: 10);
  });
  tearDown(() => db.close());

  TransactionsCompanion entry(DateTime date,
          {int? ledger,
          String type = 'expense',
          bool excluded = false,
          double amount = 1.05,
          int? cat,
          String? code,
          double? native,
          String? shared}) =>
      TransactionsCompanion.insert(
          ledgerId: ledger ?? ledgerId,
          type: type,
          amount: amount,
          happenedAt: Value(date),
          note: const Value('PRIVATE_NOTE'),
          categoryId: Value(cat),
          excludeFromStats: Value(excluded),
          currencyCode: Value(code),
          nativeAmount: Value(native),
          categorySyncIdOverride: Value(shared));
  Future<Map<String, Object?>?> read({DateTime? now}) =>
      loadAnnualStory(db, ledgerId, 2024, now: now ?? after);

  test('matches the Cloud boundary fixture and keeps user fields out of HTML',
      () async {
    final repo = LocalRepository(db);
    final other = await repo.createLedger(name: 'Other', currency: 'USD');
    final top = await db
        .into(db.categories)
        .insert(CategoriesCompanion.insert(name: '餐饮', kind: 'expense'));
    final sub = await db.into(db.categories).insert(CategoriesCompanion.insert(
        name: 'PRIVATE_CHILD',
        kind: 'expense',
        level: const Value(2),
        parentId: Value(top)));
    await db.batch((b) => b.insertAll(db.transactions, [
          entry(DateTime(2023, 1, 10), type: 'income'),
          entry(DateTime(2024, 1, 10), cat: sub),
          entry(DateTime(2024, 2, 29), excluded: true),
          entry(DateTime(2024, 6, 10), type: 'transfer'),
          entry(DateTime(2024, 6, 10), ledger: other),
          entry(DateTime(2025, 1, 9, 23, 59, 59), type: 'income'),
          entry(DateTime(2025, 1, 10)),
        ]));
    final data = (await read())!;
    expect(data['entries'], 2);
    expect(data['active'], 2);
    expect(data['start'], '2024-01-10');
    expect(data['through'], '2025-01-09');
    expect(data['days'], hasLength(366));
    expect((data['days'] as List).last, 1);
    expect(data['previous'], ['105', '0']);
    expect(data['totals'], ['105', '105']);
    expect((data['hours'] as List).first, 1);
    expect(data['categories'], [
      {'name': '餐饮', 'count': 1, 'minor': '105'}
    ]);
    expect(jsonEncode(data), isNot(contains('PRIVATE_')));
    final bytes =
        (await rootBundle.load(annualStoryAsset)).buffer.asUint8List();
    expect(sha256.convert(bytes).toString(),
        '89472c7f141d35c87525fdfb6a86bca059a0ee4ba035379222bdcfe245313032');
    data['categories'] = [
      {'name': '</script><img src=x>', 'count': 1, 'minor': '105'}
    ];
    final html = annualStoryDocument(utf8.decode(bytes), data);
    expect(html, contains("connect-src 'none'"));
    expect(html, isNot(contains('</script><img src=x>')));
    expect(html, isNot(contains(RegExp('@(YEAR|DATA|LABEL)@'))));
    final encoded = RegExp('id="story">([^<]+)').firstMatch(html)![1]!;
    expect(jsonDecode(utf8.decode(base64Decode(encoded))), data);
    expect(await db.select(db.transactions).get(), hasLength(7));
  });

  test('keeps all rows at a repeated timestamp across page boundaries',
      () async {
    await db.batch((b) => b.insertAll(
        db.transactions,
        List.generate(
            10001, (_) => entry(DateTime(2024, 2, 29), amount: .03))));
    final data = (await read())!;
    expect(data['entries'], 10001);
    expect(data['active'], 1);
    expect(data['totals'], ['0', '30003']);
    await db
        .into(db.transactions)
        .insert(entry(DateTime(2024, 2, 29), code: 'USD'));
    final partial = (await read())!;
    expect(partial['missing'], 1);
    expect(partial['entries'], 10002);
    expect(partial['totals'], isNull);
    expect(partial['months'], isNull);
    expect(partial['categories'], isEmpty);
  });

  test(
      'honors the local cutoff, matching previous period, shared categories and native rounding',
      () async {
    expect(await read(), isNull);
    final time = DateTime(2024, 2, 29, 12);
    await (db.update(db.ledgers)..where((l) => l.id.equals(ledgerId)))
        .write(const LedgersCompanion(syncId: Value('shared')));
    await db.into(db.sharedLedgerCategories).insert(
        SharedLedgerCategoriesCompanion.insert(
            ledgerSyncId: 'shared',
            syncId: 'child',
            name: 'Child',
            kind: 'expense',
            updatedAt: time,
            parentName: const Value('Food')));
    await db.batch((b) => b.insertAll(db.transactions, [
          entry(time, code: 'USD', native: 10.015, shared: 'child'),
          entry(time.add(const Duration(seconds: 1))),
          entry(DateTime(2023, 2, 28, 12)),
          entry(DateTime(2023, 2, 28, 12, 0, 1)),
        ]));
    final result =
        (await read(now: time.add(const Duration(milliseconds: 500))))!;
    expect(result['totals'], ['0', '1002']);
    expect(result['categories'], [
      {'name': 'Food', 'count': 1, 'minor': '1002'}
    ]);
    expect(result['previous'], ['0', '105']);
    expect(result['monthCount'], 2);
    expect(result['fullYear'], false);
    expect(result['through'], '2024-02-29');
  });

  test('rejects arbitrary WebView messages and malformed poster data', () {
    for (final value in [
      'ready',
      'https://example.org',
      'file:///tmp/test',
      'data:image/png;base64,!!!',
      'data:image/png;base64,AAAA'
    ]) {
      expect(annualStoryPoster(value), isNull);
    }
    expect(() => annualStoryDocument('fake', {'source': 'web'}),
        throwsFormatException);
  });

  for (final locale in [
    const Locale('zh'),
    const Locale('zh', 'TW'),
    const Locale('en')
  ]) {
    testWidgets(
        'small-screen picker opens an empty year and returns in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(ProviderScope(
          overrides: [
            databaseProvider.overrideWithValue(db),
            currentLedgerIdProvider.overrideWith((ref) => ledgerId),
            annualReportDataProvider(2024).overrideWith((ref) async => null)
          ],
          child: MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AnnualReportPage(initialYear: 2024))));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('annual-story')));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(AnnualStoryPage));
      final strings = AppLocalizations.of(context);
      expect(find.text(strings.annualStoryTitle), findsOneWidget);
      expect(find.text(strings.annualReportNoData(2024)), findsOneWidget);
      await tester.tap(find.byTooltip(strings.commonClose));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('annual-year')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
