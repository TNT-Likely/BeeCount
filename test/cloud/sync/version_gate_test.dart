// SyncVersionGate 单元测试 —— 同步入口带 TTL 实时 Cloud 版本校验(issue #152 加固)。
//
// 覆盖:
//   1. TTL 内沿用上次成功实时校验判定,不发新请求;
//   2. TTL 过期后重新实时校验(会话跨越服务端升级 → 判定自愈);
//   3. 实时校验成功 → 更新 compat 缓存链与 per-origin 持久化快照;
//   4. 实时校验失败(异常/超时)→ fail-open 返回 null 放行,不覆盖现有缓存;
//   5. 实时校验返回旧版本 → 仍返回 blocking 判定拦截同步;
//   6. 并发 resolve 去重,只发一次请求;
//   7. 接入 SyncEngine.versionGuard:拦下 → 升级+过期 → 放行。
import 'dart:async';
import 'dart:convert';

import 'package:beecount/cloud/cloud_version_policy.dart';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/cloud/sync/version_gate.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/providers/sync_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

/// 可变"服务端":测试中可原地换版本号 / 注入错误,统计实时请求次数。
class _FakeServer {
  _FakeServer(this.version);

  String version;
  int fetchCount = 0;
  Object? error;

  Future<BeeCountCloudServerVersion> fetch() async {
    fetchCount++;
    final err = error;
    if (err != null) {
      // ignore: only_throw_errors
      throw err;
    }
    return BeeCountCloudServerVersion(
      name: 'BeeCount Cloud',
      version: version,
      minAppVersion: '4.0.0',
      recommendedAppVersion: '4.1.0',
      capabilities: const {'recurring_rules_v1'},
    );
  }

  BeeCountCloudServerVersion info() => BeeCountCloudServerVersion(
        name: 'BeeCount Cloud',
        version: version,
        minAppVersion: '4.0.0',
        recommendedAppVersion: '4.1.0',
        capabilities: const {'recurring_rules_v1'},
      );
}

