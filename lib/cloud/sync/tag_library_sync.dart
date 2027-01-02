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

Map<String, int> tagOrderOf(Map<String, dynamic> data) => {
      for (final row in data['tags'] as List)
        row['id'] as String: row['sort_order'] as int
    };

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

  /// Custom order is a single user operation. Keep the original base across
  /// offline drags, then freeze the preview until its receipt is known.
  Future<void> saveTagOrder(String scope, List<Tag> sorted,
          {required bool push}) =>
      transaction(() async {
        final before = await select(tags).get();
        final byId = {for (final t in before) t.id: t};
        if (sorted.length != before.length ||
            sorted.map((t) => t.id).toSet().length != before.length ||
            sorted.any((t) =>
                byId[t.id]?.sortOrder != t.sortOrder ||
                byId[t.id]?.syncId != t.syncId)) {
          throw StateError('Stale tag order');
        }
        if (push) {
          final old = (await readTagPreferences(scope)).tasks['order'];
          if (old?['preview'] != null ||
              sorted.any((t) => t.syncId == null) ||
              sorted.map((t) => t.syncId).toSet().length != before.length) {
            throw StateError('Pending tag order');
          }
          await tagTask(scope, 'order', {
            'action': 'order',
            'ids': [for (final t in sorted) t.syncId!],
            'base': old?['base'] ??
                {for (final t in before) t.syncId!: t.sortOrder},
            'operation_id': const Uuid().v4()
          });
        }
        await batch((b) {
          for (final entry in sorted.indexed) {
            b.update(tags, TagsCompanion(sortOrder: d.Value(entry.$1)),
                where: (t) => t.id.equals(entry.$2.id));
          }
        });
      });

  Future<bool> _updateOrder(
          String scope, Map<String, dynamic> old, Map<String, dynamic>? next,
          {Map<String, int>? apply}) =>
      transaction(() async {
        final active = (await readTagPreferences(scope)).tasks['order'];
        if (active?['operation_id'] != old['operation_id'] ||
            active?['preview'] != old['preview']) return false;
        if (apply != null) {
          await batch((b) {
            for (final e in apply.entries) {
              b.update(tags, TagsCompanion(sortOrder: d.Value(e.value)),
                  where: (t) => t.syncId.equals(e.key));
            }
          });
        }
        await tagTask(scope, 'order', next);
        return true;
      });

  Future<void> reviewTagOrder(
      String scope, Map<String, dynamic> task, Map<String, int> current,
      {required bool keepCloud}) async {
    if (task['preview'] != null) throw StateError('Receipt pending');
    final ids = (task['ids'] as List).cast<String>();
    if (!keepCloud &&
        (ids.length != current.length || !ids.every(current.containsKey)))
      throw StateError('Tag list changed');
    await _updateOrder(
        scope,
        task,
        keepCloud
            ? null
            : {
                ...task,
                'base': current,
                'operation_id': const Uuid().v4(),
              },
        apply: keepCloud ? current : {for (final e in ids.indexed) e.$2: e.$1});
  }

  Future<void> _pushTagOrder(BeeCountCloudProvider cloud, String scope,
      Map<String, dynamic> task) async {
    final ids = (task['ids'] as List).cast<String>();
    final command = <String, dynamic>{'action': 'order', 'ids': ids};
    if (task['preview'] == null) {
      // Check the base AFTER obtaining the preview. Any further changes
      // invalidate that proof on the server.
      final preview = await cloud.tagWorkflow(command);
      if (tagScope(cloud) != scope) return;
      final data = await cloud.tagWorkflow();
      if (tagScope(cloud) != scope) return;
      final current = tagOrderOf(data);
      final base = task['base'] as Map;
      if (current.length != base.length ||
          current.entries.any((e) => base[e.key] != e.value)) return;
      final next = {...task, 'preview': preview['preview']};
      if (!await _updateOrder(scope, task, next)) return;
      task = next;
    }
    if (tagScope(cloud) != scope) return;
    try {
      await cloud.tagWorkflow({
        ...command,
        'operation_id': task['operation_id'],
        'preview': task['preview']
      });
    } on CloudStorageException catch (e) {
      if (e.message.contains('HTTP 409')) {
        await _updateOrder(scope, task, {...task}..remove('preview'));
      }
      rethrow;
    }
    if (tagScope(cloud) == scope) {
      await _updateOrder(scope, task, null,
          apply: {for (final e in ids.indexed) e.$2: e.$1});
    }
  }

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
    final order = (await readTagPreferences(scope)).tasks['order'];
    if (order != null && tagScope(cloud) == scope) {
      await _pushTagOrder(cloud, scope, order);
    }
    if (tagScope(cloud) != scope) return;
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
