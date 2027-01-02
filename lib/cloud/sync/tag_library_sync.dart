import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' as d;
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:uuid/uuid.dart';

import '../../data/db.dart';

String? tagScope(BeeCountCloudProvider cloud) {
  final user = cloud.auth;
  if (user is! BeeCountCloudAuthService || user.currentUserId == null)
    return null;
  return sha256
      .convert(utf8.encode(
          jsonEncode([cloud.baseUrl, cloud.apiPrefix, user.currentUserId])))
      .toString();
}

class TagPreferences {
  TagPreferences(this.pins, this.ruleCounts, this.tasks);
  final Set<String> pins;
  final Map<String, int> ruleCounts;
  final Map<String, Map<String, dynamic>> tasks;
}

extension TagLibrarySync on BeeDatabase {
  Future<TagPreferences> readTagPreferences(String scope) async {
    final args = [d.Variable.withString(scope)];
    final prefs = await customSelect(
            'SELECT * FROM tag_preferences WHERE scope=?',
            variables: args)
        .get();
    final tasks = await customSelect('SELECT * FROM tag_tasks WHERE scope=?',
            variables: args)
        .get();
    return TagPreferences({
      for (final r in prefs)
        if (r.read<int>('pinned') == 1) r.read<String>('tag_key')
    }, {
      for (final r in prefs)
        r.read<String>('tag_key'): r.read<int>('rule_count')
    }, {
      for (final r in tasks)
        r.read<String>('task_id'):
            jsonDecode(r.read<String>('data')) as Map<String, dynamic>
    });
  }

  Future<void> tagTask(String scope, String id, Map<String, dynamic>? task) =>
      task == null
          ? customStatement(
              'DELETE FROM tag_tasks WHERE scope=? AND task_id=?', [scope, id])
          : customStatement(
              'INSERT OR REPLACE INTO tag_tasks(scope,task_id,data) VALUES (?,?,?)',
              [scope, id, jsonEncode(task)]);

  Future<void> pinTag(String scope, String key, bool pinned,
          {bool push = false}) =>
      customStatement(
          'INSERT INTO tag_preferences(scope,tag_key,pinned,pending) VALUES (?,?,?,?) '
          'ON CONFLICT(scope,tag_key) DO UPDATE SET pinned=excluded.pinned,pending=excluded.pending',
          [scope, key, pinned ? 1 : 0, push ? const Uuid().v4() : null]);

  /// Pin intent survives restarts. An acknowledgement must match this exact
  /// click, even when a second tap happens before the first response.
  Future<void> syncTagPreferences(BeeCountCloudProvider cloud) async {
    final scope = tagScope(cloud);
    if (scope == null) return;
    final dirty = await customSelect(
        'SELECT * FROM tag_preferences WHERE scope=? AND pending IS NOT NULL',
        variables: [d.Variable.withString(scope)]).get();
    for (final row in dirty) {
      if (tagScope(cloud) != scope) return;
      final op = row.read<String>('pending');
      final key = row.read<String>('tag_key');
      await cloud.tagWorkflow({
        'action': 'pin',
        'ids': [key],
        'pinned': row.read<int>('pinned') == 1,
        'operation_id': op
      });
      if (tagScope(cloud) != scope) return;
      await customStatement(
          'UPDATE tag_preferences SET pending=NULL WHERE scope=? AND tag_key=? AND pending=?',
          [scope, key, op]);
    }
    final data = await cloud.tagWorkflow();
    if (tagScope(cloud) != scope) return;
    await transaction(() async {
      for (final row in data['tags'] as List) {
        await customStatement(
            'INSERT INTO tag_preferences(scope,tag_key,pinned,rule_count) VALUES (?,?,?,?) '
            'ON CONFLICT(scope,tag_key) DO UPDATE SET rule_count=excluded.rule_count,'
            'pinned=CASE WHEN pending IS NULL THEN excluded.pinned ELSE pinned END',
            [
              scope,
              row['id'],
              row['pinned'] == true ? 1 : 0,
              row['rule_count'] ?? 0
            ]);
      }
    });
  }
}
