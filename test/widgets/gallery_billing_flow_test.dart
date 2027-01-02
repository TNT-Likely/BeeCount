import 'dart:async';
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
  final recognition = Completer<void>();
  final saving = Completer<void>();
  final retry = Completer<void>();
  final calls = <String>[];
  int nextId = 0;
  @override
  Future<List<BillInfo>> extractImageBills(
      {required File image,
      required int ledgerId,
      String billGuard = ''}) async {
    final firstTry = !calls.contains(image.path);
    calls.add(image.path);
    await (firstTry ? recognition : retry).future;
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
      Future<int> Function(Future<int> Function() insert)? commitTransaction,
      bool requestCategoryChoice = false,
      String? sourceText}) async {
    await saving.future;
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
                            ledgerName: 'Test'),
                        child: const Text('Start')))))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('相册多选记账 · Test'), findsOneWidget);
    expect(find.text('正在识别账单'), findsOneWidget);
    expect(find.textContaining('已选 2 张图片'), findsOneWidget);
    books.recognition.complete();
    await tester.pump();
    expect(find.text('正在记账'), findsOneWidget);
    books.saving.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('共保存 2 笔'), findsOneWidget);
    expect(find.textContaining('第 2 张'), findsWidgets);
    await tester.tap(find.text('重试第 2 张'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('正在重新识别'), findsOneWidget);
    books.retry.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('共保存 3 笔'), findsOneWidget);
    expect(books.calls, ['A', 'B', 'B']);
    expect(attachments.links, {1: 'A', 2: 'A', 3: 'B'});
    expect(find.text('重试第 2 张'), findsNothing);
    expect(find.text('记账完成'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
