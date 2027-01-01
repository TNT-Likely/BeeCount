import 'ai_constants.dart';
import 'ai_domestic_compliance.dart';

/// Protocol family used to talk to an AI service provider.
///
/// Decoupled from [AIServiceProviderConfig.isBuiltIn] so adding domestic preset
/// templates never accidentally routes requests through Zhipu's legacy SDK.
enum AIProviderProtocol {
  /// Standard chat completions + audio transcriptions HTTP protocol.
  standardChat,

  /// Zhipu GLM native/legacy protocol (kept for `zhipu_glm` vision/voice).
  zhipu,

  /// Local on-device inference runtime.
  onDevice,
}

/// Model capability flags used for filtering and scene assignment.
enum AIModelCapability {
  text,
  chatTools,
  vision,
  speech,
  thinking,
}

/// How thinking control behaves for a specific model.
enum AIModelThinkingControl {
  /// Not yet probed or inferred.
  unknown,

  /// Model does not support user-controlled thinking.
  unsupported,

  /// Model supports off / follow-model / on toggle.
  toggle,

  /// Model supports off / follow-model / on + discrete effort levels.
  effortLevels,

  /// Model always runs with thinking enabled and cannot disable it.
  fixedOn,
}

/// Discrete thinking effort levels (shown only when a model supports them).
enum AIThinkingEffort {
  low,
  high,
  max,
}

extension AIThinkingEffortX on AIThinkingEffort {
  String get wireValue => switch (this) {
        AIThinkingEffort.low => 'low',
        AIThinkingEffort.high => 'high',
        AIThinkingEffort.max => 'high',
      };

  static AIThinkingEffort fromWire(String? value) => switch (value) {
        'low' => AIThinkingEffort.low,
        'max' => AIThinkingEffort.max,
        _ => AIThinkingEffort.high,
      };
}

/// A saved or discovered model entry belonging to a provider.
class AIModelEntry {
  const AIModelEntry({
    required this.id,
    String? displayName,
    this.capabilities = const <AIModelCapability>{AIModelCapability.text},
    this.thinkingControl = AIModelThinkingControl.unknown,
    this.supportedEfforts = const <AIThinkingEffort>[],
    this.verified = false,
    this.verifiedAt,
  }) : displayName = displayName ?? id;

  final String id;
  final String displayName;
  final Set<AIModelCapability> capabilities;
  final AIModelThinkingControl thinkingControl;
  final List<AIThinkingEffort> supportedEfforts;
  final bool verified;
  final DateTime? verifiedAt;

  bool get supportsText =>
      capabilities.contains(AIModelCapability.text) ||
      capabilities.contains(AIModelCapability.chatTools);

  bool get supportsChatTools =>
      capabilities.contains(AIModelCapability.chatTools);

  bool get supportsVision => capabilities.contains(AIModelCapability.vision);

  bool get supportsSpeech => capabilities.contains(AIModelCapability.speech);

  bool get supportsThinking =>
      capabilities.contains(AIModelCapability.thinking) ||
      thinkingControl == AIModelThinkingControl.toggle ||
      thinkingControl == AIModelThinkingControl.effortLevels ||
      thinkingControl == AIModelThinkingControl.fixedOn;

  bool get supportsThinkingToggle =>
      thinkingControl == AIModelThinkingControl.toggle ||
      thinkingControl == AIModelThinkingControl.effortLevels;

  bool get supportsThinkingEffort =>
      thinkingControl == AIModelThinkingControl.effortLevels &&
      supportedEfforts.isNotEmpty;

  bool supportsScene(AICapabilityType scene) => switch (scene) {
        AICapabilityType.chat => supportsText || supportsChatTools,
        AICapabilityType.text => supportsText,
        AICapabilityType.vision => supportsVision,
        AICapabilityType.speech => supportsSpeech,
      };

  AIModelEntry copyWith({
    String? id,
    String? displayName,
    Set<AIModelCapability>? capabilities,
    AIModelThinkingControl? thinkingControl,
    List<AIThinkingEffort>? supportedEfforts,
    bool? verified,
    DateTime? verifiedAt,
    bool clearVerifiedAt = false,
  }) {
    return AIModelEntry(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      capabilities: capabilities ?? this.capabilities,
      thinkingControl: thinkingControl ?? this.thinkingControl,
      supportedEfforts: supportedEfforts ?? this.supportedEfforts,
      verified: verified ?? this.verified,
      verifiedAt: clearVerifiedAt ? null : (verifiedAt ?? this.verifiedAt),
    );
  }

