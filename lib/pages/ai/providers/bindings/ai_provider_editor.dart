import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_factory.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../ai/providers/ai_provider_templates.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_chat_providers.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../../../services/system/logger_service.dart';
import '../../../../utils/website_urls.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';
import '../../bindings/ai_scene_picker_sheet.dart';
import '../ai_model_diagnostic_sheet.dart';
import '../ai_model_discovery_page.dart';
import '../controllers/ai_provider_editor_controller.dart';

export '../ai_model_diagnostic_sheet.dart'
    show AIProviderGlyph, aiModelDiagnosticProberProvider, showAiModelDiagnosticSheet;

final aiProviderConnectionTesterProvider = Provider<AIProviderConnectionTester>(
  (ref) => const ProductionAIProviderConnectionTester(),
);

final aiProviderReachabilityTesterProvider =
    Provider<AIProviderReachabilityTester>(
  (ref) => (config, {String? localeCode}) =>
      AIProviderFactory.testProviderConnection(config, localeCode: localeCode),
);

/// Built-in 4-step configuration help sheet replacing the old external docs URL.
Future<void> showAiProviderHelpSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final steps = <({String icon, String title, String body})>[
    (
      icon: 'Cloud',
      title: l.aiProviderHelpStep1Title,
      body: l.aiProviderHelpStep1Body,
    ),
    (
      icon: 'LockKeyhole',
      title: l.aiProviderHelpStep2Title,
      body: l.aiProviderHelpStep2Body,
    ),
    (
      icon: 'Search',
      title: l.aiProviderHelpStep3Title,
      body: l.aiProviderHelpStep3Body,
    ),
    (
      icon: 'Settings2',
      title: l.aiProviderHelpStep4Title,
      body: l.aiProviderHelpStep4Body,
    ),
  ];

  return showBeeSheet<void>(
    context,
    title: l.aiProviderHelpTitle,
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 12, endIndent: 12),
                  BeeMenuRow(
                    leading: BeeLineIcon(steps[i].icon, size: 20),
                    title: steps[i].title,
                    subtitle: steps[i].body,
                    trailing: const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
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
                  l.aiProviderHelpPrivacyNote,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: theme.hintColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          BeeButton(
            label: l.commonKnow,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}

/// Shared delete guard for non-built-in providers.
///
/// Checks [AIProviderManager.scenesUsingProvider]; if any scene currently uses
/// [provider], shows the in-use dialog listing affected scenes and refuses
/// deletion. Otherwise asks for confirmation and deletes cleanly.
Future<bool> confirmAndDeleteProvider(
  BuildContext context,
  WidgetRef ref,
  AIServiceProviderConfig provider,
) async {
  final l = AppLocalizations.of(context);
  if (provider.isBuiltIn) return false;

  final usedScenes = await AIProviderManager.scenesUsingProvider(provider.id);
  if (!context.mounted) return false;

  if (usedScenes.isNotEmpty) {
    await _showInUseDialog(context, usedScenes);
    return false;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => BeeDialog(
      title: Text(l.aiProviderDeleteConfirmTitle(provider.name)),
      content: Text(l.aiProviderDeleteConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.commonDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  final success = await AIProviderManager.deleteProvider(provider.id);
  if (success) {
    await ref
        .read(agentModelCapabilityServiceProvider)
        .invalidateAllForProvider(provider.baseUrl);
    ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
    ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;
  }
  if (context.mounted && success) {
    showBeeToast(context, l.aiProviderDeleted, tone: BeeTone.success);
  }
  return success;
}

/// Post-save scene assignment sheet allowing the user to assign newly saved
/// models per scene without ever overwriting existing bindings automatically.
Future<void> showAiProviderSavedSheet(
  BuildContext context,
  WidgetRef ref,
  AIServiceProviderConfig savedProvider,
) {
  final l = AppLocalizations.of(context);
  return showBeeSheet<void>(
    context,
    title: l.aiProviderSavedTitle,
    child: _AiProviderSavedSheetBody(savedProvider: savedProvider),
  );
}

class _AiProviderSavedSheetBody extends ConsumerWidget {
  const _AiProviderSavedSheetBody({required this.savedProvider});

  final AIServiceProviderConfig savedProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final supportedScenes = AICapabilityType.values
        .where((scene) => savedProvider.supportsScene(scene))
        .toList(growable: false);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: beeToneColor(context, BeeTone.success)
                  .withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: BeeStatus(
              label: l.aiProviderSavedSummary(
                savedProvider.effectiveModels.length,
              ),
              tone: BeeTone.success,
            ),
          ),
          if (supportedScenes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              l.aiProviderChooseUsage,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
            const SizedBox(height: 8),
            BeeSurface(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < supportedScenes.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, indent: 12, endIndent: 12),
                    _SavedSceneRow(scene: supportedScenes[i]),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          BeeButton(
            key: const ValueKey('ai-provider-assign-later'),
            kind: BeeButtonKind.secondary,
            label: l.aiProviderAssignLater,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _SavedSceneRow extends ConsumerWidget {
  const _SavedSceneRow({required this.scene});

  final AICapabilityType scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final resolved =
        ref.watch(aiResolvedSceneSelectionProvider(scene)).valueOrNull;
    final currentLabel = resolved == null
        ? l.aiProviderUnassigned
        : '${l.commonCurrent}: ${resolved.displayName}';
    final iconName = switch (scene) {
      AICapabilityType.chat => 'MessageSquare',
      AICapabilityType.text => 'PencilLine',
      AICapabilityType.vision => 'Images',
      AICapabilityType.speech => 'Mic',
    };

    return BeeMenuRow(
      key: ValueKey('ai-provider-saved-scene-${scene.name}'),
      leading: BeeLineIcon(iconName, size: 19),
      title: _sceneDisplayName(l, scene),
      subtitle: currentLabel,
      onTap: () async {
        final picked = await showAiSceneModelPicker(
          context,
          ref,
          scene: scene,
          currentSelection: resolved,
        );
        if (picked != null && context.mounted) {
          showBeeToast(
            context,
            l.aiSceneModelSelectedToast(
              _sceneDisplayName(l, scene),
              picked.selection.displayName,
            ),
            tone: BeeTone.success,
          );
        }
      },
    );
  }
}

String _sceneDisplayName(AppLocalizations l, AICapabilityType scene) =>
    switch (scene) {
      AICapabilityType.chat => l.aiSceneChat,
      AICapabilityType.text => l.aiSceneTextBookkeeping,
      AICapabilityType.vision => l.aiSceneImageBookkeeping,
      AICapabilityType.speech => l.aiSceneSpeechToText,
    };

Future<void> _showInUseDialog(
  BuildContext context,
  List<AICapabilityType> usedScenes,
) {
  final l = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => BeeDialog(
      title: Text(l.aiProviderInUseTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.aiProviderInUseBody),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final scene in usedScenes)
                BeeLabel(label: _sceneDisplayName(l, scene), accent: true),
            ],
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.commonKnow),
        ),
      ],
    ),
  );
}

