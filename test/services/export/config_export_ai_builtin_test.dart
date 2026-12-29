import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_provider_config.dart';
import 'package:beecount/ai/providers/ai_provider_manager.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AIProviderManager.onConfigChanged = null;
    SharedPreferences.setMockInitialValues({});
  });

  test(
      'importing built-in zhipu_glm with explicit savedModels does not resurrect deleted vision/audio models',
      () async {
    // Configure built-in zhipu_glm keeping ONLY glm-4.5-flash (deleted glm-4v-flash & glm-4-voice).
    final initial = await AIProviderManager.getProvider('zhipu_glm');
    expect(initial, isNotNull);
    await AIProviderManager.updateProvider(
      initial!.copyWith(
        apiKey: 'sk-synthetic-zhipu',
        textModel: 'glm-4.5-flash',
        visionModel: '',
        audioModel: '',
        savedModels: const [
          AIModelEntry(
            id: 'glm-4.5-flash',
            displayName: 'GLM-4.5-Flash',
            capabilities: {
              AIModelCapability.text,
              AIModelCapability.chatTools,
              AIModelCapability.thinking,
            },
            thinkingControl: AIModelThinkingControl.toggle,
          ),
        ],
      ),
    );

    final exportedYaml = await ConfigExportService.exportToYaml(
      options: const ExportOptions(
        ledgers: false,
        categories: false,
        accounts: false,
        tags: false,
        recurringTransactions: false,
        budgets: false,
        appSettings: false,
        ai: true,
      ),
    );

    // Import onto a fresh device whose default zhipu_glm still has glm-4v-flash & glm-4-voice.
    SharedPreferences.setMockInitialValues({});
    await AiPrivacyConsentStore.accept();
    await ConfigExportService.importFromYaml(
      exportedYaml,
      options: const ExportOptions(
        ledgers: false,
        categories: false,
        accounts: false,
        tags: false,
        recurringTransactions: false,
        budgets: false,
        appSettings: false,
        ai: true,
      ),
    );

    final restored = await AIProviderManager.getProvider('zhipu_glm');
    expect(restored, isNotNull);
    expect(restored!.apiKey, 'sk-synthetic-zhipu');
    expect(restored.textModel, 'glm-4.5-flash');
    expect(restored.visionModel, '');
    expect(restored.audioModel, '');
    expect(restored.supportsVision, isFalse);
    expect(restored.supportsSpeech, isFalse);
    expect(
      restored.effectiveModels.map((m) => m.id).toList(),
      ['glm-4.5-flash'],
    );
  });
}
