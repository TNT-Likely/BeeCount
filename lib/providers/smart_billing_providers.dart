import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 自动添加记账方式标签（默认开启），不影响识别出的标签。
final smartBillingAutoTagsProvider = StateProvider<bool>((ref) => true);

/// 智能记账自动添加附件开关（默认开启）
final smartBillingAutoAttachmentProvider = StateProvider<bool>((ref) => true);

/// 智能记账后台静默执行开关（默认关闭：保持现行前台实时等待）
final smartBillingBackgroundModeProvider = StateProvider<bool>((ref) => false);

/// 智能记账识别结果先进入待确认区开关（默认关闭：保持现行自动识别、自动记账）
final smartBillingReviewBeforeSaveProvider =
    StateProvider<bool>((ref) => false);

/// SharedPreferences key 常量，供后台无 WidgetRef 路径复用。
abstract final class SmartBillingPrefKeys {
  static const autoTags = 'smartBillingAutoTags';
  static const autoAttachment = 'smartBillingAutoAttachment';
  static const backgroundMode = 'smartBillingBackgroundMode';
  static const reviewBeforeSave = 'smartBillingReviewBeforeSave';
}

/// 记账方式标签偏好初始化
final smartBillingAutoTagsInitProvider = FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getBool(SmartBillingPrefKeys.autoTags);
  if (saved != null) {
    ref.read(smartBillingAutoTagsProvider.notifier).state = saved;
  }
  ref.listen<bool>(smartBillingAutoTagsProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.autoTags, next);
  });
});

/// 智能记账自动添加附件持久化初始化
final smartBillingAutoAttachmentInitProvider =
    FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getBool(SmartBillingPrefKeys.autoAttachment);
  if (saved != null) {
    ref.read(smartBillingAutoAttachmentProvider.notifier).state = saved;
  }
  ref.listen<bool>(smartBillingAutoAttachmentProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.autoAttachment, next);
  });
});

/// 智能记账后台静默执行持久化初始化
final smartBillingBackgroundModeInitProvider =
    FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getBool(SmartBillingPrefKeys.backgroundMode);
  if (saved != null) {
    ref.read(smartBillingBackgroundModeProvider.notifier).state = saved;
  }
  ref.listen<bool>(smartBillingBackgroundModeProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.backgroundMode, next);
  });
});

/// 智能记账待确认区模式持久化初始化
final smartBillingReviewBeforeSaveInitProvider =
    FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getBool(SmartBillingPrefKeys.reviewBeforeSave);
  if (saved != null) {
    ref.read(smartBillingReviewBeforeSaveProvider.notifier).state = saved;
  }
  ref.listen<bool>(smartBillingReviewBeforeSaveProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.reviewBeforeSave, next);
  });
});
