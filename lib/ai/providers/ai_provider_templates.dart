import 'ai_constants.dart';
import 'ai_domestic_compliance.dart';
import 'ai_provider_config.dart';

/// Geographic / distribution grouping for built-in AI provider templates.
enum AIProviderRegion {
  /// Mainstream domestic providers (shown everywhere, including Apple App Store CN).
  domestic,

  /// Mainstream international OpenAI-compatible providers (hidden on Apple App Store CN).
  international,
}

/// How a provider maps thinking control parameters over its HTTP protocol.
enum AIThinkingWireStyle {
  /// Do not emit thinking control parameters unless explicitly known.
  none,

  /// `thinking: {"type": "enabled" | "disabled"}` (e.g. Zhipu GLM, DeepSeek,
  /// Volcengine Ark, Kimi).
  thinkingObject,

  /// `enable_thinking: true | false` (e.g. Aliyun Bailian / DashScope,
  /// SiliconFlow).
  enableThinkingBool,

  /// `reasoning_effort: "low" | "high" | "none"` (e.g. OpenAI, Gemini
  /// OpenAI-compatible endpoint, OpenRouter, xAI, Groq).
  reasoningEffort,
}

/// How a provider lists available models.
enum AIModelDiscoveryStyle {
  /// Standard `GET {baseUrl}/models` returning `{data: [...]}` or `{models: [...]}`.
  standardModelsEndpoint,

  /// Endpoint-ID driven provider where `/models` may be unavailable or empty
  /// (e.g. Volcengine Ark `ep-...`); falls back gracefully to manual input.
  endpointIdOrModels,
}

/// Static preset definition for a supported AI service provider template.
///
/// Templates only prefill connection details and protocol metadata; they never
/// bundle API keys, free quotas, or override user bindings automatically.
class AIProviderTemplate {
  const AIProviderTemplate({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.glyph,
    required this.tintHex,
    required this.swatchHex,
    required this.baseUrl,
    required this.protocol,
    required this.thinkingWireStyle,
    this.region = AIProviderRegion.domestic,
    this.logoAssetPath,
    this.logoUsesCurrentColor = false,
    this.discoveryStyle = AIModelDiscoveryStyle.standardModelsEndpoint,
    this.searchKeywords = const <String>[],
    this.suggestedModels = const <AIModelEntry>[],
    this.defaultTextModel = '',
    this.defaultVisionModel = '',
    this.defaultAudioModel = '',
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String subtitle;
  final String glyph;
  final int tintHex;
  final int swatchHex;
  final String baseUrl;
  final AIProviderProtocol protocol;
  final AIThinkingWireStyle thinkingWireStyle;
  final AIProviderRegion region;
  final String? logoAssetPath;
  final bool logoUsesCurrentColor;
  final AIModelDiscoveryStyle discoveryStyle;
  final List<String> searchKeywords;
  final List<AIModelEntry> suggestedModels;
  final String defaultTextModel;
  final String defaultVisionModel;
  final String defaultAudioModel;
  final bool isCustom;

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    if (id.toLowerCase().contains(q)) return true;
    if (name.toLowerCase().contains(q)) return true;
    if (subtitle.toLowerCase().contains(q)) return true;
    if (baseUrl.toLowerCase().contains(q)) return true;
    return searchKeywords.any((k) => k.toLowerCase().contains(q));
  }
}

/// Built-in provider template catalog (6 domestic + 5 international + custom).
class AIProviderTemplates {
  AIProviderTemplates._();

  // Domestic 6
  static const String deepseekId = 'deepseek';
  static const String aliyunBailianId = 'aliyun_bailian';
  static const String siliconflowId = 'siliconflow';
  static const String zhipuId = 'zhipu_glm';
  static const String kimiId = 'kimi';
  static const String volcengineArkId = 'volcengine_ark';

  // International 5 (100% production OpenAI-compatible protocol)
  static const String openaiId = 'openai';
  static const String geminiId = 'gemini';
  static const String openrouterId = 'openrouter';
  static const String xaiId = 'xai';
  static const String groqId = 'groq';

  static const String customId = 'custom';

