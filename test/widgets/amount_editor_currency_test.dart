// v30 记账录入的多币种交互(01 §四):
//   - 单币种态(无账户,未选币种):只有轻量币种标(=本位币),无汇率行
//   - 编辑外币交易:汇率行出现,初值=隐含汇率(nativeAmount/amount),
//     折算预览按隐含汇率(改备注不漂移)
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/providers/database_providers.dart';
import 'package:beecount/pages/transaction/recording/bindings/amount_editor_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late BeeDatabase db;
  late LocalRepository repo;

  setUp(() {
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
  });

  tearDown(() async => db.close());

  Ledger cnyLedger() => Ledger(
        id: 1,
        name: 'L',
        currency: 'CNY',
        type: 'personal',
        createdAt: DateTime(2026, 1, 1),
        myRole: 'owner',
        memberCount: 1,
        isShared: false,
        monthStartDay: 1,
      );

  Widget host({
    String? initialCurrencyCode,
    double? initialAmount,
    double? initialNativeAmount,
    double textScale = 1.0,
  }) {
    return ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        currentLedgerProvider
            .overrideWith((ref) => Stream<Ledger?>.value(cnyLedger())),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: AmountEditorSheet(
            categoryName: '餐饮',
            initialDate: DateTime(2026, 7, 12),
            initialAmount: initialAmount,
            initialCurrencyCode: initialCurrencyCode,
            initialNativeAmount: initialNativeAmount,
            ledgerId: 1,
            onSubmit: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('单币种态:无账户显示本位币小字标,无汇率行(零打扰)', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();

    expect(find.text('CNY'), findsOneWidget); // 轻量币种标
    expect(find.textContaining('1 CNY ='), findsNothing); // 无汇率行
    expect(find.textContaining('≈'), findsNothing); // 无折算预览
  });

  testWidgets('编辑外币交易:汇率行按隐含汇率回显 + 折算预览', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    // amount=12, native=86.4 → 隐含汇率 7.2
    await tester.pumpWidget(host(
      initialCurrencyCode: 'USD',
      initialAmount: 12,
      initialNativeAmount: 86.4,
    ));
    await tester.pumpAndSettle();

    expect(find.text('USD'), findsOneWidget); // 币种标=该笔币种
    // 反馈9:不展示汇率行,只展示折算预览(按隐含汇率 86.4/12=7.2 计算,
    // 而非当前有效汇率 —— 只改备注折算基准不漂移)
    expect(find.textContaining('1 USD ='), findsNothing);
    expect(find.textContaining('≈ 86.40 CNY'), findsOneWidget);
  });

  testWidgets('旧版外币负数退格后仍显示实际入账金额和本位币折算', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    await tester.pumpWidget(host(
        initialCurrencyCode: 'USD', initialAmount: 5, initialNativeAmount: 36));
    await tester.pumpAndSettle();

    final hint = find.text(r'实际入账：US$7.00');
    // 旧版运算符同时响应双击，等待单击确认后再输入右操作数。
    await tester.tap(find.text('-/÷'));
    await tester.pump(kDoubleTapTimeout);
    for (final token in ['1', '2']) {
      await tester.tap(find.text(token));
      await tester.pump();
    }
    expect(hint, findsOneWidget);
    await tester.tap(find.text('+/×'));
    await tester.pump(kDoubleTapTimeout);
    expect(hint, findsOneWidget);
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.text('-7'), findsOneWidget);
    expect(hint, findsOneWidget);
    expect(find.textContaining('≈ 50.40 CNY'), findsOneWidget);
  });

  testWidgets('外币输入运算符待输入右操作数时折算预览不归零，且旧版键盘支持切换与退格删运算符', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    await tester.pumpWidget(host(
      initialCurrencyCode: 'USD',
      initialAmount: 12,
      initialNativeAmount: 86.4,
    ));
    await tester.pumpAndSettle();

    // 长按 +/× 切换到乘法并应用 ×：尚未输入右操作数，折算预览保持 ≈ 86.40 CNY
    await tester.longPress(find.text('+/×'));
    await tester.pumpAndSettle();
    expect(find.textContaining('≈ 86.40 CNY'), findsOneWidget);

    // 再次长按 +/× 切回 +：不把 12 × 0 算成 0，折算仍保持 ≈ 86.40 CNY
    await tester.longPress(find.text('+/×'));
    await tester.pumpAndSettle();
    expect(find.textContaining('≈ 86.40 CNY'), findsOneWidget);

    // 按退格删除运算符并还原 12，再按退格编辑左操作数为 1（折算 ≈ 7.20 CNY）
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('≈ 86.40 CNY'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('≈ 7.20 CNY'), findsOneWidget);
  });

  for (final amount in [1e22, 1e308]) {
    testWidgets('旧版组件小屏大字号回显 $amount 与待输入右操作数及长折算零溢出', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await db.customStatement(
          "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
      await tester.pumpWidget(host(
        initialCurrencyCode: 'USD',
        initialAmount: amount,
        initialNativeAmount: amount == 1e22 ? 7.2e22 : 1e308,
        textScale: 1.4,
      ));
      await tester.pumpAndSettle();

      expect(find.text('USD').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 按运算符进入待输入右操作数状态，不补假 0 且不溢出
      await tester.tap(find.text('+/×'));
      await tester.pump(kDoubleTapTimeout);
      await tester.pumpAndSettle();
      expect(find.text('+'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('旧版组件输入超出 double 精度的大整数时显示实际入账提示且零溢出', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, 'L', 'CNY')");
    await tester.pumpWidget(host(textScale: 1.4));
    await tester.pumpAndSettle();

    for (final digit in '9007199254740993'.split('')) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    expect(find.text('实际入账：¥9007199254740992.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
