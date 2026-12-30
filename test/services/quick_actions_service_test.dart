import 'dart:ui' show Locale;

import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/services/platform/quick_actions_service.dart';
import 'package:beecount/services/system/logger_service.dart';
import 'package:beecount/utils/app_localizations_resolver.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('plugins.flutter.io/quick_actions');

  for (final (description, system, selected, expected) in const [
    ('未支持的系统语言使用英文兜底', Locale('und'), null, Locale('en')),
    ('跟随系统时按语言匹配简体中文', Locale('zh', 'CN'), null, Locale('zh')),
    ('应用语言优先于系统语言', Locale('en'), Locale('zh', 'TW'), Locale('zh', 'TW')),
  ]) {
    testWidgets('桌面快捷方式注册：$description', (tester) async {
      tester.platformDispatcher.localeTestValue = system;
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      setAppLocaleOverride(selected);
      addTearDown(() => setAppLocaleOverride(null));

      final registrations = <List<dynamic>>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'setShortcutItems') {
          registrations.add(call.arguments as List<dynamic>);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(channel, null);
        channel.setMethodCallHandler(null);
      });

      try {
        QuickActionsService().initialize();
        await tester.pump();
      } finally {
        logger.disposeForTesting();
      }

      final l = lookupAppLocalizations(expected);
      expect(registrations, hasLength(1));
      expect(registrations.single, hasLength(4));
      expect(
        {
          for (final item in registrations.single)
            item['type']: item['localizedTitle'],
        },
        {
          QuickActionsService.actionImage: l.quickActionImage,
          QuickActionsService.actionCamera: l.quickActionCamera,
          QuickActionsService.actionVoice: l.quickActionVoice,
          QuickActionsService.actionAiChat: l.quickActionAiChat,
        },
      );
    });
  }
}
