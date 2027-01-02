import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '_fakes/fake_beecount_cloud_provider.dart';

class _ReceiptProvider extends FakeBeeCountCloudProvider {
  late Future<BeeCountCloudPushResult> Function(List<Map<String, dynamic>>)
      send;

  @override
  Future<BeeCountCloudPushResult> pushChanges({
    required List<Map<String, dynamic>> changes,
  }) =>
      send(changes);
}

class _LocalAuth extends FakeBeeCountCloudAuthService {
  @override
  Future<String> requireAccessToken() async => 'local-test';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late BeeDatabase db;
  late ChangeTracker tracker;
  late LocalRepository repo;
  late SyncEngine engine;
  late _ReceiptProvider provider;
  late int ledgerId;

  void open() {
    db = BeeDatabase.forTesting(
        NativeDatabase(File('${directory.path}/sync.sqlite')));
    tracker = ChangeTracker(db);
    repo = LocalRepository(db, changeTracker: tracker);
    engine = SyncEngine(
        db: db, provider: provider, changeTracker: tracker, repo: repo);
  }

  Future<int> add(String syncId, double amount) =>
      db.into(db.transactions).insert(TransactionsCompanion.insert(
          ledgerId: ledgerId,
          type: 'expense',
          amount: amount,
          syncId: Value(syncId),
          happenedAt: Value(DateTime.utc(2025))));
  Future<void> edit(int id, double amount) =>
      repo.updateTransaction(id: id, type: 'expense', amount: amount);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('bee-outbox-');
    provider = _ReceiptProvider();
    open();
    ledgerId = await db.into(db.ledgers).insert(
        LedgersCompanion.insert(name: 'L', syncId: const Value('ledger-test')));
  });
  tearDown(() async {
    await engine.dispose();
    await db.close();
    await directory.delete(recursive: true);
  });

  test(
      'push requests reuse a current socket and retire it after idle preparation',
      () async {
    final previousHttp = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = previousHttp);
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.idleTimeout = const Duration(seconds: 30);
    addTearDown(() => server.close(force: true));
    final ports = <int>[];
    server.listen((request) async {
      ports.add(request.connectionInfo!.remotePort);
      await request.drain<void>();
      request.response.write('{"accepted":1,"rejected":0}');
      await request.response.close();
    });
    final auth = _LocalAuth();
    addTearDown(auth.dispose);
    final storage = BeeCountCloudStorageService(
        baseUrl: 'http://127.0.0.1:${server.port}', apiPrefix: '', auth: auth);
    addTearDown(storage.dispose);
    Future<void> send() async {
      final response = await storage.pushEntityChanges(changes: [
        {'operation_id': 'one'}
      ]);
      expect(response.items.single.status, 'accepted');
    }

    await send();
    await send();
    await Future<void>.delayed(const Duration(milliseconds: 3100));
    await send();
    expect(ports, hasLength(3));
    expect(ports[1], ports[0]);
    expect(ports[2], isNot(ports[1]));
  });

  test('mixed receipts acknowledge only accepted or reconciled operations',
      () async {
    final t1 = await add('one', 1);
    final t2 = await add('two', 2);
    final t3 = await add('three', 3);
    for (final id in [t1, t2, t3]) {
      await edit(id, 35);
    }
    provider.pushFakeLedgerSnapshot(ledgerId: 'ledger-test');
    provider.send = (changes) async {
      expect(
          changes.map((row) => row['entity_sync_id']), ['one', 'two', 'three']);
      return const BeeCountCloudPushResult([
        BeeCountCloudPushItem('accepted', changeId: 6),
        BeeCountCloudPushItem('conflict',
            reason: 'lww',
            changeId: 7,
            winner: BeeCountCloudSyncChange(
                changeId: 7,
                ledgerId: 'ledger-test',
                entityType: 'transaction',
                entitySyncId: 'two',
                action: 'upsert',
                payload: {
                  'type': 'expense',
                  'amount': 22,
                  'happenedAt': '2026-01-01T00:00:00Z'
                })),
        BeeCountCloudPushItem('rejected', reason: 'permission'),
      ]);
    };
    final refreshed = engine.events
        .where((e) => e is PullCompleted)
        .cast<PullCompleted>()
        .first;
    final result = await engine.sync(ledgerId: '$ledgerId');
    expect((await refreshed).applied, 1);
    expect([result.pushed, result.conflicts, result.hasError], [1, 1, true]);
    expect((await repo.getTransactionById(t2))!.amount, 22);
    expect((await tracker.getUnpushedChanges()).single.entitySyncId, 'three');
    final loser = await (db.select(db.localChanges)
          ..where((r) => r.entitySyncId.equals('two')))
        .getSingle();
    expect(jsonDecode(loser.wireJson!)['change']['payload']['amount'], 35);
  });

  test(
      'an old same-second queue survives a lost reply and a full database reopen',
      () async {
    final id = await add('old', 18);
    final second = DateTime.utc(2025, 6, 7, 8, 9);
    for (int i = 0; i < 2; i++) {
      await db.into(db.localChanges).insert(LocalChangesCompanion.insert(
          entityType: 'transaction',
          entityId: id,
          entitySyncId: 'old',
          ledgerId: ledgerId,
          action: 'update',
          createdAt: Value(second)));
    }
    // Reopen an on-disk v36 table, which recorded no operations or immutable
    // edit values. The surviving database row is the recoverable version.
    await db.customStatement('DROP INDEX IF EXISTS idx_local_changes_entity');
    for (final column in [
      'operation_id',
      'write_micros',
      'wire_json',
      'deferred_json',
      'confirmed_change_id',
      'receipt_scope'
    ]) {
      await db.customStatement('ALTER TABLE local_changes DROP COLUMN $column');
    }
    await db.customStatement('PRAGMA user_version = 36');
    await engine.dispose();
    await db.close();
    open();
    late List<Map<String, dynamic>> sent;
    provider.send = (changes) async {
      sent = changes;
      throw CloudStorageException('simulated lost response');
    };
    await expectLater(
        engine.push('$ledgerId'), throwsA(isA<CloudStorageException>()));
    expect(sent.map((row) => row['operation_id']).toSet(), hasLength(2));
    expect(sent.map((row) => row['updated_at']).toSet(), hasLength(2));
    expect(
        DateTime.parse(sent.last['updated_at'])
            .difference(second)
            .inMicroseconds,
        1);
    expect(sent.map((row) => row['payload']['amount']), [18, 18]);
    await engine.dispose();
    await db.close();
    open();
    await edit(id, 31);
    provider.send = (changes) async {
      expect(changes.take(2).toList(), sent);
      expect(changes.last['payload']['amount'], 31);
      return BeeCountCloudPushResult(List.generate(changes.length,
          (i) => BeeCountCloudPushItem('accepted', changeId: i + 1)));
    };
    expect(await engine.push('$ledgerId'), 3);
    expect(await tracker.getUnpushedCount(), 0);
    expect((await repo.getTransactionById(id))!.amount, 31);
  });

  test(
      'full upload settles the captured row, keeps a refused row and an in-flight edit',
      () async {
    final t1 = await add('first', 10);
    final t2 = await add('second', 20);
    await edit(t1, 11);
    await edit(t2, 21);
    final started = Completer<void>(), release = Completer<void>();
    provider.send = (changes) async {
      started.complete();
      await release.future;
      return BeeCountCloudPushResult([
        for (final c in changes)
          c['entity_sync_id'] == 'second'
              ? const BeeCountCloudPushItem('rejected', reason: 'permission')
              : const BeeCountCloudPushItem('accepted', changeId: 12)
      ]);
    };
    final upload = engine.fullPush(ledgerId: ledgerId);
    final expectation =
        expectLater(upload, throwsA(isA<CloudStorageException>()));
    await started.future;
    await edit(t1, 19);
    release.complete();
    await expectation;
    final pending = await tracker.getUnpushedChanges();
    expect(pending.map((c) => c.entitySyncId), ['second', 'first']);
    expect(jsonDecode(pending.last.payloadJson!)['amount'], 19);
    expect((await repo.getTransactionById(t1))!.amount, 19);
  });

  test(
      'interrupted full upload of pre-journal entities can resume incrementally',
      () async {
    await add('historical', 48);
    late List<Map<String, dynamic>> captured;
    provider.send = (changes) async {
      captured = changes;
      throw CloudStorageException('lost acknowledgement');
    };
    await expectLater(engine.fullPush(ledgerId: ledgerId),
        throwsA(isA<CloudStorageException>()));
    await engine.dispose();
    await db.close();
    open();
    provider.send = (changes) async {
      expect(changes, captured);
      return BeeCountCloudPushResult(
          List.filled(changes.length, const BeeCountCloudPushItem('accepted')));
    };
    expect(await engine.push('$ledgerId'), 2);
    expect(await tracker.getUnpushedCount(), 0);
  });

  for (final entry in ['sync', 'startup', 'manual']) {
    test(
        '$entry resumes history after a dictionary upload fails on a newly created ledger',
        () async {
      await add('before-journal', 12);
      await db.into(db.tags).insert(
          TagsCompanion.insert(name: 'tag', syncId: const Value('before-tag')));
      provider.send = (changes) async {
        expect(changes.any((row) => row['entity_type'] == 'tag'), isTrue);
        provider.pushFakeLedgerSnapshot(ledgerId: 'ledger-test');
        throw CloudStorageException('dictionary unavailable');
      };
      expect((await engine.sync(ledgerId: '$ledgerId')).hasError, isTrue);
      await engine.dispose();
      await db.close();
      open();
      final sent = <String>[];
      provider.send = (changes) async {
        sent.addAll(changes.map((row) => row['entity_sync_id'] as String));
        return BeeCountCloudPushResult(List.filled(
            changes.length, const BeeCountCloudPushItem('accepted')));
      };
      final ledger = await (db.select(db.ledgers)
            ..where((l) => l.id.equals(ledgerId)))
          .getSingle();
      expect(await engine.initialUploadAction(ledger, remoteExists: null),
          InitialUploadAction.incremental);
      expect(await engine.initialUploadAction(ledger, remoteExists: true),
          InitialUploadAction.resume);
      if (entry == 'startup') {
        await engine.fullPush(ledgerId: ledgerId, resumePreparation: true);
        await engine.push('$ledgerId');
      } else if (entry == 'manual') {
        await engine.uploadCurrentLedger(ledgerId: ledgerId);
      } else {
        expect((await engine.sync(ledgerId: '$ledgerId')).hasError, isFalse);
      }
      expect(await engine.initialUploadAction(ledger, remoteExists: true),
          InitialUploadAction.incremental);
      expect(sent, contains('before-journal'));
      expect(provider.writeCreateLedgerCalls, hasLength(1));
      expect(await tracker.getUnpushedCount(), 0);
    });
  }

  test('first upload stages more transactions than SQLite bind variables',
      () async {
    const count = 32768;
    await db.customStatement(
        "WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i<?) "
        "INSERT INTO transactions (ledger_id, type, amount, sync_id) "
        "SELECT ?, 'expense', i, 'large-' || i FROM n",
        [count, ledgerId]);
    final other = await db.into(db.ledgers).insert(LedgersCompanion.insert(
        name: 'Other', syncId: const Value('other-ledger')));
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
        ledgerId: other,
        type: 'expense',
        amount: 1,
        syncId: const Value('outside-large')));
    var reachedNetwork = false;
    provider.send = (changes) async {
      reachedNetwork = true;
      expect(changes.length, 500);
      throw CloudStorageException('stop after first prepared batch');
    };
    final result = await engine.sync(ledgerId: '$ledgerId');
    expect(result.hasError, isTrue);
    expect(reachedNetwork, isTrue, reason: result.error);
    expect(await tracker.getUnpushedCount(), count + 1);
    final last = await (db.select(db.localChanges)
          ..where((r) => r.entitySyncId.equals('large-$count')))
        .getSingle();
    final change = jsonDecode(last.wireJson!)['change'];
    expect(change['operation_id'], last.operationId);
    expect(change['payload']['amount'], count);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test(
      'switching account during upload leaves the old operation unacknowledged',
      () async {
    final id = await add('original-account', 10);
    await edit(id, 19);
    provider.send = (changes) async {
      (provider.auth as FakeBeeCountCloudAuthService)
          .setLoggedIn(userId: 'second-user', deviceId: 'second-device');
      return const BeeCountCloudPushResult(
          [BeeCountCloudPushItem('accepted', changeId: 9)]);
    };
    await expectLater(
        engine.push('$ledgerId'), throwsA(isA<CloudStorageException>()));
    expect(await tracker.getUnpushedCount(), 1);
  });

  test(
      'attachment adds, reordering, uploaded IDs and removal queue only attachment fields',
      () async {
    final id = await add('attachment-parent', 10);
    final a = await repo.createAttachment(transactionId: id, fileName: 'a');
    final b = await repo.createAttachment(transactionId: id, fileName: 'b');
    await repo.updateAttachmentSortOrders(
        [(id: b, sortOrder: 0), (id: a, sortOrder: 1)]);
    await repo.updateAttachmentCloudRef(b, cloudFileId: 'cloud-b');
    await repo.deleteAttachmentByFileName('a');
    await repo.deleteAttachmentsByTransaction(id);
    final patches = (await tracker.getUnpushedChanges())
        .map((row) => jsonDecode(row.payloadJson!) as Map<String, dynamic>)
        .toList();
    expect(patches, hasLength(6));
    expect(
        patches.every(
            (patch) => patch.length == 1 && patch.containsKey('attachments')),
        isTrue);
    expect((patches[2]['attachments'] as List).map((a) => a['fileName']),
        ['b', 'a']);
    expect(patches[3]['attachments'][0]['cloudFileId'], 'cloud-b');
    expect((patches[4]['attachments'] as List).single['fileName'], 'b');
    expect(patches.last['attachments'], isEmpty);
  });

  test(
      'aggregate-only protocol carries a previous local edit into each subsequent complete row',
      () async {
    final id = await add('two-edits', 10);
    provider.pushFakeChange(
        entitySyncId: 'two-edits',
        ledgerId: 'ledger-test',
        payload: {
          'type': 'expense',
          'amount': 20,
          'happenedAt': '2025-01-01T00:00:00Z',
          'note': 'remote',
        });
    await edit(id, 30);
    await repo.updateTransaction(
        id: id, type: 'expense', amount: 30, excludeFromStats: true);
    await engine.pull('$ledgerId');
    provider.send = (changes) async {
      expect(changes, hasLength(2));
      for (final change in changes) {
        expect(change['payload']['amount'], 30);
        expect(change['payload']['note'], 'remote');
      }
      expect(changes.last['payload']['excludeFromStats'], isTrue);
      return const BeeCountCloudPushResult([
        BeeCountCloudPushItem('accepted'),
        BeeCountCloudPushItem('accepted')
      ]);
    };
    expect(await engine.push('$ledgerId'), 2);
    final local = (await repo.getTransactionById(id))!;
    expect([local.amount, local.note, local.excludeFromStats],
        [30, 'remote', true]);
  });

  // 主线的局部和批量备注入口登记整笔 update。仅在这里模拟服务端判定，
  // 验证请求与回执落地，不能由客户端自行拼接两端的不同字段。
  Future<void> changeNote(int id, String? note, {required bool batch}) async {
    if (batch) {
      await repo.transactionNotes.replaceNotesAtomically(
          ledgerId: ledgerId, transactionIds: {id}, note: note);
    } else {
      await repo.updateTransactionFields(id: id, writeNote: true, note: note);
    }
  }

  for (final (batch, note) in [
    (false, '本地备注'),
    (false, null),
    (true, '批量备注'),
    (true, null),
  ]) {
    final entry = batch ? '批量' : '局部';
    final edit = note == null ? '清空备注' : '修改备注';
    for (final remoteWins in [false, true]) {
      final winner = remoteWins ? '远端胜出' : '本地胜出';
      test('$entry$edit 沿用整笔 LWW，$winner', () async {
        BeeCountCloudSyncChange remote(double amount, double nativeAmount) =>
            provider.pushFakeChange(
              entitySyncId: 'note-only',
              ledgerId: 'ledger-test',
              payload: {
                'type': 'expense',
                'amount': amount,
                'nativeAmount': nativeAmount,
                'currencyCode': 'USD',
                'happenedAt': '2025-01-01T00:00:00Z',
                'note': '原备注',
              },
            );

        remote(15, 107.25);
        await engine.pull('$ledgerId');
        final id = (await db.select(db.transactions).getSingle()).id;
        await changeNote(id, note, batch: batch);
        final other = remote(45, 321.75);
        await engine.pull('$ledgerId');
        final pending = (await tracker.getUnpushedChanges()).single;
        expect(pending.deferredJson, isNotNull);
        expect(pending.payloadJson, isNull);
        provider.send = (changes) async {
          final row = changes.single;
          expect(row['operation_id'], pending.operationId);
          expect(row.containsKey('changed_fields'), isFalse);
          final payload = row['payload'] as Map<String, dynamic>;
          expect(payload['amount'], 15);
          expect(payload['nativeAmount'], 107.25);
          expect(payload, containsPair('note', note));
          return BeeCountCloudPushResult([
            if (remoteWins)
              BeeCountCloudPushItem('conflict',
                  reason: 'lww_rejected_older_change',
                  changeId: other.changeId,
                  winner: other)
            else
              BeeCountCloudPushItem('accepted', changeId: other.changeId + 1),
          ]);
        };
        if (remoteWins) {
          await expectLater(
              engine.push('$ledgerId'), throwsA(isA<CloudStorageException>()));
        } else {
          expect(await engine.push('$ledgerId'), 1);
        }
        final local = (await repo.getTransactionById(id))!;
        expect([local.amount, local.nativeAmount, local.note],
            remoteWins ? [45, 321.75, '原备注'] : [15, 107.25, note]);
        expect(await tracker.getUnpushedCount(), 0);
      });
    }
  }

  for (final batch in [false, true]) {
    test('${batch ? '批量' : '局部'}写入相同备注仍登记一次整笔更新', () async {
      final id = await add('unchanged-note', 15);
      expect((await repo.getTransactionById(id))!.note, isNull);
      await changeNote(id, null, batch: batch);
      final pending = (await tracker.getUnpushedChanges()).single;
      expect(pending.entitySyncId, 'unchanged-note');
      expect(pending.action, 'update');
      expect(pending.payloadJson, isNull);
    });
  }

  test('局部清空分类并切换转入账户时整笔推送，保留转出账户和备注', () async {
    final id = await db.into(db.transactions).insert(
        TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: 'transfer',
            amount: 30,
            syncId: const Value('transfer'),
            note: const Value('保留'),
            accountSyncIdOverride: const Value('from'),
            toAccountSyncIdOverride: const Value('to'),
            categorySyncIdOverride: const Value('category')));
    await repo.updateTransactionFields(
        id: id,
        writeCategory: true,
        writeToAccountSyncIdOverride: true,
        toAccountSyncIdOverride: 'new-to');
    final pending = (await tracker.getUnpushedChanges()).single;
    expect(pending.payloadJson, isNull);
    provider.send = (changes) async {
      final row = changes.single;
      expect(row.containsKey('changed_fields'), isFalse);
      final payload = row['payload'] as Map<String, dynamic>;
      expect(payload.containsKey('categoryId'), isFalse);
      expect(payload['categoryName'], isNull);
      expect(payload['categoryKind'], isNull);
      expect(payload['fromAccountId'], 'from');
      expect(payload['toAccountId'], 'new-to');
      expect(payload['note'], '保留');
      return const BeeCountCloudPushResult([BeeCountCloudPushItem('accepted')]);
    };
    expect(await engine.push('$ledgerId'), 1);
    expect(await tracker.getUnpushedCount(), 0);
  });

  test('truncated and contradictory receipts cannot clear the queue', () {
    for (final malformed in [
      {'accepted': 1, 'rejected': 1},
      {
        'accepted': 1,
        'rejected': 1,
        'results': [
          {'status': 'accepted'}
        ]
      },
      {
        'accepted': 2,
        'rejected': 0,
        'results': [
          {'status': 'accepted'},
          {'status': 'rejected'}
        ]
      },
    ]) {
      expect(() => BeeCountCloudPushResult.fromJson(malformed, 2),
          throwsA(isA<CloudStorageException>()));
    }
  });
}
