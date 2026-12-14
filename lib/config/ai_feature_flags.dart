/// AI 快捷记账、模型浏览器、语音与本地推理功能开关。
///
/// 按仓库规范默认关闭，可在功能验证或配置完成后按需开启。
class AiFeatureFlags {
  AiFeatureFlags._();

  /// 在 `+` 记账编辑器顶部显示 AI 服务商切换与相册/拍照/语音快捷条。
  static const bool enableQuickCaptureBarInEditor = false;

  /// 从 `+` 记账编辑器触发 AI 识别时，回填草稿到编辑器而不是直接落库。
  static const bool enableDraftPrefillFromEditor = false;

  /// 上传小票图片前显示预览与确认弹窗（取消 / 继续添加 / 确认）。
  static const bool enableReceiptConfirmDialog = false;

  /// 在服务商编辑器中显示在线免费/付费/已加载模型浏览列表。
  static const bool enableModelCatalogBrowser = false;

  /// 启用 LM Studio `/api/v0/models` 加载状态感知与局域网本地推理支持。
  static const bool enableLmStudioSupport = false;

  /// 使用 OpenRouter / Gemini `/chat/completions` `input_audio` 兜底语音识别。
  static const bool enableOpenRouterAudioChatFallback = false;

  /// 在 `+` 快捷记账条中启用语音记账按钮。
  static const bool enableVoiceCaptureInEditor = false;

  // ---------------------------------------------------------------------------
  // 后续本地 ML 与语音识别预留开关
  // ---------------------------------------------------------------------------

  /// TODO(voice-a): Android 端侧 `speech_to_text` -> 本地大模型。
  static const bool enableDeviceSttVoice = false;

  /// TODO(voice-b): 局域网本地 Whisper 服务（`faster-whisper` / `whisper.cpp`）。
  static const bool enableLocalWhisperServer = false;

  /// TODO(voice-c): 应用内离线 Whisper（`whisper_flutter_new` + 16kHz WAV）。
  static const bool enableInAppOfflineWhisper = false;

  /// TODO(local-llm): 端侧 Gemma（`flutter_gemma`）+ ML Kit OCR 管线。
  static const bool enableOnDeviceGemma = false;
}
