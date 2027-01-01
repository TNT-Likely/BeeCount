import 'dart:math' as math;

import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../agent/runtime/agent_execution_settings.dart';
import '../../../../ai/local/on_device_model.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_templates.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_chat_providers.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../../../providers/database_providers.dart';
import '../../agent_assistant_settings_page.dart';
import '../../ai_provider_manage_page.dart' show aiProviderListRefreshProvider;
import '../../bindings/ai_scene_picker_sheet.dart';
import '../../providers/on_device_model_page.dart';

final _aiSettingsExecutionSettingsProvider =
    FutureProvider<AgentExecutionSettings>((ref) async {
  ref.watch(aiCapabilityBindingRefreshProvider);
  return ref.read(agentExecutionSettingsStoreProvider).read();
});

class AISettingsCapabilityCard extends ConsumerWidget {
  const AISettingsCapabilityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final basePhase = ref.watch(aiOnDeviceModelPhaseProvider);
    final visionPhase = ref.watch(aiOnDeviceVisionPhaseProvider);
    final speechPhase = ref.watch(aiOnDeviceSpeechPhaseProvider);
    final executionSettings = ref
        .watch(_aiSettingsExecutionSettingsProvider)
        .when(
          skipLoadingOnReload: true,
          data: (value) => value,
          loading: () => null,
          error: (_, __) => null,
        );

    final scenes = <(AICapabilityType, Key, String, String)>[
      (
        AICapabilityType.chat,
        const Key('ai-scene-row-chat'),
        'MessageSquare',
        l.aiSceneChat,
      ),
      (
        AICapabilityType.text,
        const Key('ai-scene-row-text'),
        'PencilLine',
        l.aiSceneTextBookkeeping,
      ),
      (
        AICapabilityType.vision,
        const Key('ai-scene-row-vision'),
        'Images',
        l.aiSceneImageBookkeeping,
      ),
      (
        AICapabilityType.speech,
        const Key('ai-scene-row-speech'),
        'Mic',
        l.aiSceneSpeechToText,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BeeSurface(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 13, 12, 11),
                child: Text(
                  l.aiSceneSectionTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              for (final item in scenes) ...[
                const Divider(height: 1, indent: 12, endIndent: 12),
                _AISceneRow(
                  rowKey: item.$2,
                  scene: item.$1,
                  iconName: item.$3,
                  title: item.$4,
                  executionSettings: executionSettings,
                  basePhase: basePhase,
                  visionPhase: visionPhase,
                  speechPhase: speechPhase,
                ),
              ],
            ],
          ),
        ),
        const AISettingsSpeechPipelineNote(),
      ],
    );
  }
}

class _AISceneRow extends ConsumerWidget {
  const _AISceneRow({
    required this.rowKey,
    required this.scene,
    required this.iconName,
    required this.title,
    required this.executionSettings,
    required this.basePhase,
    required this.visionPhase,
    required this.speechPhase,
  });

  final Key rowKey;
  final AICapabilityType scene;
  final String iconName;
  final String title;
  final AgentExecutionSettings? executionSettings;
  final OnDeviceModelPhase basePhase;
  final OnDeviceModelPhase visionPhase;
  final OnDeviceModelPhase speechPhase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hintColor = Theme.of(context).hintColor;
    final selectionAsync = ref.watch(aiResolvedSceneSelectionProvider(scene));

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxPillWidth = math.min(116.0, constraints.maxWidth * 0.38);
        return selectionAsync.when(
          skipLoadingOnReload: true,
          data: (selection) {
            final subtitle = _sceneSubtitle(
              scene: scene,
              selection: selection,
              executionSettings: executionSettings,
              basePhase: basePhase,
              visionPhase: visionPhase,
              speechPhase: speechPhase,
              l: l,
            );
            return BeeMenuRow(
              key: rowKey,
              title: title,
              subtitle: subtitle,
              leading: BeeLineIcon(iconName),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selection != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxPillWidth),
                      child: _routePill(context, selection, l),
                    ),
                  const SizedBox(width: 4),
                  BeeLineIcon('ChevronRight', size: 16, color: hintColor),
                ],
              ),
              onTap: () => _handleTap(context, ref, selection),
            );
          },
          loading: () => BeeMenuRow(
            key: rowKey,
            title: title,
            leading: BeeLineIcon(iconName),
            trailing: BeeLineIcon('ChevronRight', size: 16, color: hintColor),
            onTap: () => _handleTap(context, ref, null),
          ),
          error: (e, _) => BeeMenuRow(
            key: rowKey,
            title: title,
            subtitle: '$e',
            leading: BeeLineIcon(iconName),
            trailing: BeeLineIcon('ChevronRight', size: 16, color: hintColor),
            onTap: () => _handleTap(context, ref, null),
          ),
        );
      },
    );
  }

  Widget _routePill(
    BuildContext context,
    ResolvedAIModelSelection selection,
    AppLocalizations l,
  ) {
    if (selection.isLegacyUnavailable) {
      final color = beeToneColor(context, BeeTone.error);
      return BeeStatusPill(
        label: l.aiModelDiagUnavailable,
        tone: BeeTone.error,
        icon: BeeLineIcon('CircleAlert', size: 12, color: color),
      );
    }
    final isLocal = selection.isOnDevice;
    final tone = isLocal ? BeeTone.success : BeeTone.warning;
    final color = beeToneColor(context, tone);
    return BeeStatusPill(
      label: isLocal ? l.aiRouteLocalTag : l.aiRouteCloudTag,
      tone: tone,
      icon: BeeLineIcon(
        isLocal ? 'Smartphone' : 'Cloud',
        size: 12,
        color: color,
      ),
    );
  }

  Future<void> _handleTap(
    BuildContext context,
    WidgetRef ref,
    ResolvedAIModelSelection? selection,
  ) async {
    if (scene == AICapabilityType.chat) {
      final ledgerId = ref.read(currentLedgerIdProvider);
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AgentAssistantSettingsPage(ledgerId: ledgerId),
        ),
      );
      if (!context.mounted) return;
      ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
      ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
      ref.read(aiProviderListRefreshProvider.notifier).state++;
      return;
    }

    final res = await showAiSceneModelPicker(
      context,
      ref,
      scene: scene,
      currentSelection: selection,
    );
    if (res == null || !context.mounted) return;
    showBeeToast(
      context,
      AppLocalizations.of(context).aiSceneModelSelectedToast(
        title,
        res.selection.displayName,
      ),
      tone: BeeTone.success,
    );
  }
}

