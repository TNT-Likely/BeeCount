import 'package:shared_preferences/shared_preferences.dart';

enum ModelLoadState { unknown, loaded, unloaded }

/// Curated free/fast models known to work well for expense & receipt capture.
const Set<String> kRecommendedFreeModelIds = {
  'openrouter/free',
  'google/gemma-3-27b-it:free',
  'google/gemma-3-12b-it:free',
  'qwen/qwen2.5-vl-72b-instruct:free',
  'qwen/qwen3-235b-a22b:free',
  'meta-llama/llama-3.3-70b-instruct:free',
  'mistralai/mistral-small-3.1-24b-instruct:free',
  'nvidia/nemotron-nano-12b-v2-vl:free',
  'gemini-2.5-flash',
  'gemini-2.5-flash-lite',
  'gemini-2.0-flash',
};

/// Metadata for a model fetched from an OpenAI-compatible, OpenRouter, Gemini,
/// or LM Studio `/models` endpoint.
class RemoteModel {
  final String id;
  final String name;
  final String displayName;
  final String? vendor;
  final bool? isFree;
  final bool isRecommended;
  final List<String> inputModalities;
  final ModelLoadState loadState;
  final String? modelType;

  const RemoteModel({
    required this.id,
    required this.name,
    required this.displayName,
    this.vendor,
    required this.isFree,
    this.isRecommended = false,
    required this.inputModalities,
    this.loadState = ModelLoadState.unknown,
    this.modelType,
  });

  factory RemoteModel.fromJson(Map<String, dynamic> json) {
    var id = (json['id'] ?? '').toString().trim();
    if (id.startsWith('models/')) {
      id = id.substring('models/'.length);
    }

    final rawName = (json['name'] ?? '').toString().trim();
    final name = rawName.isEmpty ? id : rawName;

    final pricing = json['pricing'] is Map ? json['pricing'] as Map : null;
    final bool? isFree;
    if (id.endsWith(':free')) {
      isFree = true;
    } else if (pricing != null) {
      final promptPrice = pricing['prompt']?.toString();
      final completionPrice = pricing['completion']?.toString();
      isFree = promptPrice == '0' && completionPrice == '0';
    } else if (_isGeminiFreeTierId(id)) {
      isFree = true;
    } else {
      isFree = null;
    }

    final rawState = json['state']?.toString().toLowerCase();
    final loadState = switch (rawState) {
      'loaded' => ModelLoadState.loaded,
      'not-loaded' || 'unloaded' => ModelLoadState.unloaded,
      _ => ModelLoadState.unknown,
    };

    final modelType = json['type']?.toString().toLowerCase();
    final arch =
        json['architecture'] is Map ? json['architecture'] as Map : null;
    final rawMods = arch?['input_modalities'];
    var mods = rawMods is List
        ? rawMods.map((e) => e.toString().toLowerCase()).toList()
        : <String>[];

    if (mods.isEmpty && modelType != null) {
      if (modelType == 'vlm') {
        mods = ['text', 'image'];
      } else if (modelType == 'llm') {
        mods = ['text'];
      }
    }
    if (mods.isEmpty) {
      mods = inferInputModalities(id);
    }

    final vendor = _extractVendor(id, rawName);
    final displayName = normalizeDisplayName(id: id, rawName: rawName);
    final isRecommended = kRecommendedFreeModelIds.contains(id.toLowerCase());

    return RemoteModel(
      id: id,
      name: name,
      displayName: displayName,
      vendor: vendor,
      isFree: isFree,
      isRecommended: isRecommended,
      inputModalities: mods,
      loadState: loadState,
      modelType: modelType,
    );
  }

  static bool _isGeminiFreeTierId(String id) {
    final lower = id.toLowerCase();
    return lower.startsWith('gemini-2.0-flash') ||
        lower.startsWith('gemini-2.5-flash') ||
        lower.startsWith('gemini-3.5-flash');
  }

  static String? _extractVendor(String id, String rawName) {
    final slash = id.indexOf('/');
    if (slash > 0) {
      return id.substring(0, slash);
    }
    final colon = rawName.indexOf(':');
    if (colon > 0 && colon < 24) {
      return rawName.substring(0, colon).trim();
    }
    if (id.toLowerCase().startsWith('gemini-')) return 'Google';
    if (id.toLowerCase().startsWith('gpt-') ||
        RegExp(r'^o[1-9]\b').hasMatch(id.toLowerCase())) {
      return 'OpenAI';
    }
    if (id.toLowerCase().startsWith('claude-')) return 'Anthropic';
    return null;
  }

