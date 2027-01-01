import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import '../../../utils/currencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import '../../../data/db.dart';
import '../../../data/repositories/base_repository.dart';
import '../../../data/repositories/local/local_repository.dart';
import '../../../utils/lru_cache.dart';
import '../../../utils/account_type_utils.dart';
import '../../../utils/shared_ledger_picker_filter.dart';
import '../../../providers.dart';
import '../../../providers/shared_ledger_providers.dart';
import '../../../services/system/logger_service.dart';
import '../../../l10n/app_localizations.dart';

/// 账户选择器组件
/// 横滑标签形式（支持日常高频置顶 + 「更多账户 +N」分组折叠）与完整分组选择器
class AccountSelector extends ConsumerStatefulWidget {
  final int? selectedAccountId;
  final ValueChanged<int?> onAccountSelected;
  final int ledgerId;

  /// Full searchable V4 picker; the original chip consumers keep their layout.
  final bool expandedPicker;

  /// v30 多币种:按币种过滤可选账户(记账币种优先联动,选 JPY → 只显示 JPY
  /// 账户)。null = 账本本位币(旧行为)。变更时列表自动重载。
  final String? filterCurrency;

  /// 钉住账户 id:编辑历史交易(含已隐藏账户 #240 E1)或从 #757 AI 任务中心
  /// 待确认草稿预选非日常账户(deposit/investment/loan 等)时无条件补回并钉入候选。
  final int? pinnedAccountId;

  const AccountSelector({
    super.key,
    required this.selectedAccountId,
    required this.onAccountSelected,
    required this.ledgerId,
    this.filterCurrency,
    this.pinnedAccountId,
    this.expandedPicker = false,
  });

  @override
  ConsumerState<AccountSelector> createState() => _AccountSelectorState();
}

class _AccountSelectorState extends ConsumerState<AccountSelector> {
  static const _unsetSentinel = '__unset__';

  List<Account> _accounts = [];
  List<int> _lruOrder = [];
  final _balances = ValueNotifier<Map<int, double>>(const {});
  int _loadVersion = 0;
  late LRUCache _lruCache;
  bool _isLoading = true;

  // 记录初始选中的账户ID，用于排序（不随点击变化）
  int? _initialSelectedAccountId;

  @override
  void initState() {
    super.initState();
    _initialSelectedAccountId = widget.selectedAccountId;
    _lruCache = LRUCache(key: 'account_lru_${widget.ledgerId}', maxSize: 20);
    _loadAccounts();
  }

  @override
  void dispose() {
    _balances.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AccountSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    final needsReload = oldWidget.filterCurrency != widget.filterCurrency ||
        oldWidget.ledgerId != widget.ledgerId ||
        oldWidget.pinnedAccountId != widget.pinnedAccountId ||
        (oldWidget.selectedAccountId != widget.selectedAccountId &&
            widget.selectedAccountId != null &&
            !_accounts.any((a) => a.id == widget.selectedAccountId));
    if (needsReload) {
      if (oldWidget.ledgerId != widget.ledgerId) {
        _initialSelectedAccountId = widget.selectedAccountId;
        _lruCache =
            LRUCache(key: 'account_lru_${widget.ledgerId}', maxSize: 20);
      }
      if (oldWidget.ledgerId != widget.ledgerId ||
          oldWidget.filterCurrency != widget.filterCurrency) {
        _accounts = [];
        _isLoading = true;
      }
      _loadAccounts();
    }
  }

  Future<Account?> _lookupPinnedAccount(
    BaseRepository repo,
    int id, {
    required bool isEditorInShared,
    required String? ledgerSyncId,
  }) async {
    if (isEditorInShared) {
      if (id >= 0) return null;
      if (repo is! LocalRepository ||
          ledgerSyncId == null ||
          ledgerSyncId.isEmpty) {
        return null;
      }
      return repo.db.findAccountBySyntheticId(id, ledgerSyncId: ledgerSyncId);
    }
    if (id < 0) return null;
    return repo.getAccount(id);
  }