  factory AIModelEntry.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String? ?? '').trim();
    final rawCaps = (json['capabilities'] as List?) ?? const <dynamic>[];
    final caps = <AIModelCapability>{};
    for (final item in rawCaps) {
      if (item is String) {
        for (final value in AIModelCapability.values) {
          if (value.name == item) {
            caps.add(value);
            break;
          }
        }
      }
    }
    if (caps.isEmpty) {
      caps.add(AIModelCapability.text);
    }
    final rawThinking = json['thinkingControl'] as String?;
    final thinkingControl = AIModelThinkingControl.values.firstWhere(
      (e) => e.name == rawThinking,
      orElse: () => AIModelThinkingControl.unknown,
    );
    final rawEfforts = (json['supportedEfforts'] as List?) ?? const <dynamic>[];
    final efforts = <AIThinkingEffort>[];
    for (final item in rawEfforts) {
      if (item is String) {
        for (final value in AIThinkingEffort.values) {
          if (value.name == item) {
            efforts.add(value);
            break;
          }
        }
      }
    }
    return AIModelEntry(
      id: id,
      displayName: (json['displayName'] as String?)?.trim().isNotEmpty == true
          ? (json['displayName'] as String).trim()
          : id,
      capabilities: caps,
      thinkingControl: thinkingControl,
      supportedEfforts: efforts,
      verified: json['verified'] as bool? ?? false,
      verifiedAt: json['verifiedAt'] is String
          ? DateTime.tryParse(json['verifiedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'capabilities': capabilities.map((e) => e.name).toList(),
      'thinkingControl': thinkingControl.name,
      if (supportedEfforts.isNotEmpty)
        'supportedEfforts': supportedEfforts.map((e) => e.name).toList(),
      'verified': verified,
      if (verifiedAt != null) 'verifiedAt': verifiedAt!.toIso8601String(),
    };
  }
}

/// AI 服务商配置
///
/// 存储单个服务商的完整配置信息（支持同一服务商保存多个模型）。
class AIServiceProviderConfig {
  /// 唯一标识（UUID 或固定内置 ID）
  final String id;

  /// 显示名称（如"智谱GLM"、"硅基流动"）
  final String name;

  /// 是否为内置服务商（智谱GLM 是内置的，不可删除）
  final bool isBuiltIn;

  /// API Key
  final String apiKey;

  /// Base URL（自定义服务商必填）
  final String baseUrl;

  /// 主文本模型（兼容旧版字段）
  final String textModel;

  /// 主视觉模型（兼容旧版字段）
  final String visionModel;

  /// 主语音模型（兼容旧版字段）
  final String audioModel;

  /// 关联的服务商模板 ID（如 `deepseek`、`aliyun_bailian`、`zhipu_glm`、`custom`）
  final String? templateId;

  /// 协议适配器类型（与 [isBuiltIn] 解耦）
  final AIProviderProtocol protocol;

  /// 该服务商下保存的多个模型（为空时自动由 text/vision/audioModel 兼容合成）
  final List<AIModelEntry> savedModels;

  /// 创建时间
  final DateTime createdAt;

  const AIServiceProviderConfig({
    required this.id,
    required this.name,
    this.isBuiltIn = false,
    this.apiKey = '',
    this.baseUrl = '',
    this.textModel = '',
    this.visionModel = '',
    this.audioModel = '',
    this.templateId,
    AIProviderProtocol? protocol,
    this.savedModels = const <AIModelEntry>[],
    required this.createdAt,
  }) : protocol = protocol ??
            (id == onDeviceId
                ? AIProviderProtocol.onDevice
                : (id == 'zhipu_glm'
                    ? AIProviderProtocol.zhipu
                    : AIProviderProtocol.standardChat));

  static const onDeviceId = 'beecount_on_device';

