import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/cloud/sync/sync_engine.dart';
import 'package:beecount/cloud/sync/tag_library_sync.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../integration_test/support/recurring_cloud_case.dart'
    show email, origin, password, qaRequest, registerQa, runId;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('isolated Flutter journal, Web concurrent append, private pin and merge',
      () async {
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    final address = email.replaceFirst(
        '@', '+tags-${DateTime.now().millisecondsSinceEpoch}@');
    await registerQa(address);
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final tracker = ChangeTracker(db);
    final repo = LocalRepository(db, changeTracker: tracker);
    final cloud = BeeCountCloudProvider();
    await cloud.initialize({'baseUrl': origin});
    await cloud.auth.signInWithEmail(email: address, password: password);
    final engine =
        SyncEngine(db: db, provider: cloud, changeTracker: tracker, repo: repo);
    addTearDown(engine.dispose);
    final book = await repo.createLedger(name: 'QA 标签', currency: 'CNY');
    final key = (await repo.getLedgerById(book))!.syncId!;
    final a = await repo.createTag(name: '出差', syncId: 'travel');
    final b = await repo.createTag(name: '差旅', syncId: 'business');
    await repo.createTag(name: '地铁', syncId: 'metro');
    final id = await repo.addTransaction(
        ledgerId: book,
        type: 'expense',
        amount: 26,
        happenedAt: DateTime.now(),
        tagIds: [a]);
    await engine.fullPush(ledgerId: book);
    final tx = (await repo.getTransactionById(id))!.syncId!;
    final token = (await qaRequest('POST', '/api/v1/auth/login', data: {
      'email': address,
      'password': password,
      'client_type': 'web',
      'device_name': 'QA Web'
    }))['access_token'] as String;
    Future<List<dynamic>> remote() async {
      final full = await qaRequest('GET', '/api/v1/sync/full?ledger_id=$key',
          token: token);
      return (jsonDecode(full['snapshot']['payload']['content'])['items']
              as List)
          .single['tagIds'] as List;
    }

    expect(await remote(), ['travel']);
    await repo.addTagToTransaction(transactionId: id, tagId: b);
    await qaRequest('PATCH', '/api/v1/write/ledgers/$key/transactions/$tx',
        token: token,
        data: {
          'base_change_id': 0,
          'tag_edit': {
            'op': 'append',
            'base': ['travel']
          },
          'tags': ['出差', '地铁'],
          'tag_ids': ['travel', 'metro']
        });
    await engine.push('$book');
    expect((await remote()).toSet(), {'travel', 'business', 'metro'});
    await engine.pull('$book');
    expect((await repo.getTagsForTransaction(id)).map((t) => t.syncId).toSet(),
        {'travel', 'business', 'metro'});
    final scope = tagScope(cloud)!;
    await db.pinTag(scope, 'business', true, push: true);
    await db.syncTagPreferences(cloud);
    expect((await db.readTagPreferences(scope)).pins, {'business'});
    final list = {for (final t in await repo.getAllTags()) t.syncId: t};
    await db.saveTagOrder(
        scope, [list['metro']!, list['business']!, list['travel']!],
        push: true);
    await db.syncTagPreferences(cloud);
    expect((await db.readTagPreferences(scope)).tasks, isEmpty);
    expect(tagOrderOf(await cloud.tagWorkflow()),
        {'metro': 0, 'business': 1, 'travel': 2});
    final request = {
      'action': 'merge',
      'ids': ['travel'],
      'target': 'business'
    };
    final impact = await cloud.tagWorkflow(request);
    expect(impact['duplicates'], 1);
    final command = {
      ...request,
      'preview': impact['preview'],
      'operation_id': const Uuid().v4()
    };
    await cloud.tagWorkflow(command);
    await cloud.tagWorkflow(command);
    await engine.pull('$book');
    expect(await repo.getTagById(a), isNull);
    expect((await remote()).toSet(), {'business', 'metro'});
    expect((await repo.getTagsForTransaction(id)).map((t) => t.syncId).toSet(),
        {'business', 'metro'});
  }, skip: runId.isEmpty, timeout: const Timeout(Duration(minutes: 2)));
}
