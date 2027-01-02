import 'dart:async';

import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/providers/ai_domestic_compliance.dart';
import '../../../ai/providers/ai_model_discovery_service.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_factory.dart';
import '../../../ai/providers/ai_provider_manager.dart';
import '../../../ai/providers/ai_provider_templates.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/ai_config_providers.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';

enum _ModelFilter { all, tools, thinking, vision, speech }

/// Opens the bottom sheet for manually adding a model or endpoint ID with
/// selectable modality chips and domestic compliance validation.
Future<AIModelEntry?> showManualAddModelSheet(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showBeeSheet<AIModelEntry>(
    context,
    title: l.aiModelManualAddTitle,
    child: const _ManualAddModelSheetBody(),
  );
}

/// Cache-first model discovery and multi-select page for a single provider.
///
/// Immediately renders device-local cached models and already-selected models
/// without blocking on network I/O, supports manual refresh with a 15s timeout,
/// preserves selections on errors, and allows adding custom/endpoint model IDs.
class AIModelDiscoveryPage extends ConsumerStatefulWidget {
  const AIModelDiscoveryPage({
    super.key,
    required this.config,
    required this.initialSelected,
    this.template,
    this.autoRefresh = true,
  });

  final AIServiceProviderConfig config;
  final List<AIModelEntry> initialSelected;
  final AIProviderTemplate? template;
  final bool autoRefresh;

  @override
  ConsumerState<AIModelDiscoveryPage> createState() =>
      _AIModelDiscoveryPageState();
}

