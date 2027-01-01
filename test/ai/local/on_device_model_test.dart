import 'dart:typed_data';

import 'package:beecount/ai/local/on_device_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_download_sites.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DownloadHarness h;
  late Uint8List a;
  late ModelFile file;

  setUp(() async {
    h = DownloadHarness();
    await h.setUp();
    a = noise(1, 96 * 1024);
    file = modelFile('a.bin', a);
  });
  tearDown(() => h.tearDown());

  test('首选站点可用时不换源，下载后按 SHA-256 校验', () async {
    h.huggingFace(FakeSite({'a.bin': a}));
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface']);
    expect(h.sources.order,
        [ModelDownloadFamily.huggingFace, ModelDownloadFamily.modelScope]);
  });

  test('连不上 Hugging Face 时自动改用魔搭，之后的下载优先魔搭', () async {
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
    expect(h.sources.order,
        [ModelDownloadFamily.modelScope, ModelDownloadFamily.huggingFace]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ModelDownloadSourceStore.reachedKey), 'modelScope');

    h.stored(file).delete();
    await h.model(testArtifact([file])).download();
    expect(h.sites.requests.sublist(2), ['a.bin mirror0']);
  });

  test('首选站点返回 404 时换下一个位置', () async {
    h.huggingFace(FakeSite({'a.bin': a})..status = 404);
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
  });

  test('所有站点都连不上时提示下载中断，之后可以继续重试', () async {
    final mirror = FakeSite({'a.bin': a})..unreachable = true;
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, mirror);

    final model = h.model(testArtifact([file]));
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
    h.huggingFace(FakeSite({'a.bin': a}));
    h.mirror(0, FakeSite({'a.bin': a}));
    await h.sources.select(ModelDownloadSource.modelScope);

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests, ['a.bin mirror0']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(ModelDownloadSourceStore.choiceKey), 'modelScope');
  });

  test('改回自动后沿用上次连通的站点', () async {
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': a}));
    await h.sources.select(ModelDownloadSource.huggingFace);
    await h.model(testArtifact([file])).download();
    await h.sources.select(ModelDownloadSource.automatic);

    expect(h.sources.choice, ModelDownloadSource.automatic);
    expect(h.sources.order,
        [ModelDownloadFamily.modelScope, ModelDownloadFamily.huggingFace]);
  });

  test('等待响应时暂停不会换源', () async {
    h.huggingFace(FakeSite({'a.bin': a})
      ..unreachable = true
      ..wait = const Duration(milliseconds: 400));
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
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
    final huggingFace = FakeSite({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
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
    final huggingFace = FakeSite({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, FakeSite({'a.bin': a})..rangeAs200 = true);

    final model = h.model(testArtifact([file]));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.last, 'a.bin @30000 mirror0');
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('站点不理会 Range 而返回完整文件时从头重写', () async {
    final huggingFace = FakeSite({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, FakeSite({'a.bin': a})..ignoreRange = true);

    final model = h.model(testArtifact([file]));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.last, 'a.bin @30000 mirror0');
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('续传起点和本地进度对不上时不用这个位置', () async {
    final huggingFace = FakeSite({'a.bin': a})..cut = (at: 30000, reset: false);
    h.huggingFace(huggingFace);
    h.mirror(0, FakeSite({'a.bin': a})..shift = 100);
    h.mirror(1, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file], mirrors: 2));
    await model.download();
    huggingFace.unreachable = true;
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests.sublist(2),
        ['a.bin @30000 mirror0', 'a.bin @30000 mirror1']);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('响应长度和文件大小对不上时不采用这个位置的内容', () async {
    h.huggingFace(FakeSite({'a.bin': noise(2, 1000)}));
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(await h.stored(file).readAsBytes(), equals(a));
    expect(h.sites.requests, ['a.bin huggingface', 'a.bin mirror0']);
  });

  test('魔搭副本内容和校验值对不上时换另一个副本', () async {
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': noise(3, a.length)}));
    h.mirror(1, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file], mirrors: 2));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests,
        ['a.bin huggingface', 'a.bin mirror0', 'a.bin mirror1']);
    expect(await h.stored(file).readAsBytes(), equals(a));
  });

  test('最后一个位置的内容也不对时提示校验失败且不留下文件', () async {
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': noise(3, a.length)}));

    final model = h.model(testArtifact([file]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.integrityError);
    expect(await h.stored(file).exists(), isFalse);
    expect(await h.partial(file).exists(), isFalse);
  });

  test('传输中途连接被重置时提示下载中断并保留已下载部分', () async {
    final huggingFace = FakeSite({'a.bin': a})..cut = (at: 30000, reset: true);
    final mirror = FakeSite({'a.bin': a})..unreachable = true;
    h.huggingFace(huggingFace);
    h.mirror(0, mirror);

    final model = h.model(testArtifact([file]));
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
    h.huggingFace(FakeSite({'a.bin': a})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': a}));

    final model = h.model(testArtifact([file]));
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
    final bBytes = noise(4, 20000);
    final b = modelFile('b.bin', bBytes);
    h.huggingFace(FakeSite({'a.bin': a, 'b.bin': bBytes})..unreachable = true);
    h.mirror(0, FakeSite({'a.bin': a, 'b.bin': bBytes}));

    final model = h.model(testArtifact([file, b]));
    await model.download();

    expect(model.phase, OnDeviceModelPhase.ready);
    expect(h.sites.requests,
        ['a.bin huggingface', 'a.bin mirror0', 'b.bin mirror0']);
  });

  test('位置缺某个文件时只为这个文件换位置', () async {
    final bBytes = noise(4, 20000);
    final cBytes = noise(5, 20000);
    final b = modelFile('b.bin', bBytes);
    final c = modelFile('c.bin', cBytes);
    final all = {'a.bin': a, 'b.bin': bBytes, 'c.bin': cBytes};
    h.huggingFace(FakeSite(all)..missing.add('b.bin'));
    h.mirror(0, FakeSite(all)..missing.add('b.bin'));
    h.mirror(1, FakeSite(all));

    final model = h.model(testArtifact([file, b, c], mirrors: 2));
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
