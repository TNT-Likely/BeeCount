import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

import '../../../../data/db.dart' as db;
import '../../../../data/repositories/base_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../styles/tokens.dart';
import '../../../../utils/account_type_utils.dart';
import '../../../../utils/category_utils.dart';
import '../../../../utils/currencies.dart';
import '../../../shared/resources/bindings/recording_category_icon.dart';
import '../../../shared/selectors/category_selector_dialog.dart';

/// User-confirmed balance reconciliation / valuation / debt update decision.
class AccountReconcileDecision {
  const AccountReconcileDecision({
    required this.targetBalance,
    required this.createTransaction,
    required this.ledgerId,
    this.categoryId,
    required this.excludeFromStats,
    required this.excludeFromBudget,
  });

  final double targetBalance;
  final bool createTransaction;
  final int ledgerId;
  final int? categoryId;
  final bool excludeFromStats;
  final bool excludeFromBudget;
}

/// Role-appropriate label for the reconcile / valuation / debt update action.
String accountReconcileActionLabel(AppLocalizations l, String accountType) {
  switch (accountType) {
    case 'loan':
      return l.accountReconcileUpdateDebt;
    case 'investment':
    case 'social_fund':
    case 'insurance':
      return l.accountReconcileUpdateMarketValue;
    case 'real_estate':
    case 'vehicle':
      return l.accountReconcileUpdateValuation;
    default:
      return l.accountReconcileAdjustBalance;
  }
}

String _defaultBalanceCategoryLabel(BuildContext context) {
  final locale = Localizations.localeOf(context);
  if (locale.languageCode == 'zh') {
    final isTrad = locale.scriptCode == 'Hant' ||
        locale.countryCode == 'TW' ||
        locale.countryCode == 'HK' ||
        locale.countryCode == 'MO';
    return isTrad ? '平帳' : '平账';
  }
  return 'Balance';
}

String formatReconcileAmount(double value, String currency,
    {bool includePlus = false}) {
  final symbol = getDistinctCurrencySymbol(currency);
  final sign = value < 0
      ? '−'
      : includePlus && value > 0
          ? '+'
          : '';
  return '$sign$symbol${value.abs().toStringAsFixed(2)}';
}

class _ReconcilePreload {
  const _ReconcilePreload({
    required this.defaultLedgerId,
    required this.writableLedgers,
    required this.incomeCategories,
    required this.expenseCategories,
  });

  final int defaultLedgerId;
  final List<db.Ledger> writableLedgers;
  final List<db.Category> incomeCategories;
  final List<db.Category> expenseCategories;
}

Future<_ReconcilePreload> _preloadReconcileData({
  required BaseRepository repo,
  required int accountId,
  required int preferredLedgerId,
}) async {
  final resolved = await repo.resolveDefaultReconcileLedgerId(
    accountId: accountId,
    preferredLedgerId: preferredLedgerId,
  );
  final allLedgers = await repo.getAllLedgers();
  final writableLedgers = allLedgers
      .where((ledger) => !ledger.isShared || ledger.myRole == 'owner')
      .toList()
    ..sort((a, b) {
      if (a.isShared != b.isShared) return a.isShared ? 1 : -1;
      return a.id.compareTo(b.id);
    });
  final defaultLedgerId = resolved != null &&
          writableLedgers.any((ledger) => ledger.id == resolved)
      ? resolved
      : (writableLedgers.firstOrNull?.id ?? preferredLedgerId);
  final incomeCategories = (await repo.getUsableCategories('income'))
      .where((cat) => cat.name != '平账')
      .toList();
  final expenseCategories = (await repo.getUsableCategories('expense'))
      .where((cat) => cat.name != '平账')
      .toList();
  return _ReconcilePreload(
    defaultLedgerId: defaultLedgerId,
    writableLedgers: writableLedgers,
    incomeCategories: incomeCategories,
    expenseCategories: expenseCategories,
  );
}

