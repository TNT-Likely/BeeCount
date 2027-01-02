import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beecount_ui/beecount_ui.dart';

import '../../../ai/local/on_device_model.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_manager.dart';
import '../../../ai/providers/ai_provider_templates.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/ai_config_providers.dart';
import '../ai_provider_manage_page.dart';
import '../providers/bindings/ai_provider_editor.dart' show AIProviderGlyph;
import '../providers/on_device_model_page.dart';
import 'ai_privacy_consent_dialog.dart';

/// Candidate model option shown in the scene model picker sheet.
class AiSceneModelCandidate {
  const AiSceneModelCandidate({
    required this.provider,
    required this.model,
  });

  final AIServiceProviderConfig provider;
  final AIModelEntry model;

  bool get isOnDevice => provider.isOnDevice;
}

/// Result returned when the user selects a model in [showAiSceneModelPicker].
class AiSceneModelPickResult {
  const AiSceneModelPickResult({
    required this.selection,
    required this.includeHistory,
  });

  final ResolvedAIModelSelection selection;
  final bool includeHistory;
}

/// Shows the unified scene model picker sheet.
///
/// - Filters available models from configured cloud providers + on-device runtime.
/// - Excludes `isLegacyUnavailable` providers from selection.
/// - Handles unready on-device guidance (navigating to [OnDeviceModelPage]).
/// - Runs [ensureAiSceneConsent] (including cross-recipient history toggle when
///   [scene] is `chat` and [showHistoryToggle] is true).
/// - When [persistSelection] is true (default), writes the new binding via
///   [AIProviderManager.setSceneSelection] and refreshes config providers.
///   When false (one-off chat override), returns the approved selection without
///   mutating defaults.
Future<AiSceneModelPickResult?> showAiSceneModelPicker(
  BuildContext context,
  WidgetRef ref, {
  required AICapabilityType scene,
  ResolvedAIModelSelection? currentSelection,
  bool persistSelection = true,
  bool isOneOff = false,
  bool showHistoryToggle = true,
}) async {
  final l = AppLocalizations.of(context);
  final providers = await ref.read(aiProviderListForCapabilityProvider.future);
  final resolvedCurrent =
      currentSelection ?? await AIProviderManager.resolveSceneSelection(scene);

  final candidates = <AiSceneModelCandidate>[];
  for (final provider in providers) {
    if (provider.isLegacyUnavailable) continue;
    if (!provider.isOnDevice && !provider.isValid) continue;
    final models = provider.modelsForScene(scene);
    for (final model in models) {
      candidates.add(AiSceneModelCandidate(provider: provider, model: model));
    }
  }

  if (!context.mounted) return null;

  final sheetTitle = switch (scene) {
    AICapabilityType.chat => l.aiSceneChat,
    AICapabilityType.text => l.aiSceneTextBookkeeping,
    AICapabilityType.vision => l.aiSceneImageBookkeeping,
    AICapabilityType.speech => l.aiSceneSpeechToText,
  };

  final picked = await showBeeSheet<AiSceneModelCandidate>(
    context,
    title: sheetTitle,
    child: _AiSceneModelPickerBody(
      scene: scene,
      candidates: candidates,
      currentSelection: resolvedCurrent,
      onManageProviders: () async {
        Navigator.pop(context);
        await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
            builder: (_) => const AIProviderManagePage(),
          ),
        );
        ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
        ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
      },
    ),
  );

  if (picked == null || !context.mounted) return null;

  // On-device readiness check.
  if (picked.isOnDevice) {
    final id = picked.model.id;
    Future<bool> ready() =>
        AIProviderManager.isOnDeviceReady(scene, modelId: id);
    if (!await ready()) {
      if (!context.mounted) return null;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
            builder: (_) => OnDeviceModelPage(base: OnDeviceModel.find(id))),
      );
      if (!context.mounted) return null;
      ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
      ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
      if (!await ready()) return null;
    }
    if (!context.mounted) return null;
  }

  // Cloud privacy consent + cross-recipient history toggle.
  var includeHistory = true;
  if (!picked.isOnDevice) {
    final prevProviderId = resolvedCurrent?.provider.id;
    final isCrossRecipient = scene == AICapabilityType.chat &&
        prevProviderId != null &&
        prevProviderId != picked.provider.id;
    if (!context.mounted) return null;
    final consent = await ensureAiSceneConsent(
      context,
      ref,
      scene: scene,
      provider: picked.provider,
      modelLabel: picked.model.displayName,
      isOneOff: isOneOff,
      isCrossRecipientChatSwitch: isCrossRecipient,
      showHistoryToggle: showHistoryToggle && isCrossRecipient,
    );
    if (!consent.agreed) return null;
    includeHistory = consent.includeHistory;
  }

  final selection = ResolvedAIModelSelection(
    scene: scene,
    provider: picked.provider,
    modelId: picked.model.id,
    modelEntry: picked.model,
  );

  if (persistSelection) {
    try {
      await AIProviderManager.setSceneSelection(
        scene,
        providerId: picked.provider.id,
        modelId: picked.model.id,
      );
      if (!context.mounted) return null;
      ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
      ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
    } on LocalInferenceError {
      if (context.mounted) {
        showBeeToast(context, l.aiOnDeviceRecovery, tone: BeeTone.warning);
      }
      return null;
    }
  }

  return AiSceneModelPickResult(
    selection: selection,
    includeHistory: includeHistory,
  );
}

