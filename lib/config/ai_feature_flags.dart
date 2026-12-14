/// AI 快捷记账、模型浏览器与本地推理功能开关。
///
/// 按仓库规范默认关闭，可在功能验证或配置完成后按需开启。
class AiFeatureFlags {
  AiFeatureFlags._();

  /// 在 `+` 记账编辑器顶部显示 AI 服务商切换与相册/拍照快捷条。
  static const bool enableQuickCaptureBarInEditor = false;

  /// 从 `+` 记账编辑器触发 AI 识别时，回填草稿到编辑器而不是直接落库。
  static const bool enableDraftPrefillFromEditor = false;

  /// 上传小票图片前显示预览与确认弹窗（取消 / 继续添加 / 确认）。
  static const bool enableReceiptConfirmDialog = false;

  /// 在服务商编辑器中显示在线免费/付费/已加载模型浏览列表。
  static const bool enableModelCatalogBrowser = false;

  /// 启用 LM Studio `/api/v0/models` 加载状态感知与局域网本地推理支持。
  static const bool enableLmStudioSupport = false;

  /// TODO(local-llm): 端侧 Gemma（`flutter_gemma`）+ ML Kit OCR 管线。
  static const bool enableOnDeviceGemma = false;
}
