import 'dart:io' show Platform;

import 'package:flutter/foundation.dart'
    show ValueNotifier, VoidCallback, visibleForTesting;
import 'package:flutter/services.dart' show OptionalMethodChannel;
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/app_channel.dart';

/// Optional build-time flag forcing domestic-only mode across platforms.
const bool kDefinedAiDomesticOnly = bool.fromEnvironment(
  'AI_DOMESTIC_ONLY',
  defaultValue: false,
);

/// Backwards-compatible getter reflecting the active region compliance policy.
bool get kIsDomesticAiCatalog => AiDomesticCompliance.isDomesticOnly;

/// Centralized compliance checks and iOS App Store region policy for provider
/// templates, remote model catalogs, synced/imported legacy configurations, and
/// diagnostic text sanitization.
///
/// Region policy:
/// - Non-iOS platforms (Android apk/googleplay, desktop, unit tests) default to
///   global mode (`isDomesticOnly == false`), exposing both domestic and
///   international mainstream providers.
/// - iOS resolves Apple App Store storefront via StoreKit with Local-First
///   SharedPreferences caching (`ios_storefront_country_code_v1`):
///   - `CHN` / `CN` -> `true` (strictly hide and block foreign providers).
///   - Any other non-empty storefront code (e.g. `USA`, `HKG`, `TWN`, `JPN`) ->
///     `false`.
///   - Unresolved (`null`): conservative `true` when
///     `AppChannelConfig.resolve() == 'appstore'`, `false` for non-App Store
///     channels such as `ipa`.
class AiDomesticCompliance {
  AiDomesticCompliance._();

  static const String storefrontCachePrefsKey = 'ios_storefront_country_code_v1';
  static const String storefrontChannelName =
      'com.tntlikely.beecount/storefront';

  static const OptionalMethodChannel _storefrontChannel =
      OptionalMethodChannel(storefrontChannelName);

  static String? _storefrontCountryCode;
  static bool? _domesticOnlyOverride;

  /// Reactive tick incremented whenever [isDomesticOnly] changes at runtime
  /// (e.g., after async StoreKit storefront resolution on iOS cold start).
  static final ValueNotifier<int> policyVersion = ValueNotifier<int>(0);

  /// Optional callback invoked when [isDomesticOnly] transitions at runtime.
  static VoidCallback? onPolicyChanged;

  /// Currently cached/resolved iOS StoreKit storefront country code (uppercase
  /// ISO code such as `CHN`, `USA`, `HKG`, `TWN`), if known.
  static String? get storefrontCountryCode => _storefrontCountryCode;

  /// Whether the app is currently operating in Apple App Store CN domestic-only
  /// compliance mode.
  static bool get isDomesticOnly => evaluateDomesticOnly(
        domesticOnlyOverride: _domesticOnlyOverride,
        definedDomesticOnly: kDefinedAiDomesticOnly,
        storefrontCountryCode: _storefrontCountryCode,
      );

  /// Pure evaluation of the domestic-only policy for production and tests.
  @visibleForTesting
  static bool evaluateDomesticOnly({
    bool? domesticOnlyOverride,
    bool definedDomesticOnly = kDefinedAiDomesticOnly,
    bool? isIOS,
    String? storefrontCountryCode,
    String? appChannel,
  }) {
    if (domesticOnlyOverride != null) return domesticOnlyOverride;
    if (definedDomesticOnly) return true;

    final ios = isIOS ?? Platform.isIOS;
    if (!ios) return false;

    final normalizedCode = _normalizeCountryCode(storefrontCountryCode);
    if (normalizedCode != null) {
      return normalizedCode == 'CHN' || normalizedCode == 'CN';
    }

    final channel = (appChannel ?? AppChannelConfig.resolve(isIOS: true))
        .trim()
        .toLowerCase();
    return channel == 'appstore';
  }

  /// Initializes the iOS storefront region policy without blocking app startup:
  /// 1. Reads the locally cached storefront country code from SharedPreferences.
  /// 2. Queries StoreKit via [OptionalMethodChannel] to refresh the cache.
  /// 3. Increments [policyVersion] and triggers [onPolicyChanged] if the
  ///    effective [isDomesticOnly] value changed.
  static Future<void> initializeRegionPolicy({
    bool? isIOSOverride,
    String? appChannelOverride,
    Future<String?> Function()? fetchStorefrontCountryCode,
  }) async {
    final ios = isIOSOverride ?? Platform.isIOS;
    if (!ios) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = _normalizeCountryCode(
        prefs.getString(storefrontCachePrefsKey),
      );
      if (cached != null) {
        _updateStorefrontCountryCode(
          cached,
          isIOSOverride: ios,
          appChannelOverride: appChannelOverride,
        );
      }
    } catch (_) {
      // Preserve conservative default if local preferences cannot be read.
    }

