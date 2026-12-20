// AI 记账分类匹配不到时的兜底:只落**一级**通用「其他」。
//
// 由复现用例改写(原断言锁的是缺陷落点:二级模式「其他投资亏损」、一级模式
// 「工作」)。走的是生产路径:
//   WelcomePage → db.ensureSeed(SeedService.seedDatabase)   ← 官方默认分类预设
//   AiBookkeeper → BillCreationService.createFromBill       ← 被测链路
// 只有 LLM 一步换成原样吐出 BillInfo 的替身,5 条 AI 记账通道共用这条出口。
//
// 锁死:
// - 两种分类模式 × 支出/收入 × 全部 locale:匹配不到时落到一级「其他」
// - 二级子分类(「其他投资亏损」等)永远不作兜底;规则/模糊匹配结果不变
// - AI 直接给「其他」时落到一级「其他」
// - 用户自建的一级「其他」(各语言写法)能被识别;二级的同名分类不行
// - 没有一级「其他」时退到列表最后一个,并打 warning
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';
import 'package:beecount/services/data/seed_service.dart';
import 'package:beecount/services/system/logger_service.dart';

/// 一笔落库的结果:实际挂到的分类、匹配路径和 BillCreationService 的日志。
class _Landing {
  final Category? category;
  final String path;
  final List<({String level, String message})> logs;
  final Transaction? transaction;

  _Landing(this.category, this.path, this.logs, this.transaction);

  bool get onOther => category?.syncId != null
      ? category!.syncId == SeedService.otherCategorySyncId(category!.kind)
      : false;

  List<String> get warnings =>
      logs.where((e) => e.level == 'warning').map((e) => e.message).toList();
}

String _otherName(Locale locale) =>
    lookupAppLocalizations(locale).commonOther;

/// 新建一个带官方默认预设的库,喂一条 BillInfo,返回落点与匹配路径。
Future<_Landing> _land({
  required bool hierarchical,
  required BillInfo bill,
  Locale locale = const Locale('zh'),
  bool viaBookkeeper = false,
  Future<void> Function(LocalRepository repo)? prepare,
}) async {
  SharedPreferences.setMockInitialValues({});
  final db = BeeDatabase.forTesting(NativeDatabase.memory());
  try {
    // —— 与 WelcomePage._finishWelcome 相同的种子调用 ——
    final l10n = lookupAppLocalizations(locale);
    await db.transaction(() => db.ensureSeed(
          l10n: l10n,
          currency: 'CNY',
          useHierarchicalCategories: hierarchical,
        ));
    final repo = LocalRepository(db);
    final ledgerId = (await repo.getAllLedgers()).single.id;
    if (prepare != null) await prepare(repo);

    final start = DateTime.now();
    final int? txId;
    if (viaBookkeeper) {
      // AiBookkeeper.fromText:对话 / Agent 工具 / 自动文本共用的文本记账出口
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: _CannedEngine(bill),
        persister: BillCreationService(repo),
      );
      final result = await bookkeeper.fromText(
        text: 'stub input',
        ledgerId: ledgerId,
        billingTypes: const [],
      );
      txId = result.transactionIds.isEmpty ? null : result.transactionIds.first;
    } else {
      txId = await BillCreationService(repo).createFromBill(
        bill: bill,
        ledgerId: ledgerId,
      );
    }

    final logs = logger.logs
        .where((e) => !e.timestamp.isBefore(start) && e.tag == 'BillCreation')
        .map((e) => (level: e.level.name, message: e.message))
        .toList();
    // 规则匹配成功时不打「命中」日志
    var path = 'rule';
    if (logs.any((e) => e.message.contains('[分类匹配-完全]'))) path = 'exact';
    if (logs.any((e) => e.message.contains('[分类匹配-模糊]'))) path = 'fuzzy';
    if (logs.any((e) => e.message.contains('[分类兜底]'))) path = 'fallback';

    final tx = txId == null ? null : await repo.getTransactionById(txId);
    Category? landed;
    if (tx?.categoryId != null) {
      landed = await repo.getCategoryById(tx!.categoryId!);
    }
    return _Landing(landed, path, logs, tx);
  } finally {
    await db.close();
  }
}

BillInfo _expense(String? category, {String note = '日常消费'}) => BillInfo(
      amount: -30,
      time: DateTime(2026, 12, 19, 12),
      category: category,
      note: note,
      type: BillType.expense,
    );

BillInfo _income(String category, {String note = '进账'}) => BillInfo(
      amount: 500,
      time: DateTime(2026, 12, 19, 12),
      category: category,
      note: note,
      type: BillType.income,
    );

