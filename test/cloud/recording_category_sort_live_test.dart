import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/recording_category_usage.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/providers/recording_category_sort_provider.dart';
import 'package:beecount/providers/sync_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../integration_test/support/recurring_cloud_case.dart'
    show email, origin, password, qaRequest, registerQa, runId;

const _key = RecordingCategorySortPreference.preferenceKey;
const _legacyCloud = bool.fromEnvironment('QA_LEGACY_PROFILE');

class _Runtime extends ActiveCloudRuntimeController {
  _Runtime(this.runtime);

  final ActiveCloudRuntime runtime;

  @override
  Future<ActiveCloudRuntime?> build() async => runtime;
}

class _Client {
  _Client(this.container, this.cloud, this.runtime, this.db);

  final ProviderContainer container;
  final BeeCountCloudProvider cloud;
  final ActiveCloudRuntime runtime;
  final BeeDatabase db;
  bool _closed = false;

  RecordingCategorySortPreference get preference =>
      container.read(recordingCategorySortProvider.notifier);
  RecordingCategorySort? get sort =>
      container.read(recordingCategorySortProvider).valueOrNull;
  String? get deviceId =>
      (cloud.auth as BeeCountCloudAuthService).currentDeviceId;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    container.dispose();
    await runtime.close();
    await db.close();
  }
}

Future<_Client> _openClient(String address, {String? savedSort}) async {
  SharedPreferences.setMockInitialValues({
    'auto_sync': false,
    if (savedSort != null) _key: savedSort,
  });
  final cloud = BeeCountCloudProvider();
  await cloud.initialize({'baseUrl': origin});
  await cloud.auth.signInWithEmail(email: address, password: password);
  final db = BeeDatabase.forTesting(NativeDatabase.memory());
  final tracker = ChangeTracker(db);
  final repo = LocalRepository(db, changeTracker: tracker);
  final engine =
      SyncEngine(db: db, provider: cloud, changeTracker: tracker, repo: repo);
  final config = CloudServiceConfig(
      type: CloudBackendType.beecountCloud,
      name: 'QA',
      beecountCloudBaseUrl: origin);
  final runtime = ActiveCloudRuntime(
    config: config,
    provider: cloud,
    auth: cloud.auth,
    syncService: engine,
    syncEngine: engine,
    identity: ActiveCloudRuntime.identityFor(config),
  );
  final container = ProviderContainer(overrides: [
    databaseProvider.overrideWithValue(db),
    repositoryProvider.overrideWithValue(repo),
    currentLedgerIdProvider.overrideWith((ref) => 0),
    activeCloudRuntimeProvider.overrideWith(() => _Runtime(runtime)),
  ]);
  final client = _Client(container, cloud, runtime, db);
  addTearDown(client.close);
  await container.read(activeCloudRuntimeProvider.future);
  await container.read(recordingCategorySortProvider.future);
  final connected = cloud.realtimeEvents
      .firstWhere((event) => event.type == 'connected')
      .timeout(const Duration(seconds: 20));
  expect(container.read(syncServiceProvider), same(engine));
  await connected;
  return client;
}

