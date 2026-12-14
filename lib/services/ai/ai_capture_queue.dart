import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/core/bill_info.dart';
import '../../ai/core/prompt_builder.dart';
import '../../ai/providers/ai_provider_factory.dart';
import '../../providers/ai_chat_providers.dart';
import 'billing_image_service.dart';

enum CaptureJobStatus { queued, running, waitingRetry, failed, ready }

typedef ConsumedCaptureBill = ({
  BillInfo bill,
  List<File> files,
  bool keepOriginal,
});

class CaptureJob {
  final String id;
  final List<File> files;
  final int ledgerId;
  final bool keepOriginal;
  final String label;
  final CaptureJobStatus status;
  final int attempts;
  final String? errorMessage;
  final List<BillInfo> bills;
  final DateTime createdAt;
  final DateTime? retryAfter;

  const CaptureJob({
    required this.id,
    required this.files,
    required this.ledgerId,
    this.keepOriginal = false,
    required this.label,
    this.status = CaptureJobStatus.queued,
    this.attempts = 0,
    this.errorMessage,
    this.bills = const [],
    required this.createdAt,
    this.retryAfter,
  });

  CaptureJob copyWith({
    CaptureJobStatus? status,
    int? attempts,
    String? errorMessage,
    bool clearError = false,
    List<BillInfo>? bills,
    DateTime? retryAfter,
    bool clearRetryAfter = false,
  }) {
    return CaptureJob(
      id: id,
      files: files,
      ledgerId: ledgerId,
      keepOriginal: keepOriginal,
      label: label,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      bills: bills ?? this.bills,
      createdAt: createdAt,
      retryAfter: clearRetryAfter ? null : (retryAfter ?? this.retryAfter),
    );
  }
}

typedef CaptureExtractor = Future<List<BillInfo>> Function(CaptureJob job);

/// Non-blocking sequential AI receipt/image extraction queue.
///
/// - Processes one job at a time with a [sequenceBuffer] (default 1s) between jobs.
/// - On first failure, schedules a single automatic retry after [retryDelay]
///   (default 15s) only when no other job is active.
/// - On second failure, marks the job [CaptureJobStatus.failed] so the user can
///   inspect the error via the info (`i`) icon and manually retry or dismiss.
class AiCaptureQueueNotifier extends StateNotifier<List<CaptureJob>> {
  AiCaptureQueueNotifier({
    required CaptureExtractor extractor,
    this.sequenceBuffer = const Duration(seconds: 1),
    this.retryDelay = const Duration(seconds: 15),
  })  : _extractor = extractor,
        super(const []);

  final CaptureExtractor _extractor;
  final Duration sequenceBuffer;
  final Duration retryDelay;

  final Map<String, Timer> _retryTimers = {};
  int _nextId = 1;
  bool _pumping = false;
  bool _hasExecutedAny = false;

  /// Enqueues each file as a sequential job so batch or back-to-back captures
  /// never block the UI and respect the 1s inter-job buffer.
  void enqueueBatch(
    List<File> files, {
    required int ledgerId,
    bool keepOriginal = false,
  }) {
    if (files.isEmpty) return;
    final now = DateTime.now();
    final newJobs = [
      for (final file in files)
        CaptureJob(
          id: 'cap_${_nextId++}',
          files: [file],
          ledgerId: ledgerId,
          keepOriginal: keepOriginal,
          label: _fileLabel(file),
          createdAt: now,
        ),
    ];
    state = [...state, ...newJobs];
    unawaited(_pump());
  }

  static String _fileLabel(File file) {
    final normalized = file.path.replaceAll('\\', '/');
    final name = normalized.split('/').last;
    return name.isEmpty ? 'Receipt' : name;
  }

  /// Manually retries a failed (or waiting) job.
  void retryManual(String jobId) {
    _retryTimers.remove(jobId)?.cancel();
    state = [
      for (final j in state)
        if (j.id == jobId)
          j.copyWith(
            status: CaptureJobStatus.queued,
            clearError: true,
            clearRetryAfter: true,
          )
        else
          j,
    ];
    unawaited(_pump());
  }

  /// Removes a job from the queue.
  void dismiss(String jobId) {
    _retryTimers.remove(jobId)?.cancel();
    state = state.where((j) => j.id != jobId).toList();
  }

  /// Pops and returns the next ready [BillInfo] (keeping remaining bills from
  /// the same job if an image yielded multiple bills).
  BillInfo? consumeNextReady() => consumeNextReadyWithFiles()?.bill;

  /// Pops and returns the next ready [BillInfo] along with its source image
  /// files and [keepOriginal] preference.
  ConsumedCaptureBill? consumeNextReadyWithFiles() {
    final idx = state.indexWhere(
      (j) => j.status == CaptureJobStatus.ready && j.bills.isNotEmpty,
    );
    if (idx < 0) return null;
    return _consumeAt(idx);
  }

  /// Pops and returns the next ready [BillInfo] from a specific [jobId] along
  /// with its source image files.
  ConsumedCaptureBill? consumeJobWithFiles(String jobId) {
    final idx = state.indexWhere(
      (j) =>
          j.id == jobId &&
          j.status == CaptureJobStatus.ready &&
          j.bills.isNotEmpty,
    );
    if (idx < 0) return null;
    return _consumeAt(idx);
  }

