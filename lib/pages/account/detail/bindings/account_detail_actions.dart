part of '../../account_detail_page.dart';

mixin _AccountDetailActions on ConsumerState<AccountDetailPage> {
  AccountDetailController get c;
  set _point(int? value);
  bool _accountActionBusy = false;
  Future<void> _perform(Future<void> Function() action) async {
    if (_accountActionBusy) return;
    _accountActionBusy = true;
    try {
      await action();
    } catch (error) {
      if (mounted) {
        showBeeToast(
            context, '${AppLocalizations.of(context).commonError}: $error',
            tone: BeeTone.error);
      }
    } finally {
      _accountActionBusy = false;
    }
  }

  void _refresh() {
    ref.invalidate(accountStatsProvider(c.account.id));
    ref.invalidate(creditCardStatementProvider(c.account.id));
    ref.invalidate(accountCategoryStatsProvider);
    ref.invalidate(accountPeriodCategoryStatsProvider);
    ref.invalidate(accountDetailReferencesProvider);
    ref.invalidate(accountRowMetadataProvider);
    unawaited(c.refresh());
  }

  void _closeAfterDelete() {
    if (widget.embedded) {
      widget.onClose?.call();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    } else if (ref.read(parallelSelectedAccountIdProvider) == c.account.id) {
      ref.read(parallelSelectedAccountIdProvider.notifier).state = null;
    }
  }

  Future<void> _edit() async {
    if (c.account.id < 0) return;
    final int ledgerId = ref.read(currentLedgerProvider).valueOrNull?.id ??
        ref.read(currentLedgerIdProvider);
    final changed = await Navigator.push<Object?>(
        context,
        MaterialPageRoute(
            builder: (_) =>
                AccountEditPage(account: c.account, ledgerId: ledgerId)));
    if (!mounted) return;
    if (changed == 'deleted') {
      _closeAfterDelete();
      return;
    }
    final stillExists =
        await ref.read(repositoryProvider).getAccount(c.account.id);
    if (!mounted) return;
    if (stillExists == null) {
      _closeAfterDelete();
      return;
    }
    if (changed == true) _refresh();
  }

  /// 从个人账户详情发起「记一笔 / 转账」时，若当前活跃账本为他人共享账本
  /// （Editor），自动切入本人自有个人账本，避免个人账户流水串入他人账本；
  /// 若名下无任何自有可写账本则提示并拦截。
  Future<({int targetLedgerId, int? restoreLedgerId})?>
      _resolveEditorLedger() async {
    final repo = ref.read(repositoryProvider);
    final currentLedger = await resolveRecordingLedger(context, ref);
    if (!mounted || currentLedger == null) return null;
    final currentLedgerId = currentLedger.id;
    final isJoinedShared =
        currentLedger.isShared && currentLedger.myRole != 'owner';
    if (!isJoinedShared) {
      return (targetLedgerId: currentLedgerId, restoreLedgerId: null);
    }
    final resolved = await repo.resolveDefaultReconcileLedgerId(
      accountId: c.account.id,
      preferredLedgerId: currentLedgerId,
    );
    if (resolved == null) {
      if (mounted) {
        showBeeToast(
          context,
          AppLocalizations.of(context).accountDetailNoOwnedLedgerHint,
          tone: BeeTone.warning,
        );
      }
      return null;
    }
    ref.read(currentLedgerIdProvider.notifier).state = resolved;
    return (targetLedgerId: resolved, restoreLedgerId: currentLedgerId);
  }

  Future<void> _transfer() async {
    final a = c.account;
    if (a.hidden || a.id < 0) return;
    final candidates = (await ref
            .read(repositoryProvider)
            .getAccountsByCurrency(a.currency))
        .where((x) => x.id != a.id && !x.hidden)
        .toList();
    if (!mounted) return;
    if (candidates.isEmpty) {
      final l = AppLocalizations.of(context);
      final add = await showBeeSheet<bool>(context,
          title: l.transferTitle,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l.v4AccountNoPeer),
            const SizedBox(height: 12),
            BeeButton(
                label: l.accountAddButton,
                onPressed: () => Navigator.pop(context, true))
          ]));
      if (add == true && mounted) {
        final ledger = ref.read(currentLedgerIdProvider);
        await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => AccountEditPage(ledgerId: ledger)));
        if (mounted) _refresh();
      }
      return;
    }
    final ledgerSwitch = await _resolveEditorLedger();
    if (ledgerSwitch == null || !mounted) return;
    final isLiability = isLiabilityType(a.type);
    try {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TransactionEditorPage(
                  initialKind: 'transfer',
                  initialAccountId: isLiability ? null : a.id,
                  initialToAccountId: isLiability ? a.id : null,
                  initialCurrencyCode: a.currency,
                  quickAdd: true)));
    } finally {
      if (mounted &&
          ledgerSwitch.restoreLedgerId != null &&
          ref.read(currentLedgerIdProvider) == ledgerSwitch.targetLedgerId) {
        ref.read(currentLedgerIdProvider.notifier).state =
            ledgerSwitch.restoreLedgerId!;
      }
    }
    if (mounted) _refresh();
  }

  Future<void> _record() async {
    if (c.account.hidden || c.account.id < 0) return;
    final ledgerSwitch = await _resolveEditorLedger();
    if (ledgerSwitch == null || !mounted) return;
    try {
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TransactionEditorPage(
                  initialKind: 'expense',
                  initialAccountId: c.account.id,
                  initialCurrencyCode: c.account.currency)));
    } finally {
      if (mounted &&
          ledgerSwitch.restoreLedgerId != null &&
          ref.read(currentLedgerIdProvider) == ledgerSwitch.targetLedgerId) {
        ref.read(currentLedgerIdProvider.notifier).state =
            ledgerSwitch.restoreLedgerId!;
      }
    }
    if (mounted) _refresh();
  }

  Future<void> _reconcile() async {
    if (c.account.id < 0) return;
    final repo = ref.read(repositoryProvider);
    final currentBalance = c.stats.balance;
    final decision = await showAccountReconcileSheet(
      context,
      repo: repo,
      account: c.account,
      currentBalance: currentBalance,
      preferredLedgerId: ref.read(currentLedgerIdProvider),
    );
    if (decision == null || !mounted) return;
    final l = AppLocalizations.of(context);
    await repo.setAccountBalance(
      ledgerId: decision.ledgerId,
      accountId: c.account.id,
      targetBalance: decision.targetBalance,
      createBalanceAdjustment: decision.createTransaction,
      categoryId: decision.categoryId,
      excludeFromStats: decision.excludeFromStats,
      excludeFromBudget: decision.excludeFromBudget,
      note: decision.createTransaction
          ? l.accountBalanceAdjustmentNote(
              formatReconcileAmount(currentBalance, c.account.currency),
              formatReconcileAmount(decision.targetBalance, c.account.currency),
            )
          : null,
    );
    ref.invalidate(accountStatsProvider(c.account.id));
    ref.read(statsRefreshProvider.notifier).state++;
    ref.read(tagListRefreshProvider.notifier).state++;
    unawaited(PostProcessor.sync(ref, ledgerId: decision.ledgerId));
    if (mounted) {
      _refresh();
      showBeeToast(context, l.commonSave, tone: BeeTone.success);
    }
  }

  Future<void> _resolveLegacyNotice({required bool keepOld}) async {
    final notice = c.legacyNotice;
    if (notice == null || c.account.id < 0) return;
    final repo = ref.read(repositoryProvider);
    final preferredLedgerId = ref.read(currentLedgerIdProvider);
    if (keepOld) {
      await repo.updateAccount(
        c.account.id,
        initialBalance:
            notice.preUpgradeInitialBalance - notice.legacyFlowDelta,
      );
      await repo.dismissLegacyValuationNotice(c.account.id);
      ref.invalidate(accountStatsProvider(c.account.id));
      ref.read(statsRefreshProvider.notifier).state++;
      unawaited(PostProcessor.sync(ref, ledgerId: preferredLedgerId));
    } else {
      await repo.dismissLegacyValuationNotice(c.account.id);
      ref.read(statsRefreshProvider.notifier).state++;
    }
    if (mounted) {
      _refresh();
    }
  }

  Future<void> _period() async {
    final result = await showResourcePeriodPicker(context,
        period: c.period, anchor: c.anchor);
    if (result != null && mounted) {
      setState(() => _point = null);
      await c.choosePeriod(result.period, date: result.anchor);
    }
  }

  Future<void> _search() async {
    final l = AppLocalizations.of(context);
    final result = await showBeeSheet<String>(context,
        title: l.searchTitle,
        child: BeeAccountTransactionSearch(
            initialQuery: c.query,
            hint: l.searchTitle,
            confirmLabel: l.commonConfirm,
            clearLabel: l.searchClearFilter,
            onConfirm: (value) => Navigator.pop(context, value)));
    if (result != null && mounted) {
      await c.filter(direction: c.flow, text: result.trim(), order: c.sort);
    }
  }

  Future<void> _filter() async {
    final l = AppLocalizations.of(context);
    var flow = c.flow ?? 'all', sort = c.sort;
    final apply = await showBeeSheet<bool>(context,
        title: l.accountAllFlows,
        child: StatefulBuilder(
            builder: (context, update) => BeeAccountFlowFilter(
                flow: flow,
                sort: sort,
                sortLabel: l.categoryDetailSortTitle,
                flows: [
                  BeeSegment('all', l.accountAllFlows),
                  BeeSegment('expense', l.accountOutflows),
                  BeeSegment('income', l.accountInflows)
                ],
                sorts: [
                  BeeSegment('timeDesc', l.categoryDetailSortTimeDesc),
                  BeeSegment('timeAsc', l.categoryDetailSortTimeAsc),
                  BeeSegment('amountDesc', l.categoryDetailSortAmountDesc),
                  BeeSegment('amountAsc', l.categoryDetailSortAmountAsc)
                ],
                onFlowChanged: (v) => update(() => flow = v),
                onSortChanged: (v) => update(() => sort = v),
                confirmLabel: l.commonConfirm,
                onConfirm: () => Navigator.pop(context, true))));
    if (apply == true && mounted) {
      await c.filter(
          direction: flow == 'all' ? null : flow, text: c.query, order: sort);
    }
  }

  Future<void> _ledgers() async {
    final id = await showBeeSheet<int>(context,
        title: AppLocalizations.of(context).v4AccountLinkedBooks,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final book
              in c.ledgers.where((book) => c.usage.containsKey(book.id)))
            BeeMenuRow(
                title: book.name,
                subtitle: '${c.usage[book.id]}',
                leading: const BeeLineIcon('BookOpen'),
                onTap: () => Navigator.pop(context, book.id)),
          if (c.usage.isEmpty) Text(AppLocalizations.of(context).commonEmpty)
        ]));
    if (id != null && mounted) {
      final name = c.ledgers.firstWhere((book) => book.id == id).name;
      await c.filter(direction: null, text: name, order: c.sort);
    }
  }

  Future<void> _info() async {
    final l = AppLocalizations.of(context);
    final inclusionCopy = c.account.excludeFromTotal
        ? l.accountExcludeFromTotalDesc
        : c.account.hidden
            ? l.v4AssetsHiddenIncluded
            : l.accountIncludedInNetWorth;
    await showBeeSheet<void>(context,
        title: l.accountMetaInfo,
        child: Text(
            '${c.account.name}\n${getAccountTypeLabel(context, c.account.type)} · ${c.account.currency}\n$inclusionCopy'));
  }

  Future<void> _distribution() async {
    var kind = 'expense';
    await showBeeSheet<void>(context,
        title: AppLocalizations.of(context).accountCategoryBreakdown,
        child: StatefulBuilder(
            builder: (context, update) => SingleChildScrollView(
                child: AccountDetailDistribution(
                    accountId: c.account.id,
                    credit: c.account.type == 'credit_card',
                    value: kind,
                    startDate: c.start,
                    endExclusive: c.endExclusive,
                    onChanged: (value) => update(() => kind = value)))));
  }

  Future<void> _toggleHidden() async {
    final a = c.account,
        l = AppLocalizations.of(context),
        repo = ref.read(repositoryProvider);
    if (a.id < 0) return;
    if (!a.hidden) {
      final recurring = await repo.getActiveRecurringCountByAccount(a.id);
      if (!mounted) return;
      final ok = await showBeeConfirm(context,
          title: l.accountHideConfirmTitle,
          message: recurring > 0
              ? '${l.accountHideConfirmBody}\n${l.accountHideRecurringWarn(recurring)}'
              : l.accountHideConfirmBody,
          confirmLabel: l.accountHide,
          cancelLabel: l.commonCancel);
      if (!ok || !mounted) return;
    }
    await repo.setAccountHidden(a.id, !a.hidden);
    if (!a.hidden) {
      final setter = ref.read(defaultAccountSetterProvider);
      if (await ref.read(defaultIncomeAccountIdProvider.future) == a.id) {
        await setter.setDefaultIncomeAccountId(null);
        ref.invalidate(defaultIncomeAccountIdProvider);
      }
      if (await ref.read(defaultExpenseAccountIdProvider.future) == a.id) {
        await setter.setDefaultExpenseAccountId(null);
        ref.invalidate(defaultExpenseAccountIdProvider);
      }
    }
    if (mounted) {
      PostProcessor.sync(ref, ledgerId: ref.read(currentLedgerIdProvider));
      ref.read(statsRefreshProvider.notifier).state++;
      _refresh();
    }
  }

  Future<void> _delete() async {
    if (c.account.id < 0) return;
    final l = AppLocalizations.of(context), repo = ref.read(repositoryProvider);
    final count = await repo.getTransactionCountByAccount(c.account.id);
    if (!mounted) return;
    final ok = await showBeeConfirm(context,
        title: count > 0 ? l.accountDeleteWarningTitle : l.commonConfirm,
        message: count > 0
            ? l.accountDeleteWarningMessage(count)
            : l.accountDeleteConfirm,
        confirmLabel: l.commonDelete,
        cancelLabel: l.commonCancel,
        danger: true);
    if (ok && mounted) {
      await repo.deleteAccount(c.account.id);
      await CreditCardBillingRuleStore.clear(c.account.id);
      if (mounted) {
        ref.read(statsRefreshProvider.notifier).state++;
        PostProcessor.sync(ref, ledgerId: ref.read(currentLedgerIdProvider));
        _closeAfterDelete();
      }
    }
  }

  Future<void> _menu() async {
    final l = AppLocalizations.of(context);
    final valuationStyle = isValuationStyleAccountType(c.account.type);
    final action = await showBeeSheet<String>(context,
        title: l.v4AccountActions,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (c.account.id >= 0)
            BeeMenuRow(
                title: l.accountEditTitle,
                leading: const BeeLineIcon('PencilLine'),
                onTap: () => Navigator.pop(context, 'edit')),
          if (c.account.id >= 0 && valuationStyle && !c.account.hidden)
            BeeMenuRow(
                title: l.widgetQuickAddLabel,
                leading: const BeeLineIcon('Plus'),
                onTap: () => Navigator.pop(context, 'record')),
          if (c.account.id >= 0 && !valuationStyle)
            BeeMenuRow(
                title: l.accountReconcileAdjustBalance,
                leading: const BeeLineIcon('SlidersHorizontal'),
                onTap: () => Navigator.pop(context, 'reconcile')),
          BeeMenuRow(
              title: l.searchTitle,
              leading: const BeeLineIcon('Search'),
              onTap: () => Navigator.pop(context, 'search')),
          BeeMenuRow(
              title: l.v4AccountLinkedBooks,
              leading: const BeeLineIcon('BookOpen'),
              onTap: () => Navigator.pop(context, 'ledgers')),
          if (c.account.id >= 0) ...[
            BeeMenuRow(
                title: c.account.hidden ? l.accountRestore : l.accountHide,
                leading: const BeeLineIcon('EyeOff'),
                onTap: () => Navigator.pop(context, 'hide')),
            BeeMenuRow(
                title: l.commonDelete,
                leading: const BeeLineIcon('Trash2'),
                onTap: () => Navigator.pop(context, 'delete'))
          ]
        ]));
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _edit();
      case 'record':
        await _record();
      case 'reconcile':
        await _reconcile();
      case 'search':
        await _search();
      case 'ledgers':
        await _ledgers();
      case 'hide':
        await _toggleHidden();
      case 'delete':
        await _delete();
    }
  }
}
