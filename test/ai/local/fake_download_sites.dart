// 共用的假下载站点：按 URL 前缀路由并记录请求，供下载逻辑和页面测试使用。

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:beecount/ai/local/native_local_model.dart';
import 'package:beecount/ai/local/on_device_model.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class FakeRuntime extends Fake implements NativeLocalModel {
  @override
  Future<void> unload({String? removingFile}) async {}
}

/// 一个假下载站点，按文件名提供 [files]。默认按请求的 Range 返回对应部分，
/// 没有的文件返回 404。
class FakeSite {
  FakeSite(this.files);

  final Map<String, Uint8List> files;

  /// 连不上：等 [wait] 后报连接超时，期间被取消则按取消处理。
  bool unreachable = false;
  Duration wait = const Duration(milliseconds: 60);

  /// 连上后过这么久才开始传内容。
  Duration hold = Duration.zero;

  /// 每块内容之间的间隔，用来拉长传输过程。
  Duration pace = Duration.zero;

  /// 对已有文件返回的 HTTP 状态码。
  int status = 200;

  /// 这些文件也返回 404。
  final missing = <String>{};

  /// 带 Range 的请求也返回 200，魔搭上的小文件就是这样。
  bool rangeAs200 = false;

  /// 不理会 Range，总是返回完整文件。
  bool ignoreRange = false;

  /// 续传时返回的起点比请求的多出的字节数。
  int? shift;

  /// 本次响应传到第几个字节时断开，[reset] 为 true 表示连接被重置。
  ({int at, bool reset})? cut;

  Future<ResponseBody> respond(
      RequestOptions options, int offset, Future<void>? cancelFuture) async {
    if (hold > Duration.zero) {
      await Future.any([
        Future<void>.delayed(hold),
        if (cancelFuture != null) cancelFuture,
      ]);
      if (options.cancelToken?.isCancelled ?? false) {
        throw DioException.requestCancelled(
            requestOptions: options, reason: 'cancelled');
      }
    }
    if (unreachable) {
      await Future.any([
        Future<void>.delayed(wait),
        if (cancelFuture != null) cancelFuture,
      ]);
      if (options.cancelToken?.isCancelled ?? false) {
        throw DioException.requestCancelled(
            requestOptions: options, reason: 'cancelled');
      }
      throw DioException.connectionTimeout(
          requestOptions: options, timeout: const Duration(seconds: 12));
    }
    final name = p.basename(options.uri.path);
    final content = missing.contains(name) ? null : files[name];
    if (content == null || status != 200) {
      return ResponseBody(
          const Stream<Uint8List>.empty(), content == null ? 404 : status);
    }
    final full = offset == 0 || ignoreRange;
    final start = full ? 0 : offset + (shift ?? 0);
    final body = Uint8List.sublistView(content, start);
    return ResponseBody(
      _send(body),
      full ? 200 : (rangeAs200 ? 200 : 206),
      headers: {
        'content-length': ['${body.length}'],
        if (!full)
          'content-range': [
            'bytes $start-${content.length - 1}/${content.length}'
          ],
      },
    );
  }

  Stream<Uint8List> _send(Uint8List body) async* {
    var sent = 0;
    while (sent < body.length) {
      if (pace > Duration.zero) await Future<void>.delayed(pace);
      var end = min(sent + 4096, body.length);
      final cutAt = cut?.at;
      if (cutAt != null && cutAt < end) end = cutAt;
      if (end > sent) {
        yield Uint8List.sublistView(body, sent, end);
        sent = end;
      }
      if (cutAt != null && sent >= cutAt) {
        // 让已传出的内容先写盘，再模拟断线。
        await Future<void>.delayed(const Duration(milliseconds: 20));
        if (cut!.reset) throw const SocketException('Connection reset by peer');
        return;
      }
    }
  }
}

/// 按 URL 前缀把请求分给各个站点，并记下每次请求的文件、续传位置和站点。
class FakeSites implements HttpClientAdapter {
  final _sites = <({String prefix, String name, FakeSite site})>[];
  final requests = <String>[];

  void serve(String prefix, String name, FakeSite site) =>
      _sites.add((prefix: prefix, name: name, site: site));

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final url = options.uri.toString();
    final range = options.headers['Range'] as String?;
    final offset =
        range == null ? 0 : int.parse(range.substring(6, range.length - 1));
    final target = _sites.firstWhere((entry) => url.startsWith(entry.prefix));
    requests.add(
        '${p.basename(url)}${range == null ? '' : ' @$offset'} ${target.name}');
    return target.site.respond(options, offset, cancelFuture);
  }

  @override
  void close({bool force = false}) {}
}

class DownloadHarness {
  late Directory directory;
  late ModelDownloadSourceStore sources;
  final sites = FakeSites();

  Future<void> setUp() async {
    SharedPreferences.setMockInitialValues({});
    sources = ModelDownloadSourceStore();
    directory = await Directory.systemTemp.createTemp('on-device-model-');
  }

  void tearDown() => directory.delete(recursive: true);

  void huggingFace(FakeSite site) => sites.serve(
      'https://huggingface.co/tester/model/resolve/hf1/', 'huggingface', site);

  void mirror(int index, FakeSite site) => sites.serve(
      'https://modelscope.cn/models/tester/model-$index/resolve/ms$index/',
      'mirror$index',
      site);

  OnDeviceModel model(ModelArtifact artifact) => OnDeviceModel.forTesting(
        runtime: FakeRuntime(),
        artifact: artifact,
        cacheDirectory: () async => directory,
        sources: sources,
        client: (options) => Dio(options)..httpClientAdapter = sites,
      );

  File stored(ModelFile file) => File(p.join(
      directory.path, OnDeviceModel.storageDirectoryName, file.cacheName));

  File partial(ModelFile file) => File('${stored(file).path}.part');
}

Uint8List noise(int seed, int length) {
  final data = Uint8List(length);
  var x = seed;
  for (var i = 0; i < length; i++) {
    x = (x * 1103515245 + 12345) & 0x7fffffff;
    data[i] = x >> 16;
  }
  return data;
}

ModelFile modelFile(String name, Uint8List bytes) => (
      sourceName: name,
      cacheName: name,
      size: bytes.length,
      hash: sha256.convert(bytes).toString(),
    );

ModelArtifact testArtifact(List<ModelFile> files, {int mirrors = 1}) => (
      name: 'test',
      sizeLabel: '0',
      huggingFace: (repository: 'tester/model', revision: 'hf1'),
      modelScope: [
        for (var i = 0; i < mirrors; i++)
          (repository: 'tester/model-$i', revision: 'ms$i'),
      ],
      files: files,
    );
