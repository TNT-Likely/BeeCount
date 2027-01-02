import 'dart:async';
import 'dart:io';

import '../shared/scaffold/widgets/page_scaffold.dart';
import '../shared/navigation/parallel_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../data/db.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../utils/image_billing_helper.dart';
import '../../utils/shared_ledger_picker_filter.dart';
import '../../utils/voice_billing_helper.dart';
import 'recording/bindings/amount_editor_sheet.dart';
import 'recording/bindings/transfer_form.dart';
import 'recording/bindings/recording_category_section.dart';
import 'recording/bindings/recording_ledger.dart';
import 'recording/bindings/recording_save.dart';

export 'recording/bindings/recording_ledger.dart' show resolveRecordingLedger;

/// 交易编辑器页面
/// 支持创建/编辑收入、支出和转账记录
class TransactionEditorPage extends ConsumerStatefulWidget {
  final bool isCopy;
  final String initialKind; // 'expense', 'income', or 'transfer'
  // Retained for existing callers; recording now opens the full editor.
  final bool quickAdd;

  final int? initialCategoryId;
  final String? initialNote; // 用于金额输入弹窗回填备注
  final double? initialAmount;
  final DateTime? initialDate;
  final int? editingTransactionId;
  final int? initialAccountId;
  final int? initialToAccountId; // 转账时的目标账户
  final List<int>? initialTagIds; // 初始标签ID列表
  final bool initialExcludeFromStats; // 不计入收支，编辑模式回显
  final bool initialExcludeFromBudget; // 不计入预算，编辑模式回显
  // v30 多币种编辑回显(推隐含汇率用)
  final String? initialCurrencyCode;
  final double? initialNativeAmount;

  /// 新建交易时预填的待保存附件（如 AI 任务中心暂存的原图凭证）。
  final List<File>? initialAttachments;

  /// 顶部可选溯源提示条（如 AI 语音原文或原始凭证快捷预览条）。
  final Widget? topBanner;

  /// 常驻平行视界（Parallel Pages）Tab 0 右栏根页面时为 true：
  /// 隐藏返回键、同步左侧账本切换、保存后原地重置并实时滚动首页列表。
  final bool embeddedInParallelPane;

  /// 新建/保存成功后的异步回执（供 AI 任务中心将草稿原子标记为已确认）。
  final Future<void> Function(
    int transactionId, {
    required String kind,
    required double amount,
    required String? categoryName,
    required int? accountId,
    required String? note,
    required int ledgerId,
  })? onTransactionSaved;

  const TransactionEditorPage({
    super.key,
    this.isCopy = false,
    required this.initialKind,
    this.quickAdd = false,
    this.initialCategoryId,
    this.initialNote,
    this.initialAmount,
    this.initialDate,
    this.editingTransactionId,
    this.initialAccountId,
    this.initialToAccountId,
    this.initialTagIds,
    this.initialExcludeFromStats = false,
    this.initialExcludeFromBudget = false,
    this.initialCurrencyCode,
    this.initialNativeAmount,
    this.initialAttachments,
    this.topBanner,
    this.embeddedInParallelPane = false,
    this.onTransactionSaved,
  });

  /// 普通新建入口共用校验。指定目标账本的任务或账户入口在切换前单独校验。
  Future<bool> open(BuildContext context, WidgetRef ref,
      {bool rootNavigator = false}) async {
    final route = ModalRoute.of(context);
    final ledger = await resolveRecordingLedger(context, ref);
    if (!context.mounted || ledger == null) return false;
    if (!rootNavigator && route?.isCurrent == false) return false;
    await Navigator.of(context, rootNavigator: rootNavigator)
        .push(MaterialPageRoute<void>(builder: (_) => this));
    return true;
  }

