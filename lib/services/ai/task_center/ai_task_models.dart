import 'dart:convert';

import '../../../ai/core/bill_info.dart';
import '../../../data/db.dart';

/// AI 任务来源渠道（覆盖 6 个快捷/自动记账入口）。
abstract final class AiTaskSourceType {
  static const image = 'image';
  static const camera = 'camera';
  static const voice = 'voice';
  static const screenshot = 'screenshot';
  static const share = 'share';
  static const shortcutText = 'shortcut_text';

  static bool isImageLike(String value) =>
      value == image || value == camera || value == screenshot || value == share;

  static bool isAudio(String value) => value == voice;

  static bool isText(String value) => value == shortcutText;

  static bool isBackgroundTrigger(String value) =>
      value == screenshot || value == share || value == shortcutText;
}

/// 任务生命周期状态。
abstract final class AiTaskStatus {
  static const queued = 'queued';
  static const running = 'running';
  static const pendingReview = 'pending_review';
  static const confirmed = 'confirmed';
  static const autoBooked = 'auto_booked';
  static const noBill = 'no_bill';
  static const failed = 'failed';
  static const cancelled = 'cancelled';
  static const discarded = 'discarded';

  static bool isActive(String s) => s == queued || s == running;

  static bool isAnomaly(String s) => s == failed || s == noBill;

  static bool isDone(String s) =>
      s == confirmed || s == autoBooked || s == discarded || s == cancelled;

  /// 这些状态的暂存媒体仍可能被消费（推理/核对/重跑），存储清理绝不可误删。
  static bool protectsMedia(String s) =>
      s == queued || s == running || s == pendingReview || s == failed || s == noBill;
}

/// 进行中细粒度阶段（绝不造假进度百分比）。
abstract final class AiTaskStage {
  static const preparing = 'preparing';
  static const transcribing = 'transcribing';
  static const inferring = 'inferring';
  static const matching = 'matching';
}

/// 入队时快照的入账落点模式。
abstract final class AiTaskLandingMode {
  static const autoBook = 'auto_book';
  static const review = 'review';
}

/// 单条草稿明细状态。
abstract final class AiDraftStatus {
  static const pending = 'pending';
  static const confirming = 'confirming';
  static const confirmed = 'confirmed';
  static const autoBooked = 'auto_booked';
  static const discarded = 'discarded';
}

/// 草稿风险提示键名。
abstract final class AiDraftWarning {
  static const fallbackCategory = 'fallback_category';
  static const missingAccount = 'missing_account';
  static const missingRate = 'missing_rate';
  static const possibleDuplicate = 'possible_duplicate';
  static const ledgerMissing = 'ledger_missing';
}

/// 聚合后的任务 + 其关联草稿列表。
class AiTaskWithDrafts {
  const AiTaskWithDrafts({
    required this.task,
    required this.drafts,
  });

  final AiRecognitionTask task;
  final List<AiRecognitionDraft> drafts;

  List<AiRecognitionDraft> get pendingDrafts =>
      drafts.where((d) => d.status == AiDraftStatus.pending).toList();

  List<AiRecognitionDraft> get activeDrafts => drafts
      .where((d) =>
          d.status == AiDraftStatus.pending ||
          d.status == AiDraftStatus.confirming)
      .toList();

  List<String> get billingTypes {
    try {
      final decoded = jsonDecode(task.billingTypesJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }
}

/// 草稿辅助扩展。
extension AiRecognitionDraftX on AiRecognitionDraft {
  List<String> get warnings {
    try {
      final decoded = jsonDecode(warningsJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }

  BillInfo toBillInfo() {
    BillInfo? raw;
    try {
      final map = jsonDecode(rawBillJson);
      if (map is Map<String, dynamic>) {
        raw = BillInfo.fromJson(map);
      }
    } catch (_) {}
    final billType = switch (type) {
      'income' => BillType.income,
      'transfer' => BillType.transfer,
      _ => BillType.expense,
    };
    return (raw ?? const BillInfo()).copyWith(
      amount: amount,
      type: billType,
      category: categoryName ?? raw?.category,
      account: accountName ?? raw?.account,
      fromAccount: type == 'transfer' ? (accountName ?? raw?.fromAccount) : null,
      toAccount: type == 'transfer' ? (toAccountName ?? raw?.toAccount) : null,
      time: happenedAt,
      note: note,
      ledgerId: ledgerId,
      currency: currencyCode ?? raw?.currency,
    );
  }
}

/// 首页状态条与设置角标所需的紧凑计数摘要。
class AiTaskSummaryCounts {
  const AiTaskSummaryCounts({
    this.pendingTaskCount = 0,
    this.pendingDraftCount = 0,
    this.runningCount = 0,
    this.queuedCount = 0,
    this.failedCount = 0,
    this.noBillCount = 0,
    this.doneCount = 0,
    this.totalCount = 0,
    this.activeRunningTask,
  });

  final int pendingTaskCount;
  final int pendingDraftCount;
  final int runningCount;
  final int queuedCount;
  final int failedCount;
  final int noBillCount;
  final int doneCount;
  final int totalCount;
  final AiRecognitionTask? activeRunningTask;

  int get activeCount => runningCount + queuedCount;
  int get anomalyCount => failedCount + noBillCount;

  /// 首页状态条是否需要展示（平时无待确认、无进行中、无异常项时彻底隐藏）。
  bool get hasHomeBanner =>
      pendingDraftCount > 0 || activeCount > 0 || anomalyCount > 0;

  /// 是否应给「我的」导航/智能记账入口展示角标提醒（与任务中心待确认/异常计数保持一致）。
  bool get hasAttention => pendingDraftCount > 0 || anomalyCount > 0;

  static const empty = AiTaskSummaryCounts();
}

/// 后台任务流转出的前台轻提示事件（用于 App 在前台时弹顶部 BeeToast）。
class AiTaskToastEvent {
  const AiTaskToastEvent({
    required this.taskId,
    required this.status,
    required this.sourceType,
    required this.savedOrPendingCount,
    this.firstAmount,
    this.firstNote,
    this.firstType,
    this.unconvertedCurrencies = const [],
    this.errorMessage,
  });

  final String taskId;
  final String status;
  final String sourceType;
  final int savedOrPendingCount;
  final double? firstAmount;
  final String? firstNote;
  final String? firstType;
  final List<String> unconvertedCurrencies;
  final String? errorMessage;
}
