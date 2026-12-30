import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/billing/smart_billing_pref_keys.dart';

export '../services/billing/smart_billing_pref_keys.dart';

/// AI 从内容中识别出的标签。
final smartBillingAutoTagsProvider = StateProvider<bool>((ref) => true);

/// 图片、拍照、语音和 AI 等记账方式标签。
final smartBillingSourceTagsProvider = StateProvider<bool>((ref) => true);

/// 智能记账自动添加附件开关（默认开启）
final smartBillingAutoAttachmentProvider = StateProvider<bool>((ref) => true);

/// 智能记账后台静默执行开关（默认关闭：保持现行前台实时等待）
final smartBillingBackgroundModeProvider = StateProvider<bool>((ref) => false);

/// 智能记账识别结果先进入待确认区开关（默认关闭：保持现行自动识别、自动记账）
final smartBillingReviewBeforeSaveProvider =
    StateProvider<bool>((ref) => false);

/// 从旧开关继承一次，此后修改任一开关都不会影响另一项。
final smartBillingAutoTagsInitProvider = FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final tags = SmartBillingPrefKeys.readTags(prefs);
  ref.read(smartBillingAutoTagsProvider.notifier).state = tags.recognized;
  ref.read(smartBillingSourceTagsProvider.notifier).state = tags.source;
  ref.listen<bool>(smartBillingAutoTagsProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.autoTags, next);
  });
  ref.listen<bool>(smartBillingSourceTagsProvider, (prev, next) async {
    await prefs.setBool(SmartBillingPrefKeys.sourceTags, next);
  });
  if (!prefs.containsKey(SmartBillingPrefKeys.sourceTags)) {
    await prefs.setBool(SmartBillingPrefKeys.sourceTags, tags.source);
  }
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