  Future<void> _loadAccounts() async {
    final version = ++_loadVersion;
    bool current() => mounted && version == _loadVersion;
    final ledgerId = widget.ledgerId;
    try {
      final repo = ref.read(repositoryProvider);

      // 使用 provider 查询账本信息
      final ledger = await ref.read(ledgerByIdProvider(ledgerId).future);
      if (!current()) return;
      if (ledger == null) {
        setState(() {
          _accounts = [];
          _isLoading = false;
        });
        return;
      }

      // 获取所有账户（全 14 类统一开放，不再按 isTradableType 拦截）
      var allAccounts = await repo.getAllAccounts();

      // §7 共享账本 picker 过滤:Editor + 共享账本 → 只看 Owner mirror 账户;
      // 单人账本 / Owner 视角 → 排除 mirror 账户(只看自己 user-global)
      LedgerPickerContext? ctx;
      if (repo is LocalRepository) {
        ctx = await repo.db.loadLedgerPickerContext(ledgerId);
        allAccounts = await repo.db.filterAccountsForLedger(allAccounts, ctx);
      }
      if (!current()) return;
      final isEditorInShared = ctx?.isEditorInShared ??
          (ledger.isShared && ledger.myRole != 'owner');
      final ledgerSyncId = ctx?.ledgerSyncId ?? ledger.syncId;

      // v30:过滤币种 = 显式传入(记账所选币种)?? 账本本位币(旧行为)
      final wanted = (widget.filterCurrency ?? ledger.currency).toUpperCase();
      var accounts = allAccounts
          .where((a) => a.currency.toUpperCase() == wanted)
          .toList();

      // 无条件钉住:同时覆盖编辑历史交易(含已隐藏账户 #240 E1)、共享历史账单
      // 以及 #757 AI 任务中心待确认草稿预选的任意账户。
      // 严格隔离共享账本作用域：Editor 视角绝不钉回个人账户(id >= 0)或其他共享
      // 账本的 synthetic 账户；非 Editor 视角绝不钉回 synthetic 账户(id < 0)。
      // 仅对「已隐藏」或「匹配当前币种」的缺失账户补回,避免切换币种后把旧币种
      // 非隐藏账户误塞回新币种列表。
      final pinCandidates = <int>{
        if (widget.pinnedAccountId != null) widget.pinnedAccountId!,
        if (widget.selectedAccountId != null) widget.selectedAccountId!,
        if (_initialSelectedAccountId != null) _initialSelectedAccountId!,
      };
      for (final pinId in pinCandidates) {
        if (accounts.any((a) => a.id == pinId)) continue;
        final pinned = await _lookupPinnedAccount(
          repo,
          pinId,
          isEditorInShared: isEditorInShared,
          ledgerSyncId: ledgerSyncId,
        );
        if (pinned != null &&
            (pinned.hidden || pinned.currency.toUpperCase() == wanted)) {
          accounts = [...accounts, pinned];
        }
      }

      // 先显示按权限、币种和历史选择过滤的账户，余额算好后再填入。
      final lruOrder = await _lruCache.getOrderedIds();
      if (!current()) return;
      if (_isLoading) _balances.value = const {};
      setState(() {
        _accounts = accounts;
        _lruOrder = lruOrder;
        _isLoading = false;
      });

      // 共享镜像账户不查询余额。一次批量查询同时供完整选择器和「更多账户」使用。
      final localIds =
          accounts.where((a) => a.id >= 0).map((a) => a.id).toList();
      if (localIds.isEmpty) return;
      final balances = await repo.getAccountBalancesBatch(accountIds: localIds);
      if (current()) _balances.value = balances;
    } catch (e) {
      if (!current()) return;
      if (_isLoading) setState(() => _isLoading = false);
      logger.warning('AccountSelector', '读取账户或余额失败: ${e.runtimeType}');
    }
  }

  /// 根据 LRU 排序账户
  /// 使用初始选中的账户ID进行排序，避免点击时立即重排
  List<Account> _getSortedAccounts() {
    if (_accounts.isEmpty) return [];

    final List<Account> sorted = [];

    // 将初始选中的账户放在第一个（如果存在）
    if (_initialSelectedAccountId != null) {
      final selected =
          _accounts.where((a) => a.id == _initialSelectedAccountId).firstOrNull;
      if (selected != null) {
        sorted.add(selected);
      }
    }

    // 按 LRU 顺序添加其他账户
    for (final id in _lruOrder) {
      final account = _accounts
          .where((a) => a.id == id && a.id != _initialSelectedAccountId)
          .firstOrNull;
      if (account != null && !sorted.contains(account)) {
        sorted.add(account);
      }
    }

    // 添加未在 LRU 中的账户（按创建顺序）
    for (final account in _accounts) {
      if (!sorted.contains(account)) {
        sorted.add(account);
      }
    }

    return sorted;
  }

