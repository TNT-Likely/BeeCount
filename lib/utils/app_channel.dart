import 'dart:io' show Platform;

/// VoxPop 投票站配置与分发渠道解析。
///
/// 渠道标签由构建期通过 `--dart-define=APP_CHANNEL=...` 注入，
/// 对应 VoxPop registry 中的 `appstore` / `ipa` / `apk` / `googleplay`。
/// 公开仓仅包含中性的发现与渲染机制，定向投放完全在 VoxPop 后台配置。
class AppChannelConfig {
  AppChannelConfig._();

  static const String voxPopBaseUrl = String.fromEnvironment(
    'VOXPOP_BASE_URL',
    defaultValue: 'https://voxpop.beejz.com',
  );

  static const String voxPopAppSlug = String.fromEnvironment(
    'VOXPOP_APP_SLUG',
    defaultValue: 'beecount',
  );

  static const bool voxPopActivityEnabled = bool.fromEnvironment(
    'VOXPOP_ACTIVITY_ENABLED',
    defaultValue: true,
  );

  static const String _definedChannel = String.fromEnvironment('APP_CHANNEL');
  static const bool _isGooglePlay =
      bool.fromEnvironment('GOOGLE_PLAY', defaultValue: false);

  static final RegExp _slugPattern = RegExp(r'^[a-z0-9_-]{1,32}$');

  /// 解析当前构建的分发渠道标签。
  static String resolve({
    String? overrideChannel,
    bool? isIOS,
    bool? isGooglePlay,
  }) {
    final explicit = (overrideChannel ?? _definedChannel).trim().toLowerCase();
    if (explicit.isNotEmpty && _slugPattern.hasMatch(explicit)) {
      return explicit;
    }
    if (isGooglePlay ?? _isGooglePlay) return 'googleplay';
    final ios = isIOS ?? Platform.isIOS;
    return ios ? 'ipa' : 'apk';
  }
}