  static const List<AIThinkingEffort> _standardEffortLevels =
      <AIThinkingEffort>[
    AIThinkingEffort.low,
    AIThinkingEffort.high,
    AIThinkingEffort.max,
  ];

  /// URL host hints mapped to built-in provider template IDs.
  static const Map<String, String> urlTemplateHints = <String, String>{
    'deepseek.com': deepseekId,
    'dashscope.aliyuncs.com': aliyunBailianId,
    'siliconflow.cn': siliconflowId,
    'bigmodel.cn': zhipuId,
    'moonshot.cn': kimiId,
    'volces.com': volcengineArkId,
    'openai.com': openaiId,
    'generativelanguage.googleapis.com': geminiId,
    'openrouter.ai': openrouterId,
    'api.x.ai': xaiId,
    'api.groq.com': groqId,
  };

  // ============================================================
  // Domestic 6 mainstream providers
  // ============================================================

  static const AIProviderTemplate deepseek = AIProviderTemplate(
    id: deepseekId,
    name: 'DeepSeek',
    subtitle: '深度求索',
    glyph: 'D',
    tintHex: 0xFF4D6BFE,
    swatchHex: 0xFFEBF2FF,
    baseUrl: 'https://api.deepseek.com',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/deepseek.svg',
    logoUsesCurrentColor: false,
    searchKeywords: ['deepseek', '深度求索', 'ds'],
    defaultTextModel: 'deepseek-chat',
    suggestedModels: [
      AIModelEntry(
        id: 'deepseek-chat',
        displayName: 'DeepSeek Chat',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
      AIModelEntry(
        id: 'deepseek-reasoner',
        displayName: 'DeepSeek Reasoner',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.fixedOn,
      ),
    ],
  );

  static const AIProviderTemplate aliyunBailian = AIProviderTemplate(
    id: aliyunBailianId,
    name: '阿里云百炼',
    subtitle: '通义千问 · Qwen',
    glyph: 'Q',
    tintHex: 0xFF7253D8,
    swatchHex: 0xFFF2EFFD,
    baseUrl: 'https://dashscope.aliyuncs.com/compatible-mode/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/aliyun_bailian.svg',
    logoUsesCurrentColor: false,
    searchKeywords: ['aliyun', 'bailian', 'dashscope', 'qwen', '千问', '通义', '阿里'],
    defaultTextModel: 'qwen-plus',
    defaultVisionModel: 'qwen-vl-plus',
    suggestedModels: [
      AIModelEntry(
        id: 'qwen-flash',
        displayName: 'Qwen Flash',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
      AIModelEntry(
        id: 'qwen-plus',
        displayName: 'Qwen Plus',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
      AIModelEntry(
        id: 'qwen-vl-plus',
        displayName: 'Qwen VL Plus',
        capabilities: {AIModelCapability.vision},
      ),
      AIModelEntry(
        id: 'qwen-turbo',
        displayName: 'Qwen Turbo',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
      ),
    ],
  );

  static const AIProviderTemplate siliconflow = AIProviderTemplate(
    id: siliconflowId,
    name: '硅基流动',
    subtitle: 'SiliconFlow',
    glyph: 'S',
    tintHex: 0xFF6E29F6,
    swatchHex: 0xFFF3EDFF,
    baseUrl: 'https://api.siliconflow.cn/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/siliconflow.svg',
    logoUsesCurrentColor: false,
    searchKeywords: ['siliconflow', '硅基流动', 'sf'],
    defaultTextModel: 'Qwen/Qwen3-8B',
    defaultVisionModel: 'Qwen/Qwen2.5-VL-7B-Instruct',
    defaultAudioModel: 'FunAudioLLM/SenseVoiceSmall',
    suggestedModels: [
      AIModelEntry(
        id: 'Qwen/Qwen3-8B',
        displayName: 'Qwen3 8B',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
      AIModelEntry(
        id: 'Qwen/Qwen2.5-VL-7B-Instruct',
        displayName: 'Qwen2.5 VL',
        capabilities: {AIModelCapability.vision},
      ),
      AIModelEntry(
        id: 'FunAudioLLM/SenseVoiceSmall',
        displayName: 'SenseVoice Small',
        capabilities: {AIModelCapability.speech},
      ),
    ],
  );

  static const AIProviderTemplate zhipu = AIProviderTemplate(
    id: zhipuId,
    name: '智谱GLM',
    subtitle: '智谱开放平台',
    glyph: 'G',
    tintHex: 0xFF3859FF,
    swatchHex: 0xFFEAF2FC,
    baseUrl: 'https://open.bigmodel.cn/api/paas/v4',
    protocol: AIProviderProtocol.zhipu,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/zhipu_glm.svg',
    logoUsesCurrentColor: false,
    searchKeywords: ['zhipu', 'glm', '智谱', 'bigmodel'],
    defaultTextModel: 'glm-4-flash',
    defaultVisionModel: 'glm-4v-flash',
    defaultAudioModel: AIConstants.defaultGlmAudioModel,
    suggestedModels: [
      AIModelEntry(
        id: 'glm-4-flash',
        displayName: 'GLM-4-Flash',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
      ),
      AIModelEntry(
        id: 'glm-4.5-flash',
        displayName: 'GLM-4.5-Flash',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
      AIModelEntry(
        id: 'glm-4v-flash',
        displayName: 'GLM-4V-Flash',
        capabilities: {AIModelCapability.vision},
      ),
      AIModelEntry(
        id: AIConstants.defaultGlmAudioModel,
        displayName: 'GLM-ASR-2512',
        capabilities: {AIModelCapability.speech},
      ),
      AIModelEntry(
        id: 'glm-4-voice',
        displayName: 'GLM-4-Voice',
        capabilities: {AIModelCapability.speech},
      ),
    ],
  );

  static const AIProviderTemplate kimi = AIProviderTemplate(
    id: kimiId,
    name: 'Kimi',
    subtitle: '月之暗面 · Moonshot',
    glyph: 'K',
    tintHex: 0xFF1783FF,
    swatchHex: 0xFFEAF0F5,
    baseUrl: 'https://api.moonshot.cn/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/kimi.svg',
    logoUsesCurrentColor: true,
    searchKeywords: ['kimi', 'moonshot', '月之暗面'],
    defaultTextModel: 'kimi-k2.5',
    suggestedModels: [
      AIModelEntry(
        id: 'kimi-k2.5',
        displayName: 'Kimi K2.5',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.toggle,
      ),
    ],
  );

  static const AIProviderTemplate volcengineArk = AIProviderTemplate(
    id: volcengineArkId,
    name: '火山方舟',
    subtitle: '豆包 · 支持接入点 ID',
    glyph: '火',
    tintHex: 0xFF006EFF,
    swatchHex: 0xFFEBF4FF,
    baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    region: AIProviderRegion.domestic,
    logoAssetPath: 'assets/icons/ai/volcengine_ark.svg',
    logoUsesCurrentColor: false,
    discoveryStyle: AIModelDiscoveryStyle.endpointIdOrModels,
    searchKeywords: ['ark', 'volcengine', 'doubao', '火山方舟', '豆包', '字节'],
  );

  // ============================================================
  // International 5 mainstream OpenAI-compatible providers
  // ============================================================

  static const AIProviderTemplate openai = AIProviderTemplate(
    id: openaiId,
    name: 'OpenAI',
    subtitle: 'GPT · o 系列',
    glyph: 'O',
    tintHex: 0xFF111827,
    swatchHex: 0xFFF3F4F6,
    baseUrl: 'https://api.openai.com/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.reasoningEffort,
    region: AIProviderRegion.international,
    logoAssetPath: 'assets/icons/ai/openai.svg',
    logoUsesCurrentColor: true,
    searchKeywords: ['openai', 'gpt', 'chatgpt', 'o1', 'o3', 'o4', 'whisper'],
    defaultTextModel: 'gpt-4o-mini',
    defaultVisionModel: 'gpt-4o-mini',
    defaultAudioModel: 'whisper-1',
    suggestedModels: [
      AIModelEntry(
        id: 'gpt-4o-mini',
        displayName: 'GPT-4o mini',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
        },
      ),
      AIModelEntry(
        id: 'gpt-4.1-mini',
        displayName: 'GPT-4.1 mini',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
        },
      ),
      AIModelEntry(
        id: 'o4-mini',
        displayName: 'o4-mini',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.effortLevels,
        supportedEfforts: _standardEffortLevels,
      ),
      AIModelEntry(
        id: 'whisper-1',
        displayName: 'Whisper-1',
        capabilities: {AIModelCapability.speech},
      ),
    ],
  );

  static const AIProviderTemplate gemini = AIProviderTemplate(
    id: geminiId,
    name: 'Gemini',
    subtitle: 'Google AI',
    glyph: 'G',
    tintHex: 0xFF3186FF,
    swatchHex: 0xFFEDF4FF,
    baseUrl: 'https://generativelanguage.googleapis.com/v1beta/openai',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.reasoningEffort,
    region: AIProviderRegion.international,
    logoAssetPath: 'assets/icons/ai/gemini.svg',
    logoUsesCurrentColor: false,
    searchKeywords: ['gemini', 'google', 'google ai', 'flash', 'pro'],
    defaultTextModel: 'gemini-2.5-flash',
    defaultVisionModel: 'gemini-2.5-flash',
    suggestedModels: [
      AIModelEntry(
        id: 'gemini-2.5-flash',
        displayName: 'Gemini 2.5 Flash',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.effortLevels,
        supportedEfforts: _standardEffortLevels,
      ),
      AIModelEntry(
        id: 'gemini-2.5-pro',
        displayName: 'Gemini 2.5 Pro',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.effortLevels,
        supportedEfforts: _standardEffortLevels,
      ),
    ],
  );

  static const AIProviderTemplate openrouter = AIProviderTemplate(
    id: openrouterId,
    name: 'OpenRouter',
    subtitle: '多模型聚合网关',
    glyph: 'R',
    tintHex: 0xFF1F2937,
    swatchHex: 0xFFF3F4F6,
    baseUrl: 'https://openrouter.ai/api/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.reasoningEffort,
    region: AIProviderRegion.international,
    logoAssetPath: 'assets/icons/ai/openrouter.svg',
    logoUsesCurrentColor: true,
    searchKeywords: ['openrouter', 'router', 'gateway', 'claude', '聚合'],
    defaultTextModel: 'openai/gpt-4o-mini',
    suggestedModels: [
      AIModelEntry(
        id: 'openai/gpt-4o-mini',
        displayName: 'GPT-4o mini',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
        },
      ),
      AIModelEntry(
        id: 'anthropic/claude-sonnet-4',
        displayName: 'Claude Sonnet 4',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.vision,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.effortLevels,
        supportedEfforts: _standardEffortLevels,
      ),
    ],
  );

  static const AIProviderTemplate xai = AIProviderTemplate(
    id: xaiId,
    name: 'xAI',
    subtitle: 'Grok',
    glyph: 'X',
    tintHex: 0xFF111827,
    swatchHex: 0xFFF3F4F6,
    baseUrl: 'https://api.x.ai/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.reasoningEffort,
    region: AIProviderRegion.international,
    logoAssetPath: 'assets/icons/ai/xai.svg',
    logoUsesCurrentColor: true,
    searchKeywords: ['xai', 'grok', 'x.ai'],
    defaultTextModel: 'grok-3-mini',
    defaultVisionModel: 'grok-2-vision-1212',
    suggestedModels: [
      AIModelEntry(
        id: 'grok-3-mini',
        displayName: 'Grok 3 Mini',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
          AIModelCapability.thinking,
        },
        thinkingControl: AIModelThinkingControl.effortLevels,
        supportedEfforts: _standardEffortLevels,
      ),
      AIModelEntry(
        id: 'grok-3',
        displayName: 'Grok 3',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
        },
      ),
      AIModelEntry(
        id: 'grok-2-vision-1212',
        displayName: 'Grok 2 Vision',
        capabilities: {AIModelCapability.vision},
      ),
    ],
  );