  static AIServiceProviderConfig onDevice(
    String model, {
    Iterable<String> additionalModels = const [],
    bool vision = false,
    String audioModel = '',
  }) =>
      AIServiceProviderConfig(
        id: onDeviceId,
        name: 'BeeCount',
        textModel: model,
        visionModel: vision ? model : '',
        audioModel: audioModel,
        protocol: AIProviderProtocol.onDevice,
        savedModels: [
          for (final name
              in [model, ...additionalModels].where((id) => id.isNotEmpty))
            AIModelEntry(
              id: name,
              capabilities: {
                AIModelCapability.text,
                AIModelCapability.chatTools,
                if (vision) AIModelCapability.vision,
              },
              thinkingControl: AIModelThinkingControl.unsupported,
              verified: true,
            ),
          if (audioModel.isNotEmpty)
            AIModelEntry(
              id: audioModel,
              displayName: audioModel,
              capabilities: const {AIModelCapability.speech},
              thinkingControl: AIModelThinkingControl.unsupported,
              verified: true,
            ),
        ],
        createdAt: DateTime.utc(2026, 12),
      );

  bool get isOnDevice =>
      id == onDeviceId || protocol == AIProviderProtocol.onDevice;

  /// 智谱GLM 默认配置
  static AIServiceProviderConfig get zhipuDefault => AIServiceProviderConfig(
        id: 'zhipu_glm',
        name: '智谱GLM',
        isBuiltIn: true,
        templateId: 'zhipu_glm',
        protocol: AIProviderProtocol.zhipu,
        baseUrl: 'https://open.bigmodel.cn/api/paas/v4',
        textModel: 'glm-4-flash',
        visionModel: 'glm-4v-flash',
        audioModel: AIConstants.defaultGlmAudioModel,
        createdAt: DateTime(2024, 1, 1),
      );

  /// Whether this stored provider config is blocked under the current domestic
  /// compliance catalog (kept intact for display/migration, never called).
  bool get isLegacyUnavailable => AiDomesticCompliance.isProviderUnavailable(
        id: id,
        name: name,
        baseUrl: baseUrl,
        textModel: textModel,
        visionModel: visionModel,
        audioModel: audioModel,
        savedModelIds: savedModels.map((m) => m.id),
        savedModelDisplayNames: savedModels.map((m) => m.displayName),
      );

  /// 配置是否有效（至少有 API Key 且未受地区发行目录限制）
  bool get isValid => isOnDevice || (apiKey.isNotEmpty && !isLegacyUnavailable);

  /// Effective saved models (merges explicit [savedModels] with legacy
  /// `textModel` / `visionModel` / `audioModel` fields so upgraded configs
  /// always expose their models without overriding capabilities on explicit
  /// [savedModels] entries).
  List<AIModelEntry> get effectiveModels {
    final byId = <String, AIModelEntry>{};
    final explicitIds = <String>{};
    for (final entry in savedModels) {
      final trimmed = entry.id.trim();
      if (trimmed.isEmpty) continue;
      byId[trimmed] = entry;
      explicitIds.add(trimmed);
    }

    void mergeLegacy(String modelId, Set<AIModelCapability> caps) {
      final trimmed = modelId.trim();
      if (trimmed.isEmpty) return;
      if (explicitIds.contains(trimmed)) return;
      final existing = byId[trimmed];
      if (existing == null) {
        byId[trimmed] = AIModelEntry(
          id: trimmed,
          displayName: trimmed,
          capabilities: caps,
        );
      } else {
        byId[trimmed] = existing.copyWith(
          capabilities: {...existing.capabilities, ...caps},
        );
      }
    }

    mergeLegacy(textModel, const {
      AIModelCapability.text,
      AIModelCapability.chatTools,
    });
    mergeLegacy(visionModel, const {AIModelCapability.vision});
    mergeLegacy(audioModel, const {AIModelCapability.speech});

    return byId.values.toList(growable: false);
  }

  AIModelEntry? findSavedModel(String modelId) {
    final trimmed = modelId.trim();
    if (trimmed.isEmpty) return null;
    for (final entry in effectiveModels) {
      if (entry.id == trimmed) return entry;
    }
    return null;
  }

  List<AIModelEntry> modelsForScene(AICapabilityType scene) {
    return effectiveModels
        .where((entry) => entry.supportsScene(scene))
        .toList(growable: false);
  }

  /// 是否支持 AI 聊天
  bool get supportsChat =>
      textModel.isNotEmpty ||
      savedModels.any((m) => m.supportsText || m.supportsChatTools);

  /// 是否支持文本对话/文字记账
  bool get supportsText =>
      textModel.isNotEmpty || savedModels.any((m) => m.supportsText);

  /// 是否支持图片理解
  bool get supportsVision =>
      visionModel.isNotEmpty || savedModels.any((m) => m.supportsVision);

