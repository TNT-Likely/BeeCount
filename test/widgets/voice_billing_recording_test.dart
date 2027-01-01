import 'dart:io';

import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/utils/voice_billing_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final mode in ['auto', 'hold_to_talk']) {
    testWidgets('云端语音记账 $mode 请求单声道 16 kHz WAV', (tester) async {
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
        await AIProviderManager.setSceneSelection(scene,
            providerId: provider.id);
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
      final starts = <Map<Object?, Object?>>[];
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.llfbandit.record/messages'),
        (call) async {
          if (call.method == 'create') {
            final id = call.arguments['recorderId'];
            messenger.setMockMethodCallHandler(
              MethodChannel('com.llfbandit.record/events/$id'),
              (call) async => null,
            );
          } else if (call.method == 'start') {
            starts.add(call.arguments as Map<Object?, Object?>);
          }
          return null;
        },
      );

      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(builder: (context, ref, _) {
            return TextButton(
              onPressed: () =>
                  VoiceBillingHelper.startVoiceBilling(context, ref),
              child: const Text('录音'),
            );
          }),
        ),
      ));
      await tester.tap(find.text('录音'));
      await tester.pumpAndSettle();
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
