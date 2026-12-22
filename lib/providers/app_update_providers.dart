import 'dart:io' show Platform;
import 'dart:ui' show Locale;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/system/logger_service.dart';
import '../services/update/app_update_manifest.dart';
import '../services/update/app_update_service.dart';
import '../utils/app_version.dart';

/// 首页提醒条展示、并交给现有下载安装流程所需的信息。
typedef AppUpdateOffer = ({
  AppUpdateManifest manifest,
  Uri downloadUrl,
  String? notes,
});

class AppUpdateState {
  const AppUpdateState({
    this.available,
    this.downloadUrl,
    this.snoozedUntil,
    this.loaded = false,
  });

  /// 本地已知的最新正式版；仅当它比已安装版本新时存在。
  final AppUpdateManifest? available;

  /// 适配当前设备 ABI 的安装包地址。
  final Uri? downloadUrl;

  /// 用户关闭 [available] 的提醒条后的免打扰截止时间。
  final DateTime? snoozedUntil;

  /// 本地持久状态是否已恢复。恢复前不出提醒条，首帧即带缓存结果。
  final bool loaded;

  /// 首页提醒条此刻是否应出现：有更新、有可用安装包且不在免打扰期。
  bool shouldRemind(DateTime now) =>
      available != null &&
      downloadUrl != null &&
      (snoozedUntil == null || !now.isBefore(snoozedUntil!));

  AppUpdateOffer? offer(Locale locale, DateTime now) {
    if (!shouldRemind(now)) return null;
    final manifest = available!;
    return (
      manifest: manifest,
      downloadUrl: downloadUrl!,
      notes: manifest.noteFor(locale.languageCode, locale.countryCode),
    );
  }

  AppUpdateState copyWith({
    AppUpdateManifest? available,
    Uri? downloadUrl,
    DateTime? snoozedUntil,
    bool? loaded,
  }) =>
      AppUpdateState(
        available: available ?? this.available,
        downloadUrl: downloadUrl ?? this.downloadUrl,
        snoozedUntil: snoozedUntil ?? this.snoozedUntil,
        loaded: loaded ?? this.loaded,
      );
}

final appUpdateClientProvider =
    Provider<AppUpdateClient>((ref) => AppUpdateClient());

/// 仅官方 APK 渠道构建参与自动检查：Android、非 Google Play，且带 CI 注入的
/// 版本号。本地 `flutter run` 与自行编译的包不检查——它们也装不上官方签名包。
final appUpdateEnabledProvider = Provider<bool>((ref) =>
    Platform.isAndroid &&
    !const bool.fromEnvironment('GOOGLE_PLAY', defaultValue: false) &&
    const bool.hasEnvironment('CI_VERSION'));

final appUpdateStateProvider =
    StateNotifierProvider<AppUpdateNotifier, AppUpdateState>(
  (ref) => AppUpdateNotifier(
    client: ref.read(appUpdateClientProvider),
    enabled: ref.read(appUpdateEnabledProvider),
  ),
);

/// APK 渠道的自动升级提醒：静默检查、本地缓存与免打扰策略。
///
/// UI 只读本地持久状态，网络仅在后台刷新它；任何失败都静默，不弹窗。
class AppUpdateNotifier extends StateNotifier<AppUpdateState> {
  AppUpdateNotifier({
    required this.client,
    this.enabled = true,
    Future<List<String>> Function()? supportedAbis,
    Future<String> Function()? installedVersion,
    DateTime Function()? clock,
  })  : _supportedAbis = supportedAbis ?? _deviceAbis,
        _installedVersion = installedVersion ?? installedAppVersionName,
        _clock = clock ?? DateTime.now,
        super(const AppUpdateState());

  final AppUpdateClient client;
  final bool enabled;
  final Future<List<String>> Function() _supportedAbis;
  final Future<String> Function() _installedVersion;
  final DateTime Function() _clock;
  bool _refreshing = false;

