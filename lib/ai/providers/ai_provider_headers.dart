import 'package:uuid/uuid.dart';

import 'ai_provider_config.dart';

extension AIProviderHeaders on AIServiceProviderConfig {
  // OpenCode Console 使用 /inference，兼容原 /zen 地址。
  bool get usesOpenCodeSession {
    final uri = Uri.tryParse(baseUrl.trim());
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host == 'opencode.ai' &&
        uri.port == 443 &&
        uri.userInfo.isEmpty &&
        const {'inference', 'zen'}.contains(uri.pathSegments.firstOrNull);
  }

  /// 聊天沿用当前对话的路由 ID，独立诊断、模型发现和记账请求各自生成。
  Map<String, String> requestHeaders({String? routingSessionId}) => {
        if (apiKey.trim().isNotEmpty)
          'Authorization': 'Bearer ${apiKey.trim()}',
        if (usesOpenCodeSession)
          'x-opencode-session': routingSessionId ?? const Uuid().v4(),
      };
}