  /// 是否支持语音转文字
  bool get supportsSpeech =>
      audioModel.isNotEmpty || savedModels.any((m) => m.supportsSpeech);

  bool supportsScene(AICapabilityType scene) => switch (scene) {
        AICapabilityType.chat => supportsChat,
        AICapabilityType.text => supportsText,
        AICapabilityType.vision => supportsVision,
        AICapabilityType.speech => supportsSpeech,
      };

  /// Returns the effective model ID for [scene], honoring an explicit
  /// [preferredModelId] if saved on this provider.
  String modelIdForScene(AICapabilityType scene, {String? preferredModelId}) {
    final preferred = preferredModelId?.trim() ?? '';
    if (preferred.isNotEmpty) {
      final matched = findSavedModel(preferred);
      if (matched != null && matched.supportsScene(scene)) {
        return matched.id;
      }
    }
    switch (scene) {
      case AICapabilityType.chat:
      case AICapabilityType.text:
        if (textModel.trim().isNotEmpty) return textModel.trim();
        final candidate = modelsForScene(scene);
        return candidate.isNotEmpty ? candidate.first.id : '';
      case AICapabilityType.vision:
        if (visionModel.trim().isNotEmpty) return visionModel.trim();
        final candidate = modelsForScene(scene);
        return candidate.isNotEmpty ? candidate.first.id : '';
      case AICapabilityType.speech:
        if (audioModel.trim().isNotEmpty) return audioModel.trim();
        final candidate = modelsForScene(scene);
        return candidate.isNotEmpty ? candidate.first.id : '';
    }
  }

  /// Returns a copy pinned to a specific [modelId] for [scene] so legacy
  /// factory methods reading `textModel` / `visionModel` / `audioModel` always
  /// execute against the exact selected model.
  AIServiceProviderConfig withModelForScene(
    AICapabilityType scene,
    String modelId,
  ) {
    final trimmed = modelId.trim();
    if (trimmed.isEmpty) return this;
    return switch (scene) {
      AICapabilityType.chat ||
      AICapabilityType.text =>
        copyWith(textModel: trimmed),
      AICapabilityType.vision => copyWith(visionModel: trimmed),
      AICapabilityType.speech => copyWith(audioModel: trimmed),
    };
  }

