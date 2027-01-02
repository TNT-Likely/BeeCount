import 'package:drift/drift.dart' as d;

import '../../data/db.dart';
import '../../services/system/logger_service.dart';
import 'entity_serializer.dart';

Future<List<Map<String, dynamic>>> readTransactionSyncAttachments(
    BeeDatabase db, int transactionId) async {
  final txAttachments = await (db.select(db.transactionAttachments)
        ..where((a) => a.transactionId.equals(transactionId))
        ..orderBy([
          (a) => d.OrderingTerm.asc(a.sortOrder),
          (a) => d.OrderingTerm.asc(a.id)
        ]))
      .get();
  return txAttachments
      .map((a) => <String, dynamic>{
            'fileName': a.fileName,
            'originalName': a.originalName,
            'fileSize': a.fileSize,
            'width': a.width,
            'height': a.height,
            'sortOrder': a.sortOrder,
            if (a.cloudFileId != null) 'cloudFileId': a.cloudFileId,
            if (a.cloudSha256 != null) 'cloudSha256': a.cloudSha256,
          })
      .toList();
}

Future<Map<String, dynamic>> serializeTransactionForSync(
    BeeDatabase db, Transaction tx, String? parentLedgerSyncId) async {
  // 同一所有者可共享多本账，镜像以 (ledgerSyncId, syncId) 为主键。
  // 编辑登记未传父账本。仅在需要读取共享镜像时补查一次本地账本。
  String? nonEmpty(String? id) => id == null || id.isEmpty ? null : id;
  final categoryOverride = nonEmpty(tx.categorySyncIdOverride);
  final accountOverride = nonEmpty(tx.accountSyncIdOverride);
  final toAccountOverride = nonEmpty(tx.toAccountSyncIdOverride);
  var scope = nonEmpty(parentLedgerSyncId);
  if (scope == null &&
      (categoryOverride != null ||
          accountOverride != null ||
          toAccountOverride != null)) {
    final ledger = await (db.select(db.ledgers)
          ..where((l) => l.id.equals(tx.ledgerId)))
        .getSingleOrNull();
    scope = nonEmpty(ledger?.syncId);
  }
  final ledgerSyncId = scope;

  // 有所有者标识时，即使镜像尚未到达也不回退到同名或历史个人资源。
  final cat = categoryOverride == null && tx.categoryId != null
      ? await (db.select(db.categories)
            ..where((c) => c.id.equals(tx.categoryId!)))
          .getSingleOrNull()
      : null;
  final sharedCat = categoryOverride != null && ledgerSyncId != null
      ? await (db.select(db.sharedLedgerCategories)
            ..where((c) =>
                c.ledgerSyncId.equals(ledgerSyncId) &
                c.syncId.equals(categoryOverride)))
          .getSingleOrNull()
      : null;

  Future<({String? id, String? name})> account(int? id, String? ownerId) async {
    if (ownerId != null) {
      final shared = ledgerSyncId == null
          ? null
          : await (db.select(db.sharedLedgerAccounts)
                ..where((a) =>
                    a.ledgerSyncId.equals(ledgerSyncId) &
                    a.syncId.equals(ownerId)))
              .getSingleOrNull();
      return (id: ownerId, name: shared?.name);
    }
    final local = id == null
        ? null
        : await (db.select(db.accounts)..where((a) => a.id.equals(id)))
            .getSingleOrNull();
    return (id: local?.syncId, name: local?.name);
  }

  final from = await account(tx.accountId, accountOverride);
  final to = await account(tx.toAccountId, toAccountOverride);

  // 获取标签(连同 tag.syncId,server 端按 id 反查最新名字)
  final txTags = await readTransactionSyncTags(db, tx, parentLedgerSyncId);

  final attMaps = await readTransactionSyncAttachments(db, tx.id);
  // 早期警告:tx 有附件但部分 cloudFileId 缺失。push 出去后 server 端
  // 会把 attachments 当 "仅元数据" 处理,web 预览报错。理论上 sync 顺序
  // upload → push 应该让这里永远不触发;触发了说明 upload 跨 sync 边界
  // 出过 race(参考 sync_engine_attachments.dart::uploadAttachments 注释)。
  if (attMaps.isNotEmpty) {
    final withCloud = attMaps.where((a) => a['cloudFileId'] != null).length;
    if (withCloud < attMaps.length) {
      logger.warning(
        'SyncEngine',
        'push tx=${tx.id}(syncId=${tx.syncId}) attachments=${attMaps.length} '
            'cloud_ready=$withCloud — 部分附件缺 cloudFileId,server 端会报"仅元数据"。'
            '若 uploadAttachments 这轮上传了新附件应已重登记 tx update,此条不应再出现。',
      );
    }
  }

  return EntitySerializer.serializeTransaction(
    tx,
    categoryName: sharedCat?.name ?? cat?.name,
    categoryKind: sharedCat?.kind ?? cat?.kind,
    categorySyncId: categoryOverride ?? cat?.syncId,
    accountName: from.name,
    accountSyncId: from.id,
    fromAccountName: tx.type == 'transfer' ? from.name : null,
    fromAccountSyncId: tx.type == 'transfer' ? from.id : null,
    toAccountName: to.name,
    toAccountSyncId: to.id,
    ledgerSyncId: parentLedgerSyncId,
    tagNames: txTags.names,
    tagSyncIds: txTags.ids,
    attachments: attMaps,
  );
}

