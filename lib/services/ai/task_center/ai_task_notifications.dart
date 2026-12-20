import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../l10n/app_localizations.dart';
import '../../system/logger_service.dart';

/// 任务中心系统通知助手。
///
/// 发送带 Deep Link payload（`beecount://open?page=ai_tasks&taskId=<id>`）的
/// 本地通知，点击通知后通过回调交由 AppLink 路由直达任务中心。
class AiTaskNotifications {
  static const _tag = 'AiTaskNotifications';
  static const _channelId = 'ai_task_center';
  static int _nextNotificationId = 2200;

  final FlutterLocalNotificationsPlugin _plugin;
  final void Function(String payload)? _onSelectPayload;
  bool _initialized = false;

  AiTaskNotifications({
    FlutterLocalNotificationsPlugin? plugin,
    void Function(String payload)? onSelectPayload,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _onSelectPayload = onSelectPayload;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    try {
      await _plugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _onSelectPayload?.call(payload);
          }
        },
      );
      final details = await _plugin.getNotificationAppLaunchDetails();
      final launchPayload = details?.notificationResponse?.payload;
      if ((details?.didNotificationLaunchApp ?? false) &&
          launchPayload != null &&
          launchPayload.isNotEmpty) {
        _onSelectPayload?.call(launchPayload);
      }
    } catch (e) {
      logger.warning(_tag, '初始化任务中心通知失败(不影响队列): $e');
    }
  }

  Future<void> showResult({
    required AppLocalizations l10n,
    required String title,
    required String body,
    required String taskId,
  }) async {
    await ensureInitialized();
    final id = _nextNotificationId++;
    if (_nextNotificationId > 2999) _nextNotificationId = 2200;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    try {
      await androidPlugin?.createNotificationChannel(AndroidNotificationChannel(
        _channelId,
        l10n.aiTaskNotifyChannelName,
        description: l10n.aiTaskNotifyChannelDesc,
        importance: Importance.high,
      ));
    } catch (e) {
      logger.warning(_tag, '创建通知渠道失败(忽略): $e');
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.aiTaskNotifyChannelName,
        channelDescription: l10n.aiTaskNotifyChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    final payload = 'beecount://open?page=ai_tasks&taskId=$taskId';
    try {
      await _plugin.show(id, title, body, details, payload: payload);
    } catch (e) {
      logger.warning(_tag, '发送任务通知失败(未授权通知属预期): $e');
    }
  }
}
