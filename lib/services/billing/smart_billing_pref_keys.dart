import 'package:shared_preferences/shared_preferences.dart';

/// 前台设置和后台入账共用的本机偏好。
abstract final class SmartBillingPrefKeys {
  static const autoTags = 'smartBillingAutoTags';
  static const sourceTags = 'smartBillingSourceTags';
  static const autoAttachment = 'smartBillingAutoAttachment';
  static const backgroundMode = 'smartBillingBackgroundMode';
  static const reviewBeforeSave = 'smartBillingReviewBeforeSave';

  /// 后台任务可能先于首次启动的偏好初始化执行。
  static ({bool recognized, bool source}) readTags(SharedPreferences prefs) {
    final recognized = prefs.getBool(autoTags) ?? true;
    return (
      recognized: recognized,
      source: prefs.getBool(sourceTags) ?? recognized
    );
  }
}
