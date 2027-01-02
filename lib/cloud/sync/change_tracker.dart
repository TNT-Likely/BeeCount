import 'dart:convert';

import 'package:collection/collection.dart' show ListEquality, ListExtensions;
import 'package:drift/drift.dart' as d;
import 'package:uuid/uuid.dart';

import '../../data/db.dart';
import '../../data/repositories/sqlite_batch.dart';
import 'entity_serializer.dart';
import 'transaction_sync_payload.dart';
import '../../services/system/logger_service.dart';

/// 账本内的一次变更。调用方按原入口提供已有字段补丁，省略时沿用整笔同步。
final class LedgerChange {
  const LedgerChange({
    required this.entityType,
    required this.entityId,
    required this.entitySyncId,
    required this.action,
    this.payloadJson,
  });

  final String entityType;
  final int entityId;
  final String entitySyncId;
  final String action;
  final String? payloadJson;
}

/// 本地变更追踪器。在 Repository 层捕获写操作,记录到 local_changes 表,
/// 同步引擎读取未推送的变更并上传到服务端。
///
/// ## Scope 契约(重要)
///
/// `local_changes.ledger_id` 字段有两层语义,取决于 entity 是否 user-global:
///
/// - **user-global**(account / category / tag):每个用户共享一份实体,**不**归
///   属于具体账本。对应变更必须记到 `ledgerId = 0`,sync_engine._push 里靠
///   `getUnpushedChangesForLedger(0)` 查到 globalChanges,搭任一账本的 sync
///   链带出去。这样用户在任何账本上触发同步,账户/分类/标签的改动都能推出。
/// - **ledger-scoped**(transaction / budget / ledger / ledger_snapshot):每条
///   变更挂在具体账本上,对应 `ledgerId = 具体账本 id`。只有用户同步这个
///   账本时 `getUnpushedChangesForLedger(ledger.id)` 才会把它推出去。
///
/// 按作用域登记变更：
///   - [recordUserGlobalChange] 自动使用 ledgerId=0。
///   - [recordLedgerChange] 和 [recordLedgerChanges] 使用指定的非零账本。
///
/// 契约破坏的典型后果:account rename 被记到 `account.ledgerId`(不是 0),
/// 当前同步的账本跟 account.ledgerId 不一致时,`_push()` 两个查询都漏这条
/// orphan change → 变更永远卡本地不推。详见 PR#? (2026-04-21 修复)。
class ChangeTracker {
  final BeeDatabase db;

  ChangeTracker(this.db);

  /// 已知的 user-global 实体类型。recordUserGlobalChange 用白名单校验防止
  /// 调用方误用(把 transaction 之类传进来也能通过,但被 assert 拦住)。
  static const Set<String> _userGlobalEntityTypes = {
    'account',
    'category',
    'tag',
    'exchange_rate_override'
  };

  /// 公开 read-only 视图给 sync_engine 的 push 路径用,判断"这条 change 是否
  /// 是 user-global 类型",决定 push 时 scope 字段。
  static const Set<String> userGlobalEntityTypes = _userGlobalEntityTypes;

  /// 记录一条 user-global 实体(account / category / tag)的变更。
  /// 自动挂 ledgerId=0,调用方不用操心 scope 选择。
  ///
  /// 新增 user-global entity type 时改 [_userGlobalEntityTypes] 白名单即可。
  Future<void> recordUserGlobalChange({
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required String action,
    String? payloadJson,
  }) async {
    assert(
      _userGlobalEntityTypes.contains(entityType),
      'recordUserGlobalChange 只接受 user-global 实体 '
      '($_userGlobalEntityTypes),实际传入 "$entityType" —— 应该调 '
      'recordLedgerChange 并传具体 ledgerId。',
    );
    await _insert(
      entityType: entityType,
      entityId: entityId,
      entitySyncId: entitySyncId,
      ledgerId: 0,
      action: action,
      payloadJson: payloadJson,
    );
  }

