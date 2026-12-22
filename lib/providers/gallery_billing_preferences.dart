import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final galleryBillingPreferencesProvider =
    AsyncNotifierProvider<GalleryBillingPreferences, bool>(
        GalleryBillingPreferences.new);

class GalleryBillingPreferences extends AsyncNotifier<bool> {
  static const _enabled = 'galleryBillingMultiSelect';

  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabled) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabled, value);
    state = AsyncData(value);
  }
}
