import 'dart:io';

import 'package:flutter/services.dart';

import '../../system/logger_service.dart';

class _BgLease {
  const _BgLease({
    required this.title,
    required this.body,
    required this.pendingCount,
  });

  final String title;
  final String body;
  final int pendingCount;
}

typedef AiTaskBgChannelInvoker = Future<void> Function(
  String method,
  Map<String, Object?>? arguments,
);

/// 双端真后台保活桥接（支持多调用方引用计数租约）。
///
/// - Android：存在任一活跃租约（如识别队列或后台 AI 聊天）时启动轻量前台服务
///   （Android 14+ 优先 `shortService`），全部租约释放后才 `stopSelf()`。
/// - iOS：任务开始时向系统申请 `UIApplication.beginBackgroundTask` 宽限期
///   （约 25-30 秒），到期时通知所有监听者落盘/挂起，未完成任务保留等待回前台处理。
/// - 测试/桌面环境安全降级为空实现。
class AiTaskBackgroundBridge {
  static const _channel = MethodChannel('com.tntlikely.beecount/ai_task_bg');
  static const _tag = 'AiTaskBgBridge';
  static const String defaultOwnerId = 'task_queue';

  final bool _enabled;
  final AiTaskBgChannelInvoker? _channelInvoker;
  final Set<VoidCallback> _iosExpiringListeners = {};
  final Map<String, _BgLease> _leases = {};
  bool _handlerBound = false;

  AiTaskBackgroundBridge({
    bool? enabled,
    AiTaskBgChannelInvoker? channelInvoker,
  })  : _enabled = enabled ?? (Platform.isAndroid || Platform.isIOS),
        _channelInvoker = channelInvoker;

  bool get isActive => _leases.isNotEmpty;
  int get activeLeaseCount => _leases.length;
  Set<String> get activeOwners => Set.unmodifiable(_leases.keys);

  void addIosExpiringListener(VoidCallback listener) {
    _iosExpiringListeners.add(listener);
    _ensureHandlerBound();
  }

  void removeIosExpiringListener(VoidCallback listener) {
    _iosExpiringListeners.remove(listener);
  }

  void bindCallbacks({VoidCallback? onIosExpiring}) {
    if (onIosExpiring != null) {
      _iosExpiringListeners.add(onIosExpiring);
    }
    _ensureHandlerBound();
  }

  void _ensureHandlerBound() {
    if (!_enabled || _handlerBound || _channelInvoker != null) return;
    _handlerBound = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onBackgroundExpiring') {
        logger.warning(_tag, 'iOS 后台宽限期即将耗尽，保留队列与聊天进度等待回前台处理');
        for (final listener in _iosExpiringListeners.toList(growable: false)) {
          try {
            listener();
          } catch (e) {
            logger.warning(_tag, 'iOS 后台即将过期回调异常(忽略): $e');
          }
        }
      }
    });
  }

  /// 为指定 [ownerId] 获取或更新后台保活租约。
  Future<void> acquire(
    String ownerId, {
    required String title,
    required String body,
    int pendingCount = 1,
  }) async {
    _leases[ownerId] = _BgLease(
      title: title,
      body: body,
      pendingCount: pendingCount < 1 ? 1 : pendingCount,
    );
    await _syncPlatformState();
  }

  /// 释放指定 [ownerId] 的后台保活租约；仅当全部活跃租约清空时停止原生后台保活。
  Future<void> release(String ownerId) async {
    final removed = _leases.remove(ownerId);
    if (removed == null) return;
    await _syncPlatformState();
  }

  /// 兼容旧调用方（默认归属 `task_queue` 租约）。
  Future<void> startOrUpdate({
    required String title,
    required String body,
    required int pendingCount,
    String ownerId = defaultOwnerId,
  }) =>
      acquire(
        ownerId,
        title: title,
        body: body,
        pendingCount: pendingCount,
      );

  /// 兼容旧调用方（默认释放 `task_queue` 租约）。
  Future<void> stop({String ownerId = defaultOwnerId}) => release(ownerId);

  Future<void> _syncPlatformState() async {
    if (!_enabled) return;
    if (_leases.isEmpty) {
      await _invoke('stop', null);
      return;
    }
    final latest = _leases.values.last;
    var totalCount = 0;
    for (final lease in _leases.values) {
      totalCount += lease.pendingCount;
    }
    if (totalCount < _leases.length) {
      totalCount = _leases.length;
    }
    await _invoke('startOrUpdate', {
      'title': latest.title,
      'body': latest.body,
      'pendingCount': totalCount,
    });
  }

  Future<void> _invoke(String method, Map<String, Object?>? arguments) async {
    if (_channelInvoker != null) {
      await _channelInvoker(method, arguments);
      return;
    }
    try {
      if (arguments == null) {
        await _channel.invokeMethod<void>(method);
      } else {
        await _channel.invokeMethod<void>(method, arguments);
      }
    } on MissingPluginException {
      // 单元测试或未挂载插件环境安全忽略
    } catch (e) {
      logger.warning(_tag, '后台保活通道 $method 失败(不影响主链路): $e');
    }
  }
}
