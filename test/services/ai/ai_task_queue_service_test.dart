import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/ai/core/ai_extraction_context.dart';
import 'package:beecount/ai/core/ai_extraction_engine.dart';
import 'package:beecount/ai/core/bill_info.dart';
import 'package:beecount/ai/providers/ai_provider_factory.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:beecount/services/ai/ai_bookkeeper.dart';
import 'package:beecount/services/ai/task_center/ai_task_background_bridge.dart';
import 'package:beecount/services/ai/task_center/ai_task_media_store.dart';
import 'package:beecount/services/ai/task_center/ai_task_models.dart';
import 'package:beecount/services/ai/task_center/ai_task_queue_service.dart';
import 'package:beecount/services/billing/bill_creation_service.dart';

class _ProgrammableEngine implements AiExtractionEngine {
  Future<List<BillInfo>> Function(File image)? onImage;
  Future<AudioExtractionResult> Function(File audio)? onAudio;
  String? transcript;
  Future<List<BillInfo>> Function(String text)? onText;

  @override
  Future<List<BillInfo>> extractFromImage(
    File image,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      onImage != null ? await onImage!(image) : const [];

  @override
  Future<AudioExtractionResult> extractFromAudio(
    File audio,
    AiExtractionContext ctx, {
    Future<void> Function(String text)? onTranscribed,
  }) async {
    if (transcript != null) await onTranscribed?.call(transcript!);
    return onAudio != null
        ? await onAudio!(audio)
        : const AudioExtractionResult();
  }

  @override
  Future<List<BillInfo>> extractFromText(
    String text,
    AiExtractionContext ctx, {
    String billGuard = '',
  }) async =>
      onText != null ? await onText!(text) : const [];

  @override
  Future<String?> speechToText(File audio) async => null;
}

class _GatedStageMediaStore extends AiTaskMediaStore {
  _GatedStageMediaStore({required super.supportDirectory});

  final Completer<String> imageStaged = Completer<String>();
  final Completer<void> allowStageReturn = Completer<void>();

  @override
  Future<({String originalPath, String? recognitionPath})> stageImage({
    required String taskId,
    required File originalFile,
    File? recognitionFile,
  }) async {
    final result = await super.stageImage(
      taskId: taskId,
      originalFile: originalFile,
      recognitionFile: recognitionFile,
    );
    if (!imageStaged.isCompleted) {
      imageStaged.complete(taskId);
    }
    await allowStageReturn.future;
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BeeDatabase db;
  late LocalRepository repo;
  late _ProgrammableEngine engine;
  late Directory tempRoot;
  late AiTaskMediaStore mediaStore;
  late AiTaskQueueService service;
  late int ledgerId;
  late DateTime clock;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime(2026, 12, 14, 18, 0);
    tempRoot = await Directory.systemTemp.createTemp('beecount-ai-task-test-');
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    ledgerId = await repo.createLedger(name: '默认账本');
    await repo.createCategory(name: '餐饮', kind: 'expense');
    await repo.createCategory(name: '交通', kind: 'expense');
    await repo.createCategory(name: '其他', kind: 'expense');
    await repo.createAccount(ledgerId: ledgerId, name: '微信零钱');

    engine = _ProgrammableEngine();
    final bookkeeper = AiBookkeeper(
      repository: repo,
      engine: engine,
      persister: BillCreationService(repo),
    );
    mediaStore = AiTaskMediaStore(supportDirectory: () async => tempRoot);
    service = AiTaskQueueService(
      db: db,
      repository: repo,
      bookkeeper: bookkeeper,
      mediaStore: mediaStore,
      backgroundBridge: AiTaskBackgroundBridge(enabled: false),
      l10nResolver: () => AppLocalizationsZh(),
      providerLabelResolver: (_) async => '本机 · Qwen3.5 2B',
      now: () => clock,
    );
  });

