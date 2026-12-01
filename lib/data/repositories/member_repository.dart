import '../db.dart';

/// 承担方成员 Repository 接口。
///
/// 成员是**全局名单**(不按账本隔离,切换账本不重置),回答"这笔钱算谁的";
/// 交易的承担方由 `Transactions.memberId` 指向成员 id,
/// **`NULL` 即"本人"**(迁移前的存量数据与新记账选"本人"都留 NULL)。
///
/// 与共享账本的 `LedgerMembers`(协作成员)是两套东西,不要混用。
abstract class MemberRepository {
  // ============================================
  // 基础 CRUD
  // ============================================

  /// 新建成员。撞同名抛 [DuplicateNameException](成员名全局唯一);
  /// 静默路径(记账页临时新增 / 导入)请用 [upsertMember]。
  ///
  /// [sortOrder] 为 null 时自动追加到末尾(max + 1)。
  Future<int> createMember({
    required String name,
    int? color,
    int? sortOrder,
    String? syncId,
  });

  /// 按名字取成员,不存在则创建,返回 id(get-or-create 语义)。
  Future<int> upsertMember({required String name, int? color});

  /// 更新成员。只改传入的字段;"本人"可改名、可改色。
  Future<void> updateMember(
    int id, {
    String? name,
    int? color,
    int? sortOrder,
  });

  /// 启用/停用成员。停用后不再出现在选择器,历史交易归属与统计保留。
  /// "本人"不可停用 → [SelfMemberProtectedException]。
  Future<void> setMemberActive(int id, {required bool isActive});

  /// 删除成员。以下情况拒绝:
  /// - 目标是"本人" → [SelfMemberProtectedException]
  /// - 仍有交易引用 → [MemberInUseException](应改为停用)
  Future<void> deleteMember(int id);

  // ============================================
  // 查询
  // ============================================

  Future<Member?> getMemberById(int id);

  /// 取"本人"成员(isSelf = true,预设保证唯一)。
  Future<Member?> getSelfMember();

  /// 按 sortOrder 升序返回成员。
  /// [includeInactive] = false 时只返回启用中的成员(记账选择器用)。
  Future<List<Member>> getAllMembers({bool includeInactive = true});

  /// 成员名是否重复([excludeId] 用于改名时排除自己)。
  Future<bool> isMemberNameDuplicate({required String name, int? excludeId});

  /// 被多少笔交易引用(删除前占用判断 + 成员管理页提示)。
  Future<int> countTransactionsForMember(int memberId);

  // ============================================
  // 响应式监听与排序
  // ============================================

  Stream<List<Member>> watchAllMembers({bool includeInactive = true});

  /// 批量更新排序(拖拽排序后一次性提交)。
  Future<void> updateMemberSortOrders(List<({int id, int sortOrder})> updates);
}
