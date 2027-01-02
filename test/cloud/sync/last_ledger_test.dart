import 'dart:convert';

import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

class _Auth extends FakeBeeCountCloudAuthService {
  @override
  Future<String> requireAccessToken() async => 'synthetic-token';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('仅按云端错误码识别最后一本保护，不把其他冲突误判为账本数量不足', () async {
    var code = 'LAST_LEDGER';
    final sdk = BeeCountCloudStorageService(
      baseUrl: 'https://qa.invalid',
      apiPrefix: '/api/v1',
      auth: _Auth(),
      httpClient: MockClient((request) async {
        expect(request.url.path, '/api/v1/sync/push');
        final change = (jsonDecode(request.body)['changes'] as List).single;
        expect(change['entity_type'], 'ledger_snapshot');
        expect(change['action'], 'delete');
        return http.Response(
            jsonEncode({
              'error': {'code': code}
            }),
            409);
      }),
    );
    await expectLater(sdk.delete(path: 'ledger_1.json'),
        throwsA(isA<BeeCountCloudLastLedgerException>()));
    code = 'WRITE_CONFLICT';
    await expectLater(
        sdk.delete(path: 'ledger_1.json'),
        throwsA(allOf(isA<CloudStorageException>(),
            isNot(isA<BeeCountCloudLastLedgerException>()))));
  });
}
