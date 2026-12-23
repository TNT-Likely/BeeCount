import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 日志级别
enum LogLevel {
  debug,
  info,
  warning,
  error;

  String get displayName {
    switch (this) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARN';
      case LogLevel.error:
        return 'ERROR';
    }
  }

  String get emoji {
    switch (this) {
      case LogLevel.debug:
        return '🔍';
      case LogLevel.info:
        return 'ℹ️';
      case LogLevel.warning:
        return '⚠️';
      case LogLevel.error:
        return '❌';
    }
  }
}

/// 日志来源平台
enum LogPlatform {
  flutter,
  android,
  ios;

  String get displayName {
    switch (this) {
      case LogPlatform.flutter:
        return 'Flutter';
      case LogPlatform.android:
        return 'Android';
      case LogPlatform.ios:
        return 'iOS';
    }
  }
}

/// Fixed diagnostics that may be exported for private on-device AI requests.
enum OnDeviceAiLogEvent {
  inferenceStarted('开始本机推理'),
  inferenceText('推理返回文本'),
  inferenceTools('推理返回工具请求'),
  inferenceCancelled('本机推理已停止'),
  inferenceUnavailable('本机模型不可用', LogLevel.warning),
  inferenceContextTooLong('本机推理上下文过长', LogLevel.warning),
  inferenceTimedOut('本机推理超时', LogLevel.warning),
  inferenceFailed('本机推理失败', LogLevel.warning),
  awaitingRecordConfirmation('记账工具等待确认'),
  recordDenied('记账工具未获准执行'),
  recordSaved('记账工具返回已保存回执'),
  recordIncomplete('记账工具未保存账单', LogLevel.warning),
  unverifiedRecordReply('已拦截缺少回执的记账成功答复', LogLevel.warning);

  const OnDeviceAiLogEvent(this.message, [this.level = LogLevel.info]);

  final String message;
  final LogLevel level;
}

/// 日志条目
class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final LogPlatform platform;
  final String tag;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.platform,
    required this.tag,
    required this.message,
    this.error,
    this.stackTrace,
  });

  /// 序列化为 JSON
  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.millisecondsSinceEpoch,
      'level': level.index,
      'platform': platform.index,
      'tag': tag,
      'message': message,
      'error': error?.toString(),
      'stackTrace': stackTrace?.toString(),
    };
  }

  /// 从 JSON 反序列化
  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      level: LogLevel.values[json['level'] as int],
      platform: LogPlatform.values[json['platform'] as int],
      tag: json['tag'] as String,
      message: json['message'] as String,
      error: json['error'],
      stackTrace: json['stackTrace'] != null
          ? StackTrace.fromString(json['stackTrace'] as String)
          : null,
    );
  }

  /// 格式化为文本
  String toFormattedString() {
    final buffer = StringBuffer();

    // 时间戳
    final time = '${_twoDigits(timestamp.hour)}:'
        '${_twoDigits(timestamp.minute)}:'
        '${_twoDigits(timestamp.second)}.'
        '${_threeDigits(timestamp.millisecond)}';

    buffer.write('[$time] ');
    buffer.write('[${level.displayName}] ');
    buffer.write('[${platform.displayName}] ');
    buffer.write('[$tag] ');
    buffer.writeln(message);

    if (error != null) {
      buffer.writeln('  Error: $error');
    }

    if (stackTrace != null) {
      buffer.writeln('  Stack Trace:');
      buffer.writeln('  ${stackTrace.toString().replaceAll('\n', '\n  ')}');
    }

    return buffer.toString();
  }

  static String _twoDigits(int n) => n.toString().padLeft(2, '0');
  static String _threeDigits(int n) => n.toString().padLeft(3, '0');
}

/// 日志服务
class LoggerService {
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;
  LoggerService._internal() : _getPreferences = SharedPreferences.getInstance {
    _setupNativeBridge();
  }

  /// Isolated synthetic preferences only; does not register the native bridge.
  @visibleForTesting
  LoggerService.forTesting({
    required Future<SharedPreferences> Function() getPreferences,
  }) : _getPreferences = getPreferences;

  final Future<SharedPreferences> Function() _getPreferences;

  static const _channel = MethodChannel('com.beecount.logger');
  static const _storageKey = 'app_logs';
  static const _maxStorageHours = 48; // 保留48小时

  // 使用循环缓冲区存储日志，最多保留最近的 2000 条
  static const int _maxLogs = 2000;
  final _logs = Queue<LogEntry>();

  // 日志监听器
  final _listeners = <VoidCallback>[];

