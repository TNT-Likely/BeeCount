import 'dart:convert';

import 'package:agentcore/agentcore.dart';
import 'package:flutter/material.dart';

import '../../../../ai/providers/ai_domestic_compliance.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_factory.dart';
import '../../../../ai/providers/ai_provider_manager.dart';
import '../../../../ai/providers/ai_provider_templates.dart';
import '../../../../l10n/app_localizations.dart';

enum TestStatus { idle, testing, success, failed }

enum ProviderTestCapability { text, vision, speech }

typedef AIProviderReachabilityTester = Future<
    ({bool ok, AIErrorCategory? errorCategory, String? message})> Function(
  AIServiceProviderConfig config, {
  String? localeCode,
});

/// App-only request seam: presentation packages do not load credentials or create clients.
abstract class AIProviderConnectionTester {
  Future<(bool, String?)> test(
      AIServiceProviderConfig config, ProviderTestCapability capability,
      {void Function(AgentModelCapabilities)? onCapabilities});
}

class ProductionAIProviderConnectionTester
    implements AIProviderConnectionTester {
  const ProductionAIProviderConnectionTester();
  @override
  Future<(bool, String?)> test(
          AIServiceProviderConfig config, ProviderTestCapability capability,
          {void Function(AgentModelCapabilities)? onCapabilities}) =>
      switch (capability) {
        ProviderTestCapability.text => AIProviderFactory.validateTextCapability(
            config,
            onCapabilities: onCapabilities),
        ProviderTestCapability.vision =>
          AIProviderFactory.validateVisionCapability(config),
        ProviderTestCapability.speech =>
          AIProviderFactory.validateSpeechCapability(config),
      };
}

class AIProviderEditorController extends ChangeNotifier {
  AIProviderEditorController({
    required this.l,
    this.original,
    this.template,
    this.tester = const ProductionAIProviderConnectionTester(),
    this.reachabilityTester,
    this.onCapabilities,
    this.onInvalidateCapabilities,
  }) {
    final initTemplate = original == null ? template : null;
    name = TextEditingController(
      text: original?.name ??
          (initTemplate != null && !initTemplate.isCustom
              ? initTemplate.name
              : ''),
    );
    key = TextEditingController(text: original?.apiKey ?? '');
    url = TextEditingController(
      text: original?.baseUrl ?? initTemplate?.baseUrl ?? '',
    );
    text = TextEditingController(
      text: original?.textModel ?? initTemplate?.defaultTextModel ?? '',
    );
    vision = TextEditingController(
      text: original?.visionModel ?? initTemplate?.defaultVisionModel ?? '',
    );
    speech = TextEditingController(
      text: original?.audioModel ?? initTemplate?.defaultAudioModel ?? '',
    );

    _seedInitialSavedModels(initTemplate);
    _syncPrimaryFieldsFromSavedModels();

    _lastUrl = url.text;
    _lastKey = key.text;
    _lastText = text.text.trim();
    _lastVision = vision.text.trim();
    _lastSpeech = speech.text.trim();

    name.addListener(_changed);
    key.addListener(_onCredentialsChanged);
    url.addListener(_onCredentialsChanged);
    text.addListener(_onTextModelChanged);
    vision.addListener(_onVisionModelChanged);
    speech.addListener(_onSpeechModelChanged);
  }

  final AppLocalizations l;
  final AIServiceProviderConfig? original;
  final AIProviderTemplate? template;
  final AIProviderConnectionTester tester;
  final AIProviderReachabilityTester? reachabilityTester;
  final Future<void> Function(AIServiceProviderConfig, AgentModelCapabilities)?
      onCapabilities;
  final Future<void> Function(AIServiceProviderConfig)?
      onInvalidateCapabilities;

  late final TextEditingController name, key, url, text, vision, speech;
  List<TextEditingController> get fields =>
      [name, key, url, text, vision, speech];

  final statuses = {
    for (final c in ProviderTestCapability.values) c: TestStatus.idle
  };
  final Map<ProviderTestCapability, String?> details = {};

  TestStatus connectionStatus = TestStatus.idle;
  String? connectionMessage;

  final List<AIModelEntry> _savedModels = <AIModelEntry>[];
  List<AIModelEntry> get savedModels => List<AIModelEntry>.unmodifiable(_savedModels);

  AIServiceProviderConfig? lastSavedProvider;

  bool saving = false, obscure = true, _disposed = false, _syncingFields = false;
  late String _lastUrl, _lastKey, _lastText, _lastVision, _lastSpeech;

