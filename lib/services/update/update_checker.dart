import 'dart:async';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../github/github_token_store.dart';
import '../system/logger_service.dart';
import 'github_mirror_service.dart';
import 'update_result.dart';

/// 更新检查管理类
class UpdateChecker {
  UpdateChecker._();

  static final Dio _dio = Dio();
  static const String latestReleaseApiUrl =
      'https://api.github.com/repos/TNT-Likely/BeeCount/releases/latest';
  static const _repoUrl = 'https://github.com/TNT-Likely/BeeCount';
  static const _mirrorBudget = Duration(seconds: 6);

  static Future<UpdateResult?> _tryMirror(
      String currentVersion, String mirrorUrl, HttpClientAdapter? adapter) async {
    // Never inherit GitHub credentials or interceptors on the mirror client.
    final mirror = Dio(BaseOptions(
        connectTimeout: _mirrorBudget,
        receiveTimeout: _mirrorBudget,
        followRedirects: false));
    if (adapter != null) mirror.httpClientAdapter = adapter;
    final cancel = CancelToken();
    try {
      final response = await mirror
          .get<Object?>(mirrorUrl,
              options:
                  Options(headers: {'Accept': 'application/vnd.github+json'}),
              cancelToken: cancel)
          .timeout(_mirrorBudget);
      final data = response.data;
      if (response.statusCode != 200 ||
          data is! Map ||
          data['draft'] != false ||
          data['prerelease'] != false ||
          (data['body'] != null && data['body'] is! String)) {
        return null;
      }
      final tag = data['tag_name'];
      if (tag is! String ||
          !RegExp(r'^v?[0-9]+(?:\.[0-9]+){0,2}$').hasMatch(tag) ||
          data['html_url'] != '$_repoUrl/releases/tag/$tag') {
        return null;
      }
      final order = compareVersionNames(tag, currentVersion);
      if (order == null || order < 0) return null;
      final assets = data['assets'];
      if (assets is! List) return null;
      final apks = <Map>[];
      for (final asset in assets) {
        if (asset is! Map || asset['name'] is! String) return null;
        final name = asset['name'] as String;
        if (!name.endsWith('.apk')) continue;
        if (!RegExp(r'^[A-Za-z0-9_-][A-Za-z0-9._-]*\.apk$').hasMatch(name) ||
            asset['browser_download_url'] !=
                '$_repoUrl/releases/download/$tag/$name') {
          return null;
        }
        apks.add(asset);
      }
      if (apks.isEmpty) return null;
      logger.info('UpdateChecker', '已通过镜像获取发布信息: $tag');
      return _releaseResult(currentVersion,
          {'tag_name': tag, 'assets': apks, 'body': data['body']});
    } on Exception {
      return null;
    } finally {
      cancel.cancel();
      if (adapter == null) mirror.close(force: true);
    }
  }

  /// 清理 release notes，移除 commit hash 和链接
  static String _cleanReleaseNotes(String body) {
    if (body.isEmpty) return body;

    logger.info('UpdateChecker', '====== 原始 release notes ======');
    logger.info('UpdateChecker', body);
    logger.info('UpdateChecker', '====== 开始清理 ======');

    final lines = body.split('\n');
    final cleanedLines = <String>[];

    for (var line in lines) {
      logger.info('UpdateChecker', '处理行: "$line"');

      // 跳过包含 "Full Changelog" 的行
      if (line.contains('Full Changelog')) {
        logger.info('UpdateChecker', '  -> 跳过: 包含 Full Changelog');
        continue;
      }

      // 移除 commit hash 和链接部分：匹配 ([hash](url)) 格式
      // 使用正则表达式匹配 ([任意字符](任意字符)) 的模式
      final regex =
          RegExp(r'\s*\(\[[a-f0-9]{7}\]\(https://github\.com/[^\)]+\)\)');
      if (regex.hasMatch(line)) {
        line = line.replaceAll(regex, '');
        logger.info('UpdateChecker', '  -> 移除 commit 链接后: "$line"');
      }

      // 跳过空行
      if (line.trim().isEmpty) {
        logger.info('UpdateChecker', '  -> 跳过: 空行');
        continue;
      }

      logger.info('UpdateChecker', '  -> 保留');
      cleanedLines.add(line);
    }

    final result = cleanedLines.join('\n').trim();
    logger.info('UpdateChecker', '====== 清理后的 release notes ======');
    logger.info('UpdateChecker', result);
    logger.info('UpdateChecker', '====== 清理完成 ======');

    return result;
  }