/// Dialog-based provider editor (preserved for backwards-compatible dialog flows).
class AIProviderEditor extends ConsumerStatefulWidget {
  const AIProviderEditor({super.key, this.provider, this.template});
  final AIServiceProviderConfig? provider;
  final AIProviderTemplate? template;

  @override
  ConsumerState<AIProviderEditor> createState() => _AIProviderEditorState();
}

class _AIProviderEditorState extends ConsumerState<AIProviderEditor> {
  AIProviderEditorController? controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller ??= _createEditorController(
      context,
      ref,
      provider: widget.provider,
      template: widget.template,
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller!, l = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) => BeeDialog(
        title: Text(
          widget.provider == null
              ? (widget.template != null && !widget.template!.isCustom
                  ? widget.template!.name
                  : l.aiProviderAddTitle)
              : l.aiProviderEditTitle,
        ),
        content: _EditorFormBody(
          controller: c,
          provider: widget.provider,
          inDialog: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            onPressed: c.saving || c.busy
                ? null
                : () async {
                    final result = await c.save();
                    if (!context.mounted) return;
                    if (result.$1) {
                      ref
                          .read(aiProviderListForCapabilityRefreshProvider
                              .notifier)
                          .state++;
                      ref
                          .read(aiCapabilityBindingRefreshProvider.notifier)
                          .state++;
                      showBeeToast(context, l.commonSaved,
                          tone: BeeTone.success);
                      Navigator.pop(context, true);
                    } else if (result.$2 != null) {
                      showBeeToast(context, result.$2!, tone: BeeTone.error);
                    }
                  },
            child: c.saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l.commonSave),
          ),
        ],
      ),
    );
  }
}

/// Full-page provider configuration flow used from [AIProviderManagePage] and
/// [AIProviderLibraryPage].
class AIProviderConfigPage extends ConsumerStatefulWidget {
  const AIProviderConfigPage({
    super.key,
    this.provider,
    this.template,
  });

