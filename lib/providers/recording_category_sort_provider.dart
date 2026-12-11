import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/recording_category_usage.dart';

final recordingCategorySortProvider = AsyncNotifierProvider<
    RecordingCategorySortPreference, RecordingCategorySort>(
  RecordingCategorySortPreference.new,
);

class RecordingCategorySortPreference
    extends AsyncNotifier<RecordingCategorySort> {
  static const preferenceKey = 'recording_category_sort';

  Future<void> _pendingWrite = Future<void>.value();

  @override
  Future<RecordingCategorySort> build() async {
    final preferences = await SharedPreferences.getInstance();
    return switch (preferences.get(preferenceKey)) {
      'count' => RecordingCategorySort.count,
      'recent' => RecordingCategorySort.recent,
      _ => RecordingCategorySort.custom,
    };
  }

  Future<void> setSort(RecordingCategorySort sort) {
    final write = _pendingWrite.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      try {
        if (!await preferences.setString(preferenceKey, sort.name)) {
          throw StateError('Could not save recording category sort');
        }
      } catch (_) {
        await preferences.reload();
        rethrow;
      }
      state = AsyncData(sort);
    });
    _pendingWrite =
        write.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return write;
  }
}