  bool get builtIn => original?.isBuiltIn ?? false;

  AIProviderTemplate? get resolvedTemplate =>
      template ??
      (original != null ? AIProviderTemplates.resolveForConfig(original!) : null);

  static String _normalizeUrlForLock(String raw) =>
      raw.trim().replaceFirst(RegExp(r'/+$'), '').toLowerCase();

  /// Whether Base URL should be locked read-only to the official template
  /// endpoint. Built-in and non-custom preset templates lock Base URL; custom
  /// providers and legacy configs already using a customized non-official URL
  /// remain editable.
  bool get baseUrlLocked {
    if (builtIn) return true;
    final tpl = resolvedTemplate;
    if (tpl == null || tpl.isCustom || tpl.baseUrl.trim().isEmpty) {
      return false;
    }
    if (original == null) return true;
    final existing = _normalizeUrlForLock(original!.baseUrl);
    final official = _normalizeUrlForLock(tpl.baseUrl);
    return existing.isEmpty || existing == official;
  }

  String get _effectiveBaseUrl {
    if (builtIn) return original!.baseUrl;
    if (baseUrlLocked) {
      final official = resolvedTemplate?.baseUrl.trim() ?? '';
      if (official.isNotEmpty) return official;
    }
    return url.text.trim();
  }

  AIProviderProtocol get protocol =>
      original?.protocol ??
      template?.protocol ??
      AIProviderProtocol.standardChat;

  String? get templateId => original?.templateId ?? template?.id;

  bool get busy =>
      connectionStatus == TestStatus.testing ||
      statuses.values.contains(TestStatus.testing);

  AIServiceProviderConfig get draft => AIServiceProviderConfig(
        id: original?.id ?? 'test',
        name: builtIn ? original!.name : name.text.trim(),
        isBuiltIn: builtIn,
        apiKey: key.text.trim(),
        baseUrl: _effectiveBaseUrl,
        textModel: text.text.trim(),
        visionModel: vision.text.trim(),
        audioModel: speech.text.trim(),
        templateId: templateId,
        protocol: protocol,
        savedModels: List<AIModelEntry>.of(_savedModels),
        createdAt: original?.createdAt ?? DateTime.now(),
      );