  /// 生成随机User-Agent，避免被GitHub限制
  static String _generateRandomUserAgent() {
    final userAgents = [
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36',
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36',
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/118.0.0.0 Safari/537.36',
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.1 Safari/605.1.15',
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:109.0) Gecko/20100101 Firefox/119.0',
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:109.0) Gecko/20100101 Firefox/119.0',
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36 Edg/119.0.0.0',
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/119.0.0.0 Safari/537.36',
      'Mozilla/5.0 (X11; Ubuntu; Linux x86_64; rv:109.0) Gecko/20100101 Firefox/119.0',
    ];

    // 使用时间戳作为随机种子，确保每次调用都可能不同
    final random = (DateTime.now().millisecondsSinceEpoch % userAgents.length);
    final selectedUA = userAgents[random];

    logger.info(
        'UpdateChecker', '使用User-Agent: ${selectedUA.substring(0, 50)}...');
    return selectedUA;
  }

  /// 检查更新信息
  static Future<UpdateResult> checkUpdate({
    Dio? dio,
    String? tokenOverride,
    Future<String> Function()? currentVersionOverride,
  }) async {
    try {
      // 获取当前版本信息
      final currentVersion = currentVersionOverride != null
          ? _normalizeVersion(await currentVersionOverride())
          : _normalizeVersion((await _getAppInfo()).version);

      logger.info('UpdateChecker', '当前版本: $currentVersion');

      final mirror = await GitHubMirrorService.getSelectedMirror();
      if (mirror.urlPrefix.isNotEmpty) {
        final url =
            GitHubMirrorService.convertToMirrorUrl(latestReleaseApiUrl, mirror);
        final mirrored =
            await _tryMirror(currentVersion, url, dio?.httpClientAdapter);
        if (mirrored != null) return mirrored;
        logger.info('UpdateChecker', '镜像不可用或发布信息不符合预期，回退 GitHub');
      }

      final client = dio ?? _dio;
      if (dio == null) {
        // 配置Dio超时
        client.options.connectTimeout = const Duration(seconds: 30);
        client.options.receiveTimeout = const Duration(minutes: 2);
        client.options.sendTimeout = const Duration(minutes: 2);
      }

      // 读取本机保存的 GitHub Token（失效标记为 true 时直接走匿名，不浪费一次 401）
      String? activeToken = tokenOverride?.trim();
      if (activeToken == null) {
        final markedInvalid = await GitHubTokenStore.isTokenMarkedInvalid();
        if (!markedInvalid) {
          activeToken = await GitHubTokenStore.getToken();
        }
      }
      if (activeToken != null && activeToken.isEmpty) {
        activeToken = null;
      }

      // 获取最新 release 信息 - 添加重试机制与 401 降级、403/429 限流识别
      logger.info('UpdateChecker',
          '开始请求GitHub API (${activeToken != null ? "已配置Token" : "匿名"})...');
      Response? resp;
      int attempts = 0;
      const maxAttempts = 3;
      bool retriedAfterUnauthorized = false;

      while (attempts < maxAttempts) {
        attempts++;
        try {
          logger.info('UpdateChecker', '尝试第$attempts次请求GitHub API...');
          final headers = GitHubTokenStore.buildHeaders(
            token: activeToken,
            userAgent: _generateRandomUserAgent(),
          );
          resp = await client.get(
            latestReleaseApiUrl,
            options: Options(
              headers: headers,
              validateStatus: (status) => status != null && status < 500,
            ),
          );

          final rateLimit =
              GitHubTokenStore.parseRateLimitHeaders(resp.headers.map);
          if (rateLimit != null && activeToken != null) {
            unawaited(GitHubTokenStore.updateCachedRateLimit(rateLimit));
          }

          if (resp.statusCode == 200) {
            logger.info('UpdateChecker', 'GitHub API请求成功');
            break;
          }

          // Token 失效（HTTP 401）：标记失效并立刻降级为匿名重试一次
          if (resp.statusCode == 401 &&
              activeToken != null &&
              !retriedAfterUnauthorized) {
            logger.warning(
                'UpdateChecker', 'GitHub Token 已失效 (HTTP 401)，自动降级为匿名检查');
            await GitHubTokenStore.markTokenInvalid(true);
            activeToken = null;
            retriedAfterUnauthorized = true;
            attempts--; // 不消耗正常重试次数
            continue;
          }

          // 命中速率限制（403 remaining==0 或 429）：立刻返回限流提示，不再无意义重试
          if (_isRateLimitedResponse(resp)) {
            logger.warning('UpdateChecker',
                'GitHub API 触发速率限制 (HTTP ${resp.statusCode})');
            return UpdateResult(
              hasUpdate: false,
              message: '__UPDATE_CHECK_RATE_LIMITED__',
            );
          }

          logger.warning(
              'UpdateChecker', '第$attempts次请求返回错误状态码: ${resp.statusCode}');
          if (attempts == maxAttempts) {
            break;
          }
          await Future.delayed(const Duration(seconds: 1));
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          if (status == 401 &&
              activeToken != null &&
              !retriedAfterUnauthorized) {
            logger.warning(
                'UpdateChecker', 'GitHub Token 鉴权失败 (401)，降级为匿名检查');
            await GitHubTokenStore.markTokenInvalid(true);
            activeToken = null;
            retriedAfterUnauthorized = true;
            attempts--;
            continue;
          }
          if (e.response != null && _isRateLimitedResponse(e.response!)) {
            return UpdateResult(
              hasUpdate: false,
              message: '__UPDATE_CHECK_RATE_LIMITED__',
            );
          }
          logger.error('UpdateChecker', '第$attempts次请求失败', e);
          if (attempts == maxAttempts) {
            rethrow;
          }
          await Future.delayed(const Duration(seconds: 1));
        } catch (e) {
          logger.error('UpdateChecker', '第$attempts次请求失败', e);
          if (attempts == maxAttempts) {
            rethrow;
          }
          await Future.delayed(const Duration(seconds: 1));
        }
      }

      logger.info('UpdateChecker', 'GitHub API响应状态码: ${resp?.statusCode}');
      if (resp != null && resp.statusCode == 200) {
        return _releaseResult(currentVersion, resp.data);
      } else {
        final statusCode = resp?.statusCode ?? 'unknown';
        final responseData = resp?.data ?? 'no response';
        logger.error('UpdateChecker',
            'GitHub API请求失败: HTTP $statusCode, 响应: $responseData');
        return UpdateResult(
          hasUpdate: false,
          message: '__UPDATE_CHECK_HTTP_FAILED__:$statusCode',
        );
      }
    } catch (e) {
      logger.error('UpdateChecker', '检查更新异常', e);
      return UpdateResult(
        hasUpdate: false,
        message: '__UPDATE_CHECK_EXCEPTION__:$e',
      );
    }
  }

  static UpdateResult _releaseResult(String currentVersion, Map data) {
    final latestVersion = _normalizeVersion(data['tag_name']);

    logger.info('UpdateChecker', '最新版本: $latestVersion');

    if (_isNewerVersion(latestVersion, currentVersion)) {
      // 找到 APK 下载链接 — v3.2.1 起 Release 含多个 APK(arm64 主包 /
      // armeabi-v7a / x86_64 / universal),需要按设备选择,否则 arm64 真机
      // 装到 armv7 包会走系统 32-bit 兼容层导致严重卡顿
      final assets = data['assets'] as List;
      final apkUrl = _pickApkUrl(assets, latestVersion);

      if (apkUrl != null) {
        return UpdateResult(
          hasUpdate: true,
          version: latestVersion,
          downloadUrl: apkUrl,
          releaseNotes: _cleanReleaseNotes(data['body'] ?? ''),
        );
      } else {
        return UpdateResult(
          hasUpdate: false,
          message: '__UPDATE_NO_APK_FOUND__',
        );
      }
    } else {
      return UpdateResult(
        hasUpdate: false,
        message: '__UPDATE_ALREADY_LATEST_SIMPLE__',
      );
    }
  }

  static bool _isRateLimitedResponse(Response resp) {
    final code = resp.statusCode;
    if (code == 429) return true;
    if (code != 403) return false;
    final rl = GitHubTokenStore.parseRateLimitHeaders(resp.headers.map);
    if (rl != null && rl.remaining == 0) return true;
    final body = resp.data?.toString().toLowerCase() ?? '';
    return body.contains('rate limit');
  }

  /// 从 GitHub Release assets 列表里挑出适配当前设备的 APK。
  ///
  /// v3.2.1 起 Release 含多个按 ABI 拆分的 APK:
  ///   - `beecount-<ver>.apk`             主分发(arm64-v8a,99% 现役真机)
  ///   - `beecount-<ver>-armeabi-v7a.apk` armv7 老 32-bit 设备
  ///   - `beecount-<ver>-x86_64.apk`      Intel/Win/Linux 模拟器
  ///   - `beecount-<ver>-universal.apk`   三 ABI 全打,兜底
  ///
  /// 历史 bug:之前 `endsWith('.apk') break` 取第一个,因 GitHub assets 按
  /// 字母序排列,第一个就是 `-armeabi-v7a.apk` — arm64 真机装上跑 32-bit 兼容
  /// 模式 CPU 指令集降级 + 寄存器宽度从 64bit 切 32bit,体感严重卡顿。
  ///
  /// 选择策略(按优先级):
  ///   1. `beecount-<ver>.apk` 主包(arm64)— 现役真机 99% 是 arm64
  ///   2. universal — 主包不存在时兜底
  ///   3. 任何 .apk — 都没有时取第一个
  static String? _pickApkUrl(List assets, String version) {
    final apkByName = <String, String>{};
    for (final asset in assets) {
      final name = asset['name'].toString();
      if (name.endsWith('.apk')) {
        apkByName[name] = asset['browser_download_url'];
      }
    }
    if (apkByName.isEmpty) return null;

    final mainPkgName = 'beecount-$version.apk';
    final universalName = 'beecount-$version-universal.apk';

    if (apkByName.containsKey(mainPkgName)) return apkByName[mainPkgName];
    if (apkByName.containsKey(universalName)) return apkByName[universalName];
    return apkByName.values.first;
  }

  // 辅助方法
  static Future<AppInfo> _getAppInfo() async {
    final p = await PackageInfo.fromPlatform();
    final commit = const String.fromEnvironment('GIT_COMMIT');
    final buildTime = const String.fromEnvironment('BUILD_TIME');
    final ciVersion = const String.fromEnvironment('CI_VERSION');

    final version = ciVersion.isNotEmpty ? ciVersion : 'dev-${p.version}';

    return AppInfo(version, p.buildNumber,
        commit: commit.isEmpty ? null : commit,
        buildTime: buildTime.isEmpty ? null : buildTime);
  }

  static String _normalizeVersion(String version) {
    String normalized = version;
    if (normalized.startsWith('v')) {
      normalized = normalized.substring(1);
    }
    if (normalized.startsWith('dev-')) {
      normalized = normalized.substring(4);
    }
    return normalized;
  }

  static bool _isNewerVersion(String newVersion, String currentVersion) =>
      (compareVersionNames(newVersion, currentVersion) ?? 0) > 0;

  /// SemVer precedence, with the existing v/dev- prefixes and short numeric
  /// legacy versions retained. Invalid names never become update candidates.
  @visibleForTesting
  static int? compareVersionNames(String candidate, String installed) {
    ({List<int> core, List<String> pre})? parse(String raw) {
      final match =
          RegExp(r'^(0|[1-9][0-9]*)(?:\.(0|[1-9][0-9]*))?(?:\.(0|[1-9][0-9]*))?'
                  r'(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?'
                  r'(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$')
              .firstMatch(_normalizeVersion(raw));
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
}
