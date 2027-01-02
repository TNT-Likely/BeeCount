/// 记账操作的公开契约。业务数据与必要的待推在同一事务内提交。
/// 事务、数据库类型和回放开关留在数据层。
abstract interface class TransactionRepository {
  /// 核验账本并新增交易，成功返回本地主键。
  ///
  /// §7 v25 共享账本:Editor 选 Owner 的 SharedLedger* 行时,categoryId /
  /// accountId / toAccountId 留 null,改填 *SyncIdOverride 字符串。
  /// Owner / 单人账本场景:走 categoryId int(老路径),override 留 null。
  Future<int> addTransaction({
    required int ledgerId,
    required String type,
    required double amount,
    int? categoryId,
    int? accountId,
    int? toAccountId,
    required DateTime happenedAt,
    String? note,
    String? syncId,
    String? categorySyncIdOverride,
    String? accountSyncIdOverride,
    String? toAccountSyncIdOverride,
    bool excludeFromStats = false,
    bool excludeFromBudget = false,
    int? recurringId,
    // v30 交易级多币种:未传时聚合层兜底(currencyCode=账户币种/本位币;
    // nativeAmount 外币先按有效汇率折算,取不到才 =amount,详设计 02 §六)。
    String? currencyCode,
    double? nativeAmount,
  });

  /// 一次替换同一账本中全部选中交易的备注，null 表示清空。
  /// 空集合返回 0。成功返回选中笔数，权限、归属或登记失败时整批回滚。
  Future<int> replaceNotesAtomically({
    required int ledgerId,
    required Set<int> transactionIds,
    required String? note,
  });
}

// 保留原有导入路径，供导入、同步和查询使用。下列值不含数据库类型。
/// 批量按 syncId 更新交易时的单条 update payload。
class TransactionUpdateBySyncIdData {
  final String syncId;
  final String type;
  final double amount;
  final int? categoryId;
  final int? accountId;
  final int? toAccountId;
  final DateTime happenedAt;
  final String? note;

  const TransactionUpdateBySyncIdData({
    required this.syncId,
    required this.type,
    required this.amount,
    this.categoryId,
    this.accountId,
    this.toAccountId,
    required this.happenedAt,
    this.note,
  });
}

/// 批量插入交易时附带的附件元数据。交易行还没插入,txId 未知,
/// repo 内部按 batch 内 index 找到刚插入的 txId 再组装 AttachmentsCompanion。
class BatchAttachmentData {
  final String fileName;
  final String? originalName;
  final int? fileSize;
  final int? width;
  final int? height;
  final int sortOrder;
  final String? cloudFileId;
  final String? cloudSha256;

  const BatchAttachmentData({
    required this.fileName,
    this.originalName,
    this.fileSize,
    this.width,
    this.height,
    this.sortOrder = 0,
    this.cloudFileId,
    this.cloudSha256,
  });
}

/// Local calendar selection expressed as two instants with an exclusive end.
typedef TransactionDateRange = ({DateTime start, DateTime endExclusive});
