import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/attachment_service.dart';
import 'package:beecount/services/attachment_export_import_service.dart';
import 'package:beecount/services/data_import_service.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OwnedAttachments extends AttachmentService {
  _OwnedAttachments(super.ref, this.root);
  final Directory root;
  @override
  Future<Directory> getAttachmentDirectory() async =>
      Directory('${root.path}/attachments')..createSync();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late BeeDatabase db;
  late ProviderContainer container;
  late File attachment, icon, avatar;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('beecount-v4-archive-widget-');
    SharedPreferences.setMockInitialValues(
        {'user_avatar_path': 'avatars/qa.png'});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => root.path);
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'归档验收','CNY')");
    final tx = await db.into(db.transactions).insert(
        TransactionsCompanion.insert(ledgerId: 1, type: 'expense', amount: 12));
    for (final dir in ['attachments', 'custom_icons', 'avatars']) {
      Directory('${root.path}/$dir').createSync();
    }
    final bytes =
        File('test/fixtures/design/category-coffee.png').readAsBytesSync();
    attachment = File('${root.path}/attachments/qa-receipt.png')
      ..writeAsBytesSync(bytes);
    icon = File('${root.path}/custom_icons/qa-icon.png')
      ..writeAsBytesSync(bytes);
    avatar = File('${root.path}/avatars/qa.png')..writeAsBytesSync(bytes);
    await db.into(db.transactionAttachments).insert(
        TransactionAttachmentsCompanion.insert(
            transactionId: tx,
            fileName: 'qa-receipt.png',
            originalName: const Value('receipt.png'),
            fileSize: Value(bytes.length)));
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(LocalRepository(db)),
      attachmentServiceProvider
          .overrideWith((ref) => _OwnedAttachments(ref, root))
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'), null);
    await root.delete(recursive: true);
  });
  test('真实归档服务保留附件元数据、图标、头像和进度，跳过/覆盖及缺文件恢复不改账单', () async {
    final service = container.read(attachmentExportImportServiceProvider),
        before = await db.select(db.transactions).get();
    final digest = sha256.convert(attachment.readAsBytesSync()).toString();
    final progress = <List<int>>[];
    final output = await service.exportAttachments(
        onProgress: (done, total) => progress.add([done, total]));
    expect(output, isNotNull);
    expect(output!.startsWith(root.path), isTrue);
    final archive = TarDecoder()
        .decodeBytes(GZipDecoder().decodeBytes(File(output).readAsBytesSync()));
    final metadata = jsonDecode(utf8.decode(
        archive.findFile('metadata.json')!.content as List<int>)) as Map;
    expect(metadata['count'], 1);
    expect(metadata['customIcons'], ['qa-icon.png']);
    expect(metadata['avatar'], 'qa.png');
    expect((metadata['attachments'] as List).single['transactionId'],
        before.single.id);
    expect(archive.findFile('images/qa-receipt.png'), isNotNull);
    expect(archive.findFile('custom_icons/qa-icon.png'), isNotNull);
    expect(archive.findFile('avatar/qa.png'), isNotNull);
    expect(progress.last, [2, 2]);
    final info = await service.previewArchive(output);
    expect(info!.count, 1);
    expect(info.customIconCount, 1);
    expect(info.hasAvatar, isTrue);
    final preview = await service.getArchivePreviewImages(output);
    expect(preview.attachments, hasLength(1));
    expect(preview.customIcons, hasLength(1));
    final skip = await service.importAttachments(
        archivePath: output,
        conflictStrategy: AttachmentExportImportService.conflictSkip);
    expect(skip.success, isTrue);
    expect(skip.skipped, 1);
    expect(skip.customIconsSkipped, 1);
    expect(sha256.convert(attachment.readAsBytesSync()).toString(), digest);
    attachment.writeAsBytesSync([1, 2]);
    icon.writeAsBytesSync([3, 4]);
    final overwrite = await service.importAttachments(
        archivePath: output,
        conflictStrategy: AttachmentExportImportService.conflictOverwrite);
    expect(overwrite.success, isTrue);
    expect(overwrite.overwritten, 1);
    expect(overwrite.customIconsImported, 1);
    expect(sha256.convert(attachment.readAsBytesSync()).toString(), digest);
    expect(sha256.convert(icon.readAsBytesSync()).toString(), digest);
    expect(avatar.existsSync(), isTrue);
    attachment.deleteSync();
    final restore = await service.importAttachments(
        archivePath: output,
        conflictStrategy: AttachmentExportImportService.conflictSkip);
    expect(restore.imported, 1, reason: '缺文件时应补齐原图，不改已有交易关联');
    expect(sha256.convert(attachment.readAsBytesSync()).toString(), digest);
    final repaired = await service.importAttachments(
        archivePath: output,
        conflictStrategy: AttachmentExportImportService.conflictOverwrite);
    expect(repaired.overwritten, 1);
    expect(repaired.imported, 1);
    expect(sha256.convert(attachment.readAsBytesSync()).toString(), digest);
    expect(await db.select(db.transactions).get(), before);
  });
  test('跨设备先恢复附件再导入 CSV，新增交易不能继承源设备同编号的附件', () async {
    // 旧设备还有交易 3、4，各自有一张图片；新设备只导入这两笔。
    final names = ['old-a.jpg', 'old-b.jpg'];
    for (var i = 0; i < names.length; i++) {
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
          id: Value(3 + i), ledgerId: 1, type: 'expense', amount: 10));
      await db.into(db.transactionAttachments).insert(
          TransactionAttachmentsCompanion.insert(
              transactionId: 3 + i, fileName: names[i]));
      File('${root.path}/attachments/${names[i]}').writeAsBytesSync([11 + i]);
    }
    final archive = (await container
        .read(attachmentExportImportServiceProvider)
        .exportAttachments())!;
    final fresh = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(fresh.close);
    final repo = LocalRepository(fresh);
    final target = Directory('${root.path}/new-device')..createSync();
    final device = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(fresh),
      repositoryProvider.overrideWithValue(repo),
      attachmentServiceProvider
          .overrideWith((ref) => _OwnedAttachments(ref, target)),
    ]);
    addTearDown(device.dispose);
    final service = device.read(attachmentExportImportServiceProvider);
    final result = await service.importAttachments(
        archivePath: archive,
        conflictStrategy: AttachmentExportImportService.conflictSkip);
    expect(result.failed, 0);
    await fresh.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'新设备','CNY')");
    final imported = await DataImportService().importTransactions(repo, 1, [
      for (final name in names)
        ImportTransaction(
            type: 'expense',
            amount: 10,
            happenedAt: DateTime(2026),
            attachments: [ImportAttachment(fileName: name)])
    ], accountNameToId: {}, categoryCache: {}, tagNameToId: {});
    expect(imported.inserted, 2);
    for (var i = 0; i < names.length; i++) {
      final id = await fresh.into(fresh.transactions).insert(
          TransactionsCompanion.insert(
              ledgerId: 1, type: 'expense', amount: 20));
      expect(id, 3 + i);
      final source = File('${target.path}/gallery-$i.jpg')
        ..writeAsBytesSync([20 + i]);
      final saved = await device.read(attachmentServiceProvider).saveAttachment(
          transactionId: id, sourceFile: source, index: 0, urgent: true);
      expect(
          (await repo.getAttachmentsByTransaction(id)).map((a) => a.fileName),
          [saved!.fileName]);
      expect(
          (await repo.getAttachmentsByTransaction(i + 1))
              .map((a) => a.fileName),
          [names[i]]);
      expect(File('${target.path}/attachments/${names[i]}').readAsBytesSync(),
          [11 + i]);
    }
    final before = await repo.getAllAttachments();
    for (final strategy in [
      AttachmentExportImportService.conflictSkip,
      AttachmentExportImportService.conflictOverwrite
    ]) {
      final again = await service.importAttachments(
          archivePath: archive, conflictStrategy: strategy);
      expect(again.failed, 0);
      expect(await repo.getAllAttachments(), before);
    }
  });
  for (final version in [37, 38]) {
    test('v$version 升至 v39，不让新账单继承无主附件，并保留已有引用', () async {
      final file = File('${root.path}/migrated.sqlite');
      var legacy = BeeDatabase.forTesting(NativeDatabase(file));
      try {
        await legacy.customStatement(
            "INSERT INTO ledgers(id,name,currency) VALUES(1,'旧库','CNY')");
        await legacy.into(legacy.transactions).insert(
            TransactionsCompanion.insert(
                ledgerId: 1, type: 'expense', amount: 5));
        for (final id in [1, 2]) {
          await legacy.into(legacy.transactionAttachments).insert(
              TransactionAttachmentsCompanion.insert(
                  transactionId: id, fileName: 'qa-receipt.png'));
        }
        if (version == 37) {
          await legacy.customStatement(
              'ALTER TABLE recurring_transactions DROP COLUMN tag_sync_ids_json');
        }
        await legacy.customStatement('PRAGMA user_version = $version');
      } finally {
        await legacy.close();
      }
      legacy = BeeDatabase.forTesting(NativeDatabase(file));
      try {
        final versionRow = await legacy.customSelect('PRAGMA user_version').getSingle();
        expect(versionRow.read<int>('user_version'), 39);
        await legacy.customSelect(
            'SELECT tag_sync_ids_json FROM recurring_transactions').get();
        final repo = LocalRepository(legacy);
        final id = await legacy.into(legacy.transactions).insert(
            TransactionsCompanion.insert(
                ledgerId: 1, type: 'expense', amount: 10));
        expect(await repo.getAttachmentsByTransaction(id), isEmpty);
        expect((await repo.getAttachmentsByTransaction(1)).single.fileName,
            'qa-receipt.png');
      } finally {
        await legacy.close();
      }
    });
  }

  test('缺失、损坏归档的失败不改已有附件与真实账单', () async {
    final service = container.read(attachmentExportImportServiceProvider),
        before = attachment.readAsBytesSync();
    final invalid = File('${root.path}/invalid.tar.gz')
      ..writeAsBytesSync([1, 2, 3]);
    expect(await service.previewArchive(invalid.path), isNull);
    expect(
        (await service.getArchivePreviewImages(invalid.path)).isEmpty, isTrue);
    expect(
        (await service.importAttachments(
                archivePath: invalid.path,
                conflictStrategy: AttachmentExportImportService.conflictSkip))
            .success,
        isFalse);
    expect(
        (await service.importAttachments(
                archivePath: '${root.path}/missing.tar.gz',
                conflictStrategy: AttachmentExportImportService.conflictSkip))
            .success,
        isFalse);
    expect(attachment.readAsBytesSync(), before);
    expect(await db.select(db.transactions).get(), hasLength(1));
  });
}
