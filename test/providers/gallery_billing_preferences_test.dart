import 'package:beecount/providers/gallery_billing_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('single image default; multi-select and concurrency survive restart',
      () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);
    expect(await first.read(galleryBillingPreferencesProvider.future),
        (enabled: false, concurrency: 1));
    final settings = first.read(galleryBillingPreferencesProvider.notifier);
    await settings.setEnabled(true);
    await settings.setConcurrency(3);
    final next = ProviderContainer();
    addTearDown(next.dispose);
    expect(await next.read(galleryBillingPreferencesProvider.future),
        (enabled: true, concurrency: 3));
  });
}