  /// Reuse business fields only; saving takes the normal creation path.
  factory TransactionEditorPage.copy({
    required Transaction source,
    required List<int> tagIds,
    DateTime? now,
  }) =>
      TransactionEditorPage(
        isCopy: true,
        initialKind: source.type,
        quickAdd: true,
        initialCategoryId: source.categorySyncIdOverride == null
            ? source.categoryId
            : syntheticIdForSyncId(source.categorySyncIdOverride!),
        initialAccountId: source.accountSyncIdOverride == null
            ? source.accountId
            : syntheticIdForSyncId(source.accountSyncIdOverride!),
        initialToAccountId: source.toAccountSyncIdOverride == null
            ? source.toAccountId
            : syntheticIdForSyncId(source.toAccountSyncIdOverride!),
        initialAmount: source.amount,
        initialDate: now ?? DateTime.now(),
        initialNote: source.note,
        initialTagIds: List.unmodifiable(tagIds),
        initialExcludeFromStats: source.excludeFromStats,
        initialExcludeFromBudget: source.excludeFromBudget,
        initialCurrencyCode: source.currencyCode,
        initialNativeAmount: source.nativeAmount,
      );

  @override
  ConsumerState<TransactionEditorPage> createState() =>
      _TransactionEditorPageState();
}

class _TransactionEditorPageState extends ConsumerState<TransactionEditorPage> {
  late int _selectedType;
  Category? _cardCategory;
  GlobalKey<AmountEditorSheetState> _cardEditorKey =
      GlobalKey<AmountEditorSheetState>();
  GlobalKey<TransferFormState> _transferEditorKey =
      GlobalKey<TransferFormState>();
  final _moreCategoriesFallback = ValueNotifier<VoidCallback?>(null);
  bool _cardReset = false;
  int? _retryTransactionId;
  bool _cardDirty = false;
  bool _cardReady = false;
  bool _cardInitFailed = false;
  bool _cardSaving = false;
  bool _homeScrollScheduled = false;
  bool _draftSyncScheduled = false;
  int _ledgerSyncGeneration = 0;
  int? _pendingLedgerId;
  int? _cardInitialAccountId;
  late int _cardLedgerId;
  late DateTime _cardInitialDate;

  @override
  void dispose() {
    if (widget.embeddedInParallelPane) {
      FocusManager.instance.removeListener(_onFocusChanged);
    }
    _moreCategoriesFallback.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _cardInitialDate = widget.initialDate ?? DateTime.now();
    _selectedType = widget.initialKind == 'income'
        ? 1
        : widget.initialKind == 'transfer'
            ? 2
            : 0;
    _cardLedgerId = ref.read(currentLedgerIdProvider);
    if (widget.embeddedInParallelPane) {
      FocusManager.instance.addListener(_onFocusChanged);
    }
    _initializeCardEditor();
  }

