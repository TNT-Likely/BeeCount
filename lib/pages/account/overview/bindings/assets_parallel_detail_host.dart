import 'package:beecount_ui/beecount_ui.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../shared/navigation/parallel_workspace.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';
import '../../account_detail_page.dart';
import '../../account_edit_page.dart';

/// Secondary-pane root for Tab 2 (Assets) in Parallel Pages ("平行视界").
///
/// Renders the selected account (falling back to the first visible account)
/// inside a full [V4PageScaffold]-backed [AccountDetailPage] so the Right pane
/// keeps the synchronized HeaderSkin canopy and translucent card material.
class AssetsParallelDetailHost extends ConsumerWidget {
  const AssetsParallelDetailHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final accountsAsync = ref.watch(allAccountsStreamProvider);
    final ledgerId = ref.watch(currentLedgerIdProvider);
    final selectedId = ref.watch(parallelSelectedAccountIdProvider);
    final expandStatement =
        ref.watch(parallelSelectedAccountExpandStatementProvider);

    return accountsAsync.when(
      skipLoadingOnReload: true,
      data: (accounts) {
        final selected = selectedId != null
            ? accounts.where((a) => a.id == selectedId).firstOrNull
            : null;
        final account = selected ??
            accounts.where((a) => !a.hidden).firstOrNull ??
            accounts.firstOrNull;
        if (account != null) {
          return AccountDetailPage(
            key: ValueKey('parallel-account-${account.id}-$expandStatement'),
            account: account,
            initialExpandStatement: expandStatement,
            embedded: false,
            showBackButton: false,
          );
        }
        return V4PageScaffold(
          body: Column(
            children: [
              BeePageHeader(title: l.v4AccountDetailTitle),
              Expanded(
                child: Center(
                  child: BeeEmptyState(
                    title: l.accountsEmptyTitle,
                    message: l.accountsEmptyDescription,
                    action: BeeButton(
                      label: l.accountsEmptyAction,
                      icon: const BeeLineIcon('Plus', size: 18),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AccountEditPage(ledgerId: ledgerId),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => V4PageScaffold(
        body: Column(
          children: [
            BeePageHeader(title: l.v4AccountDetailTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17),
              child: BeeSkeleton(label: l.v4AccountDetailTitle),
            ),
          ],
        ),
      ),
      error: (_, __) => V4PageScaffold(
        body: Center(
          child: BeeStatus(
            label: l.commonError,
            tone: BeeTone.error,
            action: BeeButton(
              label: l.helpCenterRetry,
              onPressed: () => ref.invalidate(allAccountsStreamProvider),
            ),
          ),
        ),
      ),
    );
  }
}
