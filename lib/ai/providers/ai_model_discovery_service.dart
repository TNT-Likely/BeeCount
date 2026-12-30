import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/system/logger_service.dart';
import 'ai_domestic_compliance.dart';
import 'ai_provider_config.dart';
import 'ai_provider_templates.dart';

/// Typed failure categories for remote model catalog discovery.
enum AIModelDiscoveryErrorKind {
  none,
  invalidAuth,
  quotaExceeded,
  networkError,
  listUnsupported,
  providerUnavailable,
  unknown,
}

/// Result of reading cached models or fetching a remote provider catalog.
class AIModelDiscoveryResult {
  const AIModelDiscoveryResult({
    required this.models,
    required this.fromCache,
    this.updatedAt,
    this.errorKind = AIModelDiscoveryErrorKind.none,
    this.errorDetail,
  });

  final List<AIModelEntry> models;
  final bool fromCache;
  final DateTime? updatedAt;
  final AIModelDiscoveryErrorKind errorKind;
  final String? errorDetail;

  bool get hasError => errorKind != AIModelDiscoveryErrorKind.none;
  bool get isSuccess => errorKind == AIModelDiscoveryErrorKind.none;
}

/// Device-local speed and capability diagnostic snapshot for a single
/// `(providerId, modelId)` pair, scoped to the provider's credential hash.
///
/// Never synced or exported.
class AIModelDiagnosticRecord {
  const AIModelDiagnosticRecord({
    required this.providerId,
    required this.modelId,
    required this.credentialHash,
    required this.testedAt,
    this.connectLatencyMs,
    this.firstTokenLatencyMs,
    this.toolRoundtripLatencyMs,
    this.totalLatencyMs,
    this.textPassed,
    this.streamingPassed,
    this.toolsPassed,
    this.thinkingPassed,
    this.visionPassed,
    this.speechPassed,
    this.errorKind = AIModelDiscoveryErrorKind.none,
  });

  final String providerId;
  final String modelId;
  final String credentialHash;
  final DateTime testedAt;
  final int? connectLatencyMs;
  final int? firstTokenLatencyMs;
  final int? toolRoundtripLatencyMs;
  final int? totalLatencyMs;
  final bool? textPassed;
  final bool? streamingPassed;
  final bool? toolsPassed;
  final bool? thinkingPassed;
  final bool? visionPassed;
  final bool? speechPassed;
  final AIModelDiscoveryErrorKind errorKind;

