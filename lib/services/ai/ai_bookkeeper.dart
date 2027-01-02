import 'dart:io';

import '../../ai/core/ai_extraction_context.dart';
import '../../ai/core/ai_extraction_engine.dart';
import '../../ai/core/bill_info.dart';
import '../../ai/core/prompt_builder.dart';
import '../../ai/providers/ai_provider_manager.dart';
import '../../data/repositories/base_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/shared_ledger_picker_filter.dart';
import '../billing/bill_creation_service.dart';
import '../system/logger_service.dart';
import 'bookkeeping_result.dart';

/// AI 记账应用层 (Layer 2)。
///
/// 5 个调用渠道(对话 / 图片 / 语音 / 自动截图 / 自动通知文本)的统一入口。
/// 内部:
/// 1. 构造 [AiExtractionContext](查用户可用分类 + 同币种账户 + 自定义 prompt)
/// 2. 调底座 [AiExtractionEngine] 拿 `List<BillInfo>`
/// 3. 逐笔通过 [BillCreationService.createFromBill] 落库
/// 4. 聚合成 [BookkeepingResult] 返回
///
/// 渠道层只需 `bookkeeper.fromText/fromImage/fromAudio(...)` 一行调用,
/// 不再重复实现「调 extract → createTx → 同步」样板。
class AiBookkeeper {
  static const String _tag = 'AiBookkeeper';

  final BaseRepository _repo;
  final AiExtractionEngine _engine;
  final BillCreationService _persister;

  const AiBookkeeper({
    required BaseRepository repository,
    required AiExtractionEngine engine,
    required BillCreationService persister,
  })  : _repo = repository,
        _engine = engine,
        _persister = persister;

  /// 文本记账(对话 / 自动通知文本)
  ///
  /// [billGuard] 前置过滤段，截图/自动路径传入 [PromptBuilder.billGuardForImage]，
  /// 聊天等主动输入传空字符串。
  Future<BookkeepingResult> fromText({
    required String text,
    required int ledgerId,
    required List<String> billingTypes,
    String billGuard = '',
    AppLocalizations? l10n,
  }) =>
      AIProviderManager.withTextProvider(() async {
        final bills = await extractTextBills(
            text: text, ledgerId: ledgerId, billGuard: billGuard);
        return persistBills(
            bills: bills,
            ledgerId: ledgerId,
            billingTypes: billingTypes,
            l10n: l10n);
      });

  Future<List<BillInfo>> extractTextBills(
      {required String text,
      required int ledgerId,
      String billGuard = '',
      BillInfo? entry}) async {
    final context = await AiExtractionContext.forLedger(
        repository: _repo, ledgerId: ledgerId);
    if (entry != null &&
        (context.customPromptTemplate?.trim().isEmpty ?? true)) {
      return [entry];
    }
    return _engine.extractFromText(text, context, billGuard: billGuard);
  }

  /// 仅图片识别提取账单，不写库（供任务中心统一编排复用）。
  Future<List<BillInfo>> extractImageBills({
    required File image,
    required int ledgerId,
    String billGuard = '',
  }) async {
    final context = await AiExtractionContext.forLedger(
      repository: _repo,
      ledgerId: ledgerId,
    );
    return _engine.extractFromImage(image, context, billGuard: billGuard);
  }

  /// 仅语音转文字 + 文本账单提取，不写库（供任务中心统一编排复用）。
  Future<AudioExtractionResult> extractAudioBills({
    required File audio,
    required int ledgerId,
    Future<void> Function(String text)? onTranscribed,
  }) =>
      AIProviderManager.withTextProvider(() async {
        final context = await AiExtractionContext.forLedger(
          repository: _repo,
          ledgerId: ledgerId,
        );
        return _engine.extractFromAudio(audio, context,
            onTranscribed: onTranscribed);
      });

  /// 按当前账本规则预解析待确认草稿（只读本地库、零网络请求）。
  Future<List<ResolvedBillDraft>> resolveDraftsForReview({
    required List<BillInfo> bills,
    required int ledgerId,
    String? sourceText,
  }) async {
    final resolved = <ResolvedBillDraft>[];
    for (final bill in bills) {
      final draft = await _persister.resolveDraftForReview(
        bill: bill,
        ledgerId: ledgerId,
        sourceText: bills.length == 1 ? sourceText : null,
      );
      if (draft != null) resolved.add(draft);
    }
    return resolved;
  }