  /// 复制并修改
  AIServiceProviderConfig copyWith({
    String? id,
    String? name,
    bool? isBuiltIn,
    String? apiKey,
    String? baseUrl,
    String? textModel,
    String? visionModel,
    String? audioModel,
    String? templateId,
    AIProviderProtocol? protocol,
    List<AIModelEntry>? savedModels,
    DateTime? createdAt,
  }) {
    return AIServiceProviderConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      apiKey: apiKey ?? this.apiKey,
      baseUrl: baseUrl ?? this.baseUrl,
      textModel: textModel ?? this.textModel,
      visionModel: visionModel ?? this.visionModel,
      audioModel: audioModel ?? this.audioModel,
      templateId: templateId ?? this.templateId,
      protocol: protocol ?? this.protocol,
      savedModels: savedModels ?? this.savedModels,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 从 JSON 创建
  factory AIServiceProviderConfig.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final isBuiltIn = json['isBuiltIn'] as bool? ?? false;
    final baseUrl = json['baseUrl'] as String? ?? '';
    final rawProtocol = json['protocol'] as String?;
    AIProviderProtocol protocol;
    if (rawProtocol != null) {
      protocol = AIProviderProtocol.values.firstWhere(
        (p) => p.name == rawProtocol,
        orElse: () => AIProviderProtocol.standardChat,
      );
    } else if (id == onDeviceId) {
      protocol = AIProviderProtocol.onDevice;
    } else if (id == 'zhipu_glm' ||
        (isBuiltIn && baseUrl.toLowerCase().contains('bigmodel.cn'))) {
      protocol = AIProviderProtocol.zhipu;
    } else {
      protocol = AIProviderProtocol.standardChat;
    }

    final rawModels = json['savedModels'] as List?;
    final parsedModels = rawModels == null
        ? const <AIModelEntry>[]
        : rawModels
            .whereType<Map>()
            .map((m) => AIModelEntry.fromJson(Map<String, dynamic>.from(m)))
            .where((m) => m.id.isNotEmpty)
            .toList(growable: false);

    return AIServiceProviderConfig(
      id: id,
      name: json['name'] as String,
      isBuiltIn: isBuiltIn,
      apiKey: json['apiKey'] as String? ?? '',
      baseUrl: baseUrl,
      textModel: json['textModel'] as String? ?? '',
      visionModel: json['visionModel'] as String? ?? '',
      audioModel: json['audioModel'] as String? ?? '',
      templateId: json['templateId'] as String?,
      protocol: protocol,
      savedModels: parsedModels,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  /// 转换为 JSON（保留旧字段，向后兼容）
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isBuiltIn': isBuiltIn,
      'apiKey': apiKey,
      'baseUrl': baseUrl,
      'textModel': textModel,
      'visionModel': visionModel,
      'audioModel': audioModel,
      if (templateId != null && templateId!.isNotEmpty)
        'templateId': templateId,
      'protocol': protocol.name,
      if (savedModels.isNotEmpty)
        'savedModels': savedModels.map((m) => m.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  String toString() => 'AIServiceProviderConfig(id: $id, name: $name)';
}

/// AI 能力绑定配置
///
/// 存储四种场景（AI 聊天、文字记账、图片记账、语音转文字）分别使用哪个服务商和模型。
class AICapabilityBinding {
  /// AI 聊天使用的服务商 ID（null 表示尚未从旧版迁移，回退到 textProviderId）
  final String? chatProviderId;

  /// AI 聊天使用的具体模型 ID（可为空，为空时取服务商默认文本模型）
  final String? chatModelId;

  /// 文字记账使用的服务商 ID
  final String? textProviderId;

  /// 文字记账使用的具体模型 ID
  final String? textModelId;

  /// 图片记账使用的服务商 ID
  final String? visionProviderId;

  /// 图片记账使用的具体模型 ID
  final String? visionModelId;

  /// 语音转文字使用的服务商 ID
  final String? speechProviderId;

  /// 语音转文字使用的具体模型 ID
  final String? speechModelId;

  const AICapabilityBinding({
    this.chatProviderId,
    this.chatModelId,
    this.textProviderId,
    this.textModelId,
    this.visionProviderId,
    this.visionModelId,
    this.speechProviderId,
    this.speechModelId,
  });

  /// 默认绑定（全部使用智谱GLM）
  static const AICapabilityBinding defaultBinding = AICapabilityBinding(
    chatProviderId: 'zhipu_glm',
    textProviderId: 'zhipu_glm',
    visionProviderId: 'zhipu_glm',
    speechProviderId: 'zhipu_glm',
  );

  String? providerIdFor(AICapabilityType type) => switch (type) {
        AICapabilityType.chat => chatProviderId ?? textProviderId,
        AICapabilityType.text => textProviderId,
        AICapabilityType.vision => visionProviderId,
        AICapabilityType.speech => speechProviderId,
      };

  String? modelIdFor(AICapabilityType type) => switch (type) {
        AICapabilityType.chat =>
          chatProviderId != null ? chatModelId : textModelId,
        AICapabilityType.text => textModelId,
        AICapabilityType.vision => visionModelId,
        AICapabilityType.speech => speechModelId,
      };

  /// 复制并修改
  AICapabilityBinding copyWith({
    String? chatProviderId,
    String? chatModelId,
    bool clearChatModelId = false,
    String? textProviderId,
    String? textModelId,
    bool clearTextModelId = false,
    String? visionProviderId,
    String? visionModelId,
    bool clearVisionModelId = false,
    String? speechProviderId,
    String? speechModelId,
    bool clearSpeechModelId = false,
  }) {
    return AICapabilityBinding(
      chatProviderId: chatProviderId ?? this.chatProviderId,
      chatModelId: clearChatModelId ? null : (chatModelId ?? this.chatModelId),
      textProviderId: textProviderId ?? this.textProviderId,
      textModelId: clearTextModelId ? null : (textModelId ?? this.textModelId),
      visionProviderId: visionProviderId ?? this.visionProviderId,
      visionModelId:
          clearVisionModelId ? null : (visionModelId ?? this.visionModelId),
      speechProviderId: speechProviderId ?? this.speechProviderId,
      speechModelId:
          clearSpeechModelId ? null : (speechModelId ?? this.speechModelId),
    );
  }

  AICapabilityBinding withSceneSelection(
    AICapabilityType type, {
    required String providerId,
    String? modelId,
  }) {
    final normalizedModel =
        (modelId != null && modelId.trim().isNotEmpty) ? modelId.trim() : null;
    return switch (type) {
      AICapabilityType.chat => copyWith(
          chatProviderId: providerId,
          chatModelId: normalizedModel,
          clearChatModelId: normalizedModel == null,
        ),
      AICapabilityType.text => copyWith(
          textProviderId: providerId,
          textModelId: normalizedModel,
          clearTextModelId: normalizedModel == null,
        ),
      AICapabilityType.vision => copyWith(
          visionProviderId: providerId,
          visionModelId: normalizedModel,
          clearVisionModelId: normalizedModel == null,
        ),
      AICapabilityType.speech => copyWith(
          speechProviderId: providerId,
          speechModelId: normalizedModel,
          clearSpeechModelId: normalizedModel == null,
        ),
    };
  }

  /// 从 JSON 创建
  factory AICapabilityBinding.fromJson(Map<String, dynamic> json) {
    return AICapabilityBinding(
      chatProviderId: json['chatProviderId'] as String?,
      chatModelId: json['chatModelId'] as String?,
      textProviderId: json['textProviderId'] as String?,
      textModelId: json['textModelId'] as String?,
      visionProviderId: json['visionProviderId'] as String?,
      visionModelId: json['visionModelId'] as String?,
      speechProviderId: json['speechProviderId'] as String?,
      speechModelId: json['speechModelId'] as String?,
    );
  }

  /// 转换为 JSON
  Map<String, dynamic> toJson() {
    return {
      if (chatProviderId != null) 'chatProviderId': chatProviderId,
      if (chatModelId != null) 'chatModelId': chatModelId,
      'textProviderId': textProviderId,
      if (textModelId != null) 'textModelId': textModelId,
      'visionProviderId': visionProviderId,
      if (visionModelId != null) 'visionModelId': visionModelId,
      'speechProviderId': speechProviderId,
      if (speechModelId != null) 'speechModelId': speechModelId,
    };
  }
}

/// Resolved provider + concrete model snapshot for a single scene or request.
class ResolvedAIModelSelection {
  const ResolvedAIModelSelection({
    required this.scene,
    required this.provider,
    required this.modelId,
    this.modelEntry,
  });

  final AICapabilityType scene;
  final AIServiceProviderConfig provider;
  final String modelId;
  final AIModelEntry? modelEntry;

  bool get isOnDevice => provider.isOnDevice;
  bool get isLegacyUnavailable => provider.isLegacyUnavailable;
  bool get isValid => provider.isValid && modelId.trim().isNotEmpty;

  String get displayName {
    final entryName = modelEntry?.displayName.trim() ?? '';
    if (entryName.isNotEmpty) return entryName;
    if (modelId.trim().isNotEmpty) return modelId.trim();
    return provider.name;
  }

  /// Provider config with the scene's model field pinned to [modelId].
  AIServiceProviderConfig get pinnedConfig =>
      provider.withModelForScene(scene, modelId);
}

/// Summary of the two-stage voice bookkeeping pipeline for UI transparency.
class SpeechPipelineInfo {
  const SpeechPipelineInfo({
    required this.speech,
    required this.textExtraction,
  });

  final ResolvedAIModelSelection speech;
  final ResolvedAIModelSelection textExtraction;

  bool get allOnDevice => speech.isOnDevice && textExtraction.isOnDevice;
}

/// AI 场景 / 能力类型
enum AICapabilityType {
  /// AI 聊天（对话、追问、复盘及对话内记账）
  chat,

  /// 文字记账（快捷文字、通知提取、语音转写后提取）
  text,

  /// 图片记账（拍照、截图、相册识别）
  vision,

  /// 语音转文字（录音转写，随后交给文字记账模型）
  speech,
}

extension AICapabilityTypeExtension on AICapabilityType {
  String get displayName {
    switch (this) {
      case AICapabilityType.chat:
        return 'AI 聊天';
      case AICapabilityType.text:
        return '文字记账';
      case AICapabilityType.vision:
        return '图片记账';
      case AICapabilityType.speech:
        return '语音转文字';
    }
  }

  String get icon {
    switch (this) {
      case AICapabilityType.chat:
        return '🤖';
      case AICapabilityType.text:
        return '💬';
      case AICapabilityType.vision:
        return '🖼️';
      case AICapabilityType.speech:
        return '🎤';
    }
  }
}
