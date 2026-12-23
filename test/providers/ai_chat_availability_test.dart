import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/budget_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/ai/ai_chat_page.dart';
import 'package:beecount/pages/ai/chat/bindings/ai_chat_controls.dart';
import 'package:beecount/pages/main/home/widgets/home_header.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/providers/budget_providers.dart';
import 'package:beecount/services/platform/quick_actions_service.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiChatAvailabilityPolicy', () {
    test('一键总开关关闭时所有渠道均放行，开启时仅屏蔽国区 iOS App Store', () {
      expect(
        AiChatAvailabilityPolicy.isAiChatAllowed(
          channel: 'appstore',
          isIOS: true,
          storefrontCountryCode: 'CHN',
          localeCountryCode: 'CN',
          disableInChinaAppStore: false,
        ),
        isTrue,
      );
      expect(
        AiChatAvailabilityPolicy.isAiChatAllowed(
          channel: 'appstore',
          isIOS: true,
          storefrontCountryCode: 'CHN',
          localeCountryCode: 'US',
          disableInChinaAppStore: true,
        ),
        isFalse,
      );
      for (final (channel, isIOS, storefront, locale) in const [
        ('appstore', true, 'USA', 'CN'),
        ('appstore', true, 'HKG', 'CN'),
        ('appstore', true, 'TWN', 'CN'),
        ('appstore', true, null, 'US'),
        ('ipa', true, 'CHN', 'CN'),
        ('apk', false, 'CHN', 'CN'),
        ('googleplay', false, 'CHN', 'CN'),
      ]) {
        expect(
          AiChatAvailabilityPolicy.isAiChatAllowed(
            channel: channel,
            isIOS: isIOS,
            storefrontCountryCode: storefront,
            localeCountryCode: locale,
            disableInChinaAppStore: true,
          ),
          isTrue,
        );
      }
      // StoreKit 未返回时按系统地区码 CN 安全兜底
      expect(
        AiChatAvailabilityPolicy.isAiChatAllowed(
          channel: 'appstore',
          isIOS: true,
          storefrontCountryCode: null,
          localeCountryCode: 'CN',
          disableInChinaAppStore: true,
        ),
        isFalse,
      );
    });
  });

  group('AppStorefrontNotifier', () {
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appStorefrontMethodChannel, null);
    });

    test('读取 StoreKit 店面并响应 storefrontChanged 动态切换', () async {
      var calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appStorefrontMethodChannel, (call) async {
        if (call.method == 'getStorefrontCountryCode') {
          calls++;
          return 'CHN';
        }
        return null;
      });

      final container = ProviderContainer(
        overrides: [
          aiChatDisableInChinaAppStoreProvider.overrideWithValue(true),
          aiChatIsIosProvider.overrideWithValue(true),
          aiChatAppChannelProvider.overrideWithValue('appstore'),
          aiChatLocaleCountryCodeProvider.overrideWithValue('US'),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(appStorefrontCountryCodeProvider), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 1);
      expect(container.read(aiChatPolicyAllowedProvider), isFalse);

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        appStorefrontMethodChannel.name,
        const StandardMethodCodec()
            .encodeMethodCall(const MethodCall('storefrontChanged', 'USA')),
        (_) {},
      );
      expect(container.read(aiChatPolicyAllowedProvider), isTrue);
    });

    test('非 appstore 渠道不调用原生 StoreKit 通道', () async {
      var calls = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(appStorefrontMethodChannel, (call) async {
        calls++;
        return 'CHN';
      });

      final container = ProviderContainer(
        overrides: [
          aiChatDisableInChinaAppStoreProvider.overrideWithValue(true),
          aiChatIsIosProvider.overrideWithValue(false),
          aiChatAppChannelProvider.overrideWithValue('apk'),
          aiChatLocaleCountryCodeProvider.overrideWithValue('CN'),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(aiChatPolicyAllowedProvider), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(calls, 0);
    });
  });

  test('QuickActionsService 关闭 AI 聊天时移除 action_ai_chat', () {
    final l10n = lookupAppLocalizations(const Locale('zh'));
    expect(
      QuickActionsService.buildShortcutItems(l10n: l10n, includeAiChat: true)
          .map((e) => e.type),
      [
        QuickActionsService.actionImage,
        QuickActionsService.actionCamera,
        QuickActionsService.actionVoice,
        QuickActionsService.actionAiChat,
      ],
    );
    expect(
      QuickActionsService.buildShortcutItems(l10n: l10n, includeAiChat: false)
          .map((e) => e.type),
      [
        QuickActionsService.actionImage,
        QuickActionsService.actionCamera,
        QuickActionsService.actionVoice,
      ],
    );
  });

  testWidgets('门控关闭时隐藏首页 AI 入口并阻止挂载 AIChatControls', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(ProviderScope(
      overrides: [
        aiChatPolicyAllowedProvider.overrideWithValue(false),
        currentLedgerIdProvider.overrideWith((ref) => 1),
        currentLedgerProvider.overrideWith((ref) => Stream.value(Ledger(
            id: 1,
            name: '日常生活',
            currency: 'CNY',
            type: 'personal',
            createdAt: DateTime(2026),
            myRole: 'owner',
            memberCount: 1,
            isShared: false,
            monthStartDay: 1))),
        selectedMonthProvider.overrideWith((ref) => DateTime(2026, 12)),
        monthlyTotalsProvider.overrideWith((ref, params) async => (0.0, 0.0)),
        budgetOverviewProvider.overrideWith((ref) async => BudgetOverview(
            totalBudget: null,
            categoryBudgets: const [],
            daysRemaining: 0,
            dailyAvailable: 0)),
        aiAssistantEnabledProvider.overrideWith((_) async => true),
      ],
      child: MaterialApp(
        theme: beeTheme(),
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              HomeHeaderBinding(
                jumping: false,
                onMonth: () {},
                onLedger: () {},
                onAI: () {},
                onSearch: () {},
                onTool: (_) {},
              ),
              const Expanded(child: AIChatPage()),
            ],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('AI'), findsNothing);
    expect(find.byType(AIChatControls), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