  static Future<List<String>> _deviceAbis() async {
    try {
      if (!Platform.isAndroid) return const ['arm64-v8a'];
      return (await DeviceInfoPlugin().androidInfo).supportedAbis;
    } catch (e) {
      logger.warning('AppUpdate', '读取设备 ABI 失败，按 arm64 处理: $e');
      return const ['arm64-v8a'];
    }
  }

  Future<AppUpdateStore> _store() async =>
      AppUpdateStore(await SharedPreferences.getInstance());

  /// 从本地缓存恢复状态，不发起网络请求。
  Future<void> loadCached() async {
    if (state.loaded) return;
    if (!enabled) {
      state = const AppUpdateState(loaded: true);
      return;
    }
    try {
      final store = await _store();
      var cached = store.readAvailable();
      try {
        // 刚通过应用内更新装好后，缓存里仍是旧记录：不等网络检查，直接丢弃。
        final installed = await _installedVersion();
        final stale = cached != null &&
            (compareAppVersionNames(cached.version, installed) ?? 1) <= 0;
        if (stale) {
          await store.clearAvailable();
          cached = null;
        }
      } catch (e) {
        logger.warning('AppUpdate', '读取已安装版本失败，沿用本地更新缓存: $e');
      }
      final available = cached;
      final downloadUrl = available?.apkFor(await _supportedAbis());
      if (!mounted) return;
      state = AppUpdateState(
        loaded: true,
        available: available,
        downloadUrl: downloadUrl,
        snoozedUntil: available == null
            ? null
            : store.readSnoozedUntil(available.version),
      );
    } catch (e) {
      logger.warning('AppUpdate', '加载本地更新状态失败: $e');
      if (mounted) state = const AppUpdateState(loaded: true);
    }
  }

  /// 冷启动与回前台时的静默检查入口，受 [AppUpdateStore.checkInterval] 节流。
  Future<void> refreshIfEligible({bool force = false}) async {
    if (!enabled || _refreshing) return;
    _refreshing = true;
    try {
      await loadCached();
      final store = await _store();
      final now = _clock();
      if (!force && !store.shouldCheck(now)) return;
      // 成败都记录：断网时不会每次回前台都发请求。
      await store.recordCheck(now);
      final AppUpdateManifest? manifest;
      try {
        manifest = await client.fetch();
      } catch (e) {
        logger.info('AppUpdate', '静默跳过更新检查: $e');
        return;
      }
      if (!mounted || manifest == null) return;
      await _apply(manifest, store, abis: await _supportedAbis());
    } catch (e) {
      logger.warning('AppUpdate', '更新检查异常: $e');
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _apply(
    AppUpdateManifest manifest,
    AppUpdateStore store, {
    required List<String> abis,
  }) async {
    final installed = await _installedVersion();
    // 无法比较的版本名不作为更新候选，保留现状。
    final order = compareAppVersionNames(manifest.version, installed);
    if (order == null || !mounted) return;
    final downloadUrl = manifest.apkFor(abis);
    if (order > 0 && downloadUrl != null) {
      await store.writeAvailable(manifest);
      if (!mounted) return;
      // 换成另一个版本时旧版本的免打扰失效；若此前关闭过现在这个版本，则沿用
      // 它的记录（例如官网把清单回滚到上一个版本时不应重新打扰）。
      state = AppUpdateState(
        loaded: true,
        available: manifest,
        downloadUrl: downloadUrl,
        snoozedUntil: state.available?.version == manifest.version
            ? state.snoozedUntil
            : store.readSnoozedUntil(manifest.version),
      );
    } else {
      // 已安装版本追平或超过清单：清理旧状态，恢复安静。
      await store.clearAvailable();
      if (!mounted) return;
      state = const AppUpdateState(loaded: true);
    }
  }

  /// 用户关闭提醒条：该版本在 [AppUpdateStore.snoozeFor] 内不再出现。
  Future<void> snooze() async {
    final available = state.available;
    if (available == null) return;
    final until = _clock().add(AppUpdateStore.snoozeFor);
    final store = await _store();
    await store.writeSnooze(available.version, until);
    if (!mounted) return;
    state = state.copyWith(snoozedUntil: until);
  }
}
