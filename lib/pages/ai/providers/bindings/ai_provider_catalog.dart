import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../ai/local/on_device_model.dart';
import '../../../../providers/ai_config_providers.dart';
import '../on_device_model_page.dart';

final aiProviderListRefreshProvider = StateProvider<int>((ref) => 0);
final aiProvidersProvider =
    FutureProvider<List<AIServiceProviderConfig>>((ref) async {
  ref.watch(aiProviderListRefreshProvider);
  return AIProviderManager.getProviders();
});

class AIProviderCatalog extends ConsumerWidget {
  const AIProviderCatalog({super.key, required this.onEdit});
  final ValueChanged<AIServiceProviderConfig> onEdit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final phase = ref.watch(aiOnDeviceModelPhaseProvider);
    final speechPhase = ref.watch(aiOnDeviceSpeechPhaseProvider);
    final selected = ref.watch(aiCapabilityBindingProvider).valueOrNull;
    const localId = AIServiceProviderConfig.onDeviceId;
    final showOnDevice = phase != OnDeviceModelPhase.unavailable ||
        speechPhase != OnDeviceModelPhase.unavailable ||
        selected?.textProviderId == localId ||
        selected?.visionProviderId == localId ||
        selected?.speechProviderId == localId;
    final localModels = [
      if (phase != OnDeviceModelPhase.unavailable ||
          selected?.textProviderId == localId ||
          selected?.visionProviderId == localId)
        '${OnDeviceModel.displayName} · ${phase.label(l)}',
      if (speechPhase != OnDeviceModelPhase.unavailable ||
          selected?.speechProviderId == localId)
        '${OnDeviceModel.speechDisplayName} · ${speechPhase.label(l)}',
    ];
    return ref.watch(aiProvidersProvider).when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => BeeEmptyState(title: l.commonError, message: '$e'),
        data: (providers) => providers.isEmpty
            ? BeeEmptyState(
                title: l.aiProviderEmpty,
                icon: const BeeLineIcon('Cloud', size: 36))
            : BeePageBody(children: [
                Text(l.aiProviderManageSubtitle,
                    style: TextStyle(
                        fontSize: 11, color: Theme.of(context).hintColor)),
                if (showOnDevice)
                  BeeSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: BeeMenuRow(
                      title: l.aiOnDeviceProvider,
                      subtitle: localModels.join('\n'),
                      leading: const BeeLineIcon('Smartphone'),
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const OnDeviceModelPage(),
                          )),
                    ),
                  ),
                for (final p in providers)
                  BeeAIProviderCard(
                      name: p.name,
                      builtInLabel: p.isBuiltIn ? l.aiProviderBuiltIn : null,
                      warning: p.isValid ? null : l.aiProviderNoApiKey,
                      editHint: l.aiProviderTapToEdit,
                      capabilities: [
                        BeeAIProviderCapability(l.aiCapabilityText,
                            const BeeLineIcon('MessageSquare', size: 14),
                            enabled: p.supportsText),
                        BeeAIProviderCapability(l.aiCapabilityVision,
                            const BeeLineIcon('Images', size: 14),
                            enabled: p.supportsVision),
                        BeeAIProviderCapability(l.aiCapabilitySpeech,
                            const BeeLineIcon('Mic', size: 14),
                            enabled: p.supportsSpeech),
                      ],
                      onEdit: () => onEdit(p),
                      deleteLabel: l.commonDelete,
                      onDelete:
                          p.isBuiltIn ? null : () => _delete(context, ref, p)),
              ]));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref,
      AIServiceProviderConfig provider) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => BeeDialog(
                title: Text(l.aiProviderDeleteTitle),
                content: Text(l.aiProviderDeleteConfirm(provider.name)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l.commonCancel)),
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: Theme.of(ctx).colorScheme.error,
                          foregroundColor: Theme.of(ctx).colorScheme.onError),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l.commonDelete)),
                ]));
    if (confirmed != true || !context.mounted) return;
    final success = await AIProviderManager.deleteProvider(provider.id);
    if (!context.mounted) return;
    if (success) {
      ref.read(aiProviderListRefreshProvider.notifier).state++;
      showBeeToast(context, l.aiProviderDeleted, tone: BeeTone.success);
    }
  }
}