  /// 记录一条 ledger-scoped 实体(transaction / budget / ledger / ledger_snapshot)
  /// 的变更。必须传具体 ledgerId,0 通常是错的(会混进 user-global 通道)。
  Future<void> recordLedgerChange({
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required int ledgerId,
    required String action,
    String? payloadJson,
  }) async {
    assert(
      !_userGlobalEntityTypes.contains(entityType),
      'recordLedgerChange 不接受 user-global 实体 '
      '($_userGlobalEntityTypes),实际传入 "$entityType" —— 应该调 '
      'recordUserGlobalChange(不传 ledgerId)。',
    );
    assert(
      ledgerId > 0,
      'recordLedgerChange 需要具体 ledgerId(>0),实际传入 $ledgerId。'
      '传 0 会落到 user-global 通道,不是本方法的契约。',
    );
    await _insert(
      entityType: entityType,
      entityId: entityId,
      entitySyncId: entitySyncId,
      ledgerId: ledgerId,
      action: action,
      payloadJson: payloadJson,
    );
  }

  /// 同一账本的批量登记。按输入顺序保留每次操作的身份、时间和原有补丁。
  /// 调用方在修改业务数据的事务中调用，任一登记失败时一起回滚。
  Future<void> recordLedgerChanges({
    required int ledgerId,
    required Iterable<LedgerChange> changes,
  }) async {
    if (ledgerId <= 0) throw ArgumentError.value(ledgerId, 'ledgerId');
    final entries = changes.toList(growable: false);
    if (entries.isEmpty) return;
    for (final entry in entries) {
      if (entry.entityType.isEmpty ||
          entry.entityType != entry.entityType.trim() ||
          _userGlobalEntityTypes.contains(entry.entityType) ||
          entry.entitySyncId.trim().isEmpty ||
          !const {'create', 'update', 'delete'}.contains(entry.action)) {
        throw ArgumentError('Invalid ledger change');
      }
    }

    final table = db.localChanges;
    await db.transaction(() async {
      final maxId = table.id.max();
      final before =
          await (db.selectOnly(table)..addColumns([maxId])).getSingle();
      final previousId = before.read(maxId) ?? 0;
      final operations = <String>[];
      for (final chunk in entries.slices(sqliteWriteBatchSize)) {
        // 和单笔登记使用相同的实体键。历史包括已推送记录及前一分块的新写入。
        final types = chunk.map((e) => e.entityType).toSet();
        final syncIds = chunk.map((e) => e.entitySyncId).toSet();
        final latest = db.selectOnly(table)
          ..addColumns([maxId])
          ..where(table.entityType.isIn(types) &
              table.entitySyncId.isIn(syncIds) &
              table.writeMicros.isNotNull())
          ..groupBy([table.entityType, table.entitySyncId]);
        final rows = await (db.selectOnly(table)
              ..addColumns(
                  [table.entityType, table.entitySyncId, table.writeMicros])
              ..where(table.id.isInQuery(latest)))
            .get();
        final previous = {
          for (final row in rows)
            (row.read(table.entityType)!, row.read(table.entitySyncId)!):
                row.read(table.writeMicros)!,
        };
        await db.batch((batch) {
          for (final entry in chunk) {
            final key = (entry.entityType, entry.entitySyncId);
            final change = _newChange(
              entityType: entry.entityType,
              entityId: entry.entityId,
              entitySyncId: entry.entitySyncId,
              ledgerId: ledgerId,
              action: entry.action,
              payloadJson: entry.payloadJson,
              last: previous[key] ?? 0,
            );
            previous[key] = change.writeMicros.value!;
            operations.add(change.operationId.value!);
            batch.insert(table, change);
          }
        });
      }
      // Drift batch 不返回逐笔结果。检查本次追加的操作，静默漏写也必须失败。
      final added = await (db.selectOnly(table)
            ..addColumns([table.operationId])
            ..where(table.id.isBiggerThanValue(previousId))
            ..orderBy([d.OrderingTerm.asc(table.id)]))
          .map((row) => row.read(table.operationId))
          .get();
      if (!const ListEquality<String?>().equals(operations, added)) {
        throw StateError('Incomplete ledger change registration');
      }
    });
  }

