import 'dart:io';

import 'package:flutter/services.dart';

import '../../system/logger_service.dart';

/// 双端真后台保活桥接。
///
/// - Android：队列非空时启动轻量前台服务（Android 14+ 优先 `shortService`），
///   展示低打扰常驻进度通知，队列清空即 `stopSelf()`。
/// - iOS：任务开始时向系统申请 `UIApplication.beginBackgroundTask` 宽限期
///   （约 25-30 秒），到期时自动结束，未完成任务保留在 SQLite 队列等待回前台续跑。
/// - 测试/桌面环境安全降级为空实现。
class AiTaskBackgroundBridge {
  static const _channel = MethodChannel('com.tntlikely.beecount/ai_task_bg');
  static const _tag = 'AiTaskBgBridge';

  final bool _enabled;
  VoidCallback? _onIosExpiring;
  bool _handlerBound = false;

  AiTaskBackgroundBridge({bool? enabled})
      : _enabled = enabled ?? (Platform.isAndroid || Platform.isIOS);

  void bindCallbacks({VoidCallback? onIosExpiring}) {
    _onIosExpiring = onIosExpiring;
    if (!_enabled || _handlerBound) return;
    _handlerBound = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onBackgroundExpiring') {
        logger.warning(_tag, 'iOS 后台宽限期即将耗尽，保留队列等待回前台续跑');
        _onIosExpiring?.call();
      }
    });
  }

  Future<void> startOrUpdate({
    required String title,
    required String body,
    required int pendingCount,
  }) async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('startOrUpdate', {
        'title': title,
        'body': body,
        'pendingCount': pendingCount,
      });
    } on MissingPluginException {
      // 单元测试或未挂载插件环境安全忽略
    } catch (e) {
      logger.warning(_tag, '启动/更新后台保活失败(不影响主队列): $e');
    }
  }

  Future<void> stop() async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // ignore
    } catch (e) {
      logger.warning(_tag, '停止后台保活失败(忽略): $e');
    }
  }
}