  void _seedInitialSavedModels(AIProviderTemplate? initTemplate) {
    final suggestedById = <String, AIModelEntry>{
      for (final m in resolvedTemplate?.suggestedModels ?? const <AIModelEntry>[])
        m.id: m,
    };

    if (original != null) {
      for (final entry in original!.effectiveModels) {
        final suggested = suggestedById[entry.id];
        if (suggested != null && !entry.verified) {
          _savedModels.add(entry.copyWith(
            displayName: entry.displayName == entry.id
                ? suggested.displayName
                : entry.displayName,
            capabilities: {...suggested.capabilities, ...entry.capabilities},
            thinkingControl:
                entry.thinkingControl == AIModelThinkingControl.unknown
                    ? suggested.thinkingControl
                    : entry.thinkingControl,
            supportedEfforts: entry.supportedEfforts.isEmpty
                ? suggested.supportedEfforts
                : entry.supportedEfforts,
          ));
        } else {
          _savedModels.add(entry);
        }
      }
      return;
    }

    if (initTemplate == null || initTemplate.isCustom) return;

    void addDefault(String modelId, Set<AIModelCapability> fallbackCaps) {
      final trimmed = modelId.trim();
      if (trimmed.isEmpty) return;
      final existingIndex = _savedModels.indexWhere((m) => m.id == trimmed);
      if (existingIndex >= 0) {
        final existing = _savedModels[existingIndex];
        _savedModels[existingIndex] = existing.copyWith(
          capabilities: {...existing.capabilities, ...fallbackCaps},
        );
        return;
      }
      final suggested = suggestedById[trimmed];
      _savedModels.add(
        suggested ??
            AIModelEntry(
              id: trimmed,
              displayName: trimmed,
              capabilities: fallbackCaps,
            ),
      );
    }

    addDefault(
      initTemplate.defaultTextModel,
      const {AIModelCapability.text, AIModelCapability.chatTools},
    );
    addDefault(
      initTemplate.defaultVisionModel,
      const {AIModelCapability.vision},
    );
    addDefault(
      initTemplate.defaultAudioModel,
      const {AIModelCapability.speech},
    );
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void _onCredentialsChanged() {
    final urlChanged = url.text != _lastUrl;
    final keyChanged = key.text != _lastKey;
    _lastUrl = url.text;
    _lastKey = key.text;
    if ((urlChanged || keyChanged) && connectionStatus != TestStatus.idle) {
      connectionStatus = TestStatus.idle;
      connectionMessage = null;
    }
    _changed();
  }

  void _onTextModelChanged() {
    if (_syncingFields) return;
    final current = text.text.trim();
    if (current != _lastText) {
      _syncManualModelEdit(
        previousId: _lastText,
        nextId: current,
        capability: AIModelCapability.text,
      );
      _lastText = current;
    }
    _changed();
  }

  void _onVisionModelChanged() {
    if (_syncingFields) return;
    final current = vision.text.trim();
    if (current != _lastVision) {
      _syncManualModelEdit(
        previousId: _lastVision,
        nextId: current,
        capability: AIModelCapability.vision,
      );
      _lastVision = current;
    }
    _changed();
  }

  void _onSpeechModelChanged() {
    if (_syncingFields) return;
    final current = speech.text.trim();
    if (current != _lastSpeech) {
      _syncManualModelEdit(
        previousId: _lastSpeech,
        nextId: current,
        capability: AIModelCapability.speech,
      );
      _lastSpeech = current;
    }
    _changed();
  }

  void _syncManualModelEdit({
    required String previousId,
    required String nextId,
    required AIModelCapability capability,
  }) {
    if (previousId.isNotEmpty) {
      final usedByOtherField = (capability != AIModelCapability.text &&
              text.text.trim() == previousId) ||
          (capability != AIModelCapability.vision &&
              vision.text.trim() == previousId) ||
          (capability != AIModelCapability.speech &&
              speech.text.trim() == previousId);
      final idx = _savedModels.indexWhere((m) => m.id == previousId);
      if (idx >= 0 && !usedByOtherField) {
        final existing = _savedModels[idx];
        final remaining = Set<AIModelCapability>.of(existing.capabilities)
          ..remove(capability);
        if (capability == AIModelCapability.text) {
          remaining.remove(AIModelCapability.chatTools);
          remaining.remove(AIModelCapability.thinking);
        }
        if (remaining.isEmpty) {
          _savedModels.removeAt(idx);
        } else {
          _savedModels[idx] = existing.copyWith(capabilities: remaining);
        }
      }
    }

    if (nextId.isEmpty) return;

    final existingIdx = _savedModels.indexWhere((m) => m.id == nextId);
    if (existingIdx >= 0) {
      final existing = _savedModels[existingIdx];
      _savedModels[existingIdx] = existing.copyWith(
        capabilities: {...existing.capabilities, capability},
      );
      return;
    }

    AIModelEntry? suggested;
    for (final item
        in resolvedTemplate?.suggestedModels ?? const <AIModelEntry>[]) {
      if (item.id == nextId) {
        suggested = item;
        break;
      }
    }

    _savedModels.add(
      suggested ??
          AIModelEntry(
            id: nextId,
            displayName: nextId,
            capabilities: {capability},
            thinkingControl: AIModelThinkingControl.unknown,
            verified: false,
          ),
    );
  }

  /// Replaces the saved model list (e.g. after returning from model discovery)
  /// and keeps legacy `text` / `vision` / `speech` fields cleanly in sync.
  void setSavedModels(List<AIModelEntry> models) {
    final seen = <String>{};
    final deduped = <AIModelEntry>[];
    for (final model in models) {
      final trimmed = model.id.trim();
      if (trimmed.isEmpty || !seen.add(trimmed)) continue;
      deduped.add(model.id == trimmed ? model : model.copyWith(id: trimmed));
    }

    _savedModels
      ..clear()
      ..addAll(deduped);

    _syncPrimaryFieldsFromSavedModels();
    _changed();
  }

  /// Adds a manually entered model entry (or merges capabilities if its ID
  /// already exists) and silently updates derived legacy primary model fields.
  void addManualModel(AIModelEntry entry) {
    final trimmed = entry.id.trim();
    if (trimmed.isEmpty) return;
    final normalized = entry.id == trimmed
        ? entry
        : entry.copyWith(
            id: trimmed,
            displayName:
                entry.displayName == entry.id ? trimmed : entry.displayName,
          );
    final idx = _savedModels.indexWhere((m) => m.id == trimmed);
    if (idx >= 0) {
      final existing = _savedModels[idx];
      _savedModels[idx] = existing.copyWith(
        capabilities: {...existing.capabilities, ...normalized.capabilities},
        thinkingControl:
            existing.thinkingControl == AIModelThinkingControl.unknown
                ? normalized.thinkingControl
                : existing.thinkingControl,
      );
    } else {
      _savedModels.add(normalized);
    }
    _syncPrimaryFieldsFromSavedModels();
    _changed();
  }

  /// Removes a saved model by [modelId] and silently updates derived legacy
  /// primary model fields.
  bool removeSavedModel(String modelId) {
    final trimmed = modelId.trim();
    if (trimmed.isEmpty) return false;
    final before = _savedModels.length;
    _savedModels.removeWhere((m) => m.id == trimmed);
    if (_savedModels.length == before) return false;
    _syncPrimaryFieldsFromSavedModels();
    _changed();
    return true;
  }

  /// Updates an existing model entry in-place (e.g. after a diagnostic probe)
  /// or appends it if missing.
  void updateSavedModel(AIModelEntry updated) {
    final idx = _savedModels.indexWhere((m) => m.id == updated.id);
    if (idx >= 0) {
      _savedModels[idx] = updated;
    } else {
      _savedModels.add(updated);
    }
    _syncPrimaryFieldsFromSavedModels();
    _changed();
  }

  void _syncPrimaryFieldsFromSavedModels() {
    String pickPrimary(
      String current,
      bool Function(AIModelEntry) predicate,
    ) {
      final trimmed = current.trim();
      if (trimmed.isNotEmpty &&
          _savedModels.any((m) => m.id == trimmed && predicate(m))) {
        return trimmed;
      }
      for (final m in _savedModels) {
        if (predicate(m)) return m.id;
      }
      return '';
    }

    final nextText = pickPrimary(text.text, (m) => m.supportsText);
    final nextVision = pickPrimary(vision.text, (m) => m.supportsVision);
    final nextSpeech = pickPrimary(speech.text, (m) => m.supportsSpeech);

    _syncingFields = true;
    try {
      if (text.text != nextText) text.text = nextText;
      if (vision.text != nextVision) vision.text = nextVision;
      if (speech.text != nextSpeech) speech.text = nextSpeech;
      _lastText = nextText;
      _lastVision = nextVision;
      _lastSpeech = nextSpeech;
    } finally {
      _syncingFields = false;
    }
  }

  void toggleObscure() {
    obscure = !obscure;
    _changed();
  }

  bool canTest(ProviderTestCapability c) =>
      key.text.trim().isNotEmpty &&
      switch (c) {
        ProviderTestCapability.text => text.text.trim().isNotEmpty,
        ProviderTestCapability.vision => vision.text.trim().isNotEmpty,
        ProviderTestCapability.speech => speech.text.trim().isNotEmpty,
      };

  /// Tests endpoint reachability and authentication without probing individual
  /// models.
  Future<(bool ok, String message)> testConnection() async {
    if (key.text.trim().isEmpty) {
      return (false, l.aiProviderNoApiKey);
    }
    if (!builtIn && url.text.trim().isEmpty) {
      return (false, l.aiProviderBaseUrlRequired);
    }

    connectionStatus = TestStatus.testing;
    connectionMessage = null;
    _changed();

    try {
      final config = draft;
      final probe = reachabilityTester ??
          (AIServiceProviderConfig cfg, {String? localeCode}) =>
              AIProviderFactory.testProviderConnection(
                cfg,
                localeCode: localeCode,
              );
      final result = await probe(config, localeCode: l.localeName);
      final message = result.ok
          ? l.aiProviderConnectSuccess
          : (result.message ?? l.aiProviderConnectFailed);
      if (!_disposed) {
        connectionStatus = result.ok ? TestStatus.success : TestStatus.failed;
        connectionMessage = message;
        _changed();
      }
      return (result.ok, message);
    } catch (e) {
      final message = AIProviderFactory.userFacingError(
        e,
        localeCode: l.localeName,
      );
      if (!_disposed) {
        connectionStatus = TestStatus.failed;
        connectionMessage = message;
        _changed();
      }
      return (false, message);
    }
  }

  Future<String?> test(ProviderTestCapability capability) async {
    if (key.text.isEmpty) return l.aiProviderNoApiKey;
    statuses[capability] = TestStatus.testing;
    details[capability] = null;
    _changed();
    try {
      final config = draft;
      AgentModelCapabilities? detected;
      final result = await tester.test(config, capability,
          onCapabilities: (v) => detected = v);
      if (!_disposed && detected != null && onCapabilities != null) {
        await onCapabilities!(config, detected!);
      }
      if (!_disposed) {
        statuses[capability] =
            result.$1 ? TestStatus.success : TestStatus.failed;
        details[capability] = result.$2;
        _changed();
      }
    } catch (e) {
      if (!_disposed) {
        statuses[capability] = TestStatus.failed;
        details[capability] = AIProviderFactory.userFacingError(
          e,
          localeCode: l.localeName,
        );
        _changed();
      }
    }
    return null;
  }

  Future<void> testAll() async {
    await Future.wait([for (final c in ProviderTestCapability.values) test(c)]);
  }

  Future<(bool, String?)> save() async {
    _syncPrimaryFieldsFromSavedModels();
    final trimmedName = builtIn ? original!.name : name.text.trim();
    final trimmedUrl = _effectiveBaseUrl;
    final trimmedKey = key.text.trim();
    final trimmedText = text.text.trim();
    final trimmedVision = vision.text.trim();
    final trimmedSpeech = speech.text.trim();

    if (!builtIn && trimmedName.isEmpty) {
      return (false, l.aiProviderNameRequired);
    }
    if (!builtIn && trimmedUrl.isEmpty) {
      return (false, l.aiProviderBaseUrlRequired);
    }

    if (AiDomesticCompliance.isProviderUnavailable(
      id: original?.id ?? 'custom_draft',
      name: trimmedName,
      baseUrl: trimmedUrl,
      textModel: trimmedText,
      visionModel: trimmedVision,
      audioModel: trimmedSpeech,
      savedModelIds: _savedModels.map((m) => m.id),
      savedModelDisplayNames: _savedModels.map((m) => m.displayName),
    )) {
      return (
        false,
        AIProviderFactory.localizedErrorMessage(
          AIErrorCategory.providerUnavailable,
          localeCode: l.localeName,
        ),
      );
    }

    if (saving || busy) return (false, null);
    saving = true;
    _changed();
    try {
      final savedList = List<AIModelEntry>.of(_savedModels);
      if (original != null) {
        final updated = original!.copyWith(
          name: builtIn ? null : trimmedName,
          apiKey: trimmedKey,
          baseUrl: builtIn ? null : trimmedUrl,
          textModel: trimmedText,
          visionModel: trimmedVision,
          audioModel: trimmedSpeech,
          templateId: templateId,
          protocol: protocol,
          savedModels: savedList,
        );

        final changed = original!.baseUrl.trim() != updated.baseUrl.trim() ||
            original!.apiKey != updated.apiKey ||
            original!.textModel != updated.textModel ||
            original!.visionModel != updated.visionModel ||
            original!.audioModel != updated.audioModel ||
            jsonEncode(original!.savedModels.map((m) => m.toJson()).toList()) !=
                jsonEncode(updated.savedModels.map((m) => m.toJson()).toList());

        await AIProviderManager.updateProvider(updated);
        if (changed && onInvalidateCapabilities != null) {
          await onInvalidateCapabilities!(original!);
          await onInvalidateCapabilities!(updated);
        }
        lastSavedProvider = updated;
      } else {
        final created = await AIProviderManager.addProvider(
          name: trimmedName,
          apiKey: trimmedKey,
          baseUrl: trimmedUrl,
          textModel: trimmedText,
          visionModel: trimmedVision,
          audioModel: trimmedSpeech,
          templateId: templateId,
          protocol: protocol,
          savedModels: savedList,
        );
        lastSavedProvider = created;
      }
      return (true, null);
    } catch (e) {
      return (false, AIProviderFactory.userFacingError(e, localeCode: l.localeName));
    } finally {
      saving = false;
      _changed();
    }
  }

  String modelHint(ProviderTestCapability c) => switch (c) {
        ProviderTestCapability.text => l.aiProviderTextModelHint,
        ProviderTestCapability.vision => l.aiProviderVisionModelHint,
        ProviderTestCapability.speech => l.aiProviderSpeechModelHint,
      };

  @override
  void dispose() {
    _disposed = true;
    name.removeListener(_changed);
    key.removeListener(_onCredentialsChanged);
    url.removeListener(_onCredentialsChanged);
    text.removeListener(_onTextModelChanged);
    vision.removeListener(_onVisionModelChanged);
    speech.removeListener(_onSpeechModelChanged);
    for (final c in fields) {
      c.dispose();
    }
    super.dispose();
  }
}
