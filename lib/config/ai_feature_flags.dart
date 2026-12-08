/// Feature flags for AI quick capture, model catalog, and upcoming local ML.
///
/// Toggle any flag here to enable/disable a capability without removing code.
class AiFeatureFlags {
  AiFeatureFlags._();

  /// Show the AI provider switcher + Gallery/Camera/Voice bar inside the `+`
  /// transaction editor screen.
  static const bool enableQuickCaptureBarInEditor = true;

  /// Prefill the transaction editor form instead of auto-saving when capturing
  /// from inside `TransactionEditorPage`.
  static const bool enableDraftPrefillFromEditor = true;

  /// Show the receipt preview & confirmation dialog (Cancel / Add More / Confirm)
  /// before uploading images to the AI model.
  static const bool enableReceiptConfirmDialog = true;

  /// Show the live Free/Paid/Loaded model browser in `AIProviderEditor`.
  static const bool enableModelCatalogBrowser = true;

  /// Enable LM Studio `/api/v0/models` load-state awareness, auto-load ping,
  /// and local `max_tokens` caps.
  static const bool enableLmStudioSupport = true;

  /// Route OpenRouter / Gemini `/chat/completions` `input_audio` for Speech.
  /// Flagged false until end-to-end voice billing is tested with credits.
  static const bool enableOpenRouterAudioChatFallback = false;

  /// Enable the Voice capture button in the `+` Quick Capture Bar.
  static const bool enableVoiceCaptureInEditor = false;

  // ---------------------------------------------------------------------------
  // Upcoming Local ML, Voice & Home-Screen Widget TODOs
  // ---------------------------------------------------------------------------

  /// Home-screen widget for quick expenses via Camera / Gallery / Voice.
  static const bool enableHomescreenAiWidget = true;

  /// TODO(voice-a): Android on-device `speech_to_text` -> LM Studio / local LLM.
  static const bool enableDeviceSttVoice = false;

  /// TODO(voice-b): Local Whisper server (`faster-whisper` / `whisper.cpp`)
  /// over LAN or `adb reverse tcp:8000`.
  static const bool enableLocalWhisperServer = false;

  /// TODO(voice-c): In-app offline Whisper (`whisper_flutter_new` + 16kHz WAV).
  static const bool enableInAppOfflineWhisper = false;

  /// TODO(local-llm): On-device Gemma (`flutter_gemma`) + ML Kit OCR pipeline.
  static const bool enableOnDeviceGemma = false;
}