  final AIServiceProviderConfig? provider;
  final AIProviderTemplate? template;

  @override
  ConsumerState<AIProviderConfigPage> createState() =>
      _AIProviderConfigPageState();
}

class _AIProviderConfigPageState extends ConsumerState<AIProviderConfigPage> {
  AIProviderEditorController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= _createEditorController(
      context,
      ref,
      provider: widget.provider,
      template: widget.template,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _pageTitle(AppLocalizations l, AIProviderEditorController c) {
    if (widget.provider != null) {
      return widget.provider!.name.trim().isNotEmpty
          ? widget.provider!.name
          : l.aiProviderEditTitle;
    }
    if (widget.template != null) {
      return widget.template!.isCustom
          ? l.aiProviderCustomName
          : widget.template!.name;
    }
    return l.aiProviderAddTitle;
  }

  Future<void> _save() async {
    final c = _controller!;
    final l = AppLocalizations.of(context);
    final result = await c.save();
    if (!mounted) return;
    if (!result.$1) {
      if (result.$2 != null) {
        showBeeToast(context, result.$2!, tone: BeeTone.error);
      }
      return;
    }

    ref.read(aiProviderListForCapabilityRefreshProvider.notifier).state++;
    ref.read(aiCapabilityBindingRefreshProvider.notifier).state++;

    final saved = c.lastSavedProvider;
    if (saved != null && saved.isValid && saved.effectiveModels.isNotEmpty) {
      await showAiProviderSavedSheet(context, ref, saved);
      if (!mounted) return;
      Navigator.pop(context, true);
      return;
    }

    showBeeToast(context, l.commonSaved, tone: BeeTone.success);
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final provider = widget.provider;
    if (provider == null || provider.isBuiltIn) return;
    final deleted = await confirmAndDeleteProvider(context, ref, provider);
    if (deleted && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: c,
      builder: (context, _) => V4PageScaffold(
        bottomNavigationBar: BeeActionBar(
          primaryLabel: l.commonSave,
          loading: c.saving,
          onPrimary: c.saving || c.busy ? null : _save,
        ),
        body: Column(
          children: [
            BeePageHeader(
              title: _pageTitle(l, c),
              leading: const BackButton(),
              actions: [
                BeeIconButton(
                  label: l.aiProviderHelpAction,
                  icon: const BeeLineIcon('CircleHelp'),
                  onPressed: () => showAiProviderHelpSheet(context),
                ),
              ],
            ),
            Expanded(
              child: BeePageBody(
                eager: true,
                children: [
                  _EditorFormBody(
                    controller: c,
                    provider: widget.provider,
                    inDialog: false,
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
                          l.aiProviderSyntheticTestNote,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.45,
                            color: theme.hintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.provider != null && !c.builtIn)
                    BeeButton(
                      key: const ValueKey('ai-editor-delete-provider'),
                      label: l.aiProviderDeleteTitle,
                      kind: BeeButtonKind.danger,
                      icon: const BeeLineIcon('Trash2', size: 17),
                      onPressed: c.saving || c.busy ? null : _delete,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

AIProviderEditorController _createEditorController(
  BuildContext context,
  WidgetRef ref, {
  AIServiceProviderConfig? provider,
  AIProviderTemplate? template,
}) {
  final capService = ref.read(agentModelCapabilityServiceProvider);
  return AIProviderEditorController(
    l: AppLocalizations.of(context),
    original: provider,
    template: template,
    tester: ref.read(aiProviderConnectionTesterProvider),
    reachabilityTester: ref.read(aiProviderReachabilityTesterProvider),
    onCapabilities: (cfg, cap) => capService.cache(cfg, cap),
    onInvalidateCapabilities: (cfg) async {
      await capService.invalidate(cfg);
      if (cfg.baseUrl.trim().isNotEmpty) {
        await capService.invalidateAllForProvider(cfg.baseUrl);
      }
    },
  );
}

class _EditorFormBody extends ConsumerWidget {
  const _EditorFormBody({
    required this.controller,
    required this.provider,
    required this.inDialog,
  });

  final AIProviderEditorController controller;
  final AIServiceProviderConfig? provider;
  final bool inDialog;

  Future<void> _openDiscovery(BuildContext context, WidgetRef ref) async {
    final c = controller;
    final picked = await Navigator.push<List<AIModelEntry>>(
      context,
      MaterialPageRoute<List<AIModelEntry>>(
        builder: (_) => AIModelDiscoveryPage(
          config: c.draft,
          initialSelected: c.savedModels,
          template: c.resolvedTemplate,
        ),
      ),
    );
    if (picked != null) {
      c.setSavedModels(picked);
    }
  }

  Future<void> _openManualAdd(BuildContext context) async {
    final added = await showManualAddModelSheet(context);
    if (added != null) {
      controller.addManualModel(added);
    }
  }

  Future<void> _openDiagnostic(
    BuildContext context,
    WidgetRef ref,
    AIModelEntry model,
  ) async {
    final c = controller;
    await showAiModelDiagnosticSheet(
      context,
      ref,
      config: c.draft,
      model: model,
      onVerified: c.updateSavedModel,
    );
  }

  Future<void> _removeModel(BuildContext context, AIModelEntry model) async {
    final orig = provider;
    if (orig != null && orig.id.isNotEmpty && orig.id != 'test') {
      final usedScenes = await AIProviderManager.scenesUsingProvider(
        orig.id,
        modelId: model.id,
        draftProvider: controller.draft,
        ignoreUnconfigured: true,
      );
      if (usedScenes.isNotEmpty) {
        if (context.mounted) {
          await _showInUseDialog(context, usedScenes);
        }
        return;
      }
    }
    controller.removeSavedModel(model.id);
  }

  List<Widget> _buildModelCapabilityTags(
    AppLocalizations l,
    AIModelEntry entry,
  ) {
    final tags = <Widget>[];
    if (entry.supportsChatTools) {
      tags.add(BeeLabel(label: l.aiModelFilterTools, accent: true));
    } else if (entry.supportsText) {
      tags.add(
        BeeLabel(
          label: entry.verified &&
                  !entry.supportsVision &&
                  !entry.supportsSpeech
              ? l.aiModelTagChatOnly
              : l.aiCapabilityText,
        ),
      );
    }
    if (entry.supportsThinking) {
      tags.add(BeeLabel(label: l.aiModelFilterThinking, accent: true));
    }
    if (entry.supportsVision) {
      tags.add(BeeLabel(label: l.aiModelFilterVision));
    }
    if (entry.supportsSpeech) {
      tags.add(BeeLabel(label: l.aiModelFilterSpeech));
    }
    if (!entry.verified && !entry.supportsChatTools) {
      tags.add(BeeLabel(label: l.aiModelTagPending, muted: true));
    }
    return tags;
  }

  bool _isModelInUse(
    AICapabilityBinding? binding,
    AIModelEntry model,
  ) {
    final orig = provider;
    if (binding == null || orig == null || !orig.isValid) return false;
    final draft = controller.draft;
    for (final scene in AICapabilityType.values) {
      if (binding.providerIdFor(scene) != orig.id) continue;
      final explicit = binding.modelIdFor(scene)?.trim();
      final resolved = (explicit != null && explicit.isNotEmpty)
          ? explicit
          : draft.modelIdForScene(scene);
      if (resolved == model.id) return true;
    }
    return false;
  }

  Future<void> _openKey() async {
    final uri = Uri.parse(WebsiteUrls.glmInvite);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        logger.warning('AIProviderEditPage', '无法打开邀请链接: $uri');
      }
    } catch (e) {
      logger.error('AIProviderEditPage', '打开邀请链接失败: $uri', e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = controller;
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final binding = ref.watch(aiCapabilityBindingProvider).valueOrNull;
    final template = c.resolvedTemplate;

    final basicInfoContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!inDialog && template != null && !template.isCustom) ...[
          Row(
            children: [
              AIProviderGlyph(
                config: provider,
                template: template,
                size: 34,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      template.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      template.subtitle,
                      style: TextStyle(fontSize: 11.5, color: theme.hintColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ] else ...[
          Text(
            l.aiProviderBasicInfo,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
        ],
        BeeField(
          label: l.aiProviderName,
          controller: c.name,
          hint: l.aiProviderNameHint,
          enabled: !c.builtIn,
        ),
        const SizedBox(height: 14),
        BeeField(
          label: 'Base URL',
          controller: c.url,
          hint: 'https://api.example.com/v1',
          helper: c.baseUrlLocked ? null : l.aiCustomBaseUrlHelper,
          enabled: !c.baseUrlLocked,
        ),
        const SizedBox(height: 14),
        BeeField(
          label: 'API Key',
          controller: c.key,
          obscure: c.obscure,
          hint: l.aiCloudApiKeyHintCustom,
          suffixIcon: BeeIconButton(
            label: c.obscure ? l.aiProviderShowKey : l.aiProviderHideKey,
            icon: BeeLineIcon(c.obscure ? 'EyeOff' : 'Eye', size: 18),
            onPressed: c.toggleObscure,
          ),
        ),
        if (c.builtIn) ...[
          const SizedBox(height: 8),
          Text(
            l.aiCloudApiKeyHelper,
            style: TextStyle(fontSize: 11, color: theme.hintColor),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _openKey,
                child: Text(l.aiCloudApiGetKey),
              ),
              TextButton(
                onPressed: () => showAiProviderHelpSheet(context),
                child: Text(l.aiCloudApiTutorial),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        BeeButton(
          key: const ValueKey('ai-provider-test-connection'),
          label: c.connectionStatus == TestStatus.testing
              ? l.aiProviderTestingConnection
              : l.aiProviderTestConnection,
          kind: BeeButtonKind.secondary,
          icon: const BeeLineIcon('PlugZap', size: 16),
          loading: c.connectionStatus == TestStatus.testing,
          onPressed: c.key.text.trim().isEmpty || c.busy
              ? null
              : () async {
                  await c.testConnection();
                },
        ),
        if (c.connectionStatus == TestStatus.success &&
            c.connectionMessage != null) ...[
          const SizedBox(height: 10),
          BeeStatus(
            label: c.connectionMessage!,
            tone: BeeTone.success,
          ),
        ] else if (c.connectionStatus == TestStatus.failed &&
            c.connectionMessage != null) ...[
          const SizedBox(height: 10),
          BeeStatus(
            label: c.connectionMessage!,
            tone: BeeTone.error,
          ),
        ],
      ],
    );

    final discoveryAndSavedModels = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BeeMenuRow(
          key: const ValueKey('ai-editor-discover-models'),
          leading: const BeeLineIcon('Search', size: 20),
          title: l.aiModelDiscoveryTitle,
          subtitle: l.aiModelDiscoveryEntrySubtitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l.aiModelDiscoverySelectedCount(c.savedModels.length),
                style: TextStyle(fontSize: 11.5, color: theme.hintColor),
              ),
              const SizedBox(width: 4),
              const BeeLineIcon('ChevronRight', size: 16),
            ],
          ),
          onTap: () => _openDiscovery(context, ref),
        ),
        const Divider(height: 1, indent: 12, endIndent: 12),
        BeeMenuRow(
          key: const ValueKey('ai-editor-manual-add-model'),
          leading: const BeeLineIcon('Plus', size: 20),
          title: l.aiModelManualAddTitle,
          subtitle: l.aiModelManualIdHint,
          onTap: () => _openManualAdd(context),
        ),
        for (final model in c.savedModels) ...[
          const Divider(height: 1, indent: 12, endIndent: 12),
          _buildSavedModelRow(context, ref, l, theme, binding, model),
        ],
      ],
    );

    if (inDialog) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          basicInfoContent,
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Text(
            l.aiProviderModels,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          discoveryAndSavedModels,
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BeeSurface(child: basicInfoContent),
        const SizedBox(height: 12),
        BeeSectionLabel(l.aiProviderModels),
        const SizedBox(height: 6),
        BeeSurface(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: discoveryAndSavedModels,
        ),
      ],
    );
  }

  Widget _buildSavedModelRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
    ThemeData theme,
    AICapabilityBinding? binding,
    AIModelEntry model,
  ) {
    final inUse = _isModelInUse(binding, model);
    final tags = _buildModelCapabilityTags(l, model);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Semantics(
            container: true,
            button: true,
            child: InkWell(
              key: ValueKey('ai-editor-saved-model-${model.id}'),
              borderRadius: BorderRadius.circular(13),
              onTap: () => _openDiagnostic(context, ref, model),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 28,
                      child: BeeLineIcon('Layers', size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            model.displayName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (model.displayName != model.id) ...[
                            const SizedBox(height: 1),
                            Text(
                              model.id,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.hintColor,
                              ),
                            ),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            inUse
                                ? l.aiModelTagInUseTest
                                : l.aiModelTagClickTest,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.hintColor,
                            ),
                          ),
                          if (tags.isNotEmpty) ...[
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: tags,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    BeeLineIcon(
                      'Zap',
                      size: 16,
                      color: theme.hintColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        BeeIconButton(
          key: ValueKey('ai-editor-remove-model-${model.id}'),
          label: l.commonRemove,
          icon: BeeLineIcon('Trash2', size: 16, color: theme.hintColor),
          onPressed: () => _removeModel(context, model),
        ),
      ],
    );
  }
}