  /// Save exactly the fields this edit changed. Older Cloud versions receive
  /// the accompanying full row; newer ones can preserve independent Web edits.
  Future<void> recordTransactionEdit(
      Transaction before, Transaction after) async {
    final oldValues = EntitySerializer.serializeTransaction(before);
    final newValues = EntitySerializer.serializeTransaction(after);
    final patch = <String, dynamic>{};
    for (final key in const [
      'type',
      'amount',
      'happenedAt',
      'note',
      'currencyCode',
      'nativeAmount',
      'excludeFromStats',
      'excludeFromBudget'
    ]) {
      if (oldValues[key] != newValues[key]) patch[key] = newValues[key];
    }
    final relationKeys = <String>{
      if (before.categoryId != after.categoryId ||
          before.categorySyncIdOverride != after.categorySyncIdOverride) ...[
        'categoryId',
        'categoryName',
        'categoryKind'
      ],
      if (before.accountId != after.accountId ||
          before.type != after.type ||
          before.accountSyncIdOverride != after.accountSyncIdOverride) ...[
        'accountId',
        'accountName',
        'fromAccountId',
        'fromAccountName'
      ],
      if (before.toAccountId != after.toAccountId ||
          before.toAccountSyncIdOverride != after.toAccountSyncIdOverride) ...[
        'toAccountId',
        'toAccountName'
      ],
    };
    if (relationKeys.isNotEmpty) {
      final payload = await serializeTransactionForSync(db, after, null);
      for (final key in relationKeys) {
        // Empty strings are the cross-version wire representation for clearing
        // a transaction's category/account relationship.
        patch[key] = payload[key] ?? '';
      }
    }
    if (patch.isEmpty) return;
    await recordLedgerChange(
        entityType: 'transaction',
        entityId: after.id,
        entitySyncId: after.syncId!,
        ledgerId: after.ledgerId,
        action: 'update',
        payloadJson: jsonEncode(patch));
  }

  Future<void> recordTransactionAttachments(int transactionId) async {
    final tx = await (db.select(db.transactions)
          ..where((t) => t.id.equals(transactionId)))
        .getSingleOrNull();
    if (tx == null || tx.syncId == null) return;
    final attachments = await readTransactionSyncAttachments(db, transactionId);
    await recordLedgerChange(
        entityType: 'transaction',
        entityId: transactionId,
        entitySyncId: tx.syncId!,
        ledgerId: tx.ledgerId,
        action: 'update',
        payloadJson: jsonEncode({'attachments': attachments}));
  }

  LocalChangesCompanion _newChange({
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required int ledgerId,
    required String action,
    required int last,
    String? payloadJson,
  }) {
    final now = DateTime.now().microsecondsSinceEpoch;
    return LocalChangesCompanion.insert(
      entityType: entityType,
      entityId: entityId,
      entitySyncId: entitySyncId,
      ledgerId: ledgerId,
      action: action,
      payloadJson: d.Value(payloadJson),
      operationId: d.Value(const Uuid().v4()),
      writeMicros: d.Value(now > last ? now : last + 1),
    );
  }

  Future<void> _insert({
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required int ledgerId,
    required String action,
    String? payloadJson,
  }) async {
    await db.transaction(() async {
      final previous = await (db.select(db.localChanges)
            ..where((c) =>
                c.entityType.equals(entityType) &
                c.entitySyncId.equals(entitySyncId) &
                c.writeMicros.isNotNull())
            ..orderBy([(c) => d.OrderingTerm.desc(c.id)])
            ..limit(1))
          .getSingleOrNull();
      await db.into(db.localChanges).insert(_newChange(
            entityType: entityType,
            entityId: entityId,
            entitySyncId: entitySyncId,
            ledgerId: ledgerId,
            action: action,
            payloadJson: payloadJson,
            last: previous?.writeMicros ?? 0,
          ));
    });
    logger.debug('ChangeTracker', '$action $entityType($entitySyncId)');
  }