  tearDown(() async {
    service.dispose();
    await db.close();
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  Future<File> makeTempFile(String name, String content) async {
    final f = File('${tempRoot.path}/$name');
    await f.writeAsString(content);
    return f;
  }

  test('完整转写立即更新当前语音任务，提取完成前不入账', () async {
    final gate = Completer<AudioExtractionResult>();
    final inferring = Completer<void>();
    engine.transcript = '午饭花了二十八元';
    engine.onAudio = (_) {
      inferring.complete();
      return gate.future;
    };
    final id = await service.enqueueAudio(
      audioFile: await makeTempFile('voice.wav', 'RIFF'),
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['voice', 'ai'],
      reviewBeforeSave: true,
    );
    final done = service.waitForTask(id);
    await inferring.future;
    final running = (await service.getTaskWithDrafts(id))!;
    expect(running.task.status, AiTaskStatus.running);
    expect(running.task.stage, AiTaskStage.inferring);
    expect(running.task.rawText, engine.transcript);
    expect(running.drafts, isEmpty);
    gate.complete(AudioExtractionResult(recognizedText: engine.transcript));
    expect((await done)!.task.rawText, engine.transcript);
  });

  test('默认 auto_book 模式：自动写入正式账本、生成历史并回收暂存图', () async {
    engine.onImage = (_) async => [
          BillInfo(
            amount: -36.80,
            type: BillType.expense,
            category: '餐饮',
            account: '微信零钱',
            time: DateTime(2026, 12, 14, 12, 18),
            note: '松林面馆',
          ),
        ];

    final src = await makeTempFile('receipt.jpg', 'fake-jpg');
    final taskId = await service.enqueueImage(
      originalFile: src,
      sourceType: AiTaskSourceType.image,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['image', 'ai'],
      reviewBeforeSave: false,
      autoAddAttachment: false,
      keepOriginal: false,
    );

    final done = await service.waitForTask(taskId);
    expect(done, isNotNull);
    expect(done!.task.status, AiTaskStatus.autoBooked);
    expect(done.drafts.length, 1);
    expect(done.drafts.first.confirmedTransactionId, isNotNull);

    final txs = await db.select(db.transactions).get();
    expect(txs.length, 1);
    expect(txs.first.amount, closeTo(36.80, 0.001));
    expect(txs.first.note, '松林面馆');

    // 自动入账完成后暂存目录已清理
    final stagedDir = Directory('${tempRoot.path}/ai_tasks/$taskId');
    expect(await stagedDir.exists(), isFalse);
  });

  for (final review in [false, true]) {
    test('关闭记账方式标签后仍保留识别标签和分类，待确认=$review', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('smartBillingAutoTags', false);
      engine.onText = (_) async => [
            const BillInfo(
              amount: -28,
              category: '餐饮',
              type: BillType.expense,
              tags: ['出差'],
            ),
          ];
      final taskId = await service.enqueueText(
        text: '出差午饭28元',
        ledgerId: ledgerId,
        ledgerName: '默认账本',
        billingTypes: const ['ai'],
        reviewBeforeSave: review,
      );
      final draft = (await service.waitForTask(taskId))!.drafts.single;
      final id = review
          ? await service.confirmDraft(draft.id)
          : draft.confirmedTransactionId;
      final tx = await repo.getTransactionById(id!);
      final category = await repo.getCategoryById(tx!.categoryId!);
      expect(category!.name, '餐饮');
      final tags = await repo.getTagsForTransaction(id);
      expect(tags.map((tag) => tag.name), ['出差']);
      expect(await repo.getTagByName('AI记账'), isNull);
    });
  }

  test('确认回执写入失败时回滚流水，重试仅入账一次', () async {
    engine.onText = (_) async => [
          const BillInfo(
            amount: -28,
            category: '餐饮',
            account: '微信零钱',
            type: BillType.expense,
          ),
        ];
    final taskId = await service.enqueueText(
      text: '午饭28元',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    final draft = (await service.waitForTask(taskId))!.drafts.single;
    await db.customStatement('''
      CREATE TRIGGER reject_receipt AFTER UPDATE OF confirmed_transaction_id ON ai_recognition_drafts
      WHEN NEW.confirmed_transaction_id IS NOT NULL BEGIN SELECT RAISE(ABORT,'no receipt'); END
    ''');
    expect(await service.confirmDraft(draft.id), isNull);
    expect((await service.getTaskWithDrafts(taskId))!.pendingDrafts.single.id,
        draft.id);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await repo.getAccountBalance(draft.accountId!), 0);
    await db.customStatement('DROP TRIGGER reject_receipt');
    final id = await service.confirmDraft(draft.id);
    expect(id, isNotNull);
    expect(await service.confirmDraft(draft.id), id);
    // 模拟已写入流水和回执、尚未结束确认时进程被杀。
    await db.customStatement("UPDATE ai_recognition_drafts SET status='confirming'");
    await db.customStatement("UPDATE ai_recognition_tasks SET status='pending_review'");
    await service.recoverInterruptedOnStartup();
    final restored = (await service.getTaskWithDrafts(taskId))!;
    expect(restored.task.status, AiTaskStatus.confirmed);
    expect(restored.drafts.single.confirmedTransactionId, id);
    expect(await service.confirmDraft(draft.id), id);
    expect((await db.select(db.transactions).get()).single.id, id);
    expect(await repo.getAccountBalance(draft.accountId!), -28);
  });

  test('待确认模式：暂不写账本，生成风险标签，并发双击 confirmDraft 仅写入 1 笔', () async {
    // 先插入一笔同日同金额记录以触发疑似重复预警
    await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 38.50,
      happenedAt: DateTime(2026, 12, 14, 12, 15),
      note: '已有打车',
    );

    engine.onAudio = (_) async => AudioExtractionResult(
          recognizedText: '昨晚买了一件神秘冷门物品花了三十八块五',
          bills: [
            BillInfo(
              amount: -38.50,
              type: BillType.expense,
              category: '未知冷门分类',
              account: null,
              time: DateTime(2026, 12, 14, 12, 18),
              note: '神秘冷门物品',
            ),
          ],
        );

    final wav = await makeTempFile('voice.wav', 'RIFF');
    final taskId = await service.enqueueAudio(
      audioFile: wav,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['voice', 'ai'],
      reviewBeforeSave: true,
    );

    final pending = await service.waitForTask(taskId);
    expect(pending, isNotNull);
    expect(pending!.task.status, AiTaskStatus.pendingReview);
    expect(pending.task.rawText, '昨晚买了一件神秘冷门物品花了三十八块五');
    expect(pending.pendingDrafts.length, 1);

    final draft = pending.pendingDrafts.first;
    expect(draft.warnings, contains(AiDraftWarning.fallbackCategory));
    expect(draft.warnings, contains(AiDraftWarning.missingAccount));
    expect(draft.warnings, contains(AiDraftWarning.possibleDuplicate));

    // 确认前交易表仍只有先前那 1 笔
    expect((await db.select(db.transactions).get()).length, 1);

    // 并发双击 confirmDraft：原子 CAS 保证只多写 1 笔
    final results = await Future.wait([
      service.confirmDraft(draft.id),
      service.confirmDraft(draft.id),
    ]);
    expect(results.whereType<int>().toSet().length, 1);
    expect((await db.select(db.transactions).get()).length, 2);

    final after = await service.getTaskWithDrafts(taskId);
    expect(after!.task.status, AiTaskStatus.confirmed);
  });