  @override
  void didUpdateWidget(covariant TransactionEditorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.embeddedInParallelPane != widget.embeddedInParallelPane) {
      if (widget.embeddedInParallelPane) {
        FocusManager.instance.addListener(_onFocusChanged);
      } else {
        FocusManager.instance.removeListener(_onFocusChanged);
      }
    }
  }

  void _onFocusChanged() => _scheduleSyncParallelDraft();

  void _clearParallelDraft() {
    if (!mounted || !widget.embeddedInParallelPane) return;
    final notifier = ref.read(parallelRecordingDraftProvider.notifier);
    if (notifier.state != null) {
      notifier.state = null;
    }
  }

  void _scheduleSyncParallelDraft() {
    if (!mounted || !widget.embeddedInParallelPane || _draftSyncScheduled) {
      return;
    }
    _draftSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _draftSyncScheduled = false;
      if (mounted) _syncParallelDraft();
    });
  }

  void _syncParallelDraft() {
    if (!mounted || !widget.embeddedInParallelPane) return;
    if (widget.editingTransactionId != null || widget.isCopy) return;
    final kind = _selectedType == 1
        ? 'income'
        : _selectedType == 2
            ? 'transfer'
            : 'expense';
    final hasDraft = _selectedType == 2
        ? (_transferEditorKey.currentState?.hasDraftChanges ?? false) ||
            (_transferEditorKey.currentState?.hasContentToDiscard ?? false)
        : _cardCategory != null ||
            _cardDirty ||
            (_cardEditorKey.currentState?.hasDraftChanges ?? false) ||
            (_cardEditorKey.currentState?.hasContentToDiscard ?? false);
    final notifier = ref.read(parallelRecordingDraftProvider.notifier);
    if (!hasDraft) {
      if (notifier.state != null) {
        notifier.state = null;
      }
      return;
    }
    final nextDraft = ParallelRecordingDraft(
      kind: kind,
      categoryId: _selectedType == 2 ? null : _cardCategory?.id,
      category: _selectedType == 2 ? null : _cardCategory,
      date: _cardInitialDate,
      accountId: _selectedType == 2 ? null : _cardInitialAccountId,
    );
    final prev = notifier.state;
    if (prev == null ||
        prev.kind != nextDraft.kind ||
        prev.categoryId != nextDraft.categoryId ||
        prev.date != nextDraft.date ||
        prev.accountId != nextDraft.accountId) {
      notifier.state = nextDraft;
    }
  }

  void _syncLedgerIfDrifted() {
    if (!mounted ||
        !widget.embeddedInParallelPane ||
        widget.editingTransactionId != null ||
        widget.isCopy ||
        _cardSaving) {
      return;
    }
    final currentLedger = ref.read(currentLedgerIdProvider);
    if (currentLedger != _cardLedgerId && currentLedger != _pendingLedgerId) {
      unawaited(_changeCardLedger(currentLedger, updateProvider: false));
    }
  }

  Future<void> _initializeCardEditor() async {
    if (_cardInitFailed) setState(() => _cardInitFailed = false);
    try {
      final repo = ref.read(repositoryProvider);
      final initialId = widget.initialCategoryId;
      Category? category;
      if (initialId != null) {
        category = initialId < 0 && repo is LocalRepository
            ? await repo.db.findCategoryBySyntheticId(initialId)
            : await repo.getCategoryById(initialId);
      }
      final account = widget.initialAccountId ??
          (widget.editingTransactionId == null && !widget.isCopy
              ? await defaultRecordingAccount(
                  ref, widget.initialKind, _cardLedgerId)
              : null);
      if (!mounted) return;
      setState(() {
        _cardCategory = category;
        _cardInitialAccountId = account;
        _cardReady = true;
      });
    } catch (_) {
      if (mounted) setState(() => _cardInitFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embeddedInParallelPane &&
        widget.editingTransactionId == null &&
        !widget.isCopy) {
      ref.listen<int>(currentLedgerIdProvider, (previous, next) {
        if (next == _cardLedgerId || next == _pendingLedgerId) return;
        if (_cardSaving) return;
        unawaited(_changeCardLedger(next, updateProvider: false));
      });
    }
    final theme = Theme.of(context);
    final cards = BeeCardTheme.fromBrightness(theme.brightness);
    final l10n = AppLocalizations.of(context);
    final onPrimary =
        ThemeData.estimateBrightnessForColor(theme.colorScheme.primary) ==
                Brightness.light
            ? const Color(0xff262829)
            : Colors.white;
    final kind = _selectedType == 1
        ? 'income'
        : _selectedType == 2
            ? 'transfer'
            : 'expense';
    final preferredColumns = kind == 'transfer'
        ? 4
        : ref.watch(recordingCategoryColumnsProvider
            .select((preference) => preference.valueOrNull ?? 4));
    return Theme(
      data: theme.copyWith(
          textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurfaceVariant)),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  foregroundColor: onPrimary,
                  backgroundColor: theme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)))),
          outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)))),
          colorScheme: theme.colorScheme.copyWith(onPrimary: onPrimary),
          extensions: [
            ...theme.extensions.values
                .where((extension) => extension is! BeeCardTheme),
            cards
          ]),
      child: V4PageScaffold(
        backgroundColor: cards.canvas,
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: _cardSaving,
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerUp: widget.embeddedInParallelPane
                  ? (_) => _scheduleSyncParallelDraft()
                  : null,
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                onKeyEvent: widget.embeddedInParallelPane
                    ? (_, __) {
                        _scheduleSyncParallelDraft();
                        return KeyEventResult.ignored;
                      }
                    : null,
                child: Column(children: [
                  if (widget.embeddedInParallelPane) const SizedBox(height: 4),
                  RecordingHeader(
                      height: MediaQuery.sizeOf(context).height -
                                  MediaQuery.viewPaddingOf(context).vertical <
                              720
                          ? (MediaQuery.sizeOf(context).width <= 340 ? 44 : 46)
                          : 50,
                      labels: [
                        l10n.categoryExpense,
                        l10n.categoryIncome,
                        l10n.transferTitle
                      ],
                      selectedIndex: _selectedType,
                      backLabel: widget.embeddedInParallelPane
                          ? null
                          : l10n.commonBack,
                      onBack: widget.embeddedInParallelPane
                          ? null
                          : () => Navigator.maybePop(context),
                      moreLabel: l10n.txFlagMoreOptions,
                      onMore: kind == 'transfer'
                          ? null
                          : () => _cardEditorKey.currentState
                              ?.showRecordingOptions(),
                      onChanged: _changeType),
                  if (widget.embeddedInParallelPane)
                    _ParallelQuickEntryStrip(
                      voiceLabel: l10n.fabActionVoice,
                      cameraLabel: l10n.fabActionCamera,
                      galleryLabel: l10n.fabActionGallery,
                      onVoice: () => unawaited(
                        VoiceBillingHelper.startVoiceBilling(context, ref),
                      ),
                      onCamera: () => unawaited(
                        ImageBillingHelper.openCameraForBilling(context, ref),
                      ),
                      onGallery: () => unawaited(
                        ImageBillingHelper.pickImageForBilling(context, ref),
                      ),
                    ),
                  if (widget.topBanner != null) widget.topBanner!,
              Expanded(
                child: _cardInitFailed
                    ? Center(
                        child: TextButton(
                            onPressed: _initializeCardEditor,
                            child: Text(l10n.v4RecordingRetry)))
                    : !_cardReady
                        ? const Center(child: CircularProgressIndicator())
                        : kind == 'transfer'
                            ? TransferForm(
                                key: _transferEditorKey,
                                systemKeyboardVisible:
                                    MediaQuery.viewInsetsOf(context).bottom >
                                        kMinInteractiveDimension,
                                onSavingChanged: (saving) {
                                  if (mounted) {
                                    setState(() => _cardSaving = saving);
                                    if (!saving) _syncLedgerIfDrifted();
                                  }
                                },
                                onTransferComplete: () {
                                  _showLatestAfterRecording();
                                  if (widget.embeddedInParallelPane) {
                                    setState(() {
                                      _transferEditorKey =
                                          GlobalKey<TransferFormState>();
                                      _cardReset = true;
                                      _cardDirty = false;
                                      _retryTransactionId = null;
                                      _cardInitialDate = DateTime.now();
                                    });
                                    _clearParallelDraft();
                                    showBeeToast(
                                      context,
                                      l10n.transactionSavedNextCategory,
                                      tone: BeeTone.success,
                                    );
                                    return;
                                  }
                                  Navigator.pop(context);
                                },
                                onTransferSaved: widget.onTransactionSaved == null
                                    ? null
                                    : (txId, amount, fromAccountId, note,
                                            ledgerId) =>
                                        widget.onTransactionSaved!(
                                          txId,
                                          kind: 'transfer',
                                          amount: amount,
                                          categoryName: l10n.transferTitle,
                                          accountId: fromAccountId,
                                          note: note,
                                          ledgerId: ledgerId,
                                        ),
                                initialFromAccountId: _cardReset
                                    ? null
                                    : widget.initialAccountId,
                                initialToAccountId: _cardReset
                                    ? null
                                    : widget.initialToAccountId,
                                editingTransactionId:
                                    widget.editingTransactionId,
                                initialAmount:
                                    _cardReset ? null : widget.initialAmount,
                                initialNote:
                                    _cardReset ? null : widget.initialNote,
                                initialDate:
                                    _cardReset ? null : widget.initialDate,
                                initialTagIds:
                                    _cardReset ? null : widget.initialTagIds,
                                initialPendingAttachments: _cardReset
                                    ? null
                                    : widget.initialAttachments,
                                initialExcludeFromStats:
                                    widget.initialExcludeFromStats,
                                initialExcludeFromBudget:
                                    widget.initialExcludeFromBudget,
                                initialCurrencyCode: _cardReset
                                    ? null
                                    : widget.initialCurrencyCode,
                                initialNativeAmount: _cardReset
                                    ? null
                                    : widget.initialNativeAmount,
                              )
                            : AmountEditorSheet(
                                key: _cardEditorKey,
                                cardLayout: true,
                                systemKeyboardVisible:
                                    // Some floating/minimized IMEs report a
                                    // 1px inset without covering the editor.
                                    MediaQuery.viewInsetsOf(context).bottom >
                                        kMinInteractiveDimension,
                                categoryName: _cardCategory?.name ?? '',
                                categoryId: _cardCategory?.id,
                                categorySyncId: (_cardCategory?.id ?? 0) < 0
                                    ? _cardCategory?.syncId
                                    : null,
                                categorySection: RecordingCategorySection(
                                    ledgerId: _cardLedgerId,
                                    kind: kind,
                                    preferredColumns: preferredColumns,
                                    selectedId: _cardCategory?.id,
                                    moreInDetails: _moreCategoriesFallback,
                                    onSelected: (category) {
                                      setState(() {
                                        _cardCategory = category;
                                        _cardDirty = true;
                                      });
                                      _syncParallelDraft();
                                    }),
                                moreCategoriesFallback: _moreCategoriesFallback,
                                canSubmit: _cardCategory != null,
                                onLedgerChanged:
                                    widget.editingTransactionId == null &&
                                            !widget.isCopy
                                        ? _changeCardLedger
                                        : null,
                                externalDraftChanged: _cardDirty,
                                initialDate: _cardInitialDate,
                                initialAmount:
                                    _cardReset ? null : widget.initialAmount,
                                initialNote:
                                    _cardReset ? null : widget.initialNote,
                                initialAccountId: _cardInitialAccountId,
                                initialTagIds:
                                    _cardReset ? null : widget.initialTagIds,
                                initialPendingAttachments: _cardReset
                                    ? null
                                    : widget.initialAttachments,
                                showAccountPicker: true,
                                ledgerId: _cardLedgerId,
                                editingTransactionId:
                                    widget.editingTransactionId,
                                transactionKind: kind,
                                initialExcludeFromStats:
                                    widget.initialExcludeFromStats,
                                initialExcludeFromBudget:
                                    widget.initialExcludeFromBudget,
                                initialCurrencyCode: _cardReset
                                    ? null
                                    : widget.initialCurrencyCode,
                                initialNativeAmount: _cardReset
                                    ? null
                                    : widget.initialNativeAmount,
                                allowContinueAdding: !widget.isCopy &&
                                    widget.editingTransactionId == null &&
                                    widget.onTransactionSaved == null,
                                onSubmit: (result) async {
                                  final category = _cardCategory;
                                  if (category == null || _cardSaving) return;
                                  setState(() => _cardSaving = true);
                                  try {
                                    await _saveTransaction(
                                        category, kind, result,
                                        targetLedgerId: _cardLedgerId);
                                  } finally {
                                    if (mounted) {
                                      setState(() => _cardSaving = false);
                                      _syncLedgerIfDrifted();
                                    }
                                  }
                                }),
              ),
            ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _changeCardLedger(
    int ledgerId, {
    bool updateProvider = true,
  }) async {
    _pendingLedgerId = ledgerId;
    final generation = ++_ledgerSyncGeneration;
    final kind = _selectedType == 1 ? 'income' : 'expense';
    final accountId = await defaultRecordingAccount(ref, kind, ledgerId);
    if (!mounted || generation != _ledgerSyncGeneration) return;
    _pendingLedgerId = null;
    _moreCategoriesFallback.value = null;
    setState(() {
      _cardLedgerId = ledgerId;
      _cardInitialAccountId = accountId;
      _cardCategory = null;
      _retryTransactionId = null;
      // 编辑器内切换已经确认过标签兼容性，保留金额、日期、备注和附件。
      // 左栏直接切换没有这一步，右栏必须重建，不能把旧账本的内容带过去。
      if (!updateProvider) {
        _cardDirty = false;
        _cardReset = true;
        _cardInitialDate = DateTime.now();
        _cardEditorKey = GlobalKey<AmountEditorSheetState>();
        _transferEditorKey = GlobalKey<TransferFormState>();
      }
    });
    if (!updateProvider) {
      _clearParallelDraft();
      return;
    }
    if (ref.read(currentLedgerIdProvider) != ledgerId) {
      ref.read(currentLedgerIdProvider.notifier).state = ledgerId;
    }
    _scheduleSyncParallelDraft();
  }

  Future<void> _changeType(int index) async {
    if (!_cardReady || _cardSaving || _selectedType == index) return;
    final previousIndex = _selectedType;
    final previousLedger = _cardLedgerId;
    final crossesTransfer = index == 2 || previousIndex == 2;
    final hasInput = previousIndex == 2
        ? (_transferEditorKey.currentState?.hasContentToDiscard ?? false)
        : _cardCategory != null ||
            (_cardEditorKey.currentState?.hasContentToDiscard ?? false);
    if (crossesTransfer && hasInput) {
      final l10n = AppLocalizations.of(context);
      final discard = await showBeeConfirm(context,
          title: l10n.v4RecordingDiscardTitle,
          message: l10n.v4RecordingDiscardMessage,
          confirmLabel: l10n.commonConfirm,
          cancelLabel: l10n.commonCancel);
      if (!discard || !mounted) return;
    }
    var hadChanges = _cardCategory != null ||
        (_cardEditorKey.currentState?.hasDraftChanges ?? false);
    if (!hadChanges &&
        previousIndex != 2 &&
        index != 2 &&
        widget.editingTransactionId == null &&
        !widget.isCopy &&
        widget.initialAccountId == null &&
        widget.initialCurrencyCode == null) {
      final accountId = await defaultRecordingAccount(
          ref, index == 1 ? 'income' : 'expense', _cardLedgerId);
      if (!mounted ||
          _selectedType != previousIndex ||
          _cardLedgerId != previousLedger) {
        return;
      }
      // Input may have changed while the default account was loading.
      hadChanges = _cardCategory != null ||
          (_cardEditorKey.currentState?.hasDraftChanges ?? false);
      if (!hadChanges &&
          (_cardEditorKey.currentState
                  ?.applyDefaultAccountIfUntouched(accountId) ??
              false)) {
        _cardInitialAccountId = accountId;
      }
    }
    if (!mounted ||
        _selectedType != previousIndex ||
        _cardLedgerId != previousLedger) {
      return;
    }
    _moreCategoriesFallback.value = null;
    setState(() {
      _selectedType = index;
      _cardCategory = null;
      _cardDirty = crossesTransfer ? false : hadChanges;
    });
    if (widget.embeddedInParallelPane) {
      if (crossesTransfer) {
        _clearParallelDraft();
      } else {
        _scheduleSyncParallelDraft();
      }
    }
  }

  void _showLatestAfterRecording() {
    if (widget.editingTransactionId != null || _homeScrollScheduled) return;
    if (widget.embeddedInParallelPane) {
      ref.read(homeScrollToTopProvider.notifier).state++;
      return;
    }
    final route = ModalRoute.of(context);
    if (route == null) return;
    _homeScrollScheduled = true;
    final homeScroll = ref.read(homeScrollToTopProvider.notifier);
    // Wait for the editor to exit, including after a series of saves.
    unawaited(route.completed.then((_) {
      if (homeScroll.mounted) homeScroll.state++;
    }));
  }

  Future<void> _saveTransaction(
    Category c,
    String kind,
    AmountEditorResult res, {
    required int targetLedgerId,
  }) async {
    int? createdTxId;
    await persistRecordingDraft(ref,
        ledgerId: targetLedgerId,
        category: c,
        kind: kind,
        result: res,
        editingId: widget.editingTransactionId ?? _retryTransactionId,
        onCreated: (id) {
          _retryTransactionId = id;
          createdTxId = id;
        });
    final savedTxId =
        widget.editingTransactionId ?? createdTxId ?? _retryTransactionId;
    if (savedTxId != null && widget.onTransactionSaved != null) {
      await widget.onTransactionSaved!(
        savedTxId,
        kind: kind,
        amount: res.amount,
        categoryName: c.name,
        accountId: res.accountId,
        note: res.note,
        ledgerId: targetLedgerId,
      );
    }
    // 更新小组件数据（后台执行，不阻塞UI）
    if (mounted) {
      _showLatestAfterRecording();
      updateAppWidget(ref);
    }
    _retryTransactionId = null;
    final stayOpenAndReset = widget.embeddedInParallelPane || res.continueAdding;
    if (stayOpenAndReset && mounted) {
      setState(() {
        _cardEditorKey = GlobalKey<AmountEditorSheetState>();
        _cardReset = true;
        _cardCategory = null;
        _cardDirty = false;
        _retryTransactionId = null;
        _cardInitialDate = DateTime.now();
      });
      if (widget.embeddedInParallelPane) {
        _clearParallelDraft();
      }
    }
    if (!stayOpenAndReset && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (stayOpenAndReset && mounted) {
      showBeeToast(
        context,
        AppLocalizations.of(context).transactionSavedNextCategory,
        tone: BeeTone.success,
      );
    }
    // 反馈：轻微触感 + 系统点击音
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
  }
}

/// 平行视界右栏记账顶部的一行扁平快捷入口（语音 / 拍照 / 相册），
/// 仅在 `embeddedInParallelPane == true` 时展示，手机单栏完全不受影响。
class _ParallelQuickEntryStrip extends StatelessWidget {
  const _ParallelQuickEntryStrip({
    required this.voiceLabel,
    required this.cameraLabel,
    required this.galleryLabel,
    required this.onVoice,
    required this.onCamera,
    required this.onGallery,
  });

  final String voiceLabel;
  final String cameraLabel;
  final String galleryLabel;
  final VoidCallback onVoice;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final iconColor = theme.colorScheme.onSurfaceVariant;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      fontSize: 12,
      height: 1.2,
      fontWeight: FontWeight.w500,
      color: theme.colorScheme.onSurface,
    );

    Widget buildPill({
      required Key key,
      required String icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Material(
          color: cards.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: cards.divider, width: 0.8),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: key,
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BeeLineIcon(icon, size: 14, color: iconColor),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      key: const ValueKey('parallel-editor-quick-actions'),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          buildPill(
            key: const ValueKey('parallel-quick-voice'),
            icon: 'Mic',
            label: voiceLabel,
            onTap: onVoice,
          ),
          const SizedBox(width: 8),
          buildPill(
            key: const ValueKey('parallel-quick-camera'),
            icon: 'Camera',
            label: cameraLabel,
            onTap: onCamera,
          ),
          const SizedBox(width: 8),
          buildPill(
            key: const ValueKey('parallel-quick-gallery'),
            icon: 'Image',
            label: galleryLabel,
            onTap: onGallery,
          ),
        ],
      ),
    );
  }
}
