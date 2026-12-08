import 'dart:io';

import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/services/ai/ai_capture_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiCaptureQueueNotifier', () {
    test('processes batch sequentially with buffer without overlapping',
        () async {
      var active = 0;
      var maxActive = 0;
      final order = <String>[];

      final queue = AiCaptureQueueNotifier(
        sequenceBuffer: const Duration(milliseconds: 30),
        retryDelay: const Duration(milliseconds: 50),
        extractor: (job) async {
          active++;
          if (active > maxActive) maxActive = active;
          order.add(job.label);
          await Future<void>.delayed(const Duration(milliseconds: 10));
          active--;
          return [
            BillInfo(
              type: BillType.expense,
              amount: 12.5,
              note: job.label,
            ),
          ];
        },
      );

      queue.enqueueBatch(
        [File('a.jpg'), File('b.jpg'), File('c.jpg')],
        ledgerId: 1,
      );

      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(maxActive, 1);
      expect(order, ['a.jpg', 'b.jpg', 'c.jpg']);
      expect(queue.state.length, 3);
      expect(
        queue.state.every((j) => j.status == CaptureJobStatus.ready),
        isTrue,
      );

      final first = queue.consumeNextReady();
      expect(first?.note, 'a.jpg');
      expect(queue.state.length, 2);
      queue.dispose();
    });

    test(
        'auto-retries once after retryDelay, then waits for manual retry on 2nd failure',
        () async {
      var calls = 0;
      var shouldFail = true;

      final queue = AiCaptureQueueNotifier(
        sequenceBuffer: Duration.zero,
        retryDelay: const Duration(milliseconds: 40),
        extractor: (job) async {
          calls++;
          if (shouldFail) {
            throw StateError('Simulated network error');
          }
          return [
            const BillInfo(
              type: BillType.expense,
              amount: 25.0,
              note: 'recovered',
            ),
          ];
        },
      );

      queue.enqueueBatch([File('receipt.jpg')], ledgerId: 1);

      // Wait for 1st failure -> waitingRetry -> auto-retry -> 2nd failure -> failed
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(calls, 2);
      expect(queue.state.single.status, CaptureJobStatus.failed);
      expect(queue.state.single.errorMessage, isNotEmpty);

      // Now user inspects error and taps manual retry
      shouldFail = false;
      queue.retryManual(queue.state.single.id);
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(calls, 3);
      expect(queue.state.single.status, CaptureJobStatus.ready);
      expect(queue.consumeNextReady()?.note, 'recovered');
      queue.dispose();
    });
  });
}