  test('多笔待确认：部分确认 + 外部完整记账页保存回调 + 暂存目录回收', () async {
    engine.onImage = (_) async => [
          BillInfo(
            amount: -19.90,
            type: BillType.expense,
            category: '餐饮',
            account: '微信零钱',
            time: DateTime(2026, 12, 14, 9, 40),
            note: '瑞幸咖啡',
          ),
          BillInfo(
            amount: -4.99,
            type: BillType.expense,
            category: '餐饮',
            currency: 'USD',
            time: DateTime(2026, 12, 14, 9, 42),
            note: '外币订阅',
          ),
        ];

    final src = await makeTempFile('multi.jpg', 'img');
    final taskId = await service.enqueueImage(
      originalFile: src,
      sourceType: AiTaskSourceType.screenshot,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['image', 'ai'],
      reviewBeforeSave: true,
      autoAddAttachment: false,
      keepOriginal: false,
    );

    final pending = await service.waitForTask(taskId);
    expect(pending!.pendingDrafts.length, 2);
    expect(pending.pendingDrafts[1].warnings,
        contains(AiDraftWarning.missingRate));

    // 只确认第 1 笔，第 2 笔保持 pending，媒体仍受保护
    final firstId = pending.pendingDrafts[0].id;
    final secondId = pending.pendingDrafts[1].id;
    final res = await service.confirmTask(taskId, onlyDraftIds: {firstId});
    expect(res.confirmed, 1);
    expect((await service.protectedMediaTaskIds()), contains(taskId));

    // 模拟通过完整记账页保存第 2 笔
    final txId = await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 4.99,
      happenedAt: DateTime(2026, 12, 14, 9, 42),
      note: '外币订阅（已改）',
    );
    await service.markDraftConfirmedExternally(
      taskId: taskId,
      draftId: secondId,
      transactionId: txId,
      categoryName: '餐饮',
      note: '外币订阅（已改）',
    );

    final finished = await service.getTaskWithDrafts(taskId);
    expect(finished!.task.status, AiTaskStatus.confirmed);
    expect((await service.protectedMediaTaskIds()), isNot(contains(taskId)));
    expect(await Directory('${tempRoot.path}/ai_tasks/$taskId').exists(),
        isFalse);
  });

  test('串行执行守卫：同时入队 2 项任务绝不并发推理', () async {
    var active = 0;
    var maxActive = 0;
    engine.onText = (text) async {
      active++;
      if (active > maxActive) maxActive = active;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      active--;
      return [
        BillInfo(
          amount: -12,
          type: BillType.expense,
          category: '餐饮',
          time: clock,
          note: text,
        ),
      ];
    };

    final id1 = await service.enqueueText(
      text: '早餐12',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    final id2 = await service.enqueueText(
      text: '午饭12',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );

    await Future.wait([service.waitForTask(id1), service.waitForTask(id2)]);
    expect(maxActive, 1);
  });

  test('失败重试 + 冷启动恢复中断 running 任务 + 7 天过期清理', () async {
    var attempts = 0;
    engine.onImage = (_) async {
      attempts++;
      if (attempts == 1) throw Exception('超时');
      return [
        BillInfo(
          amount: -20,
          type: BillType.expense,
          category: '餐饮',
          time: clock,
          note: '重试成功',
        ),
      ];
    };

    final img = await makeTempFile('retry.jpg', 'img');
    final taskId = await service.enqueueImage(
      originalFile: img,
      sourceType: AiTaskSourceType.camera,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['camera', 'ai'],
      reviewBeforeSave: true,
      autoAddAttachment: false,
      keepOriginal: false,
    );

    final failed = await service.waitForTask(taskId);
    expect(failed!.task.status, AiTaskStatus.failed);
    expect(failed.task.errorMessage, contains('超时'));

    // 重试后成功
    final retried = await service.retryTask(taskId);
    expect(retried, isTrue);
    final ok = await service.waitForTask(taskId);
    expect(ok!.task.status, AiTaskStatus.pendingReview);

    // 模拟冷启动发现 1 条中断的 running 任务和 1 条 10 天前已完成任务
    final staleRunningId = 'stale-running';
    final expiredDoneId = 'expired-done';
    await db.into(db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: staleRunningId,
            sourceType: AiTaskSourceType.shortcutText,
            status: AiTaskStatus.running,
            landingMode: AiTaskLandingMode.review,
            targetLedgerId: ledgerId,
            rawText: const Value('中断后自动续跑 15 元'),
          ),
        );
    await db.into(db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: expiredDoneId,
            sourceType: AiTaskSourceType.shortcutText,
            status: AiTaskStatus.confirmed,
            landingMode: AiTaskLandingMode.review,
            targetLedgerId: ledgerId,
            updatedAt: Value(clock.subtract(const Duration(days: 10))),
          ),
        );

    engine.onText = (_) async => [
          BillInfo(
            amount: -15,
            type: BillType.expense,
            category: '餐饮',
            time: clock,
            note: '续跑成功',
          ),
        ];

    await service.recoverInterruptedOnStartup();
    final recovered = await service.waitForTask(staleRunningId);
    expect(recovered!.task.status, AiTaskStatus.pendingReview);
    expect(await service.getTaskWithDrafts(expiredDoneId), isNull);
  });

  test('前台 waiter 解绑（转入后台）后，完成时正常推送前台 Toast 事件', () async {
    final gate = Completer<void>();
    engine.onText = (_) async {
      await gate.future;
      return [
        BillInfo(
          amount: -25,
          type: BillType.expense,
          category: '餐饮',
          time: clock,
          note: '咖啡',
        ),
      ];
    };

    final toastReceived = Completer<AiTaskToastEvent>();
    final events = <AiTaskToastEvent>[];
    final sub = service.toastEvents.listen((event) {
      events.add(event);
      if (!toastReceived.isCompleted) toastReceived.complete(event);
    });
    addTearDown(sub.cancel);

    final id = await service.enqueueText(
      text: '咖啡25',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
    );
    final waiterFuture = service.waitForTask(id);
    // 模拟用户点「转入后台」
    service.detachWaiter(id);
    expect(await waiterFuture, isNull);

    gate.complete();
    final event =
        await toastReceived.future.timeout(const Duration(seconds: 5));

    expect(events.length, 1);
    expect(event.taskId, id);
    expect(event.status, AiTaskStatus.pendingReview);
    expect(event.savedOrPendingCount, 1);
  });

  test('语音转写成功后若文本提取抛出异常，标记为 failed 且保留原文与错误原因', () async {
    engine.onAudio = (_) async => throw AudioExtractionException(
          AIException('未配置文本对话服务商'),
          recognizedText: '中午吃饭花了10块钱。',
        );

    final wav = await makeTempFile('voice_fail.wav', 'RIFF');
    final taskId = await service.enqueueAudio(
      audioFile: wav,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['voice', 'ai'],
      reviewBeforeSave: false,
    );

    final done = await service.waitForTask(taskId);
    expect(done, isNotNull);
    expect(done!.task.status, AiTaskStatus.failed);
    expect(done.task.rawText, '中午吃饭花了10块钱。');
    expect(done.task.errorMessage, '未配置文本对话服务商');
  });

  test('语音任务在语音与文本服务商不同时合并展示双阶段 providerLabel', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('ai_speech_on_device_v1', true);
    await prefs.setBool('ai_text_on_device_v1', true);
    await prefs.setString('ai_text_on_device_model_v1', 'MiniCPM-V 4.7 1B');
    final dualService = AiTaskQueueService(
      db: db,
      repository: repo,
      bookkeeper: AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: BillCreationService(repo),
      ),
      mediaStore: mediaStore,
      backgroundBridge: AiTaskBackgroundBridge(enabled: false),
      l10nResolver: () => AppLocalizationsZh(),
      now: () => clock,
    );
    addTearDown(dualService.dispose);

    engine.onAudio = (_) async => AudioExtractionResult(
          recognizedText: '中午吃饭花了10块钱。',
          bills: [
            BillInfo(
              amount: -10,
              type: BillType.expense,
              category: '餐饮',
              time: clock,
              note: '午饭',
            ),
          ],
        );

    final wav = await makeTempFile('voice_dual.wav', 'RIFF');
    final taskId = await dualService.enqueueAudio(
      audioFile: wav,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['voice', 'ai'],
      reviewBeforeSave: true,
    );

    final done = await dualService.waitForTask(taskId);
    expect(done, isNotNull);
    expect(done!.task.providerLabel, '本机 · SenseVoice Small + MiniCPM-V 4.7 1B');
  });

  test('waitForTask(suppressForegroundToast: false) 保留前台 Toast 事件供分享/自动渠道使用',
      () async {
    engine.onText = (_) async => [
          BillInfo(
            amount: -18,
            type: BillType.expense,
            category: '餐饮',
            time: clock,
            note: '拉面',
          ),
        ];

    final toastReceived = Completer<AiTaskToastEvent>();
    final sub = service.toastEvents.listen((e) {
      if (!toastReceived.isCompleted) toastReceived.complete(e);
    });
    addTearDown(sub.cancel);

    final taskId = await service.enqueueText(
      text: '拉面18元',
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['ai'],
      reviewBeforeSave: true,
      sourceType: AiTaskSourceType.shortcutText,
    );
    final done = await service.waitForTask(
      taskId,
      suppressForegroundToast: false,
    );
    expect(done?.task.status, AiTaskStatus.pendingReview);
    final event =
        await toastReceived.future.timeout(const Duration(seconds: 5));
    expect(event.taskId, taskId);
    expect(event.status, AiTaskStatus.pendingReview);
  });

  test('冷启动并发竞态：enqueueImage 落盘未入库时 recoverInterruptedOnStartup 不误删暂存图',
      () async {
    final gatedStore = _GatedStageMediaStore(
      supportDirectory: () async => tempRoot,
    );
    final racedService = AiTaskQueueService(
      db: db,
      repository: repo,
      bookkeeper: AiBookkeeper(
        repository: repo,
        engine: engine,
        persister: BillCreationService(repo),
      ),
      mediaStore: gatedStore,
      backgroundBridge: AiTaskBackgroundBridge(enabled: false),
      l10nResolver: () => AppLocalizationsZh(),
      providerLabelResolver: (_) async => '本机 · Qwen3.5 2B',
      now: () => clock,
    );
    addTearDown(racedService.dispose);

    engine.onImage = (_) async => [
          BillInfo(
            amount: -4.00,
            type: BillType.expense,
            category: '餐饮',
            account: '微信零钱',
            time: clock,
            note: '冷启动自动截图',
          ),
        ];

    // 预先制造一个真正的孤儿目录，验证正常孤儿清理仍然生效
    final orphanDir = Directory('${tempRoot.path}/ai_tasks/real-orphan');
    await orphanDir.create(recursive: true);
    await File('${orphanDir.path}/stale.jpg').writeAsString('old');

    final orig = await makeTempFile('shortcut_orig.jpg', 'orig-bytes');
    final rec = await makeTempFile('shortcut_rec.jpg', 'rec-bytes');

    final enqueueFuture = racedService.enqueueImage(
      originalFile: orig,
      recognitionFile: rec,
      sourceType: AiTaskSourceType.screenshot,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['image', 'ai'],
      reviewBeforeSave: false,
      autoAddAttachment: false,
      keepOriginal: false,
    );

    // 等待截图文件已落盘但尚未写入 SQLite 时，并发触发冷启动恢复与孤儿清理
    final stagingTaskId = await gatedStore.imageStaged.future;
    await racedService.recoverInterruptedOnStartup();

    expect(await orphanDir.exists(), isFalse);
    expect(
      await Directory('${tempRoot.path}/ai_tasks/$stagingTaskId').exists(),
      isTrue,
    );

    // 放行入库与执行，任务应正常自动入账而非报“原始图片或录音文件已不存在”
    gatedStore.allowStageReturn.complete();
    final taskId = await enqueueFuture;
    final done = await racedService.waitForTask(taskId);
    expect(done, isNotNull);
    expect(done!.task.status, AiTaskStatus.autoBooked);
    expect(done.task.errorMessage, isNull);

    final txs = await db.select(db.transactions).get();
    expect(txs.length, 1);
    expect(txs.first.note, '冷启动自动截图');
  });

  test('cleanupOrphanDirs 在列完目录后再解析受保护集合，避免快照过期误删新目录', () async {
    final orphanDir = Directory('${tempRoot.path}/ai_tasks/orphan-1');
    final freshDir = Directory('${tempRoot.path}/ai_tasks/fresh-1');
    final lateDir = Directory('${tempRoot.path}/ai_tasks/created-during-resolve');
    await orphanDir.create(recursive: true);
    await freshDir.create(recursive: true);

    await mediaStore.cleanupOrphanDirs(
      const <String>{},
      resolveProtectedTaskIds: () async {
        // 模拟枚举完成后并发新建的目录（即便不在返回集合里，也不应被本次清理误删）
        await lateDir.create(recursive: true);
        return {'fresh-1'};
      },
    );

    expect(await orphanDir.exists(), isFalse);
    expect(await freshDir.exists(), isTrue);
    expect(await lateDir.exists(), isTrue);
  });

  test('冷启动恢复不重置当前进程已启动并正在执行的 running 任务', () async {
    final inferStarted = Completer<void>();
    final allowInferFinish = Completer<void>();
    engine.onImage = (_) async {
      if (!inferStarted.isCompleted) inferStarted.complete();
      await allowInferFinish.future;
      return [
        BillInfo(
          amount: -15.00,
          type: BillType.expense,
          category: '餐饮',
          account: '微信零钱',
          time: clock,
          note: '冷启动进行中任务',
        ),
      ];
    };
    engine.onText = (_) async => [
          BillInfo(
            amount: -9.00,
            type: BillType.expense,
            category: '餐饮',
            time: clock,
            note: '上次残留中断任务',
          ),
        ];

    // 插入一条上次进程残留的 running 任务
    const staleRunningId = 'prev-crashed-running';
    await db.into(db.aiRecognitionTasks).insert(
          AiRecognitionTasksCompanion.insert(
            id: staleRunningId,
            sourceType: AiTaskSourceType.shortcutText,
            status: AiTaskStatus.running,
            landingMode: AiTaskLandingMode.review,
            targetLedgerId: ledgerId,
            rawText: const Value('奶茶9元'),
          ),
        );

    final img = await makeTempFile('cold_running.jpg', 'img-bytes');
    final liveTaskId = await service.enqueueImage(
      originalFile: img,
      sourceType: AiTaskSourceType.screenshot,
      ledgerId: ledgerId,
      ledgerName: '默认账本',
      billingTypes: const ['image', 'ai'],
      reviewBeforeSave: false,
      autoAddAttachment: false,
      keepOriginal: false,
    );

    await inferStarted.future;
    await service.recoverInterruptedOnStartup();

    final liveMid = await service.getTaskWithDrafts(liveTaskId);
    expect(liveMid!.task.status, AiTaskStatus.running);
    expect(liveMid.task.retryCount, 0);

    final staleMid = await service.getTaskWithDrafts(staleRunningId);
    expect(staleMid!.task.status, AiTaskStatus.queued);
    expect(staleMid.task.retryCount, 1);

    allowInferFinish.complete();
    final liveDone = await service.waitForTask(liveTaskId);
    final staleDone = await service.waitForTask(staleRunningId);
    expect(liveDone!.task.status, AiTaskStatus.autoBooked);
    expect(liveDone.task.retryCount, 0);
    expect(staleDone!.task.status, AiTaskStatus.pendingReview);
  });
}
