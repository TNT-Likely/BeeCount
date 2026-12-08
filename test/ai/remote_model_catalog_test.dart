import 'package:beecount/ai/providers/remote_model_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('RemoteModel normalization & capabilities', () {
    test('normalizes OpenRouter model names and preserves exact id', () {
      final model = RemoteModel.fromJson({
        'id': 'google/gemma-3-27b-it:free',
        'name': 'Google: Gemma 3 27B Instruct (free)',
        'pricing': {'prompt': '0', 'completion': '0'},
        'architecture': {
          'input_modalities': ['text', 'image'],
        },
      });

      expect(model.id, 'google/gemma-3-27b-it:free');
      expect(model.displayName, 'Gemma 3 27B Instruct');
      expect(model.vendor, 'google');
      expect(model.isFree, isTrue);
      expect(model.isRecommended, isTrue);
      expect(model.capabilityLabels, ['Text', 'Vision']);
      expect(model.supports('vision'), isTrue);
      expect(model.supports('speech'), isFalse);
    });

    test('normalizes Gemini model ids and infers capabilities', () {
      final model = RemoteModel.fromJson({
        'id': 'models/gemini-2.5-flash-lite',
      });

      expect(model.id, 'gemini-2.5-flash-lite');
      expect(model.displayName, 'Gemini 2.5 Flash Lite');
      expect(model.vendor, 'Google');
      expect(model.isFree, isTrue);
      expect(model.isRecommended, isTrue);
      expect(model.capabilityLabels, ['Text', 'Vision', 'Audio']);
    });

    test('parses LM Studio VLM load state and capabilities', () {
      final model = RemoteModel.fromJson({
        'id': 'qwen2.5-vl-7b-instruct',
        'type': 'vlm',
        'state': 'loaded',
      });

      expect(model.displayName, 'Qwen2.5 VL 7B Instruct');
      expect(model.loadState, ModelLoadState.loaded);
      expect(model.capabilityLabels, ['Text', 'Vision']);
    });
  });

  group('FavoriteModelsStore', () {
    test('persists and toggles favorite model ids', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await FavoriteModelsStore.load(), isEmpty);

      final added = await FavoriteModelsStore.toggle('openrouter/free');
      expect(added, {'openrouter/free'});
      expect(await FavoriteModelsStore.load(), {'openrouter/free'});

      final removed = await FavoriteModelsStore.toggle('openrouter/free');
      expect(removed, isEmpty);
      expect(await FavoriteModelsStore.load(), isEmpty);
    });
  });
}
