import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../agent/runtime/shared_preferences_agent_execution_settings_store.dart';
import '../../services/ai/ai_chat_request_options.dart';
import '../../services/system/logger_service.dart';
import '../local/on_device_model.dart';
import '../privacy/ai_privacy_consent.dart';
import 'ai_constants.dart';
import 'ai_model_discovery_service.dart';
import 'ai_provider_config.dart';

/// AI 服务商管理服务
///
/// 管理多个服务商配置、四场景能力绑定、本机模型覆写与同步边界。
class AIProviderManager {
  static const String _tag = 'AIProviderManager';
  static const String _keyProviders = 'ai_providers_v2';
  static const String _keyBinding = 'ai_capability_binding_v2';
  static const String _keyOnDeviceChat = 'ai_chat_on_device_v1';
  static const String _keyOnDeviceText = 'ai_text_on_device_v1';
  static const String _keyOnDeviceVision = 'ai_vision_on_device_v1';
  static const String _keyOnDeviceSpeech = 'ai_speech_on_device_v1';
  static const String _keyChatRouteMigrated = 'ai_chat_route_migrated_v1';
  static const Set<String> _validThinkingModes = {
    'off',
    'followModel',
    'on',
  };
  static const Set<String> _validThinkingEfforts = {
    'low',
    'high',
    'max',
  };
  static final _textScopeKey = Object();
  static final _chatRequestScope = Object();

  static AIServiceProviderConfig get onDeviceConfig =>
      AIServiceProviderConfig.onDevice(OnDeviceModel.shared.name,
          additionalModels:
              OnDeviceModel.models.skip(1).map((model) => model.name),
          vision: OnDeviceModel.shared.projector?.supported == true,
          audioModel: OnDeviceModel.speechModel.supported
              ? OnDeviceModel.speechDisplayName
              : '');

  static String _onDeviceBindingKey(AICapabilityType type) => switch (type) {
        AICapabilityType.chat => _keyOnDeviceChat,
        AICapabilityType.text => _keyOnDeviceText,
        AICapabilityType.vision => _keyOnDeviceVision,
        AICapabilityType.speech => _keyOnDeviceSpeech,
      };

  static Future<bool> isOnDeviceChatSelected() =>
      isOnDeviceSelected(AICapabilityType.chat);

  static Future<bool> isOnDeviceTextSelected() =>
      isOnDeviceSelected(AICapabilityType.text);

