import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/ai/providers/ai_provider_manager.dart';

/// 云同步不得携带 / 接受明文 API Key
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Map<String, dynamic> providerJson(String id, String key) => {
        'id': id,
        'name': 'Test-$id',
        'isBuiltIn': false,
        'apiKey': key,
        'baseUrl': 'https://api.example.com/v1',
        'textModel': 'm',
        'visionModel': '',
        'audioModel': '',
        'createdAt': '2026-12-01T00:00:00.000Z',
      };

  group('AI API Key 不随云同步', () {
    test('snapshotForSync 的 providers 不含 apiKey', () async {
      SharedPreferences.setMockInitialValues({
        'ai_providers_v2': jsonEncode([providerJson('p1', 'sk-local-secret')]),
      });

      final snapshot = await AIProviderManager.snapshotForSync();
      final providers = snapshot['providers'] as List;
      expect(providers, isNotEmpty);
      for (final p in providers) {
        expect((p as Map).containsKey('apiKey'), isFalse);
      }
    });

    test('applyFromServer 丢弃云端下发的 apiKey，保留本机 Key', () async {
      SharedPreferences.setMockInitialValues({
        'ai_providers_v2': jsonEncode([providerJson('p1', 'sk-local-secret')]),
      });

      await AIProviderManager.applyFromServer({
        'providers': [providerJson('p1', 'sk-from-server')],
      });

      final providers = await AIProviderManager.getProviders();
      final p1 = providers.firstWhere((p) => p.id == 'p1');
      expect(p1.apiKey, 'sk-local-secret');
    });

    test('applyFromServer 云端新增 provider 的 apiKey 置空', () async {
      SharedPreferences.setMockInitialValues({
        'ai_providers_v2': jsonEncode([providerJson('p1', 'sk-local-secret')]),
      });

      await AIProviderManager.applyFromServer({
        'providers': [
          providerJson('p1', 'sk-local-secret'),
          providerJson('p2', 'sk-from-server'),
        ],
      });

      final providers = await AIProviderManager.getProviders();
      final p2 = providers.firstWhere((p) => p.id == 'p2');
      expect(p2.apiKey, '');
    });
  });
}