  void _onAccountTap(int? accountId) {
    logger.debug('AccountSelector', '点击账户: $accountId, 当前LRU顺序: $_lruOrder');
    widget.onAccountSelected(accountId);

    // 只记录使用，不立即更新排序（下次加载时才生效）
    if (accountId != null) {
      _lruCache.recordUsage(accountId);
      logger.debug('AccountSelector', '已记录使用，但不更新当前排序');
    }
  }

  String _formatBalance(Account account, {required bool hideAmounts}) {
    if (account.id < 0) return '';
    if (hideAmounts) return '••••';
    final bal = _balances.value[account.id];
    if (bal == null) return '';
    final sign = bal < 0 ? '-' : '';
    return '$sign${getCurrencySymbol(account.currency)}${bal.abs().toStringAsFixed(2)}';
  }

  String _formatDetail(BuildContext context, Account account) {
    final l10n = AppLocalizations.of(context);
    final parts = <String>[
      getAccountTypeLabel(context, account.type),
      if (account.excludeFromTotal) l10n.accountExcludedTag,
      if (account.hidden) l10n.accountHiddenTag,
      if (account.id < 0) l10n.accountSharedBalanceHidden,
    ];
    return parts.join(' · ');
  }

  List<BeeAccountChoice> _buildGroupedChoices(
    BuildContext context,
    List<Account> sortedAccounts, {
    required bool hideAmounts,
  }) {
    final l10n = AppLocalizations.of(context);
    final byGroup = <AccountGroup, List<Account>>{
      for (final g in AccountGroup.values) g: <Account>[],
    };
    for (final a in sortedAccounts) {
      byGroup[getAccountGroup(a.type)]!.add(a);
    }

    final choices = <BeeAccountChoice>[];
    for (final group in AccountGroup.values) {
      final groupAccounts = byGroup[group]!;
      if (groupAccounts.isEmpty) continue;
      // 记支出/收入分层：日常资金默认展开；信用与负债含信用卡时默认展开（仅贷款时折叠）；
      // 投资与储蓄、固定与应收默认折叠（命中已选账户或搜索时由 BeeAccountPicker 自动展开）。
      final initiallyExpanded = switch (group) {
        AccountGroup.daily => true,
        AccountGroup.liability =>
          groupAccounts.any((a) => isPrimaryRecordingType(a.type)),
        AccountGroup.investment => false,
        AccountGroup.fixedReceivable => false,
      };
      final groupTitle = getAccountGroupLabel(context, group);
      final groupColor = getAccountGroupColor(group);
      final collapsedHint =
          initiallyExpanded ? null : l10n.accountGroupCollapsedHint;

      for (final a in groupAccounts) {
        choices.add(BeeAccountChoice(
          id: '${a.id}',
          name: a.name,
          currency: a.currency,
          balance: _formatBalance(a, hideAmounts: hideAmounts),
          detail: _formatDetail(context, a),
          icon: AccountTypeIcon(type: a.type, size: 24),
          groupId: group.name,
          groupTitle: groupTitle,
          groupColor: groupColor,
          groupInitiallyExpanded: initiallyExpanded,
          groupCollapsedHint: collapsedHint,
        ));
      }
    }
    return choices;
  }

  Widget _buildGroupedPicker(
    List<Account> sortedAccounts, {
    required ValueChanged<String?> onSelected,
  }) {
    final currency = widget.filterCurrency ?? '';
    final selected = widget.selectedAccountId?.toString();
    // 弹层有独立的路由，父页面 setState 无法更新已打开的弹层。
    return Consumer(builder: (context, ref, _) {
      final l10n = AppLocalizations.of(context);
      final hideAmounts = ref.watch(hideAmountsProvider);
      return ListenableBuilder(
        listenable: _balances,
        builder: (context, _) => BeeAccountPicker(
          accounts: _buildGroupedChoices(
            context,
            sortedAccounts,
            hideAmounts: hideAmounts,
          ),
          currency: currency,
          filterByCurrency: false,
          selected: selected,
          searchLabel: l10n.commonSearch,
          emptyLabel: l10n.accountsEmptyMessage,
          unsetLabel: l10n.accountNone,
          onSelected: onSelected,
        ),
      );
    });
  }