  bool _isLoaded = false;
  Timer? _saveTimer;
  int _clearGeneration = 0;
  Future<bool>? _loadPending;
  bool _loadFailed = false;
  Future<void> _writeTail = Future<void>.value();

  /// 获取所有日志（自动加载持久化的日志）
  List<LogEntry> get logs {
    if (!_isLoaded) {
      _loadLogs();
    }
    return _logs.toList();
  }

  /// Includes persisted history even if export is opened during startup.
  Future<List<LogEntry>> snapshotForExport() async {
    _loadLogs(retryAfterFailure: true);
    if (await _loadPending == false) {
      throw StateError('Could not load log history');
    }
    return List<LogEntry>.unmodifiable(_logs);
  }

  /// 添加监听器
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  /// 移除监听器
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// 通知监听器
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  /// 添加日志
  void _addLog(LogEntry entry) {
    // 确保已加载
    if (!_isLoaded) {
      _loadLogs();
    }

    // 循环缓冲：如果超过最大数量，移除最旧的
    if (_logs.length >= _maxLogs) {
      _logs.removeFirst();
    }

    _logs.add(entry);

    // 同时打印到控制台（开发模式）
    if (kDebugMode) {
      debugPrint(entry.toFormattedString());
    }

    // 通知监听器
    _notifyListeners();

    // 异步保存到持久化存储
    _saveLogs();
  }

  /// Accept only predefined events and timing from a stopwatch.
  void onDeviceAi(OnDeviceAiLogEvent event, {Duration? elapsed}) {
    _addLog(
      LogEntry(
        timestamp: DateTime.now(),
        level: event.level,
        platform: LogPlatform.flutter,
        tag: 'OnDeviceAI',
        message: elapsed == null
            ? event.message
            : '${event.message} (${elapsed.inMilliseconds} ms)',
      ),
    );
  }