String? onDeviceSceneIssue(
  WidgetRef ref,
  AICapabilityType scene,
  String modelId,
  AppLocalizations l,
) {
  final phase = switch (scene) {
        AICapabilityType.chat ||
        AICapabilityType.text =>
          ref.watch(aiOnDeviceModelPhasesProvider)[modelId],
        AICapabilityType.vision =>
          ref.watch(aiOnDeviceVisionPhasesProvider)[modelId],
        AICapabilityType.speech => ref.watch(aiOnDeviceSpeechPhaseProvider),
      } ??
      OnDeviceModelPhase.unavailable;
  if (scene == AICapabilityType.vision &&
      phase != OnDeviceModelPhase.unavailable &&
      ref.watch(aiOnDeviceModelPhasesProvider)[modelId] !=
          OnDeviceModelPhase.ready) {
    return l.aiOnDeviceVisionNeedsBase;
  }
  return phase == OnDeviceModelPhase.ready ? null : phase.label(l);
}

class _AiSceneModelPickerBody extends StatelessWidget {
  const _AiSceneModelPickerBody({
    required this.scene,
    required this.candidates,
    required this.currentSelection,
    required this.onManageProviders,
  });

  final AICapabilityType scene;
  final List<AiSceneModelCandidate> candidates;
  final ResolvedAIModelSelection? currentSelection;
  final VoidCallback onManageProviders;

  String _note(AppLocalizations l) => switch (scene) {
        AICapabilityType.chat => l.aiScenePickerChatNote,
        AICapabilityType.text => l.aiScenePickerTextNote,
        AICapabilityType.vision => l.aiScenePickerVisionNote,
        AICapabilityType.speech => l.aiScenePickerSpeechNote,
      };

  String _subtitleFor(
      WidgetRef ref, AppLocalizations l, AiSceneModelCandidate candidate) {
    final where =
        candidate.isOnDevice ? l.aiRouteLocalTag : candidate.provider.name;
    if (candidate.isOnDevice) {
      final issue = onDeviceSceneIssue(ref, scene, candidate.model.id, l);
      return '$where · ${issue ?? l.aiOnDeviceReady}';
    }
    if (scene == AICapabilityType.chat) {
      final thinking = AIProviderTemplates.inferThinkingControl(
        candidate.provider,
        candidate.model.id,
      );
      final hasThinking = thinking.control == AIModelThinkingControl.toggle ||
          thinking.control == AIModelThinkingControl.effortLevels;
      if (candidate.model.supportsChatTools) {
        return hasThinking
            ? '$where · ${l.aiSceneModelCapLedgerTools} · ${l.aiSceneModelCapThinking}'
            : '$where · ${l.aiSceneModelCapLedgerTools}';
      }
      if (!candidate.model.verified) {
        return '$where · ${l.aiSceneModelCapUnverified}';
      }
      return '$where · ${l.aiSceneModelCapChatOnly}';
    }
    return where;
  }

  bool _isSelected(AiSceneModelCandidate candidate) {
    final current = currentSelection;
    if (current == null) return false;
    return current.provider.id == candidate.provider.id &&
        current.modelId == candidate.model.id;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BeeLineIcon(
                  'Info',
                  size: 16,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _note(l),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (candidates.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: BeeEmptyState(
                icon: const BeeLineIcon('Cloud', size: 28),
                title: l.aiProviderEmpty,
              ),
            )
          else
            BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < candidates.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 12, endIndent: 12),
                    Consumer(
                      builder: (context, ref, _) {
                        final item = candidates[i];
                        final selected = _isSelected(item);
                        return BeeMenuRow(
                          key: ValueKey(
                            'scene-model-${item.provider.id}-${item.model.id}',
                          ),
                          leading: item.isOnDevice
                              ? BeeLineIcon(
                                  'Smartphone',
                                  size: 20,
                                  color: selected ? primary : null,
                                )
                              : AIProviderGlyph(
                                  config: item.provider,
                                  size: 28,
                                ),
                          title: item.model.displayName,
                          subtitle: _subtitleFor(ref, l, item),
                          trailing: BeeLineIcon(
                            selected ? 'CircleCheck' : 'Circle',
                            size: 20,
                            color: selected ? primary : theme.hintColor,
                          ),
                          onTap: () => Navigator.pop(context, item),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 14),
          BeeButton(
            key: const ValueKey('scene-picker-manage-providers'),
            kind: BeeButtonKind.secondary,
            icon: const BeeLineIcon('Plus', size: 17),
            label: l.aiSceneManageProvidersAction,
            onPressed: onManageProviders,
          ),
        ],
      ),
    );
  }
}
