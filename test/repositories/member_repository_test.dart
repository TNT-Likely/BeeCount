/// 承担方成员 Repository 的行为约束。
///
/// 重点验证两条硬约束:
/// - "本人"不可删除、不可停用(member_id NULL 语义的基础)
/// - 成员被交易引用时不可删除,避免历史归属悬空
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/exceptions.dart';
import 'package:beecount/data/repositories/local/local_member_repository.dart';

void main() {
  late BeeDatabase db;
  late LocalMemberRepository repo;

  setUp(() async {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalMemberRepository(db);
    // 首次查询触发 onCreate(含预设成员种子)
    await db.select(db.members).get();
  });

  tearDown(() async => db.close());

  group('成员 CRUD', () {
    test('预设 6 个成员,本人可查', () async {
      final all = await repo.getAllMembers();
      expect(all.length, 6);
      final self = await repo.getSelfMember();
      expect(self, isNotNull);
      expect(self!.name, '本人');
      expect(self.isSelf, isTrue);
    });

    test('新建成员追加到末尾', () async {
      final id = await repo.createMember(name: '邻居');
      final created = await repo.getMemberById(id);
      expect(created!.sortOrder, 6);
      final list = await repo.getAllMembers();
      expect(list.last.name, '邻居');
    });

    test('新建撞同名抛 DuplicateNameException', () async {
      await expectLater(
        repo.createMember(name: '配偶'),
        throwsA(isA<DuplicateNameException>()),
      );
    });

    test('upsertMember 命中已有成员时不新建', () async {
      final before = (await repo.getAllMembers()).length;
      final id = await repo.upsertMember(name: '配偶');
      final after = await repo.getAllMembers();
      expect(after.length, before);
      expect(after.firstWhere((m) => m.id == id).name, '配偶');
    });

    test('upsertMember 未命中时新建', () async {
      final id = await repo.upsertMember(name: '同事');
      expect((await repo.getMemberById(id))!.name, '同事');
    });

    test('改名撞其他成员抛 DuplicateNameException', () async {
      final id = await repo.createMember(name: '邻居');
      await expectLater(
        repo.updateMember(id, name: '配偶'),
        throwsA(isA<DuplicateNameException>()),
      );
    });
  });

  group('保护规则', () {
    test('本人不可删除', () async {
      final self = (await repo.getSelfMember())!;
      await expectLater(
        repo.deleteMember(self.id),
        throwsA(isA<SelfMemberProtectedException>()),
      );
    });

    test('本人不可停用', () async {
      final self = (await repo.getSelfMember())!;
      await expectLater(
        repo.setMemberActive(self.id, isActive: false),
        throwsA(isA<SelfMemberProtectedException>()),
      );
    });

    test('无引用的成员可删除', () async {
      final id = await repo.createMember(name: '邻居');
      await repo.deleteMember(id);
      expect(await repo.getMemberById(id), isNull);
    });

    test('被交易引用的成员不可删除', () async {
      final id = await repo.createMember(name: '同事');
      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
      await db.into(db.transactions).insert(TransactionsCompanion.insert(
            ledgerId: 1,
            type: 'expense',
            amount: 20.0,
            memberId: Value(id),
          ));

      expect(await repo.countTransactionsForMember(id), 1);
      await expectLater(
        repo.deleteMember(id),
        throwsA(isA<MemberInUseException>()),
      );
      expect(await repo.getMemberById(id), isNotNull);
    });

    test('停用后不出现在选择器范围,但仍保留在历史名单', () async {
      final id = await repo.createMember(name: '邻居');
      await repo.setMemberActive(id, isActive: false);

      final active = await repo.getAllMembers(includeInactive: false);
      expect(active.any((m) => m.id == id), isFalse);

      final all = await repo.getAllMembers();
      expect(all.any((m) => m.id == id), isTrue);
    });
  });

  test('批量排序更新生效', () async {
    final all = await repo.getAllMembers();
    final reversed = <({int id, int sortOrder})>[
      for (var i = 0; i < all.length; i++)
        (id: all[all.length - 1 - i].id, sortOrder: i),
    ];
    await repo.updateMemberSortOrders(reversed);

    final after = await repo.getAllMembers();
    expect(after.first.id, reversed.first.id);
    expect(after.last.id, reversed.last.id);
  });
}