  factory AIModelDiagnosticRecord.fromJson(Map<String, dynamic> json) {
    final rawError = json['errorKind'] as String?;
    final errorKind = AIModelDiscoveryErrorKind.values.firstWhere(
      (e) => e.name == rawError,
      orElse: () => AIModelDiscoveryErrorKind.none,
    );
    return AIModelDiagnosticRecord(
      providerId: json['providerId'] as String? ?? '',
      modelId: json['modelId'] as String? ?? '',
      credentialHash: json['credentialHash'] as String? ?? '',
      testedAt: DateTime.tryParse(json['testedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      connectLatencyMs: (json['connectLatencyMs'] as num?)?.toInt(),
      firstTokenLatencyMs: (json['firstTokenLatencyMs'] as num?)?.toInt(),
      toolRoundtripLatencyMs: (json['toolRoundtripLatencyMs'] as num?)?.toInt(),
      totalLatencyMs: (json['totalLatencyMs'] as num?)?.toInt(),
      textPassed: json['textPassed'] as bool?,
      streamingPassed: json['streamingPassed'] as bool?,
      toolsPassed: json['toolsPassed'] as bool?,
      thinkingPassed: json['thinkingPassed'] as bool?,
      visionPassed: json['visionPassed'] as bool?,
      speechPassed: json['speechPassed'] as bool?,
      errorKind: errorKind,
    );
  }

  Map<String, dynamic> toJson() => {
        'providerId': providerId,
        'modelId': modelId,
        'credentialHash': credentialHash,
        'testedAt': testedAt.toIso8601String(),
        if (connectLatencyMs != null) 'connectLatencyMs': connectLatencyMs,
        if (firstTokenLatencyMs != null)
          'firstTokenLatencyMs': firstTokenLatencyMs,
        if (toolRoundtripLatencyMs != null)
          'toolRoundtripLatencyMs': toolRoundtripLatencyMs,
        if (totalLatencyMs != null) 'totalLatencyMs': totalLatencyMs,
        if (textPassed != null) 'textPassed': textPassed,
        if (streamingPassed != null) 'streamingPassed': streamingPassed,
        if (toolsPassed != null) 'toolsPassed': toolsPassed,
        if (thinkingPassed != null) 'thinkingPassed': thinkingPassed,
        if (visionPassed != null) 'visionPassed': visionPassed,
        if (speechPassed != null) 'speechPassed': speechPassed,
        'errorKind': errorKind.name,
      };
}

class _CachedCatalogEntry {
  const _CachedCatalogEntry({
    required this.providerId,
    required this.credentialHash,
    required this.updatedAt,
    required this.models,
  });

  final String providerId;
  final String credentialHash;
  final DateTime updatedAt;
  final List<AIModelEntry> models;

  factory _CachedCatalogEntry.fromJson(Map<String, dynamic> json) {
    final rawModels = (json['models'] as List?) ?? const <dynamic>[];
    final models = rawModels
        .whereType<Map>()
        .map((m) => AIModelEntry.fromJson(Map<String, dynamic>.from(m)))
        .where((m) => m.id.isNotEmpty)
        .toList(growable: false);
    return _CachedCatalogEntry(
      providerId: json['providerId'] as String? ?? '',
      credentialHash: json['credentialHash'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      models: models,
    );
  }

  Map<String, dynamic> toJson() => {
        'providerId': providerId,
        'credentialHash': credentialHash,
        'updatedAt': updatedAt.toIso8601String(),
        'models': models.map((m) => m.toJson()).toList(),
      };
}

/// Local-first cache-backed model catalog discovery and diagnostic cache.
///
/// All caches live strictly on-device in [SharedPreferences] and are NEVER
/// synced to the server or included in configuration exports.
class AIModelDiscoveryService {
  const AIModelDiscoveryService();

  static const String _tag = 'AIModelDiscovery';

  /// Device-local catalog cache key (NEVER synced).
  static const String catalogCachePrefsKey = 'ai_model_catalog_cache_v1';

  /// Device-local per-(providerId, modelId) speed/diagnostic cache key
  /// (NEVER synced).
  static const String diagnosticsCachePrefsKey =
      'ai_model_diagnostics_cache_v1';

  /// Hard upper bound on paginated `/models` requests per refresh.
  static const int maxDiscoveryPages = 5;

  static final RegExp _visionModelPattern = RegExp(
    r'(^|[-_/.])(vl|vision|4v|4\.5v|4\.6v|ocr|omni)([-_/.]|$)|-vl|vl-|vision',
    caseSensitive: false,
  );

  static final RegExp _speechModelPattern = RegExp(
    r'(^|[-_/.])(asr|stt|sensevoice|paraformer|cosyvoice|voice|whisper)([-_/.]|$)|sensevoice|paraformer|whisper',
    caseSensitive: false,
  );

  static const Set<String> _unavailableStatuses = <String>{
    'offline',
    'deprecated',
    'unavailable',
    'disabled',
    'deleted',
    'retired',
    'sunset',
  };

  /// Normalizes a provider base URL by trimming whitespace and trailing slashes.
  static String normalizeBaseUrl(String baseUrl) {
    return baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
  }

  /// Computes a SHA-256 digest for `(baseUrl, apiKey)` so cached entries are
  /// bound to the exact endpoint + credential without ever persisting raw keys.
  static String computeCredentialHash(String baseUrl, String apiKey) {
    final normalized = normalizeBaseUrl(baseUrl);
    return sha256.convert(utf8.encode('$normalized\n$apiKey')).toString();
  }

  /// Convenience wrapper computing the credential hash for [config].
  static String credentialHashFor(AIServiceProviderConfig config) =>
      computeCredentialHash(config.baseUrl, config.apiKey);

  /// Fast local cache lookup for [config].
  ///
  /// - Returns `null` when no cache exists or when [config] is unavailable.
  /// - Automatically invalidates stored catalog and diagnostic cache entries
  ///   when the provider's `credentialHash` changed.
  /// - Filters every entry through [AiDomesticCompliance.isModelAllowed] before
  ///   returning.
  Future<AIModelDiscoveryResult?> readCached(
    AIServiceProviderConfig config,
  ) async {
    if (config.isLegacyUnavailable) return null;
    if (config.isOnDevice) {
      return AIModelDiscoveryResult(
        models: config.effectiveModels,
        fromCache: true,
        updatedAt: DateTime.now(),
      );
    }

    final store = await _readCatalogStore();
    final raw = store[config.id];
    if (raw is! Map) return null;

    final entry = _CachedCatalogEntry.fromJson(Map<String, dynamic>.from(raw));
    final expectedHash = credentialHashFor(config);
    if (entry.credentialHash != expectedHash) {
      await clearCacheForProvider(config.id);
      return null;
    }

    final filtered = entry.models
        .where((m) => AiDomesticCompliance.isModelAllowed(
              m.id,
              displayName: m.displayName,
            ))
        .toList(growable: false);

    return AIModelDiscoveryResult(
      models: filtered,
      fromCache: true,
      updatedAt: entry.updatedAt,
    );
  }

  /// Fetches available models from `{baseUrl}/models` using a fresh per-request
  /// [Dio] (or [dioOverride] for tests) with explicit timeouts.
  ///
  /// - Refuses to send any network request for [config.isLegacyUnavailable].
  /// - Filters every discovered model through
  ///   [AiDomesticCompliance.isModelAllowed] BEFORE caching or returning.
  /// - On ANY error, preserves and returns existing cached models (when
  ///   `credentialHash` matches) alongside the typed [AIModelDiscoveryErrorKind].
  Future<AIModelDiscoveryResult> fetchModels(
    AIServiceProviderConfig config, {
    Dio? dioOverride,
    Duration timeout = const Duration(seconds: 15),
    CancelToken? cancelToken,
  }) async {
    if (config.isLegacyUnavailable) {
      return const AIModelDiscoveryResult(
        models: <AIModelEntry>[],
        fromCache: false,
        errorKind: AIModelDiscoveryErrorKind.providerUnavailable,
      );
    }

    if (config.isOnDevice) {
      return AIModelDiscoveryResult(
        models: config.effectiveModels,
        fromCache: true,
        updatedAt: DateTime.now(),
      );
    }

    final cached = await readCached(config);
    final normalizedBaseUrl = normalizeBaseUrl(config.baseUrl);
    if (normalizedBaseUrl.isEmpty) {
      return _errorResult(
        cached: cached,
        errorKind: AIModelDiscoveryErrorKind.networkError,
        errorDetail: 'missing_base_url',
      );
    }

    if (AiDomesticCompliance.isDisallowedEndpoint(normalizedBaseUrl)) {
      return const AIModelDiscoveryResult(
        models: <AIModelEntry>[],
        fromCache: false,
        errorKind: AIModelDiscoveryErrorKind.providerUnavailable,
      );
    }

    final endpoint = '$normalizedBaseUrl/models';
    final headers = <String, dynamic>{
      'Accept': 'application/json',
      if (config.apiKey.trim().isNotEmpty)
        'Authorization': 'Bearer ${config.apiKey.trim()}',
    };

    final ownsDio = dioOverride == null;
    final dio = dioOverride ??
        Dio(
          BaseOptions(
            connectTimeout: timeout,
            receiveTimeout: timeout,
            sendTimeout: timeout,
            headers: headers,
          ),
        );

    final requestOptions = Options(
      headers: headers,
      sendTimeout: timeout,
      receiveTimeout: timeout,
    );

    try {
      final discoveredById = <String, AIModelEntry>{};
      final seenCursors = <String>{};
      Map<String, dynamic>? queryParams;

      for (var page = 0; page < maxDiscoveryPages; page++) {
        final response = await dio.get<dynamic>(
          endpoint,
          queryParameters: queryParams,
          options: requestOptions,
          cancelToken: cancelToken,
        );

        final statusCode = response.statusCode ?? 200;
        if (statusCode < 200 || statusCode >= 300) {
          return _errorResult(
            cached: cached,
            errorKind: _mapStatusCode(statusCode),
            errorDetail: 'HTTP $statusCode',
          );
        }

        final parsedPage = _parsePage(response.data, config);
        if (parsedPage == null) {
          return _errorResult(
            cached: cached,
            errorKind: AIModelDiscoveryErrorKind.listUnsupported,
            errorDetail: 'unsupported_payload',
          );
        }

        for (final entry in parsedPage.models) {
          discoveredById.putIfAbsent(entry.id, () => entry);
        }

        final nextQuery = parsedPage.nextQuery;
        if (nextQuery == null || nextQuery.isEmpty) {
          break;
        }
        final cursorSignature = jsonEncode(nextQuery);
        if (!seenCursors.add(cursorSignature)) {
          break;
        }
        queryParams = nextQuery;
      }

      // Final compliance gate before persisting to cache or returning.
      final filtered = discoveredById.values
          .where((m) => AiDomesticCompliance.isModelAllowed(
                m.id,
                displayName: m.displayName,
              ))
          .toList(growable: false);

      final now = DateTime.now();
      await _writeCatalogEntry(
        _CachedCatalogEntry(
          providerId: config.id,
          credentialHash: credentialHashFor(config),
          updatedAt: now,
          models: filtered,
        ),
      );

      return AIModelDiscoveryResult(
        models: filtered,
        fromCache: false,
        updatedAt: now,
      );
    } on DioException catch (error) {
      final mapped = _mapDioException(error);
      logger.warning(_tag, '检索模型失败 (${config.id}): ${mapped.kind.name}');
      return _errorResult(
        cached: cached,
        errorKind: mapped.kind,
        errorDetail: mapped.detail,
      );
    } on SocketException {
      return _errorResult(
        cached: cached,
        errorKind: AIModelDiscoveryErrorKind.networkError,
        errorDetail: 'socket_error',
      );
    } on TimeoutException {
      return _errorResult(
        cached: cached,
        errorKind: AIModelDiscoveryErrorKind.networkError,
        errorDetail: 'timeout',
      );
    } on FormatException {
      return _errorResult(
        cached: cached,
        errorKind: AIModelDiscoveryErrorKind.listUnsupported,
        errorDetail: 'invalid_json',
      );
    } catch (error, stackTrace) {
      logger.warning(_tag, '检索模型异常 (${config.id}): $error', stackTrace);
      return _errorResult(
        cached: cached,
        errorKind: AIModelDiscoveryErrorKind.unknown,
        errorDetail: 'unexpected_error',
      );
    } finally {
      if (ownsDio) {
        dio.close();
      }
    }
  }

  /// Reads the cached diagnostic / speed result for `(config, modelId)`.
  /// Returns `null` if missing or if the provider's credential hash changed.
  Future<AIModelDiagnosticRecord?> readDiagnostic(
    AIServiceProviderConfig config,
    String modelId,
  ) async {
    final trimmedModel = modelId.trim();
    if (trimmedModel.isEmpty || config.isLegacyUnavailable) return null;
    final all = await readDiagnosticsForProvider(config);
    return all[trimmedModel];
  }

  /// Reads all cached diagnostic records for [config] matching its current
  /// credential hash. Stale records for a previous credential hash are dropped.
  Future<Map<String, AIModelDiagnosticRecord>> readDiagnosticsForProvider(
    AIServiceProviderConfig config,
  ) async {
    if (config.isLegacyUnavailable) {
      return const <String, AIModelDiagnosticRecord>{};
    }
    final store = await _readDiagnosticsStore();
    final rawProvider = store[config.id];
    if (rawProvider is! Map) {
      return const <String, AIModelDiagnosticRecord>{};
    }

    final expectedHash = credentialHashFor(config);
    final result = <String, AIModelDiagnosticRecord>{};
    var hasStale = false;
    for (final entry in rawProvider.entries) {
      if (entry.value is! Map) continue;
      final record = AIModelDiagnosticRecord.fromJson(
        Map<String, dynamic>.from(entry.value as Map),
      );
      if (record.credentialHash != expectedHash) {
        hasStale = true;
        continue;
      }
      if (!AiDomesticCompliance.isModelAllowed(record.modelId)) {
        hasStale = true;
        continue;
      }
      if (record.modelId.isNotEmpty) {
        result[record.modelId] = record;
      }
    }

    if (hasStale && result.isEmpty) {
      await _clearDiagnosticsForProvider(config.id);
    }
    return result;
  }

  /// Persists a device-local diagnostic / speed record for `(config, record)`.
  Future<void> saveDiagnostic(
    AIServiceProviderConfig config,
    AIModelDiagnosticRecord record,
  ) async {
    if (config.isLegacyUnavailable) return;
    if (!AiDomesticCompliance.isModelAllowed(record.modelId)) return;

    final store = await _readDiagnosticsStore();
    final providerMap = store[config.id] is Map
        ? Map<String, dynamic>.from(store[config.id] as Map)
        : <String, dynamic>{};

    final normalized = AIModelDiagnosticRecord(
      providerId: config.id,
      modelId: record.modelId.trim(),
      credentialHash: credentialHashFor(config),
      testedAt: record.testedAt,
      connectLatencyMs: record.connectLatencyMs,
      firstTokenLatencyMs: record.firstTokenLatencyMs,
      toolRoundtripLatencyMs: record.toolRoundtripLatencyMs,
      totalLatencyMs: record.totalLatencyMs,
      textPassed: record.textPassed,
      streamingPassed: record.streamingPassed,
      toolsPassed: record.toolsPassed,
      thinkingPassed: record.thinkingPassed,
      visionPassed: record.visionPassed,
      speechPassed: record.speechPassed,
      errorKind: record.errorKind,
    );

    providerMap[normalized.modelId] = normalized.toJson();
    store[config.id] = providerMap;
    await _writeDiagnosticsStore(store);
  }

  /// Clears cached catalog entries and diagnostic records for [providerId].
  Future<void> clearProviderCache(String providerId) =>
      clearCacheForProvider(providerId);

  /// Static helper to invalidate both model discovery cache and speed /
  /// diagnostic cache for [providerId].
  static Future<void> clearCacheForProvider(String providerId) async {
    final trimmed = providerId.trim();
    if (trimmed.isEmpty) return;

    final catalog = await _readCatalogStore();
    if (catalog.remove(trimmed) != null) {
      await _writeCatalogStore(catalog);
    }

    await _clearDiagnosticsForProvider(trimmed);
  }

  /// Clears all device-local discovery and diagnostic caches.
  static Future<void> clearAllCaches() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(catalogCachePrefsKey);
    await prefs.remove(diagnosticsCachePrefsKey);
  }

  // ============================================================
  // Internal parsing & storage helpers
  // ============================================================

  static AIModelDiscoveryResult _errorResult({
    required AIModelDiscoveryResult? cached,
    required AIModelDiscoveryErrorKind errorKind,
    String? errorDetail,
  }) {
    return AIModelDiscoveryResult(
      models: cached?.models ?? const <AIModelEntry>[],
      fromCache: cached != null,
      updatedAt: cached?.updatedAt,
      errorKind: errorKind,
      errorDetail: errorDetail,
    );
  }

  static _ParsedCatalogPage? _parsePage(
    dynamic rawData,
    AIServiceProviderConfig config,
  ) {
    dynamic payload = rawData;
    if (payload is String) {
      final trimmed = payload.trim();
      if (trimmed.isEmpty) return null;
      payload = jsonDecode(trimmed);
    }

    List<dynamic>? rawList;
    Map<String, dynamic>? rootMap;
    if (payload is List) {
      rawList = payload;
    } else if (payload is Map) {
      rootMap = Map<String, dynamic>.from(payload);
      if (rootMap['data'] is List) {
        rawList = rootMap['data'] as List;
      } else if (rootMap['models'] is List) {
        rawList = rootMap['models'] as List;
      } else if (rootMap['output'] is Map &&
          (rootMap['output'] as Map)['models'] is List) {
        rawList = (rootMap['output'] as Map)['models'] as List;
      } else if (rootMap['result'] is List) {
        rawList = rootMap['result'] as List;
      }
    }

    if (rawList == null) return null;

    final models = <AIModelEntry>[];
    String? lastRawId;

    for (final item in rawList) {
      if (item is String) {
        final id = item.trim();
        if (id.isEmpty) continue;
        lastRawId = id;
        if (!AiDomesticCompliance.isModelAllowed(id)) continue;
        models.add(_buildEntry(config: config, id: id, displayName: id));
        continue;
      }
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);

      final id = _firstNonEmptyString([
        map['id'],
        map['model'],
        map['model_id'],
        map['name'],
      ]);
      if (id == null) continue;
      lastRawId = id;

      if (_isMarkedUnavailable(map)) continue;

      final displayName = _firstNonEmptyString([
            map['display_name'],
            map['displayName'],
            map['name'],
            map['title'],
          ]) ??
          id;

      // Filter disallowed brands/models BEFORE creating or caching entries.
      if (!AiDomesticCompliance.isModelAllowed(id, displayName: displayName)) {
        continue;
      }

      models.add(_buildEntry(
        config: config,
        id: id,
        displayName: displayName,
        metadata: map,
      ));
    }

    final nextQuery = _extractNextPageQuery(rootMap, lastRawId);
    return _ParsedCatalogPage(models: models, nextQuery: nextQuery);
  }

  static bool _isMarkedUnavailable(Map<String, dynamic> map) {
    final status = (map['status'] ?? map['state'])?.toString().trim().toLowerCase();
    if (status != null && _unavailableStatuses.contains(status)) {
      return true;
    }
    if (map['deprecated'] == true ||
        map['is_deprecated'] == true ||
        map['available'] == false ||
        map['enabled'] == false) {
      return true;
    }
    return false;
  }

  static AIModelEntry _buildEntry({
    required AIServiceProviderConfig config,
    required String id,
    required String displayName,
    Map<String, dynamic> metadata = const <String, dynamic>{},
  }) {
    final capabilities = <AIModelCapability>{};
    final lowerId = id.toLowerCase();
    final lowerName = displayName.toLowerCase();

    // 1. Check explicit provider metadata capability hints (DeepSeek / Bailian /
    //    Qianfan / OpenAI-compatible extensions).
    final rawCaps = metadata['capabilities'];
    var explicitTextHint = false;
    var explicitVisionHint = false;
    var explicitSpeechHint = false;
    var explicitToolsHint = false;
    bool? explicitThinkingHint;
    var explicitThinkingFixed = false;

    void inspectToken(String token) {
      final t = token.trim().toLowerCase();
      if (t.isEmpty) return;
      if (t == 'text' || t == 'chat' || t == 'completion') {
        explicitTextHint = true;
      } else if (t.contains('vision') ||
          t == 'image' ||
          t == 'image_input' ||
          t == 'multimodal') {
        explicitVisionHint = true;
      } else if (t.contains('speech') ||
          t.contains('audio') ||
          t == 'asr' ||
          t == 'stt' ||
          t == 'transcription') {
        explicitSpeechHint = true;
      } else if (t.contains('tool') ||
          t.contains('function') ||
          t == 'chattools') {
        explicitToolsHint = true;
      } else if (t.contains('think') || t.contains('reason')) {
        explicitThinkingHint = true;
      }
    }

    if (rawCaps is List) {
      for (final cap in rawCaps) {
        if (cap is String) inspectToken(cap);
      }
    } else if (rawCaps is Map) {
      for (final entry in rawCaps.entries) {
        final key = entry.key.toString().toLowerCase();
        final val = entry.value;
        if (val == true) {
          inspectToken(key);
        } else if (val == false &&
            (key.contains('think') || key.contains('reason'))) {
          explicitThinkingHint = false;
        }
      }
    }

    final rawModalities =
        metadata['modalities'] ?? metadata['input_modalities'];
    if (rawModalities is List) {
      for (final mod in rawModalities) {
        if (mod is String) inspectToken(mod);
      }
    }

    final rawType =
        (metadata['type'] ?? metadata['sub_type'])?.toString().toLowerCase();
    if (rawType != null && rawType.isNotEmpty) {
      inspectToken(rawType);
    }

    // Check thinking metadata hints.
    final rawThinking = metadata['thinking'] ??
        metadata['support_thinking'] ??
        metadata['supports_thinking'] ??
        metadata['reasoning'];
    if (rawThinking is bool) {
      explicitThinkingHint = rawThinking;
    } else if (rawThinking is String) {
      final t = rawThinking.trim().toLowerCase();
      if (t == 'fixed' || t == 'always' || t == 'required' || t == 'fixedon') {
        explicitThinkingHint = true;
        explicitThinkingFixed = true;
      } else if (t == 'enabled' ||
          t == 'optional' ||
          t == 'toggle' ||
          t == 'supported' ||
          t == 'true') {
        explicitThinkingHint = true;
      } else if (t == 'disabled' || t == 'unsupported' || t == 'false') {
        explicitThinkingHint = false;
      }
    } else if (rawThinking is Map) {
      final supported = rawThinking['supported'];
      final mode =
          (rawThinking['mode'] ?? rawThinking['type'])?.toString().toLowerCase();
      if (mode == 'fixed' || mode == 'always' || mode == 'required') {
        explicitThinkingHint = true;
        explicitThinkingFixed = true;
      } else if (supported == true ||
          mode == 'toggle' ||
          mode == 'optional' ||
          mode == 'enabled') {
        explicitThinkingHint = true;
      } else if (supported == false || mode == 'unsupported') {
        explicitThinkingHint = false;
      }
    }

    // 2. Apply conservative modal heuristics.
    final isVision = explicitVisionHint ||
        _visionModelPattern.hasMatch(lowerId) ||
        _visionModelPattern.hasMatch(lowerName);
    final isSpeech = explicitSpeechHint ||
        _speechModelPattern.hasMatch(lowerId) ||
        _speechModelPattern.hasMatch(lowerName);

    if (isVision) {
      capabilities.add(AIModelCapability.vision);
    }
    if (isSpeech) {
      capabilities.add(AIModelCapability.speech);
    }
    if (explicitToolsHint) {
      capabilities.add(AIModelCapability.chatTools);
      capabilities.add(AIModelCapability.text);
    }
    if (explicitTextHint || (!isVision && !isSpeech)) {
      capabilities.add(AIModelCapability.text);
    }

    // 3. Resolve conservative thinkingControl using templates + metadata hints.
    final inferred = AIProviderTemplates.inferThinkingControl(config, id);
    AIModelThinkingControl thinkingControl = inferred.control;
    final supportedEfforts = inferred.efforts;

    if (explicitThinkingFixed) {
      thinkingControl = AIModelThinkingControl.fixedOn;
    } else if (explicitThinkingHint == true &&
        thinkingControl == AIModelThinkingControl.unsupported) {
      thinkingControl = AIModelThinkingControl.toggle;
    } else if (explicitThinkingHint == false) {
      thinkingControl = AIModelThinkingControl.unsupported;
    }

    if (thinkingControl == AIModelThinkingControl.toggle ||
        thinkingControl == AIModelThinkingControl.effortLevels ||
        thinkingControl == AIModelThinkingControl.fixedOn) {
      capabilities.add(AIModelCapability.thinking);
    }

    return AIModelEntry(
      id: id,
      displayName: displayName,
      capabilities: capabilities,
      thinkingControl: thinkingControl,
      supportedEfforts: supportedEfforts,
      verified: false,
    );
  }

  static Map<String, dynamic>? _extractNextPageQuery(
    Map<String, dynamic>? rootMap,
    String? lastRawId,
  ) {
    if (rootMap == null) return null;
    final outputMap = rootMap['output'] is Map
        ? Map<String, dynamic>.from(rootMap['output'] as Map)
        : null;

    final nextPageToken = _firstNonEmptyString([
      rootMap['next_page_token'],
      rootMap['nextPageToken'],
      outputMap?['next_page_token'],
      outputMap?['nextPageToken'],
    ]);
    if (nextPageToken != null) {
      return <String, dynamic>{'page_token': nextPageToken};
    }

    final hasMore = rootMap['has_more'] == true ||
        rootMap['hasMore'] == true ||
        outputMap?['has_more'] == true ||
        outputMap?['hasMore'] == true;
    if (!hasMore) return null;

    final nextCursor = _firstNonEmptyString([
      rootMap['next_cursor'],
      rootMap['cursor'],
      outputMap?['next_cursor'],
    ]);
    if (nextCursor != null) {
      return <String, dynamic>{'cursor': nextCursor};
    }

    final lastId = _firstNonEmptyString([
      rootMap['last_id'],
      rootMap['lastId'],
      lastRawId,
    ]);
    if (lastId != null) {
      return <String, dynamic>{'after': lastId};
    }

    return null;
  }

  static String? _firstNonEmptyString(List<dynamic> candidates) {
    for (final value in candidates) {
      if (value is String) {
        final trimmed = value.trim();
        if (trimmed.isNotEmpty) return trimmed;
      }
    }
    return null;
  }

  static AIModelDiscoveryErrorKind _mapStatusCode(int statusCode) {
    return switch (statusCode) {
      401 || 403 => AIModelDiscoveryErrorKind.invalidAuth,
      402 || 429 => AIModelDiscoveryErrorKind.quotaExceeded,
      404 || 405 || 501 => AIModelDiscoveryErrorKind.listUnsupported,
      502 || 503 || 504 => AIModelDiscoveryErrorKind.networkError,
      _ => AIModelDiscoveryErrorKind.unknown,
    };
  }

  static ({AIModelDiscoveryErrorKind kind, String detail}) _mapDioException(
    DioException error,
  ) {
    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      return (kind: _mapStatusCode(statusCode), detail: 'HTTP $statusCode');
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return (kind: AIModelDiscoveryErrorKind.networkError, detail: 'timeout');
      case DioExceptionType.connectionError:
        return (
          kind: AIModelDiscoveryErrorKind.networkError,
          detail: 'connection_error',
        );
      case DioExceptionType.badCertificate:
        return (
          kind: AIModelDiscoveryErrorKind.networkError,
          detail: 'certificate_error',
        );
      case DioExceptionType.cancel:
        return (kind: AIModelDiscoveryErrorKind.unknown, detail: 'cancelled');
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final underlying = error.error;
        if (underlying is SocketException ||
            underlying is TimeoutException ||
            underlying is HandshakeException) {
          return (
            kind: AIModelDiscoveryErrorKind.networkError,
            detail: 'network_error',
          );
        }
        return (kind: AIModelDiscoveryErrorKind.unknown, detail: 'unknown');
    }
  }

  static Future<Map<String, dynamic>> _readCatalogStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(catalogCachePrefsKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static Future<void> _writeCatalogStore(Map<String, dynamic> store) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(catalogCachePrefsKey, jsonEncode(store));
  }

  static Future<void> _writeCatalogEntry(_CachedCatalogEntry entry) async {
    final store = await _readCatalogStore();
    store[entry.providerId] = entry.toJson();
    await _writeCatalogStore(store);
  }

  static Future<Map<String, dynamic>> _readDiagnosticsStore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(diagnosticsCachePrefsKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return <String, dynamic>{};
  }

  static Future<void> _writeDiagnosticsStore(Map<String, dynamic> store) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(diagnosticsCachePrefsKey, jsonEncode(store));
  }

  static Future<void> _clearDiagnosticsForProvider(String providerId) async {
    final store = await _readDiagnosticsStore();
    if (store.remove(providerId) != null) {
      await _writeDiagnosticsStore(store);
    }
  }
}

class _ParsedCatalogPage {
  const _ParsedCatalogPage({
    required this.models,
    this.nextQuery,
  });

  final List<AIModelEntry> models;
  final Map<String, dynamic>? nextQuery;
}
