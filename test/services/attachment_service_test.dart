import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/ai_chat_providers.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/bookkeeping_result.dart';
import 'package:beecount/services/ai/task_center/ai_task_media_store.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount/services/attachment_service.dart';
import 'package:beecount/services/automation/auto_billing_service.dart';

class _MockImagePicker extends Mock implements ImagePicker {}

class _MockBookkeeper extends Mock implements AiBookkeeper {}

class _Compressor extends UnsupportedFlutterImageCompress {
  final Uint8List output;
  final calls = <({int width, int height, int quality})>[];

  _Compressor(this.output);

  @override
  Future<XFile?> compressAndGetFile(
    String path,
    String targetPath, {
    int minWidth = 1920,
    int minHeight = 1080,
    int inSampleSize = 1,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    CompressFormat format = CompressFormat.jpeg,
    bool keepExif = false,
    int numberOfRetries = 5,
  }) async {
    calls.add((width: minWidth, height: minHeight, quality: quality));
    await File(targetPath).writeAsBytes(output);
    return XFile(targetPath);
  }
}

class _TestAttachmentService extends AttachmentService {
  final Directory directory;

  _TestAttachmentService(super.ref, this.directory, ImagePicker picker)
      : super(picker: picker);

  @override
  Future<Directory> getAttachmentDirectory() async =>
      Directory('${directory.path}/attachments')..createSync();

  @override
  Future<Directory> getThumbnailDirectory() async =>
      Directory('${directory.path}/thumbs')..createSync();
}

