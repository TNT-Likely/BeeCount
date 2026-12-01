/// v38 迁移:承担方成员表 + transactions.member_id。
///
/// 覆盖:
/// - onCreate 自动写入 6 个预设成员,isSelf 唯一
/// - 预设成员的名称与排序符合需求约定
/// - transactions.member_id 默认 NULL,即"本人"(存量数据不迁移的语义基础)
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:beecount/data/db.dart';

void main() {
  late BeeDatabase db;

  setUp(() {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  test('新建库自动写入 6 个预设成员，本人唯一且全部启用', () async {
    final members = await db.select(db.members).get();
    expect(members.length, 6);
    expect(members.where((m) => m.isSelf).length, 1);
    expect(members.firstWhere((m) => m.isSelf).name, '本人');
    expect(members.every((m) => m.isActive), isTrue);
  });

  test('预设成员按约定顺序排列', () async {
    final rows = await db
        .customSelect('SELECT name FROM members ORDER BY sort_order')
        .get();
    expect(
      rows.map((r) => r.read<String>('name')).toList(),
      ['本人', '配偶', '孩子', '父母', '家庭公共', '朋友'],
    );
  });

  test('transactions.member_id 默认 NULL（即"本人"）', () async {
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    await db.into(db.transactions).insert(TransactionsCompanion.insert(
          ledgerId: 1,
          type: 'expense',
          amount: 10.0,
        ));
    final tx = await db.select(db.transactions).getSingle();
    expect(tx.memberId, isNull);
  });

  test('member_id 索引存在', () async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master "
            "WHERE type = 'index' AND name = 'idx_transactions_member'")
        .get();
    expect(rows, isNotEmpty);
  });
}
