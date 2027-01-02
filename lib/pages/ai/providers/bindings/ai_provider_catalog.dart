import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../ai/local/on_device_model.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../ai_settings_page.dart';
import '../on_device_model_page.dart';
import 'ai_provider_editor.dart';

final aiProviderListRefreshProvider = StateProvider<int>((ref) => 0);

final aiProvidersProvider =
    FutureProvider<List<AIServiceProviderConfig>>((ref) async {
  ref.watch(aiDomesticOnlyProvider);
  ref.watch(aiProviderListRefreshProvider);
  ref.watch(aiProviderListForCapabilityRefreshProvider);
  return AIProviderManager.getProviders();
});

class AIProviderCatalog extends ConsumerWidget {
  const AIProviderCatalog({
    super.key,
    required this.onEdit,
    this.onAdd,
  });

  final ValueChanged<AIServiceProviderConfig> onEdit;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phases = ref.watch(aiOnDeviceModelPhasesProvider);
    final speechPhase = ref.watch(aiOnDeviceSpeechPhaseProvider);
    final selected = ref.watch(aiCapabilityBindingProvider).valueOrNull;
    final legacyProviders = ref
            .watch(aiLegacyUnavailableProvidersProvider)
            .whenOrNull(skipLoadingOnReload: true, data: (v) => v) ??
        const <AIServiceProviderConfig>[];

    const localId = AIServiceProviderConfig.onDeviceId;
    final showOnDevice =
        phases.values.any((p) => p != OnDeviceModelPhase.unavailable) ||
            speechPhase != OnDeviceModelPhase.unavailable ||
            selected?.chatProviderId == localId ||
            selected?.textProviderId == localId ||
            selected?.visionProviderId == localId ||
            selected?.speechProviderId == localId;
    final localModels = [
      for (final entry in phases.entries)
        if (entry.value != OnDeviceModelPhase.unavailable ||
            AICapabilityType.values.any((scene) =>
                selected?.providerIdFor(scene) == localId &&
                selected?.modelIdFor(scene) == entry.key))
          '${entry.key} · ${entry.value.label(l)}',
      if (speechPhase != OnDeviceModelPhase.unavailable ||
          selected?.speechProviderId == localId)
        '${OnDeviceModel.speechDisplayName} · ${speechPhase.label(l)}',
    ];
    final localReady = phases.containsValue(OnDeviceModelPhase.ready) ||
        speechPhase == OnDeviceModelPhase.ready;