Future<Uint8List> png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawPaint(ui.Paint()..color = const ui.Color(0xFF123456));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  registerFallbackValue(ImageSource.camera);
  registerFallbackValue(File('/unused-image'));

  late Directory directory;
  late BeeDatabase db;
  late ProviderContainer container;
  late _MockImagePicker picker;
  late _Compressor compressor;
  late FlutterImageCompressPlatform previousCompressor;
  late File source;
  late Uint8List originalBytes;
  late Uint8List compressedBytes;
  late int transactionId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('beecount-attachments-');
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')",
    );
    transactionId = await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            ledgerId: 1,
            type: 'expense',
            amount: 100,
            happenedAt: Value(DateTime(2026, 1, 1)),
          ),
        );
    originalBytes = await png(100, 5000);
    compressedBytes = await png(20, 200);
    source = await File('${directory.path}/long-receipt.png')
        .writeAsBytes(originalBytes);
    picker = _MockImagePicker();
    when(() => picker.pickMultiImage(
          maxWidth: any(named: 'maxWidth'),
          maxHeight: any(named: 'maxHeight'),
          imageQuality: any(named: 'imageQuality'),
          limit: any(named: 'limit'),
        )).thenAnswer((_) async => [XFile(source.path)]);
    when(() => picker.pickImage(
          source: any(named: 'source'),
          maxWidth: any(named: 'maxWidth'),
          maxHeight: any(named: 'maxHeight'),
          imageQuality: any(named: 'imageQuality'),
        )).thenAnswer((_) async => XFile(source.path));
    compressor = _Compressor(compressedBytes);
    previousCompressor = FlutterImageCompressPlatform.instance;
    FlutterImageCompressPlatform.instance = compressor;
    container = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(LocalRepository(db)),
      attachmentServiceProvider.overrideWith(
        (ref) => _TestAttachmentService(ref, directory, picker),
      ),
    ]);
  });

  tearDown(() async {
    container.dispose();
    FlutterImageCompressPlatform.instance = previousCompressor;
    await db.close();
    await directory.delete(recursive: true);
  });

  Future<void> keepOriginal(bool enabled) async {
    await container.read(attachmentKeepOriginalProvider.future);
    await container
        .read(attachmentKeepOriginalProvider.notifier)
        .setEnabled(enabled);
  }

  test('删除交易后外层事务回滚保留原图和缩略图，提交后再清理', () async {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final repo = container.read(repositoryProvider);
    final saved =
        await container.read(attachmentServiceProvider).saveAttachment(
              transactionId: transactionId,
              sourceFile: source,
              index: 0,
              urgent: true,
            );
    final original = File('${directory.path}/attachments/${saved!.fileName}');
    final thumbs =
        await Directory('${directory.path}/attachment_thumbs').create();
    final thumb = await File(
            '${thumbs.path}/${saved.fileName.split('.').first}_thumb.jpg')
        .writeAsBytes(compressedBytes);
    await expectLater(db.transaction(() async {
      await repo.deleteTransaction(transactionId);
      throw StateError('模拟批量删除失败');
    }), throwsStateError);
    expect(await repo.getTransactionById(transactionId), isNotNull);
    expect(await repo.getAttachmentsByTransaction(transactionId), hasLength(1));
    expect(await original.exists(), isTrue);
    expect(await thumb.exists(), isTrue);
    // 另一笔引用同一张图时，即使成功提交也必须保留文件。
    final other = await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
              ledgerId: 1, type: 'expense', amount: 20),
        );
    final shared =
        await container.read(attachmentServiceProvider).saveAttachment(
              transactionId: other,
              sourceFile: source,
              index: 0,
              urgent: true,
            );
    expect(shared!.fileName, saved.fileName);
    await repo.deleteTransaction(other);
    expect(await original.exists(), isTrue);
    expect(await thumb.exists(), isTrue);
    await repo.deleteTransaction(transactionId);
    expect(await original.exists(), isFalse);
    expect(await thumb.exists(), isFalse);
  });

  test('附件容量为零时不打开系统相册', () async {
    final service = container.read(attachmentServiceProvider);
    expect(await service.pickFromGallery(maxCount: 0), isEmpty);
    expect(await service.pickFromGallery(maxCount: -1), isEmpty);
    verifyZeroInteractions(picker);
  });

  test('仅余一张时使用系统单选，取消保持空结果', () async {
    final service = container.read(attachmentServiceProvider);
    expect(await service.pickFromGallery(maxCount: 1), hasLength(1));
    verify(() => picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 80)).called(1);
    when(() => picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: any(named: 'maxWidth'),
            maxHeight: any(named: 'maxHeight'),
            imageQuality: any(named: 'imageQuality')))
        .thenAnswer((_) async => null);
    expect(await service.pickFromGallery(maxCount: 1), isEmpty);
  });

  test('相册收到剩余容量，忽略限制的平台结果不会超过容量', () async {
    when(() => picker.pickMultiImage(
            maxWidth: any(named: 'maxWidth'),
            maxHeight: any(named: 'maxHeight'),
            imageQuality: any(named: 'imageQuality'),
            limit: 2))
        .thenAnswer((_) async => List.generate(5, (_) => XFile(source.path)));
    final service = container.read(attachmentServiceProvider);
    expect(await service.pickFromGallery(maxCount: 2), hasLength(2));
    verify(() => picker.pickMultiImage(
        maxWidth: 1920, maxHeight: 1920, imageQuality: 80, limit: 2)).called(1);
    await service.pickFromGallery(maxCount: 100);
    verify(() => picker.pickMultiImage(
        maxWidth: 1920, maxHeight: 1920, imageQuality: 80, limit: 9)).called(1);
  });

  test('default compression is retained for gallery, camera and saved files',
      () async {
    final service = container.read(attachmentServiceProvider);
    await service.pickFromGallery();
    await service.takePhoto();
    verify(() => picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 80,
          limit: 9,
        )).called(1);
    verify(() => picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 80,
        )).called(1);

    final saved = await service.saveAttachment(
      transactionId: transactionId,
      sourceFile: source,
      index: 0,
    );
    expect(saved, isNotNull);
    expect(compressor.calls, [(width: 1920, height: 1920, quality: 80)]);
    expect(saved!.width, 20);
    expect(saved.height, 200);
    final file = File(await service.getAttachmentPath(saved.fileName));
    expect(await file.readAsBytes(), compressedBytes);
    expect(await source.readAsBytes(), originalBytes);
  });

  test('original mode preserves picker input and skips compression when saving',
      () async {
    await keepOriginal(true);
    final service = container.read(attachmentServiceProvider);
    final selected = await service.pickFromGallery();
    await service.takePhoto();
    verify(() => picker.pickMultiImage(limit: 9)).called(1);
    verify(() => picker.pickImage(source: ImageSource.camera)).called(1);
    final saved = await service.saveAttachment(
      transactionId: transactionId,
      sourceFile: selected.single,
      index: 0,
    );
    expect(saved, isNotNull);
    expect(compressor.calls, isEmpty);
    expect(saved!.width, 100);
    expect(saved.height, 5000);
    expect(
        await File(await service.getAttachmentPath(saved.fileName))
            .readAsBytes(),
        originalBytes);
  });

  test('original long image retains bytes, dimensions, extension and metadata',
      () async {
    // Simulate a restart with the persisted setting before the first service call.
    SharedPreferences.setMockInitialValues({
      AttachmentKeepOriginalNotifier.preferenceKey: true,
    });
    final service = container.read(attachmentServiceProvider);
    final saved = await service.saveAttachment(
      transactionId: transactionId,
      sourceFile: source,
      index: 2,
    );
    expect(saved, isNotNull);
    expect(compressor.calls, isEmpty);
    expect(saved!.fileName, 'sha_${sha256.convert(originalBytes)}.png');
    expect(saved.originalName, 'long-receipt.png');
    expect(saved.fileSize, originalBytes.length);
    expect(saved.width, 100);
    expect(saved.height, 5000);
    expect(saved.sortOrder, 2);
    expect(
        await File(await service.getAttachmentPath(saved.fileName))
            .readAsBytes(),
        originalBytes);
    expect(await source.readAsBytes(), originalBytes);
  });

  test(
      'original attachment deduplication retains shared files until last removal',
      () async {
    await keepOriginal(true);
    final service = container.read(attachmentServiceProvider);
    final results = await service.saveAttachments(
      transactionId: transactionId,
      sourceFiles: [source, source],
    );
    expect(results, hasLength(2));
    expect(results[0].fileName, results[1].fileName);
    expect(results.map((a) => a.sortOrder), [0, 1]);
    final file = File(await service.getAttachmentPath(results[0].fileName));
    await service.deleteAttachment(results[0].id);
    expect(await file.readAsBytes(), originalBytes);
    await service.deleteAttachment(results[1].id);
    expect(await file.exists(), isFalse);
    expect(await source.exists(), isTrue);
  });

  test('thumbnails still use a small cached copy without altering the original',
      () async {
    await keepOriginal(true);
    final service = container.read(attachmentServiceProvider);
    final saved = await service.saveAttachment(
      transactionId: transactionId,
      sourceFile: source,
      index: 0,
    );
    final thumb = await service.getThumbnailPath(saved!.fileName);
    expect(thumb, isNotNull);
    expect(compressor.calls, [(width: 200, height: 200, quality: 70)]);
    expect(
        await File(await service.getAttachmentPath(saved.fileName))
            .readAsBytes(),
        originalBytes);
    await service.getThumbnailPath(saved.fileName);
    expect(compressor.calls, hasLength(1));
  });

  test('toggling settings takes effect in the same service without restarting',
      () async {
    final service = container.read(attachmentServiceProvider);
    await service.pickFromGallery();
    await service.takePhoto();
    final initial = await service.saveAttachment(
        transactionId: transactionId, sourceFile: source, index: 0);
    await keepOriginal(true);
    await service.pickFromGallery();
    await service.takePhoto();
    final original = await service.saveAttachment(
        transactionId: transactionId, sourceFile: source, index: 1);
    await keepOriginal(false);
    await service.pickFromGallery();
    await service.takePhoto();
    final compressed = await service.saveAttachment(
        transactionId: transactionId, sourceFile: source, index: 2);
    expect(original!.fileName, isNot(compressed!.fileName));
    expect(initial!.fileName, compressed.fileName);
    expect(initial.fileSize, compressedBytes.length);
    expect(original.fileSize, originalBytes.length);
    expect(original.height, 5000);
    expect(compressed.height, 200);
    expect(compressor.calls, hasLength(2));
    verify(() => picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 80,
          limit: 9,
        )).called(2);
    verify(() => picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1920,
          maxHeight: 1920,
          imageQuality: 80,
        )).called(2);
    verify(() => picker.pickMultiImage(limit: 9)).called(1);
    verify(() => picker.pickImage(source: ImageSource.camera)).called(1);
    expect(
        await File(await service.getAttachmentPath(original.fileName))
            .readAsBytes(),
        originalBytes);
  });

  test('urgent saves bypass compression regardless of the setting', () async {
    final service = container.read(attachmentServiceProvider);
    final saved = await service.saveAttachment(
        transactionId: transactionId,
        sourceFile: source,
        index: 0,
        urgent: true);
    expect(saved, isNotNull);
    expect(compressor.calls, isEmpty);
    expect(saved!.width, isNull);
    expect(saved.height, isNull);
    expect(
        await File(await service.getAttachmentPath(saved.fileName))
            .readAsBytes(),
        originalBytes);
  });

  for (final separateRecognition in [false, true]) {
    test(
        'automatic billing ${separateRecognition ? 'uses an AI copy' : 'receives shared or screenshot bytes'} while saving the source attachment',
        () async {
      await keepOriginal(true);
      await AIProviderManager.updateProvider(
          AIServiceProviderConfig.zhipuDefault.copyWith(apiKey: 'test-key'));
      final recognition = await File('${directory.path}/recognition.jpg')
          .writeAsBytes(compressedBytes);
      final bookkeeper = _MockBookkeeper();
      when(() => bookkeeper.fromImage(
            image: any(named: 'image'),
            ledgerId: 1,
            billingTypes: any(named: 'billingTypes'),
            billGuard: any(named: 'billGuard'),
            l10n: any(named: 'l10n'),
            onSaved: any(named: 'onSaved'),
          )).thenAnswer((call) async {
        final image = call.namedArguments[#image] as File;
        expect(await image.readAsBytes(),
            separateRecognition ? compressedBytes : originalBytes);
        final onSaved =
            call.namedArguments[#onSaved] as Future<void> Function(int, int);
        await onSaved(transactionId, 0);
        return BookkeepingResult(
          savedBills: [BillInfo(amount: -1, type: BillType.expense)],
          transactionIds: [transactionId],
        );
      });
      final automaticContainer = ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(LocalRepository(db)),
        attachmentServiceProvider.overrideWith(
            (ref) => _TestAttachmentService(ref, directory, picker)),
        aiBookkeeperProvider.overrideWithValue(bookkeeper),
        aiTaskMediaStoreProvider.overrideWithValue(
            AiTaskMediaStore(supportDirectory: () async => directory)),
        syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
      ]);
      final automaticBilling = AutoBillingService(automaticContainer);
      try {
        final result = await automaticBilling.processScreenshot(source.path,
            recognitionImagePath: separateRecognition ? recognition.path : null,
            showNotification: false);
        expect(result, transactionId);
        final attachments = await db.select(db.transactionAttachments).get();
        expect(attachments, hasLength(1));
        final attachment = attachments.single;
        expect(attachment.fileSize, originalBytes.length);
        expect(attachment.originalName, 'long-receipt.png');
        expect(
            await File('${directory.path}/attachments/${attachment.fileName}')
                .readAsBytes(),
            originalBytes);
        expect(await source.readAsBytes(), originalBytes);
        expect(compressor.calls, isEmpty);
      } finally {
        automaticBilling.dispose();
        automaticContainer.dispose();
      }
    });
  }
}