class _AIModelDiscoveryPageState extends ConsumerState<AIModelDiscoveryPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<AIModelEntry> _selected = <AIModelEntry>[];
  final List<AIModelEntry> _discovered = <AIModelEntry>[];
  final List<AIModelEntry> _manualAdded = <AIModelEntry>[];

  _ModelFilter _filter = _ModelFilter.all;
  String _query = '';
  bool _fetching = false;
  bool _fresh = false;
  DateTime? _updatedAt;
  AIModelDiscoveryErrorKind _errorKind = AIModelDiscoveryErrorKind.none;
  CancelToken? _cancelToken;

  AIProviderTemplate? get _resolvedTemplate =>
      widget.template ?? AIProviderTemplates.resolveForConfig(widget.config);

  @override
  void initState() {
    super.initState();
    for (final entry in widget.initialSelected) {
      if (entry.id.trim().isEmpty) continue;
      if (!AiDomesticCompliance.isModelAllowed(
        entry.id,
        displayName: entry.displayName,
      )) {
        continue;
      }
      if (!_selected.any((m) => m.id == entry.id)) {
        _selected.add(entry);
      }
    }

    _searchController.addListener(() {
      final next = _searchController.text;
      if (next != _query && mounted) {
        setState(() => _query = next);
      }
    });

    unawaited(_loadCacheThenMaybeRefresh());
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCacheThenMaybeRefresh() async {
    final service = ref.read(aiModelDiscoveryServiceProvider);
    final cached = await service.readCached(widget.config);
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _discovered
          ..clear()
          ..addAll(cached.models);
        _updatedAt = cached.updatedAt;
      });
    }

    final shouldAutoFetch = widget.autoRefresh &&
        !widget.config.isOnDevice &&
        !widget.config.isLegacyUnavailable &&
        widget.config.apiKey.trim().isNotEmpty &&
        widget.config.baseUrl.trim().isNotEmpty &&
        _resolvedTemplate?.discoveryStyle !=
            AIModelDiscoveryStyle.endpointIdOrModels;
    if (shouldAutoFetch) {
      await _refreshModels();
    }
  }

  Future<void> _refreshModels() async {
    if (_fetching) return;
    _cancelToken?.cancel();
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    setState(() {
      _fetching = true;
      _errorKind = AIModelDiscoveryErrorKind.none;
    });

    final service = ref.read(aiModelDiscoveryServiceProvider);
    final result = await service.fetchModels(
      widget.config,
      timeout: const Duration(seconds: 15),
      cancelToken: cancelToken,
    );

    if (!mounted || cancelToken.isCancelled) return;
    setState(() {
      _fetching = false;
      if (result.isSuccess) {
        _discovered
          ..clear()
          ..addAll(result.models);
        _updatedAt = result.updatedAt ?? DateTime.now();
        _fresh = true;
        _errorKind = AIModelDiscoveryErrorKind.none;
      } else {
        // Preserve existing cached and selected models on failure.
        if (result.models.isNotEmpty) {
          _discovered
            ..clear()
            ..addAll(result.models);
        }
        if (result.updatedAt != null) {
          _updatedAt = result.updatedAt;
        }
        _fresh = false;
        _errorKind = result.errorKind;
      }
    });
  }

  List<AIModelEntry> _allModels() {
    final byId = <String, AIModelEntry>{};
    void addAll(Iterable<AIModelEntry> source) {
      for (final entry in source) {
        if (!AiDomesticCompliance.isModelAllowed(
          entry.id,
          displayName: entry.displayName,
        )) {
          continue;
        }
        byId.putIfAbsent(entry.id, () => entry);
      }
    }

    addAll(_discovered);
    addAll(_manualAdded);
    addAll(_selected);
    return byId.values.toList(growable: false);
  }

  bool _matchesFilter(AIModelEntry entry) => switch (_filter) {
        _ModelFilter.all => true,
        _ModelFilter.tools => entry.supportsChatTools,
        _ModelFilter.thinking => entry.supportsThinking,
        _ModelFilter.vision => entry.supportsVision,
        _ModelFilter.speech => entry.supportsSpeech,
      };

  List<AIModelEntry> _filteredModels() {
    final q = _query.trim().toLowerCase();
    return _allModels().where((entry) {
      if (!_matchesFilter(entry)) return false;
      if (q.isEmpty) return true;
      return entry.id.toLowerCase().contains(q) ||
          entry.displayName.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  bool _isSelected(AIModelEntry entry) =>
      _selected.any((item) => item.id == entry.id);

  AIServiceProviderConfig _draftConfigForSelected() {
    String pickPrimary(
      String current,
      bool Function(AIModelEntry) predicate,
    ) {
      final trimmed = current.trim();
      if (trimmed.isNotEmpty &&
          _selected.any((m) => m.id == trimmed && predicate(m))) {
        return trimmed;
      }
      for (final m in _selected) {
        if (predicate(m)) return m.id;
      }
      return '';
    }

    return widget.config.copyWith(
      savedModels: List<AIModelEntry>.of(_selected),
      textModel: pickPrimary(widget.config.textModel, (m) => m.supportsText),
      visionModel:
          pickPrimary(widget.config.visionModel, (m) => m.supportsVision),
      audioModel:
          pickPrimary(widget.config.audioModel, (m) => m.supportsSpeech),
    );
  }

  Future<void> _toggleModel(AIModelEntry entry) async {
    if (_isSelected(entry)) {
      if (widget.config.id.isNotEmpty && widget.config.id != 'test') {
        final usedScenes = await AIProviderManager.scenesUsingProvider(
          widget.config.id,
          modelId: entry.id,
          draftProvider: _draftConfigForSelected(),
          ignoreUnconfigured: true,
        );
        if (usedScenes.isNotEmpty && mounted) {
          await _showInUseDialog(usedScenes);
          return;
        }
      }
      if (!mounted) return;
      setState(() {
        _selected.removeWhere((item) => item.id == entry.id);
      });
    } else {
      setState(() {
        _selected.add(entry);
      });
    }
  }

  Future<void> _showInUseDialog(List<AICapabilityType> scenes) async {
    final l = AppLocalizations.of(context);
    await showBeeDialogRoute<void>(context,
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
                      for (final scene in scenes)
                        BeeLabel(label: _sceneName(l, scene), accent: true),
                    ],
                  ),
                ],
              ),
              actions: [
                BeeButton(
                    label: l.commonKnow, onPressed: () => Navigator.pop(ctx)),
              ],
            ));
  }

  String _sceneName(AppLocalizations l, AICapabilityType scene) =>
      switch (scene) {
        AICapabilityType.chat => l.aiSceneChat,
        AICapabilityType.text => l.aiSceneTextBookkeeping,
        AICapabilityType.vision => l.aiSceneImageBookkeeping,
        AICapabilityType.speech => l.aiSceneSpeechToText,
      };

  Future<void> _openManualAddSheet() async {
    final added = await showManualAddModelSheet(context);
    if (added == null || !mounted) return;

    setState(() {
      final existingInPool = _allModels().where((m) => m.id == added.id);
      final target = existingInPool.isNotEmpty
          ? existingInPool.first.copyWith(
              capabilities: {
                ...existingInPool.first.capabilities,
                ...added.capabilities,
              },
              thinkingControl: existingInPool.first.thinkingControl ==
                          AIModelThinkingControl.unknown ||
                      (added.capabilities
                              .contains(AIModelCapability.thinking) &&
                          existingInPool.first.thinkingControl ==
                              AIModelThinkingControl.unsupported)
                  ? added.thinkingControl
                  : existingInPool.first.thinkingControl,
            )
          : added;
      _manualAdded.removeWhere((m) => m.id == target.id);
      final discoveredIdx = _discovered.indexWhere((m) => m.id == target.id);
      if (discoveredIdx >= 0) {
        _discovered[discoveredIdx] = target;
      } else {
        _manualAdded.add(target);
      }
      final selectedIdx = _selected.indexWhere((m) => m.id == target.id);
      if (selectedIdx >= 0) {
        _selected[selectedIdx] = target;
      } else {
        _selected.add(target);
      }
      _filter = _ModelFilter.all;
      _searchController.text = target.id;
      _query = target.id;
    });
  }

  String _statusSubtitle(AppLocalizations l) {
    final providerLabel = widget.config.name.trim().isNotEmpty
        ? widget.config.name.trim()
        : (_resolvedTemplate?.name ?? l.aiProviderCustomName);

    String stateLabel;
    if (_fetching) {
      stateLabel = l.aiModelDiscoveryFetching;
    } else if (_errorKind != AIModelDiscoveryErrorKind.none &&
        _discovered.isNotEmpty) {
      stateLabel = l.aiModelDiscoveryCachedFallback;
    } else if (_fresh) {
      stateLabel = l.aiModelDiscoveryFresh;
    } else if (_updatedAt != null) {
      stateLabel = l.aiModelDiscoveryLastUpdated(_formatTime(_updatedAt!));
    } else if (_resolvedTemplate?.discoveryStyle ==
        AIModelDiscoveryStyle.endpointIdOrModels) {
      stateLabel = l.aiModelDiscoveryEndpointHint;
    } else {
      stateLabel = l.aiModelDiscoveryEntrySubtitle;
    }
    return '$providerLabel · $stateLabel';
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  AIErrorCategory _mapDiscoveryError(AIModelDiscoveryErrorKind kind) =>
      switch (kind) {
        AIModelDiscoveryErrorKind.invalidAuth => AIErrorCategory.authFailed,
        AIModelDiscoveryErrorKind.quotaExceeded =>
          AIErrorCategory.quotaExceeded,
        AIModelDiscoveryErrorKind.networkError => AIErrorCategory.networkError,
        AIModelDiscoveryErrorKind.listUnsupported =>
          AIErrorCategory.listUnsupported,
        AIModelDiscoveryErrorKind.providerUnavailable =>
          AIErrorCategory.providerUnavailable,
        AIModelDiscoveryErrorKind.none ||
        AIModelDiscoveryErrorKind.unknown =>
          AIErrorCategory.unknown,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = _filteredModels();
    final doneLabel = _selected.isEmpty
        ? l.aiModelDiscoveryDone
        : l.aiModelDiscoveryDoneCount(_selected.length);

    return V4PageScaffold(
      bottomNavigationBar: BeeActionBar(
        primaryLabel: doneLabel,
        onPrimary: () =>
            Navigator.pop(context, List<AIModelEntry>.of(_selected)),
      ),
      body: Column(
        children: [
          BeePageHeader(
            title: l.aiModelDiscoveryTitle,
            showBack: true,
            actions: [
              BeeIconButton(
                key: const ValueKey('ai-model-discovery-manual-add'),
                label: l.aiModelManualAddAction,
                icon: const BeeLineIcon('Plus'),
                onPressed: _openManualAddSheet,
              ),
            ],
          ),
          Expanded(
            child: BeePageBody(
              children: [
                BeeField(
                  key: const ValueKey('ai-model-discovery-search'),
                  label: l.aiModelDiscoverySearchHint,
                  showLabel: false,
                  controller: _searchController,
                  hint: l.aiModelDiscoverySearchHint,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: BeeLineIcon('Search', size: 17),
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : BeeIconButton(
                          label: l.commonClose,
                          icon: const BeeLineIcon('X', size: 16),
                          onPressed: _searchController.clear,
                        ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in _ModelFilter.values) ...[
                        if (filter != _ModelFilter.all)
                          const SizedBox(width: 8),
                        BeeChoiceChip(
                          key: ValueKey('ai-model-filter-${filter.name}'),
                          compact: true,
                          label: _filterLabel(l, filter),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _statusSubtitle(l),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    BeeButton(
                        key: const ValueKey('ai-model-discovery-refresh'),
                        label: l.aiModelDiscoveryRefresh,
                        kind: BeeButtonKind.quiet,
                        compact: true,
                        icon: _fetching
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: BeeSpinner(strokeWidth: 2),
                              )
                            : const BeeLineIcon('RefreshCw', size: 14),
                        onPressed: _fetching ? null : _refreshModels),
                  ],
                ),
                if (_errorKind != AIModelDiscoveryErrorKind.none)
                  BeeSurface(
                    padding: const EdgeInsets.all(12),
                    child: BeeStatus(
                      label: l.aiModelDiscoveryUnavailableNotice,
                      detail: AIProviderFactory.localizedErrorMessage(
                        _mapDiscoveryError(_errorKind),
                        localeCode: l.localeName,
                      ),
                      tone: BeeTone.warning,
                      icon: BeeLineIcon(
                        _errorKind == AIModelDiscoveryErrorKind.networkError
                            ? 'WifiOff'
                            : 'CircleAlert',
                        size: 18,
                        color: beeToneColor(context, BeeTone.warning),
                      ),
                    ),
                  ),
                if (items.isEmpty)
                  BeeSurface(
                    child: BeeEmptyState(
                      icon: const BeeLineIcon('SearchX', size: 30),
                      title: l.aiModelDiscoveryEmptyTitle,
                      action: BeeButton(
                          label: l.aiModelManualAddAction,
                          kind: BeeButtonKind.quiet,
                          compact: true,
                          onPressed: _openManualAddSheet),
                    ),
                  )
                else
                  BeeSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, indent: 12, endIndent: 12),
                          _buildModelRow(context, l, items[i]),
                        ],
                      ],
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child:
                          BeeLineIcon('Info', size: 15, color: theme.hintColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.aiModelDiscoveryNote,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _filterLabel(AppLocalizations l, _ModelFilter filter) =>
      switch (filter) {
        _ModelFilter.all => l.aiModelFilterAll,
        _ModelFilter.tools => l.aiModelFilterTools,
        _ModelFilter.thinking => l.aiModelFilterThinking,
        _ModelFilter.vision => l.aiModelFilterVision,
        _ModelFilter.speech => l.aiModelFilterSpeech,
      };

  Widget _buildModelRow(
    BuildContext context,
    AppLocalizations l,
    AIModelEntry entry,
  ) {
    final theme = Theme.of(context);
    final selected = _isSelected(entry);
    final tags = _buildCapabilityTags(l, entry);

    return Semantics(
      container: true,
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('ai-discovery-model-${entry.id}'),
        borderRadius: BorderRadius.circular(13),
        onTap: () => _toggleModel(entry),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.displayName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (entry.displayName != entry.id) ...[
                      const SizedBox(height: 2),
                      Text(
                        entry.id,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 6, children: tags),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              BeeLineIcon(
                selected ? 'CircleCheck' : 'Circle',
                size: 21,
                color: selected ? theme.colorScheme.primary : theme.hintColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCapabilityTags(AppLocalizations l, AIModelEntry entry) {
    final tags = <Widget>[];
    if (entry.supportsChatTools) {
      tags.add(BeeLabel(label: l.aiModelFilterTools, accent: true));
    } else if (entry.supportsText &&
        !entry.supportsVision &&
        !entry.supportsSpeech) {
      tags.add(BeeLabel(
        label: entry.verified ? l.aiModelTagChatOnly : l.aiModelTagPending,
      ));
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
    if (!entry.verified &&
        !entry.supportsChatTools &&
        (entry.supportsVision || entry.supportsSpeech)) {
      tags.add(BeeLabel(label: l.aiModelTagPending));
    }
    return tags;
  }
}

class _ManualAddModelSheetBody extends StatefulWidget {
  const _ManualAddModelSheetBody();

  @override
  State<_ManualAddModelSheetBody> createState() =>
      _ManualAddModelSheetBodyState();
}

class _ManualAddModelSheetBodyState extends State<_ManualAddModelSheetBody> {
  final TextEditingController _idController = TextEditingController();
  final Set<AIModelCapability> _capabilities = <AIModelCapability>{
    AIModelCapability.text,
  };
  String? _error;

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _toggleCapability(AIModelCapability cap) {
    setState(() {
      if (_capabilities.contains(cap)) {
        final remaining = Set<AIModelCapability>.of(_capabilities)..remove(cap);
        final hasPrimary = remaining.contains(AIModelCapability.text) ||
            remaining.contains(AIModelCapability.vision) ||
            remaining.contains(AIModelCapability.speech);
        if (!hasPrimary) return;
        _capabilities
          ..clear()
          ..addAll(remaining);
      } else {
        _capabilities.add(cap);
      }
    });
  }

  void _submit() {
    final l = AppLocalizations.of(context);
    final trimmed = _idController.text.trim();
    if (trimmed.isEmpty ||
        trimmed.length > 160 ||
        RegExp(r'\s').hasMatch(trimmed)) {
      setState(() => _error = l.aiModelManualInvalidId);
      return;
    }
    if (!AiDomesticCompliance.isModelAllowed(trimmed)) {
      setState(
        () => _error = AIProviderFactory.localizedErrorMessage(
          AIErrorCategory.providerUnavailable,
          localeCode: l.localeName,
        ),
      );
      return;
    }

    final caps = Set<AIModelCapability>.of(_capabilities);
    if (caps.isEmpty) {
      caps.add(AIModelCapability.text);
    }

    final thinkingControl = caps.contains(AIModelCapability.thinking)
        ? (AIProviderTemplates.isFixedOnThinkingModelId(trimmed)
            ? AIModelThinkingControl.fixedOn
            : AIModelThinkingControl.toggle)
        : AIModelThinkingControl.unknown;

    Navigator.pop(
      context,
      AIModelEntry(
        id: trimmed,
        displayName: trimmed,
        capabilities: caps,
        thinkingControl: thinkingControl,
        verified: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final options = <({AIModelCapability cap, String key, String label})>[
      (
        cap: AIModelCapability.text,
        key: 'ai-manual-model-cap-text',
        label: l.aiCapabilityText,
      ),
      (
        cap: AIModelCapability.vision,
        key: 'ai-manual-model-cap-vision',
        label: l.aiModelFilterVision,
      ),
      (
        cap: AIModelCapability.speech,
        key: 'ai-manual-model-cap-speech',
        label: l.aiModelFilterSpeech,
      ),
      (
        cap: AIModelCapability.thinking,
        key: 'ai-manual-model-cap-thinking',
        label: l.aiThinkingActiveLabel,
      ),
    ];

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BeeField(
            key: const ValueKey('ai-manual-model-id-field'),
            label: l.aiModelManualIdLabel,
            controller: _idController,
            hint: l.aiModelManualIdHint,
            error: _error,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 14),
          Text(
            l.aiModelManualTypeLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                BeeChoiceChip(
                  key: ValueKey(option.key),
                  compact: true,
                  label: option.label,
                  selected: _capabilities.contains(option.cap),
                  onSelected: (_) => _toggleCapability(option.cap),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BeeLineIcon('Info', size: 15, color: theme.hintColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.aiModelManualNote,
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
            key: const ValueKey('ai-manual-model-submit'),
            label: l.aiModelManualSubmit,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
