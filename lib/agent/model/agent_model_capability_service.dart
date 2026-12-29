import 'dart:convert';

import 'package:agentcore/agentcore.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/providers/ai_provider_config.dart';
import '../../ai/providers/ai_provider_factory.dart';
import '../../ai/providers/ai_provider_manager.dart';

typedef AgentProviderConfigLoader = Future<AIServiceProviderConfig?> Function();
typedef AgentProviderCapabilityProbe = Future<AgentModelCapabilities> Function(
  AIServiceProviderConfig config,
);

/// SharedPreferences adapter for agentcore's provider-neutral capability
/// cache. Only capability metadata is persisted; raw API keys are never
/// stored. The fingerprint contains only a SHA-256 digest so rotating a
/// credential invalidates stale capability results.
final class SharedPreferencesAgentModelCapabilityStore
    implements AgentModelCapabilityStore {
  SharedPreferencesAgentModelCapabilityStore({
    required Future<SharedPreferences> Function() getPreferences,
  }) : _getPreferences = getPreferences;

  static const _storageKey = 'agent_model_capabilities_v1';

  final Future<SharedPreferences> Function() _getPreferences;

  @override
  Future<AgentModelCapabilities?> read(String fingerprint) async {
    final preferences = await _getPreferences();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final all = jsonDecode(raw);
      if (all is! Map || all[fingerprint] is! Map) return null;
      return AgentModelCapabilities.fromJson(
        Map<String, Object?>.from(all[fingerprint] as Map),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(
    String fingerprint,
    AgentModelCapabilities capabilities,
  ) async {
    final preferences = await _getPreferences();
    final all = _readAllMap(preferences);
    all[fingerprint] = capabilities.toJson();
    await preferences.setString(_storageKey, jsonEncode(all));
  }

  Future<void> remove(String fingerprint) async {
    final preferences = await _getPreferences();
    final all = _readAllMap(preferences);
    if (all.remove(fingerprint) != null) {
      await preferences.setString(_storageKey, jsonEncode(all));
    }
  }

  Future<void> removeByBaseUrl(String baseUrl) async {
    final normalizedTarget = _normalizeUrl(baseUrl);
    if (normalizedTarget.isEmpty) return;
    final preferences = await _getPreferences();
    final all = _readAllMap(preferences);
    if (all.isEmpty) return;
    var removed = false;
    final keysToRemove = <String>[];
    for (final key in all.keys) {
      final decodedUrl = _extractBaseUrlFromFingerprint(key);
      if (decodedUrl != null && _normalizeUrl(decodedUrl) == normalizedTarget) {
        keysToRemove.add(key);
      }
    }
    for (final key in keysToRemove) {
      if (all.remove(key) != null) {
        removed = true;
      }
    }
    if (removed) {
      await preferences.setString(_storageKey, jsonEncode(all));
    }
  }

  Future<void> clearAll() async {
    final preferences = await _getPreferences();
    await preferences.remove(_storageKey);
  }

  static Map<String, Object?> _readAllMap(SharedPreferences preferences) {
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return <String, Object?>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, Object?>.from(decoded);
    } on Object {
      // Replace a corrupt cache. Capability probes contain no user data.
    }
    return <String, Object?>{};
  }

  static String _normalizeUrl(String url) {
    var trimmed = url.trim().toLowerCase();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  static String? _extractBaseUrlFromFingerprint(String fingerprint) {
    try {
      final decoded = utf8.decode(base64Url.decode(fingerprint));
      final lines = decoded.split('\n');
      if (lines.length >= 4) {
        // Current format: protocol \n baseUrl \n textModel \n digest
        return lines[1];
      }
      if (lines.length == 3) {
        // Legacy format: baseUrl \n textModel \n digest
        return lines[0];
      }
    } on Object {
      return null;
    }
    return null;
  }
}

/// Loads and probes the currently selected text model through the reusable
/// agentcore resolver.
final class AgentModelCapabilityService {
  AgentModelCapabilityService({
    required AgentModelCapabilityStore store,
    AgentProviderConfigLoader? loadConfig,
    AgentProviderCapabilityProbe? probe,
    Duration maximumAge = const Duration(days: 7),
  })  : _loadConfig = loadConfig ?? _loadCurrentConfig,
        _probe = probe ?? _probeConfig,
        _resolver = AgentModelCapabilityResolver(
          store: store,
          maximumAge: maximumAge,
        );

  final AgentProviderConfigLoader _loadConfig;
  final AgentProviderCapabilityProbe _probe;
  final AgentModelCapabilityResolver _resolver;

  Future<AgentModelCapabilities?> resolve({
    bool forceRefresh = false,
    AIServiceProviderConfig? configOverride,
  }) async {
    final config = configOverride ?? await _loadConfig();
    if (config == null || !config.supportsText) return null;
    if (config.isOnDevice) {
      return AIProviderFactory.probeAgentCapabilities(config);
    }
    if (!config.isValid) return null;
    return _resolver.resolve(
      fingerprint: fingerprint(config),
      forceRefresh: forceRefresh,
      probe: () => _probe(config),
    );
  }

  Future<void> cache(
    AIServiceProviderConfig config,
    AgentModelCapabilities capabilities,
  ) =>
      _resolver.store.write(fingerprint(config), capabilities);

  /// Clears cached capability results for a single provider/model/key tuple so
  /// edits to endpoint, API key, protocol, or model immediately force re-probing.
  Future<void> invalidate(AIServiceProviderConfig config) async {
    final currentFp = fingerprint(config);
    final store = _resolver.store;
    if (store is SharedPreferencesAgentModelCapabilityStore) {
      await store.remove(currentFp);
      await store.remove(_legacyFingerprint(config));
      return;
    }
    await store.write(
      currentFp,
      AgentModelCapabilities(
        nativeToolCalls: AgentCapabilitySupport.unknown,
        checkedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      ),
    );
  }

  /// Clears all cached capability entries matching [baseUrl] across models/keys.
  Future<void> invalidateAllForProvider(String baseUrl) async {
    final store = _resolver.store;
    if (store is SharedPreferencesAgentModelCapabilityStore) {
      await store.removeByBaseUrl(baseUrl);
    }
  }

  static String fingerprint(AIServiceProviderConfig config) {
    final credentialDigest = sha256.convert(utf8.encode(config.apiKey));
    return base64Url.encode(utf8.encode(
      '${config.protocol.name}\n${config.baseUrl}\n${config.textModel}\n$credentialDigest',
    ));
  }

  static String _legacyFingerprint(AIServiceProviderConfig config) {
    final credentialDigest = sha256.convert(utf8.encode(config.apiKey));
    return base64Url.encode(utf8.encode(
      '${config.baseUrl}\n${config.textModel}\n$credentialDigest',
    ));
  }

  static Future<AIServiceProviderConfig?> _loadCurrentConfig() =>
      AIProviderManager.getProviderForCapability(AICapabilityType.chat);

  static Future<AgentModelCapabilities> _probeConfig(
    AIServiceProviderConfig config,
  ) =>
      AIProviderFactory.probeAgentCapabilities(config);
}
