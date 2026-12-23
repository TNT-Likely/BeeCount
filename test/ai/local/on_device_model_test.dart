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

class _FakeRuntime extends Fake implements NativeLocalModel {
  @override
  Future<void> unload() async {}
}

/// 一个假下载站点，按文件名提供 [files]。默认按请求的 Range 返回对应部分，
/// 没有的文件返回 404。
class _Site {
  _Site(this.files);

  final Map<String, Uint8List> files;

  /// 连不上：等 [wait] 后报连接超时，期间被取消则按取消处理。
  bool unreachable = false;
  Duration wait = const Duration(milliseconds: 60);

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
class _Sites implements HttpClientAdapter {
  final _sites = <({String prefix, String name, _Site site})>[];
  final requests = <String>[];

  void serve(String prefix, String name, _Site site) =>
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

class _Harness {
  late Directory directory;
  late ModelDownloadSourceStore sources;
  final sites = _Sites();

  Future<void> setUp() async {
    SharedPreferences.setMockInitialValues({});
    sources = ModelDownloadSourceStore();
    directory = await Directory.systemTemp.createTemp('on-device-model-');
  }

  void tearDown() => directory.delete(recursive: true);

  void huggingFace(_Site site) => sites.serve(
      'https://huggingface.co/tester/model/resolve/hf1/', 'huggingface', site);

  void mirror(int index, _Site site) => sites.serve(
      'https://modelscope.cn/models/tester/model-$index/resolve/ms$index/',
      'mirror$index',
      site);

  OnDeviceModel model(ModelArtifact artifact) => OnDeviceModel.forTesting(
        runtime: _FakeRuntime(),
        artifact: artifact,
        cacheDirectory: () async => directory,
        sources: sources,
        client: (options) => Dio(options)..httpClientAdapter = sites,
      );

  File stored(ModelFile file) => File(p.join(
      directory.path, OnDeviceModel.storageDirectoryName, file.cacheName));

  File partial(ModelFile file) => File('${stored(file).path}.part');
}

Uint8List _noise(int seed, int length) {
  final data = Uint8List(length);
  var x = seed;
  for (var i = 0; i < length; i++) {
    x = (x * 1103515245 + 12345) & 0x7fffffff;
    data[i] = x >> 16;
  }
  return data;
}

ModelFile _file(String name, Uint8List bytes) => (
      sourceName: name,
      cacheName: name,
      size: bytes.length,
      hash: sha256.convert(bytes).toString(),
    );

ModelArtifact _artifact(List<ModelFile> files, {int mirrors = 1}) => (
      name: 'test',
      sizeLabel: '0',
      huggingFace: (repository: 'tester/model', revision: 'hf1'),
      modelScope: [
        for (var i = 0; i < mirrors; i++)
          (repository: 'tester/model-$i', revision: 'ms$i'),
      ],
      files: files,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Harness h;
  late Uint8List a;
  late ModelFile file;

  setUp(() async {
    h = _Harness();
    await h.setUp();
    a = _noise(1, 96 * 1024);
    file = _file('a.bin', a);
  });
  tearDown(() => h.tearDown());

  test('首选站点可用时不换源，下载后按 SHA-256 校验', () async {
    h.huggingFace(_Site({'a.bin': a}));
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface']);
    expect(h.sources.order,
        [ModelDownloadFamily.huggingFace, ModelDownloadFamily.modelScope]);
  });

  test('连不上 Hugging Face 时自动改用魔搭，之后的下载优先魔搭', () async {
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
    expect(h.sources.order,
        [ModelDownloadFamily.modelScope, ModelDownloadFamily.huggingFace]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ModelDownloadSourceStore.reachedKey), 'modelScope');

    h.stored(file).delete();
    await h.model(_artifact([file])).download();
    expect(h.sites.requests.sublist(2), ['a.bin mirror0']);
  });

  test('首选站点返回 404 时换下一个位置', () async {
    h.huggingFace(_Site({'a.bin': a})..status = 404);
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
  });