  /// 图片记账(相册 / 相机 / 自动截图)
  ///
  /// [billGuard] 前置过滤段，截图/自动路径传入 [PromptBuilder.billGuardForImage]，
  /// 手动选图等主动输入传空字符串。
  /// [onSaved] 每成功保存一笔就回调一次(传入 txId 和这笔在结果中的序号),
  /// 常用于给每笔挂图片附件 — 用户期望多笔记账时每笔都能溯源到原图,所以
  /// 默认行为是「**每笔都挂**」,而非只挂首笔。
  Future<BookkeepingResult> fromImage({
    required File image,
    required int ledgerId,
    required List<String> billingTypes,
    String billGuard = '',
    AppLocalizations? l10n,
    Future<void> Function(int txId, int index)? onSaved,
    void Function()? onSaving,
  }) async {
    final bills = await extractImageBills(
      image: image,
      ledgerId: ledgerId,
      billGuard: billGuard,
    );
    return persistBills(
      bills: bills,
      ledgerId: ledgerId,
      billingTypes: billingTypes,
      l10n: l10n,
      onSaved: onSaved,
      onSaving: onSaving,
    );
  }

  /// 语音记账。第二项返回值是 STT 识别出的原始文本(便于 UI 在记账失败时
  /// 展示「未识别账单信息: {text}」)。
  Future<({BookkeepingResult result, String? recognizedText})> fromAudio({
    required File audio,
    required int ledgerId,
    required List<String> billingTypes,
    AppLocalizations? l10n,
    void Function()? onSaving,
  }) =>
      AIProviderManager.withTextProvider(() async {
        final audioResult = await extractAudioBills(
          audio: audio,
          ledgerId: ledgerId,
        );
        final result = await persistBills(
          bills: audioResult.bills,
          ledgerId: ledgerId,
          billingTypes: billingTypes,
          l10n: l10n,
          onSaving: onSaving,
        );
        return (result: result, recognizedText: audioResult.recognizedText);
      });

  /// 仅语音转文字(快捷指令首步,不走提取)
  Future<String?> speechToText(File audio) => _engine.speechToText(audio);

  // ============================================================
  // 内部:落库 + 聚合结果
  // ============================================================

  Future<BookkeepingResult> persistBills({
    required List<BillInfo> bills,
    required int ledgerId,
    required List<String> billingTypes,
    AppLocalizations? l10n,
    Future<void> Function(int txId, int index)? onSaved,
    void Function()? onSaving,
    Future<int?> Function(Future<int?> Function())? atomicBill,
    Future<int> Function(Future<int> Function() insert)? commitTransaction,
    String? sourceText,
  }) async {
    if (bills.isEmpty) {
      return BookkeepingResult.empty;
    }

    // Progress feedback must never prevent the financial write.
    try {
      onSaving?.call();
    } catch (error, stack) {
      logger.error(_tag, '进度回调异常，不影响记账', error, stack);
    }

    final saved = <BillInfo>[];
    final txIds = <int>[];
    var failed = 0;

    for (var i = 0; i < bills.length; i++) {
      final bill = bills[i].copyWith(ledgerId: ledgerId);
      try {
        Future<int?> save() => _persister.createFromBill(
              bill: bill,
              ledgerId: ledgerId,
              billingTypes: billingTypes,
              l10n: l10n,
              commitTransaction: commitTransaction,
              sourceText: bills.length == 1 ? sourceText : null,
            );
        final txId = await (atomicBill == null ? save() : atomicBill(save));
        if (txId == null) {
          failed++;
          logger.warning(_tag, '第 ${i + 1} 笔创建失败: ${bill.toJson()}');
          continue;
        }

        // 1. **优先**触发 onSaved 回调(主要用于保存图片附件)。
        //    放在 _enrichWithActualNames 前面是为了缩短附件保存的时间窗口 ——
        //    iOS 后台 launch 场景下,用户随时可能切走 / 关 app 导致进程被 kill。
        //    enrich 是给 UI 卡片显示用,被 kill 影响的只是名称展示,不影响数据
        //    完整性;附件被 kill 才是数据丢失。
        if (onSaved != null) {
          try {
            await onSaved(txId, txIds.length);
          } catch (e, st) {
            logger.error(_tag, 'onSaved 回调异常,不影响主流程', e, st);
          }
        }

        // 2. 查实际入库的 category / account 名称,回填到 BillInfo
        //    (UI 卡片显示用,避免显示 AI 原始名称)。
        //    enrich 自带兜底不会抛,但即便抛了也要保 savedBills/txIds 长度对齐。
        BillInfo enriched;
        try {
          enriched = await _enrichWithActualNames(bill, txId);
        } catch (e, st) {
          logger.error(
              _tag, 'enrichWithActualNames 异常,用 AI 原始 BillInfo', e, st);
          enriched = bill;
        }
        saved.add(enriched);
        txIds.add(txId);
      } catch (e, st) {
        failed++;
        logger.error(_tag, '第 ${i + 1} 笔创建异常', e, st);
      }
    }

    if (failed > 0) {
      logger.warning(_tag, '成功 ${txIds.length} 笔,失败 $failed 笔');
    }

    return BookkeepingResult(
      savedBills: List.unmodifiable(saved),
      transactionIds: List.unmodifiable(txIds),
      failedCount: failed,
      unconvertedCurrencies:
          List.unmodifiable(await _collectUnconverted(txIds, ledgerId)),
    );
  }