    return ref.watch(aiProvidersProvider).when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: BeeSpinner()),
          error: (e, _) => BeeEmptyState(title: l.commonError, message: '$e'),
          data: (providers) {
            final active = providers
                .where((p) => !p.isLegacyUnavailable)
                .toList(growable: false);
            final configured = active
                .where((p) => p.isValid || !p.isBuiltIn)
                .toList(growable: false);
            final unconfiguredBuiltIn = active
                .where((p) => p.isBuiltIn && !p.isValid)
                .toList(growable: false);

            return BeePageBody(
              eager: true,
              children: [
                Text(
                  l.aiProviderManageIntro,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: theme.hintColor,
                  ),
                ),
                if (legacyProviders.isNotEmpty)
                  BeeSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: BeeMenuRow(
                      key: const ValueKey('ai-legacy-unavailable-banner'),
                      leading: BeeLineIcon(
                        'CircleAlert',
                        size: 20,
                        color: beeToneColor(context, BeeTone.warning),
                      ),
                      title: l.aiProviderLegacyBannerTitle,
                      subtitle: l.aiProviderLegacyBannerSubtitle,
                      onTap: () => _showLegacyDialog(context),
                    ),
                  ),
                if (showOnDevice)
                  BeeSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: BeeMenuRow(
                      key: const ValueKey('ai-provider-on-device-card'),
                      title: l.aiOnDeviceProvider,
                      subtitle: localModels.join('\n'),
                      leading: const BeeLineIcon('Smartphone'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (localReady) ...[
                            BeeStatusPill(
                              label: l.aiOnDeviceReady,
                              tone: BeeTone.success,
                            ),
                            const SizedBox(width: 6),
                          ],
                          const BeeLineIcon('ChevronRight', size: 16),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const OnDeviceModelPage(),
                        ),
                      ),
                    ),
                  ),
                if (configured.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4),
                    child: Text(
                      l.aiProviderConfiguredSection(configured.length),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.hintColor,
                      ),
                    ),
                  ),
                  for (final p in configured)
                    _ConfiguredProviderCard(
                      provider: p,
                      assignedScenes: _assignedScenesFor(l, selected, p.id),
                      onEdit: () => onEdit(p),
                      onDelete: p.isBuiltIn
                          ? null
                          : () => _delete(context, ref, p),
                    ),
                ],
                if (unconfiguredBuiltIn.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4),
                    child: Text(
                      l.aiProviderBuiltInSection,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: theme.hintColor,
                      ),
                    ),
                  ),
                  for (final p in unconfiguredBuiltIn)
                    BeeSurface(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: BeeMenuRow(
                        key: ValueKey('ai-provider-builtin-${p.id}'),
                        leading: AIProviderGlyph(config: p),
                        title: p.name,
                        subtitle: l.aiProviderNoApiKey,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l.aiProviderGoConfigure,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.hintColor,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const BeeLineIcon('ChevronRight', size: 16),
                          ],
                        ),
                        onTap: () => onEdit(p),
                      ),
                    ),
                ],
                if (onAdd != null)
                  BeeButton(
                    key: const ValueKey('ai-provider-add-primary'),
                    label: l.aiProviderAddAction,
                    icon: const BeeLineIcon('Plus', size: 18),
                    onPressed: onAdd,
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: BeeLineIcon(
                        'ShieldCheck',
                        size: 15,
                        color: theme.hintColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.aiProviderPostAddNote,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                  ],
                ),
                BeeButton(
                  key: const ValueKey('ai-provider-help-button'),
                  kind: BeeButtonKind.quiet,
                  label: l.aiProviderHelpAction,
                  icon: const BeeLineIcon('CircleHelp', size: 16),
                  onPressed: () => showAiProviderHelpSheet(context),
                ),
              ],
            );
          },
        );
  }

  List<String> _assignedScenesFor(
    AppLocalizations l,
    AICapabilityBinding? binding,
    String providerId,
  ) {
    if (binding == null) return const <String>[];
    final labels = <String>[];
    for (final scene in AICapabilityType.values) {
      if (binding.providerIdFor(scene) == providerId) {
        labels.add(switch (scene) {
          AICapabilityType.chat => l.aiSceneChat,
          AICapabilityType.text => l.aiSceneTextBookkeeping,
          AICapabilityType.vision => l.aiSceneImageBookkeeping,
          AICapabilityType.speech => l.aiSceneSpeechToText,
        });
      }
    }
    return labels;
  }

  Future<void> _showLegacyDialog(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final chooseOther = await showBeeDialogRoute<bool>(context,
        builder: (ctx) => BeeDialog(
              title: Text(l.aiProviderLegacyDialogTitle),
              content: Text(l.aiProviderLegacyDialogBody),
              actions: [
                BeeButton(
                    label: l.commonClose,
                    kind: BeeButtonKind.secondary,
                    onPressed: () => Navigator.pop(ctx, false)),
                BeeButton(
                    label: l.aiProviderLegacyChooseOther,
                    onPressed: () => Navigator.pop(ctx, true)),
              ],
            ));
    if (chooseOther != true || !context.mounted) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(builder: (_) => const AISettingsPage()),
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    AIServiceProviderConfig provider,
  ) async {
    final deleted = await confirmAndDeleteProvider(context, ref, provider);
    if (deleted) {
      ref.read(aiProviderListRefreshProvider.notifier).state++;
    }
  }
}

class _ConfiguredProviderCard extends StatelessWidget {
  const _ConfiguredProviderCard({
    required this.provider,
    required this.assignedScenes,
    required this.onEdit,
    this.onDelete,
  });

  final AIServiceProviderConfig provider;
  final List<String> assignedScenes;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final models = provider.effectiveModels;
    final hasTools = models.any((m) => m.supportsChatTools);
    final usageSummary = assignedScenes.isEmpty
        ? l.aiProviderUnassigned
        : assignedScenes.join('、');
    final subtitle = '${l.aiProviderModelsCount(models.length)} · $usageSummary';

    final capabilityTags = <Widget>[
      if (provider.supportsText)
        BeeLabel(
          label: l.aiCapabilityText,
          leading: const BeeLineIcon('MessageSquare', size: 13),
        ),
      if (hasTools)
        BeeLabel(
          label: l.aiModelFilterTools,
          leading: const BeeLineIcon('Wrench', size: 13),
          accent: true,
        ),
      if (provider.supportsVision)
        BeeLabel(
          label: l.aiCapabilityVision,
          leading: const BeeLineIcon('Images', size: 13),
        ),
      if (provider.supportsSpeech)
        BeeLabel(
          label: l.aiCapabilitySpeech,
          leading: const BeeLineIcon('Mic', size: 13),
        ),
    ];

    return BeeSurface(
      child: InkWell(
        key: ValueKey('ai-provider-card-${provider.id}'),
        onTap: onEdit,
        borderRadius: BorderRadius.circular(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AIProviderGlyph(config: provider, size: 32),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                if (provider.isBuiltIn)
                  BeeLabel(label: l.aiProviderBuiltIn, accent: true),
                if (onDelete != null)
                  BeeIconButton(
                    label: l.commonDelete,
                    icon: const BeeLineIcon('Trash2', size: 18),
                    onPressed: onDelete,
                  )
                else
                  const BeeLineIcon('ChevronRight', size: 16),
              ],
            ),
            if (capabilityTags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 6, runSpacing: 6, children: capabilityTags),
            ],
            if (!provider.isValid) ...[
              const SizedBox(height: 10),
              BeeStatus(
                label: l.aiProviderNoApiKey,
                tone: BeeTone.warning,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