  static const AIProviderTemplate groq = AIProviderTemplate(
    id: groqId,
    name: 'Groq',
    subtitle: '超快推理 · Whisper',
    glyph: 'G',
    tintHex: 0xFFF55036,
    swatchHex: 0xFFFFF1EE,
    baseUrl: 'https://api.groq.com/openai/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.reasoningEffort,
    region: AIProviderRegion.international,
    logoAssetPath: 'assets/icons/ai/groq.svg',
    logoUsesCurrentColor: true,
    searchKeywords: ['groq', 'llama', 'whisper', 'fast'],
    defaultTextModel: 'llama-3.3-70b-versatile',
    defaultAudioModel: 'whisper-large-v3-turbo',
    suggestedModels: [
      AIModelEntry(
        id: 'llama-3.3-70b-versatile',
        displayName: 'Llama 3.3 70B',
        capabilities: {
          AIModelCapability.text,
          AIModelCapability.chatTools,
        },
      ),
      AIModelEntry(
        id: 'whisper-large-v3-turbo',
        displayName: 'Whisper Large v3 Turbo',
        capabilities: {AIModelCapability.speech},
      ),
    ],
  );

  static const AIProviderTemplate custom = AIProviderTemplate(
    id: customId,
    name: '自定义服务商',
    subtitle: '标准聊天接口 · 自建服务',
    glyph: '+',
    tintHex: 0xFF596977,
    swatchHex: 0xFFECEFF3,
    baseUrl: '',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
    region: AIProviderRegion.domestic,
    logoAssetPath: null,
    logoUsesCurrentColor: false,
    discoveryStyle: AIModelDiscoveryStyle.standardModelsEndpoint,
    isCustom: true,
  );