class AISettingsSpeechPipelineNote extends ConsumerWidget {
  const AISettingsSpeechPipelineNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final hintColor = Theme.of(context).hintColor;
    final infoAsync = ref.watch(aiSpeechPipelineInfoProvider);
    return infoAsync.when(
      skipLoadingOnReload: true,
      data: (info) {
        if (info == null) return const SizedBox.shrink();
        final text = info.allOnDevice
            ? l.aiSpeechPipelineAllLocalNote
            : l.aiSpeechPipelineMixedNote(
                info.speech.isOnDevice
                    ? l.aiRouteLocalTag
                    : info.speech.provider.name,
                info.textExtraction.isOnDevice
                    ? l.aiRouteLocalTag
                    : info.textExtraction.provider.name,
              );
        return Padding(
          key: const Key('ai-speech-pipeline-note'),
          padding: const EdgeInsets.fromLTRB(3, 10, 3, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: BeeLineIcon(
                  'ShieldCheck',
                  size: 15,
                  color: hintColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.55,
                    color: hintColor,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

String _deviceModelName(AICapabilityType type) =>
    type == AICapabilityType.speech
        ? OnDeviceModel.speechDisplayName
        : OnDeviceModel.displayName;

String? _unreadyDeviceStatus(
  AICapabilityType type,
  OnDeviceModelPhase base,
  OnDeviceModelPhase projector,
  OnDeviceModelPhase speech,
  AppLocalizations l,
) {
  if (type == AICapabilityType.vision &&
      projector != OnDeviceModelPhase.unavailable &&
      base != OnDeviceModelPhase.ready) {
    return l.aiOnDeviceVisionNeedsBase;
  }
  final phase = switch (type) {
    AICapabilityType.chat || AICapabilityType.text => base,
    AICapabilityType.vision => projector,
    AICapabilityType.speech => speech,
  };
  return phase == OnDeviceModelPhase.ready ? null : phase.label(l);
}

String _sceneSubtitle({
  required AICapabilityType scene,
  required ResolvedAIModelSelection? selection,
  required AgentExecutionSettings? executionSettings,
  required OnDeviceModelPhase basePhase,
  required OnDeviceModelPhase visionPhase,
  required OnDeviceModelPhase speechPhase,
  required AppLocalizations l,
}) {
  if (selection == null) return l.aiProviderNoApiKey;
  if (selection.isOnDevice) {
    final modelName = _deviceModelName(scene);
    final status = _unreadyDeviceStatus(
      scene,
      basePhase,
      visionPhase,
      speechPhase,
      l,
    );
    return status == null ? modelName : '$modelName · $status';
  }
  final modelName = selection.displayName;
  if (selection.isLegacyUnavailable) {
    return '$modelName · ${l.aiProviderLegacyDialogTitle}';
  }
  if (!selection.provider.isValid) {
    return '$modelName · ${l.aiProviderNoApiKey}';
  }
  if (scene == AICapabilityType.chat) {
    final thinkingLabel = _chatThinkingShortLabel(
      selection: selection,
      settings: executionSettings,
      l: l,
    );
    if (thinkingLabel != null) {
      return '$modelName · $thinkingLabel';
    }
  }
  return modelName;
}

String? _chatThinkingShortLabel({
  required ResolvedAIModelSelection selection,
  required AgentExecutionSettings? settings,
  required AppLocalizations l,
}) {
  final inferred = AIProviderTemplates.inferThinkingControl(
    selection.provider,
    selection.modelId,
  );
  switch (inferred.control) {
    case AIModelThinkingControl.unknown:
    case AIModelThinkingControl.unsupported:
      return null;
    case AIModelThinkingControl.fixedOn:
      return l.aiThinkingActiveLabel;
    case AIModelThinkingControl.toggle:
    case AIModelThinkingControl.effortLevels:
      final mode = settings?.thinkingMode ?? AgentThinkingMode.followModel;
      return switch (mode) {
        AgentThinkingMode.off => l.aiThinkingFastLabel,
        AgentThinkingMode.followModel => l.aiThinkingModelDefaultLabel,
        AgentThinkingMode.on =>
          inferred.control == AIModelThinkingControl.effortLevels &&
                  inferred.efforts.isNotEmpty
              ? '${l.aiThinkingActiveLabel} · ${_effortLabel(settings?.thinkingEffort ?? AIThinkingEffort.high, l)}'
              : l.aiThinkingActiveLabel,
      };
  }
}

String _effortLabel(AIThinkingEffort effort, AppLocalizations l) =>
    switch (effort) {
      AIThinkingEffort.low => l.aiThinkingEffortLow,
      AIThinkingEffort.high => l.aiThinkingEffortHigh,
      AIThinkingEffort.max => l.aiThinkingEffortMax,
    };
