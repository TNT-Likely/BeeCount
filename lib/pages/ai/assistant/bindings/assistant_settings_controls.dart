import 'dart:async';

import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../agent/runtime/agent_execution_settings.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_templates.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers.dart';
import '../../../../providers/ai_chat_providers.dart';
import '../../../../providers/ai_config_providers.dart';
import '../../../../services/ai/chat_session_store.dart';
import '../../../shared/scaffold/widgets/page_scaffold.dart';
import '../../agent_activity_page.dart';
import '../../agent_memory_page.dart';
import '../../agent_permissions_page.dart';
import '../../bindings/ai_scene_picker_sheet.dart';

class AssistantSettingsControls extends ConsumerStatefulWidget {
  const AssistantSettingsControls({super.key, this.ledgerId});

  /// Optional explicit ledger scope; falls back to [currentLedgerIdProvider].
  final int? ledgerId;

  @override
  ConsumerState<AssistantSettingsControls> createState() =>
      _AssistantSettingsControlsState();
}

class _AssistantSettingsControlsState
    extends ConsumerState<AssistantSettingsControls> {
  AgentExecutionSettings? settings;
  Object? error;
  bool saving = false;
  bool loading = true;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final gen = ++_loadGeneration;
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }
    try {
      final value = await ref.read(agentExecutionSettingsStoreProvider).read();
      if (mounted && gen == _loadGeneration) {
        setState(() {
          settings = value;
          error = null;
        });
      }
    } catch (e) {
      if (mounted && gen == _loadGeneration) setState(() => error = e);
    } finally {
      if (mounted && gen == _loadGeneration) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> _reloadSilently() async {
    final gen = ++_loadGeneration;
    try {
      final value = await ref.read(agentExecutionSettingsStoreProvider).read();
      if (mounted && !saving && gen == _loadGeneration) {
        setState(() {
          settings = value;
          error = null;
        });
      }
    } catch (_) {}
  }

  Future<bool> _persistUpdate(Future<void> Function() write) async {
    if (saving || loading) return false;
    final gen = ++_loadGeneration;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await write();
      final value = await ref.read(agentExecutionSettingsStoreProvider).read();
      if (mounted && gen == _loadGeneration) {
        setState(() {
          settings = value;
          error = null;
        });
      }
      return true;
    } catch (e) {
      if (mounted && gen == _loadGeneration) setState(() => error = e);
      return false;
    } finally {
      if (mounted && gen == _loadGeneration) setState(() => saving = false);
    }
  }

  ({AIModelThinkingControl control, List<AIThinkingEffort> efforts})
      _thinkingCapabilityFor(ResolvedAIModelSelection? selection) {
    if (selection == null || selection.isOnDevice) {
      return (
        control: AIModelThinkingControl.unsupported,
        efforts: const <AIThinkingEffort>[],
      );
    }
    return AIProviderTemplates.inferThinkingControl(
      selection.provider,
      selection.modelId,
    );
  }

  Future<void> _pickDefaultChatModel(
    ResolvedAIModelSelection? currentSelection,
    int effectiveLedgerId,
  ) async {
    final l = AppLocalizations.of(context);
    final picked = await showAiSceneModelPicker(
      context,
      ref,
      scene: AICapabilityType.chat,
      currentSelection: currentSelection,
    );
    if (picked == null || !mounted) return;

    final switchedProvider = currentSelection == null ||
        currentSelection.provider.id != picked.selection.provider.id;
    final switchedModel = switchedProvider ||
        currentSelection.modelId != picked.selection.modelId;

    if (!picked.selection.isOnDevice && !picked.includeHistory) {
      await _recordHistoryBoundaryForLedger(effectiveLedgerId);
    }

    if (switchedModel) {
      final cap = _thinkingCapabilityFor(picked.selection);
      final supportsToggle = cap.control == AIModelThinkingControl.toggle ||
          cap.control == AIModelThinkingControl.effortLevels;
      final current = settings;
      if (supportsToggle &&
          current != null &&
          current.thinkingMode == AgentThinkingMode.followModel) {
        await _persistUpdate(
          () => ref
              .read(agentExecutionSettingsStoreProvider)
              .setThinkingMode(AgentThinkingMode.off),
        );
      }
    }

    if (mounted) {
      showBeeToast(
        context,
        l.aiSceneModelSelectedToast(l.aiSceneChat, picked.selection.displayName),
        tone: BeeTone.success,
      );
    }
  }

  Future<void> _recordHistoryBoundaryForLedger(int ledgerId) async {
    try {
      final db = ref.read(databaseProvider);
      final store = ChatSessionStore(db);
      var conversationId = ref.read(currentConversationIdProvider);
      if (conversationId == null ||
          !await store.belongsToLedger(conversationId, ledgerId)) {
        final history = await store.history(ledgerId);
        conversationId = history.isEmpty ? null : history.first.id;
      }
      if (conversationId == null) return;
      final latestMessageId = await store.latestMessageId(conversationId);
      if (latestMessageId != null && latestMessageId > 0) {
        await ref
            .read(aiChatRunManagerProvider)
            .setConversationHistoryBoundary(conversationId, latestMessageId);
      }
    } catch (_) {
      // Local-first best effort: never block model switching if no active
      // conversation database is available yet.
    }
  }

  Future<void> _openThinkingSheet(ResolvedAIModelSelection? selection) async {
    final l = AppLocalizations.of(context);
    final cap = _thinkingCapabilityFor(selection);

    if (selection == null ||
        selection.isOnDevice ||
        cap.control == AIModelThinkingControl.unsupported ||
        cap.control == AIModelThinkingControl.unknown ||
        cap.control == AIModelThinkingControl.fixedOn) {
      final isFixedOn = cap.control == AIModelThinkingControl.fixedOn;
      await showBeeSheet<void>(
        context,
        title: l.aiThinkingTitle,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (selection != null) ...[
                _ModelIdentityHeader(selection: selection),
                const SizedBox(height: 12),
              ],
              BeeStatus(
                label: isFixedOn
                    ? l.aiThinkingFixedOnSubtitle
                    : l.aiThinkingUnsupportedSubtitle,
                detail: l.aiThinkingDepthNote,
                tone: BeeTone.neutral,
              ),
              const SizedBox(height: 16),
              BeeButton(
                label: l.commonKnow,
                kind: BeeButtonKind.secondary,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
      return;
    }

    final current = settings;
    if (current == null || saving || loading) return;

    final availableEfforts =
        cap.efforts.isNotEmpty ? cap.efforts : AIThinkingEffort.values;

    await showBeeSheet<void>(
      context,
      title: l.aiThinkingTitle,
      child: _ThinkingModeSheet(
        selection: selection,
        control: cap.control,
        availableEfforts: availableEfforts,
        initialMode: current.thinkingMode,
        initialEffort: current.thinkingEffort,
        onSelectMode: (mode) => _persistUpdate(
          () => ref
              .read(agentExecutionSettingsStoreProvider)
              .setThinkingMode(mode),
        ),
        onSelectEffort: (effort) => _persistUpdate(
          () => ref
              .read(agentExecutionSettingsStoreProvider)
              .setThinkingEffort(effort),
        ),
      ),
    );
  }

  Future<void> _openBookkeepingThinkingSheet() async {
    final current = settings;
    if (current == null || saving || loading) return;
    final l = AppLocalizations.of(context);

    await showBeeSheet<void>(
      context,
      title: l.aiThinkingBookkeepingTitle,
      child: _BookkeepingThinkingSheet(
        initialMode: current.bookkeepingThinkingMode,
        onSelectMode: (mode) => _persistUpdate(
          () => ref
              .read(agentExecutionSettingsStoreProvider)
              .setBookkeepingThinkingMode(mode),
        ),
      ),
    );
  }

  List<BeeExecutionDepthOption> options(AppLocalizations l) => [
        BeeExecutionDepthOption(
          turns: AgentExecutionSettings.automaticChoice,
          label: l.agentDepthAuto,
          description: l.agentDepthAutoDescription,
        ),
        for (final item in [
          (2, l.agentExecutionDepthQuick),
          (AgentExecutionSettings.standardTurns, l.agentExecutionDepthStandard),
          (6, l.agentExecutionDepthDeep),
          (AgentExecutionSettings.maximumTurns, l.agentExecutionDepthCustom),
        ])
          BeeExecutionDepthOption(
            turns: item.$1,
            label: item.$2,
            description: l.agentExecutionDepthSelected(item.$1),
          ),
      ];

  Future<void> choose() async {
    if (settings == null || saving || loading) return;
    final l = AppLocalizations.of(context);
    final selected = await showBeeSheet<int>(
      context,
      title: l.agentExecutionDepthChooseTitle,
      child: SingleChildScrollView(
        child: BeeExecutionDepthPicker(
          options: options(l),
          selected: settings!.automatic
              ? AgentExecutionSettings.automaticChoice
              : settings!.maximumModelTurns,
          onChanged: (v) => Navigator.pop(context, v),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await _persistUpdate(
      () => ref
          .read(agentExecutionSettingsStoreProvider)
          .setMaximumModelTurns(selected),
    );
  }

  Future<void> _chooseContextWindow() async {
    final current = settings;
    if (current == null || saving || loading) return;
    final l = AppLocalizations.of(context);
    final selected = await showBeeSheet<AgentContextWindowMode>(
      context,
      title: l.aiContextWindowTitle,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InlineNote(icon: 'Info', text: l.aiContextWindowNote),
            const SizedBox(height: 8),
            for (final mode in AgentContextWindowMode.values)
              BeeRadioTile<AgentContextWindowMode>(
                key: ValueKey('context-window-option-${mode.name}'),
                label: _contextWindowLabel(l, mode),
                value: mode,
                groupValue: current.contextWindowMode,
                onChanged: (v) => Navigator.pop(context, v),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !mounted) return;
    await _persistUpdate(
      () => ref
          .read(agentExecutionSettingsStoreProvider)
          .setContextWindowMode(selected),
    );
  }

  Future<void> _openGenerationOptionsSheet() async {
    final current = settings;
    if (current == null || saving || loading) return;
    final l = AppLocalizations.of(context);
    await showBeeSheet<void>(
      context,
      title: l.aiGenOptionsTitle,
      child: _GenerationOptionsSheet(
        initialOptions: current.generationOptions,
        onSave: (next) => _persistUpdate(
          () => ref
              .read(agentExecutionSettingsStoreProvider)
              .setGenerationOptions(next),
        ),
      ),
    );
  }

  void go(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  static String _thinkingModeLabel(AppLocalizations l, AgentThinkingMode mode) =>
      switch (mode) {
        AgentThinkingMode.off => l.aiThinkingOff,
        AgentThinkingMode.followModel => l.aiThinkingFollowModel,
        AgentThinkingMode.on => l.aiThinkingOn,
      };

  static String _thinkingEffortLabel(
    AppLocalizations l,
    AIThinkingEffort effort,
  ) =>
      switch (effort) {
        AIThinkingEffort.low => l.aiThinkingEffortLow,
        AIThinkingEffort.high => l.aiThinkingEffortHigh,
        AIThinkingEffort.max => l.aiThinkingEffortMax,
      };

  static String _contextWindowLabel(
    AppLocalizations l,
    AgentContextWindowMode mode,
  ) =>
      switch (mode) {
        AgentContextWindowMode.onlyCurrent => l.aiContextWindowOnlyCurrent,
        AgentContextWindowMode.last3Turns => l.aiContextWindowLast3,
        AgentContextWindowMode.last6Turns => l.aiContextWindowLast6,
        AgentContextWindowMode.auto => l.aiContextWindowAuto,
      };

  String _modelSubtitle(
    AppLocalizations l,
    ResolvedAIModelSelection? selection,
  ) {
    if (selection == null) return l.aiChatComposerUnconfigured;
    if (selection.isOnDevice) return l.aiChatLocalSlowSubtitle;
    if (selection.isLegacyUnavailable) return l.aiProviderLegacyBannerSubtitle;
    if (!selection.provider.isValid) {
      return '${selection.provider.name} · ${l.aiProviderNoApiKey}';
    }
    final entry = selection.modelEntry ??
        selection.provider.findSavedModel(selection.modelId);
    final supportsChatTools = entry?.supportsChatTools ?? false;
    final capLabel =
        supportsChatTools ? l.aiChatCanCallTools : l.aiChatOnlyPlainChat;
    return '${selection.provider.name} · $capLabel';
  }

  Widget _buildModelTrailing(
    BuildContext context,
    AppLocalizations l,
    ResolvedAIModelSelection? selection,
  ) {
    if (selection == null) {
      return const BeeLineIcon('ChevronRight', size: 16);
    }
    final tone = selection.isOnDevice
        ? BeeTone.success
        : (selection.isLegacyUnavailable ? BeeTone.error : BeeTone.warning);
    final pill = BeeStatusPill(
      label: selection.isOnDevice ? l.aiRouteLocalTag : l.aiRouteCloudTag,
      tone: tone,
      icon: BeeLineIcon(
        selection.isOnDevice ? 'Smartphone' : 'Cloud',
        size: 12,
        color: beeToneColor(context, tone),
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 116),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: pill),
          const SizedBox(width: 4),
          const BeeLineIcon('ChevronRight', size: 16),
        ],
      ),
    );
  }

  Widget _trailingValue(
    BuildContext context,
    String text, {
    bool showChevron = true,
  }) {
    final hintColor = Theme.of(context).hintColor;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12, color: hintColor),
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 4),
            const BeeLineIcon('ChevronRight', size: 16),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen<int>(aiCapabilityBindingRefreshProvider, (prev, next) {
      if (prev != next && !saving && !loading) {
        unawaited(_reloadSilently());
      }
    });
    final int effectiveLedgerId =
        widget.ledgerId ?? ref.watch(currentLedgerIdProvider);
    final selectionAsync =
        ref.watch(aiResolvedSceneSelectionProvider(AICapabilityType.chat));
    final selection = selectionAsync.when(
      skipLoadingOnReload: true,
      data: (value) => value,
      loading: () => selectionAsync.valueOrNull,
      error: (_, __) => selectionAsync.valueOrNull,
    );

    final thinkingCap = _thinkingCapabilityFor(selection);
    final isThinkingToggleable =
        thinkingCap.control == AIModelThinkingControl.toggle ||
            thinkingCap.control == AIModelThinkingControl.effortLevels;
    final isFixedOn = thinkingCap.control == AIModelThinkingControl.fixedOn;
    final currentThinkingMode =
        settings?.thinkingMode ?? AgentThinkingMode.followModel;
    final showEffortRow = settings != null &&
        currentThinkingMode == AgentThinkingMode.on &&
        thinkingCap.control == AIModelThinkingControl.effortLevels;

    final thinkingSubtitle = isFixedOn
        ? l.aiThinkingFixedOnSubtitle
        : !isThinkingToggleable
            ? l.aiThinkingUnsupportedSubtitle
            : switch (currentThinkingMode) {
                AgentThinkingMode.off => l.aiThinkingOffSubtitle,
                AgentThinkingMode.on => l.aiThinkingOnSubtitle,
                AgentThinkingMode.followModel => l.aiThinkingFollowDesc,
              };

    final Widget thinkingTrailing;
    if (isFixedOn) {
      thinkingTrailing = _trailingValue(context, l.aiThinkingActiveLabel);
    } else if (!isThinkingToggleable) {
      thinkingTrailing = _trailingValue(
        context,
        l.aiThinkingNotAdjustable,
        showChevron: false,
      );
    } else if (loading || saving) {
      thinkingTrailing = const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else {
      thinkingTrailing =
          _trailingValue(context, _thinkingModeLabel(l, currentThinkingMode));
    }

    final busySpinner = const SizedBox(
      width: 20,
      height: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    final settingsEditable = settings != null && !saving && !loading;

    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(
            title: l.aiChatSettingsTitle,
            leading: const BackButton(),
          ),
          Expanded(
            child: BeePageBody(
              eager: true,
              children: [
                if (error != null)
                  BeeSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BeeStatus(
                          label: '${l.commonError}: $error',
                          tone: BeeTone.error,
                        ),
                        const SizedBox(height: 8),
                        BeeButton(
                          label: l.helpCenterRetry,
                          kind: BeeButtonKind.secondary,
                          onPressed: load,
                        ),
                      ],
                    ),
                  ),

                // Card 1 — 默认聊天模型 & 模型思考
                BeeSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                        child: Text(
                          l.aiChatDefaultModelSection,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.hintColor,
                          ),
                        ),
                      ),
                      BeeMenuRow(
                        key: const Key('chat-settings-default-model'),
                        leading: const BeeLineIcon('MessageSquare'),
                        title: selection != null &&
                                selection.displayName.isNotEmpty
                            ? selection.displayName
                            : l.aiProviderNotConfiguredText,
                        subtitle: _modelSubtitle(l, selection),
                        trailing: _buildModelTrailing(context, l, selection),
                        onTap: () => _pickDefaultChatModel(
                          selection,
                          effectiveLedgerId,
                        ),
                      ),
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        key: const Key('chat-settings-thinking-mode'),
                        leading: const BeeLineIcon('Brain'),
                        title: l.aiThinkingTitle,
                        subtitle: thinkingSubtitle,
                        trailing: thinkingTrailing,
                        onTap: isThinkingToggleable && !settingsEditable
                            ? null
                            : () => _openThinkingSheet(selection),
                      ),
                      if (showEffortRow) ...[
                        const Divider(height: 1, indent: 12, endIndent: 12),
                        BeeMenuRow(
                          key: const Key('chat-settings-thinking-effort'),
                          leading: const BeeLineIcon('SlidersHorizontal'),
                          title: l.aiThinkingEffortTitle,
                          subtitle: l.aiThinkingEffortSubtitle,
                          trailing: loading || saving
                              ? busySpinner
                              : _trailingValue(
                                  context,
                                  _thinkingEffortLabel(
                                    l,
                                    settings!.thinkingEffort,
                                  ),
                                ),
                          onTap: settingsEditable
                              ? () => _openThinkingSheet(selection)
                              : null,
                        ),
                      ],
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        key: const Key('chat-settings-bookkeeping-thinking'),
                        leading: const BeeLineIcon('PencilLine'),
                        title: l.aiThinkingBookkeepingTitle,
                        subtitle: l.aiThinkingBookkeepingSubtitle,
                        trailing: loading || saving
                            ? busySpinner
                            : _trailingValue(
                                context,
                                _thinkingModeLabel(
                                  l,
                                  settings?.bookkeepingThinkingMode ??
                                      AgentThinkingMode.off,
                                ),
                              ),
                        onTap: settingsEditable
                            ? _openBookkeepingThinkingSheet
                            : null,
                      ),
                    ],
                  ),
                ),

                // Inline tip
                _InlineNote(icon: 'Zap', text: l.aiChatOnceTip),

                // Card 2 — 执行与生成偏好
                BeeSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      BeeMenuRow(
                        key: const Key('chat-settings-execution-depth'),
                        title: l.agentExecutionDepthEntry,
                        subtitle: settings == null
                            ? l.agentExecutionDepthEntryDescription
                            : settings!.automatic
                                ? l.agentDepthAutoDescription
                                : l.agentExecutionDepthSelected(
                                    settings!.maximumModelTurns,
                                  ),
                        leading: const BeeLineIcon('Layers'),
                        trailing: loading || saving
                            ? busySpinner
                            : (settings != null && settings!.automatic
                                ? _trailingValue(context, l.agentDepthAuto)
                                : null),
                        onTap: settingsEditable ? choose : null,
                      ),
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        key: const Key('chat-settings-context-window'),
                        leading: const BeeLineIcon('History'),
                        title: l.aiContextWindowTitle,
                        subtitle: l.aiContextWindowSubtitle,
                        trailing: loading || saving
                            ? busySpinner
                            : _trailingValue(
                                context,
                                _contextWindowLabel(
                                  l,
                                  settings?.contextWindowMode ??
                                      AgentContextWindowMode.auto,
                                ),
                              ),
                        onTap: settingsEditable ? _chooseContextWindow : null,
                      ),
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        key: const Key('chat-settings-generation-options'),
                        leading: const BeeLineIcon('SlidersHorizontal'),
                        title: l.aiGenOptionsTitle,
                        subtitle: l.aiGenOptionsSubtitle,
                        trailing: loading || saving ? busySpinner : null,
                        onTap: settingsEditable
                            ? _openGenerationOptionsSheet
                            : null,
                      ),
                    ],
                  ),
                ),

                // Card 3 — 权限、本地记忆、最近活动
                BeeSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      BeeMenuRow(
                        title: l.agentAssistantPermissionsEntry,
                        subtitle: l.agentAssistantPermissionsEntryDescription,
                        leading: const BeeLineIcon('ShieldCheck'),
                        onTap: () => go(const AgentPermissionsPage()),
                      ),
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        title: l.agentAssistantMemoryEntry,
                        subtitle: l.agentAssistantMemoryEntryDescription,
                        leading: const BeeLineIcon('Brain'),
                        onTap: () =>
                            go(AgentMemoryPage(ledgerId: effectiveLedgerId)),
                      ),
                      const Divider(height: 1, indent: 12, endIndent: 12),
                      BeeMenuRow(
                        title: l.agentAssistantActivityEntry,
                        subtitle: l.agentAssistantActivityEntryDescription,
                        leading: const BeeLineIcon('Clock'),
                        onTap: () =>
                            go(AgentActivityPage(ledgerId: effectiveLedgerId)),
                      ),
                    ],
                  ),
                ),

                // Footer note
                _InlineNote(icon: 'Info', text: l.aiChatBookkeepingScopeNote),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineNote extends StatelessWidget {
  const _InlineNote({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: BeeLineIcon(icon, size: 15, color: hint),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, height: 1.45, color: hint),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelIdentityHeader extends StatelessWidget {
  const _ModelIdentityHeader({required this.selection});

  final ResolvedAIModelSelection selection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        BeeLineIcon(
          selection.isOnDevice ? 'Smartphone' : 'Cloud',
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            selection.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _ThinkingModeSheet extends StatefulWidget {
  const _ThinkingModeSheet({
    required this.selection,
    required this.control,
    required this.availableEfforts,
    required this.initialMode,
    required this.initialEffort,
    required this.onSelectMode,
    required this.onSelectEffort,
  });

  final ResolvedAIModelSelection selection;
  final AIModelThinkingControl control;
  final List<AIThinkingEffort> availableEfforts;
  final AgentThinkingMode initialMode;
  final AIThinkingEffort initialEffort;
  final Future<bool> Function(AgentThinkingMode mode) onSelectMode;
  final Future<bool> Function(AIThinkingEffort effort) onSelectEffort;

  @override
  State<_ThinkingModeSheet> createState() => _ThinkingModeSheetState();
}

class _ThinkingModeSheetState extends State<_ThinkingModeSheet> {
  late AgentThinkingMode _mode = widget.initialMode;
  late AIThinkingEffort _effort = widget.initialEffort;
  bool _busy = false;

  Future<void> _selectMode(AgentThinkingMode next) async {
    if (_busy || next == _mode) return;
    setState(() => _busy = true);
    final ok = await widget.onSelectMode(next);
    if (!mounted) return;
    setState(() {
      if (ok) _mode = next;
      _busy = false;
    });
  }

  Future<void> _selectEffort(AIThinkingEffort next) async {
    if (_busy || next == _effort) return;
    setState(() => _busy = true);
    final ok = await widget.onSelectEffort(next);
    if (!mounted) return;
    setState(() {
      if (ok) _effort = next;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showEffort = _mode == AgentThinkingMode.on &&
        widget.control == AIModelThinkingControl.effortLevels;
    final activeEffort = widget.availableEfforts.contains(_effort)
        ? _effort
        : widget.availableEfforts.first;
    final desc = switch (_mode) {
      AgentThinkingMode.off => l.aiThinkingOffDesc,
      AgentThinkingMode.followModel => l.aiThinkingFollowDesc,
      AgentThinkingMode.on => l.aiThinkingOnDesc,
    };

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ModelIdentityHeader(selection: widget.selection),
          const SizedBox(height: 12),
          BeeSegmented<AgentThinkingMode>(
            key: const Key('thinking-mode-segmented'),
            value: _mode,
            onChanged: _busy ? null : _selectMode,
            items: [
              BeeSegment(AgentThinkingMode.off, l.aiThinkingOff),
              BeeSegment(
                AgentThinkingMode.followModel,
                l.aiThinkingFollowModel,
              ),
              BeeSegment(AgentThinkingMode.on, l.aiThinkingOn),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: theme.hintColor,
            ),
          ),
          if (showEffort) ...[
            const SizedBox(height: 14),
            BeeSectionLabel(l.aiThinkingEffortTitle),
            const SizedBox(height: 6),
            BeeSegmented<AIThinkingEffort>(
              key: const Key('thinking-effort-segmented'),
              value: activeEffort,
              onChanged: _busy ? null : _selectEffort,
              items: [
                for (final effort in widget.availableEfforts)
                  BeeSegment(
                    effort,
                    _AssistantSettingsControlsState._thinkingEffortLabel(
                      l,
                      effort,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          _InlineNote(icon: 'Info', text: l.aiThinkingDepthNote),
          const SizedBox(height: 16),
          BeeButton(
            label: l.commonFinish,
            onPressed: _busy ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _BookkeepingThinkingSheet extends StatefulWidget {
  const _BookkeepingThinkingSheet({
    required this.initialMode,
    required this.onSelectMode,
  });

  final AgentThinkingMode initialMode;
  final Future<bool> Function(AgentThinkingMode mode) onSelectMode;

  @override
  State<_BookkeepingThinkingSheet> createState() =>
      _BookkeepingThinkingSheetState();
}

class _BookkeepingThinkingSheetState extends State<_BookkeepingThinkingSheet> {
  late AgentThinkingMode _mode = widget.initialMode;
  bool _busy = false;

  Future<void> _selectMode(AgentThinkingMode next) async {
    if (_busy || next == _mode) return;
    setState(() => _busy = true);
    final ok = await widget.onSelectMode(next);
    if (!mounted) return;
    setState(() {
      if (ok) _mode = next;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final desc = switch (_mode) {
      AgentThinkingMode.off => l.aiThinkingOffDesc,
      AgentThinkingMode.followModel => l.aiThinkingFollowDesc,
      AgentThinkingMode.on => l.aiThinkingOnDesc,
    };

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InlineNote(icon: 'Info', text: l.aiThinkingBookkeepingSubtitle),
          const SizedBox(height: 12),
          BeeSegmented<AgentThinkingMode>(
            key: const Key('bookkeeping-thinking-segmented'),
            value: _mode,
            onChanged: _busy ? null : _selectMode,
            items: [
              BeeSegment(AgentThinkingMode.off, l.aiThinkingOff),
              BeeSegment(
                AgentThinkingMode.followModel,
                l.aiThinkingFollowModel,
              ),
              BeeSegment(AgentThinkingMode.on, l.aiThinkingOn),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: TextStyle(
              fontSize: 12,
              height: 1.45,
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 16),
          BeeButton(
            label: l.commonFinish,
            onPressed: _busy ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _GenerationOptionsSheet extends StatefulWidget {
  const _GenerationOptionsSheet({
    required this.initialOptions,
    required this.onSave,
  });

  final AgentGenerationOptions initialOptions;
  final Future<bool> Function(AgentGenerationOptions options) onSave;

  @override
  State<_GenerationOptionsSheet> createState() =>
      _GenerationOptionsSheetState();
}

class _GenerationOptionsSheetState extends State<_GenerationOptionsSheet> {
  late AgentGenerationOptions _options = widget.initialOptions;
  bool _busy = false;

  Future<void> _update(AgentGenerationOptions next) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await widget.onSave(next);
    if (!mounted) return;
    setState(() {
      if (ok) _options = next;
      _busy = false;
    });
  }

  static String _formatTokenLimit(AppLocalizations l, int? value) =>
      switch (value) {
        null => l.aiContextWindowAuto,
        512 => '512',
        1024 => '1,024',
        2048 => '2,048',
        _ => '$value',
      };

  static String _formatTimeout(AppLocalizations l, int? seconds) =>
      seconds == null ? l.aiContextWindowAuto : l.aiGenTimeoutSeconds(seconds);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InlineNote(icon: 'Info', text: l.aiGenOptionsNote),
          const SizedBox(height: 12),
          BeeSurface(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: BeeToggleRow(
              key: const Key('gen-options-stream-toggle'),
              leading: const BeeLineIcon('Zap', size: 20),
              title: l.aiGenStreamTitle,
              subtitle: l.aiGenStreamSubtitle,
              value: _options.streamEnabled,
              onChanged: _busy
                  ? null
                  : (v) => _update(_options.copyWith(streamEnabled: v)),
            ),
          ),
          const SizedBox(height: 14),
          BeeSectionLabel(l.aiGenMaxTokensTitle),
          const SizedBox(height: 6),
          BeeSegmented<int?>(
            key: const Key('gen-options-max-tokens'),
            value: _options.maxOutputTokens,
            onChanged: _busy
                ? null
                : (v) {
                    if (v == _options.maxOutputTokens) return;
                    _update(
                      v == null
                          ? _options.copyWith(clearMaxOutputTokens: true)
                          : _options.copyWith(maxOutputTokens: v),
                    );
                  },
            items: [
              for (final limit in AgentGenerationOptions.allowedTokenLimits)
                BeeSegment(limit, _formatTokenLimit(l, limit)),
            ],
          ),
          const SizedBox(height: 14),
          BeeSectionLabel(l.aiGenTimeoutTitle),
          const SizedBox(height: 6),
          BeeSegmented<int?>(
            key: const Key('gen-options-timeout'),
            value: _options.responseTimeoutSeconds,
            onChanged: _busy
                ? null
                : (v) {
                    if (v == _options.responseTimeoutSeconds) return;
                    _update(
                      v == null
                          ? _options.copyWith(clearResponseTimeoutSeconds: true)
                          : _options.copyWith(responseTimeoutSeconds: v),
                    );
                  },
            items: [
              for (final timeout in AgentGenerationOptions.allowedTimeouts)
                BeeSegment(timeout, _formatTimeout(l, timeout)),
            ],
          ),
          const SizedBox(height: 14),
          _InlineNote(icon: 'Info', text: l.aiGenTimeoutNote),
          const SizedBox(height: 16),
          BeeButton(
            label: l.commonFinish,
            onPressed: _busy ? null : () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