/// 最小 AiExtractionEngine 替身:原样吐出给定的 BillInfo(模拟「AI 给了一个
/// 列表里没有的分类名」)。只替换 LLM 这一步,其后的链路全是生产代码。
class _CannedEngine implements AiExtractionEngine {
  _CannedEngine(this.bill);
  final BillInfo bill;

  @override
  Future<List<BillInfo>> extractFromText(String text,
      AiExtractionContext context, {String billGuard = ''}) async => [bill];

  @override
  Future<List<BillInfo>> extractFromImage(File image,
      AiExtractionContext context, {String billGuard = ''}) async => [bill];

  @override
  Future<AudioExtractionResult> extractFromAudio(
          File image, AiExtractionContext context) async =>
      AudioExtractionResult(bills: [bill], recognizedText: 'stub');

  @override
  Future<String?> speechToText(File audio) async => 'stub';
}

/// 从预设里删掉一级「其他」,模拟用户手动删除。
Future<void> _deleteOther(LocalRepository repo) async {
  await repo.deleteCategoriesByIds((await repo.getAllCategories())
      .where((c) => c.syncId == SeedService.otherCategorySyncId(c.kind))
      .map((c) => c.id)
      .toList());
}

const _locales = [
  Locale('zh'),
  Locale('zh', 'TW'),
  Locale('en'),
  Locale('ko'),
  Locale('ru'),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('二级分类模式 + 官方默认预设', () {
    test('AI 给「高铁票」→ 兜底到一级「其他」,不再是「其他投资亏损」', () async {
      final l = await _land(
        hierarchical: true,
        bill: _expense('高铁票', note: '高铁票'),
      );
      expect(l.path, 'fallback');
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
      expect(l.category!.name, '其他');
      expect(l.category!.level, 1);
      expect(l.warnings, isEmpty, reason: '有「其他」可兜底时不应告警');
    });

    test('其它同样匹配不到的输入都落到一级「其他」', () async {
      const inputs = [
        ('火车票', '高铁票'),
        ('高铁', '高铁票'),
        ('会员费', '会员费'),
        ('理发', '剪头发'),
      ];
      for (final (category, note) in inputs) {
        final l = await _land(
            hierarchical: true, bill: _expense(category, note: note));
        expect(l.path, 'fallback', reason: '$category 应走到兜底');
        expect(l.onOther, isTrue, reason: '$category 落点:${l.category?.name}');
      }
    });

    test('能匹配到的输入结果不变(完全 / 模糊 / 规则)', () async {
      final mortgage = await _land(hierarchical: true, bill: _expense('房贷'));
      expect((mortgage.path, mortgage.category!.name), ('exact', '房贷'));

      final pet = await _land(hierarchical: true, bill: _expense('宠物疫苗'));
      expect((pet.path, pet.category!.name), ('fuzzy', '宠物'));

      final haircut = await _land(
          hierarchical: true,
          bill: _expense('完全没这个分类', note: '理发'));
      expect((haircut.path, haircut.category!.name), ('rule', '美容'));
    });
  });

  group('一级分类模式 + 官方默认预设', () {
    test('AI 给「高铁票」→ 兜底到一级「其他」,不再是「工作」', () async {
      final l = await _land(
        hierarchical: false,
        bill: _expense('高铁票', note: '高铁票'),
      );
      expect(l.path, 'fallback');
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
      expect(l.category!.name, '其他');
      expect(l.warnings, isEmpty);
    });

    test('其它同样匹配不到的输入都落到一级「其他」', () async {
      const inputs = [
        ('火车票', '高铁票'),
        ('高铁', '高铁票'),
        ('视频会员', '视频会员'),
      ];
      for (final (category, note) in inputs) {
        final l = await _land(
            hierarchical: false, bill: _expense(category, note: note));
        expect(l.path, 'fallback', reason: '$category 应走到兜底');
        expect(l.onOther, isTrue, reason: '$category 落点:${l.category?.name}');
      }
    });

    test('用户拖动过分类排序也不影响兜底落点', () async {
      // 把排最后的一级分类拖到第一位:兜底不再依赖「谁排在含「其他」的最前面」
      final l = await _land(
        hierarchical: false,
        bill: _expense('高铁票', note: '高铁票'),
        prepare: (repo) async {
          final topLevel = (await repo.getAllCategories())
              .where((c) => c.kind == 'expense' && c.level == 1)
              .toList();
          topLevel.insert(0, topLevel.removeLast());
          await repo.updateCategorySortOrders([
            for (var i = 0; i < topLevel.length; i++)
              (id: topLevel[i].id, sortOrder: i),
          ]);
        },
      );
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
    });
  });

  group('经 AiBookkeeper.fromText 落库(5 条 AI 记账通道的共用出口)', () {
    test('二级 / 一级结果与直接调 createFromBill 一致', () async {
      final hier = await _land(
        hierarchical: true,
        bill: _expense('高铁票', note: '高铁票'),
        viaBookkeeper: true,
      );
      final flat = await _land(
        hierarchical: false,
        bill: _expense('高铁票', note: '高铁票'),
        viaBookkeeper: true,
      );
      expect(hier.onOther, isTrue, reason: '二级落点:${hier.category?.name}');
      expect(flat.onOther, isTrue, reason: '一级落点:${flat.category?.name}');
      expect((hier.category!.name, flat.category!.name), ('其他', '其他'));
    });
  });

  group('收入侧', () {
    test('二级模式:兜底到一级「其他」', () async {
      final l = await _land(hierarchical: true, bill: _income('稿费'));
      expect(l.path, 'fallback');
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
      expect(l.transaction!.type, 'income');
    });

    test('一级模式:兜底到一级「其他」,不再是「公积金」', () async {
      final l = await _land(hierarchical: false, bill: _income('稿费'));
      expect(l.path, 'fallback');
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
    });
  });

  group('繁中 / 英 / 韩 / 俄 默认预设', () {
    test('两种分类模式下都落到该语言的一级「其他」', () async {
      for (final locale in _locales) {
        for (final hierarchical in [false, true]) {
          final expense = await _land(
            hierarchical: hierarchical,
            locale: locale,
            bill: _expense('ZZZ-unmatchable', note: 'ZZZ-unmatchable'),
          );
          final income = await _land(
            hierarchical: hierarchical,
            locale: locale,
            bill: _income('ZZZ-unmatchable'),
          );
          for (final l in [expense, income]) {
            expect(l.path, 'fallback');
            expect(l.onOther, isTrue,
                reason: '${locale.toLanguageTag()} 落点:${l.category?.name}');
            expect(l.category!.name, _otherName(locale));
            expect(l.category!.level, 1);
          }
        }
      }
    });

    test('各语言预设的「其他」写法', () {
      expect(_otherName(const Locale('zh')), '其他');
      expect(_otherName(const Locale('zh', 'TW')), '其他');
      expect(_otherName(const Locale('en')), 'Other');
      expect(_otherName(const Locale('ko')), '기타');
      expect(_otherName(const Locale('ru')), 'Другое');
    });
  });

  group('边界', () {
    test('AI 没给分类名(null / 空串),备注也命中不了规则 → 兜底', () async {
      for (final hierarchical in [false, true]) {
        for (final category in [null, '']) {
          final l = await _land(
            hierarchical: hierarchical,
            bill: _expense(category, note: '高铁票'),
          );
          expect(l.onOther, isTrue,
              reason: 'hierarchical=$hierarchical category=$category');
        }
      }
    });

    test('AI 直接给「其他」→ 落到这个一级「其他」', () async {
      for (final hierarchical in [false, true]) {
        final l = await _land(
          hierarchical: hierarchical,
          bill: _expense('其他', note: '高铁票'),
        );
        // 预设里有了叫「其他」的一级分类,走的是完全匹配,不再被模糊匹配到
        // 「其他投资亏损」
        expect(l.path, 'exact');
        expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
        expect(l.category!.level, 1);
      }
    });

    test('AI 给「其它」(异体写法)→ 兜底到「其他」', () async {
      final l = await _land(hierarchical: true, bill: _expense('其它'));
      expect(l.path, 'fallback');
      expect(l.onOther, isTrue, reason: '落点:${l.category?.name}');
    });

    test('转账不涉及「其他」,也不告警', () async {
      final l = await _land(
        hierarchical: true,
        bill: const BillInfo(
          amount: 800,
          type: BillType.transfer,
          fromAccount: '建行',
          toAccount: '微信零钱',
        ),
      );
      expect(l.transaction!.type, 'transfer');
      expect(l.category!.kind, 'transfer');
      expect(l.warnings, isEmpty);
    });
  });

  group('没有一级「其他」时(用户删掉了)', () {
    test('退到列表最后一个,并打 warning', () async {
      // 一级预设最后一个「工作」;二级预设删掉「其他」后最后是一级「美容」
      final flat = await _land(
        hierarchical: false,
        bill: _expense('高铁票', note: '高铁票'),
        prepare: _deleteOther,
      );
      expect((flat.path, flat.category!.name), ('fallback', '工作'));
      expect(flat.warnings, hasLength(1));
      expect(flat.warnings.single, contains('没有一级「其他」'));

      final hier = await _land(
        hierarchical: true,
        bill: _expense('高铁票', note: '高铁票'),
        prepare: _deleteOther,
      );
      expect((hier.path, hier.category!.name), ('fallback', '美容'));
      expect(hier.warnings, hasLength(1));
    });

    test('收入侧同样告警', () async {
      final l = await _land(
        hierarchical: false,
        bill: _income('稿费'),
        prepare: _deleteOther,
      );
      expect(l.category!.name, '公积金');
      expect(l.warnings, hasLength(1));
    });
  });

  group('用户自建的分类', () {
    late BeeDatabase db;
    late LocalRepository repo;
    late int ledgerId;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = BeeDatabase.forTesting(NativeDatabase.memory());
      repo = LocalRepository(db);
      ledgerId = await repo.createLedger(name: 'test', currency: 'CNY');
    });

    tearDown(() => db.close());

    Future<Category?> record(String? category) async {
      final id = await BillCreationService(repo).createFromBill(
        bill: _expense(category, note: '没有任何线索的备注'),
        ledgerId: ledgerId,
      );
      final tx = await repo.getTransactionById(id!);
      return tx?.categoryId == null ? null : repo.getCategoryById(tx!.categoryId!);
    }

    test('自建的一级「其他」能被识别,即使二级里有排在前面的「其他××」', () async {
      final dining = await repo.createCategory(name: '餐饮', kind: 'expense');
      // 排序靠前的二级「其他美食」:旧实现会错落到它
      await repo.createSubCategory(
          parentId: dining, name: '其他美食', kind: 'expense');
      final mine = await repo.createCategory(
          name: '其他', kind: 'expense', sortOrder: 9);

      expect((await record('高铁票'))?.id, mine);
    });

    test('只有二级的「其他××」时不作为兜底', () async {
      final dining = await repo.createCategory(name: '餐饮', kind: 'expense');
      await repo.createSubCategory(
          parentId: dining, name: '其他美食', kind: 'expense');
      final work = await repo.createCategory(
          name: '工作', kind: 'expense', sortOrder: 5);

      expect((await record('高铁票'))?.id, work);
    });

    test('各语言写法的自建一级「其他」都能被识别', () async {
      const names = ['其它', '杂项', 'Other', '기타', 'Другое', 'Прочие расходы'];
      for (var i = 0; i < names.length; i++) {
        await repo.createCategory(name: '餐饮$i', kind: 'expense', sortOrder: i);
      }
      for (final name in names) {
        final created =
            await repo.createCategory(name: name, kind: 'expense', sortOrder: 0);
        expect((await record('高铁票'))?.id, created, reason: name);
        await repo.deleteCategory(created);
      }
    });
  });

  group('共享账本(非 owner 成员看到的是 owner 分类的镜像)', () {
    test('镜像里带官方「其他」时按 syncId 兜底,交易挂 categorySyncIdOverride',
        () async {
      SharedPreferences.setMockInitialValues({});
      final db = BeeDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = LocalRepository(db);
      final ledgerId = await repo.createLedger(name: '家庭', currency: 'CNY');
      await (db.update(db.ledgers)..where((l) => l.id.equals(ledgerId))).write(
          const LedgersCompanion(
              isShared: Value(true),
              myRole: Value('editor'),
              syncId: Value('shared-ledger')));
      await db.customStatement('''
        INSERT INTO shared_ledger_categories
          (ledger_sync_id, sync_id, name, kind, level, parent_sync_id,
            sort_order, updated_at)
        VALUES ('shared-ledger', 'owner-dining', '餐饮', 'expense', 1, NULL, 0, 0),
          ('shared-ledger', 'owner-invest', '投资亏损', 'expense', 1, NULL, 1, 0),
          ('shared-ledger', 'owner-invest-other', '其他投资亏损', 'expense', 2,
            'owner-invest', 2, 0),
          ('shared-ledger', ?, '其他', 'expense', 1, NULL, 21, 0)
      ''', [SeedService.otherCategorySyncId('expense')]);

      final id = await BillCreationService(repo).createFromBill(
        bill: _expense('高铁票', note: '高铁票'),
        ledgerId: ledgerId,
      );
      final tx = (await repo.getTransactionById(id!))!;
      expect(tx.categoryId, isNull, reason: '共享分类不在本地分类表里');
      expect(tx.categorySyncIdOverride,
          SeedService.otherCategorySyncId('expense'));
    });
  });
}
