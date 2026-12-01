import 'package:drift/drift.dart' as d;
import 'package:uuid/uuid.dart';

import '../../db.dart';
import '../exceptions.dart';
import '../member_repository.dart';

/// 本地成员 Repository 实现（基于 Drift）。
///
/// 成员表是全局表,不带 ledgerId —— 所有账本共用一套名单。
class LocalMemberRepository implements MemberRepository {
  static const _uuid = Uuid();
  final BeeDatabase db;

  LocalMemberRepository(this.db);

  // ============================================
  // 基础 CRUD
  // ============================================

  @override
  Future<int> createMember({
    required String name,
    int? color,
    int? sortOrder,
    String? syncId,
  }) async {
    final trimmed = name.trim();
    final existing = await (db.select(db.members)
          ..where((m) => m.name.equals(trimmed)))
        .get();
    if (existing.isNotEmpty) {
      throw DuplicateNameException(
        entityType: 'member',
        name: trimmed,
        existingId: existing.first.id,
      );
    }
    final now = DateTime.now();
    final order = sortOrder ?? await _nextSortOrder();
    return db.into(db.members).insert(
          MembersCompanion.insert(
            name: trimmed,
            color: d.Value(color),
            sortOrder: d.Value(order),
            syncId: d.Value(syncId ?? _uuid.v4()),
            createdAt: d.Value(now),
            updatedAt: d.Value(now),
          ),
        );
  }

  @override
  Future<int> upsertMember({required String name, int? color}) async {
    final trimmed = name.trim();
    final existing = await (db.select(db.members)
          ..where((m) => m.name.equals(trimmed)))
        .get();
    if (existing.isNotEmpty) return existing.first.id;
    return createMember(name: trimmed, color: color);
  }

  @override
  Future<void> updateMember(
    int id, {
    String? name,
    int? color,
    int? sortOrder,
  }) async {
    final trimmed = name?.trim();
    if (trimmed != null &&
        await isMemberNameDuplicate(name: trimmed, excludeId: id)) {
      throw DuplicateNameException(
        entityType: 'member',
        name: trimmed,
        existingId: id,
      );
    }
    await (db.update(db.members)..where((m) => m.id.equals(id))).write(
      MembersCompanion(
        name: trimmed != null ? d.Value(trimmed) : const d.Value.absent(),
        color: color != null ? d.Value(color) : const d.Value.absent(),
        sortOrder:
            sortOrder != null ? d.Value(sortOrder) : const d.Value.absent(),
        updatedAt: d.Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> setMemberActive(int id, {required bool isActive}) async {
    if (!isActive) {
      final member = await getMemberById(id);
      if (member != null && member.isSelf) {
        throw const SelfMemberProtectedException('deactivate');
      }
    }
    await (db.update(db.members)..where((m) => m.id.equals(id))).write(
      MembersCompanion(
        isActive: d.Value(isActive),
        updatedAt: d.Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteMember(int id) async {
    final member = await getMemberById(id);
    if (member == null) return;
    if (member.isSelf) {
      throw const SelfMemberProtectedException('delete');
    }
    final refs = await countTransactionsForMember(id);
    if (refs > 0) {
      throw MemberInUseException(memberId: id, transactionCount: refs);
    }
    await (db.delete(db.members)..where((m) => m.id.equals(id))).go();
  }

  // ============================================
  // 查询
  // ============================================

  @override
  Future<Member?> getMemberById(int id) {
    return (db.select(db.members)..where((m) => m.id.equals(id)))
        .getSingleOrNull();
  }

  @override
  Future<Member?> getSelfMember() {
    return (db.select(db.members)
          ..where((m) => m.isSelf.equals(true))
          ..limit(1))
        .getSingleOrNull();
  }

  @override
  Future<List<Member>> getAllMembers({bool includeInactive = true}) {
    final query = db.select(db.members);
    if (!includeInactive) {
      query.where((m) => m.isActive.equals(true));
    }
    query.orderBy([(m) => d.OrderingTerm(expression: m.sortOrder)]);
    return query.get();
  }

  @override
  Future<bool> isMemberNameDuplicate({
    required String name,
    int? excludeId,
  }) async {
    final trimmed = name.trim();
    var expression = db.members.name.equals(trimmed);
    if (excludeId != null) {
      expression = expression & db.members.id.equals(excludeId).not();
    }
    final rows =
        await (db.select(db.members)..where((m) => expression)).get();
    return rows.isNotEmpty;
  }

  @override
  Future<int> countTransactionsForMember(int memberId) async {
    final row = await db.customSelect(
      'SELECT COUNT(*) AS c FROM transactions WHERE member_id = ?',
      variables: [d.Variable.withInt(memberId)],
      readsFrom: {db.transactions},
    ).getSingle();
    final raw = row.data['c'];
    if (raw is int) return raw;
    if (raw is BigInt) return raw.toInt();
    if (raw is num) return raw.toInt();
    return 0;
  }

  // ============================================
  // 响应式监听与排序
  // ============================================

  @override
  Stream<List<Member>> watchAllMembers({bool includeInactive = true}) {
    final query = db.select(db.members);
    if (!includeInactive) {
      query.where((m) => m.isActive.equals(true));
    }
    query.orderBy([(m) => d.OrderingTerm(expression: m.sortOrder)]);
    return query.watch();
  }

  @override
  Future<void> updateMemberSortOrders(
      List<({int id, int sortOrder})> updates) async {
    if (updates.isEmpty) return;
    final now = DateTime.now();
    await db.batch((batch) {
      for (final update in updates) {
        batch.update(
          db.members,
          MembersCompanion(
            sortOrder: d.Value(update.sortOrder),
            updatedAt: d.Value(now),
          ),
          where: (m) => m.id.equals(update.id),
        );
      }
    });
  }

  // ============================================
  // 内部
  // ============================================

  /// 追加到末尾:取现有最大 sort_order + 1。
  Future<int> _nextSortOrder() async {
    final row = await db.customSelect(
      'SELECT COALESCE(MAX(sort_order), -1) + 1 AS next FROM members',
      readsFrom: {db.members},
    ).getSingle();
    final raw = row.data['next'];
    if (raw is int) return raw;
    if (raw is BigInt) return raw.toInt();
    if (raw is num) return raw.toInt();
    return 0;
  }
}
