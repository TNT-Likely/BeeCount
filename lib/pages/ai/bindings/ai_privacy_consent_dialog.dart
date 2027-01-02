import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';

import '../../../ai/privacy/ai_privacy_consent.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/ai_privacy_consent_providers.dart';
import '../../settings/privacy_policy_page.dart';

/// Result of a per-scene cloud privacy consent prompt.
class AiSceneConsentOutcome {
  const AiSceneConsentOutcome({
    required this.agreed,
    this.includeHistory = true,
  });

  final bool agreed;
  final bool includeHistory;
}

/// 确保已取得"AI 第三方数据共享"的同意。
///
/// 已同意 → 直接返回 true;未同意 → 弹出不可绕过的同意页,
/// 用户点「同意并开启」返回 true 并落库,点「取消」返回 false。
Future<bool> ensureAiPrivacyConsent(BuildContext context, WidgetRef ref) async {
  if (await AiPrivacyConsentStore.isConsented()) return true;
  if (!context.mounted) return false;
  final agreed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AiPrivacyConsentDialog(),
      ) ??
      false;
  if (agreed) {
    await ref.read(aiPrivacyConsentProvider.notifier).accept();
  }
  return agreed;
}

/// Ensures explicit per-(scene, provider, endpoint) consent when switching a
/// scene or a one-off chat message to a cloud provider.
///
/// When [isCrossRecipientChatSwitch] is true and [showHistoryToggle] is true,
/// the dialog exposes the "带入已有对话" toggle defaulting to OFF so prior
/// conversation history is never silently sent to a new provider.
Future<AiSceneConsentOutcome> ensureAiSceneConsent(
  BuildContext context,
  WidgetRef ref, {
  required AICapabilityType scene,
  required AIServiceProviderConfig provider,
  required String modelLabel,
  bool isOneOff = false,
  bool isCrossRecipientChatSwitch = false,
  bool showHistoryToggle = false,
}) async {
  if (provider.isOnDevice) {
    return const AiSceneConsentOutcome(agreed: true, includeHistory: true);
  }
  final alreadyGranted = await AiPrivacyConsentStore.hasSceneGrant(
    scene: scene,
    providerId: provider.id,
    endpoint: provider.baseUrl,
  );
  if (alreadyGranted && !isCrossRecipientChatSwitch) {
    return const AiSceneConsentOutcome(agreed: true, includeHistory: true);
  }
  if (!context.mounted) {
    return const AiSceneConsentOutcome(agreed: false);
  }

  final l = AppLocalizations.of(context);
  final sceneLabel = switch (scene) {
    AICapabilityType.chat => l.aiSceneChat,
    AICapabilityType.text => l.aiSceneTextBookkeeping,
    AICapabilityType.vision => l.aiSceneImageBookkeeping,
    AICapabilityType.speech => l.aiSceneSpeechToText,
  };

  final outcome = await showBeeSheet<AiSceneConsentOutcome>(
    context,
    title: l.aiSceneConsentTitle(provider.name, sceneLabel),
    child: _AiSceneConsentBody(
      scene: scene,
      provider: provider,
      modelLabel: modelLabel,
      isOneOff: isOneOff,
      showHistoryToggle: scene == AICapabilityType.chat && showHistoryToggle,
      initialIncludeHistory: !isCrossRecipientChatSwitch,
    ),
  );
  if (outcome == null || !outcome.agreed) {
    return const AiSceneConsentOutcome(agreed: false);
  }
  if (!isOneOff) {
    await AiPrivacyConsentStore.acceptForScene(
      scene: scene,
      providerId: provider.id,
      endpoint: provider.baseUrl,
    );
    await ref.read(aiPrivacyConsentProvider.notifier).accept();
  } else {
    if (!await AiPrivacyConsentStore.isConsented()) {
      await ref.read(aiPrivacyConsentProvider.notifier).accept();
    }
  }
  return outcome;
}

class _AiSceneConsentBody extends StatefulWidget {
  const _AiSceneConsentBody({
    required this.scene,
    required this.provider,
    required this.modelLabel,
    required this.isOneOff,
    required this.showHistoryToggle,
    required this.initialIncludeHistory,
  });

  final AICapabilityType scene;
  final AIServiceProviderConfig provider;
  final String modelLabel;
  final bool isOneOff;
  final bool showHistoryToggle;
  final bool initialIncludeHistory;

  @override
  State<_AiSceneConsentBody> createState() => _AiSceneConsentBodyState();
}

class _AiSceneConsentBodyState extends State<_AiSceneConsentBody> {
  late bool _includeHistory = widget.initialIncludeHistory;

  String _sceneBody(AppLocalizations l) => switch (widget.scene) {
        AICapabilityType.chat => l.aiSceneConsentChatBody,
        AICapabilityType.text => l.aiSceneConsentTextBody,
        AICapabilityType.vision => l.aiSceneConsentVisionBody,
        AICapabilityType.speech => l.aiSceneConsentSpeechBody,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final endpointHost = widget.provider.baseUrl.trim();
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _sceneBody(l),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cards.soft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.modelLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (endpointHost.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    endpointHost,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.hintColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (widget.showHistoryToggle) ...[
            const SizedBox(height: 12),
            BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: BeeToggleRow(
                key: const ValueKey('ai-consent-include-history'),
                leading: const BeeLineIcon('History', size: 20),
                title: l.aiSceneConsentIncludeHistoryTitle,
                subtitle: l.aiSceneConsentIncludeHistorySubtitle,
                value: _includeHistory,
                onChanged: (v) => setState(() => _includeHistory = v),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BeeLineIcon(
                  'ShieldCheck',
                  size: 16,
                  color: theme.hintColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.aiSceneConsentNoFallbackNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.hintColor,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: BeeButton(
                  key: const ValueKey('ai-scene-consent-cancel'),
                  kind: BeeButtonKind.secondary,
                  label: l.commonCancel,
                  onPressed: () => Navigator.pop(
                    context,
                    const AiSceneConsentOutcome(agreed: false),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BeeButton(
                  key: const ValueKey('ai-scene-consent-agree'),
                  label: widget.isOneOff
                      ? l.aiSceneConsentAllowOnce
                      : l.aiSceneConsentAgreeUse,
                  onPressed: () => Navigator.pop(
                    context,
                    AiSceneConsentOutcome(
                      agreed: true,
                      includeHistory: _includeHistory,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AiPrivacyConsentDialog extends ConsumerWidget {
  const AiPrivacyConsentDialog({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return BeeDialog(
        showClose: false,
        title: Text(l.aiConsentTitle),
        content: BeeAIConsentContent(
            description: l.aiConsentBody,
            policyLabel: l.aboutPrivacyPolicy,
            onPolicy: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyPage()))),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.aiConsentAgree)),
        ]);
  }
}
