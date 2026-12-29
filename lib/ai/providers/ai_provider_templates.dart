import 'ai_provider_config.dart';

/// How a provider maps thinking control parameters over its HTTP protocol.
enum AIThinkingWireStyle {
  /// Do not emit thinking control parameters unless explicitly known.
  none,

  /// `thinking: {"type": "enabled" | "disabled"}` (e.g. Zhipu GLM, DeepSeek,
  /// Volcengine Ark, Kimi).
  thinkingObject,

  /// `enable_thinking: true | false` (e.g. Aliyun Bailian / DashScope,
  /// SiliconFlow, Baidu Qianfan, Tencent Hunyuan).
  enableThinkingBool,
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

/// Built-in domestic provider template catalog (9 domestic providers + custom).
class AIProviderTemplates {
  AIProviderTemplates._();

  static const String zhipuId = 'zhipu_glm';
  static const String deepseekId = 'deepseek';
  static const String aliyunBailianId = 'aliyun_bailian';
  static const String siliconflowId = 'siliconflow';
  static const String kimiId = 'kimi';
  static const String volcengineArkId = 'volcengine_ark';
  static const String baiduQianfanId = 'baidu_qianfan';
  static const String tencentHunyuanId = 'tencent_hunyuan';
  static const String xfyunSparkId = 'xfyun_spark';
  static const String customId = 'custom';

  static const AIProviderTemplate deepseek = AIProviderTemplate(
    id: deepseekId,
    name: 'DeepSeek',
    subtitle: '深度求索',
    glyph: 'D',
    tintHex: 0xFF346DDF,
    swatchHex: 0xFFEBF2FF,
    baseUrl: 'https://api.deepseek.com',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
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
    tintHex: 0xFF7A47D4,
    swatchHex: 0xFFF3EDFF,
    baseUrl: 'https://api.siliconflow.cn/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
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
    subtitle: '智谱开放平台 · Zhipu',
    glyph: 'G',
    tintHex: 0xFF3367AE,
    swatchHex: 0xFFEAF2FC,
    baseUrl: 'https://open.bigmodel.cn/api/paas/v4',
    protocol: AIProviderProtocol.zhipu,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    searchKeywords: ['zhipu', 'glm', '智谱', 'bigmodel'],
    defaultTextModel: 'glm-4-flash',
    defaultVisionModel: 'glm-4v-flash',
    defaultAudioModel: 'glm-4-voice',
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
    tintHex: 0xFF212A3E,
    swatchHex: 0xFFEAF0F5,
    baseUrl: 'https://api.moonshot.cn/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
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
    tintHex: 0xFFDB6035,
    swatchHex: 0xFFFCECE5,
    baseUrl: 'https://ark.cn-beijing.volces.com/api/v3',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.thinkingObject,
    discoveryStyle: AIModelDiscoveryStyle.endpointIdOrModels,
    searchKeywords: ['ark', 'volcengine', 'doubao', '火山方舟', '豆包', '字节'],
  );

  static const AIProviderTemplate baiduQianfan = AIProviderTemplate(
    id: baiduQianfanId,
    name: '百度千帆',
    subtitle: '文心 · ERNIE',
    glyph: '千',
    tintHex: 0xFF2153C8,
    swatchHex: 0xFFE9F1FF,
    baseUrl: 'https://qianfan.baidubce.com/v2',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
    searchKeywords: ['baidu', 'qianfan', 'ernie', '百度', '千帆', '文心'],
    defaultTextModel: 'ernie-4.5-turbo-128k',
    suggestedModels: [
      AIModelEntry(
        id: 'ernie-4.5-turbo-128k',
        displayName: 'ERNIE 4.5 Turbo 128K',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
      ),
    ],
  );

  static const AIProviderTemplate tencentHunyuan = AIProviderTemplate(
    id: tencentHunyuanId,
    name: '腾讯混元',
    subtitle: '混元 · Hunyuan',
    glyph: '混',
    tintHex: 0xFF16795B,
    swatchHex: 0xFFE7F6EF,
    baseUrl: 'https://api.hunyuan.cloud.tencent.com/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.enableThinkingBool,
    searchKeywords: ['tencent', 'hunyuan', '腾讯', '混元'],
    defaultTextModel: 'hunyuan-turbo',
    suggestedModels: [
      AIModelEntry(
        id: 'hunyuan-turbo',
        displayName: 'Hunyuan Turbo',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
      ),
    ],
  );

  static const AIProviderTemplate xfyunSpark = AIProviderTemplate(
    id: xfyunSparkId,
    name: '讯飞星火',
    subtitle: '星火 · Spark',
    glyph: '星',
    tintHex: 0xFF2B6FA4,
    swatchHex: 0xFFEAF5FF,
    baseUrl: 'https://spark-api-open.xf-yun.com/v1',
    protocol: AIProviderProtocol.standardChat,
    thinkingWireStyle: AIThinkingWireStyle.none,
    searchKeywords: ['xfyun', 'spark', '讯飞', '星火'],
    defaultTextModel: '4.0Ultra',
    suggestedModels: [
      AIModelEntry(
        id: '4.0Ultra',
        displayName: 'Spark 4.0 Ultra',
        capabilities: {AIModelCapability.text, AIModelCapability.chatTools},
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
    discoveryStyle: AIModelDiscoveryStyle.standardModelsEndpoint,
    isCustom: true,
  );

  /// The 9 domestic preset templates (excluding custom).
  static const List<AIProviderTemplate> presets = <AIProviderTemplate>[
    deepseek,
    aliyunBailian,
    siliconflow,
    zhipu,
    kimi,
    volcengineArk,
    baiduQianfan,
    tencentHunyuan,
    xfyunSpark,
  ];

  static AIProviderTemplate? byId(String? id) {
    if (id == null || id.isEmpty) return null;
    if (id == customId) return custom;
    for (final template in presets) {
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
    final lowerUrl = config.baseUrl.toLowerCase();
    if (lowerUrl.contains('deepseek.com')) return deepseek;
    if (lowerUrl.contains('dashscope.aliyuncs.com')) return aliyunBailian;
    if (lowerUrl.contains('siliconflow.cn')) return siliconflow;
    if (lowerUrl.contains('bigmodel.cn')) return zhipu;
    if (lowerUrl.contains('moonshot.cn')) return kimi;
    if (lowerUrl.contains('volces.com')) return volcengineArk;
    if (lowerUrl.contains('baidubce.com')) return baiduQianfan;
    if (lowerUrl.contains('hunyuan.cloud.tencent.com')) return tencentHunyuan;
    if (lowerUrl.contains('xf-yun.com')) return xfyunSpark;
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
    final lower = modelId.toLowerCase();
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
    // Hybrid toggleable thinking families.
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
