import 'dart:convert';
import 'dart:io';

import 'package:beecount/ai/providers/ai_provider_templates.dart';
import 'package:beecount/l10n/app_localizations_en.dart';
import 'package:beecount/l10n/app_localizations_zh.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final excludedBrandRegex = RegExp(
    r'open[\s_.\-]*ai|chat[\s_\-]?gpt|\bgpt-\d|whisper-1|openrouter|\bgemini\b',
    caseSensitive: false,
  );

  const auditedArbFiles = <String>[
    'lib/l10n/app_zh.arb',
    'lib/l10n/app_zh_TW.arb',
    'lib/l10n/app_en.arb',
  ];

  void collectStrings(Object? value, String path, List<String> violations) {
    if (value is String) {
      if (excludedBrandRegex.hasMatch(value)) {
        violations.add('$path => "$value"');
      }
    } else if (value is Map) {
      for (final entry in value.entries) {
        collectStrings(entry.value, '$path.${entry.key}', violations);
      }
    } else if (value is List) {
      for (var i = 0; i < value.length; i++) {
        collectStrings(value[i], '$path[$i]', violations);
      }
    }
  }

  group('Domestic AI brand compliance & localization audit', () {
    test(
      'ARB files (zh, zh_TW, en) contain zero excluded brand or model strings',
      () {
        final violations = <String>[];

        for (final relativePath in auditedArbFiles) {
          final file = File(relativePath);
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Expected ARB file at $relativePath',
          );
          final decoded =
              jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

          for (final entry in decoded.entries) {
            if (entry.key == '@@locale') continue;
            collectStrings(
              entry.value,
              '$relativePath:${entry.key}',
              violations,
            );
          }
        }

        expect(
          violations,
          isEmpty,
          reason:
              'Found excluded brand/model strings in ARB files:\n${violations.join('\n')}',
        );
      },
    );

    test(
      'AIProviderTemplates presets and custom template contain zero excluded brand tokens',
      () {
        expect(AIProviderTemplates.presets.length, 9);
        expect(AIProviderTemplates.custom.isCustom, isTrue);

        final violations = <String>[];
        final allTemplates = <AIProviderTemplate>[
          ...AIProviderTemplates.presets,
          AIProviderTemplates.custom,
        ];

        for (final template in allTemplates) {
          final fields = <String, String>{
            'id': template.id,
            'name': template.name,
            'subtitle': template.subtitle,
            'glyph': template.glyph,
            'baseUrl': template.baseUrl,
            'defaultTextModel': template.defaultTextModel,
            'defaultVisionModel': template.defaultVisionModel,
            'defaultAudioModel': template.defaultAudioModel,
          };

          for (final entry in fields.entries) {
            if (excludedBrandRegex.hasMatch(entry.value)) {
              violations.add(
                'template(${template.id}).${entry.key} => "${entry.value}"',
              );
            }
          }

          for (var i = 0; i < template.searchKeywords.length; i++) {
            final kw = template.searchKeywords[i];
            if (excludedBrandRegex.hasMatch(kw)) {
              violations.add(
                'template(${template.id}).searchKeywords[$i] => "$kw"',
              );
            }
          }

          for (final model in template.suggestedModels) {
            if (excludedBrandRegex.hasMatch(model.id)) {
              violations.add(
                'template(${template.id}).suggestedModels.id => "${model.id}"',
              );
            }
            if (excludedBrandRegex.hasMatch(model.displayName)) {
              violations.add(
                'template(${template.id}).suggestedModels.displayName => "${model.displayName}"',
              );
            }
          }
        }

        expect(
          violations,
          isEmpty,
          reason:
              'Found excluded brand/model strings in AIProviderTemplates:\n${violations.join('\n')}',
        );
      },
    );

    test(
      'app_en.arb, app_zh.arb, and app_zh_TW.arb maintain full key parity',
      () {
        final keySets = <String, Set<String>>{};
        for (final relativePath in auditedArbFiles) {
          final decoded = jsonDecode(File(relativePath).readAsStringSync())
              as Map<String, dynamic>;
          keySets[relativePath] = decoded.keys
              .where((k) => !k.startsWith('@'))
              .toSet();
        }

        final enKeys = keySets['lib/l10n/app_en.arb']!;
        final zhKeys = keySets['lib/l10n/app_zh.arb']!;
        final twKeys = keySets['lib/l10n/app_zh_TW.arb']!;

        expect(enKeys.difference(zhKeys), isEmpty);
        expect(zhKeys.difference(enKeys), isEmpty);
        expect(enKeys.difference(twKeys), isEmpty);
        expect(twKeys.difference(enKeys), isEmpty);
      },
    );

    test(
      'generated domestic AI localization strings format cleanly across zh, zh_TW, and en',
      () {
        final zh = AppLocalizationsZh();
        final tw = AppLocalizationsZhTw();
        final en = AppLocalizationsEn();

        // Neutral model input hints & helper strings.
        expect(zh.aiProviderTextModelHint, '输入文本模型 ID');
        expect(zh.aiProviderVisionModelHint, '输入图片模型 ID');
        expect(zh.aiProviderSpeechModelHint, '输入语音模型 ID');
        expect(tw.aiProviderTextModelHint, '輸入文字模型 ID');
        expect(tw.aiProviderVisionModelHint, '輸入圖片模型 ID');
        expect(tw.aiProviderSpeechModelHint, '輸入語音模型 ID');
        expect(en.aiProviderTextModelHint, 'Enter text model ID');
        expect(en.aiProviderVisionModelHint, 'Enter image model ID');
        expect(en.aiProviderSpeechModelHint, 'Enter speech model ID');

        // Spot-check parameterized formatters across all 3 locales.
        for (final l in [zh, tw, en]) {
          final samples = <String>[
            l.aiSceneSectionTitle,
            l.aiSpeechPipelineMixedNote('本机', 'DeepSeek'),
            l.aiSettingsTaskCenterActiveCount(2),
            l.aiSettingsProviderConfiguredCount(3),
            l.aiSceneModelSelectedToast(l.aiSceneChat, 'DeepSeek Chat'),
            l.aiSceneConsentTitle('DeepSeek', l.aiSceneChat),
            l.aiProviderConfiguredSection(2),
            l.aiProviderModelsCount(4),
            l.aiProviderPresetSection(9),
            l.aiProviderSavedSummary(3),
            l.aiProviderDeleteConfirmTitle('DeepSeek'),
            l.aiModelDiscoverySelectedCount(2),
            l.aiModelDiscoveryLastUpdated('10:24'),
            l.aiModelDiscoveryDoneCount(2),
            l.aiModelDiagLatency('0.8'),
            l.aiGenTimeoutSeconds(60),
            l.aiChatRunPrivacySummary('日常账本'),
            l.aiCustomBaseUrlHelper,
            l.aiCloudApiKeyHelper,
          ];

          for (final sample in samples) {
            expect(sample.trim(), isNotEmpty);
            expect(
              excludedBrandRegex.hasMatch(sample),
              isFalse,
              reason: 'Unexpected excluded brand token in "$sample"',
            );
          }
        }
      },
    );
  });
}