  /// The 6 domestic mainstream preset templates.
  static const List<AIProviderTemplate> domesticPresets = <AIProviderTemplate>[
    deepseek,
    aliyunBailian,
    siliconflow,
    zhipu,
    kimi,
    volcengineArk,
  ];

  /// The 5 international mainstream OpenAI-compatible preset templates.
  static const List<AIProviderTemplate> internationalPresets =
      <AIProviderTemplate>[
    openai,
    gemini,
    openrouter,
    xai,
    groq,
  ];

  /// All 11 built-in preset templates (6 domestic + 5 international, excluding custom).
  static const List<AIProviderTemplate> allPresets = <AIProviderTemplate>[
    ...domesticPresets,
    ...internationalPresets,
  ];

  /// Returns the presets visible under the active region policy:
  /// - `domesticOnly == true` (Apple App Store CN): only the 6 domestic presets.
  /// - `domesticOnly == false` (global / Android / overseas App Store / ipa): all 11 presets.
  static List<AIProviderTemplate> visiblePresets({bool? domesticOnly}) {
    final domestic = domesticOnly ?? AiDomesticCompliance.isDomesticOnly;
    return domestic ? domesticPresets : allPresets;
  }

  /// Active region-filtered presets (alias for [visiblePresets]).
  static List<AIProviderTemplate> get presets => visiblePresets();

