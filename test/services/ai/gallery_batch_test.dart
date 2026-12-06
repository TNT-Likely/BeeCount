import 'dart:async';
import 'package:beecount/services/ai/gallery_batch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('识别有并发上限，乱序返回仍按图片顺序写入，识别失败可单独重试', () async {
    final gates = List.generate(3, (_) => Completer<int>());
    final starts = <int>[], writes = <int>[];
    final pending = runGalleryBatch<int, int>(
        indices: [0, 1, 2],
        concurrency: 2,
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
    expect(starts, [0, 1]);
    gates[1].complete(1);
    await Future<void>.delayed(Duration.zero);
    expect(writes, isEmpty);
    gates[0].complete(0);
    await Future<void>.delayed(Duration.zero);
    gates[2].completeError(StateError('offline'));
    final results = await pending;
    expect(writes, [0, 1]);
    expect(results.where((r) => r.retryable).map((r) => r.index), [2]);
  });
  test('写账后异常不能重跑整张图', () async {
    final results = await runGalleryBatch<int, int>(
        indices: [8, 9],
        concurrency: 1,
        recognize: (i) async => i,
        save: (i, n) async {
          if (i == 8) throw StateError('write');
          return n;
        });
    expect(results.first.retryable, isFalse);
    expect(results.last.value, 9);
  });
}