/// 全量、增量和快照共用同一组标签。空列表表示已经读取并确认没有标签。
Future<({List<String> names, List<String> ids})> readTransactionSyncTags(
  BeeDatabase db,
  Transaction tx,
  String? ledgerSyncId,
) async {
  final local = await (db.select(db.tags).join([
    d.innerJoin(
        db.transactionTags, db.transactionTags.tagId.equalsExp(db.tags.id)),
  ])
        ..where(db.transactionTags.transactionId.equals(tx.id)))
      .get();
  final tags = local.map((row) => row.readTable(db.tags)).toList();
  final names = tags.map((tag) => tag.name).toList();
  final ids = tags
      .map((tag) => tag.syncId)
      .whereType<String>()
      .where((id) => id.isNotEmpty)
      .toSet();
  if (tx.syncId != null) {
    final overrides = db.transactionTagOverrides;
    final shared = db.sharedLedgerTags;
    final rows = await (db.select(overrides).join([
      d.leftOuterJoin(
          shared,
          shared.syncId.equalsExp(overrides.tagSyncId) &
              shared.ledgerSyncId.equals(ledgerSyncId ?? '')),
    ])
          ..where(overrides.transactionSyncId.equals(tx.syncId!)))
        .get();
    for (final row in rows) {
      final id = row.readTable(overrides).tagSyncId;
      final name = row.readTableOrNull(shared)?.name;
      if (ids.add(id) && name != null) names.add(name);
    }
  }
  return (names: names, ids: ids.toList());
}

/// Reads both kinds of tag links with two ledger-scoped queries for a full upload.
Future<Map<int, ({List<String> names, Set<String> ids})>> readLedgerSyncTags(
    BeeDatabase db, Ledger ledger,
    {int? firstId, int? lastId}) async {
  final result = <int, ({List<String> names, Set<String> ids})>{};
  final tx = db.transactions;
  var selection = tx.ledgerId.equals(ledger.id);
  if (firstId != null && lastId != null) {
    selection = selection & tx.id.isBetweenValues(firstId, lastId);
  }
  final links = db.transactionTags;
  final tags = db.tags;
  final local = await (db.selectOnly(links).join([
    d.innerJoin(tx, tx.id.equalsExp(links.transactionId), useColumns: false),
    d.innerJoin(tags, tags.id.equalsExp(links.tagId), useColumns: false),
  ])
        ..addColumns([tx.id, tags.name, tags.syncId])
        ..where(selection)
        ..orderBy([d.OrderingTerm.asc(links.id)]))
      .get();
  for (final row in local) {
    final entry = result.putIfAbsent(
        row.read(tx.id)!, () => (names: [], ids: <String>{}));
    entry.names.add(row.read(tags.name)!);
    final id = row.read(tags.syncId);
    if (id != null && id.isNotEmpty) entry.ids.add(id);
  }
  final overrides = db.transactionTagOverrides;
  final shared = db.sharedLedgerTags;
  final rows = await (db.selectOnly(overrides).join([
    d.innerJoin(tx, tx.syncId.equalsExp(overrides.transactionSyncId),
        useColumns: false),
    d.leftOuterJoin(
        shared,
        shared.syncId.equalsExp(overrides.tagSyncId) &
            shared.ledgerSyncId.equals(ledger.syncId ?? ''),
        useColumns: false),
  ])
        ..addColumns([tx.id, overrides.tagSyncId, shared.name])
        ..where(selection)
        ..orderBy([d.OrderingTerm.asc(overrides.tagSyncId)]))
      .get();
  for (final row in rows) {
    final entry = result.putIfAbsent(
        row.read(tx.id)!, () => (names: [], ids: <String>{}));
    final name = row.read(shared.name);
    if (entry.ids.add(row.read(overrides.tagSyncId)!) && name != null) {
      entry.names.add(name);
    }
  }
  return result;
}