  static AIProviderTemplate? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    if (id == customId) return custom;
    for (final template in allPresets) {
      if (template.id == id) return template;
    }
    return null;
  }

  /// Infers template metadata from a provider config's explicit [templateId] or
  /// its [baseUrl] / legacy [id].
  static AIProviderTemplate? resolveForConfig(AIServiceProviderConfig config) {
    final explicit = byId(config.templateId);
    if (explicit != null) return explicit;
    if (config.id == zhipuId) return zhipu;
    final lowerUrl = config.baseUrl.trim().toLowerCase();
    if (lowerUrl.isEmpty) return null;
    final host = (Uri.tryParse(lowerUrl)?.host ?? '').toLowerCase();
    for (final entry in urlTemplateHints.entries) {
      final hint = entry.key;
      if (host.isNotEmpty) {
        if (host == hint || host.endsWith('.$hint')) {
          return byId(entry.value);
        }
      } else if (lowerUrl.contains(hint)) {
        return byId(entry.value);
      }
    }
    return null;
  }

  /// Resolves the wire style for thinking control parameters.
  static AIThinkingWireStyle thinkingWireStyleFor(
    AIServiceProviderConfig config,
  ) {
    final template = resolveForConfig(config);
    if (template != null) return template.thinkingWireStyle;
    if (config.protocol == AIProviderProtocol.zhipu) {
      return AIThinkingWireStyle.thinkingObject;
    }
    return AIThinkingWireStyle.enableThinkingBool;
  }

