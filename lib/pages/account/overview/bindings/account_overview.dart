part of '../../accounts_page.dart';

mixin _AccountsOverviewBindings on ConsumerState<AccountsPage> {
  String _assetAccountFilter = 'all';
  bool _assetOriginalCurrency = false;
  bool _assetCompositionByGroup = false;
  String? _assetCurrency;
  int? _assetTrendIndex;
  final _assetListController = ScrollController();
  final _assetHiddenKey = GlobalKey();
  final _masterListKey = GlobalKey();
  bool _assetLocatingHidden = false;
  int? _selectedAccountId;
  int? _selectedAccountLedgerId;
  bool _selectedExpandStatement = false;
  bool Function()? _registeredPopHandler;
  void _updateAssetView(VoidCallback update) => setState(update);

  void _clearSelectedAccount() {
    if (!mounted) return;
    if (_selectedAccountId == null) return;
    setState(() {
      _selectedAccountId = null;
      _selectedAccountLedgerId = null;
      _selectedExpandStatement = false;
    });
  }

  void _clearTabPopHandler() {
    if (_registeredPopHandler != null &&
        ref.read(tabPopHandlerProvider) == _registeredPopHandler) {
      ref.read(tabPopHandlerProvider.notifier).state = null;
    }
    _registeredPopHandler = null;
  }

  void _syncTabPopHandler({required bool active}) {
    if (!widget.asTab) return;
    if (active) {
      if (_registeredPopHandler == null) {
        _registeredPopHandler = () {
          if (!mounted || ref.read(bottomTabIndexProvider) != 2) return false;
          if (_selectedAccountId == null) return false;
          _clearSelectedAccount();
          return true;
        };
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _registeredPopHandler != null) {
            ref.read(tabPopHandlerProvider.notifier).state =
                _registeredPopHandler;
          }
        });
      }
    } else if (_registeredPopHandler != null) {
      final old = _registeredPopHandler;
      _registeredPopHandler = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(tabPopHandlerProvider) == old) {
          ref.read(tabPopHandlerProvider.notifier).state = null;
        }
      });
    }
  }

  Widget _buildMasterHeader(BuildContext context, AppLocalizations l) =>
      BeePageHeader(
          title: widget.asTab ? l.tabAssets : l.accountsTitle,
          leading:
              widget.asTab || ParallelWorkspaceScope.shouldHideBackButton(context)
                  ? null
                  : const BackButton(),
          actions: [
            DecoratedBox(
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: .12)),
                child: BeeIconButton(
                    label: l.accountAddTooltip,
                    icon: const BeeLineIcon('Plus'),
                    onPressed: () => _addAccount(
                        context, ref, ref.read(currentLedgerIdProvider)))),
            BeeIconButton(
                label: l.commonSettings,
                icon: const BeeLineIcon('Ellipsis'),
                onPressed: _showAssetMore),
          ]);

  Widget _buildAccountsShell(
    BuildContext context,
    AppLocalizations l10n,
    BeeDualPaneMetrics dualPane,
  ) {
    final isParallelPrimary = ParallelWorkspaceScope.isPrimaryPaneOf(context);
    final masterColumn = KeyedSubtree(
      key: _masterListKey,
      child: Column(
        children: [
          _buildMasterHeader(context, l10n),
          Expanded(child: _buildAccountsBody(context)),
        ],
      ),
    );

    if (isParallelPrimary) {
      _syncTabPopHandler(active: false);
      return masterColumn;
    }

    final ledgerId = ref.watch(currentLedgerIdProvider);
    final accounts = ref.watch(allAccountsStreamProvider).valueOrNull;

    // Ledger-scoped selection invalidation: switching ledger or deleting/hiding
    // the selected account clears stale selection immediately.
    if (_selectedAccountId != null &&
        _selectedAccountLedgerId != null &&
        _selectedAccountLedgerId != ledgerId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _clearSelectedAccount());
    }
    final db.Account? selectedAccount = (_selectedAccountId != null &&
            (_selectedAccountLedgerId == null ||
                _selectedAccountLedgerId == ledgerId) &&
            accounts != null)
        ? accounts.where((a) => a.id == _selectedAccountId).firstOrNull
        : null;
    if (_selectedAccountId != null &&
        accounts != null &&
        selectedAccount == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _clearSelectedAccount());
    }

    final showNarrowEmbeddedDetail =
        !dualPane.isDualPane && selectedAccount != null;
    _syncTabPopHandler(active: showNarrowEmbeddedDetail);

    if (dualPane.isDualPane && accounts != null && accounts.isNotEmpty) {
      final detailPane = selectedAccount != null
          ? AccountDetailPage(
              key: ValueKey('embedded-account-${selectedAccount.id}'),
              account: selectedAccount,
              initialExpandStatement: _selectedExpandStatement,
              embedded: true,
              showBackButton: false,
              onClose: _clearSelectedAccount,
            )
          : Center(
              key: const ValueKey('assets-dual-pane-placeholder'),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: BeeEmptyState(
                  title: l10n.accountSelectTitle,
                  icon: const Icon(Icons.account_balance_wallet_outlined,
                      size: 36),
                ),
              ),
            );
      return BeeTwoPane(
        key: const ValueKey('assets-dual-pane'),
        metrics: dualPane,
        primaryFlex: 44,
        secondaryFlex: 56,
        divider: VerticalDivider(
          width: dualPane.gap,
          thickness: 0.6,
          color: BeeCardTheme.of(context).divider,
        ),
        primary: masterColumn,
        secondary: detailPane,
      );
    }

    if (showNarrowEmbeddedDetail) {
      final detailView = AccountDetailPage(
        key: ValueKey('embedded-account-${selectedAccount.id}'),
        account: selectedAccount,
        initialExpandStatement: _selectedExpandStatement,
        embedded: true,
        showBackButton: true,
        onClose: _clearSelectedAccount,
      );
      return BeeActivePane(
        maxWidth: 720,
        child: widget.asTab
            ? detailView
            : PopScope(
                canPop: false,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) _clearSelectedAccount();
                },
                child: detailView,
              ),
      );
    }

    return BeeActivePane(
      maxWidth: 720,
      child: masterColumn,
    );
  }

  Map<String, List<db.Account>>? get _reorderingGroups;
  Map<String, List<db.Account>> _groupAccounts(List<db.Account> accounts);
  void _onReorder(
      String type, List<db.Account> accounts, int oldIndex, int newIndex);

  Widget _buildAccountsBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accountDisplay = AccountCardDisplayData.watch(ref);
    final ledgerId = ref.watch(currentLedgerIdProvider);
    final accountsAsync = ref.watch(allAccountsStreamProvider);
    final primaryColor = ref.watch(displaySkinPrimaryColorProvider);
    final allStatsAsync = ref.watch(allAccountStatsProvider);
    final allStatementsAsync = ref.watch(allCreditCardStatementsProvider);
    final netWorthByCurrencyAsync =
        ref.watch(netWorthBreakdownByCurrencyProvider);
    final compositionAsync = ref.watch(assetCompositionProvider);
    return accountsAsync.when(
      skipLoadingOnReload: true,
      data: (accounts) {
        final groups = _reorderingGroups ?? _groupAccounts(accounts);

        final inParallel = ParallelWorkspaceScope.isParallelOf(context);
        final topPadding = 8.0.scaled(context, ref);
        final bottomPadding = inParallel
            ? 24.0
            : widget.asTab
                ? 8.0.scaled(context, ref) +
                    56 +
                    MediaQuery.of(context).padding.bottom +
                    24
                : 24 + MediaQuery.paddingOf(context).bottom;

        return LayoutBuilder(
          builder: (context, constraints) {
            final emptyMinHeight =
                (constraints.maxHeight - topPadding - bottomPadding)
                    .clamp(0.0, double.infinity);
            return ListView(
              controller: _assetListController,
              padding: EdgeInsets.only(
                left: 17,
                right: 17,
                top: topPadding,
                bottom: bottomPadding,
              ),
              children: [
                if (accounts.isEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: emptyMinHeight),
                    child: Align(
                      alignment: const Alignment(0, -0.15),
                      child: _buildEmptyAccountsCard(
                        context,
                        l10n,
                        primaryColor,
                        ledgerId,
                      ),
                    ),
                  )
                else ...[
              // 资产汇总及图表分别使用受控业务组件。
              _buildNetWorthAndCompositionCard(
                context,
                ref,
                netWorthByCurrencyAsync,
                compositionAsync,
                primaryColor,
              ),

              BeeAssetAccountToolbar(
                  items: [
                    BeeSegment('all', l10n.v4AssetsAllAccounts),
                    BeeSegment('assets', l10n.assetAccounts),
                    BeeSegment('liabilities', l10n.liabilityAccounts)
                  ],
                  value: _assetAccountFilter,
                  onChanged: (value) =>
                      setState(() => _assetAccountFilter = value),
                  searchLabel: l10n.commonSearch,
                  onSearch: () => _showAssetSearch(accounts),
                  orderLabel: l10n.v4AssetsOrder,
                  onOrder: () => _showAssetOrder(accounts)),

              if ((_assetAccountFilter == 'assets' &&
                      !accounts.any((a) => !a.hidden && isAssetType(a.type))) ||
                  (_assetAccountFilter == 'liabilities' &&
                      !accounts
                          .any((a) => !a.hidden && isLiabilityType(a.type))))
                BeeSurface(child: BeeStatus(label: l10n.widgetNoAccounts)),

              // 2. 统一 4 大分组（日常资金 / 信用与负债 / 投资与储蓄 / 固定与应收）
              ..._buildAccountGroupSections(
                context: context,
                l10n: l10n,
                groupsByType: groups,
                allStats: allStatsAsync.valueOrNull,
                allStatements: allStatementsAsync.valueOrNull,
                primaryColor: primaryColor,
                ledgerId: ledgerId,
                accountDisplay: accountDisplay,
              ),

              // 3. 已隐藏账户分区(账户隐藏 #240,D2:主列表退场,
              // 分区头小计与净资产卡差额对账)
              HiddenAccountsSectionBinding(
                key: _assetHiddenKey,
                compact: true,
                accounts: accounts.where((a) => a.hidden).toList(),
                allStats: allStatsAsync.valueOrNull,
                allStatements: allStatementsAsync.valueOrNull,
                display: accountDisplay,
                primaryColor: primaryColor,
                onTap: (account) => _viewAccountDetail(context, ref, account),
                onStatementTap: (account) => _viewAccountDetail(
                  context,
                  ref,
                  account,
                  expandStatement: true,
                ),
                onEdit: (account) =>
                    _editAccount(context, ref, account, ledgerId),
                onRestore: (account) => _restoreAccount(context, ref, account),
              ),
            ],
          ],
        );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => BeeStatus(
          label: l10n.commonError,
          tone: BeeTone.error,
          detail: err.toString(),
          action: BeeButton(
              label: l10n.helpCenterRetry,
              onPressed: () => ref.invalidate(allAccountsStreamProvider))),
    );
  }

  Widget _buildEmptyAccountsCard(
    BuildContext context,
    AppLocalizations l10n,
    Color primaryColor,
    int ledgerId,
  ) {
    final isDark = BeeTokens.isDark(context);
    final softTint = primaryColor.withValues(alpha: isDark ? 0.16 : 0.14);
    final ringTint = primaryColor.withValues(alpha: isDark ? 0.30 : 0.28);

    return Container(
      key: const ValueKey('accounts-empty-card'),
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: BeeTokens.surface(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: BeeTokens.border(context),
          width: 1,
        ),
      ),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: -42,
            child: IgnorePointer(
              child: Container(
                width: 240,
                height: 140,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      softTint,
                      softTint.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.72],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: softTint,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: ringTint, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: BeeLineIcon(
                    'Wallet',
                    size: 32,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.accountsEmptyTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                    color: BeeTokens.textPrimary(context),
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 260),
                  child: Text(
                    l10n.accountsEmptyDescription,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.6,
                      color: BeeTokens.textSecondary(context),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: BeeButton(
                    label: l10n.accountsEmptyAction,
                    icon: const BeeLineIcon('Plus', size: 18),
                    onPressed: () => _addAccount(context, ref, ledgerId),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetWorthAndCompositionCard(
      BuildContext context,
      WidgetRef ref,
      AsyncValue<
              Map<
                  String,
                  ({
                    double totalAssets,
                    double totalLiabilities,
                    double netWorth
                  })>>
          netWorthAsync,
      AsyncValue<List<({String type, double totalBalance})>> compositionAsync,
      Color primaryColor) {
    final l = AppLocalizations.of(context);
    final multiCurrency = ref.watch(multiCurrencyActiveProvider);
    final baseCurrency = ref.watch(baseCurrencyProvider).toUpperCase();
    final singleActiveCurrency =
        netWorthAsync.valueOrNull?.keys.firstOrNull?.toUpperCase();
    final displayCurrencyCode =
        multiCurrency ? baseCurrency : (singleActiveCurrency ?? baseCurrency);
    final showComposition = (netWorthAsync.valueOrNull?.length ?? 1) <= 1 ||
        (!_assetOriginalCurrency && multiCurrency);
    final composition = multiCurrency
        ? ref.watch(convertedAssetCompositionProvider)
        : compositionAsync;
    final view = showComposition
        ? ref.watch(assetTrendViewProvider)
        : AssetTrendView.trend;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      netWorthAsync.when(
          skipLoadingOnReload: true,
          data: (data) => _buildNetWorthContent(context, ref, data),
          loading: () => const BeeSurface(
              child: SizedBox(
                  height: 160,
                  child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2)))),
          error: (_, __) => BeeStatus(
              label: l.commonError,
              tone: BeeTone.error,
              action: BeeButton(
                  label: l.helpCenterRetry,
                  onPressed: () =>
                      ref.invalidate(netWorthBreakdownByCurrencyProvider)))),
      const SizedBox(height: 11),
      BeeAssetChartSection<AssetTrendView>(
          compact: true,
          title: view == AssetTrendView.trend
              ? l.netWorthTrendTitle
              : l.assetComposition,
          titleAccessory: view == AssetTrendView.composition
              ? _buildCompositionDimensionToggle(context, l)
              : null,
          segments: [
            BeeSegment(AssetTrendView.trend, l.v4AssetsTrend),
            BeeSegment(AssetTrendView.composition, l.v4AssetsComposition,
                enabled: showComposition)
          ],
          selected: view,
          onSelected: (value) =>
              ref.read(assetTrendViewProvider.notifier).select(value),
          child: view == AssetTrendView.trend
              ? _buildNetWorthChartInline(context, ref)
              : composition.when(
                  skipLoadingOnReload: true,
                  data: (data) {
                    final positiveItems =
                        data.where((item) => item.totalBalance > 0).toList();
                    final positiveTotal = positiveItems.fold<double>(
                        0.0, (sum, item) => sum + item.totalBalance);
                    final allocations = positiveItems.map((item) {
                      final group = getAccountGroup(item.type);
                      return BeeAssetAllocation(
                        label: getAccountTypeLabel(context, item.type),
                        value: item.totalBalance,
                        amount: _overviewAmount(
                          item.totalBalance,
                          currency: displayCurrencyCode,
                          showCurrency: true,
                        ),
                        color: getColorForAccountType(item.type, primaryColor),
                        groupKey: group.name,
                        groupLabel: getAccountGroupLabel(context, group),
                        groupColor: getAccountGroupColor(group),
                      );
                    }).toList();
                    return BeeAssetComposition(
                      hidden: ref.watch(hideAmountsProvider),
                      totalLabel: l.positiveAssetBalance,
                      totalAmount: _overviewAmount(
                        positiveTotal,
                        currency: displayCurrencyCode,
                        showCurrency: true,
                      ),
                      formatAmount: (v) => _overviewAmount(
                        v,
                        currency: displayCurrencyCode,
                        showCurrency: true,
                      ),
                      mergedOthersLabelBuilder: (count) =>
                          l.assetCompositionOtherCount(count),
                      groupCountSubtitleBuilder: (count) =>
                          l.assetCompositionGroupCount(count),
                      groupMode: _assetCompositionByGroup,
                      items: allocations,
                      note: data.any((d) => d.totalBalance < 0)
                          ? l.negativeAssetBalanceHint
                          : null,
                    );
                  },
                  loading: () => const SizedBox(
                      height: 110,
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2))),
                  error: (_, __) =>
                      BeeStatus(label: l.commonError, tone: BeeTone.error)))
    ]);
  }

  Widget _buildCompositionDimensionToggle(
    BuildContext context,
    AppLocalizations l,
  ) {
    final theme = Theme.of(context);
    final colors = BeeCardTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget pill({
      required Key key,
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: key,
            borderRadius: BorderRadius.circular(7),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              decoration: BoxDecoration(
                color: selected ? colors.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                boxShadow: selected && !isDark
                    ? const [
                        BoxShadow(
                          color: Color(0x0F202A36),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? theme.colorScheme.onSurface
                      : theme.hintColor,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.soft,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          pill(
            key: const ValueKey('asset-composition-dim-type'),
            label: l.assetCompositionByType,
            selected: !_assetCompositionByGroup,
            onTap: () {
              if (_assetCompositionByGroup) {
                setState(() => _assetCompositionByGroup = false);
              }
            },
          ),
          pill(
            key: const ValueKey('asset-composition-dim-group'),
            label: l.assetCompositionByGroup,
            selected: _assetCompositionByGroup,
            onTap: () {
              if (!_assetCompositionByGroup) {
                setState(() => _assetCompositionByGroup = true);
              }
            },
          ),
        ],
      ),
    );
  }

  String _overviewAmount(double value,
      {String? currency, bool showCurrency = false}) {
    final selectedLocale = ref.watch(languageProvider);
    final isChinese = selectedLocale?.languageCode == 'zh' ||
        (selectedLocale == null &&
            Localizations.localeOf(context).languageCode == 'zh');
    return formatDisplayAmount(value,
        currencyCode:
            currency ?? ref.watch(currentLedgerProvider).valueOrNull?.currency,
        showCurrency: showCurrency,
        useCompactFormat: ref.watch(compactAmountProvider),
        isChineseLocale: isChinese,
        signed: false);
  }

  Widget _buildNetWorthContent(
      BuildContext context,
      WidgetRef ref,
      Map<String,
              ({double totalAssets, double totalLiabilities, double netWorth})>
          byCurrency) {
    final l = AppLocalizations.of(context);
    final multi = ref.watch(multiCurrencyActiveProvider);
    final converted = ref.watch(convertedNetWorthProvider).valueOrNull;
    final base = ref.watch(baseCurrencyProvider).toUpperCase();
    final useCompact = ref.watch(compactAmountProvider);
    final isConverted = multi && converted != null && !_assetOriginalCurrency;
    final code = byCurrency.containsKey(_assetCurrency)
        ? _assetCurrency!
        : byCurrency.containsKey(base)
            ? base
            : byCurrency.keys.firstOrNull ?? base;
    final original = byCurrency[code] ??
        (totalAssets: 0.0, totalLiabilities: 0.0, netWorth: 0.0);
    final assets = isConverted ? converted.totalAssets : original.totalAssets;
    final liabilities =
        isConverted ? converted.totalLiabilities : original.totalLiabilities;
    final net = isConverted ? converted.netWorth : original.netWorth;
    final displayCode = isConverted ? base : code;
    final allAccounts =
        ref.watch(allAccountsStreamProvider).valueOrNull ??
            const <db.Account>[];
    final anyHidden = allAccounts.any((a) => a.hidden);
    final includedHiddenCount =
        allAccounts.where((a) => a.hidden && !a.excludeFromTotal).length;
    final excludedCount = allAccounts.where((a) => a.excludeFromTotal).length;
    final summary = BeeAssetSummary(
        compact: true,
        title: l.accountTotalBalance,
        balances: [
          BeeAssetAmount(
              _overviewAmount(net,
                  currency: displayCode,
                  showCurrency: isConverted || byCurrency.length > 1),
              approximate: isConverted)
        ],
        assetsLabel: l.totalAssets,
        assets: [
          _overviewAmount(assets,
              currency: displayCode,
              showCurrency: isConverted || byCurrency.length > 1)
        ],
        liabilitiesLabel: l.totalLiabilities,
        liabilities: [
          _overviewAmount(liabilities.abs(),
              currency: displayCode,
              showCurrency: isConverted || byCurrency.length > 1)
        ],
        hidden: ref.watch(hideAmountsProvider),
        privacyLabel:
            ref.watch(hideAmountsProvider) ? l.v4AmountsShow : l.v4AmountsHide,
        onPrivacy: () => ref.read(hideAmountsProvider.notifier).state =
            !ref.read(hideAmountsProvider),
        unitLabel: isConverted
            ? l.v4RecordingConvertedLabel(base)
            : '$displayCode · ${l.v4AssetsOriginal}',
        onUnit: () => _showAssetCurrency(byCurrency.keys.toList()),
        currencies: !isConverted && byCurrency.length > 1
            ? [for (final c in byCurrency.keys) BeeSegment(c, c)]
            : const [],
        currency: code,
        onCurrency: (value) => setState(() => _assetCurrency = value),
        footnote: includedHiddenCount > 0
            ? l.v4AssetsIncludesHidden(includedHiddenCount)
            : excludedCount > 0
                ? l.accountExcludedSummaryCount(excludedCount)
                : l.v4AssetsAllAccounts,
        onFootnote: anyHidden ? _scrollToAssetHidden : null,
        detailLabel: isConverted && converted.missingCurrencies.isNotEmpty
            ? l.unconvertedBadge
            : l.conversionDetailTitle,
        warning: isConverted && converted.missingCurrencies.isNotEmpty,
        onDetails: isConverted
            ? () => _showNetWorthConversionDetail(
                context, ref, converted, byCurrency, base, useCompact)
            : () => showAccountConversionDetailSheet(context, ref,
                title: l.v4AssetsByCurrency,
                entries: [
                  for (final e in byCurrency.entries)
                    AccountConversionEntry(
                        code: e.key,
                        originalValue: e.value.netWorth,
                        convertedValue: null,
                        isBase: true,
                        isMissing: false)
                ],
                baseSymbol: getCurrencySymbol(base),
                useCompact: useCompact));
    if (includedHiddenCount > 0 && excludedCount > 0) {
      final isDark = BeeTokens.isDark(context);
      final warnColor =
          isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          summary,
          const SizedBox(height: 8),
          Container(
            key: const ValueKey('assets-excluded-summary-hint'),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: warnColor.withValues(alpha: isDark ? 0.14 : 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                BeeLineIcon('Info', size: 13, color: warnColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.accountExcludedSummaryCount(excludedCount),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: warnColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    return summary;
  }

  /// 资产卡内嵌净值走势图（完整版：带网格 + 月份标签，非缩略 sparkline），点击进全屏
  /// 趋势页。interactive:false → LineChart 不吞 tap，把点击交给外层 InkWell。
  Widget _buildNetWorthChartInline(BuildContext context, WidgetRef ref) {
    final now = trendTodayAnchor(), l = AppLocalizations.of(context);
    final start = DateTime(now.year, now.month - 5, 1);
    final seriesAsync = ref
        .watch(netWorthTrendSeriesProvider((startDate: start, endDate: now)));
    final hide = ref.watch(hideAmountsProvider),
        base = ref.watch(baseCurrencyProvider);
    return seriesAsync.when(
        skipLoadingOnReload: true,
        data: (series) {
          final monthly = downsampleMonthly(series);
          if (monthly.length < 2) {
            return Padding(
                padding: const EdgeInsets.all(22), child: Text(l.commonEmpty));
          }
          final selected = (_assetTrendIndex ?? monthly.length - 1)
              .clamp(0, monthly.length - 1);
          final point = monthly[selected];
          final labels = monthly.map((p) => '${p.date.month}').toList();
          return BeeAssetTrendPreview(
              values: monthly.map((p) => p.net).toList(),
              labels: labels,
              selected: selected,
              pointLabel: '${point.date.year}/${point.date.month}',
              amount: _overviewAmount(point.net,
                  currency: base, showCurrency: true),
              hidden: hide,
              onSelected: (index) => setState(() => _assetTrendIndex = index),
              detailLabel: '${l.netWorthTrend6M} · $base',
              onDetails: () => ParallelWorkspaceScope.openDetail(
                  context, (_) => const NetWorthTrendPage()));
        },
        error: (_, __) => Padding(
            padding: const EdgeInsets.all(22), child: Text(l.commonError)),
        loading: () => const SizedBox(
            height: 115,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2))));
  }

  /// 净资产折算明细弹窗:每币种原币净值 + 折算后/未折算。复用 showAccountConversionDetailSheet。
  void _showNetWorthConversionDetail(
    BuildContext context,
    WidgetRef ref,
    ConvertedNetWorth converted,
    Map<String,
            ({double totalAssets, double totalLiabilities, double netWorth})>
        nwByCurrency,
    String base,
    bool useCompact,
  ) {
    final l10n = AppLocalizations.of(context);
    final baseSymbol = getCurrencySymbol(base);
    final entries = nwByCurrency.entries.map((e) {
      final code = e.key.toUpperCase();
      return AccountConversionEntry(
        code: code,
        originalValue: e.value.netWorth,
        convertedValue: converted.netByCurrency[code],
        isBase: code == base,
        isMissing: converted.missingCurrencies.contains(code),
      );
    }).toList();
    // 汇率折算脚注（原在资产页首屏）折叠到这里:无缺失→折算日期(>7 天变橙),有缺失→
    // 缺失提示(橙),点击进汇率页管理。
    final hasMissing = converted.missingCurrencies.isNotEmpty;
    final rd = converted.oldestRateDate != null
        ? DateTime.tryParse(converted.oldestRateDate!)
        : null;
    final isStale = !hasMissing &&
        rd != null &&
        DateTime.now().difference(rd) > const Duration(days: 7);
    final footer = Builder(
      builder: (sheetContext) => InkWell(
        onTap: () {
          if (ParallelWorkspaceScope.isParallelOf(context)) {
            Navigator.of(sheetContext).pop();
          }
          ParallelWorkspaceScope.openDetail(
            context,
            (_) => const ExchangeRatePage(),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            hasMissing
                ? l10n.convertedPartialWarning(
                    converted.missingCurrencies.join('/'))
                : l10n.convertedFootnote(converted.oldestRateDate ?? '-'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: (hasMissing || isStale)
                  ? Colors.orange
                  : BeeTokens.textTertiary(context),
            ),
          ),
        ),
      ),
    );
    showAccountConversionDetailSheet(
      context,
      ref,
      title: l10n.conversionDetailTitle,
      entries: entries,
      baseSymbol: baseSymbol,
      useCompact: useCompact,
      footer: footer,
    );
  }

  /// 分组小计折算明细弹窗:每币种原币小计 + 折算后/未折算。复用 showAccountConversionDetailSheet。
  void _showGroupConversionDetail(
    BuildContext context,
    WidgetRef ref, {
    required String groupTitle,
    required Map<String, double> subtotalByCurrency,
    required ({
      double total,
      Map<String, double> convertedByCurrency,
      List<String> missingCurrencies
    }) result,
    required String baseSymbol,
    required String base,
    required bool useCompact,
  }) {
    final entries = subtotalByCurrency.entries.map((e) {
      final code = e.key.toUpperCase();
      return AccountConversionEntry(
        code: code,
        originalValue: e.value,
        convertedValue: result.convertedByCurrency[code],
        isBase: code == base,
        isMissing: result.missingCurrencies.contains(code),
      );
    }).toList();
    showAccountConversionDetailSheet(
      context,
      ref,
      title: groupTitle,
      entries: entries,
      baseSymbol: baseSymbol,
      useCompact: useCompact,
    );
  }

  /// 构建统一 4 大分组区域（日常资金 / 信用与负债 / 投资与储蓄 / 固定与应收）
  List<Widget> _buildAccountGroupSections({
    required BuildContext context,
    required AppLocalizations l10n,
    required Map<String, List<db.Account>> groupsByType,
    required Map<int, ({double balance, double expense, double income})>?
        allStats,
    Map<int, CreditCardStatement>? allStatements,
    required Color primaryColor,
    required int ledgerId,
    required AccountCardDisplayData accountDisplay,
  }) {
    final unknownTypes = groupsByType.keys
        .where((type) => !accountTypeOrder.contains(type))
        .toList();
    final sections = <Widget>[];
    for (final group in AccountGroup.values) {
      final isLiabilityGroup = group == AccountGroup.liability;
      if (_assetAccountFilter == 'assets' && isLiabilityGroup) continue;
      if (_assetAccountFilter == 'liabilities' && !isLiabilityGroup) continue;

      final typeKeys = [
        ...getAccountTypesInGroup(group),
        if (group == AccountGroup.daily) ...unknownTypes,
      ];
      final visibleAccounts = <db.Account>[
        for (final type in typeKeys)
          if (groupsByType.containsKey(type))
            ...groupsByType[type]!.where((a) => !a.hidden),
      ];
      if (visibleAccounts.isEmpty) continue;

      final includedCurrencies = visibleAccounts
          .where((a) => !a.excludeFromTotal)
          .map((a) => a.currency.toUpperCase())
          .toSet();
      final VoidCallback? onSubtotalTap = includedCurrencies.length > 1
          ? () {
              final subtotalByCurrency = <String, double>{};
              for (final a in visibleAccounts) {
                if (a.excludeFromTotal) continue;
                final bal = allStats?[a.id]?.balance ?? 0.0;
                subtotalByCurrency.update(
                  a.currency.toUpperCase(),
                  (v) => v + bal,
                  ifAbsent: () => bal,
                );
              }
              final base = accountDisplay.base;
              final result = convertAmountsToBase(
                amounts: subtotalByCurrency,
                rates: accountDisplay.rates ?? const {},
                base: base,
              );
              _showGroupConversionDetail(
                context,
                ref,
                groupTitle: getAccountGroupLabel(context, group),
                subtotalByCurrency: subtotalByCurrency,
                result: result,
                baseSymbol: getCurrencySymbol(base),
                base: base,
                useCompact: accountDisplay.compactMoney,
              );
            }
          : null;

      sections.add(AccountGroupSectionBinding(
        key: ValueKey('account-group-${group.name}'),
        group: group,
        accounts: visibleAccounts,
        primaryColor: primaryColor,
        allStats: allStats,
        allStatements: allStatements,
        display: accountDisplay,
        originalCurrency: _assetOriginalCurrency,
        onSubtotalTap: onSubtotalTap,
        onTap: (account) => _viewAccountDetail(context, ref, account),
        onStatementTap: (account) => _viewAccountDetail(
          context,
          ref,
          account,
          expandStatement: true,
        ),
        onEdit: (account) => _editAccount(context, ref, account, ledgerId),
      ));
    }
    return sections;
  }

  Future<void> _showSettingsSheet() async {
    final l = AppLocalizations.of(context);
    await showBeeSheet<void>(context, title: l.commonSettings,
        child: Consumer(builder: (sheet, localRef, _) {
      final accounts = (localRef.watch(allAccountsStreamProvider).valueOrNull ??
              const <db.Account>[])
          .where((account) => !account.hidden)
          .toList();
      final enabled =
          localRef.watch(accountFeatureEnabledProvider).valueOrNull ?? false;
      final expense =
          localRef.watch(defaultExpenseAccountIdProvider).valueOrNull;
      final income = localRef.watch(defaultIncomeAccountIdProvider).valueOrNull;
      final used = localRef.watch(usedCurrenciesProvider).valueOrNull;
      String accountName(int? id) =>
          accounts.where((a) => a.id == id).firstOrNull?.name ??
          l.accountDefaultNone;
      return SingleChildScrollView(
          child: BeeAccountPreferences(
              enabled: enabled,
              enableLabel: l.accountsEnableFeature,
              onEnabled: (value) async {
                await localRef
                    .read(accountFeatureSetterProvider)
                    .setEnabled(value);
                localRef.invalidate(accountFeatureEnabledProvider);
              },
              showDefaults: accounts.isNotEmpty,
              expenseLabel: l.accountDefaultExpenseTitle,
              expenseAccount: accountName(expense),
              onExpenseAccount: () => _showDefaultAccountPicker(sheet,
                  accounts: accounts, current: expense, income: false),
              incomeLabel: l.accountDefaultIncomeTitle,
              incomeAccount: accountName(income),
              onIncomeAccount: () => _showDefaultAccountPicker(sheet,
                  accounts: accounts, current: income, income: true),
              rateLabel: l.exchangeRatePageTitle,
              onRates: used != null && used.length >= 2
                  ? () {
                      Navigator.pop(sheet);
                      ParallelWorkspaceScope.openDetail(
                        context,
                        (_) => const ExchangeRatePage(),
                      );
                    }
                  : null));
    }));
  }

  Future<void> _showDefaultAccountPicker(BuildContext sheet,
      {required List<db.Account> accounts,
      required int? current,
      required bool income}) async {
    final l = AppLocalizations.of(context);
    await showBeeDialog<void>(sheet,
        title:
            income ? l.accountDefaultIncomeTitle : l.accountDefaultExpenseTitle,
        child: Builder(
            builder: (dialog) => BeeAccountPicker(
                    accounts: [
                      for (final a in accounts)
                        BeeAccountChoice(
                            id: '${a.id}',
                            name: a.name,
                            currency: a.currency,
                            detail: getAccountTypeLabel(context, a.type),
                            icon: AccountTypeIcon(type: a.type, size: 22))
                    ],
                    currency: ref.read(baseCurrencyProvider),
                    filterByCurrency: false,
                    selected: current?.toString(),
                    searchLabel: l.commonSearch,
                    emptyLabel: l.widgetNoAccounts,
                    unsetLabel: l.accountDefaultNone,
                    onSelected: (id) async {
                      final setter = ref.read(defaultAccountSetterProvider);
                      if (income) {
                        await setter.setDefaultIncomeAccountId(
                            id == null ? null : int.parse(id));
                        ref.invalidate(defaultIncomeAccountIdProvider);
                      } else {
                        await setter.setDefaultExpenseAccountId(
                            id == null ? null : int.parse(id));
                        ref.invalidate(defaultExpenseAccountIdProvider);
                      }
                      if (dialog.mounted) Navigator.pop(dialog);
                    })));
  }

  Future<void> _addAccount(
      BuildContext context, WidgetRef ref, int ledgerId) async {
    await ParallelWorkspaceScope.openDetail(
      context,
      (_) => AccountEditPage(ledgerId: ledgerId),
    );

    // 只 bump tick:4 个 stats provider 都 ref.watch(statsRefreshProvider),
    // 自动重算且保留旧值,`when` 不会闪 loading。
    // `ref.invalidate` 会清掉 cached value 让 `.when` 走 loading 分支,资产
    // 页 spinner 闪烁 / 整页 reload 体感的根因。
    if (mounted) {
      ref.read(statsRefreshProvider.notifier).state++;
    }
  }

  Future<void> _editAccount(BuildContext context, WidgetRef ref,
      db.Account account, int ledgerId) async {
    await ParallelWorkspaceScope.openDetail(
      context,
      (_) => AccountEditPage(
        account: account,
        ledgerId: ledgerId,
      ),
    );

    if (mounted) {
      ref.read(statsRefreshProvider.notifier).state++;
    }
  }

  void _viewAccountDetail(
    BuildContext context,
    WidgetRef ref,
    db.Account account, {
    bool expandStatement = false,
  }) {
    if (ParallelWorkspaceScope.isPrimaryPaneOf(context)) {
      ref.read(parallelSelectedAccountIdProvider.notifier).state = account.id;
      ref
          .read(parallelSelectedAccountExpandStatementProvider.notifier)
          .state = expandStatement;
      ParallelWorkspaceScope.resetDetailToRoot(context, tabIndex: 2);
      return;
    }
    final inParallel = ParallelWorkspaceScope.isParallelOf(context);
    final layout = BeeWindowScope.layoutOf(context);
    final config = BeeWindowScope.configOf(context);
    final dualPane = layout.resolveDualPane(
      minPrimaryWidth: 320,
      minSecondaryWidth: 384,
      minHeight: 480,
      enabled: !inParallel && config.assetsDualPane,
    );
    if (dualPane.isDualPane) {
      setState(() {
        _selectedAccountId = account.id;
        _selectedAccountLedgerId = ref.read(currentLedgerIdProvider);
        _selectedExpandStatement = expandStatement;
      });
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AccountDetailPage(
          account: account,
          initialExpandStatement: expandStatement,
        ),
      ),
    );
  }

  /// 「已隐藏」分区卡片上的「恢复」快捷入口(账户隐藏 #240)。恢复无需确认
  /// (低风险、可逆,产品设计 01 §3.2),即时生效并推送同步。
  Future<void> _restoreAccount(
      BuildContext context, WidgetRef ref, db.Account account) async {
    final l10n = AppLocalizations.of(context);
    await ref.read(repositoryProvider).setAccountHidden(account.id, false);

    // 账户变更推同步,同 _onReorder 的写法。
    final activeLedgerId = ref.read(currentLedgerIdProvider);
    if (activeLedgerId > 0) {
      unawaited(PostProcessor.sync(ref, ledgerId: activeLedgerId));
    }

    // 只 bump tick,不 invalidate,避免资产页整页 loading 闪烁(同 _addAccount)。
    ref.read(statsRefreshProvider.notifier).state++;

    if (context.mounted) {
      showBeeToast(context, l10n.accountRestoredToast, tone: BeeTone.success);
    }
  }
}