  /// 加载持久化的日志
  void _loadLogs({bool retryAfterFailure = false}) {
    if (_isLoaded && !(retryAfterFailure && _loadFailed)) return;
    _isLoaded = true;
    _loadFailed = false;
    final generation = _clearGeneration;
    _loadPending =
        Future<SharedPreferences>.sync(_getPreferences).then((prefs) {
      // A clear may happen while preferences are still loading. The old snapshot
      // must never be appended after the user has removed it.
      if (generation != _clearGeneration) return true;
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr == null || jsonStr.isEmpty) return true;
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      final now = DateTime.now();
      final restored = <LogEntry>[];
      for (final json in jsonList) {
        try {
          final entry = LogEntry.fromJson(json as Map<String, dynamic>);
          final age = now.difference(entry.timestamp);
          if (age.inHours < _maxStorageHours) restored.add(entry);
        } catch (e) {
          debugPrint('加载日志条目失败: $e');
        }
      }
      // New logs may already have arrived during I/O. Keep the newest records
      // across both sources. Stable sorting puts history first on equal times.
      restored.addAll(_logs);
      mergeSort(restored,
          compare: (a, b) => a.timestamp.compareTo(b.timestamp));
      final start = restored.length > _maxLogs ? restored.length - _maxLogs : 0;
      _logs
        ..clear()
        ..addAll(restored.skip(start));
      debugPrint('从持久化存储加载了 ${_logs.length} 条日志');
      _notifyListeners();
      return true;
    }).catchError((Object e) {
      if (generation != _clearGeneration) return true;
      _loadFailed = true;
      debugPrint('加载日志失败: ${e.runtimeType}');
      return false;
    });
  }

  /// 保存日志到持久化存储（节流：最多每 2 秒写一次）
  void _saveLogs() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), _doSaveLogs);
  }

  Future<void> _doSaveLogs() async {
    final generation = _clearGeneration;
    _loadLogs(retryAfterFailure: true);
    if (await _loadPending == false || generation != _clearGeneration) return;
    final now = DateTime.now();
    final validLogs = _logs.where((log) {
      final age = now.difference(log.timestamp);
      return age.inHours < _maxStorageHours;
    }).toList();
    await _queueSnapshot(validLogs, generation);
  }

  Future<void> _queueSnapshot(List<LogEntry> entries, int generation) {
    // Serialize platform writes. An already-started old write is followed by
    // the empty clear snapshot; queued stale generations are skipped entirely.
    _writeTail = _writeTail.then((_) async {
      if (generation != _clearGeneration) return;
      try {
        final prefs = await _getPreferences();
        if (generation != _clearGeneration) return;
        final jsonStr = jsonEncode(entries.map((log) => log.toJson()).toList());
        await prefs.setString(_storageKey, jsonStr);
      } catch (e) {
        debugPrint('保存日志失败: $e');
      }
    });
    return _writeTail;
  }

  @visibleForTesting
  Future<void> waitForPendingWorkForTesting() async {
    await _loadPending;
    await _writeTail;
  }

  @visibleForTesting
  void disposeForTesting() {
    _saveTimer?.cancel();
    _listeners.clear();
  }

  /// Debug 日志
  void debug(String tag, String message, [dynamic data]) {
    final msg = data != null ? '$message | Data: $data' : message;
    _addLog(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.debug,
      platform: LogPlatform.flutter,
      tag: tag,
      message: msg,
    ));
  }

  /// Info 日志
  void info(String tag, String message, [dynamic data]) {
    final msg = data != null ? '$message | Data: $data' : message;
    _addLog(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.info,
      platform: LogPlatform.flutter,
      tag: tag,
      message: msg,
    ));
  }

  /// Warning 日志
  void warning(String tag, String message, [dynamic data]) {
    final msg = data != null ? '$message | Data: $data' : message;
    _addLog(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.warning,
      platform: LogPlatform.flutter,
      tag: tag,
      message: msg,
    ));
  }

  /// Error 日志
  void error(String tag, String message,
      [dynamic error, StackTrace? stackTrace]) {
    _addLog(LogEntry(
      timestamp: DateTime.now(),
      level: LogLevel.error,
      platform: LogPlatform.flutter,
      tag: tag,
      message: message,
      error: error,
      stackTrace: stackTrace,
    ));
  }

  /// 清空日志
  void clear() {
    _clearGeneration++;
    _isLoaded = true;
    _loadFailed = false;
    _loadPending = null;
    _saveTimer?.cancel();
    _logs.clear();
    _notifyListeners();
    unawaited(_queueSnapshot(const [], _clearGeneration));
  }

  /// 导出所有日志为文本
  String exportAsText() => formatExport(_logs, DateTime.now());

  static String formatExport(Iterable<LogEntry> entries, DateTime exportedAt,
      {bool includeDates = false}) {
    final buffer = StringBuffer();
    buffer.writeln('=== BeeCount 日志导出 ===');
    buffer.writeln('导出时间: $exportedAt');
    buffer.writeln('日志数量: ${entries.length}');
    buffer.writeln('=' * 50);
    buffer.writeln();

    String? previousDate;
    for (final log in entries) {
      if (includeDates) {
        final date = log.timestamp.toIso8601String().split('T').first;
        if (previousDate != date) {
          buffer.writeln('--- $date ---');
          previousDate = date;
        }
      }
      buffer.write(log.toFormattedString());
      buffer.writeln();
    }

    return buffer.toString();
  }

  /// 设置原生日志桥接
  void _setupNativeBridge() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNativeLog') {
        final args = call.arguments as Map;
        _handleNativeLog(args);
      }
    });
  }

  /// 处理原生日志
  void _handleNativeLog(Map args) {
    try {
      debugPrint('📱 收到原生日志: $args');

      final platformStr = args['platform'] as String;
      final levelStr = args['level'] as String;
      final tag = args['tag'] as String;
      final message = args['message'] as String;
      final timestamp = args['timestamp'] as int;

      // 解析平台
      final platform = platformStr == 'android'
          ? LogPlatform.android
          : platformStr == 'ios'
              ? LogPlatform.ios
              : LogPlatform.flutter;

      // 解析日志级别
      final level = _parseLogLevel(levelStr);

      debugPrint('📝 添加原生日志到队列: [$platformStr] [$levelStr] [$tag] $message');

      _addLog(LogEntry(
        timestamp: DateTime.fromMillisecondsSinceEpoch(timestamp),
        level: level,
        platform: platform,
        tag: tag,
        message: message,
      ));
    } catch (e, stackTrace) {
      debugPrint('处理原生日志失败: $e');
      debugPrint('堆栈: $stackTrace');
    }
  }

  LogLevel _parseLogLevel(String levelStr) {
    switch (levelStr.toUpperCase()) {
      case 'DEBUG':
      case 'D':
        return LogLevel.debug;
      case 'INFO':
      case 'I':
        return LogLevel.info;
      case 'WARNING':
      case 'WARN':
      case 'W':
        return LogLevel.warning;
      case 'ERROR':
      case 'E':
        return LogLevel.error;
      default:
        return LogLevel.info;
    }
  }
}

/// 全局日志实例
final logger = LoggerService();