  static Future<bool> hasOnDeviceBinding() async {
    await ensureChatSceneMigrated();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnDeviceChat) == true ||
        prefs.getBool(_keyOnDeviceText) == true ||
        prefs.getBool(_keyOnDeviceVision) == true ||
        prefs.getBool(_keyOnDeviceSpeech) == true;
  }

  static Future<bool> isOnDeviceSelected(AICapabilityType type) async {
    if (type == AICapabilityType.chat) {
      await ensureChatSceneMigrated();
    }
    final key = _onDeviceBindingKey(type);
    return (await SharedPreferences.getInstance()).getBool(key) ?? false;
  }

  // 旧版本只保存本机覆写开关，缺少模型 ID 时继续使用原构建的默认模型。
  static String _deviceModelId(
      SharedPreferences prefs, AICapabilityType scene) {
    if (scene == AICapabilityType.speech) {
      return OnDeviceModel.speechDisplayName;
    }
    return prefs.getString(_modelKey(scene)) ?? OnDeviceModel.shared.name;
  }

  static String _modelKey(AICapabilityType scene) =>
      'ai_${scene.name}_on_device_model_v1';

  static Future<bool> isOnDeviceReady(AICapabilityType type,
      {String? modelId}) async {
    if (type == AICapabilityType.speech) {
      return (modelId == null || modelId == OnDeviceModel.speechDisplayName) &&
          await OnDeviceModel.speechModel.ready();
    }
    final id =
        modelId ?? _deviceModelId(await SharedPreferences.getInstance(), type);
    final model = OnDeviceModel.find(id);
    if (model == null) return false;
    return type == AICapabilityType.vision
        ? model.visionReady()
        : model.ready();
  }

  /// Idempotent one-time upgrade migration from 3-capability binding
  /// (`text`/`vision`/`speech`) to 4-scene binding
  /// (`chat`/`text`/`vision`/`speech`).
  ///
  /// Copies the effective text binding (including device-local
  /// `ai_text_on_device_v1`) into `chat` so upgraded users retain their
  /// existing behavior until they explicitly switch `chat` elsewhere, without
  /// triggering a noisy cloud sync push.
  static Future<void> ensureChatSceneMigrated() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyChatRouteMigrated) == true) {
      return;
    }

    final rawBinding = prefs.getString(_keyBinding);
    if (rawBinding != null && rawBinding.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawBinding);
        if (decoded is Map<String, dynamic>) {
          final binding = AICapabilityBinding.fromJson(decoded);
          if (binding.chatProviderId == null &&
              binding.textProviderId != null) {
            final migrated = binding.copyWith(
              chatProviderId: binding.textProviderId,
              chatModelId: binding.textModelId,
            );
            await prefs.setString(_keyBinding, jsonEncode(migrated.toJson()));
          }
        }
      } catch (e, st) {
        logger.warning(_tag, '聊天场景迁移解析绑定失败: $e', st);
      }
    }

    if (prefs.getBool(_keyOnDeviceText) == true &&
        !prefs.containsKey(_keyOnDeviceChat)) {
      final model = prefs.getString(_modelKey(AICapabilityType.text));
      if (model != null) {
        await prefs.setString(_modelKey(AICapabilityType.chat), model);
      }
      await prefs.setBool(_keyOnDeviceChat, true);
    }

    await prefs.setBool(_keyChatRouteMigrated, true);
  }

  /// Locks a chat request's execution options (model selection, thinking mode,
  /// history boundary, generation options) in the current Dart [Zone] so tool
  /// rounds, summaries, and fallbacks cannot leak to another provider/model.
  static Future<T> withChatRequest<T>(
    AiChatRequestOptions options,
    Future<T> Function() action,
  ) {
    final zoneValues = <Object?, Object?>{
      _chatRequestScope: options,
      if (options.selection != null)
        _textScopeKey: (config: options.selection!.pinnedConfig),
    };
    return runZoned(action, zoneValues: zoneValues);
  }

  /// Active chat request options pinned in the current [Zone], if any.
  static AiChatRequestOptions? get currentChatRequestOptions =>
      Zone.current[_chatRequestScope] as AiChatRequestOptions?;

  /// An assistant run can make several text requests, including tool rounds
  /// and extraction. Resolve its binding once so a settings change cannot
  /// redirect its later turns to another provider.
  static Future<T> withTextProvider<T>(Future<T> Function() run) async {
    if (Zone.current[_textScopeKey] != null) return run();
    final selection = await resolveSceneSelection(AICapabilityType.text);
    return runZoned(
      run,
      zoneValues: {_textScopeKey: (config: selection?.pinnedConfig)},
    );
  }

  static ({AIServiceProviderConfig? config})? get _textScope =>
      Zone.current[_textScopeKey] as ({AIServiceProviderConfig? config})?;

  static bool isOnDeviceTextRequest() =>
      _textScope?.config?.isOnDevice ??
      currentChatRequestOptions?.selection?.isOnDevice ??
      false;

  /// 全局回调:任何改了 providers / binding / custom_prompt 的地方都会打到这里,
  /// sync_providers 启动时注入一个"推送 AI 配置到 server"的实现,就能把变更
  /// 无感同步到另一台设备 + web。fire-and-forget,不抛。
  static void Function()? onConfigChanged;

  /// 保存自定义提示词。跟 providers/binding 同套路,走统一的 onConfigChanged。
  static Future<void> saveCustomPrompt(String prompt) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ai_custom_prompt', prompt);
    try {
      onConfigChanged?.call();
    } catch (e, st) {
      logger.warning(_tag, 'onConfigChanged 触发失败: $e', st);
    }
  }

  /// 生成简单的唯一ID
  static String _generateId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(999999).toString().padLeft(6, '0');
    return 'provider_${timestamp}_$random';
  }

  /// 获取所有服务商配置
  static Future<List<AIServiceProviderConfig>> getProviders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyProviders);

    if (jsonStr == null || jsonStr.isEmpty) {
      // 首次使用，尝试从旧配置迁移
      await migrateFromOldConfig();

      // 迁移后重新读取
      final migratedStr = prefs.getString(_keyProviders);
      if (migratedStr == null || migratedStr.isEmpty) {
        // 如果迁移后仍为空，初始化默认服务商
        final defaultProviders = [AIServiceProviderConfig.zhipuDefault];
        await _saveProviders(defaultProviders);
        return defaultProviders;
      }
      // 迁移成功，继续解析
      return _parseProviders(migratedStr);
    }

    return _parseProviders(jsonStr);
  }

  /// 解析服务商配置 JSON
  static Future<List<AIServiceProviderConfig>> _parseProviders(
      String jsonStr) async {
    try {
      final jsonList = jsonDecode(jsonStr) as List;
      var providers = jsonList
          .map((e) =>
              AIServiceProviderConfig.fromJson(e as Map<String, dynamic>))
          .where((provider) => !provider.isOnDevice)
          .toList();

      // 确保智谱GLM始终存在
      if (!providers.any((p) => p.id == 'zhipu_glm')) {
        providers.insert(0, AIServiceProviderConfig.zhipuDefault);
        await _saveProviders(providers);
      }

      // 修复：如果智谱GLM的API Key为空，尝试从旧配置读取
      final zhipuIndex = providers.indexWhere((p) => p.id == 'zhipu_glm');
      if (zhipuIndex >= 0 && providers[zhipuIndex].apiKey.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final oldApiKey = prefs.getString('ai_glm_api_key') ?? '';
        if (oldApiKey.isNotEmpty) {
          logger.info(_tag, '从旧配置恢复智谱API Key');
          providers[zhipuIndex] = providers[zhipuIndex].copyWith(
            apiKey: oldApiKey,
            textModel: prefs.getString('ai_glm_model') ??
                providers[zhipuIndex].textModel,
            visionModel: prefs.getString('ai_glm_vision_model') ??
                providers[zhipuIndex].visionModel,
            audioModel: prefs.getString('ai_glm_audio_model') ??
                providers[zhipuIndex].audioModel,
          );
          await _saveProviders(providers);
        }
      }

      return providers;
    } catch (e, st) {
      logger.error(_tag, '解析服务商配置失败', e, st);
      return [AIServiceProviderConfig.zhipuDefault];
    }
  }

  /// 获取当前发行目录中受限、保留原配置但不可用的历史服务商列表。
  static Future<List<AIServiceProviderConfig>>
      getLegacyUnavailableProviders() async {
    final providers = await getProviders();
    return providers
        .where((provider) => provider.isLegacyUnavailable)
        .toList(growable: false);
  }

  /// 获取单个服务商配置
  static Future<AIServiceProviderConfig?> getProvider(String id) async {
    final providers = await getProviders();
    try {
      return providers.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 添加服务商
  static Future<AIServiceProviderConfig> addProvider({
    required String name,
    required String apiKey,
    required String baseUrl,
    String textModel = '',
    String visionModel = '',
    String audioModel = '',
    String? templateId,
    AIProviderProtocol? protocol,
    List<AIModelEntry> savedModels = const <AIModelEntry>[],
  }) async {
    final providers = await getProviders();

    final newProvider = AIServiceProviderConfig(
      id: _generateId(),
      name: name,
      isBuiltIn: false,
      apiKey: apiKey,
      baseUrl: baseUrl,
      textModel: textModel,
      visionModel: visionModel,
      audioModel: audioModel,
      templateId: templateId,
      protocol: protocol,
      savedModels: savedModels,
      createdAt: DateTime.now(),
    );

    providers.add(newProvider);
    await _saveProviders(providers);

    logger.info(_tag, '添加服务商: ${newProvider.name}');
    return newProvider;
  }

  /// 直接添加服务商配置（保留原始 ID，用于配置导入）
  static Future<void> addProviderWithConfig(
      AIServiceProviderConfig provider) async {
    if (provider.isOnDevice) return;
    final providers = await getProviders();
    providers.add(provider);
    await _saveProviders(providers);
    logger.info(_tag, '导入服务商: ${provider.name} (ID: ${provider.id})');
  }

  /// 更新服务商
  ///
  /// 若地址、密钥或模型清单发生变化，自动清理该服务商的本机模型发现与测速缓存；
  /// 若接口地址变更，同时撤销旧接收地址的单场景隐私授权。
  static Future<void> updateProvider(AIServiceProviderConfig provider) async {
    final providers = await getProviders();
    final index = providers.indexWhere((p) => p.id == provider.id);

    if (index >= 0) {
      final previous = providers[index];
      final baseUrlChanged =
          previous.baseUrl.trim() != provider.baseUrl.trim();
      final apiKeyChanged = previous.apiKey != provider.apiKey;
      final modelsChanged = previous.textModel != provider.textModel ||
          previous.visionModel != provider.visionModel ||
          previous.audioModel != provider.audioModel ||
          jsonEncode(previous.savedModels.map((m) => m.toJson()).toList()) !=
              jsonEncode(provider.savedModels.map((m) => m.toJson()).toList());

      providers[index] = provider;
      await _saveProviders(providers);

      if (baseUrlChanged || apiKeyChanged || modelsChanged) {
        await AIModelDiscoveryService.clearCacheForProvider(provider.id);
      }
      if (baseUrlChanged) {
        await AiPrivacyConsentStore.revokeForProvider(provider.id);
      }

      await _clearStaleModelBindingsForProvider(provider);

      logger.info(_tag, '更新服务商: ${provider.name}');
    }
  }

  static Future<void> _clearStaleModelBindingsForProvider(
    AIServiceProviderConfig provider,
  ) async {
    final binding = await getCapabilityBinding();
    var updated = binding;
    var needUpdate = false;

    bool isModelStale(AICapabilityType scene, String? modelId) {
      final trimmed = modelId?.trim() ?? '';
      if (trimmed.isEmpty) return false;
      final matched = provider.findSavedModel(trimmed);
      return matched == null || !matched.supportsScene(scene);
    }

    if (binding.chatProviderId == provider.id &&
        isModelStale(AICapabilityType.chat, binding.chatModelId)) {
      updated = updated.copyWith(clearChatModelId: true);
      needUpdate = true;
    }
    if (binding.textProviderId == provider.id &&
        isModelStale(AICapabilityType.text, binding.textModelId)) {
      updated = updated.copyWith(clearTextModelId: true);
      needUpdate = true;
    }
    if (binding.visionProviderId == provider.id &&
        isModelStale(AICapabilityType.vision, binding.visionModelId)) {
      updated = updated.copyWith(clearVisionModelId: true);
      needUpdate = true;
    }
    if (binding.speechProviderId == provider.id &&
        isModelStale(AICapabilityType.speech, binding.speechModelId)) {
      updated = updated.copyWith(clearSpeechModelId: true);
      needUpdate = true;
    }

    if (needUpdate) {
      await saveCapabilityBinding(updated);
    }
  }

  /// 删除服务商（允许删除所有非内置服务商）
  static Future<bool> deleteProvider(String id) async {
    final providers = await getProviders();
    final index = providers.indexWhere((p) => p.id == id);
    if (index < 0) {
      logger.warning(_tag, '服务商不存在，无法删除: $id');
      return false;
    }
    final provider = providers[index];

    // 内置服务商不可删除
    if (provider.isBuiltIn) {
      logger.warning(_tag, '无法删除内置服务商');
      return false;
    }

    providers.removeAt(index);
    await _saveProviders(providers);

    // 清理本机缓存的发现目录、测速诊断与单场景隐私授权
    await AIModelDiscoveryService.clearCacheForProvider(id);
    await AiPrivacyConsentStore.revokeForProvider(
      id,
      requireReconfirm: false,
    );

    // 如果删除的服务商正在使用，清理对应场景绑定
    final binding = await getCapabilityBinding();
    var needUpdate = false;
    var newBinding = binding;

    if (binding.chatProviderId == id) {
      newBinding = newBinding.copyWith(
        chatProviderId: 'zhipu_glm',
        clearChatModelId: true,
      );
      needUpdate = true;
    }
    if (binding.textProviderId == id) {
      newBinding = newBinding.copyWith(
        textProviderId: 'zhipu_glm',
        clearTextModelId: true,
      );
      needUpdate = true;
    }
    if (binding.visionProviderId == id) {
      newBinding = newBinding.copyWith(
        visionProviderId: 'zhipu_glm',
        clearVisionModelId: true,
      );
      needUpdate = true;
    }
    if (binding.speechProviderId == id) {
      newBinding = newBinding.copyWith(
        speechProviderId: 'zhipu_glm',
        clearSpeechModelId: true,
      );
      needUpdate = true;
    }

    if (needUpdate) {
      await saveCapabilityBinding(newBinding);
    }

    logger.info(_tag, '删除服务商: ${provider.name}');
    return true;
  }

  /// 检查四场景当前生效绑定中，哪些场景引用了指定 [providerId]
  /// （若提供 [modelId]，则进一步按模型 ID 过滤）。
  ///
  /// - 检查移除单个模型（[modelId] 非空）或 [ignoreUnconfigured] 为真时，若该服务商尚未有效配置
  ///   （例如全新安装未填 API Key 的默认 `zhipu_glm`），直接返回空列表不阻断模型整理。
  /// - 若传入 [draftProvider] 且某场景为隐式默认模型（`binding.modelIdFor(scene)` 为空），
  ///   且移除 [modelId] 后 [draftProvider.effectiveModels] 中仍有其他支持该场景的模型，
  ///   则允许移除旧默认模型而不拦截。
  static Future<List<AICapabilityType>> scenesUsingProvider(
    String providerId, {
    String? modelId,
    AIServiceProviderConfig? draftProvider,
    bool ignoreUnconfigured = false,
  }) async {
    final binding = await getEffectiveCapabilityBinding();
    final normalizedModel = modelId?.trim();
    final checkingSpecificModel =
        normalizedModel != null && normalizedModel.isNotEmpty;

    AIServiceProviderConfig? savedProvider;
    if (checkingSpecificModel || ignoreUnconfigured) {
      savedProvider = providerId == AIServiceProviderConfig.onDeviceId
          ? onDeviceConfig
          : await getProvider(providerId);
    }
    final provider = draftProvider ?? savedProvider;

    if (checkingSpecificModel || ignoreUnconfigured) {
      if (provider == null || !provider.isValid) {
        return const <AICapabilityType>[];
      }
      if (savedProvider != null && !savedProvider.isValid) {
        return const <AICapabilityType>[];
      }
    }

    final affected = <AICapabilityType>[];
    for (final scene in AICapabilityType.values) {
      if (binding.providerIdFor(scene) != providerId) continue;
      if (checkingSpecificModel) {
        final explicitModel = binding.modelIdFor(scene)?.trim();
        final hasExplicitModel =
            explicitModel != null && explicitModel.isNotEmpty;
        final resolvedModel = hasExplicitModel
            ? explicitModel
            : (provider?.modelIdForScene(scene) ?? '');
        if (resolvedModel != normalizedModel) continue;
        if (!hasExplicitModel && draftProvider != null) {
          final hasAlternative = draftProvider.effectiveModels.any(
            (entry) =>
                entry.id != normalizedModel && entry.supportsScene(scene),
          );
          if (hasAlternative) continue;
        }
      }
      affected.add(scene);
    }
    return affected;
  }

  /// 保存服务商列表
  static Future<void> _saveProviders(
      List<AIServiceProviderConfig> providers) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(providers.map((p) => p.toJson()).toList());
    await prefs.setString(_keyProviders, jsonStr);
    try {
      onConfigChanged?.call();
    } catch (e, st) {
      logger.warning(_tag, 'onConfigChanged 触发失败: $e', st);
    }
  }

  /// 获取能力绑定配置
  static Future<AICapabilityBinding> getCapabilityBinding() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyBinding);

    if (jsonStr == null || jsonStr.isEmpty) {
      return AICapabilityBinding.defaultBinding;
    }

    try {
      final json = jsonDecode(jsonStr) as Map<String, dynamic>;
      return AICapabilityBinding.fromJson(json);
    } catch (e, st) {
      logger.error(_tag, '解析能力绑定失败', e, st);
      return AICapabilityBinding.defaultBinding;
    }
  }

  /// 保存能力绑定配置。保存后触发 onConfigChanged,把当前 AI 全量配置推到 server。
  static Future<void> saveCapabilityBinding(AICapabilityBinding binding) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(binding.toJson());
    if (!await prefs.setString(_keyBinding, jsonStr)) {
      await prefs.reload();
      throw StateError('Could not save the AI capability binding');
    }
    logger.info(
      _tag,
      '保存能力绑定: chat=${binding.chatProviderId}(${binding.chatModelId}), '
      'text=${binding.textProviderId}(${binding.textModelId}), '
      'vision=${binding.visionProviderId}(${binding.visionModelId}), '
      'speech=${binding.speechProviderId}(${binding.speechModelId})',
    );
    try {
      onConfigChanged?.call();
    } catch (e, st) {
      logger.warning(_tag, 'onConfigChanged 触发失败: $e', st);
    }
  }

  /// 当前 AI 配置的完整 snapshot,用于推给 server 同步到另一端。
  /// 包括 providers / binding / custom_prompt / strategy / 开关、语音设置与模型思考偏好。
  ///
  /// 严格不包含本机独有状态：本机模型覆写 (`ai_*_on_device_v1`)、单场景隐私授权、
  /// 模型发现缓存、测速诊断缓存、聊天后台任务，以及执行深度/历史窗口/生成选项。
  static Future<Map<String, dynamic>> snapshotForSync() async {
    final prefs = await SharedPreferences.getInstance();
    final providers = await getProviders();
    final binding = await getCapabilityBinding();
    final snapshot = <String, dynamic>{
      'providers': providers.map((p) => p.toJson()).toList(),
      'binding': binding.toJson(),
      'custom_prompt': prefs.getString('ai_custom_prompt') ?? '',
      'strategy': prefs.getString('ai_strategy') ?? '',
      'bill_extraction_enabled':
          prefs.getBool('ai_bill_extraction_enabled') ?? false,
      'use_vision': prefs.getBool('ai_use_vision') ?? false,
    };
    // 语音设置仅在本机曾显式配置时才携带。server 端 ai_config 是整包替换,
    // 若未设置端携带空值回推,会清空他机在 server 上配好的语音设置。
    if (prefs.containsKey(AIConstants.keyVoiceTriggerMode)) {
      snapshot['voice_trigger_mode'] =
          prefs.getString(AIConstants.keyVoiceTriggerMode);
    }
    if (prefs.containsKey(AIConstants.keyVoiceSilenceTimeoutMs)) {
      snapshot['voice_silence_timeout_ms'] =
          prefs.getInt(AIConstants.keyVoiceSilenceTimeoutMs);
    }
    // 模型思考偏好仅在本机曾显式配置且为合法枚举时才携带，
    // 避免未配置端回推覆盖他机在 server 上配好的思考偏好。
    final thinking = <String, dynamic>{};
    if (prefs.containsKey(
      SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
    )) {
      final mode = prefs.getString(
        SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
      );
      if (mode != null && _validThinkingModes.contains(mode)) {
        thinking['thinkingMode'] = mode;
      }
    }
    if (prefs.containsKey(
      SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
    )) {
      final effort = prefs.getString(
        SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
      );
      if (effort != null && _validThinkingEfforts.contains(effort)) {
        thinking['thinkingEffort'] = effort;
      }
    }
    if (prefs.containsKey(
      SharedPreferencesAgentExecutionSettingsStore.bookkeepingThinkingModeKey,
    )) {
      final bookkeepingMode = prefs.getString(
        SharedPreferencesAgentExecutionSettingsStore.bookkeepingThinkingModeKey,
      );
      if (bookkeepingMode != null &&
          _validThinkingModes.contains(bookkeepingMode)) {
        thinking['bookkeepingThinkingMode'] = bookkeepingMode;
      }
    }
    if (thinking.isNotEmpty) {
      snapshot['thinking'] = thinking;
    }
    return snapshot;
  }

  /// 把 server /profile/me 返回的 ai_config dict 落到本地 SharedPreferences。
  /// 只改跟 server 不同的字段,避免 saveXxx 回调再次触发 onConfigChanged 循环。
  ///
  /// 保留远端下发的所有服务商配置（含国内版不可用的历史配置，不删除不改写），
  /// 且绝不覆盖本机独有的 on-device 覆写标记。
  static Future<void> applyFromServer(Map<String, dynamic> config) async {
    final prefs = await SharedPreferences.getInstance();

    // providers(比较序列化后的 string,简单又稳)
    final rawProviders = config['providers'];
    if (rawProviders is List) {
      final previousById = <String, AIServiceProviderConfig>{};
      final existingStr = prefs.getString(_keyProviders);
      if (existingStr != null && existingStr.isNotEmpty) {
        try {
          final existingList = jsonDecode(existingStr) as List;
          for (final item in existingList.whereType<Map>()) {
            final parsed = AIServiceProviderConfig.fromJson(
              Map<String, dynamic>.from(item),
            );
            previousById[parsed.id] = parsed;
          }
        } catch (_) {}
      }

      final sanitized = rawProviders
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .where((m) => m['id'] != AIServiceProviderConfig.onDeviceId)
          .toList();
      final jsonStr = jsonEncode(sanitized);
      if (prefs.getString(_keyProviders) != jsonStr) {
        await prefs.setString(_keyProviders, jsonStr);
        for (final item in sanitized) {
          try {
            final incoming = AIServiceProviderConfig.fromJson(item);
            final previous = previousById[incoming.id];
            if (previous == null) {
              await AiPrivacyConsentStore.revokeForProvider(incoming.id);
            } else {
              final urlChanged =
                  previous.baseUrl.trim() != incoming.baseUrl.trim();
              final keyChanged = previous.apiKey != incoming.apiKey;
              if (urlChanged || keyChanged) {
                await AIModelDiscoveryService.clearCacheForProvider(
                  incoming.id,
                );
              }
              if (urlChanged) {
                await AiPrivacyConsentStore.revokeForProvider(incoming.id);
              }
            }
          } catch (_) {}
        }
      }
    }

    final rawBinding = config['binding'];
    if (rawBinding is Map) {
      final normalized = Map<String, dynamic>.from(rawBinding);
      final jsonStr = jsonEncode(normalized);
      if (prefs.getString(_keyBinding) != jsonStr) {
        await prefs.setString(_keyBinding, jsonStr);
      }
    }

    final prompt = config['custom_prompt'] as String?;
    if (prompt != null && prefs.getString('ai_custom_prompt') != prompt) {
      await prefs.setString('ai_custom_prompt', prompt);
    }

    final strategy = config['strategy'] as String?;
    if (strategy != null &&
        strategy.isNotEmpty &&
        prefs.getString('ai_strategy') != strategy) {
      await prefs.setString('ai_strategy', strategy);
    }

    final billEnabled = config['bill_extraction_enabled'] as bool?;
    if (billEnabled != null &&
        prefs.getBool('ai_bill_extraction_enabled') != billEnabled) {
      await prefs.setBool('ai_bill_extraction_enabled', billEnabled);
    }

    final useVision = config['use_vision'] as bool?;
    if (useVision != null && prefs.getBool('ai_use_vision') != useVision) {
      await prefs.setBool('ai_use_vision', useVision);
    }

    // 语音触发方式 / 静音阈值（仅当与本地不同才写，避免触发同步回环）
    final voiceTriggerMode = config['voice_trigger_mode'] as String?;
    if (voiceTriggerMode != null &&
        voiceTriggerMode.isNotEmpty &&
        prefs.getString(AIConstants.keyVoiceTriggerMode) != voiceTriggerMode) {
      await prefs.setString(AIConstants.keyVoiceTriggerMode, voiceTriggerMode);
    }
    final voiceSilenceTimeout =
        (config['voice_silence_timeout_ms'] as num?)?.toInt();
    if (voiceSilenceTimeout != null &&
        prefs.getInt(AIConstants.keyVoiceSilenceTimeoutMs) !=
            voiceSilenceTimeout) {
      await prefs.setInt(
          AIConstants.keyVoiceSilenceTimeoutMs, voiceSilenceTimeout);
    }

    // 模型思考偏好（仅接收合法枚举且与本地不同才写，避免触发同步回环）
    final rawThinking = config['thinking'];
    if (rawThinking is Map) {
      final thinkingMode = rawThinking['thinkingMode'];
      if (thinkingMode is String &&
          _validThinkingModes.contains(thinkingMode) &&
          prefs.getString(
                SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
              ) !=
              thinkingMode) {
        await prefs.setString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingModeKey,
          thinkingMode,
        );
      }
      final thinkingEffort = rawThinking['thinkingEffort'];
      if (thinkingEffort is String &&
          _validThinkingEfforts.contains(thinkingEffort) &&
          prefs.getString(
                SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
              ) !=
              thinkingEffort) {
        await prefs.setString(
          SharedPreferencesAgentExecutionSettingsStore.thinkingEffortKey,
          thinkingEffort,
        );
      }
      final bookkeepingThinkingMode = rawThinking['bookkeepingThinkingMode'];
      if (bookkeepingThinkingMode is String &&
          _validThinkingModes.contains(bookkeepingThinkingMode) &&
          prefs.getString(
                SharedPreferencesAgentExecutionSettingsStore
                    .bookkeepingThinkingModeKey,
              ) !=
              bookkeepingThinkingMode) {
        await prefs.setString(
          SharedPreferencesAgentExecutionSettingsStore
              .bookkeepingThinkingModeKey,
          bookkeepingThinkingMode,
        );
      }
    }
    logger.info(_tag, 'AI 配置已从 server 应用到本地');
  }

  /// 设置单个场景的服务商和具体模型。
  ///
  /// 选择本机模型时仅保存本机模型 ID 和覆写开关，不覆盖云端绑定、不触发 `onConfigChanged`；
  /// 选择云端模型时更新云端绑定并清除该场景的本机覆写标记。
  static Future<void> setSceneSelection(
    AICapabilityType scene, {
    required String providerId,
    String? modelId,
  }) async {
    await ensureChatSceneMigrated();
    final key = _onDeviceBindingKey(scene);

    if (providerId == AIServiceProviderConfig.onDeviceId) {
      final prefs = await SharedPreferences.getInstance();
      final selected = modelId ?? _deviceModelId(prefs, scene);
      if (!await isOnDeviceReady(scene, modelId: selected)) {
        throw LocalInferenceError.modelUnavailable;
      }
      if (scene != AICapabilityType.speech &&
          !await prefs.setString(_modelKey(scene), selected)) {
        await prefs.reload();
        throw StateError('Could not save the on-device model');
      }
      if (prefs.getBool(key) != true && !await prefs.setBool(key, true)) {
        await prefs.reload();
        throw StateError('Could not save the on-device binding');
      }
      return;
    }

    final binding = await getCapabilityBinding();
    final newBinding = binding.withSceneSelection(
      scene,
      providerId: providerId,
      modelId: modelId,
    );

    await saveCapabilityBinding(newBinding);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(key)) {
      if (!await prefs.remove(key)) {
        await prefs.reload();
        throw StateError('Could not clear the on-device binding');
      }
    }
  }

  /// 设置单个能力的服务商（向后兼容旧版 API，委托至 [setSceneSelection]）
  static Future<void> setCapabilityProvider(
    AICapabilityType type,
    String providerId,
  ) =>
      setSceneSelection(type, providerId: providerId);

  /// 返回结合了本机覆写后的四场景生效绑定。
  static Future<AICapabilityBinding> getEffectiveCapabilityBinding() async {
    await ensureChatSceneMigrated();
    final binding = await getCapabilityBinding();
    final prefs = await SharedPreferences.getInstance();
    // 先保留旧版聊天对文字场景的回退，再独立应用各场景的本机选择。
    var effective = binding.copyWith(
      chatProviderId: binding.providerIdFor(AICapabilityType.chat),
      chatModelId: binding.modelIdFor(AICapabilityType.chat),
      clearChatModelId: binding.modelIdFor(AICapabilityType.chat) == null,
    );
    for (final scene in AICapabilityType.values) {
      if (prefs.getBool(_onDeviceBindingKey(scene)) == true) {
        effective = effective.withSceneSelection(scene,
            providerId: AIServiceProviderConfig.onDeviceId,
            modelId: _deviceModelId(prefs, scene));
      }
    }
    return effective;
  }

  /// 解析单个场景的完整服务商与模型选择快照。
  ///
  /// - 若当前处于 [withChatRequest] 作用域内，`chat` 与 `text` 场景均锁定为该次请求的
  ///   [AiChatRequestOptions.selection]，防止聊天内工具轮或上下文摘要串到其他模型。
  /// - 若当前绑定指向受国内发行目录限制的历史服务商，原样返回带有
  ///   `provider.isLegacyUnavailable == true` 的选择，绝不静默切换。
  static Future<ResolvedAIModelSelection?> resolveSceneSelection(
    AICapabilityType scene,
  ) async {
    final chatOptions = currentChatRequestOptions;
    if (chatOptions?.selection != null &&
        (scene == AICapabilityType.chat || scene == AICapabilityType.text)) {
      return chatOptions!.selection;
    }

    final textScope = _textScope;
    if (scene == AICapabilityType.text && textScope != null) {
      final cfg = textScope.config;
      if (cfg == null) return null;
      final modelId = cfg.modelIdForScene(AICapabilityType.text);
      return ResolvedAIModelSelection(
        scene: AICapabilityType.text,
        provider: cfg,
        modelId: modelId,
        modelEntry: cfg.findSavedModel(modelId),
      );
    }

    await ensureChatSceneMigrated();

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_onDeviceBindingKey(scene)) == true) {
      final cfg = onDeviceConfig;
      final modelId = _deviceModelId(prefs, scene);
      return ResolvedAIModelSelection(
        scene: scene,
        provider: cfg,
        modelId: modelId,
        modelEntry: cfg.findSavedModel(modelId),
      );
    }

    final binding = await getCapabilityBinding();
    final providerId = binding.providerIdFor(scene);
    final preferredModelId = binding.modelIdFor(scene);

    AIServiceProviderConfig? provider;
    if (providerId == null || providerId.isEmpty) {
      provider = AIServiceProviderConfig.zhipuDefault;
    } else {
      provider = await getProvider(providerId);
      if (provider == null && providerId == 'zhipu_glm') {
        provider = AIServiceProviderConfig.zhipuDefault;
      }
    }

    if (provider == null) return null;

    final modelId = provider.modelIdForScene(
      scene,
      preferredModelId: preferredModelId,
    );
    return ResolvedAIModelSelection(
      scene: scene,
      provider: provider,
      modelId: modelId,
      modelEntry: provider.findSavedModel(modelId),
    );
  }

  /// 解析语音记账两段流水线（语音转文字 -> 文字记账提取）。
  static Future<SpeechPipelineInfo?> resolveSpeechPipeline() async {
    final speech = await resolveSceneSelection(AICapabilityType.speech);
    final textExtraction = await resolveSceneSelection(AICapabilityType.text);
    if (speech == null || textExtraction == null) return null;
    return SpeechPipelineInfo(
      speech: speech,
      textExtraction: textExtraction,
    );
  }

  /// 获取指定能力的服务商配置（已钉死该场景选中的具体模型 ID）
  static Future<AIServiceProviderConfig?> getProviderForCapability(
    AICapabilityType type,
  ) async {
    final selection = await resolveSceneSelection(type);
    return selection?.pinnedConfig;
  }

  /// 指定场景是否可用（非受限历史配置；本机需模型已就绪，云端需密钥与模型有效）。
  static Future<bool> isSceneConfigured(AICapabilityType scene) async {
    final selection = await resolveSceneSelection(scene);
    if (selection == null || selection.isLegacyUnavailable) return false;
    if (selection.isOnDevice) {
      return isOnDeviceReady(scene, modelId: selection.modelId);
    }
    return selection.isValid;
  }

  /// 指定能力对应的 provider 是否已配置好(有 apiKey)。
  /// v3.2.1 删 OCR 后,图片/语音记账完全依赖 AI,UI 调用前先检查,未配置直接
  /// 提示用户去 AI 设置页,避免 vision()/speechToText() 内部抛异常用户看不懂。
  static Future<bool> isCapabilityConfigured(AICapabilityType type) =>
      isSceneConfigured(type);

  /// 迁移旧配置到新格式
  static Future<void> migrateFromOldConfig() async {
    final prefs = await SharedPreferences.getInstance();

    // 检查是否已迁移
    if (prefs.containsKey(_keyProviders)) {
      return;
    }

    final hasLegacyData = prefs.containsKey('ai_service_provider') ||
        prefs.containsKey('ai_glm_api_key') ||
        prefs.containsKey('ai_glm_model') ||
        prefs.containsKey('ai_glm_vision_model') ||
        prefs.containsKey('ai_glm_audio_model') ||
        prefs.containsKey('ai_custom_api_key') ||
        prefs.containsKey('ai_custom_base_url');

    if (!hasLegacyData) {
      await prefs.setString(
        _keyProviders,
        jsonEncode([AIServiceProviderConfig.zhipuDefault.toJson()]),
      );
      if (!prefs.containsKey(_keyBinding)) {
        await prefs.setString(
          _keyBinding,
          jsonEncode(AICapabilityBinding.defaultBinding.toJson()),
        );
      }
      return;
    }

    logger.info(_tag, '开始迁移旧配置');

    // 读取旧配置 - 使用 AIConstants 中定义的 key
    final oldProvider = prefs.getString('ai_service_provider') ?? 'zhipuGLM';
    final isCustom = oldProvider == 'custom';

    // 读取智谱 GLM 配置（使用正确的 key）
    final glmApiKey = prefs.getString('ai_glm_api_key') ?? '';
    final glmTextModel = prefs.getString('ai_glm_model') ?? 'glm-4-flash';
    final glmVisionModel =
        prefs.getString('ai_glm_vision_model') ?? 'glm-4v-flash';
    final glmAudioModel = prefs.getString(AIConstants.keyGlmAudioModel) ??
        AIConstants.defaultGlmAudioModel;

    logger.info(_tag, '迁移智谱配置: apiKey=${glmApiKey.isNotEmpty ? "已配置" : "未配置"}');

    final providers = <AIServiceProviderConfig>[
      // 智谱GLM（从旧配置读取 API Key）
      AIServiceProviderConfig.zhipuDefault.copyWith(
        apiKey: glmApiKey,
        textModel: glmTextModel,
        visionModel: glmVisionModel,
        audioModel: glmAudioModel,
      ),
    ];

    // 如果有自定义服务商配置，也迁移过来（使用正确的 key）
    final customApiKey = prefs.getString('ai_custom_api_key') ?? '';
    final customBaseUrl = prefs.getString('ai_custom_base_url') ?? '';
    if (customApiKey.isNotEmpty && customBaseUrl.isNotEmpty) {
      providers.add(AIServiceProviderConfig(
        id: 'custom_migrated',
        name: '自定义服务商',
        apiKey: customApiKey,
        baseUrl: customBaseUrl,
        textModel: prefs.getString('ai_custom_text_model') ?? '',
        visionModel: prefs.getString('ai_custom_vision_model') ?? '',
        audioModel: prefs.getString('ai_custom_audio_model') ?? '',
        createdAt: DateTime.now(),
      ));
      logger.info(_tag, '迁移自定义服务商配置');
    }

    await _saveProviders(providers);

    // 设置能力绑定
    final defaultProviderId =
        isCustom && customApiKey.isNotEmpty ? 'custom_migrated' : 'zhipu_glm';

    await saveCapabilityBinding(AICapabilityBinding(
      chatProviderId: defaultProviderId,
      textProviderId: defaultProviderId,
      visionProviderId: defaultProviderId,
      speechProviderId: defaultProviderId,
    ));

    logger.info(_tag, '配置迁移完成');
  }
}
