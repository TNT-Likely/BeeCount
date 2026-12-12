typedef GalleryOutcome<T> = ({int index, T? value, bool retryable});

/// Only recognition is concurrent. A save may have committed some bills before
/// throwing, so it must never be retried at image granularity.
Future<List<GalleryOutcome<R>>>
    runGalleryBatch<T extends Object, R extends Object>({
  required List<int> indices,
  required int concurrency,
  required Future<T> Function(int index) recognize,
  required Future<R> Function(int index, T recognized) save,
  void Function(int completed)? onProgress,
}) async {
  final width = concurrency.clamp(1, 4);
  final results = <GalleryOutcome<R>>[];
  for (var start = 0; start < indices.length; start += width) {
    final group = indices.skip(start).take(width).toList();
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
