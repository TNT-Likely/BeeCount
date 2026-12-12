import 'dart:io';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/billing_image_service.dart';
import 'package:beecount/services/ai/bookkeeping_result.dart';
import 'package:beecount/services/attachment_service.dart';
import 'package:beecount/utils/gallery_billing_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Sync extends Mock implements SyncService {}

class _Row extends Fake implements TransactionAttachment {}

class _Attachments extends Fake implements AttachmentService {
  final links = <int, String>{};
  @override
  Future<TransactionAttachment?> saveAttachment(
      {required int transactionId,
      required File sourceFile,
      required int index,
      bool urgent = false}) async {
    links[transactionId] = sourceFile.path;
    return _Row();
  }
}

class _Books extends Fake implements AiBookkeeper {
  final calls = <String>[];
  int nextId = 0;
  @override
  Future<List<BillInfo>> extractImageBills(
      {required File image,
      required int ledgerId,
      String billGuard = ''}) async {
    final firstTry = !calls.contains(image.path);
    calls.add(image.path);
    if (image.path == 'B' && firstTry) throw StateError('offline');
    return List.generate(
        image.path == 'A' ? 2 : 1, (_) => BillInfo(amount: -1));
  }

  @override
  Future<BookkeepingResult> persistBills(
      {required List<BillInfo> bills,
      required int ledgerId,
      required List<String> billingTypes,
      AppLocalizations? l10n,
      Future<void> Function(int, int)? onSaved,
      void Function()? onSaving,
      Future<int?> Function(Future<int?> Function())? atomicBill,
      bool requestCategoryChoice = false,
      String? sourceText}) async {
    final ids = <int>[];
    for (var i = 0; i < bills.length; i++) {
      ids.add(++nextId);
      await onSaved?.call(nextId, i);
    }
    return BookkeepingResult(transactionIds: ids, savedBills: bills);
  }
}

void main() {
  testWidgets('retry only unwritten image; all bills keep their own source',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final books = _Books(), attachments = _Attachments();
    await tester.pumpWidget(ProviderScope(
        overrides: [
          aiBookkeeperProvider.overrideWithValue(books),
          attachmentServiceProvider.overrideWith((_) => attachments),
          syncServiceProvider.overrideWithValue(_Sync())
        ],
        child: MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Consumer(
                builder: (context, ref, _) => Scaffold(
                    body: TextButton(
                        onPressed: () => runGalleryBillingFlow(context, ref,
                            files: [File('A'), File('B')],
                            service: BillingImageService(),
                            keepOriginal: false,
                            ledgerId: 7,
                            ledgerName: 'Test',
                            concurrency: 2),
                        child: const Text('Start')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.textContaining('共保存 2 笔'), findsOneWidget);
    await tester.tap(find.text('重试识别失败的图片'));
    await tester.pumpAndSettle();
    expect(find.textContaining('共保存 3 笔'), findsOneWidget);
    expect(books.calls, ['A', 'B', 'B']);
    expect(attachments.links, {1: 'A', 2: 'A', 3: 'B'});
    expect(find.text('重试识别失败的图片'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
