/// Domestic edition catalog and brand compliance policy.
///
/// Distribution region is fixed at build time via `BEECOUNT_AI_CATALOG`
/// (default `'cn'`). Domestic release and store review builds share the exact
/// same catalog and neutral copy, independent of system locale, IP, or runtime
/// toggles.
const String kAiCatalogRegion = String.fromEnvironment(
  'BEECOUNT_AI_CATALOG',
  defaultValue: 'cn',
);

bool get kIsDomesticAiCatalog => kAiCatalogRegion.toLowerCase() == 'cn';

/// Centralized compliance checks for provider templates, remote model catalogs,
/// synced/imported legacy configurations, and error messages.
class AiDomesticCompliance {
  AiDomesticCompliance._();

  /// Excluded brand / product / sample model patterns for the domestic edition.
  static final RegExp _excludedBrandPattern = RegExp(
    r'open[\s_.\-]*ai|chat[\s_\-]?gpt|\bgpt-(?:\d|oss\b)|whisper-1|openrouter|\bgemini\b',
    caseSensitive: false,
  );

  /// Excluded endpoint hosts for the domestic edition.
  static final Set<String> _excludedHosts = <String>{
    'api.openai.com',
    'openai.com',
    'openrouter.ai',
    'api.openrouter.ai',
    'generativelanguage.googleapis.com',
  };

  /// Whether [text] contains any brand/model token disallowed in the current
  /// distribution catalog.
  static bool containsDisallowedBrand(String text, {bool? domesticOverride}) {
    final domestic = domesticOverride ?? kIsDomesticAiCatalog;
    if (!domestic) return false;
    if (text.trim().isEmpty) return false;
    return _excludedBrandPattern.hasMatch(text);
  }

  /// Whether a URL points to a disallowed endpoint host in the current
  /// distribution catalog.
  static bool isDisallowedEndpoint(String baseUrl, {bool? domesticOverride}) {
    final domestic = domesticOverride ?? kIsDomesticAiCatalog;
    if (!domestic) return false;
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) return false;
    if (_excludedBrandPattern.hasMatch(trimmed)) return true;
    final uri = Uri.tryParse(trimmed);
    final host = (uri?.host ?? '').toLowerCase();
    if (host.isEmpty) return false;
    for (final blocked in _excludedHosts) {
      if (host == blocked || host.endsWith('.$blocked')) {
        return true;
      }
    }
    return false;
  }

  /// Whether a model ID / display name should be excluded from discovery,
  /// caching, indexing, and selection in the current distribution catalog.
  static bool isModelAllowed(
    String modelId, {
    String displayName = '',
    bool? domesticOverride,
  }) {
    if (containsDisallowedBrand(modelId, domesticOverride: domesticOverride)) {
      return false;
    }
    if (displayName.isNotEmpty &&
        containsDisallowedBrand(displayName,
            domesticOverride: domesticOverride)) {
      return false;
    }
    return true;
  }

  /// Whether a provider configuration (built-in, imported, synced, or legacy) is
  /// unavailable in the current distribution edition.
  ///
  /// Unavailable configs MUST remain stored intact without sending requests or
  /// silently switching to another provider.
  static bool isProviderUnavailable({
    required String id,
    required String name,
    required String baseUrl,
    String textModel = '',
    String visionModel = '',
    String audioModel = '',
    Iterable<String> savedModelIds = const <String>[],
    Iterable<String> savedModelDisplayNames = const <String>[],
    bool? domesticOverride,
  }) {
    final domestic = domesticOverride ?? kIsDomesticAiCatalog;
    if (!domestic) return false;
    if (id == 'beecount_on_device') return false;
    if (containsDisallowedBrand(id, domesticOverride: domestic)) return true;
    if (containsDisallowedBrand(name, domesticOverride: domestic)) return true;
    if (isDisallowedEndpoint(baseUrl, domesticOverride: domestic)) return true;
    if (textModel.isNotEmpty &&
        !isModelAllowed(textModel, domesticOverride: domestic)) {
      return true;
    }
    if (visionModel.isNotEmpty &&
        !isModelAllowed(visionModel, domesticOverride: domestic)) {
      return true;
    }
    if (audioModel.isNotEmpty &&
        !isModelAllowed(audioModel, domesticOverride: domestic)) {
      return true;
    }
    for (final modelId in savedModelIds) {
      if (modelId.isNotEmpty &&
          !isModelAllowed(modelId, domesticOverride: domestic)) {
        return true;
      }
    }
    for (final displayName in savedModelDisplayNames) {
      if (displayName.isNotEmpty &&
          !isModelAllowed(displayName, domesticOverride: domestic)) {
        return true;
      }
    }
    return false;
  }
}