  /// 找出本批里「外币且未折算」的币种(A5)。判定条件与 L11 补折算横幅一致:
  /// `currencyCode != 账本本位币 && nativeAmount == amount`。
  Future<List<String>> _collectUnconverted(
      List<int> txIds, int ledgerId) async {
    if (txIds.isEmpty) return const [];
    try {
      final ledger = await _repo.getLedgerById(ledgerId);
      final base =
          ((ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY')
              .toUpperCase();
      final codes = <String>{};
      for (final id in txIds) {
        final tx = await _repo.getTransactionById(id);
        if (tx == null) continue;
        final code = tx.currencyCode?.toUpperCase();
        if (code == null || code == base) continue;
        if (tx.nativeAmount == null || tx.nativeAmount == tx.amount) {
          codes.add(code);
        }
      }
      if (codes.isNotEmpty) {
        logger.info(_tag, '未折算外币: ${codes.join(",")}(已按 1:1 暂记,可在统计页补折算)');
      }
      return codes.toList()..sort();
    } catch (e, st) {
      // 只影响一行提示,不能影响记账结果
      logger.warning(_tag, '统计未折算币种失败,忽略', st);
      logger.debug(_tag, '异常详情: $e');
      return const [];
    }
  }

  /// 查询实际入库的分类/账户名称,回填到 BillInfo。AI 给的可能是"奶茶"
  /// 但 BillCreationService 匹配到的可能是"餐饮",卡片要显示后者。
  Future<BillInfo> _enrichWithActualNames(BillInfo bill, int txId) async {
    try {
      final tx = await _repo.getTransactionById(txId);
      if (tx == null) return bill;
      String? actualCategory;
      String? actualAccount;
      if (tx.categoryId != null) {
        final cat = await _repo.getCategoryById(tx.categoryId!);
        actualCategory = cat?.name;
      } else if (tx.categorySyncIdOverride case final String syncId) {
        final shared =
            await _repo.getSharedSyntheticCategoriesForLedger(tx.ledgerId);
        actualCategory = shared[syntheticIdForSyncId(syncId)]?.name;
      }
      if (tx.accountId != null) {
        final acc = await _repo.getAccount(tx.accountId!);
        actualAccount = acc?.name;
      }
      return bill.copyWith(
        category: actualCategory ?? '',
        account: actualAccount ?? '',
      );
    } catch (e, st) {
      logger.error(_tag, '回填实际名称失败,使用 AI 原始名称', e, st);
      return bill;
    }
  }
}