Future<void> _waitFor(String description, Future<bool> Function() ready) async {
  final deadline = Stopwatch()..start();
  while (deadline.elapsed < const Duration(seconds: 15)) {
    if (await ready()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail(description);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('录入分类排序通过真实 profile API 和 WS 跨设备同步，离线更改重启后补推', () async {
    HttpOverrides.global = null;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'dev.fluttercommunity.plus/connectivity',
      'dev.fluttercommunity.plus/connectivity_status',
    ]) {
      messenger.setMockMethodCallHandler(
          MethodChannel(channel), (_) async => null);
      addTearDown(() =>
          messenger.setMockMethodCallHandler(MethodChannel(channel), null));
    }
    final address = email.replaceFirst(
        '@', '+sort-${DateTime.now().millisecondsSinceEpoch}@');
    await registerQa(address);
    final session = await qaRequest('POST', '/api/v1/auth/login', data: {
      'email': address,
      'password': password,
      'client_type': 'web',
      'device_name': 'QA profile settings',
    });
    final token = session['access_token'] as String;
    Future<Map<String, dynamic>> patchProfile(Map<String, dynamic> fields) =>
        qaRequest('PATCH', '/api/v1/profile/me', token: token, data: fields);
    Future<void> setUnavailable(bool offline) async {
      await qaRequest('POST', '/__qa__/fault', data: {
        'run_id': runId,
        'offline': offline,
      });
    }

    await patchProfile({
      'appearance': {'compact_amount': true, 'note_history_sort': 'recent'}
    });
    final a = await _openClient(address, savedSort: 'recent');
    await _waitFor(
        '已有本机偏好应补到缺少该字段的云端配置',
        () async =>
            (await a.cloud.getMyProfile()).appearance?[_key] == 'recent');
    await a.preference.setSort(RecordingCategorySort.count);
    expect(a.sort, RecordingCategorySort.count);
    await _waitFor(
        '设备 A 的选择应上传到个人资料',
        () async =>
            (await a.cloud.getMyProfile()).appearance?[_key] == 'count');
    final updated = await patchProfile({
      'appearance': {'compact_amount': false, 'note_history_sort': 'recent'}
    });
    expect(updated['appearance'][_key], 'count');
    expect(updated['appearance']['compact_amount'], isFalse);
    final stale = await patchProfile({
      'appearance': {
        'compact_amount': true,
        'note_history_sort': 'recent',
        _key: 'custom'
      }
    });
    expect(stale['appearance'][_key], 'count');
    final deviceA = a.deviceId;
    await a.close();

    final b = await _openClient(address);
    expect(b.deviceId, isNot(deviceA));
    await _waitFor(
        '设备 B 应读到 A 的选择并保存到本机',
        () async =>
            b.sort == RecordingCategorySort.count &&
            (await SharedPreferences.getInstance()).getString(_key) == 'count');
    await b.preference.setSort(RecordingCategorySort.recent);
    await _waitFor(
        '设备 B 的更改应反向写到同一份配置',
        () async =>
            (await b.cloud.getMyProfile()).appearance?[_key] == 'recent');
    await patchProfile({_key: 'count'});
    await _waitFor('其他设备的写入应通过 WS 应用到 B',
        () async => b.sort == RecordingCategorySort.count);

    String? pending;
    await setUnavailable(true);
    try {
      await b.preference.setSort(RecordingCategorySort.custom);
      expect(b.sort, RecordingCategorySort.custom);
      expect(await b.runtime.syncEngine!.syncMyProfile(), isFalse);
      pending = (await SharedPreferences.getInstance()).getString(_key);
      expect(pending, startsWith('custom:'));
      await b.close();
    } finally {
      await setUnavailable(false);
    }
    final restarted = await _openClient(address, savedSort: pending);
    await _waitFor('新客户端应补推离线选择，保留其他外观字段', () async {
      final appearance = (await restarted.cloud.getMyProfile()).appearance;
      return appearance?[_key] == 'custom' &&
          appearance?['compact_amount'] == true &&
          appearance?['note_history_sort'] == 'recent' &&
          (await SharedPreferences.getInstance()).getString(_key) == 'custom';
    });
    expect(restarted.sort, RecordingCategorySort.custom);
  },
      skip: runId.isEmpty || _legacyCloud,
      timeout: const Timeout(Duration(minutes: 3)));

  test('旧版 Cloud 通过整包兼容入口同步排序并保留其他外观配置', () async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    final address = email.replaceFirst(
        '@', '+legacy-sort-${DateTime.now().millisecondsSinceEpoch}@');
    await registerQa(address);
    final cloud = BeeCountCloudProvider();
    addTearDown(cloud.dispose);
    await cloud.initialize({'baseUrl': origin});
    await cloud.auth.signInWithEmail(email: address, password: password);
    await cloud.updateMyProfileAppearance(
        appearance: {'compact_amount': true, 'note_history_sort': 'recent'});
    await cloud.updateMyProfileRecordingCategorySort(sort: 'count');
    expect((await cloud.getMyProfile()).appearance, {
      'compact_amount': true,
      'note_history_sort': 'recent',
      _key: 'count',
    });
  }, skip: runId.isEmpty || !_legacyCloud);
}
