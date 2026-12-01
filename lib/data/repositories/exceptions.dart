/// Repository 层的异常类型。
///
/// 用于让 caller 把"撞了不允许的状态"显式 handle,而不是被静默吞掉。
library;

/// 创建实体时撞了已有的同名条目。
///
/// 抛它的场景:`createCategory` / `createSubCategory` / `createTag` /
/// `createAccount` 撞到本地已有同名行(name 全局唯一)。caller 应该:
///   - **UI 主动建**:弹 toast 提示用户改名(同名 UI 警告也在挡)。
///   - **非交互路径**(import / app-link / 自动记账等):改用 `upsertX`
///     —— get-or-create 语义,按 name 匹配。
///
/// 历史的"撞同名静默复用"做法已废弃 —— 那会把收入 tx 错挂到 expense 分类,
/// 或者把 caller 传的 icon/sortOrder 静默吞掉,排查极难。fail-loud 才能让
/// 这类 bug 第一时间冒出来。
class DuplicateNameException implements Exception {
  const DuplicateNameException({
    required this.entityType,
    required this.name,
    this.existingId,
  });

  /// 'category' / 'account' / 'tag' — 给日志和上层 UI 区分。
  final String entityType;
  final String name;
  final int? existingId;

  @override
  String toString() =>
      'DuplicateNameException: $entityType "$name" already exists'
      '${existingId != null ? ' (id=$existingId)' : ''}';
}

/// 承担方成员仍被交易引用时删除失败。
///
/// 成员的归属穿透历史统计 —— 直接删会让那些交易的承担方变成悬空 id。
/// 正确做法是**停用**([MemberRepository.setMemberActive]),历史归属保留、
/// 选择器不再出现。caller 拿到本异常时提示用户改停用。
class MemberInUseException implements Exception {
  const MemberInUseException({
    required this.memberId,
    required this.transactionCount,
  });

  final int memberId;
  final int transactionCount;

  @override
  String toString() =>
      'MemberInUseException: member $memberId referenced by '
      '$transactionCount transaction(s)';
}

/// 试图删除或停用"本人"成员。
///
/// `Transactions.memberId` 用 `NULL` 表示本人,这个语义依赖"本人"永远存在
/// 且可用,所以本人只允许改名/改色,不允许删除和停用。
class SelfMemberProtectedException implements Exception {
  const SelfMemberProtectedException(this.operation);

  /// 'delete' / 'deactivate'
  final String operation;

  @override
  String toString() => 'SelfMemberProtectedException: cannot $operation '
      'the self member';
}
