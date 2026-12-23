import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_factory.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../ai/local/on_device_model.dart';
import '../../bindings/ai_privacy_consent_dialog.dart';
import '../../providers/on_device_model_page.dart';

class AISettingsCapabilityCard extends ConsumerWidget {
  const AISettingsCapabilityCard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context),
        binding = ref.watch(aiCapabilityBindingProvider),
        providers = ref.watch(aiProviderListForCapabilityProvider);
    final phase = ref.watch(aiOnDeviceModelPhaseProvider);
    final visionPhase = ref.watch(aiOnDeviceVisionPhaseProvider);
    final speechPhase = ref.watch(aiOnDeviceSpeechPhaseProvider);
    Widget content(AICapabilityBinding selected,
            List<AIServiceProviderConfig> options) =>
        Column(children: [
          for (final item in [
            (
              AICapabilityType.text,
              l.aiCapabilityTextChat,
              l.aiCapabilityTextChatDesc,
              'MessageSquare',
              selected.textProviderId
            ),
            (
              AICapabilityType.vision,
              l.aiCapabilityImageUnderstand,
              l.aiCapabilityImageUnderstandDesc,
              'Images',
              selected.visionProviderId
            ),
            (
              AICapabilityType.speech,
              l.aiCapabilitySpeechToText,
              l.aiCapabilitySpeechToTextDesc,
              'Mic',
              selected.speechProviderId
            ),
          ]) ...[
            const Divider(height: 1, indent: 12, endIndent: 12),
            BeeAICapabilityRow(
                title: item.$2,
                description: item.$3,
                icon: BeeLineIcon(item.$4),
                providerName: item.$5 == AIServiceProviderConfig.onDeviceId
                    ? '${l.aiOnDeviceProvider} · ${_deviceStatus(item.$1, phase, visionPhase, speechPhase, l)}'
                    : options
                        .firstWhere((p) => p.id == item.$5,
                            orElse: () => AIServiceProviderConfig.zhipuDefault)
                        .name,
                onSelect: () => _choose(context, ref,
                    title: item.$2,
                    current: item.$5,
                    type: item.$1,
                    status: _deviceStatus(
                        item.$1, phase, visionPhase, speechPhase, l,
                        showReady: true),
                    providers: options
                        .where((p) =>
                            p.isOnDevice && p.id == item.$5 ||
                            switch (item.$1) {
                              AICapabilityType.text => p.supportsText,
                              AICapabilityType.vision => p.supportsVision,
                              AICapabilityType.speech => p.supportsSpeech,
                            })
                        .toList())),
          ],
        ]);
    Widget error(Object e) =>
        Padding(padding: const EdgeInsets.all(12), child: Text('$e'));
    const loading = Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()));
    return BeeSurface(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.aiCapabilitySelectTitle,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text(l.aiCapabilitySelectSubtitle,
                        style: TextStyle(
                            fontSize: 11, color: Theme.of(context).hintColor)),
                  ])),
          binding.when(
              skipLoadingOnReload: true,
              data: (b) => providers.when(
                  skipLoadingOnReload: true,
                  data: (p) => content(b, p),
                  loading: () => loading,
                  error: (e, _) => error(e)),
              loading: () => loading,
              error: (e, _) => error(e)),
        ]));
  }

  String _deviceStatus(
    AICapabilityType type,
    OnDeviceModelPhase base,
    OnDeviceModelPhase projector,
    OnDeviceModelPhase speech,
    AppLocalizations l, {
    bool showReady = false,
  }) {
    if (type == AICapabilityType.vision &&
        projector != OnDeviceModelPhase.unavailable &&
        base != OnDeviceModelPhase.ready) {
      return l.aiOnDeviceVisionNeedsBase;
    }
    final phase = switch (type) {
      AICapabilityType.text => base,
      AICapabilityType.vision => projector,
      AICapabilityType.speech => speech,
    };
    return phase == OnDeviceModelPhase.ready && !showReady
        ? _deviceModelName(type)
        : phase.label(l);
  }

  String _deviceModelName(AICapabilityType type) =>
      type == AICapabilityType.speech
          ? OnDeviceModel.speechDisplayName
          : OnDeviceModel.displayName;

  void _choose(BuildContext context, WidgetRef ref,
      {required String title,
      required String? current,
      required AICapabilityType type,
      required String status,
      required List<AIServiceProviderConfig> providers}) {
    final l = AppLocalizations.of(context);
    showDialog<void>(
        context: context,
        builder: (ctx) => BeeDialog(
                title: Text(title),
                content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: providers
                        .map((p) => BeeMenuRow(
                              title:
                                  p.isOnDevice ? l.aiOnDeviceProvider : p.name,
                              selected: p.id == current,
                              subtitle: p.isOnDevice
                                  ? '${_deviceModelName(type)} · $status'
                                  : p.isValid
                                      ? null
                                      : l.aiProviderNoApiKey,
                              leading: BeeLineIcon(
                                  p.id == current ? 'CircleCheck' : 'Circle',
                                  size: 20),
                              onTap: () async {
                                Navigator.pop(ctx);
                                if (p.isOnDevice &&
                                    !await AIProviderManager.isOnDeviceReady(
                                        type)) {
                                  if (context.mounted) {
                                    await Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const OnDeviceModelPage(),
                                        ));
                                  }
                                  return;
                                }
                                if (!context.mounted) return;
                                if (!p.isOnDevice &&
                                    !await ensureAiPrivacyConsent(
                                        context, ref)) {
                                  return;
                                }
                                if (!context.mounted) return;
                                try {
                                  await AIProviderManager.setCapabilityProvider(
                                      type, p.id);
                                } on LocalInferenceError catch (error) {
                                  if (context.mounted) {
                                    showBeeToast(
                                        context,
                                        AIProviderFactory.localInferenceMessage(
                                            l, error,
                                            capability: type));
                                  }
                                  return;
                                } catch (_) {
                                  if (context.mounted) {
                                    showBeeToast(context, l.commonError);
                                  }
                                  return;
                                }
                                if (!context.mounted) return;
                                ref
                                    .read(aiCapabilityBindingRefreshProvider
                                        .notifier)
                                    .state++;
                                showBeeToast(context, l.commonSaved,
                                    tone: BeeTone.success);
                              },
                            ))
                        .toList()),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(l.commonCancel))
                ]));
  }
}
