import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../../../providers/ui_state_providers.dart';
import '../../../../services/ai/task_center/ai_task_providers.dart';
import '../../ai_prompt_edit_page.dart';
import '../../ai_provider_manage_page.dart';
import '../../bindings/ai_privacy_consent_dialog.dart';
import '../../task_center/ai_task_center_page.dart';

class AISettingsEnableCard extends ConsumerWidget {
  const AISettingsEnableCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context),
        config = ref.watch(aiConfigProvider);
    return BeeSurface(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: BeeToggleRow(
          title: l.aiEnableTitle,
          subtitle: l.aiEnableSubtitle,
          leading: const BeeLineIcon('Sparkles'),
          value: config.enabled,
          onChanged: (value) async {
            if (value && !await AIProviderManager.hasOnDeviceBinding()) {
              if (!context.mounted ||
                  !await ensureAiPrivacyConsent(context, ref)) {
                return;
              }
            }
            if (!context.mounted) return;
            await ref.read(aiConfigProvider.notifier).setEnabled(value);
            ref.invalidate(aiAssistantEnabledProvider);
            if (context.mounted) {
              showBeeToast(
                  context, value ? l.aiEnableToastOn : l.aiEnableToastOff);
            }
          },
        ));
  }
}

class AISettingsProviderCard extends ConsumerWidget {
  const AISettingsProviderCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final providersAsync = ref.watch(aiProviderListForCapabilityProvider);
    final configuredCount = providersAsync.when(
      skipLoadingOnReload: true,
      data: (providers) =>
          providers.where((p) => !p.isOnDevice && p.isValid).length,
      loading: () => null,
      error: (_, __) => null,
    );
    final hintColor = Theme.of(context).hintColor;
    return BeeSurface(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxTrailingWidth =
              math.min(132.0, constraints.maxWidth * 0.44);
          return BeeMenuRow(
            key: const Key('ai-settings-provider-row'),
            title: l.aiProviderManageTitle,
            subtitle: l.aiSettingsProviderManageSubtitle,
            leading: const BeeLineIcon('Cloud'),
            trailing: configuredCount == null
                ? BeeLineIcon('ChevronRight', size: 16, color: hintColor)
                : ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxTrailingWidth),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            l.aiSettingsProviderConfiguredCount(
                                configuredCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(fontSize: 12, color: hintColor),
                          ),
                        ),
                        const SizedBox(width: 4),
                        BeeLineIcon('ChevronRight',
                            size: 16, color: hintColor),
                      ],
                    ),
                  ),
            onTap: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                      builder: (_) => const AIProviderManagePage()));
              if (!context.mounted) return;
              ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
              ref
                  .read(aiProviderListForCapabilityRefreshProvider.notifier)
                  .state++;
              ref.read(aiProviderListRefreshProvider.notifier).state++;
            },
          );
        },
      ),
    );
  }
}

class AISettingsTaskCenterRow extends ConsumerWidget {
  const AISettingsTaskCenterRow({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final summary = ref.watch(aiAttentionSummaryProvider);
    final activeChatCount = summary.chatSummary.activeCount +
        summary.chatSummary.completedUnreadCount +
        summary.chatSummary.anomalyCount;
    return BeeMenuRow(
      key: const Key('ai-settings-task-center-row'),
      title: l.aiSettingsTaskCenterTitle,
      subtitle: activeChatCount > 0
          ? l.aiSettingsTaskCenterActiveCount(activeChatCount)
          : l.aiSettingsTaskCenterSubtitle,
      leading: const BeeLineIcon('Inbox'),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const AiTaskCenterPage()),
      ),
    );
  }
}

class AISettingsTaskAndAdvancedCard extends StatelessWidget {
  const AISettingsTaskAndAdvancedCard({super.key});
  @override
  Widget build(BuildContext context) {
    return const BeeSurface(
      padding: EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AISettingsTaskCenterRow(),
          Divider(height: 1, indent: 12, endIndent: 12),
          AISettingsAdvancedCard(embedded: true),
        ],
      ),
    );
  }
}

class AISettingsAdvancedCard extends StatelessWidget {
  const AISettingsAdvancedCard({super.key, this.embedded = false});
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final accordion = BeeAccordion(
      title: l.aiPromptAdvancedSettings,
      subtitle: l.aiAdvancedSettingsDesc,
      child: BeeMenuRow(
          title: l.aiPromptEditEntry,
          subtitle: l.aiPromptEditEntryDesc,
          leading: const BeeLineIcon('Pencil'),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => const AIPromptEditPage()))),
    );
    if (embedded) return accordion;
    return BeeSurface(
        padding: const EdgeInsets.symmetric(horizontal: 6), child: accordion);
  }
}