  test('所有站点都连不上时提示下载中断，之后可以继续重试', () async {
    final mirror = _Site({'a.bin': a})..unreachable = true;
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, mirror);

    final model = h.model(_artifact([file]));
    await model.download();
    expect(model.phase, OnDeviceModelPhase.networkError);
    expect(await h.stored(file).exists(), isFalse);

    mirror.unreachable = false;
    await model.download();
    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests, [
      'a.bin huggingface',
      'a.bin mirror0',
      'a.bin huggingface',
      'a.bin mirror0',
    ]);
  });

  test('选择魔搭后优先从魔搭下载', () async {
    h.huggingFace(_Site({'a.bin': a}));
    h.mirror(0, _Site({'a.bin': a}));
    await h.sources.select(ModelDownloadSource.modelScope);

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests, ['a.bin mirror0']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ModelDownloadSourceStore.choiceKey), 'modelScope');
  });

  test('改回自动后沿用上次连通的站点', () async {
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, _Site({'a.bin': a}));
    await h.sources.select(ModelDownloadSource.huggingFace);
    await h.model(_artifact([file])).download();
    await h.sources.select(ModelDownloadSource.automatic);

    expect(h.sources.choice, ModelDownloadSource.automatic);
    expect(h.sources.order,
        [ModelDownloadFamily.modelScope, ModelDownloadFamily.huggingFace]);
  });

  test('等待响应时暂停不会换源', () async {
    h.huggingFace(_Site({'a.bin': a})
      ..unreachable = true
      ..wait = const Duration(milliseconds: 400));
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    final pending = model.download();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(model.connecting, isTrue);
    expect(model.activeSource, ModelDownloadFamily.huggingFace);

    model.pause();
    await pending;

    expect(model.phase, OnDeviceModelPhase.paused);
    expect(h.sites.requests, ['a.bin huggingface']);
    expect(model.connecting, isFalse);
    expect(model.activeSource, isNull);
  });

  test('Hugging Face 下到一半断开后，魔搭从已下载处续传', () async {
    final huggingFace = _Site({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    await model.download();
    expect(model.phase, OnDeviceModelPhase.networkError);
    expect(await h.partial(file).length(), 30000);

    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests, [
      'a.bin huggingface',
      'a.bin @30000 huggingface',
      'a.bin @30000 mirror0',
    ]);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('魔搭小文件带 Range 返回 200 加 Content-Range 时按续传处理', () async {
    final huggingFace = _Site({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, _Site({'a.bin': a})..rangeAs200 = true);

    final model = h.model(_artifact([file]));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.last, 'a.bin @30000 mirror0');
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('站点不理会 Range 而返回完整文件时从头重写', () async {
    final huggingFace = _Site({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, _Site({'a.bin': a})..ignoreRange = true);

    final model = h.model(_artifact([file]));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.last, 'a.bin @30000 mirror0');
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('续传起点和本地进度对不上时不用这个位置', () async {
    final huggingFace = _Site({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, _Site({'a.bin': a})..shift = 100);
    h.mirror(1, _Site({'a.bin': a}));

    final model = h.model(_artifact([file], mirrors: 2));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.sublist(2),
        ['a.bin @30000 mirror0', 'a.bin @30000 mirror1']);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('响应长度和文件大小对不上时不采用这个位置的内容', () async {
    h.huggingFace(_Site({'a.bin': _noise(2, 1000)}));
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
  });

  test('魔搭副本内容和校验值对不上时换另一个副本', () async {
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, _Site({'a.bin': _noise(3, a.length)}));
    h.mirror(1, _Site({'a.bin': a}));

    final model = h.model(_artifact([file], mirrors: 2));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests,
        ['a.bin huggingface', 'a.bin mirror0', 'a.bin mirror1']);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('最后一个位置的内容也不对时提示校验失败且不留下文件', () async {
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, _Site({'a.bin': _noise(3, a.length)}));

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.integrityError);
    expect(await h.stored(file).exists(), isFalse);
    expect(await h.partial(file).exists(), isFalse);
  });

  test('传输中途连接被重置时提示下载中断并保留已下载部分', () async {
    final huggingFace = _Site({'a.bin': a})..cut = (at: 30000, reset: true);
    final mirror = _Site({'a.bin': a})..unreachable = true;
    h.huggingFace(huggingFace);
    h.mirror(0, mirror);

    final model = h.model(_artifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.networkError);
    expect(model.connecting, isFalse);
    expect(model.activeSource, isNull);
    expect(await h.partial(file).length(), 30000);

    huggingFace.unreachable = true;
    mirror.unreachable = false;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('下载时向界面报告正在连接和使用的站点', () async {
    h.huggingFace(_Site({'a.bin': a})..unreachable = true);
    h.mirror(0, _Site({'a.bin': a}));

    final model = h.model(_artifact([file]));
    final states = <String>[];
    model.addListener(
        () => states.add('${model.phase.name}${model.connecting ? '+' : ''}:'
            '${model.activeSource?.name}'));
    await model.download();

    expect(states.first, 'downloading+:huggingFace');
    expect(
        states,
        containsAllInOrder([
          'downloading+:modelScope',
          'downloading:modelScope',
          'verifying:modelScope',
        ]));
    expect(states.last, 'ready:null');
    expect(model.activeSource, isNull);
    expect(model.connecting, isFalse);
  });

  test('同一次安装的后续文件直接用上一次连通的站点', () async {
    final bBytes = _noise(4, 20000);
    final b = _file('b.bin', bBytes);
    h.huggingFace(_Site({'a.bin': a, 'b.bin': bBytes})..unreachable = true);
    h.mirror(0, _Site({'a.bin': a, 'b.bin': bBytes}));

    final model = h.model(_artifact([file, b]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests,
        ['a.bin huggingface', 'a.bin mirror0', 'b.bin mirror0']);
  });

  test('位置缺某个文件时只为这个文件换位置', () async {
    final bBytes = _noise(4, 20000);
    final cBytes = _noise(5, 20000);
    final b = _file('b.bin', bBytes);
    final c = _file('c.bin', cBytes);
    final all = {'a.bin': a, 'b.bin': bBytes, 'c.bin': cBytes};
    h.huggingFace(_Site(all)..missing.add('b.bin'));
    h.mirror(0, _Site(all)..missing.add('b.bin'));
    h.mirror(1, _Site(all));

    final model = h.model(_artifact([file, b, c], mirrors: 2));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests, [
      'a.bin huggingface',
      'b.bin huggingface',
      'b.bin mirror0',
      'b.bin mirror1',
      'c.bin mirror0',
    ]);
    expect(await h.stored(c).readAsBytes(), equals(cBytes));
  });
}
