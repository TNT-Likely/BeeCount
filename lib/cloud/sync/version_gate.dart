// 同步入口的实时 Cloud 版本校验门(issue #152 二轮排查的加固项)。
//
// 背景(实证报告 .docs/issue152 … / issue152-cache-hypothesis-2026-12-07):
// 同步被版本门禁拦下的判定原先读缓存的 `cloudVersionCompatibilityProvider`
// (FutureProvider),存在两类已实证误报:
//   ① App 会话(含后台常驻进程)跨越服务端升级,缓存仍旧版本,而缓存失效点
//      只挂在成功 pull/push 上 —— 被拦同步永不触发重探(死锁);
//   ② 4.1.1(PR #685)冷启动探测失败回落 SharedPreferences 旧快照并阻断同步。
//
// 本门在同步/拉取入口(引擎内 versionGuard 调用点位于 SQLite 事务与同步锁
// 之前)做判定:
//   1. TTL 内已有成功实时校验结果 → 直接沿用其判定,不为每笔同步打请求
//      (保留 PR #685 省请求初衷);
//   2. TTL 过期 → 现场 `fetchServerVersion` 实时校验,按返回版本判定;
//   3. 实时校验失败(超时/网络错误)→ fail-open 放行同步尝试,维持"探测失败
//      不阻断"原则,真实不兼容由同步请求本身暴露(HTTP 426 等);
//      服务端明确返回旧版本时仍拦截,不放坏流量;
//   4. 实时校验成功 → 回调 [onVerified](更新 compat 缓存与 per-origin 持久化
//      快照,与首页提示卡/云同步页共享同一数据源,UI 随之自动修正)并缓存本次
//      判定;校验失败不覆盖现有缓存。
import 'dart:async';

import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';

import '../../services/system/logger_service.dart';
import '../cloud_version_policy.dart';

/// 同步/拉取入口的带 TTL 实时 Cloud 版本校验门。
class SyncVersionGate {
  SyncVersionGate({
    required Future<BeeCountCloudServerVersion> Function() fetchServerVersion,
    required Future<String?> Function() currentAppVersion,
    required Future<void> Function(BeeCountCloudServerVersion info) onVerified,
    this.ttl = const Duration(seconds: 60),
    this.fetchTimeout = const Duration(seconds: 6),
    DateTime Function()? now,
  })  : _fetchServerVersion = fetchServerVersion,
        _currentAppVersion = currentAppVersion,
        _onVerified = onVerified,
        _now = now;

  /// 上次成功实时校验判定结果的有效期。
  final Duration ttl;

  /// 单次实时校验的请求超时(与 `beecountCloudServerInfoProvider` 一致)。
  final Duration fetchTimeout;

  final Future<BeeCountCloudServerVersion> Function() _fetchServerVersion;
  final Future<String?> Function() _currentAppVersion;
  final Future<void> Function(BeeCountCloudServerVersion info) _onVerified;
  final DateTime Function()? _now;

  /// 上次成功实时校验的判定(含 blocking 结果 —— TTL 内服务端明确返回的
  /// 旧版本判定持续生效,过期后重新实时校验)。
  CloudVersionCompatibility? _lastVerified;
  DateTime? _lastVerifiedAt;

  /// 并发去重:sync/pull 入口可能同时触发,过期 TTL 的实时校验只发一次请求。
  Future<CloudVersionCompatibility?>? _inFlight;

  /// 返回 null = 放行(无可用判定,或实时校验失败 fail-open)。
  /// 引擎入口处对 versionGuard 未包 try,本方法自身保证永不抛错。
  Future<CloudVersionCompatibility?> resolve() {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;
    final op = _resolve();
    _inFlight = op;
    unawaited(op.whenComplete(() {
      if (identical(_inFlight, op)) _inFlight = null;
    }));
    return op;
  }

  Future<CloudVersionCompatibility?> _resolve() async {
    try {
      final now = _now?.call() ?? DateTime.now();
      final last = _lastVerified;
      final lastAt = _lastVerifiedAt;
      if (last != null && lastAt != null && now.difference(lastAt) < ttl) {
        return last;
      }

      final BeeCountCloudServerVersion info;
      try {
        info = await _fetchServerVersion().timeout(fetchTimeout);
      } catch (error, stack) {
        logger.warning(
            'SyncVersionGate', '实时版本校验失败,fail-open 放行同步尝试: $error', stack);
        return null;
      }

      final appVersion = await _currentAppVersion();
      final compat = evaluateCloudVersionCompatibility(
        appVersion: appVersion,
        server: info,
      );
      if (info.version.isNotEmpty) {
        try {
          await _onVerified(info);
        } catch (error, stack) {
          logger.warning(
              'SyncVersionGate', '版本校验成功但共享缓存/快照更新失败: $error', stack);
        }
      }
      _lastVerified = compat;
      _lastVerifiedAt = _now?.call() ?? DateTime.now();
      return compat;
    } catch (error, stack) {
      logger.warning(
          'SyncVersionGate', '版本校验异常,fail-open 放行同步尝试: $error', stack);
      return null;
    }
  }
}