/// Full Unified Reconcile / Update Valuation / Update Debt modal sheet,
/// launched from Account Detail primary CTA or `···` menu.
Future<AccountReconcileDecision?> showAccountReconcileSheet(
  BuildContext context, {
  required BaseRepository repo,
  required db.Account account,
  required double currentBalance,
  required int preferredLedgerId,
}) async {
  final preload = await _preloadReconcileData(
    repo: repo,
    accountId: account.id,
    preferredLedgerId: preferredLedgerId,
  );
  if (!context.mounted) return null;
  final l = AppLocalizations.of(context);
  return showBeeSheet<AccountReconcileDecision>(
    context,
    title: accountReconcileActionLabel(l, account.type),
    child: _AccountReconcileSheetBody(
      accountType: account.type,
      currency: account.currency,
      currentBalance: currentBalance,
      fixedTargetBalance: null,
      preload: preload,
    ),
  );
}

/// Confirmation modal sheet launched from Account Edit when the user already
/// typed a new balance in the edit form and tapped Save.
Future<AccountReconcileDecision?> showAccountBalanceConfirmSheet(
  BuildContext context, {
  required BaseRepository repo,
  required int accountId,
  required String accountType,
  required String currency,
  required double currentBalance,
  required double targetBalance,
  required int preferredLedgerId,
}) async {
  final preload = await _preloadReconcileData(
    repo: repo,
    accountId: accountId,
    preferredLedgerId: preferredLedgerId,
  );
  if (!context.mounted) return null;
  final l = AppLocalizations.of(context);
  return showBeeSheet<AccountReconcileDecision>(
    context,
    title: l.accountBalanceAdjustmentTitle,
    child: _AccountReconcileSheetBody(
      accountType: accountType,
      currency: currency,
      currentBalance: currentBalance,
      fixedTargetBalance: targetBalance,
      preload: preload,
    ),
  );
}

class _AccountReconcileSheetBody extends StatefulWidget {
  const _AccountReconcileSheetBody({
    required this.accountType,
    required this.currency,
    required this.currentBalance,
    required this.fixedTargetBalance,
    required this.preload,
  });

  final String accountType;
  final String currency;
  final double currentBalance;
  final double? fixedTargetBalance;
  final _ReconcilePreload preload;

  @override
  State<_AccountReconcileSheetBody> createState() =>
      _AccountReconcileSheetBodyState();
}