  /// Normalizes raw model IDs/names into clean human-readable labels while
  /// keeping [id] intact for API calls.
  static String normalizeDisplayName({
    required String id,
    String? rawName,
  }) {
    final candidate = (rawName ?? '').trim();
    if (candidate.isNotEmpty && candidate != id) {
      var cleaned = candidate
          .replaceAll(RegExp(r'\s*\(free\)\s*$', caseSensitive: false), '')
          .replaceAll(
              RegExp(r':(free|nitro|extended|thinking|beta)$',
                  caseSensitive: false),
              '')
          .trim();
      final colonIdx = cleaned.indexOf(': ');
      if (colonIdx > 0 && colonIdx < 24) {
        cleaned = cleaned.substring(colonIdx + 2).trim();
      }
      if (cleaned.isNotEmpty) return cleaned;
    }

    var slug = id.trim();
    final slash = slug.indexOf('/');
    if (slash >= 0 && slash < slug.length - 1) {
      slug = slug.substring(slash + 1);
    }
    slug = slug.replaceFirst(
      RegExp(r':(free|nitro|extended|thinking|beta)$', caseSensitive: false),
      '',
    );

    const upperTokens = {
      'ai',
      'vl',
      'it',
      'llm',
      'vlm',
      'gpt',
      'ocr',
      'tts',
      'stt',
      'pro',
      'oss',
    };
    final parts = slug
        .split(RegExp(r'[-_]+'))
        .where((p) => p.isNotEmpty)
        .map((token) {
      final lower = token.toLowerCase();
      if (upperTokens.contains(lower)) {
        return lower == 'pro' ? 'Pro' : lower.toUpperCase();
      }
      if (RegExp(r'^\d+(\.\d+)?[bm]?$', caseSensitive: false)
          .hasMatch(token)) {
        return token.toUpperCase();
      }
      if (RegExp(r'^[a-z]\d+[a-z]?$', caseSensitive: false).hasMatch(token)) {
        return token.toUpperCase();
      }
      return '${token[0].toUpperCase()}${token.substring(1)}';
    }).toList();

    return parts.isEmpty ? id : parts.join(' ');
  }

  /// Infers input modalities when a `/models` endpoint omits `input_modalities`.
  static List<String> inferInputModalities(String id) {
    final lower = id.toLowerCase();
    final mods = <String>[];

    final isAudioOnly = lower.contains('whisper') ||
        lower.startsWith('tts-') ||
        lower.contains('-tts');
    if (!isAudioOnly) {
      mods.add('text');
    }

    final hasVision = lower.contains('vision') ||
        lower.contains('-vl') ||
        lower.contains('vl-') ||
        lower.contains('llava') ||
        lower.contains('pixtral') ||
        lower.contains('omni') ||
        lower.contains('gpt-4o') ||
        lower.contains('gpt-4.1') ||
        lower.contains('gpt-5') ||
        lower.contains('claude-3') ||
        lower.contains('claude-4') ||
        lower.contains('gemma-3') ||
        lower.contains('gemma-4') ||
        lower.contains('gemini-');
    if (hasVision) {
      mods.add('image');
    }

    final hasAudio = isAudioOnly ||
        lower.contains('audio') ||
        lower.contains('omni') ||
        lower.contains('gemini-');
    if (hasAudio) {
      mods.add('audio');
    }

    return mods;
  }

  /// Human-readable capability labels for UI display.
  List<String> get capabilityLabels {
    final labels = <String>[];
    if (inputModalities.contains('text')) labels.add('Text');
    if (inputModalities.contains('image')) labels.add('Vision');
    if (inputModalities.contains('audio')) labels.add('Audio');
    return labels;
  }

  bool supports(String capability) {
    final cap = capability.toLowerCase();
    if (inputModalities.isEmpty) {
      return switch (cap) {
        'text' => true,
        'vision' => true,
        'speech' => id.toLowerCase().contains('whisper') ||
            id.toLowerCase().contains('audio') ||
            id.toLowerCase().contains('omni'),
        _ => true,
      };
    }
    return switch (cap) {
      'text' => inputModalities.contains('text'),
      'vision' => inputModalities.contains('image'),
      'speech' => inputModalities.contains('audio'),
      _ => true,
    };
  }
}

/// Persists the user's starred/favorite LLM model IDs locally.
class FavoriteModelsStore {
  FavoriteModelsStore._();

  static const String prefsKey = 'ai_favorite_models_v1';

  static Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(prefsKey) ?? const <String>[]).toSet();
  }

  static Future<Set<String>> toggle(String modelId) async {
    final prefs = await SharedPreferences.getInstance();
    final next = (prefs.getStringList(prefsKey) ?? const <String>[]).toSet();
    if (!next.add(modelId)) {
      next.remove(modelId);
    }
    await prefs.setStringList(prefsKey, next.toList()..sort());
    return next;
  }
}
