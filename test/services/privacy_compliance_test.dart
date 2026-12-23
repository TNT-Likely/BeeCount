import 'package:beecount/ai/privacy/ai_privacy_consent.dart';
import 'package:beecount/ai/providers/ai_constants.dart';
import 'package:beecount/pages/settings/poll_webview_page.dart';
import 'package:beecount/pages/settings/support/bindings/support_document_controls.dart';
import 'package:beecount/providers/ui_state_providers.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SupportDocumentControls 导航与外链白名单', () {
    test('放行 https 的 beejz.com 主域、子域及 about:blank', () {
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://count.beejz.com/privacy'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://beejz.com/'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://COUNT.BEEJZ.COM/docs/intro'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(Uri.parse('about:blank')),
        isTrue,
      );
    });

    test('拦截仿冒后缀域名、明文 http 及危险协议', () {
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://evilbeejz.com'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://evilbeejz.com/privacy'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('https://.beejz.com/privacy'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('http://count.beejz.com/privacy'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('http://beejz.com/'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('javascript:alert(1)'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('file:///etc/passwd'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isAllowedNavigation(
          Uri.parse('about://evil.com'),
        ),
        isFalse,
      );
      expect(SupportDocumentControls.isAllowedNavigation(null), isFalse);
    });

    test('外链转系统浏览器仅放行安全外部协议', () {
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('https://github.com/TNT-Likely/BeeCount'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('http://example.com'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('mailto:sunxiaoyes@outlook.com'),
        ),
        isTrue,
      );
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('javascript:alert(1)'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('file:///etc/passwd'),
        ),
        isFalse,
      );
      expect(
        SupportDocumentControls.isSafeExternalUri(
          Uri.parse('data:text/html,<h1>x</h1>'),
        ),
        isFalse,
      );
      expect(SupportDocumentControls.isSafeExternalUri(null), isFalse);
    });
  });

  group('PollWebViewPage 导航与外链白名单', () {
    final httpsInitial = Uri.parse('https://voxpop.beejz.com/embed/1?chrome=app');

    test('放行 https 同源、beejz.com 子域、Turnstile 及 about:blank', () {
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://voxpop.beejz.com/embed/1'),
          httpsInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://count.beejz.com/privacy'),
          httpsInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://beejz.com/'),
          httpsInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse(
              'https://challenges.cloudflare.com/cdn-cgi/challenge-platform/h/b/turnstile/if/ov2'),
          httpsInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('about:blank'),
          httpsInitial,
        ),
        isTrue,
      );
    });

    test('在 https 初始页下拦截仿冒域名、明文 http 与危险协议', () {
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://evilbeejz.com'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://.beejz.com/embed/1'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('http://voxpop.beejz.com/embed/1'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('http://challenges.cloudflare.com/turnstile'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('javascript:alert(1)'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('about://evil.com'),
          httpsInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(null, httpsInitial),
        isFalse,
      );
    });

    test('本地调试/QA 使用 http://localhost 或 127.0.0.1 时仅允许同源 http 导航', () {
      final localInitial = Uri.parse('http://127.0.0.1:8787/embed/1');
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('http://127.0.0.1:8787/embed/1/done'),
          localInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('https://challenges.cloudflare.com/turnstile'),
          localInitial,
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('http://voxpop.beejz.com/embed/1'),
          localInitial,
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isAllowedNavigation(
          Uri.parse('http://localhost:8787/embed/1'),
          localInitial,
        ),
        isFalse,
      );
    });

    test('外链转系统浏览器仅放行安全外部协议', () {
      expect(
        PollWebViewPage.isSafeExternalUri(
          Uri.parse('https://github.com/TNT-Likely/BeeCount'),
        ),
        isTrue,
      );
      expect(
        PollWebViewPage.isSafeExternalUri(
          Uri.parse('javascript:alert(1)'),
        ),
        isFalse,
      );
      expect(
        PollWebViewPage.isSafeExternalUri(
          Uri.parse('file:///etc/passwd'),
        ),
        isFalse,
      );
    });
  });

  group('AI 开关默认值与导入隐私同意门禁', () {
    test('aiAssistantEnabledProvider 在空 prefs 下默认为 false', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final enabled = await container.read(aiAssistantEnabledProvider.future);
      expect(enabled, isFalse);
    });

    test('未同意 AI 隐私声明前导入 ai.enabled=true 落盘为 false，且其余 AI 配置正常导入', () async {
      SharedPreferences.setMockInitialValues({});
      const yaml = '''
ai:
  ${AIConstants.keyGlmApiKey}: "imported-api-key"
  ${AIConstants.keyAiStrategy}: "cloud_only"
  ${AIConstants.keyAiBillExtractionEnabled}: true
''';

      await ConfigExportService.importFromYaml(
        yaml,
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

      final prefs = await SharedPreferences.getInstance();
      expect(await AiPrivacyConsentStore.isConsented(), isFalse);
      expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isFalse);
      expect(prefs.getString(AIConstants.keyGlmApiKey), 'imported-api-key');
      expect(prefs.getString(AIConstants.keyAiStrategy), 'cloud_only');
    });

    test('已同意 AI 隐私声明后再导入 ai.enabled=true 落盘为 true，导入 false 则落盘为 false',
        () async {
      SharedPreferences.setMockInitialValues({});
      await AiPrivacyConsentStore.accept();
      expect(await AiPrivacyConsentStore.isConsented(), isTrue);

      const enableYaml = '''
ai:
  ai_bill_extraction_enabled: true
''';
      await ConfigExportService.importFromYaml(
        enableYaml,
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

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isTrue);

      const disableYaml = '''
ai:
  ai_bill_extraction_enabled: false
''';
      await ConfigExportService.importFromYaml(
        disableYaml,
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

      expect(prefs.getBool(AIConstants.keyAiBillExtractionEnabled), isFalse);
    });
  });
}