SyncVersionGate _gate(
  _FakeServer server, {
  DateTime Function()? now,
  Future<void> Function(BeeCountCloudServerVersion info)? onVerified,
  Duration ttl = const Duration(seconds: 60),
}) {
  return SyncVersionGate(
    fetchServerVersion: server.fetch,
    currentAppVersion: () async => '4.1.0',
    onVerified: onVerified ?? (_) async {},
    ttl: ttl,
    now: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CloudServiceStore.resetRecurringSupportCacheForTesting();
  });

  group('SyncVersionGate', () {
    test('TTL 内沿用上次成功实时校验判定,不发新请求', () async {
      final server = _FakeServer('1.11.0');
      DateTime now = DateTime.utc(2026, 12, 7, 10);
      final gate = _gate(server, now: () => now);

      final first = await gate.resolve();
      expect(first?.status, CloudVersionMatchStatus.matched);
      expect(server.fetchCount, 1);

      now = now.add(const Duration(seconds: 59));
      final second = await gate.resolve();
      expect(second?.status, CloudVersionMatchStatus.matched);
      expect(server.fetchCount, 1, reason: 'TTL 内不得重复打 /version');
    });

    test('TTL 内服务端明确返回的旧版本判定持续生效,过期后重新实时校验自愈', () async {
      final server = _FakeServer('1.6.3');
      DateTime now = DateTime.utc(2026, 12, 7, 10);
      final gate = _gate(server, now: () => now);

      final blocked = await gate.resolve();
      expect(blocked?.status, CloudVersionMatchStatus.upgradeCloudRequired);
      expect(blocked?.isBlocking, isTrue);

      // 会话跨越服务端原地升级(同端口 1.6.3 → 1.11.0):
      now = now.add(const Duration(seconds: 10));
      final stillCached = await gate.resolve();
      expect(stillCached?.status, CloudVersionMatchStatus.upgradeCloudRequired);
      expect(server.fetchCount, 1, reason: 'TTL 内沿用缓存判定');

      server.version = '1.11.0';
      now = now.add(const Duration(seconds: 51));
      final healed = await gate.resolve();
      expect(healed?.status, CloudVersionMatchStatus.matched,
          reason: 'TTL 过期后现场实时校验,升级后同步不再被旧判定拦死');
      expect(server.fetchCount, 2);
    });

    test('实时校验成功 → 更新 compat 缓存链与 per-origin 持久化快照', () async {
      // 真实 provider 图:compat 链从 fake cloud 实时拉版本(先旧后新),
      // 模拟"冷启动探测到旧版本并落快照 → 原地升级 → 同步入口实时校验成功"。
      final server = _FakeServer('1.6.3');
      final fakeCloud = _VersionFakeCloud(server);
      late Ref probeRef;
      final probe = Provider<void>((ref) => probeRef = ref);
      final container = ProviderContainer(overrides: [
        beecountCloudProviderInstance.overrideWith((_) async => fakeCloud),
        currentAppVersionProvider.overrideWith((_) async => '4.1.0'),
      ]);
      addTearDown(container.dispose);
      container.read(probe);

      // 冷启动 UI 链:serverInfo provider 实时探测并落快照。
      final startup = await container.read(cloudVersionCompatibilityProvider.future);
      expect(startup.status, CloudVersionMatchStatus.upgradeCloudRequired);
      final prefs = await SharedPreferences.getInstance();
      final snapshotKey = prefs.getKeys().firstWhere(
          (k) => k.startsWith('beecount_cloud_server_info.'),
          orElse: () => '<none>');
      expect(snapshotKey, isNot('<none>'));
      final startupSnapshot =
          jsonDecode(prefs.getString(snapshotKey) ?? '{}') as Map<String, dynamic>;
      expect(startupSnapshot['version'], '1.6.3');

      // 原地升级(同 origin),同步入口的实时校验门。
      server.version = '1.11.0';
      final gate = SyncVersionGate(
        fetchServerVersion: server.fetch,
        currentAppVersion: () async => '4.1.0',
        onVerified: (info) =>
            applyVerifiedCloudServerInfo(probeRef, fakeCloud, info),
      );
      final verified = await gate.resolve();
      expect(verified?.status, CloudVersionMatchStatus.matched);
      expect(verified?.serverVersion, '1.11.0');

      // 快照已被同步入口更新为 1.11.0。
      final raw = prefs.getString(snapshotKey);
      expect(raw, isNotNull);
      expect((jsonDecode(raw!) as Map<String, dynamic>)['version'], '1.11.0');

      // compat 缓存已失效重建:UI 链(首页提示卡/云同步页)读到 matched。
      final ui = await container.read(cloudVersionCompatibilityProvider.future);
      expect(ui.status, CloudVersionMatchStatus.matched);
      expect(ui.serverVersion, '1.11.0');
    });

    test('实时校验失败(异常)→ fail-open 返回 null 放行,不覆盖现有缓存', () async {
      final server = _FakeServer('1.6.3')..error = Exception('network down');
      var verifiedCalls = 0;
      final gate = _gate(server, onVerified: (_) async => verifiedCalls++);

      final result = await gate.resolve();
      expect(result, isNull, reason: '实时校验失败必须放行同步尝试');
      expect(verifiedCalls, 0, reason: '校验失败不得更新共享缓存/快照');
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((k) => k.startsWith('beecount_cloud_server_info.')),
        isEmpty,
      );
    });

    test('实时校验失败(超时)→ fail-open 返回 null 放行', () async {
      final gate = SyncVersionGate(
        fetchServerVersion: () => Completer<BeeCountCloudServerVersion>()
            .future, // 永不返回,模拟挂死请求
        currentAppVersion: () async => '4.1.0',
        onVerified: (_) async {},
        fetchTimeout: const Duration(milliseconds: 50),
      );
      final result = await gate.resolve();
      expect(result, isNull);
    });

    test('实时校验返回旧版本 → 仍返回 blocking 判定拦截,快照照常更新', () async {
      final server = _FakeServer('1.6.3');
      BeeCountCloudServerVersion? verifiedInfo;
      final gate = _gate(server,
          onVerified: (info) async => verifiedInfo = info);

      final result = await gate.resolve();
      expect(result?.status, CloudVersionMatchStatus.upgradeCloudRequired);
      expect(result?.isBlocking, isTrue);
      expect(verifiedInfo?.version, '1.6.3');
    });

    test('并发 resolve 去重:过期 TTL 只发一次实时请求', () async {
      final server = _FakeServer('1.11.0');
      final gate = _gate(server);
      // fetch 里加一点延迟,让第二个 resolve 落在 in-flight 窗口内。
      final results = await Future.wait([
        gate.resolve(),
        gate.resolve(),
        gate.resolve(),
      ]);
      expect(server.fetchCount, 1);
      expect(results.every((r) => r?.status == CloudVersionMatchStatus.matched),
          isTrue);
    });
  });

  group('SyncEngine + SyncVersionGate 版本守护', () {
    test('旧版本拦下同步;原地升级 + TTL 过期后同步放行', () async {
      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);
      final provider = FakeBeeCountCloudProvider();
      final engine = SyncEngine(
        db: db,
        provider: provider,
        changeTracker: tracker,
        repo: repo,
      );

      final server = _FakeServer('1.6.3');
      DateTime now = DateTime.utc(2026, 12, 7, 10);
      final gate = _gate(server, now: () => now);
      engine.versionGuard = () => gate.resolve();

      final ledgerId = await repo.createLedger(name: '升级账本', currency: 'CNY');
      await repo.addTransaction(
        ledgerId: ledgerId,
        type: 'expense',
        amount: 9.9,
        happenedAt: DateTime.utc(2026, 12, 7, 9),
        note: '升级前',
      );

      // 服务端旧版本 → 同步被拦,本地记账不受影响。
      final blocked = await engine.sync(ledgerId: '$ledgerId');
      expect(blocked.error, 'sync_paused_version_mismatch');
      expect(server.fetchCount, 1);
      expect(provider.pushedBatches, isEmpty);

      // 同端口原地升级 + TTL 过期 → 下一次同步实时校验放行。
      server.version = '1.11.0';
      now = now.add(const Duration(seconds: 61));
      final result = await engine.sync(ledgerId: '$ledgerId');
      expect(result.error, isNull);
      expect(server.fetchCount, 2);
      expect(provider.pushedBatches, isNotEmpty);
    });
  });
}

/// JSON 快照解码 helper(测试内联,避免顶部再 import dart:convert)。
Map<String, dynamic> jsonDecodeSnapshot(String? raw) {
  // ignore: avoid_dynamic_calls
  return const JsonDecoder().convert(raw ?? '{}') as Map<String, dynamic>;
}

/// FakeBeeCountCloudProvider + 可控 fetchServerVersion(仅用于 compat 链路测试)。
class _VersionFakeCloud extends FakeBeeCountCloudProvider {
  _VersionFakeCloud(this._server);
  final _FakeServer _server;

  @override
  Future<BeeCountCloudServerVersion> fetchServerVersion() => _server.fetch();
}