  ConsumedCaptureBill _consumeAt(int idx) {
    final job = state[idx];
    final nextBill = job.bills.first;
    final remaining = job.bills.skip(1).toList();
    if (remaining.isEmpty) {
      state = [
        for (var i = 0; i < state.length; i++)
          if (i != idx) state[i],
      ];
    } else {
      state = [
        for (var i = 0; i < state.length; i++)
          if (i == idx) job.copyWith(bills: remaining) else state[i],
      ];
    }
    return (bill: nextBill, files: job.files, keepOriginal: job.keepOriginal);
  }

  Future<void> _pump() async {
    if (_pumping) return;
    _pumping = true;
    try {
      while (mounted) {
        if (state.any((j) => j.status == CaptureJobStatus.running)) {
          break;
        }

        var nextIdx =
            state.indexWhere((j) => j.status == CaptureJobStatus.queued);
        if (nextIdx < 0) {
          final now = DateTime.now();
          nextIdx = state.indexWhere(
            (j) =>
                j.status == CaptureJobStatus.waitingRetry &&
                j.retryAfter != null &&
                !now.isBefore(j.retryAfter!),
          );
          if (nextIdx < 0) break;
        }

        if (_hasExecutedAny && sequenceBuffer > Duration.zero) {
          await Future<void>.delayed(sequenceBuffer);
          if (!mounted) break;
          nextIdx = state.indexWhere(
            (j) =>
                j.status == CaptureJobStatus.queued ||
                (j.status == CaptureJobStatus.waitingRetry &&
                    j.retryAfter != null &&
                    !DateTime.now().isBefore(j.retryAfter!)),
          );
          if (nextIdx < 0) break;
        }

        final job = state[nextIdx];
        final attemptNum = job.attempts + 1;
        _retryTimers.remove(job.id)?.cancel();

        state = [
          for (final j in state)
            if (j.id == job.id)
              j.copyWith(
                status: CaptureJobStatus.running,
                attempts: attemptNum,
                clearError: true,
                clearRetryAfter: true,
              )
            else
              j,
        ];
        _hasExecutedAny = true;

        try {
          final bills = await _extractor(job);
          if (!mounted) break;
          if (bills.isEmpty) {
            throw StateError('No expense details found in image');
          }
          if (!state.any((j) => j.id == job.id)) continue;
          state = [
            for (final j in state)
              if (j.id == job.id)
                j.copyWith(
                  status: CaptureJobStatus.ready,
                  bills: bills,
                  clearError: true,
                )
              else
                j,
          ];
        } catch (e) {
          if (!mounted) break;
          if (!state.any((j) => j.id == job.id)) continue;
          final msg = AIProviderFactory.userFacingError(e);
          if (attemptNum == 1) {
            final retryAt = DateTime.now().add(retryDelay);
            state = [
              for (final j in state)
                if (j.id == job.id)
                  j.copyWith(
                    status: CaptureJobStatus.waitingRetry,
                    errorMessage: msg,
                    retryAfter: retryAt,
                  )
                else
                  j,
            ];
            _scheduleAutoRetry(job.id);
          } else {
            state = [
              for (final j in state)
                if (j.id == job.id)
                  j.copyWith(
                    status: CaptureJobStatus.failed,
                    errorMessage: msg,
                    clearRetryAfter: true,
                  )
                else
                  j,
            ];
          }
        }
      }
    } finally {
      _pumping = false;
    }
  }

  void _scheduleAutoRetry(String jobId) {
    _retryTimers.remove(jobId)?.cancel();
    _retryTimers[jobId] = Timer(retryDelay, () {
      _retryTimers.remove(jobId);
      if (!mounted) return;
      final hasActive = state.any(
        (j) =>
            j.status == CaptureJobStatus.running ||
            j.status == CaptureJobStatus.queued,
      );
      if (!hasActive) {
        state = [
          for (final j in state)
            if (j.id == jobId && j.status == CaptureJobStatus.waitingRetry)
              j.copyWith(status: CaptureJobStatus.queued, clearRetryAfter: true)
            else
              j,
        ];
        unawaited(_pump());
      }
    });
  }

  @override
  void dispose() {
    for (final t in _retryTimers.values) {
      t.cancel();
    }
    _retryTimers.clear();
    super.dispose();
  }
}

final aiCaptureQueueProvider =
    StateNotifierProvider<AiCaptureQueueNotifier, List<CaptureJob>>(
  (ref) {
    final bookkeeper = ref.read(aiBookkeeperProvider);
    final imageService = BillingImageService();
    return AiCaptureQueueNotifier(
      extractor: (job) async {
        final prepared = await imageService.prepare(
          job.files.first,
          keepOriginal: job.keepOriginal,
        );
        try {
          return await bookkeeper.extractImageBills(
            image: prepared.recognition,
            ledgerId: job.ledgerId,
            billGuard: PromptBuilder.billGuardForImage,
          );
        } finally {
          await prepared.dispose();
        }
      },
    );
  },
);