    try {
      final liveRaw = fetchStorefrontCountryCode != null
          ? await fetchStorefrontCountryCode()
          : await _storefrontChannel
              .invokeMethod<String>('getCountryCode')
              .timeout(const Duration(seconds: 5));
      final live = _normalizeCountryCode(liveRaw);
      if (live != null) {
        _updateStorefrontCountryCode(
          live,
          isIOSOverride: ios,
          appChannelOverride: appChannelOverride,
        );
        try {
          final prefs = await SharedPreferences.getInstance();
          if (prefs.getString(storefrontCachePrefsKey) != live) {
            await prefs.setString(storefrontCachePrefsKey, live);
          }
        } catch (_) {
          // Non-fatal: in-memory state is already updated.
        }
      }
    } catch (_) {
      // StoreKit unavailable or timed out: retain cached value or conservative default.
    }
  }

  @visibleForTesting
  static void setDomesticOnlyOverride(bool? value) {
    if (_domesticOnlyOverride == value) return;
    final before = isDomesticOnly;
    _domesticOnlyOverride = value;
    if (before != isDomesticOnly) {
      _notifyPolicyChanged();
    }
  }

  @visibleForTesting
  static void setStorefrontCountryCodeForTesting(String? code) {
    _updateStorefrontCountryCode(code);
  }

  @visibleForTesting
  static void resetForTesting() {
    final before = isDomesticOnly;
    _domesticOnlyOverride = null;
    _storefrontCountryCode = null;
    onPolicyChanged = null;
    if (before != isDomesticOnly) {
      _notifyPolicyChanged();
    }
  }

  static String? _normalizeCountryCode(String? raw) {
    final trimmed = raw?.trim().toUpperCase();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  static bool _updateStorefrontCountryCode(
    String? code, {
    bool? isIOSOverride,
    String? appChannelOverride,
  }) {
    final normalized = _normalizeCountryCode(code);
    if (_storefrontCountryCode == normalized) return false;
    final before = evaluateDomesticOnly(
      domesticOnlyOverride: _domesticOnlyOverride,
      definedDomesticOnly: kDefinedAiDomesticOnly,
      isIOS: isIOSOverride,
      storefrontCountryCode: _storefrontCountryCode,
      appChannel: appChannelOverride,
    );
    _storefrontCountryCode = normalized;
    final after = evaluateDomesticOnly(
      domesticOnlyOverride: _domesticOnlyOverride,
      definedDomesticOnly: kDefinedAiDomesticOnly,
      isIOS: isIOSOverride,
      storefrontCountryCode: _storefrontCountryCode,
      appChannel: appChannelOverride,
    );
    if (before != after) {
      _notifyPolicyChanged();
    }
    return true;
  }

  static void _notifyPolicyChanged() {
    policyVersion.value++;
    try {
      onPolicyChanged?.call();
    } catch (_) {}
  }

  /// Excluded brand / product / sample model patterns for Apple App Store CN
  /// domestic-only mode (covers all international providers including Claude /
  /// Anthropic even though Anthropic is not a built-in template).
  static final RegExp _excludedBrandPattern = RegExp(
    r'open[\s_.\-]*ai|chat[\s_\-]?gpt|(?<![a-z0-9])gpt-(?:\d|oss\b)|whisper-1|openrouter|(?<![a-z])anthropic(?![a-z])|(?<![a-z])claude(?![a-z])|(?<![a-z])gemini(?![a-z])|(?<![a-z])grok(?![a-z])|(?<![a-z0-9])x[\s_.\-]?ai(?![a-z])|(?<![a-z])groq(?![a-z])',
    caseSensitive: false,
  );

  /// Excluded endpoint hosts for Apple App Store CN domestic-only mode.
  static final Set<String> _excludedHosts = <String>{
    'api.openai.com',
    'openai.com',
    'api.anthropic.com',
    'anthropic.com',
    'generativelanguage.googleapis.com',
    'openrouter.ai',
    'api.openrouter.ai',
    'api.x.ai',
    'x.ai',
    'api.groq.com',
    'groq.com',
  };

  /// Whether [text] contains any brand/model token disallowed in the current
  /// region policy.
  static bool containsDisallowedBrand(String text, {bool? domesticOverride}) {
    final domestic = domesticOverride ?? isDomesticOnly;
    if (!domestic) return false;
    if (text.trim().isEmpty) return false;
    return _excludedBrandPattern.hasMatch(text);
  }

  /// Whether a URL points to a disallowed endpoint host in the current
  /// region policy.
  static bool isDisallowedEndpoint(String baseUrl, {bool? domesticOverride}) {
    final domestic = domesticOverride ?? isDomesticOnly;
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
  /// caching, indexing, and selection in the current region policy.
  static bool isModelAllowed(
    String modelId, {
    String displayName = '',
    bool? domesticOverride,
  }) {
    final domestic = domesticOverride ?? isDomesticOnly;
    if (!domestic) return true;
    if (containsDisallowedBrand(modelId, domesticOverride: domestic)) {
      return false;
    }
    if (displayName.isNotEmpty &&
        containsDisallowedBrand(displayName, domesticOverride: domestic)) {
      return false;
    }
    return true;
  }

  /// Whether a provider configuration (built-in, imported, synced, or legacy) is
  /// unavailable in the current region policy.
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
    final domestic = domesticOverride ?? isDomesticOnly;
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

  /// Sanitizes diagnostic text in domestic-only mode by redacting disallowed
  /// international brand/model/endpoint tokens. Returns [text] untouched when
  /// [isDomesticOnly] is `false`.
  static String sanitizeDiagnosticText(
    String text, {
    bool? domesticOverride,
  }) {
    final domestic = domesticOverride ?? isDomesticOnly;
    if (!domestic || text.isEmpty) return text;
    var sanitized = text;
    for (final host in _excludedHosts) {
      sanitized = sanitized.replaceAll(
        RegExp(RegExp.escape(host), caseSensitive: false),
        '[redacted]',
      );
    }
    return sanitized.replaceAll(_excludedBrandPattern, '[redacted]');
  }
}
