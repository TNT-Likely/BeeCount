import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cloud/recurring/cloud_recurring_rules.dart';
import '../../providers.dart';
import 'recurring/bindings/recurring_bill_controls.dart';
import 'recurring/cloud_recurring_page.dart';

class RecurringTransactionPage extends ConsumerWidget {
  const RecurringTransactionPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeConfig = ref.watch(activeCloudConfigProvider).valueOrNull;
    final modeAsync = ref.watch(cloudRecurringModeProvider);
    final resolved =
        CloudServiceStore.cachedUsesCloudRecurringRulesSync(activeConfig) ??
            modeAsync.asData?.value;
    if (resolved != null) {
      return resolved
          ? const CloudRecurringPage()
          : const RecurringBillsControls();
    }
    return modeAsync.when(
      skipLoadingOnReload: true,
      data: (cloud) =>
          cloud ? const CloudRecurringPage() : const RecurringBillsControls(),
      error: (error, _) => Scaffold(
          appBar: PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: BeePageHeader(title: '', showBack: true)),
          body: Center(child: Text(error.toString()))),
      loading: () => const Scaffold(body: Center(child: BeeSpinner())),
    );
  }
}
