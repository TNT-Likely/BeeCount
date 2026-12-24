import 'package:beecount/utils/account_type_utils.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locked in [false, true]) {
    testWidgets('4分组14类型浏览不改草稿，编辑模式允许资产类互转并禁用负债跨向 $locked', (tester) async {
      var group = AccountGroup.daily.name;
      var value = 'cash';
      final selections = <String>[];
      await tester.pumpWidget(MaterialApp(
          theme: beeTheme(),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: StatefulBuilder(builder: (context, setState) {
            return BeeAccountTypePicker(
                groups: [
                  for (final g in AccountGroup.values)
                    BeeAccountTypeGroup(
                        id: g.name,
                        label: getAccountGroupLabel(context, g),
                        choices: getAccountTypesInGroup(g)
                            .map((type) => BeeIconChoice(
                                value: type,
                                label: getAccountTypeLabel(context, type),
                                icon: AccountTypeIcon(type: type),
                                enabled: !locked ||
                                    canSwitchAccountType('cash', type)))
                            .toList())
                ],
                group: group,
                value: value,
                hint: locked
                    ? AppLocalizations.of(context)
                        .accountTypeSwitchAssetOnlyHint
                    : null,
                onGroupChanged: (next) => setState(() => group = next),
                onChanged: (next) => setState(() {
                      value = next;
                      selections.add(next);
                    }));
          }))));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(BeeAccountTypePicker));
      final l = AppLocalizations.of(context);
      expect(find.byType(AccountTypeIcon), findsNWidgets(5));
      if (locked) {
        expect(find.text(l.accountTypeSwitchAssetOnlyHint), findsOneWidget);
      }

      // 切换至「信用与负债」不修改已选值
      await tester.ensureVisible(find.text(l.accountGroupLiability));
      await tester.tap(find.text(l.accountGroupLiability));
      await tester.pumpAndSettle();
      expect(value, 'cash');
      expect(selections, isEmpty);
      expect(find.byType(AccountTypeIcon), findsNWidgets(2));
      await tester.tap(find.text(getAccountTypeLabel(context, 'loan')));
      await tester.pumpAndSettle();
      expect(value, locked ? 'cash' : 'loan');
      expect(selections, locked ? isEmpty : ['loan']);

      // 切换至「投资与储蓄」：即使锁定资产方向，也可切到定期存款(deposit)
      await tester.ensureVisible(find.text(l.accountGroupInvestment));
      await tester.tap(find.text(l.accountGroupInvestment));
      await tester.pumpAndSettle();
      expect(find.byType(AccountTypeIcon), findsNWidgets(4));
      await tester.tap(find.text(getAccountTypeLabel(context, 'deposit')));
      await tester.pumpAndSettle();
      expect(value, 'deposit');

      // 切换至「固定与应收」：应收款(receivable)可选
      await tester.ensureVisible(find.text(l.accountGroupFixedReceivable));
      await tester.tap(find.text(l.accountGroupFixedReceivable));
      await tester.pumpAndSettle();
      expect(find.byType(AccountTypeIcon), findsNWidgets(3));
      await tester.tap(find.text(getAccountTypeLabel(context, 'receivable')));
      await tester.pumpAndSettle();
      expect(value, 'receivable');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('320小屏大字深色英文下4分组选择器无溢出', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var group = AccountGroup.fixedReceivable.name;
    var value = 'receivable';
    await tester.pumpWidget(MaterialApp(
        theme: beeTheme(brightness: Brightness.dark),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.4)),
            child: child!),
        home: Scaffold(
            body: Padding(
                padding: const EdgeInsets.all(16),
                child: StatefulBuilder(builder: (context, setState) {
                  return BeeAccountTypePicker(
                      groups: [
                        for (final g in AccountGroup.values)
                          BeeAccountTypeGroup(
                              id: g.name,
                              label: getAccountGroupLabel(context, g),
                              choices: getAccountTypesInGroup(g)
                                  .map((type) => BeeIconChoice(
                                      value: type,
                                      label: getAccountTypeLabel(context, type),
                                      icon: AccountTypeIcon(type: type)))
                                  .toList())
                      ],
                      group: group,
                      value: value,
                      hint: AppLocalizations.of(context)
                          .accountTypeSwitchAssetOnlyHint,
                      onGroupChanged: (next) => setState(() => group = next),
                      onChanged: (next) => setState(() => value = next));
                })))));
    await tester.pumpAndSettle();
    expect(find.byType(AccountTypeIcon), findsNWidgets(3));
    expect(tester.takeException(), isNull);
  });
}
