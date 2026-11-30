import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';

/// 可编程的 fake engine。不做 AI 调用,直接返回预设的 bills。
class _FakeEngine implements AiExtractionEngine {
  List<BillInfo> bills;
  AudioExtractionResult audio;
  final List<AiExtractionContext> contexts = [];

  _FakeEngine({
    this.bills = const [],
    this.audio = const AudioExtractionResult(),
  });

  @override
  Future<List<BillInfo>> extractFromText(String text, AiExtractionContext ctx,
      {String billGuard = ''}) async {
    contexts.add(ctx);
    return bills;
  }

  @override
  Future<List<BillInfo>> extractFromImage(File image, AiExtractionContext ctx,
          {String billGuard = ''}) async =>
      bills;

  @override
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext ctx,
  ) async =>
      this.audio;

  @override
  Future<String?> speechToText(File audio) async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late LocalRepository repo;
  late BillCreationService persister;
  late int ledgerId;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    persister = BillCreationService(repo);
    ledgerId = await repo.createLedger(name: 'test');
    // 准备一些可用分类供 BillCreationService 匹配
    await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createCategory(name: '其他', kind: 'expense');
    await repo.createCategory(name: '工资', kind: 'income');
  });

  tearDown(() async {
    await db.close();
  });

  group('AiBookkeeper.fromText', () {
    test('清晰草稿直接使用模型已参考真实候选得到的结果', () async {
      await repo.createAccount(
        ledgerId: ledgerId,
        name: '微信支付',
        currency: 'CNY',
      );
      final engine = _FakeEngine();
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      await bookkeeper.extractTextBills(
        text: '午饭30，用微信付的',
        ledgerId: ledgerId,
        entry: BillInfo(
          amount: -30,
          time: DateTime(2026, 5, 26),
          category: '餐饮',
          account: '微信',
          type: BillType.expense,
        ),
      );

      expect(engine.contexts, isEmpty);
      expect(
          await bookkeeper.extractTextBills(
            text: '午饭30，用微信付的',
            ledgerId: ledgerId,
            entry: BillInfo(
              amount: -30,
              time: DateTime(2026, 5, 26),
              category: '餐饮',
              account: '微信支付',
              type: BillType.expense,
            ),
          ),
          hasLength(1));
    });

    test('单笔成功 → savedBills.length == 1 + isMulti=false', () async {
      final engine = _FakeEngine(bills: [
        BillInfo(
          amount: -30,
          time: DateTime(2026, 5, 26, 12, 0),
          category: '餐饮',
          type: BillType.expense,
          note: '午餐',
        ),
      ]);
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      final result = await bookkeeper.fromText(
        text: '午餐30',
        ledgerId: ledgerId,
        billingTypes: const ['ai_chat'],
      );

      expect(result.success, isTrue);
      expect(result.savedBills, hasLength(1));
      expect(result.transactionIds, hasLength(1));
      expect(result.isMulti, isFalse);
      expect(result.failedCount, 0);
      expect(result.totalAbsAmount, 30);
    });

    test('多笔成功 → 全部入库, isMulti=true', () async {
      final engine = _FakeEngine(bills: [
        BillInfo(
          amount: -5,
          time: DateTime(2026, 5, 26, 9, 0),
          category: '餐饮',
          type: BillType.expense,
        ),
        BillInfo(
          amount: -40,
          time: DateTime(2026, 5, 26, 12, 0),
          category: '餐饮',
          type: BillType.expense,
        ),
        BillInfo(
          amount: -35,
          time: DateTime(2026, 5, 26, 19, 0),
          category: '餐饮',
          type: BillType.expense,
        ),
      ]);
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      final result = await bookkeeper.fromText(
        text: '早5中40晚35',
        ledgerId: ledgerId,
        billingTypes: const ['ai_chat'],
      );

      expect(result.success, isTrue);
      expect(result.savedBills, hasLength(3));
      expect(result.transactionIds, hasLength(3));
      expect(result.isMulti, isTrue);
      expect(result.totalAbsAmount, 80);
    });

    test('engine 返回空 → success=false', () async {
      final engine = _FakeEngine(bills: const []);
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      final result = await bookkeeper.fromText(
        text: 'noop',
        ledgerId: ledgerId,
        billingTypes: const ['ai_chat'],
      );

      expect(result.success, isFalse);
      expect(result.transactionIds, isEmpty);
      expect(result.savedBills, isEmpty);
    });

    test('ledgerId 被附加到保存后的 BillInfo', () async {
      final engine = _FakeEngine(bills: [
        BillInfo(
          amount: -30,
          time: DateTime(2026, 5, 26, 12, 0),
          category: '餐饮',
          type: BillType.expense,
        ),
      ]);
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      final result = await bookkeeper.fromText(
        text: 'x',
        ledgerId: ledgerId,
        billingTypes: const ['ai_chat'],
      );

      expect(result.savedBills.first.ledgerId, ledgerId);
    });
  });

  group('真实识别与保存阶段', () {
    for (final voice in [false, true]) {
      test('保存阶段通知不重复，回调异常不影响入库 voice=$voice', () async {
        final bills = List.generate(
            2,
            (i) => BillInfo(
                amount: -10,
                time: DateTime(2026, 11, 13, 12),
                category: '餐饮',
                type: BillType.expense));
        final engine = _FakeEngine(
            bills: bills, audio: AudioExtractionResult(bills: bills));
        final bookkeeper = AiBookkeeper(
            repository: repo, engine: engine, persister: persister);
        var count = 0;
        void saving() {
          count++;
          // Presentation failures must never interrupt financial persistence.
          throw StateError('synthetic detached UI');
        }

        if (voice) {
          final response = await bookkeeper.fromAudio(
              audio: File('synthetic.wav'),
              ledgerId: ledgerId,
              billingTypes: const ['voice'],
              onSaving: saving);
          expect(response.result.savedCount, 2);
        } else {
          final result = await bookkeeper.fromImage(
              image: File('synthetic.png'),
              ledgerId: ledgerId,
              billingTypes: const ['image'],
              onSaving: saving);
          expect(result.savedCount, 2);
        }
        expect(count, 1);
        expect(await db.select(db.transactions).get(), hasLength(2));
      });
    }
    test('未识别到账单时不会展示保存阶段', () async {
      final bookkeeper = AiBookkeeper(
          repository: repo, engine: _FakeEngine(), persister: persister);
      var saving = false;
      final result = await bookkeeper.fromImage(
          image: File('empty.png'),
          ledgerId: ledgerId,
          billingTypes: const ['image'],
          onSaving: () => saving = true);
      expect(saving, isFalse);
      expect(result.savedCount, 0);
      expect(await db.select(db.transactions).get(), isEmpty);
    });
  });

  group('AiBookkeeper.fromAudio', () {
    test('返回 recognizedText 给 UI 展示', () async {
      final engine = _FakeEngine(
        audio: AudioExtractionResult(
          bills: [
            BillInfo(
              amount: -30,
              time: DateTime(2026, 5, 26, 12, 0),
              category: '餐饮',
              type: BillType.expense,
            ),
          ],
          recognizedText: '午餐30块',
        ),
      );
      final bookkeeper = AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: persister,
      );

      // 必须有可用音频文件,fromAudio 内部会调 extractFromAudio
      // (fake engine 直接返回预设结果,无需读文件)
      final tempFile = await File.fromUri(
              Uri.file('${Directory.systemTemp.path}/test_audio.wav'))
          .create();
      final response = await bookkeeper.fromAudio(
        audio: tempFile,
        ledgerId: ledgerId,
        billingTypes: const ['voice'],
      );
      await tempFile.delete();

      expect(response.result.success, isTrue);
      expect(response.recognizedText, '午餐30块');
    });
  });
}
