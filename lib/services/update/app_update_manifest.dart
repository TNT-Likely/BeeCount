import '../../utils/app_version.dart';

/// 官网发布的最新版本清单（`app-latest.json`），由发版流程随官网日志一起更新。
///
/// 字段缺失或非法时按「没有可用更新」处理，不抛错、不打扰用户。
/// `minSupportedVersion` / `force` 为将来的强制升级预留，当前读取后忽略。
class AppUpdateManifest {
  const AppUpdateManifest({
    required this.version,
    required this.apks,
    this.publishedAt,
    this.notes = const {},
  });

  final String version;

  /// ISO 8601 发布时间，仅用于记录。
  final String? publishedAt;

  /// 语言 → 一句话更新摘要（`zh` / `zh-TW` / `en`）。
  final Map<String, String> notes;

  /// ABI → APK 下载地址（`arm64-v8a` / `armeabi-v7a` / `x86_64` / `universal`）。
  final Map<String, Uri> apks;

  /// 正式包只接受 GitHub Release 的下载地址，清单被篡改时也不会把用户引向
  /// 其他来源。覆盖了清单地址的 QA 包自带安装包，因此同时信任其下载地址。
  static const bool trustDownloadHost = bool.hasEnvironment('APP_LATEST_URL');

  static const String _downloadPrefix =
      'https://github.com/TNT-Likely/BeeCount/releases/download/';

  /// 按设备 ABI 顺序选择安装包；都不匹配时用 universal 兜底。
  Uri? apkFor(List<String> supportedAbis) {
    for (final abi in supportedAbis) {
      final url = apks[abi];
      if (url != null) return url;
    }
    return apks['universal'];
  }

  /// 繁体中文界面优先取 `zh-TW`，其余中文取 `zh`，其他语言取 `en`。
  String? noteFor(String languageCode, [String? countryCode]) {
    if (languageCode.toLowerCase() == 'zh') {
      final traditional = const {'TW', 'HK', 'MO'}.contains(countryCode)
          ? notes['zh-TW']
          : null;
      return traditional ?? notes['zh'] ?? notes['en'];
    }
    return notes[languageCode] ?? notes['en'] ?? notes['zh'];
  }

  /// 与官网清单同一结构：`apk` 内每项是 `{ "url": ..., "size": ... }`。
  Map<String, dynamic> toJson() => {
        'version': version,
        if (publishedAt != null) 'publishedAt': publishedAt,
        'notes': notes,
        'apk': apks.map((abi, url) => MapEntry(abi, {'url': url.toString()})),
      };

  /// 解析清单；版本非法或没有任何可信的安装包时返回 null。
  static AppUpdateManifest? tryParse(
    Object? raw, {
    bool trustDownloadHost = false,
  }) {
    if (raw is! Map) return null;
    final version = raw['version'];
    if (version is! String ||
        compareAppVersionNames(version, version) == null) {
      return null;
    }
    final apk = raw['apk'];
    if (apk is! Map) return null;
    final apks = <String, Uri>{};
    for (final entry in apk.entries) {
      final package = entry.value;
      final address = package is Map ? package['url'] : null;
      if (address is! String) continue;
      final uri = Uri.tryParse(address);
      if (uri == null) continue;
      final trusted = trustDownloadHost
          ? const {'https', 'http'}.contains(uri.scheme) && uri.host.isNotEmpty
          : uri.toString().startsWith(_downloadPrefix);
      if (trusted) apks[entry.key.toString()] = uri;
    }
    if (apks.isEmpty) return null;
    final notes = <String, String>{};
    final rawNotes = raw['notes'];
    if (rawNotes is Map) {
      for (final entry in rawNotes.entries) {
        final text = entry.value?.toString().trim() ?? '';
        if (text.isNotEmpty) notes[entry.key.toString()] = text;
      }
    }
    final publishedAt = raw['publishedAt']?.toString().trim();
    return AppUpdateManifest(
      version: version,
      publishedAt:
          publishedAt == null || publishedAt.isEmpty ? null : publishedAt,
      notes: notes,
      apks: apks,
    );
  }
}
