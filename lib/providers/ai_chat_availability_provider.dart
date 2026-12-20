import 'dart:async';
import 'dart:io' show Platform;
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/app_channel.dart';

const MethodChannel appStorefrontMethodChannel =
    MethodChannel('com.beecount.storefront');

/// 国区 App Store 渠道 AI 聊天功能的一键开关与可用性策略。
///
/// - 仅作用于 iOS 官方 App Store（`APP_CHANNEL=appstore`）且属于中国大陆店面（StoreKit `CHN`）。
/// - 海外 App Store、公开 IPA、Android APK 与 Google Play 均不受影响。
/// - 一键开关：通过 CI `--dart-define=CN_APPSTORE_DISABLE_AI_CHAT=true|false`
///   （仓库变量 `CN_APPSTORE_DISABLE_AI_CHAT` 或 `workflow_dispatch` 选项）控制。
class AiChatAvailabilityPolicy {
  AiChatAvailabilityPolicy._();

  static const bool disableInChinaAppStore = bool.fromEnvironment(
    'CN_APPSTORE_DISABLE_AI_CHAT',
    defaultValue: true,
  );

  static const String appStoreChannel = 'appstore';

  static bool isChinaStorefrontCode(String? code) {
    final normalized = code?.trim().toUpperCase();
    return normalized == 'CHN' || normalized == 'CN';
  }

  static bool isAiChatAllowed({
    required String channel,
    required bool isIOS,
    String? storefrontCountryCode,
    String? localeCountryCode,
    bool disableInChinaAppStore =
        AiChatAvailabilityPolicy.disableInChinaAppStore,
  }) {
    if (!disableInChinaAppStore) return true;
    if (!isIOS || channel.trim().toLowerCase() != appStoreChannel) {
      return true;
    }
    final storefront = storefrontCountryCode?.trim().toUpperCase();
    if (storefront != null && storefront.isNotEmpty) {
      return !isChinaStorefrontCode(storefront);
    }
    return !isChinaStorefrontCode(localeCountryCode);
  }
}

final aiChatDisableInChinaAppStoreProvider = Provider<bool>(
  (ref) => AiChatAvailabilityPolicy.disableInChinaAppStore,
);

final aiChatAppChannelProvider = Provider<String>(
  (ref) => AppChannelConfig.resolve(),
);

final aiChatIsIosProvider = Provider<bool>((ref) => Platform.isIOS);

final aiChatLocaleCountryCodeProvider = Provider<String?>(
  (ref) => PlatformDispatcher.instance.locale.countryCode,
);

/// 读取并监听 iOS StoreKit 店面地区码（仅在 iOS `appstore` 渠道启用屏蔽开关时挂载）。
class AppStorefrontNotifier extends StateNotifier<String?> {
  AppStorefrontNotifier({
    required bool enabled,
    MethodChannel channel = appStorefrontMethodChannel,
  })  : _enabled = enabled,
        _channel = channel,
        super(null) {
    if (_enabled) {
      _channel.setMethodCallHandler(_handleNativeCall);
      unawaited(refresh());
    }
  }

  final bool _enabled;
  final MethodChannel _channel;

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    if (call.method == 'storefrontChanged' && mounted) {
      state = _normalize(call.arguments as String?);
    }
  }

  Future<void> refresh() async {
    if (!_enabled) return;
    try {
      final raw =
          await _channel.invokeMethod<String>('getStorefrontCountryCode');
      if (mounted) state = _normalize(raw);
    } on MissingPluginException {
      // 测试或不支持 StoreKit 的环境保持 null，走系统地区码兜底。
    } on PlatformException {
      // 忽略瞬时平台错误。
    }
  }

  static String? _normalize(String? value) {
    final trimmed = value?.trim().toUpperCase();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  void dispose() {
    if (_enabled) _channel.setMethodCallHandler(null);
    super.dispose();
  }
}

final appStorefrontCountryCodeProvider =
    StateNotifierProvider<AppStorefrontNotifier, String?>((ref) {
  final enabled = ref.watch(aiChatDisableInChinaAppStoreProvider) &&
      ref.watch(aiChatIsIosProvider) &&
      ref.watch(aiChatAppChannelProvider) ==
          AiChatAvailabilityPolicy.appStoreChannel;
  return AppStorefrontNotifier(enabled: enabled);
});

/// 全局统一的 AI 聊天入口可用性门控。
final aiChatPolicyAllowedProvider = Provider<bool>((ref) {
  return AiChatAvailabilityPolicy.isAiChatAllowed(
    channel: ref.watch(aiChatAppChannelProvider),
    isIOS: ref.watch(aiChatIsIosProvider),
    storefrontCountryCode: ref.watch(appStorefrontCountryCodeProvider),
    localeCountryCode: ref.watch(aiChatLocaleCountryCodeProvider),
    disableInChinaAppStore: ref.watch(aiChatDisableInChinaAppStoreProvider),
  );
});
