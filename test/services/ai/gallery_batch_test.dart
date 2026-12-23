import 'dart:async';
import 'package:beecount/services/ai/gallery_batch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('5 张图片最多同时识别 4 张，乱序返回仍按图片顺序写入，识别失败可单独重试', () async {
    final gates = List.generate(5, (_) => Completer<int>());
    final starts = <int>[], writes = <int>[];
    final pending = runGalleryBatch<int, int>(
        indices: [0, 1, 2, 3, 4],
        recognize: (i) {
          starts.add(i);
          return gates[i].future;
        },
        save: (i, n) async {
          expect(n, i);
          writes.add(i);
          return n;
        });
    await Future<void>.delayed(Duration.zero);
    expect(starts, [0, 1, 2, 3]);
    gates[3].complete(3);
    gates[2].complete(2);
    gates[1].complete(1);
    await Future<void>.delayed(Duration.zero);
    expect(writes, isEmpty);
    gates[0].complete(0);
    await Future<void>.delayed(Duration.zero);
    expect(starts, [0, 1, 2, 3, 4]);
    gates[4].completeError(StateError('offline'));
    final results = await pending;
    expect(writes, [0, 1, 2, 3]);
    expect(results.where((r) => r.retryable).map((r) => r.index), [4]);
  });
  test('写账后异常不能重跑整张图', () async {
    final results = await runGalleryBatch<int, int>(
        indices: [8, 9],
        recognize: (i) async => i,
        save: (i, n) async {
          if (i == 8) throw StateError('write');
          return n;
        });
    expect(results.first.retryable, isFalse);
    expect(results.last.value, 9);
  });
  test('concurrency: 1 严格串行识别并保存（<= 0 自动钳位为 1）', () async {
    final gates = List.generate(3, (_) => Completer<int>());
    final starts = <int>[], saves = <int>[];
    var inFlight = 0, maxInFlight = 0;
    final pending = runGalleryBatch<int, int>(
      indices: [0, 1, 2],
      concurrency: 1,
      recognize: (i) async {
        starts.add(i);
        inFlight++;
        if (inFlight > maxInFlight) maxInFlight = inFlight;
        try {
          return await gates[i].future;
        } finally {
          inFlight--;
        }
      },
      save: (i, n) async {
        saves.add(i);
        return n;
      },
    );
    await Future<void>.delayed(Duration.zero);
    expect(starts, [0]);
    expect(saves, isEmpty);
    gates[0].complete(0);
    await Future<void>.delayed(Duration.zero);
    expect(saves, [0]);
    expect(starts, [0, 1]);
    gates[1].complete(1);
    await Future<void>.delayed(Duration.zero);
    expect(saves, [0, 1]);
    expect(starts, [0, 1, 2]);
    gates[2].complete(2);
    final results = await pending;
    expect(maxInFlight, 1);
    expect(saves, [0, 1, 2]);
    expect(results.map((r) => r.value), [0, 1, 2]);

    final clamped = await runGalleryBatch<int, int>(
      indices: [10, 11],
      concurrency: 0,
      recognize: (i) async => i,
      save: (i, n) async => n,
    );
    expect(clamped.map((r) => r.value), [10, 11]);
  });
}
