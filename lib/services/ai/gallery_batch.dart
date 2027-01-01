// 相册多选记账的内部识别并发上限在此调整。每批最多同时识别 4 张，保存仍按选图顺序执行。
const _galleryRecognitionConcurrency = 4;

typedef GalleryOutcome<T> = ({int index, T? value, bool retryable});

/// Only recognition is concurrent. A save may have committed some bills before
/// throwing, so it must never be retried at image granularity.
Future<List<GalleryOutcome<R>>>
    runGalleryBatch<T extends Object, R extends Object>({
  required List<int> indices,
  required Future<T> Function(int index) recognize,
  required Future<R> Function(int index, T recognized) save,
  void Function(int completed)? onProgress,
  int concurrency = _galleryRecognitionConcurrency,
}) async {
  final step = concurrency < 1 ? 1 : concurrency;
  final results = <GalleryOutcome<R>>[];
  for (var start = 0; start < indices.length; start += step) {
    final group = indices.skip(start).take(step).toList();
    final recognized = await Future.wait(group.map((index) async {
      try {
        return await recognize(index);
      } catch (_) {
        return null;
      }
    }));
    for (var j = 0; j < group.length; j++) {
      final index = group[j], data = recognized[j];
      R? value;
      if (data != null) {
        try {
          value = await save(index, data);
        } catch (_) {/* May already be committed. */}
      }
      results.add((index: index, value: value, retryable: data == null));
      onProgress?.call(results.length);
    }
  }
  return results;
}
