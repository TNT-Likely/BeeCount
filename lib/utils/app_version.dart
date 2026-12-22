import 'package:package_info_plus/package_info_plus.dart';

/// App 版本名的归一化与 SemVer 优先级比较。
///
/// 「关于 → 检测更新」的手动检查与 APK 渠道的自动升级提醒共用同一套比较，
/// 避免两条路径对同一个版本名给出不同的结论。
String normalizeAppVersion(String version) {
  String normalized = version;
  if (normalized.startsWith('v')) {
    normalized = normalized.substring(1);
  }
  if (normalized.startsWith('dev-')) {
    normalized = normalized.substring(4);
  }
  return normalized;
}

/// 当前安装包的版本名：CI 构建取构建期注入的 `CI_VERSION`，本地构建为
/// `dev-<pubspec 版本>`，与「关于」页展示及手动检查更新的口径一致。
String resolveInstalledVersionName(PackageInfo package) {
  final ciVersion = const String.fromEnvironment('CI_VERSION');
  return ciVersion.isNotEmpty ? ciVersion : 'dev-${package.version}';
}

Future<String> installedAppVersionName() async =>
    resolveInstalledVersionName(await PackageInfo.fromPlatform());

/// SemVer precedence, with the existing v/dev- prefixes and short numeric
/// legacy versions retained. Invalid names never become update candidates.
int? compareAppVersionNames(String candidate, String installed) {
  ({List<int> core, List<String> pre})? parse(String raw) {
    final match = RegExp(
      r'^(0|[1-9][0-9]*)(?:\.(0|[1-9][0-9]*))?(?:\.(0|[1-9][0-9]*))?'
      r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
      r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)*$',
    ).firstMatch(normalizeAppVersion(raw));
    if (match == null) return null;
    final core = [for (var i = 1; i <= 3; i++) int.tryParse(match[i] ?? '0')];
    if (core.contains(null)) return null;
    final pre = match[4]?.split('.') ?? <String>[];
    for (final id in pre) {
      if (RegExp(r'^[0-9]+$').hasMatch(id) &&
          id.length > 1 &&
          id.startsWith('0')) {
        return null;
      }
    }
    return (core: core.cast<int>(), pre: pre);
  }

  final left = parse(candidate), right = parse(installed);
  if (left == null || right == null) return null;
  for (var i = 0; i < 3; i++) {
    final order = left.core[i].compareTo(right.core[i]);
    if (order != 0) return order;
  }
  if (left.pre.isEmpty || right.pre.isEmpty) {
    return left.pre.isEmpty == right.pre.isEmpty
        ? 0
        : left.pre.isEmpty
            ? 1
            : -1;
  }
  for (var i = 0; i < left.pre.length && i < right.pre.length; i++) {
    final a = left.pre[i], b = right.pre[i];
    final aNumeric = RegExp(r'^[0-9]+$').hasMatch(a);
    final bNumeric = RegExp(r'^[0-9]+$').hasMatch(b);
    final order = aNumeric && bNumeric
        ? a.length == b.length
            ? a.compareTo(b)
            : a.length.compareTo(b.length)
        : aNumeric != bNumeric
            ? aNumeric
                ? -1
                : 1
            : a.compareTo(b);
    if (order != 0) return order;
  }
  return left.pre.length.compareTo(right.pre.length);
}
