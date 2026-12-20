// 默认预设的一级通用「其他」与存量补种契约测试。
//
// 锁死:
// - 一级、二级两种预设 × 全部 locale:支出、收入各有一个一级「其他」,
//   syncId 由 seed key 确定性生成且稳定,排在末尾,不带子分类;
// - 存量补种只补这一项:已有(同 syncId 或同 (name, kind))就跳过,不把用户
//   删掉的其他默认分类加回来,重复执行幂等,并登记为 user-global 同步变更;
// - 一次性开关:全新安装(欢迎页未完成)不处理也不置位,处理成功才置位。
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/category_repository.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/services/data/seed_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const locales = [
    Locale('zh'),
    Locale('zh', 'TW'),
    Locale('en'),
    Locale('ko'),
    Locale('ru'),
  ];
  const kinds = ['expense', 'income'];

  Future<AppLocalizations> l10nOf(Locale locale) =>
      AppLocalizations.delegate.load(locale);

  /// 新建一个带官方默认预设的库(与 WelcomePage._finishWelcome 相同的调用)。
  Future<(BeeDatabase, LocalRepository)> seeded(
    AppLocalizations l10n, {
    required bool hierarchical,
  }) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.transaction(() => db.ensureSeed(
          l10n: l10n,
          currency: 'CNY',
          useHierarchicalCategories: hierarchical,
        ));
    return (db, LocalRepository(db));
  }

  /// 把新种子库变回「旧版本种出来的样子」:去掉一级「其他」。
  Future<void> removeOther(LocalRepository repo) async {
    final others = (await repo.getAllCategories())
        .where((c) => c.syncId == SeedService.otherCategorySyncId(c.kind))
        .toList();
    await repo.deleteCategoriesByIds(others.map((c) => c.id).toList());
  }

  Future<Category?> otherOf(LocalRepository repo, String kind) async {
    for (final c in await repo.getAllCategories()) {
      if (c.kind == kind && c.syncId == SeedService.otherCategorySyncId(kind)) {
        return c;
      }
    }
    return null;
  }

  // ============================================================
  // 预设
  // ============================================================

  group('默认预设带一级「其他」', () {
    for (final locale in locales) {
      for (final hierarchical in [false, true]) {
        final mode = hierarchical ? '二级' : '一级';
        test('${locale.toLanguageTag()} · $mode分类模式:支出、收入各一个,'
            'syncId 稳定,排在末尾', () async {
          final l10n = await l10nOf(locale);
          final (_, repo) = await seeded(l10n, hierarchical: hierarchical);

          for (final kind in kinds) {
            final sameKind = await repo.getUsableCategories(kind);
            final topLevel = sameKind.where((c) => c.level == 1).toList();
            final other = await otherOf(repo, kind);

            expect(other, isNotNull, reason: '$kind 缺少一级「其他」');
            expect(other!.syncId, SeedService.otherCategorySyncId(kind));
            expect(other.name, l10n.commonOther);
            expect((other.level, other.parentId), (1, null));
            expect(other.icon, 'category');
            expect(await repo.getSubCategories(other.id), isEmpty,
                reason: '通用「其他」不带子分类');
            expect(topLevel.last.id, other.id, reason: '应排在一级分类末尾');
            expect(sameKind.last.id, other.id, reason: '应是该类型列表最后一个');
            expect(sameKind.where((c) => c.name == other.name), hasLength(1),
                reason: '(name, kind) 不得重复');
            // 名字取自该语言一级分类清单的末项
            final list = kind == 'expense'
                ? l10n.categoryExpenseList
                : l10n.categoryIncomeList;
            expect(list.split('-').last.trim(), other.name);
          }
        });
      }
    }

    test('syncId 稳定:由 seed key 确定性生成,跨语言、跨模式相同', () async {
      // 独立于 Dart 实现按 uuid v5(namespace, 'cat:<kind>:1:<key>') 算出的值
      expect(SeedService.otherCategorySyncId('expense'),
          '8899479b-cc3a-58be-af71-c78b1041c480');
      expect(SeedService.otherCategorySyncId('income'),
          'a601660c-eb2f-515a-8417-00db6dbba505');
      for (final locale in locales) {
        for (final hierarchical in [false, true]) {
          final l10n = await l10nOf(locale);
          final (_, repo) = await seeded(l10n, hierarchical: hierarchical);
          for (final kind in kinds) {
            expect((await otherOf(repo, kind))!.syncId,
                SeedService.otherCategorySyncId(kind),
                reason: '${locale.toLanguageTag()} $kind');
          }
        }
      }
    });

    test('一级分类清单与 key 列表长度一致,末项就是「其他」', () async {
      for (final locale in locales) {
        final l10n = await l10nOf(locale);
        expect(l10n.categoryExpenseList.split('-').length,
            SeedService.flatExpenseCategoryKeys.length);
        expect(l10n.categoryIncomeList.split('-').length,
            SeedService.flatIncomeCategoryKeys.length);
        expect(SeedService.flatExpenseCategoryKeys.last,
            SeedService.otherCategoryKey);
        expect(SeedService.flatIncomeCategoryKeys.last,
            SeedService.otherCategoryKey);
        expect(SeedService.hierarchicalExpenseCategories.keys.last,
            SeedService.otherCategoryKey);
        expect(SeedService.hierarchicalIncomeCategories.keys.last,
            SeedService.otherCategoryKey);
        // 「其他」不是任何一级分类清单里已有的名字,不会撞 (name, kind) 唯一
        expect(l10n.categoryExpenseList.split('-').where((n) => n.trim() == l10n.commonOther),
            hasLength(1));
        expect(l10n.categoryIncomeList.split('-').where((n) => n.trim() == l10n.commonOther),
            hasLength(1));
      }
    });

    test('新种子库上再补种是空操作(幂等)', () async {
      for (final hierarchical in [false, true]) {
        final l10n = await l10nOf(const Locale('zh'));
        final (_, repo) = await seeded(l10n, hierarchical: hierarchical);
        final before = await repo.getAllCategories();
        expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
            0);
        expect(await repo.getAllCategories(), before);
      }
    });
  });

  // ============================================================
  // 存量补种
  // ============================================================

  group('存量分类集补种一级「其他」', () {
    for (final hierarchical in [false, true]) {
      final mode = hierarchical ? '二级' : '一级';
      test('$mode分类模式:只补「其他」,排在末尾,syncId 与新种子相同', () async {
        final l10n = await l10nOf(const Locale('zh'));
        final (_, repo) = await seeded(l10n, hierarchical: hierarchical);
        await removeOther(repo);
        // 用户删掉的其他默认分类(两种预设都有「宠物」):补种后不应回来
        final pets = (await repo.getAllCategories())
            .where((c) => c.level == 1 && c.name == '宠物');
        await repo.deleteCategoriesByIds(pets.map((c) => c.id).toList());
        final before = await repo.getAllCategories();

        expect(
            await SeedService.addOtherCategories(repository: repo, l10n: l10n), 2);

        final after = await repo.getAllCategories();
        final added =
            after.where((c) => !before.any((b) => b.id == c.id)).toList();
        expect(added.map((c) => c.name), ['其他', '其他']);
        for (final kind in kinds) {
          final other = (await otherOf(repo, kind))!;
          expect(other.syncId, SeedService.otherCategorySyncId(kind));
          expect((other.level, other.parentId, other.icon),
              (1, null, 'category'));
          final topLevel = (await repo.getUsableCategories(kind))
              .where((c) => c.level == 1)
              .toList();
          expect(topLevel.last.id, other.id, reason: '补在一级分类末尾');
          expect(
            other.sortOrder,
            before
                .where((c) => c.kind == kind && c.level == 1)
                .map((c) => c.sortOrder)
                .reduce((a, b) => a > b ? a : b) +
                1,
          );
        }
        // 用户删掉的「宠物」没有被加回来,其余分类原样
        expect(after.where((c) => c.name == '宠物'), isEmpty);
        expect(
          after.where((c) => added.every((a) => a.id != c.id)).map((c) => c.id),
          before.map((c) => c.id),
        );
      });
    }

    test('补出来的「其他」与新种子种出来的一模一样', () async {
      for (final hierarchical in [false, true]) {
        final l10n = await l10nOf(const Locale('zh'));
        final (_, upgraded) = await seeded(l10n, hierarchical: hierarchical);
        await removeOther(upgraded);
        await SeedService.addOtherCategories(repository: upgraded, l10n: l10n);
        final (_, fresh) = await seeded(l10n, hierarchical: hierarchical);

        for (final kind in kinds) {
          final a = (await otherOf(upgraded, kind))!;
          final b = (await otherOf(fresh, kind))!;
          expect((a.name, a.syncId, a.level, a.parentId, a.icon, a.kind),
              (b.name, b.syncId, b.level, b.parentId, b.icon, b.kind));
        }
      }
    });

    test('重复执行幂等:第二次不再新建', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final (_, repo) = await seeded(l10n, hierarchical: false);
      await removeOther(repo);
      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          2);
      final once = await repo.getAllCategories();
      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          0);
      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          0);
      expect(await repo.getAllCategories(), once);
    });

    test('用户自己建的一级「其他」已存在:不重复建', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final (_, repo) = await seeded(l10n, hierarchical: false);
      await removeOther(repo);
      final mine =
          await repo.createCategory(name: '其他', kind: 'expense', sortOrder: 0);
      final expenseBefore =
          (await repo.getAllCategories()).where((c) => c.kind == 'expense');

      // 只补了收入侧
      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          1);
      final expenseAfter =
          (await repo.getAllCategories()).where((c) => c.kind == 'expense');
      expect(expenseAfter.map((c) => c.id), expenseBefore.map((c) => c.id));
      // 用户自建的那一个原样保留,不改写它的 syncId
      final kept = expenseAfter.firstWhere((c) => c.id == mine);
      expect(kept.syncId, isNot(SeedService.otherCategorySyncId('expense')));
      expect(await otherOf(repo, 'income'), isNotNull);
    });

    test('同名分类在二级(建不了一级):跳过该类型,不抛异常', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final (_, repo) = await seeded(l10n, hierarchical: true);
      await removeOther(repo);
      final dining = (await repo.getAllCategories())
          .firstWhere((c) => c.name == '餐饮' && c.level == 1);
      await repo.createSubCategory(
          parentId: dining.id, name: '其他', kind: 'expense');

      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          1);
      final namedOther =
          (await repo.getAllCategories()).where((c) => c.name == '其他');
      expect(namedOther, hasLength(2)); // 二级的「餐饮 / 其他」+ 收入侧新补的
      expect(namedOther.where((c) => c.kind == 'expense').single.level, 2);
      expect(await otherOf(repo, 'income'), isNotNull);
    });

    test('官方「其他」被用户改名:按 syncId 认得出,不再新建', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final (_, repo) = await seeded(l10n, hierarchical: false);
      await repo.updateCategory((await otherOf(repo, 'expense'))!.id,
          name: '零碎');

      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          0);
      expect((await repo.getAllCategories()).where((c) => c.name == '零碎'),
          hasLength(1));
    });

    test('某类型下没有任何分类:保持空,不补', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final (_, repo) = await seeded(l10n, hierarchical: false);
      await repo.deleteCategoriesByIds((await repo.getAllCategories())
          .where((c) => c.kind == 'income')
          .map((c) => c.id)
          .toList());
      await removeOther(repo);

      expect(await SeedService.addOtherCategories(repository: repo, l10n: l10n),
          1);
      expect(
        (await repo.getAllCategories()).where((c) => c.kind == 'income'),
        isEmpty,
      );
      expect(await otherOf(repo, 'expense'), isNotNull);
    });

    test('名称跟随传入的语言', () async {
      final (_, repo) =
          await seeded(await l10nOf(const Locale('en')), hierarchical: false);
      await removeOther(repo);
      await SeedService.addOtherCategories(
          repository: repo, l10n: await l10nOf(const Locale('ko')));
      expect((await otherOf(repo, 'expense'))!.name, '기타');
      expect((await otherOf(repo, 'income'))!.name, '기타');
    });

    test('补种的分类登记为 user-global 同步变更(ledgerId = 0)', () async {
      final l10n = await l10nOf(const Locale('zh'));
      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.transaction(() => db.ensureSeed(
          l10n: l10n, currency: 'CNY', useHierarchicalCategories: true));
      // 用不带 tracker 的仓库把库变回旧版本的样子,避免夹具本身产生变更记录
      await removeOther(LocalRepository(db));
      final tracker = ChangeTracker(db);
      final repo = LocalRepository(db, changeTracker: tracker);

      await SeedService.addOtherCategories(repository: repo, l10n: l10n);

      final changes = await tracker.getUnpushedChangesForLedger(0);
      expect(changes.map((c) => c.entityType), everyElement('category'));
      expect(changes.map((c) => c.action), everyElement('create'));
      expect(changes.map((c) => c.entitySyncId).toSet(),
          {for (final kind in kinds) SeedService.otherCategorySyncId(kind)});
    });
  });

  // ============================================================
  // 一次性开关
  // ============================================================

  group('backfillOtherCategoriesOnce 只处理一次', () {
    late AppLocalizations l10n;
    setUp(() async => l10n = await l10nOf(const Locale('zh')));

    /// 欢迎页已完成的旧版本用户:分类集里没有「其他」。
    Future<(BeeDatabase, LocalRepository)> existingUser() async {
      final result = await seeded(l10n, hierarchical: false);
      await removeOther(result.$2);
      return result;
    }

    test('老用户(欢迎页已完成):补种并置位,之后用户删掉不再补回', () async {
      SharedPreferences.setMockInitialValues({'welcome_shown': true});
      final (_, repo) = await existingUser();
      final prefs = await SharedPreferences.getInstance();

      expect(
        await SeedService.backfillOtherCategoriesOnce(
            repository: repo, l10n: l10n, prefs: prefs),
        2,
      );
      expect(prefs.getBool(SeedService.otherCategoryBackfillPrefKey), isTrue);

      // 用户之后删掉「其他」:下次启动不再补回
      await removeOther(repo);
      expect(
        await SeedService.backfillOtherCategoriesOnce(
            repository: repo, l10n: l10n, prefs: prefs),
        0,
      );
      expect(await otherOf(repo, 'expense'), isNull);
      expect(await otherOf(repo, 'income'), isNull);
    });

    test('全新安装(欢迎页未完成):不处理也不置位', () async {
      SharedPreferences.setMockInitialValues({'welcome_shown': false});
      final (_, repo) = await existingUser();
      final prefs = await SharedPreferences.getInstance();

      expect(
        await SeedService.backfillOtherCategoriesOnce(
            repository: repo, l10n: l10n, prefs: prefs),
        0,
      );
      expect(prefs.containsKey(SeedService.otherCategoryBackfillPrefKey), isFalse);
      expect(await otherOf(repo, 'expense'), isNull);
    });

    test('全新安装走了「导入旧配置」:之后的启动把「其他」补上', () async {
      SharedPreferences.setMockInitialValues({'welcome_shown': false});
      final (_, repo) = await existingUser();
      final prefs = await SharedPreferences.getInstance();
      await SeedService.backfillOtherCategoriesOnce(
          repository: repo, l10n: l10n, prefs: prefs);

      // 欢迎页导入旧配置只置 welcome_shown,不置补种标志
      await prefs.setBool('welcome_shown', true);
      expect(
        await SeedService.backfillOtherCategoriesOnce(
            repository: repo, l10n: l10n, prefs: prefs),
        2,
      );
      expect(await otherOf(repo, 'expense'), isNotNull);
    });

    test('全新安装走了新用户流程(欢迎页已置位):分类被删也不补', () async {
      SharedPreferences.setMockInitialValues({
        'welcome_shown': true,
        SeedService.otherCategoryBackfillPrefKey: true,
      });
      final (_, repo) = await existingUser();
      final before = await repo.getAllCategories();

      expect(
        await SeedService.backfillOtherCategoriesOnce(
            repository: repo,
            l10n: l10n,
            prefs: await SharedPreferences.getInstance()),
        0,
      );
      expect(await repo.getAllCategories(), before);
    });

    test('补种失败不置位,下次启动重试', () async {
      SharedPreferences.setMockInitialValues({'welcome_shown': true});
      final prefs = await SharedPreferences.getInstance();
      final failing = _FailingRepository();

      await expectLater(
        SeedService.backfillOtherCategoriesOnce(
            repository: failing, l10n: l10n, prefs: prefs),
        throwsStateError,
      );
      expect(prefs.containsKey(SeedService.otherCategoryBackfillPrefKey), isFalse);
    });
  });
}

/// 读分类就失败,模拟启动时数据库异常。
class _FailingRepository implements CategoryRepository {
  @override
  Future<List<Category>> getAllCategories() async => throw StateError('boom');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}');
}
