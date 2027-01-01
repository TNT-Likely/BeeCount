import 'dart:async';
import 'dart:io';

import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/data/db.dart' show AiRecognitionTask, Ledger;
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/providers/database_providers.dart'
    show currentLedgerProvider;
import 'package:beecount/services/ai/task_center/ai_task_models.dart';
import 'package:beecount/services/ai/task_center/ai_task_providers.dart';
import 'package:beecount/services/ai/task_center/ai_task_queue_service.dart';
import 'package:beecount/services/ai/voice_transcript_preview.dart';
import 'package:beecount/utils/voice_billing_helper.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Queue extends Fake implements AiTaskQueueService {
  final files = <File>[];

  @override
  Future<String> enqueueAudio({
    required File audioFile,
    required int ledgerId,
    required String ledgerName,
    required List<String> billingTypes,
    required bool reviewBeforeSave,
  }) async {
    files.add(audioFile);
    return 'voice-task';
  }

  @override
  Future<AiTaskWithDrafts?> waitForTask(String taskId,
          {bool suppressForegroundToast = true}) =>
      Completer<AiTaskWithDrafts?>().future;
}

void main() {
  late List<Map<Object?, Object?>> starts;
  late _Queue queue;
  late int cancels;
  late double volume;
  late StreamController<List<AiTaskWithDrafts>> tasks;
  Completer<void>? startGate;
  late List<CancelToken> requests;
  late VoicePreviewTranscriber preview;
  setUp(() {
    starts = [];
    cancels = 0;
    volume = -15;
    tasks = StreamController<List<AiTaskWithDrafts>>.broadcast();
    addTearDown(tasks.close);
    startGate = null;
    queue = _Queue();
    requests = [];
    preview = (file, config, token) async {
      requests.add(token);
      return requests.length == 1 ? '午饭吃了碗牛肉面，二十八块' : '又买了一杯咖啡，十五块';
    };
  });

  Future<void> advance(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump();
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  }

  Future<void> open(WidgetTester tester, String mode) async {
    SharedPreferences.setMockInitialValues({
      AIConstants.keyAiBillExtractionEnabled: true,
      AIConstants.keyVoiceTriggerMode: mode,
    });
    final provider = AIServiceProviderConfig(
      id: 'custom_asr',
      name: 'ASR',
      baseUrl: 'https://asr.invalid',
      apiKey: 'test',
      textModel: 'glm-4-flash',
      audioModel: 'glm-asr-2512',
      createdAt: DateTime.utc(2026),
    );
    await AIProviderManager.addProviderWithConfig(provider);
    for (final scene in [AICapabilityType.speech, AICapabilityType.text]) {
      await AIProviderManager.setSceneSelection(scene, providerId: provider.id);
    }

    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/permissions/methods'),
      (call) async => 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => Directory.systemTemp.path,
    );

    messenger.setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.record/messages'),
      (call) async {
        if (call.method == 'getAmplitude') {
          return {'current': volume, 'max': -10.0};
        }
        if (call.method == 'create') {
          final id = call.arguments['recorderId'];
          messenger.setMockMethodCallHandler(
            MethodChannel('com.llfbandit.record/events/$id'),
            (call) async => null,
          );
        } else if (call.method == 'start') {
          starts.add(call.arguments as Map<Object?, Object?>);
          await startGate?.future;
        } else if (call.method == 'cancel') {
          cancels++;
        }
        return null;
      },
    );

    await tester.pumpWidget(ProviderScope(
      overrides: [
        voicePreviewTranscriberProvider.overrideWithValue(preview),
        aiTaskQueueServiceProvider.overrideWithValue(queue),
        aiTasksStreamProvider.overrideWith((ref) => tasks.stream),
        currentLedgerProvider.overrideWith((ref) => Stream.value(Ledger(
              id: 1,
              name: '体验账本',
              currency: 'CNY',
              type: 'personal',
              createdAt: DateTime.utc(2026),
              myRole: 'owner',
              memberCount: 1,
              isShared: false,
              monthStartDay: 1,
            ))),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(builder: (context, ref, _) {
          return TextButton(
            onPressed: () => VoiceBillingHelper.startVoiceBilling(context, ref),
            child: const Text('录音'),
          );
        }),
      ),
    ));
    await tester.tap(find.text('录音'));
    // 等弹窗入场，勿让循环的波形动画提前消耗测试中的录音时长。
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final mode in ['auto', 'hold_to_talk']) {
    testWidgets('录音中更新两次预览，操作区固定，取消不入账 $mode', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 480);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await open(tester, mode);
      final hold = mode == 'hold_to_talk';
      final button = hold ? find.byIcon(Icons.mic) : find.text('完成');
      final before = tester.getCenter(button);
      final gesture = hold ? await tester.startGesture(before) : null;
      await tester.pump();
      await advance(tester, 1);
      expect(requests, isEmpty);
      await advance(tester, 1);
      expect(find.text('午饭吃了碗牛肉面，二十八块'), findsOneWidget);
      expect(tester.getCenter(button).dy, closeTo(before.dy, 1));
      await advance(tester, 6);
      expect(requests, hasLength(2));
      expect(find.text('又买了一杯咖啡，十五块'), findsOneWidget);
      expect(find.text('午饭吃了碗牛肉面，二十八块'), findsNothing);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      await gesture?.up();
      await advance(tester, 6);
      expect(requests, hasLength(2));
      expect(queue.files, isEmpty);
      await close(tester);
    });
  }

  for (final ms in [2948, 3848]) {
    testWidgets('轻声短句 ${ms}ms，网络耗时 900ms，松手前已见预览', (tester) async {
      volume = -32;
      preview = (file, config, token) async {
        requests.add(token);
        await Future<void>.delayed(const Duration(milliseconds: 900));
        return '午饭二十八';
      };
      await open(tester, 'hold_to_talk');
      final gesture =
          await tester.startGesture(tester.getCenter(find.byIcon(Icons.mic)));
      await tester.pump();
      await advance(tester, 1);
      expect(requests, isEmpty);
      await tester.pump(Duration(milliseconds: ms - 1000));
      await tester.pump();
      expect(requests, hasLength(1));
      expect(find.text('午饭二十八'), findsOneWidget);
      await gesture.cancel();
      await close(tester);
    });
  }

  testWidgets('按住但保持安静时不上传预览', (tester) async {
    volume = -60;
    await open(tester, 'hold_to_talk');
    final gesture =
        await tester.startGesture(tester.getCenter(find.byIcon(Icons.mic)));
    await advance(tester, 8);
    expect(requests, isEmpty);
    await gesture.cancel();
    await close(tester);
  });

  testWidgets('没等到预览就结束，进度卡在提取账单前展示当前任务的完整转写', (tester) async {
    AiTaskWithDrafts item(String id, String text, String stage) =>
        AiTaskWithDrafts(
          task: AiRecognitionTask(
            id: id,
            sourceType: AiTaskSourceType.voice,
            status: AiTaskStatus.running,
            stage: stage,
            rawText: text,
            landingMode: AiTaskLandingMode.review,
            targetLedgerId: 1,
            targetLedgerName: '体验账本',
            autoAddAttachment: false,
            keepOriginal: false,
            billingTypesJson: '[]',
            retryCount: 0,
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
          drafts: const [],
        );
    await open(tester, 'auto');
    await advance(tester, 1);
    await tester.tap(find.text('完成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(requests, isEmpty);
    expect(find.text('正在将语音转为文字…'), findsOneWidget);
    tasks.add([
      item('other', '其他录音', AiTaskStage.inferring),
      item('voice-task', '旧转写', AiTaskStage.transcribing)
    ]);
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('其他录音'), findsNothing);
    expect(find.textContaining('旧转写'), findsNothing);
    tasks.add([item('voice-task', '午饭二十八块', AiTaskStage.inferring)]);
    await tester.pump();
    await tester.pump();
    expect(find.text('语音原文：午饭二十八块'), findsOneWidget);
    expect(find.text('正在将语音转为文字…'), findsNothing);
    expect(queue.files.single.path, starts.single['path']);
    await close(tester);
  });

  testWidgets('按住误触不产生预览请求', (tester) async {
    await open(tester, 'hold_to_talk');
    await tester.tap(find.byIcon(Icons.mic));
    await advance(tester, 5);
    expect(requests, isEmpty);
    expect(queue.files, isEmpty);
    await close(tester);
  });

  testWidgets('短句点完成不发预览，仍提交整段录音', (tester) async {
    await open(tester, 'auto');
    await advance(tester, 1);
    await tester.tap(find.text('完成'));
    await advance(tester, 4);
    expect(requests, isEmpty);
    expect(queue.files.single.path, starts.single['path']);
    await close(tester);
  });

  testWidgets('按住时被系统中断会丢弃录音，重试松手后进度卡只处理完整录音', (tester) async {
    await open(tester, 'hold_to_talk');
    final button = find.byIcon(Icons.mic);
    for (final cancel in [true, false]) {
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      // 最短按住时长按真实时间计算。
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 550)));
      await advance(tester, 4);
      expect(find.text('云端转写预览'), findsOneWidget);
      if (cancel) {
        await gesture.cancel();
      } else {
        await gesture.up();
      }
      await advance(tester, 5);
      expect(find.text('云端转写预览'), findsNothing);
      expect(find.text('又买了一杯咖啡，十五块'), findsNothing);
      expect(cancels, 1);
      expect(requests, hasLength(cancel ? 1 : 2));
      if (cancel) {
        expect(queue.files, isEmpty);
        expect(find.text('按住说话'), findsOneWidget);
      } else {
        expect(queue.files.single.path, starts.last['path']);
      }
    }
    await close(tester);
  });

  testWidgets('录音器启动期间关闭不再启动预览', (tester) async {
    startGate = Completer<void>();
    await open(tester, 'auto');
    expect(starts, hasLength(1));
    await tester.tap(find.text('取消'));
    startGate!.complete();
    await advance(tester, 6);
    expect(cancels, 1);
    expect(requests, isEmpty);
    expect(queue.files, isEmpty);
    await close(tester);
  });

  testWidgets('预览失败不打断录音，点击完成仍只送原始 WAV', (tester) async {
    preview = (file, config, token) async {
      requests.add(token);
      throw const SocketException('offline');
    };
    await open(tester, 'auto');
    await advance(tester, 4);
    expect(requests, hasLength(1));
    expect(find.text('正在录音...'), findsOneWidget);
    expect(queue.files, isEmpty);
    await tester.tap(find.text('完成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(queue.files.single.path, starts.single['path']);
    expect(find.text('云端转写预览'), findsNothing);
    await close(tester);
  });

  testWidgets('停止后丢弃迟到的预览，识别中不显示片段', (tester) async {
    final result = Completer<String>();
    preview = (file, config, token) {
      requests.add(token);
      return result.future;
    };
    await open(tester, 'auto');
    await advance(tester, 4);
    await tester.tap(find.text('完成'));
    await tester.pump();
    expect(requests.single.isCancelled, isTrue);
    result.complete('不应显示的预览');
    await advance(tester, 6);
    expect(find.text('不应显示的预览'), findsNothing);
    expect(queue.files.single.path, starts.single['path']);
    expect(requests, hasLength(1));
    await close(tester);
  });

  for (final mode in ['auto', 'hold_to_talk']) {
    testWidgets('云端语音记账 $mode 请求单声道 16 kHz WAV', (tester) async {
      await open(tester, mode);
      if (mode == 'hold_to_talk') {
        expect(starts, isEmpty);
        await tester.tap(find.byIcon(Icons.mic));
        await tester.pump();
      }
      await tester.pumpWidget(const SizedBox.shrink());
      // 让录音计时器和日志的延迟保存走完。
      await tester.pump(const Duration(seconds: 2));

      final record = starts.single;
      expect(record['path'], endsWith('.wav'));
      expect(record['encoder'], 'wav');
      expect(record['numChannels'], 1);
      expect(record['sampleRate'], 16000);
    });
  }
}
