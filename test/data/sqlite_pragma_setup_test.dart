import 'dart:io';

import 'package:beecount/data/db.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// 数据库连接初始化 PRAGMA 回归：WAL + busy_timeout。
void main() {
  test('configureSqliteConnection 开启 WAL 并设置 busy_timeout=5000', () async {
    final dir =
        await Directory.systemTemp.createTemp('beecount_sqlite_pragma_');
    final file = File('${dir.path}/pragma_test.sqlite');
    final db = BeeDatabase.forTesting(
      NativeDatabase(file, setup: configureSqliteConnection),
    );
    try {
      final journal = await db.customSelect('PRAGMA journal_mode').getSingle();
      final busy = await db.customSelect('PRAGMA busy_timeout').getSingle();
      expect((journal.data.values.first as String).toLowerCase(), 'wal');
      expect(busy.data.values.first, 5000);

      // 主库可正常读写。
      await db.customStatement('CREATE TABLE t (id INTEGER PRIMARY KEY)');
      await db.customStatement('INSERT INTO t (id) VALUES (1)');
      final count =
          await db.customSelect('SELECT COUNT(*) AS c FROM t').getSingle();
      expect(count.data['c'], 1);
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