class _AccountReconcileSheetBodyState
    extends State<_AccountReconcileSheetBody> {
  late final TextEditingController _amountController;
  late bool _createTransaction;
  late bool _excludeFromStats;
  late bool _excludeFromBudget;
  late int _ledgerId;
  int? _categoryId;
  db.Category? _selectedCategory;
  late bool _creditOverpayment;
  late bool _loanOverpayment;
  late bool _canToggleLoanOverpayment;
  String? _errorText;

  bool get _hasInput => widget.fixedTargetBalance == null;
  bool get _isLoan => widget.accountType == 'loan';
  bool get _isCreditCard => widget.accountType == 'credit_card';
  bool get _hasWritableLedger => widget.preload.writableLedgers.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final isValuationStyle = isValuationStyleAccountType(widget.accountType);
    _createTransaction = isValuationStyle && _hasWritableLedger;
    _excludeFromStats = isValuationStyle;
    _excludeFromBudget = isValuationStyle;
    _ledgerId = widget.preload.defaultLedgerId;
    _creditOverpayment = widget.currentBalance > 0;
    _canToggleLoanOverpayment = _isLoan && widget.currentBalance > 0;
    _loanOverpayment = _canToggleLoanOverpayment;
    final initialText = _isLoan
        ? widget.currentBalance.abs().toStringAsFixed(2)
        : _isCreditCard
            ? widget.currentBalance.abs().toStringAsFixed(2)
            : widget.currentBalance.toStringAsFixed(2);
    _amountController = TextEditingController(text: initialText);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? _parsedTargetBalance() {
    if (widget.fixedTargetBalance != null) return widget.fixedTargetBalance;
    final parsed = double.tryParse(_amountController.text.trim());
    if (parsed == null || !parsed.isFinite) return null;
    if (_isLoan) {
      if (parsed < 0) return null;
      return _loanOverpayment
          ? parsed.abs()
          : (parsed == 0 ? 0.0 : -parsed.abs());
    }
    if (_isCreditCard) {
      if (parsed < 0) return null;
      return parsed == 0 ? 0.0 : (_creditOverpayment ? parsed : -parsed);
    }
    return parsed;
  }

  List<db.Category> _categoriesForDelta(double delta) => delta >= 0
      ? widget.preload.incomeCategories
      : widget.preload.expenseCategories;

  void _syncCategoryDirection(double? target) {
    if (_categoryId == null || target == null) return;
    final delta = target - widget.currentBalance;
    final expectedKind = delta >= 0 ? 'income' : 'expense';
    final selected = _selectedCategory;
    if (selected != null && selected.kind == expectedKind) return;
    final valid = _categoriesForDelta(delta);
    if (!valid.any((c) => c.id == _categoryId)) {
      _categoryId = null;
      _selectedCategory = null;
    }
  }

  Future<void> _pickLedger() async {
    final ledgers = widget.preload.writableLedgers;
    if (ledgers.length <= 1) return;
    final l = AppLocalizations.of(context);
    final chosen = await showBeeSheet<int>(
      context,
      title: l.accountReconcileSelectLedger,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final ledger in ledgers)
              BeeMenuRow(
                key: ValueKey('reconcile-ledger-option-${ledger.id}'),
                title: ledger.name,
                subtitle: ledger.currency,
                selected: ledger.id == _ledgerId,
                leading: const BeeLineIcon('BookOpen', size: 18),
                trailing: ledger.id == _ledgerId
                    ? const BeeLineIcon('Check', size: 16)
                    : null,
                onTap: () => Navigator.pop(context, ledger.id),
              ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _ledgerId = chosen);
    }
  }

  Future<void> _pickCategory(double delta) async {
    final l = AppLocalizations.of(context);
    final kind = delta >= 0 ? 'income' : 'expense';
    final defaultLabel = _defaultBalanceCategoryLabel(context);
    var pickedDefault = false;
    final chosen = await showCategorySelector(
      context,
      type: kind,
      currentCategoryId: _categoryId,
      includeParentCategories: true,
      excludeNames: const ['平账'],
      ledgerId: _ledgerId,
      title: l.accountReconcileSelectCategory,
      defaultOptionLabel: defaultLabel,
      defaultOptionIcon: const BeeLineIcon('Scale', size: 18),
      isDefaultSelected: _categoryId == null,
      onDefaultSelected: () => pickedDefault = true,
    );
    if (!mounted) return;
    if (pickedDefault) {
      setState(() {
        _categoryId = null;
        _selectedCategory = null;
      });
    } else if (chosen != null) {
      setState(() {
        _categoryId = chosen.id;
        _selectedCategory = chosen;
      });
    }
  }

  Widget _buildPickerRow(
    BuildContext context, {
    required Key key,
    required Widget icon,
    required String label,
    required String value,
    required bool enabled,
    VoidCallback? onTap,
    bool isTop = false,
    bool isBottom = false,
  }) {
    final theme = Theme.of(context);
    final radius = BorderRadius.vertical(
      top: isTop ? const Radius.circular(16) : Radius.zero,
      bottom: isBottom ? const Radius.circular(16) : Radius.zero,
    );
    return InkWell(
      key: key,
      borderRadius: radius,
      onTap: enabled ? onTap : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              SizedBox(width: 22, height: 22, child: Center(child: icon)),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (enabled) ...[
                const SizedBox(width: 4),
                BeeLineIcon('ChevronRight', size: 15, color: theme.hintColor),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExclusionToggle(
    BuildContext context, {
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final accent = theme.colorScheme.primary;
    final radius = BorderRadius.circular(13);
    return Semantics(
      checked: selected,
      button: true,
      child: Material(
        color: selected ? accent.withValues(alpha: .12) : cards.soft,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? accent : Colors.transparent,
            width: 1,
          ),
        ),
        child: InkWell(
          key: key,
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BeeLineIcon(
                    selected ? 'CircleCheck' : 'Circle',
                    size: 15,
                    color: selected ? accent : theme.hintColor,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected
                            ? theme.colorScheme.onSurface
                            : theme.hintColor,
                      ),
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

  void _handleConfirm(bool createTx) {
    final l = AppLocalizations.of(context);
    final target = _parsedTargetBalance();
    if (target == null) {
      setState(() => _errorText = l.v4AmountInvalid);
      return;
    }
    if (_hasInput && (target - widget.currentBalance).abs() < 0.0000001) {
      setState(() => _errorText = l.accountBalanceUnchanged);
      return;
    }
    final effectiveCreateTx = createTx && _hasWritableLedger;
    Navigator.pop(
      context,
      AccountReconcileDecision(
        targetBalance: target,
        createTransaction: effectiveCreateTx,
        ledgerId: _ledgerId,
        categoryId: effectiveCreateTx ? _categoryId : null,
        excludeFromStats: effectiveCreateTx ? _excludeFromStats : false,
        excludeFromBudget: effectiveCreateTx ? _excludeFromBudget : false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final symbol = getDistinctCurrencySymbol(widget.currency);
    final target = _parsedTargetBalance();
    final delta = target == null ? null : target - widget.currentBalance;

    final currentLabel = _isLoan
        ? (widget.currentBalance > 0
            ? l.loanOverpayment
            : l.valuationCurrentDebt)
        : l.accountBalanceCurrent;
    final currentText = _isLoan
        ? (widget.currentBalance <= 0
            ? formatReconcileAmount(widget.currentBalance.abs(), widget.currency)
            : formatReconcileAmount(widget.currentBalance, widget.currency,
                includePlus: true))
        : formatReconcileAmount(widget.currentBalance, widget.currency);
    final targetText = target == null
        ? '—'
        : (_isLoan
            ? (target > 0
                ? formatReconcileAmount(target, widget.currency,
                    includePlus: true)
                : formatReconcileAmount(target.abs(), widget.currency))
            : formatReconcileAmount(target, widget.currency));
    final diffText = delta == null
        ? '—'
        : formatReconcileAmount(delta, widget.currency, includePlus: true);
    final diffColor = delta == null || delta == 0
        ? BeeTokens.textSecondary(context)
        : delta > 0
            ? BeeTokens.success(context)
            : BeeTokens.error(context);

    final selectedLedger = widget.preload.writableLedgers
        .firstWhereOrNull((ledger) => ledger.id == _ledgerId);
    final ledgerName = selectedLedger?.name ?? '#$_ledgerId';
    final canSwitchLedger = widget.preload.writableLedgers.length > 1;

    final effectiveDelta = delta ?? 0.0;
    final activeCategories = _categoriesForDelta(effectiveDelta);
    final selectedCategory = _categoryId == null
        ? null
        : (_selectedCategory?.id == _categoryId
            ? _selectedCategory
            : activeCategories.firstWhereOrNull((c) => c.id == _categoryId));
    final categoryLabel = selectedCategory != null
        ? CategoryUtils.getDisplayName(
            selectedCategory.name,
            context,
            kind: effectiveDelta >= 0 ? 'income' : 'expense',
          )
        : _defaultBalanceCategoryLabel(context);

    final cards = BeeCardTheme.of(context);
    final theme = Theme.of(context);
    final extraOptions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: cards.soft,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPickerRow(
                context,
                key: const ValueKey('reconcile-ledger-chip'),
                icon: BeeLineIcon('BookOpen',
                    size: 17, color: theme.colorScheme.onSurface),
                label: l.accountReconcileLedgerLabel,
                value: ledgerName,
                enabled: canSwitchLedger,
                onTap: canSwitchLedger ? _pickLedger : null,
                isTop: true,
              ),
              Divider(
                height: 1,
                indent: 14,
                endIndent: 14,
                color: theme.dividerColor,
              ),
              _buildPickerRow(
                context,
                key: const ValueKey('reconcile-category-chip'),
                icon: selectedCategory != null
                    ? RecordingCategoryIcon(
                        category: selectedCategory,
                        size: 18,
                      )
                    : BeeLineIcon('Scale',
                        size: 17, color: theme.colorScheme.onSurface),
                label: l.accountReconcileCategoryLabel,
                value: categoryLabel,
                enabled: true,
                onTap: () => _pickCategory(effectiveDelta),
                isBottom: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildExclusionToggle(
                context,
                key: const ValueKey('reconcile-exclude-stats-chip'),
                label: l.accountReconcileExcludeStats,
                selected: _excludeFromStats,
                onTap: () =>
                    setState(() => _excludeFromStats = !_excludeFromStats),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildExclusionToggle(
                context,
                key: const ValueKey('reconcile-exclude-budget-chip'),
                label: l.accountReconcileExcludeBudget,
                selected: _excludeFromBudget,
                onTap: () =>
                    setState(() => _excludeFromBudget = !_excludeFromBudget),
              ),
            ),
          ],
        ),
      ],
    );

    final createDescription = switch ((_excludeFromStats, _excludeFromBudget)) {
      (true, true) => l.accountReconcileCreateDescExcludeBoth(categoryLabel),
      (true, false) => l.accountReconcileCreateDescExcludeStats(categoryLabel),
      (false, true) => l.accountReconcileCreateDescExcludeBudget(categoryLabel),
      (false, false) =>
        l.accountReconcileCreateDescIncludeBoth(categoryLabel),
    };

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_hasInput) ...[
            if (_isCreditCard) ...[
              BeeSegmented<bool>(
                key: const ValueKey('reconcile-credit-kind'),
                items: [
                  BeeSegment(false, l.creditCardOwed),
                  BeeSegment(true, l.creditCardOverpayment),
                ],
                value: _creditOverpayment,
                onChanged: (v) => setState(() {
                  _creditOverpayment = v;
                  _errorText = null;
                  _syncCategoryDirection(_parsedTargetBalance());
                }),
              ),
              const SizedBox(height: 10),
            ],
            if (_isLoan && _canToggleLoanOverpayment) ...[
              BeeSegmented<bool>(
                key: const ValueKey('reconcile-loan-kind'),
                items: [
                  BeeSegment(false, l.valuationCurrentDebt),
                  BeeSegment(true, l.loanOverpayment),
                ],
                value: _loanOverpayment,
                onChanged: (v) => setState(() {
                  _loanOverpayment = v;
                  _errorText = null;
                  _syncCategoryDirection(_parsedTargetBalance());
                }),
              ),
              const SizedBox(height: 10),
            ],
            BeeField(
              key: const ValueKey('reconcile-target-input'),
              label: _isLoan
                  ? (_loanOverpayment
                      ? l.loanOverpayment
                      : l.valuationCurrentDebt)
                  : l.accountBalanceAfterAdjustment,
              hint: _isLoan
                  ? l.valuationDebtHint
                  : l.accountInitialBalanceHint,
              controller: _amountController,
              error: _errorText,
              prefixIcon: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(symbol),
              ),
              keyboardType: TextInputType.numberWithOptions(
                decimal: true,
                signed: !_isLoan && !_isCreditCard,
              ),
              onChanged: (_) => setState(() {
                _errorText = null;
                _syncCategoryDirection(_parsedTargetBalance());
              }),
            ),
            if (_isLoan && !_canToggleLoanOverpayment) ...[
              const SizedBox(height: 6),
              Text(
                l.accountReconcileLoanInputHint,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.45,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ],
            const SizedBox(height: 12),
          ] else ...[
            Text(
              l.accountBalanceAdjustmentChooseAction,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 14),
          ],
          BeeAccountBalanceAdjustment(
            currentLabel: currentLabel,
            currentAmount: currentText,
            targetLabel: l.accountBalanceAfterAdjustment,
            targetAmount: targetText,
            differenceLabel: l.accountBalanceDifference,
            differenceAmount: diffText,
            differenceColor: diffColor,
            options: [
              BeeBalanceAdjustmentOption(
                createTransaction: false,
                title: l.accountBalanceAdjustmentOnly,
                description: l.accountBalanceAdjustmentOnlyMessage,
                confirmLabel: l.accountBalanceAdjustmentConfirmOnly,
              ),
              BeeBalanceAdjustmentOption(
                createTransaction: true,
                title: l.accountBalanceAdjustmentCreate,
                description: createDescription,
                confirmLabel: l.accountBalanceAdjustmentConfirmCreate,
              ),
            ],
            createTransaction: _hasWritableLedger ? _createTransaction : false,
            onModeChanged: (v) {
              if (v && !_hasWritableLedger) return;
              setState(() => _createTransaction = v);
            },
            extraOptions: _hasWritableLedger ? extraOptions : null,
            onConfirm: _handleConfirm,
          ),
          if (!_hasWritableLedger) ...[
            const SizedBox(height: 10),
            Text(
              l.accountReconcileNoWritableLedgerHint,
              key: const ValueKey('reconcile-no-writable-ledger-hint'),
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
