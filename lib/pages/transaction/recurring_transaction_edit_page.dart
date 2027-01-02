import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../cloud/recurring/cloud_recurring_rules.dart';
import '../../providers.dart';
import 'recurring/cloud_recurring_page.dart';
import '../../data/db.dart';
import 'recurring/bindings/recurring_editor_controls.dart';

class RecurringTransactionEditPage extends ConsumerStatefulWidget {
  const RecurringTransactionEditPage({super.key, this.recurring});
  final RecurringTransaction? recurring;

  @override
  ConsumerState<RecurringTransactionEditPage> createState() =>
      _RecurringTransactionEditPageState();
}

class _RecurringTransactionEditPageState
    extends ConsumerState<RecurringTransactionEditPage> {
  bool? _lockedCloudMode;

  Widget _route(bool cloud) => cloud
      ? const CloudRecurringPage()
      : RecurringEditorControls(recurring: widget.recurring);

  @override
  Widget build(BuildContext context) {
    // Once this editor route has opened in either local or cloud mode, keep
    // that mode locked for the lifetime of the route so a background server
    // capability upgrade never discards unsaved user input.
    final locked = _lockedCloudMode;
    if (locked != null) {
      return _route(locked);
    }
    final activeConfig = ref.watch(activeCloudConfigProvider).valueOrNull;
    final modeAsync = ref.watch(cloudRecurringModeProvider);
    final resolved =
        CloudServiceStore.cachedUsesCloudRecurringRulesSync(activeConfig) ??
            modeAsync.asData?.value;
    if (resolved != null) {
      _lockedCloudMode = resolved;
      return _route(resolved);
    }
    return modeAsync.when(
      skipLoadingOnReload: true,
      data: (cloud) {
        _lockedCloudMode = cloud;
        return _route(cloud);
      },
      loading: () => const Center(child: BeeSpinner()),
      error: (error, _) => Center(child: Text(error.toString())),
    );
  }
}