  static final RegExp _oSeriesReasoningPattern = RegExp(
    r'(?:^|[/:\-_])o(?:1|3|4-mini)(?:$|[/:\-_])',
  );

  static final RegExp _gpt5ReasoningPattern = RegExp(
    r'(?:^|[/:\-_])gpt-5(?:$|[/:\-_])',
  );

  /// Whether [modelId] matches a known fixed-on reasoning-only model naming
  /// pattern (always runs with thinking enabled and cannot disable it).
  static bool isFixedOnThinkingModelId(String modelId) {
    final lower = modelId.trim().toLowerCase();
    return lower.contains('reasoner') ||
        lower.contains('deepseek-r1') ||
        lower.contains('qwq') ||
        lower.contains('-thinking');
  }

  /// Heuristic inference of a model's thinking control capability from provider
  /// metadata and model ID. Used before a synthetic probe verifies actual
  /// support.
  static ({
    AIModelThinkingControl control,
    List<AIThinkingEffort> efforts,
  }) inferThinkingControl(
    AIServiceProviderConfig config,
    String modelId,
  ) {
    if (config.isOnDevice) {
      return (
        control: AIModelThinkingControl.unsupported,
        efforts: const <AIThinkingEffort>[],
      );
    }
    final saved = config.findSavedModel(modelId);
    if (saved != null &&
        saved.thinkingControl != AIModelThinkingControl.unknown) {
      return (
        control: saved.thinkingControl,
        efforts: saved.supportedEfforts,
      );
    }
    final lower = modelId.trim().toLowerCase();
    if (lower.isEmpty) {
      return (
        control: AIModelThinkingControl.unsupported,
        efforts: const <AIThinkingEffort>[],
      );
    }
    // Fixed-on reasoning-only models.
    if (isFixedOnThinkingModelId(lower)) {
      return (
        control: AIModelThinkingControl.fixedOn,
        efforts: const <AIThinkingEffort>[],
      );
    }
    // International reasoning-effort families (OpenAI o1/o3/o4-mini/gpt-5,
    // Gemini 2.5, Claude 3.7 / Sonnet 4 / Opus 4, xAI grok-3-mini).
    if (_oSeriesReasoningPattern.hasMatch(lower) ||
        _gpt5ReasoningPattern.hasMatch(lower) ||
        lower.contains('gemini-2.5') ||
        lower.contains('claude-3-7') ||
        lower.contains('claude-3.7') ||
        lower.contains('claude-sonnet-4') ||
        lower.contains('claude-opus-4') ||
        lower.contains('grok-3-mini')) {
      return (
        control: AIModelThinkingControl.effortLevels,
        efforts: _standardEffortLevels,
      );
    }
    // Domestic hybrid toggleable thinking families.
    if (lower.contains('qwen3') ||
        lower.contains('qwen-plus') ||
        lower.contains('qwen-flash') ||
        lower.contains('qwen-max') ||
        lower.contains('deepseek-chat') ||
        lower.contains('deepseek-v3') ||
        lower.contains('deepseek-v4') ||
        lower.contains('glm-4.5') ||
        lower.contains('glm-4.6') ||
        lower.contains('glm-4.7') ||
        lower.contains('glm-z1') ||
        lower.contains('kimi-k2') ||
        lower.contains('doubao-seed') ||
        lower.contains('hunyuan-t1') ||
        lower.contains('ernie-x1')) {
      return (
        control: AIModelThinkingControl.toggle,
        efforts: const <AIThinkingEffort>[],
      );
    }
    if (saved != null &&
        saved.thinkingControl == AIModelThinkingControl.unknown &&
        saved.capabilities.contains(AIModelCapability.thinking)) {
      return (
        control: AIModelThinkingControl.toggle,
        efforts: const <AIThinkingEffort>[],
      );
    }
    return (
      control: AIModelThinkingControl.unsupported,
      efforts: const <AIThinkingEffort>[],
    );
  }
}