  Future<void> _openMoreAccountsSheet(List<Account> sortedAccounts) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context);
    final ledgerId = widget.ledgerId;
    final currency = widget.filterCurrency;
    final result = await showBeeSheet<String?>(
      context,
      title: l10n.accountSelectTitle,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .55,
        child: _buildGroupedPicker(
          sortedAccounts,
          onSelected: (id) => Navigator.pop(context, id ?? _unsetSentinel),
        ),
      ),
    );
    if (!mounted ||
        result == null ||
        ledgerId != widget.ledgerId ||
        currency != widget.filterCurrency) {
      return;
    }
    if (result == _unsetSentinel) {
      _onAccountTap(null);
    } else {
      _onAccountTap(int.parse(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    // §7 共享账本:WS shared_resource_change 推送后 tick bump,触发 _loadAccounts
    // 重查 SharedLedgerAccounts。否则 A 在 web/mobile 改账户名,B 的 picker
    // 永远显示旧名,要重启 app。
    ref.listen<int>(sharedResourceRefreshProvider, (prev, next) {
      if (prev != next) _loadAccounts();
    });
    if (_isLoading) {
      final l10n = AppLocalizations.of(context);
      return BeeAccountStrip(
          items: const [],
          selected: null,
          loading: true,
          unsetLabel: l10n.accountNone,
          emptyLabel: l10n.accountsEmptyMessage,
          hiddenLabel: l10n.accountHiddenTag,
          onSelected: (_) {});
    }

    final sortedAccounts = _getSortedAccounts();
    if (widget.expandedPicker) {
      return _buildGroupedPicker(
        sortedAccounts,
        onSelected: (id) => _onAccountTap(id == null ? null : int.parse(id)),
      );
    }

    final l10n = AppLocalizations.of(context);
    // 横滑条分层：
    // 1. 当前选中 / 初始预选 / 历史钉住的非日常账户无条件置顶（覆盖 #757 AI 草稿与编辑态）
    // 2. 所有高频日常账户（daily + credit_card）保持 LRU 稳定顺序
    // 3. 其余未露出非日常账户折叠到末尾「更多账户 +N」胶囊
    final pinnedNonPrimaryIds = <int>[
      if (widget.selectedAccountId != null) widget.selectedAccountId!,
      if (_initialSelectedAccountId != null) _initialSelectedAccountId!,
      if (widget.pinnedAccountId != null) widget.pinnedAccountId!,
    ];
    final stripAccounts = <Account>[];
    final stripIdSet = <int>{};
    for (final pinId in pinnedNonPrimaryIds) {
      if (stripIdSet.contains(pinId)) continue;
      final acc = sortedAccounts.where((a) => a.id == pinId).firstOrNull;
      if (acc != null && !isPrimaryRecordingType(acc.type)) {
        stripAccounts.add(acc);
        stripIdSet.add(acc.id);
      }
    }
    for (final a in sortedAccounts) {
      if (isPrimaryRecordingType(a.type) && stripIdSet.add(a.id)) {
        stripAccounts.add(a);
      }
    }
    final foldedCount = sortedAccounts.length - stripAccounts.length;

    return BeeAccountStrip(
      items: stripAccounts
          .map((a) => BeeAccountStripItem(
              id: '${a.id}',
              label: a.name,
              hidden: a.hidden,
              icon: AccountTypeIcon(type: a.type, size: 18)))
          .toList(),
      selected: widget.selectedAccountId?.toString(),
      unsetLabel: l10n.accountNone,
      emptyLabel: l10n.accountsEmptyMessage,
      hiddenLabel: l10n.accountHiddenTag,
      moreLabel:
          foldedCount > 0 ? l10n.accountMoreAccountsCount(foldedCount) : null,
      onMorePressed:
          foldedCount > 0 ? () => _openMoreAccountsSheet(sortedAccounts) : null,
      onSelected: (id) => _onAccountTap(id == null ? null : int.parse(id)),
    );
  }
}
