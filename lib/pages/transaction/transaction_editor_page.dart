import 'dart:async';
import 'dart:io';

import '../shared/scaffold/widgets/page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';

import 'package:image_picker/image_picker.dart';

import '../../ai/core/bill_info.dart';
import '../../ai/providers/ai_provider_config.dart';
import '../../ai/providers/ai_provider_manager.dart';
import '../../ai/providers/local_network_url.dart';
import '../../config/ai_feature_flags.dart';
import '../ai/providers/bindings/ai_provider_editor.dart';
import '../../l10n/app_localizations.dart';
import '../../providers.dart';
import '../../providers/ai_config_providers.dart';
import '../../services/ai/ai_capture_queue.dart';
import '../../services/ai/billing_image_service.dart';
import '../../utils/category_utils.dart';
import '../../utils/image_billing_helper.dart';
import '../../utils/voice_billing_helper.dart';
import '../../data/db.dart';
import '../../data/repositories/local/local_repository.dart';
import '../../utils/shared_ledger_picker_filter.dart';
import 'recording/bindings/amount_editor_sheet.dart';
import 'recording/bindings/transfer_form.dart';
import 'recording/bindings/recording_category_section.dart';
import 'recording/bindings/recording_save.dart';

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
  });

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
  int? _cardInitialAccountId;
  late int _cardLedgerId;
  late DateTime _cardInitialDate;
  bool _hasPrefilledDraft = false;
  double? _prefilledAmount;
  String? _prefilledNote;
  String? _prefilledCurrencyCode;
  List<File> _prefilledAttachments = const [];
  int? _prefilledTransferFromAccountId;
  int? _prefilledTransferToAccountId;
  AIServiceProviderConfig? _visionProvider;
  AIServiceProviderConfig? _speechProvider;
  AIServiceProviderConfig? _textProvider;

  @override
  void dispose() {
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
    _initializeCardEditor();
    _loadActiveProviderName();
  }

  Future<void> _loadActiveProviderName() async {
    final text =
        await AIProviderManager.getProviderForCapability(AICapabilityType.text);
    final vision = await AIProviderManager.getProviderForCapability(
        AICapabilityType.vision);
    final speech = await AIProviderManager.getProviderForCapability(
        AICapabilityType.speech);
    if (mounted) {
      setState(() {
        _textProvider = text;
        _visionProvider = vision;
        _speechProvider = speech;
      });
    }
  }

  String _providerIconName(AIServiceProviderConfig? p) {
    final id = p?.id.toLowerCase() ?? '';
    final url = p?.baseUrl.toLowerCase() ?? '';
    if (id.contains('gemini') || url.contains('generativelanguage')) {
      return 'G';
    }
    if (id.contains('openrouter') || url.contains('openrouter')) {
      return 'OR';
    }
    if (id.contains('lm_studio') || isLocalNetworkUrl(p?.baseUrl ?? '')) {
      return 'LM';
    }
    if (id.contains('zhipu') || url.contains('bigmodel')) {
      return 'Z';
    }
    return 'AI';
  }

  String _capabilitySummary(
      AIServiceProviderConfig? p, AppLocalizations l10n) {
    if (p == null || !p.isValid) return l10n.aiQuickCaptureNotConfigured;
    final caps = <String>[
      if (p.supportsText) l10n.aiQuickCaptureCapText,
      if (p.supportsVision) l10n.aiQuickCaptureCapVision,
      if (p.supportsSpeech) l10n.aiQuickCaptureCapVoice,
    ];
    return caps.isEmpty ? l10n.aiQuickCaptureNoModels : caps.join(' · ');
  }

  Future<void> _selectDefaultProvider() async {
    var providers = await AIProviderManager.getProviders();
    var binding = await AIProviderManager.getCapabilityBinding();
    if (!mounted) return;
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      backgroundColor:
          BeeCardTheme.fromBrightness(Theme.of(context).brightness).surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final sheetTheme = Theme.of(ctx);
          final sheetL10n = AppLocalizations.of(ctx);
          final cards = BeeCardTheme.fromBrightness(sheetTheme.brightness);
          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    sheetL10n.aiQuickCaptureDefaultProviderTitle,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                for (final p in providers)
                  ListTile(
                    leading: CircleAvatar(
                      radius: 15,
                      backgroundColor: cards.soft,
                      foregroundColor: sheetTheme.colorScheme.primary,
                      child: Text(
                        _providerIconName(p),
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                    title: Text(p.name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                    subtitle: Text(
                      _capabilitySummary(p, sheetL10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: sheetTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: sheetL10n.aiQuickCaptureConfigureModels,
                          icon: Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: sheetTheme.colorScheme.onSurfaceVariant,
                          ),
                          onPressed: () async {
                            final saved = await showDialog<bool>(
                              context: ctx,
                              builder: (_) => AIProviderEditor(provider: p),
                            );
                            if (saved == true && ctx.mounted) {
                              providers = await AIProviderManager.getProviders();
                              binding = await AIProviderManager
                                  .getCapabilityBinding();
                              setSheetState(() {});
                              await _loadActiveProviderName();
                            }
                          },
                        ),
                        Icon(
                          p.id == binding.visionProviderId
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: p.id == binding.visionProviderId
                              ? sheetTheme.colorScheme.primary
                              : sheetTheme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                    onTap: () => Navigator.pop(ctx, p.id),
                  ),
                const Divider(height: 1),
                ListTile(
                  leading: CircleAvatar(
                    radius: 15,
                    backgroundColor: cards.soft,
                    foregroundColor: sheetTheme.colorScheme.primary,
                    child: const BeeLineIcon('Plus', size: 16),
                  ),
                  title: Text(AppLocalizations.of(ctx).aiProviderAddTitle,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    'OpenAI-compatible / OpenRouter / Gemini / LM Studio',
                    style: TextStyle(
                      fontSize: 12,
                      color: sheetTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  onTap: () async {
                    final saved = await showDialog<bool>(
                      context: ctx,
                      builder: (_) => const AIProviderEditor(),
                    );
                    if (saved == true && ctx.mounted) {
                      providers = await AIProviderManager.getProviders();
                      binding = await AIProviderManager.getCapabilityBinding();
                      setSheetState(() {});
                      await _loadActiveProviderName();
                    }
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
    if (selectedId != null) {
      await AIProviderManager.setActiveProviderForAll(selectedId);
      await _loadActiveProviderName();
    }
  }

  Future<void> _captureImageDraft(ImageSource source) async {
    final picked =
        await ImageBillingHelper.pickAndConfirmForQueue(context, ref, source);
    if (picked == null || !mounted) return;
    ref.read(aiCaptureQueueProvider.notifier).enqueueBatch(
          picked.files,
          ledgerId: picked.ledgerId,
          keepOriginal: picked.keepOriginal,
        );
    showBeeToast(
      context,
      AppLocalizations.of(context).aiCaptureQueuedItems(picked.files.length),
    );
  }

  Future<void> _applyNextReadyDraft([String? jobId]) async {
    final notifier = ref.read(aiCaptureQueueProvider.notifier);
    final consumed = jobId != null
        ? notifier.consumeJobWithFiles(jobId)
        : notifier.consumeNextReadyWithFiles();
    if (consumed == null || !mounted) return;

    final autoAttach = ref.read(smartBillingAutoAttachmentProvider);
    final attachments = <File>[];
    if (autoAttach && consumed.files.isNotEmpty) {
      final imageService = BillingImageService();
      for (final file in consumed.files) {
        try {
          final prepared = await imageService.prepare(
            file,
            keepOriginal: consumed.keepOriginal,
          );
          attachments.add(prepared.attachment);
        } catch (_) {
          if (file.existsSync()) attachments.add(file);
        }
      }
    }
    if (!mounted) return;
    await _applyBillDraft(consumed.bill, attachments: attachments);
  }

  Future<void> _applyBillDraft(
    BillInfo bill, {
    List<File> attachments = const [],
  }) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(repositoryProvider);
    final ledger = await repo.getLedgerById(_cardLedgerId);
    final ledgerCurrency =
        (ledger?.currency.isNotEmpty ?? false) ? ledger!.currency : 'CNY';
    final wantedCurrency = (bill.currency ?? ledgerCurrency).toUpperCase();
    final accounts = await repo.getAllAccounts();

    int? matchAccount(String? name) {
      if (name == null || name.trim().isEmpty) return null;
      final target = name.trim().toLowerCase();
      final pool = accounts
          .where((a) =>
              !a.hidden && a.currency.toUpperCase() == wantedCurrency)
          .toList();
      final hit = pool
              .where((a) => a.name.toLowerCase().trim() == target)
              .firstOrNull ??
          pool
              .where((a) =>
                  a.name.toLowerCase().contains(target) ||
                  target.contains(a.name.toLowerCase()))
              .firstOrNull;
      return hit?.id;
    }

    if (bill.type == BillType.transfer) {
      final fromId = matchAccount(bill.account) ?? widget.initialAccountId;
      final toId = matchAccount(bill.toAccount) ?? widget.initialToAccountId;
      if (!mounted) return;
      setState(() {
        _selectedType = 2;
        _cardCategory = null;
        _cardInitialDate = bill.time ?? _cardInitialDate;
        _hasPrefilledDraft = true;
        _prefilledAmount = bill.amount?.abs();
        _prefilledNote = bill.note;
        _prefilledCurrencyCode = bill.currency;
        _prefilledAttachments = attachments;
        _prefilledTransferFromAccountId = fromId;
        _prefilledTransferToAccountId = toId;
        _cardReset = false;
        _cardDirty = true;
        _transferEditorKey = GlobalKey<TransferFormState>();
      });
      showBeeToast(
        context,
        AppLocalizations.of(context).aiCaptureExtractedReview,
        tone: BeeTone.success,
      );
      return;
    }
    final kind = bill.type == BillType.income ? 'income' : 'expense';

    Category? matchedCategory;
    if (bill.category != null && bill.category!.trim().isNotEmpty) {
      final cats = await ref.read(
          recordingCategoriesProvider((ledgerId: _cardLedgerId, kind: kind))
              .future);
      final target = bill.category!.trim().toLowerCase();
      String catLabel(Category c) =>
          CategoryUtils.displayName(c.name, l10n, kind: kind)
              .toLowerCase()
              .trim();
      matchedCategory = cats
              .where((c) =>
                  c.name.toLowerCase().trim() == target ||
                  catLabel(c) == target)
              .firstOrNull ??
          cats
              .where((c) =>
                  c.name.toLowerCase().contains(target) ||
                  target.contains(c.name.toLowerCase()) ||
                  catLabel(c).contains(target) ||
                  target.contains(catLabel(c)))
              .firstOrNull;
    }

    int? matchedAccountId = matchAccount(bill.account);
    if (matchedAccountId == null &&
        wantedCurrency == ledgerCurrency.toUpperCase()) {
      matchedAccountId = _cardInitialAccountId;
    }

    if (!mounted) return;
    setState(() {
      _selectedType = kind == 'income' ? 1 : 0;
      if (matchedCategory != null) _cardCategory = matchedCategory;
      _cardInitialAccountId = matchedAccountId;
      _cardInitialDate = bill.time ?? _cardInitialDate;
      _hasPrefilledDraft = true;
      _prefilledAmount = bill.amount?.abs();
      _prefilledNote = bill.note;
      _prefilledCurrencyCode = bill.currency;
      _prefilledAttachments = attachments;
      _cardReset = false;
      _cardDirty = true;
      _cardEditorKey = GlobalKey<AmountEditorSheetState>();
    });
    showBeeToast(
      context,
      'Extracted — review and save',
      tone: BeeTone.success,
    );
  }

  void _showCaptureErrorDialog(CaptureJob job) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => BeeDialog(
        title: Text(job.label),
        content: Text(job.errorMessage ?? l10n.aiChatGenericFailure),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(aiCaptureQueueProvider.notifier).dismiss(job.id);
            },
            child: Text(l10n.commonDelete),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(aiCaptureQueueProvider.notifier).retryManual(job.id);
            },
            child: Text(l10n.aiProviderTestAllRetry),
          ),
        ],
      ),
    );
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
            child: Column(children: [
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
                  backLabel: l10n.commonBack,
                  onBack: () => Navigator.maybePop(context),
                  moreLabel: l10n.txFlagMoreOptions,
                  onMore: kind == 'transfer'
                      ? null
                      : () =>
                          _cardEditorKey.currentState?.showRecordingOptions(),
                  onChanged: _changeType),
              if (AiFeatureFlags.enableQuickCaptureBarInEditor &&
                  widget.editingTransactionId == null &&
                  ref.watch(aiConfigProvider).enabled)
                Builder(builder: (context) {
                  final primary = _visionProvider ?? _textProvider;
                  final canVision = (_visionProvider?.isValid ?? false) &&
                      (_visionProvider?.supportsVision ?? false);
                  final canSpeech = (_speechProvider?.isValid ?? false) &&
                      (_speechProvider?.supportsSpeech ?? false);
                  final canText = (_textProvider?.isValid ?? false) &&
                      (_textProvider?.supportsText ?? false);
                  final cs = Theme.of(context).colorScheme;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: cards.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: _selectDefaultProvider,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4, vertical: 4),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 12,
                                      backgroundColor: cards.soft,
                                      foregroundColor: cs.primary,
                                      child: Text(
                                        _providerIconName(primary),
                                        style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        primary?.name ??
                                            l10n.aiQuickCaptureProviderFallback,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    BeeLineIcon(
                                      'MessageSquare',
                                      size: 13,
                                      color: canText
                                          ? cs.primary
                                          : cs.onSurfaceVariant
                                              .withValues(alpha: 0.35),
                                    ),
                                    const SizedBox(width: 4),
                                    BeeLineIcon(
                                      'Images',
                                      size: 13,
                                      color: canVision
                                          ? cs.primary
                                          : cs.onSurfaceVariant
                                              .withValues(alpha: 0.35),
                                    ),
                                    const SizedBox(width: 4),
                                    BeeLineIcon(
                                      'Mic',
                                      size: 13,
                                      color: canSpeech
                                          ? cs.primary
                                          : cs.onSurfaceVariant
                                              .withValues(alpha: 0.35),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(Icons.expand_more,
                                        size: 16, color: cs.onSurfaceVariant),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: canVision
                                ? l10n.fabActionGallery
                                : l10n.aiQuickCaptureVisionUnsupported,
                            style: IconButton.styleFrom(
                              backgroundColor: canVision
                                  ? cards.soft
                                  : cards.soft.withValues(alpha: 0.4),
                              foregroundColor: canVision
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant.withValues(alpha: 0.35),
                            ),
                            icon: const BeeLineIcon('Images', size: 18),
                            onPressed: canVision
                                ? () => AiFeatureFlags.enableDraftPrefillFromEditor
                                    ? _captureImageDraft(ImageSource.gallery)
                                    : ImageBillingHelper.pickImageForBilling(
                                        context, ref)
                                : null,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: canVision
                                ? l10n.fabActionCamera
                                : l10n.aiQuickCaptureVisionUnsupported,
                            style: IconButton.styleFrom(
                              backgroundColor: canVision
                                  ? cards.soft
                                  : cards.soft.withValues(alpha: 0.4),
                              foregroundColor: canVision
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant.withValues(alpha: 0.35),
                            ),
                            icon: const BeeLineIcon('Camera', size: 18),
                            onPressed: canVision
                                ? () => AiFeatureFlags.enableDraftPrefillFromEditor
                                    ? _captureImageDraft(ImageSource.camera)
                                    : ImageBillingHelper.openCameraForBilling(
                                        context, ref)
                                : null,
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: !AiFeatureFlags.enableVoiceCaptureInEditor
                                ? l10n.aiQuickCaptureVoiceDisabled
                                : canSpeech
                                    ? l10n.fabActionVoice
                                    : l10n.aiQuickCaptureVoiceUnsupported,
                            style: IconButton.styleFrom(
                              backgroundColor: (AiFeatureFlags
                                          .enableVoiceCaptureInEditor &&
                                      canSpeech)
                                  ? cards.soft
                                  : cards.soft.withValues(alpha: 0.4),
                              foregroundColor: (AiFeatureFlags
                                          .enableVoiceCaptureInEditor &&
                                      canSpeech)
                                  ? cs.onSurface
                                  : cs.onSurfaceVariant.withValues(alpha: 0.35),
                            ),
                            icon: const BeeLineIcon('Mic', size: 18),
                            onPressed: (AiFeatureFlags
                                        .enableVoiceCaptureInEditor &&
                                    canSpeech)
                                ? () => VoiceBillingHelper.startVoiceBilling(
                                    context, ref)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              if (AiFeatureFlags.enableQuickCaptureBarInEditor &&
                  widget.editingTransactionId == null)
                Builder(builder: (context) {
                  final jobs = ref.watch(aiCaptureQueueProvider);
                  if (jobs.isEmpty) return const SizedBox.shrink();
                  final cs = Theme.of(context).colorScheme;
                  final readyCount = jobs
                      .where((j) => j.status == CaptureJobStatus.ready)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: cards.soft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: cs.outlineVariant.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 6, 8, 4),
                            child: Row(
                              children: [
                                Icon(Icons.auto_awesome,
                                    size: 14, color: cs.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    'AI Capture Queue (${jobs.length})',
                                    style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                                if (readyCount > 0)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                    ),
                                    onPressed: () => _applyNextReadyDraft(),
                                    icon: const Icon(
                                        Icons.check_circle_outline,
                                        size: 14),
                                    label: Text(
                                      readyCount == 1
                                          ? l10n.aiCaptureFillDraft
                                          : '${l10n.aiCaptureFillDraft} ($readyCount)',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 150),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding:
                                  const EdgeInsets.fromLTRB(8, 0, 8, 6),
                              itemCount: jobs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 4),
                              itemBuilder: (context, index) {
                                final job = jobs[index];
                                final isFailed =
                                    job.status == CaptureJobStatus.failed;
                                final isReady =
                                    job.status == CaptureJobStatus.ready;
                                final thumb = job.files.isNotEmpty &&
                                        job.files.first.existsSync()
                                    ? job.files.first
                                    : null;
                                return InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: isReady
                                      ? () => _applyNextReadyDraft(job.id)
                                      : isFailed ||
                                              job.status ==
                                                  CaptureJobStatus.waitingRetry
                                          ? () => _showCaptureErrorDialog(job)
                                          : null,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: isFailed
                                          ? cs.errorContainer
                                          : cs.surface,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        if (thumb != null)
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            child: Image.file(
                                              thumb,
                                              width: 28,
                                              height: 28,
                                              fit: BoxFit.cover,
                                            ),
                                          )
                                        else
                                          const Icon(Icons.receipt_long,
                                              size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                job.label,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: isFailed
                                                      ? cs.onErrorContainer
                                                      : cs.onSurface,
                                                ),
                                              ),
                                              Text(
                                                switch (job.status) {
                                                  CaptureJobStatus.queued =>
                                                    l10n.aiCaptureQueued,
                                                  CaptureJobStatus.running =>
                                                    l10n.aiCaptureProcessing,
                                                  CaptureJobStatus
                                                        .waitingRetry =>
                                                    l10n.v4RecordingRetry,
                                                  CaptureJobStatus.failed =>
                                                    l10n.commonFailed,
                                                  CaptureJobStatus.ready =>
                                                    l10n.aiCaptureFillDraft,
                                                },
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: isFailed
                                                      ? cs.onErrorContainer
                                                      : cs.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (job.status ==
                                            CaptureJobStatus.running)
                                          const Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 6),
                                            child: SizedBox(
                                              width: 14,
                                              height: 14,
                                              child:
                                                  CircularProgressIndicator(
                                                      strokeWidth: 1.8),
                                            ),
                                          )
                                        else if (isReady)
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 6),
                                            ),
                                            onPressed: () =>
                                                _applyNextReadyDraft(job.id),
                                            child: Text(l10n.aiCaptureFill,
                                                style: const TextStyle(
                                                    fontSize: 11)),
                                          ),
                                        if (isFailed ||
                                            job.status ==
                                                CaptureJobStatus.waitingRetry)
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            iconSize: 16,
                                            icon: Icon(
                                              Icons.info_outline_rounded,
                                              color: isFailed
                                                  ? cs.error
                                                  : cs.onSurfaceVariant,
                                            ),
                                            onPressed: () =>
                                                _showCaptureErrorDialog(job),
                                          ),
                                        if (isFailed)
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            iconSize: 16,
                                            icon: Icon(Icons.refresh_rounded,
                                                color: cs.primary),
                                            onPressed: () => ref
                                                .read(aiCaptureQueueProvider
                                                    .notifier)
                                                .retryManual(job.id),
                                          ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          iconSize: 15,
                                          icon: Icon(Icons.close,
                                              color: cs.onSurfaceVariant),
                                          onPressed: () => ref
                                              .read(aiCaptureQueueProvider
                                                  .notifier)
                                              .dismiss(job.id),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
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
                                  }
                                },
                                onTransferComplete: () {
                                  _showLatestAfterRecording();
                                  Navigator.pop(context);
                                },
                                initialFromAccountId: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft &&
                                            _prefilledTransferFromAccountId !=
                                                null
                                        ? _prefilledTransferFromAccountId
                                        : widget.initialAccountId),
                                initialToAccountId: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft &&
                                            _prefilledTransferToAccountId !=
                                                null
                                        ? _prefilledTransferToAccountId
                                        : widget.initialToAccountId),
                                editingTransactionId:
                                    widget.editingTransactionId,
                                initialAmount: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledAmount
                                        : widget.initialAmount),
                                initialNote: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledNote
                                        : widget.initialNote),
                                initialDate: _cardInitialDate,
                                initialTagIds:
                                    _cardReset ? null : widget.initialTagIds,
                                initialPendingAttachments: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledAttachments
                                        : null),
                                initialExcludeFromStats:
                                    widget.initialExcludeFromStats,
                                initialExcludeFromBudget:
                                    widget.initialExcludeFromBudget,
                                initialCurrencyCode: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledCurrencyCode
                                        : widget.initialCurrencyCode),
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
                                    onSelected: (category) => setState(() {
                                          _cardCategory = category;
                                          _cardDirty = true;
                                        })),
                                moreCategoriesFallback: _moreCategoriesFallback,
                                canSubmit: _cardCategory != null,
                                onLedgerChanged:
                                    widget.editingTransactionId == null &&
                                            !widget.isCopy
                                        ? _changeCardLedger
                                        : null,
                                externalDraftChanged: _cardDirty,
                                initialDate: _cardInitialDate,
                                initialAmount: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledAmount
                                        : widget.initialAmount),
                                initialNote: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledNote
                                        : widget.initialNote),
                                initialAccountId: _cardInitialAccountId,
                                initialTagIds:
                                    _cardReset ? null : widget.initialTagIds,
                                initialPendingAttachments: _cardReset
                                    ? null
                                    : (_hasPrefilledDraft
                                        ? _prefilledAttachments
                                        : null),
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
                                    : (_hasPrefilledDraft
                                        ? _prefilledCurrencyCode
                                        : widget.initialCurrencyCode),
                                initialNativeAmount: _cardReset
                                    ? null
                                    : widget.initialNativeAmount,
                                allowContinueAdding: !widget.isCopy &&
                                    widget.editingTransactionId == null,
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
                                    }
                                  }
                                }),
              ),
            ]),
          ))),
    );
  }

  Future<void> _changeCardLedger(int ledgerId) async {
    final kind = _selectedType == 1 ? 'income' : 'expense';
    final accountId = await defaultRecordingAccount(ref, kind, ledgerId);
    if (!mounted) return;
    ref.read(currentLedgerIdProvider.notifier).state = ledgerId;
    _moreCategoriesFallback.value = null;
    setState(() {
      _cardLedgerId = ledgerId;
      _cardInitialAccountId = accountId;
      _cardCategory = null;
      _cardDirty = false;
      _cardReset = true;
      _cardInitialDate = DateTime.now();
      _retryTransactionId = null;
      _cardEditorKey = GlobalKey<AmountEditorSheetState>();
    });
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
      _hasPrefilledDraft = false;
      _prefilledAmount = null;
      _prefilledNote = null;
      _prefilledCurrencyCode = null;
      _prefilledAttachments = const [];
      _prefilledTransferFromAccountId = null;
      _prefilledTransferToAccountId = null;
      _cardDirty = crossesTransfer ? false : hadChanges;
    });
  }

  void _showLatestAfterRecording() {
    if (widget.editingTransactionId != null || _homeScrollScheduled) return;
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
    await persistRecordingDraft(ref,
        ledgerId: targetLedgerId,
        category: c,
        kind: kind,
        result: res,
        editingId: widget.editingTransactionId ?? _retryTransactionId,
        onCreated: (id) => _retryTransactionId = id);
    // 更新小组件数据（后台执行，不阻塞UI）
    if (mounted) {
      _showLatestAfterRecording();
      updateAppWidget(ref);
    }
    _retryTransactionId = null;
    if (res.continueAdding && mounted) {
      setState(() {
        _cardEditorKey = GlobalKey<AmountEditorSheetState>();
        _cardReset = true;
        _cardCategory = null;
        _prefilledAttachments = const [];
        _cardDirty = false;
        _retryTransactionId = null;
        _cardInitialDate = DateTime.now();
      });
    }
    if (!res.continueAdding && mounted && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    if (res.continueAdding && mounted) {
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
