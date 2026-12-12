import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef GalleryPreferences = ({bool enabled, int concurrency});

final galleryBillingPreferencesProvider =
    AsyncNotifierProvider<GalleryBillingPreferences, GalleryPreferences>(
        GalleryBillingPreferences.new);

class GalleryBillingPreferences extends AsyncNotifier<GalleryPreferences> {
  static const _enabled = 'galleryBillingMultiSelect',
      _concurrency = 'galleryBillingConcurrency';
  @override
  Future<GalleryPreferences> build() async {
    final p = await SharedPreferences.getInstance();
    return (
      enabled: p.getBool(_enabled) ?? false,
      concurrency: (p.getInt(_concurrency) ?? 1).clamp(1, 4)
    );
  }

  Future<void> setEnabled(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_enabled, value);
    state = AsyncData(
        (enabled: value, concurrency: state.requireValue.concurrency));
  }

  Future<void> setConcurrency(int value) async {
    final p = await SharedPreferences.getInstance();
    final limit = value.clamp(1, 4);
    await p.setInt(_concurrency, limit);
    state =
        AsyncData((enabled: state.requireValue.enabled, concurrency: limit));
  }
}