  /// 登记一个**从 server pull 拉下来**的实体在本地的状态。
  ///
  /// 写入一条 `local_changes` 行,**pushedAt 设为 now**(表示"server 已有此
  /// 实体,本地不需要再推")。
  ///
  /// 目的:fullPush 路径上 [SyncEngine._backfillLegacyUserGlobalChanges]
  /// 通过扫 local_changes 来识别"哪些 user-global 实体已知"。pull apply 进
  /// 来的实体如果不登记,legacy backfill 会误判为"v18→v19 老数据"并补登记 →
  /// 第二台设备同步时把 server 已有的 user-global 实体重新推一遍 → server
  /// sync_changes 表 2x 膨胀。
  ///
  /// **幂等**:同一 (entityType, entitySyncId) 多次调用只插一次(同 entity
  /// 通过 apply update 多次也不会挤爆表)。
  Future<void> recordPulledFromServer({
    required String entityType,
    required int entityId,
    required String entitySyncId,
    required int ledgerId,
  }) async {
    final existing = await (db.select(db.localChanges)
          ..where((c) =>
              c.entityType.equals(entityType) &
              c.entitySyncId.equals(entitySyncId))
          ..limit(1))
        .getSingleOrNull();
    if (existing != null) return;

    final now = DateTime.now();
    await db.into(db.localChanges).insert(LocalChangesCompanion.insert(
          entityType: entityType,
          entityId: entityId,
          entitySyncId: entitySyncId,
          ledgerId: ledgerId,
          action: 'upsert',
          pushedAt: d.Value(now),
        ));
    logger.debug('ChangeTracker',
        'pulled-from-server marker: $entityType($entitySyncId)');
  }

  /// 获取所有未推送的变更
  Future<List<LocalChange>> getUnpushedChanges() async {
    return await (db.select(db.localChanges)
          ..where((c) => c.pushedAt.isNull())
          ..orderBy([(c) => d.OrderingTerm.asc(c.id)]))
        .get();
  }

  /// 获取指定账本的未推送变更
  Future<List<LocalChange>> getUnpushedChangesForLedger(int ledgerId) async {
    return await (db.select(db.localChanges)
          ..where((c) => c.pushedAt.isNull() & c.ledgerId.equals(ledgerId))
          ..orderBy([(c) => d.OrderingTerm.asc(c.id)]))
        .get();
  }

  Future<LocalChange?> pendingEntity(String entityType, String syncId) =>
      (db.select(db.localChanges)
            ..where((c) =>
                c.entityType.equals(entityType) &
                c.entitySyncId.equals(syncId) &
                c.pushedAt.isNull())
            ..orderBy([(c) => d.OrderingTerm.desc(c.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<bool> hasPendingEntity(String entityType, String entitySyncId) async =>
      await pendingEntity(entityType, entitySyncId) != null;

  /// 标记变更已推送
  Future<void> markPushed(List<int> changeIds) async {
    if (changeIds.isEmpty) return;
    final now = DateTime.now();
    await (db.update(db.localChanges)..where((c) => c.id.isIn(changeIds)))
        .write(LocalChangesCompanion(pushedAt: d.Value(now)));
    logger.debug('ChangeTracker', '标记 ${changeIds.length} 条变更已推送');
  }

  /// 清理已推送的旧变更（保留最近 7 天）
  Future<int> cleanupPushedChanges(
      {Duration retention = const Duration(days: 7)}) async {
    final cutoff = DateTime.now().subtract(retention);
    final count = await (db.delete(db.localChanges)
          ..where((c) =>
              c.pushedAt.isNotNull() & c.pushedAt.isSmallerThanValue(cutoff)))
        .go();
    if (count > 0) {
      logger.info('ChangeTracker', '清理 $count 条已推送的旧变更');
    }
    return count;
  }

  /// 获取未推送变更数量
  Future<int> getUnpushedCount() async {
    final result = await (db.select(db.localChanges)
          ..where((c) => c.pushedAt.isNull()))
        .get();
    return result.length;
  }
}
