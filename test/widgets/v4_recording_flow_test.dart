import 'dart:async';
import 'dart:convert';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:beecount_ui/beecount_ui.dart';

import 'package:beecount/data/db.dart';
import 'package:beecount/data/recording_category_usage.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/pages/transaction/recording/bindings/recording_category_section.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/system/logger_service.dart';
import 'package:beecount/providers/recording_category_sort_provider.dart';
import 'package:beecount/utils/shared_ledger_picker_filter.dart';
import 'package:beecount/pages/transaction/recording/bindings/amount_editor_sheet.dart';
import 'package:beecount/pages/shared/selectors/account_selector.dart';
import 'package:beecount/pages/transaction/recording/bindings/note_picker_dialog.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const captureUi = bool.fromEnvironment('BEECOUNT_CAPTURE_UI');

class RetryRecordingRepository extends LocalRepository {
  RetryRecordingRepository(super.db);
  final started = Completer<void>();
  final release = Completer<void>();
  bool failFirst = true;

  @override
  Future<void> updateTransactionTags(
      {required int transactionId, required List<int> tagIds}) async {
    if (failFirst) {
      started.complete();
      await release.future;
      failFirst = false;
      throw StateError('Synthetic tag write failure');
    }
    await super
        .updateTransactionTags(transactionId: transactionId, tagIds: tagIds);
  }
}

void recordingTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    try {
      await body(tester);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late BeeDatabase db;
  late LocalRepository repo;
  late int foodId;
  late int lunchId;
  late int incomeId;
  final boundaryKey = GlobalKey();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers (id, name, currency) VALUES (1, '日常生活', 'CNY')");
    foodId = await repo.createCategory(
        name: '餐饮', kind: 'expense', icon: 'restaurant', sortOrder: 0);
    lunchId = await repo.createSubCategory(
        parentId: foodId, name: '午餐', kind: 'expense', icon: 'restaurant');
    for (var i = 0; i < 8; i++) {
      await repo.createCategory(
          name: ['饮品', '交通', '购物', '居家', '娱乐', '文教', '医疗', '其他'][i],
          kind: 'expense',
          icon: [
            'coffee',
            'train',
            'shopping_basket',
            'home',
            'movie',
            'menu_book',
            'local_hospital',
            'category'
          ][i],
          sortOrder: i + 1);
    }
    incomeId =
        await repo.createCategory(name: '工资', kind: 'income', icon: 'payments');
  });

  tearDown(() async => db.close());

  Future<void> open(
    WidgetTester tester, {
    TransactionEditorPage page =
        const TransactionEditorPage(initialKind: 'expense', quickAdd: true),
    Size size = const Size(390, 844),
    bool accountsEnabled = false,
    double safeTop = 0,
    double safeBottom = 0,
    double textScale = 1,
    Brightness brightness = Brightness.light,
    String skin = 'none',
    Locale locale = const Locale('zh'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.view.padding = FakeViewPadding(top: safeTop, bottom: safeBottom);
    tester.view.viewPadding = FakeViewPadding(top: safeTop, bottom: safeBottom);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (captureUi) {
      final noto = File('build/v4-recording-fonts/NotoSansSC-400.ttf');
      final font = noto.existsSync()
          ? noto
          : File('/System/Library/Fonts/Supplemental/Arial Unicode.ttf');
      if (font.existsSync()) {
        final loader = FontLoader('Preview');
        loader.addFont(
            Future.value(ByteData.sublistView(font.readAsBytesSync())));
        await tester.runAsync(loader.load);
      }
    }
    if (captureUi) {
      final loader = FontLoader('MaterialIcons');
      loader.addFont(Future.value(ByteData.sublistView(
          File('build/unit_test_assets/fonts/MaterialIcons-Regular.otf')
              .readAsBytesSync())));
      await tester.runAsync(loader.load);
    }
    await tester.pumpWidget(ProviderScope(
        overrides: [
          headerSkinsEnabledProvider.overrideWith((_) => true),
          headerSkinProvider.overrideWith((ref) => skin),
          skinAnimationEnabledProvider.overrideWith((ref) => false),
          databaseProvider.overrideWithValue(db),
          repositoryProvider.overrideWithValue(repo),
          currentLedgerProvider.overrideWith(
              (ref) => repo.watchLedger(ref.watch(currentLedgerIdProvider))),
          beecountCloudProviderInstance.overrideWith((ref) async => null),
          accountFeatureEnabledProvider
              .overrideWith((ref) async => accountsEnabled),
          currencyPickerRatesProvider
              .overrideWith((ref, base) => Stream.value({'USD': 7.2})),
        ],
        child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                  brightness: brightness,
                  fontFamily: captureUi ? 'Preview' : null,
                  colorScheme: ColorScheme.fromSeed(
                          seedColor: const Color(0xfff8cc15),
                          brightness: brightness)
                      .copyWith(
                          primary: const Color(0xfff8cc15),
                          onPrimary: const Color(0xff262829))),
              builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(textScale)),
                  child: child!),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: locale,
              home: Builder(
                  builder: (context) => Scaffold(
                      body: Center(
                          child: FilledButton(
                              onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                      builder: (_) => page)),
                              child: const Text('打开记账'))))),
            ))));
    await tester.tap(find.text('打开记账'));
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, String digit) async {
    await tester.ensureVisible(find.byKey(ValueKey('recording-key-$digit')));
    await tester.tap(find.byKey(ValueKey('recording-key-$digit')));
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, String name) async {
    final button = find.byKey(ValueKey(name));
    await tester.ensureVisible(button);
    await tester.tap(button);
  }

  Future<void> category(WidgetTester tester, int id) async {
    final finder = find.byKey(ValueKey('recording-category-$id')).first;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    if (!captureUi) return;
    await tester.pumpAndSettle();
    final boundary = boundaryKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/v4-recording/$name.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  for (final kind in ['expense', 'income']) {
    recordingTest('$kind 父类可直接保存，切换父子与折叠保留选中项', (tester) async {
      final parent = kind == 'expense' ? foodId : incomeId;
      final child = kind == 'expense'
          ? lunchId
          : await repo.createSubCategory(
              parentId: parent, name: '基本工资', kind: 'income');
      await open(tester, page: TransactionEditorPage(initialKind: kind));
      await key(tester, '8');
      final editor = find.byType(AmountEditorSheet);
      int? selected() => tester.widget<AmountEditorSheet>(editor).categoryId;
      final parentChip = find.descendant(
          of: find.byType(RecordingSubcategoryGrid),
          matching: find.byKey(ValueKey('recording-category-$parent')));
      final panel = find.byType(RecordingSubcategoryGrid);
      await category(tester, parent);
      expect(selected(), parent);
      expect(panel, findsOneWidget);
      expect(parentChip, findsNothing);
      expect(
          tester
              .widget<FilledButton>(
                  find.byKey(const ValueKey('recording-save')))
              .onPressed,
          isNotNull);
      await category(tester, parent);
      expect(selected(), parent);
      expect(panel, findsNothing);
      await category(tester, parent);
      await category(tester, child);
      expect(selected(), child);
      await category(tester, parent);
      expect(selected(), parent);
      expect(panel, findsOneWidget);
      if (kind == 'expense') {
        final leaf = (await repo.getAllCategories())
            .singleWhere((category) => category.name == '居家');
        await category(tester, leaf.id);
        expect(selected(), leaf.id);
        expect(panel, findsNothing);
        await category(tester, parent);
      }
      await press(tester, 'recording-save');
      await tester.pumpAndSettle();
      final saved = (await db.select(db.transactions).get()).single;
      expect(saved.categoryId, parent);
      expect(saved.type, kind);
      expect(saved.amount, 8);
      expect(tester.takeException(), isNull);
    });

    recordingTest('$kind 更多分类可确认父类，也可以通过搜索选择二级', (tester) async {
      final parent = kind == 'expense' ? foodId : incomeId;
      final child = kind == 'expense'
          ? lunchId
          : await repo.createSubCategory(
              parentId: parent, name: '基本工资', kind: 'income');
      final parentName = (await repo.getCategoryById(parent))!.name;
      final childName = (await repo.getCategoryById(child))!.name;
      await open(tester, page: TransactionEditorPage(initialKind: kind));
      await key(tester, '8');
      await tester.ensureVisible(
          find.byKey(const ValueKey('recording-more-categories')));
      await tester.tap(find.byKey(const ValueKey('recording-more-categories')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(TextField)),
          parentName);
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet),
          matching: find.widgetWithText(RecordingCategoryTile, parentName)));
      await tester.pumpAndSettle();
      final confirm = find.descendant(
          of: find.byType(BottomSheet),
          matching: find.widgetWithText(BeeButton, '确定'));
      expect(tester.widget<BeeButton>(confirm).onPressed, isNotNull);
      expect(find.widgetWithText(RecordingSubcategoryChip, parentName),
          findsNothing);
      await tester.enterText(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(TextField)),
          childName);
      await tester.pumpAndSettle();
      await tester
          .tap(find.widgetWithText(RecordingSubcategoryChip, childName));
      await tester.pumpAndSettle();
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      await press(tester, 'recording-save');
      await tester.pumpAndSettle();
      final saved = (await db.select(db.transactions).get()).single;
      expect(saved.categoryId, child);
      expect(saved.amount, 8);
      expect(tester.takeException(), isNull);
    });
  }

  final frozenDesign = jsonDecode(
      File('test/fixtures/v4-recording-design-geometry.json')
          .readAsStringSync()) as Map<String, dynamic>;
  for (final entry in frozenDesign['cases'] as List<dynamic>) {
    final id = entry['id'] as String;
    final boxes = entry['geometry'] as Map<String, dynamic>;
    recordingTest('对齐 R8 HTML 已冻结尺寸：$id', (tester) async {
      final size = Size((boxes['phone']['w'] as num).toDouble(),
          (boxes['phone']['h'] as num).toDouble());
      final compact = size.height < 720;
      await open(tester,
          size: size,
          accountsEnabled: true,
          safeTop: compact ? 21 : 37,
          safeBottom: compact ? 1 : 12,
          textScale: id == 'usd-large-text' ? 1.4 : 1,
          page: TransactionEditorPage(
              initialKind: 'expense',
              quickAdd: true,
              initialAmount: id.startsWith('usd') ? 12 : 32,
              initialCurrencyCode: id.startsWith('usd') ? 'USD' : 'CNY',
              initialNativeAmount: id.startsWith('usd') ? 85.2 : 32));
      final finders = {
        'amount': find.byType(RecordingAmountCard),
        'category': find.byKey(const ValueKey('recording-content')),
        'metadata': find.byKey(const ValueKey('recording-details')),
        'keypad': find.byType(RecordingKeypad),
        'save': find.byKey(const ValueKey('recording-save')),
      };
      for (final part in finders.entries) {
        final actual = tester.getRect(part.value);
        final expected = boxes[part.key] as Map<String, dynamic>;
        expect(actual.top, closeTo((expected['y'] as num).toDouble(), .1),
            reason: '$id ${part.key} top');
        expect(actual.height, closeTo((expected['h'] as num).toDouble(), .1),
            reason: '$id ${part.key} height');
      }
      await capture(tester, 'design-contract-$id');
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('金额键盘的数字、小数点、退格和运算符每次点击只触发一次轻触反馈', (tester) async {
    await open(tester);
    final messenger = tester.binding.defaultBinaryMessenger;
    final haptics = <Object?>[];
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    for (final keyLabel in ['1', '.', '5', '⌫', '2', '+', '3']) {
      haptics.clear();
      await key(tester, keyLabel);
      expect(haptics, ['HapticFeedbackType.selectionClick'], reason: keyLabel);
    }
  });

  recordingTest('真实录入：二级分类、四则运算、备注、连续保存和正常退出', (tester) async {
    await open(tester);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('recording-save')))
            .onPressed,
        isNull);
    await key(tester, '1');
    await key(tester, '2');
    await key(tester, '+');
    await key(tester, '3');
    await press(tester, 'recording-equals');
    await tester.pump();
    await key(tester, '×');
    await key(tester, '2');
    await category(tester, foodId);
    await category(tester, lunchId);
    final note = find.byKey(const ValueKey('recording-note'));
    await tester.ensureVisible(note);
    await tester.enterText(note, '午间食堂');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    // '=' computes without writing, while Save also supports a pending operation.
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final first = await db.select(db.transactions).get();
    expect(first, hasLength(1));
    expect(first.single.amount, 30);
    expect(first.single.nativeAmount, 30);
    expect(first.single.currencyCode, 'CNY');
    expect(first.single.categoryId, lunchId);
    expect(first.single.note, '午间食堂');
    expect(find.text('打开记账'), findsOneWidget);

    await tester.tap(find.text('打开记账'));
    await tester.pumpAndSettle();
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '8');
    await press(tester, 'recording-save-next');
    await tester.pumpAndSettle();
    expect(await db.select(db.transactions).get(), hasLength(2));
    expect(find.byKey(const ValueKey('recording-amount')), findsOneWidget);
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '0.00');
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '9');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    expect(await db.select(db.transactions).get(), hasLength(3));
    expect(tester.takeException(), isNull);
  });

  recordingTest('备注图标保留历史备注，选择后仍可直接修改并保存', (tester) async {
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 8,
        categoryId: foodId,
        happenedAt: DateTime.now(),
        note: '历史午餐');
    await open(tester,
        page: TransactionEditorPage(
          initialCategoryId: foodId,
          initialKind: 'expense',
          quickAdd: true,
        ));
    await tester.tap(find.byKey(const ValueKey('recording-note-history')));
    await tester.pumpAndSettle();
    expect(find.byType(NotePickerDialog), findsOneWidget);
    await tester.tap(find.text('历史午餐 · 1'));
    await tester.pumpAndSettle();
    final note = find.byKey(const ValueKey('recording-note'));
    expect(tester.widget<TextField>(note).controller!.text, '历史午餐');
    await tester.enterText(note, '历史午餐修改');
    await key(tester, '9');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    expect((await db.select(db.transactions).get()).map((t) => t.note),
        containsAll(['历史午餐', '历史午餐修改']));
    expect(tester.takeException(), isNull);
  });

  for (final compactNote in [false, true]) {
    recordingTest('真实点击备注请求系统输入连接：紧凑$compactNote', (tester) async {
      await open(tester,
          size: compactNote ? const Size(320, 568) : const Size(390, 844));
      tester.testTextInput.log.clear();
      if (compactNote) {
        await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
      } else {
        await tester.tap(find.byKey(const ValueKey('recording-note')));
      }
      await tester.pumpAndSettle();
      final note = find.byKey(const ValueKey('recording-note'));
      final field = tester.widget<TextField>(note);
      expect(field.readOnly, isFalse);
      expect(field.enabled, isNot(false));
      expect(field.focusNode!.hasFocus, isTrue);
      expect(tester.testTextInput.hasAnyClients, isTrue);
      expect(tester.testTextInput.isVisible, isTrue,
          reason: '真实点击应发送 TextInput.show，不以 enterText 强制焦点替代');
      expect(tester.testTextInput.log.map((call) => call.method),
          contains('TextInput.show'));
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('两行表单：备注直接编辑、附件右上角、间距和顶部标记入口', (tester) async {
    await open(tester, accountsEnabled: true);
    final amount =
        tester.widget<Text>(find.byKey(const ValueKey('recording-amount')));
    expect(amount.data, '0.00');
    expect(amount.style!.fontSize, 33);
    final account = find.byKey(const ValueKey('recording-account'));
    final date = find.byKey(const ValueKey('recording-date'));
    final tags = find.byKey(const ValueKey('recording-tags'));
    expect(tester.getCenter(account).dy, tester.getCenter(date).dy);
    expect(tester.getCenter(tags).dy, tester.getCenter(date).dy);
    final next = find.byKey(const ValueKey('recording-save-next'));
    final equals = find.byKey(const ValueKey('recording-equals'));
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.getCenter(next).dy, tester.getCenter(save).dy);
    expect(tester.getCenter(equals).dy, tester.getCenter(save).dy);
    expect(tester.getSize(save).width, greaterThan(tester.getSize(next).width));
    final note = find.byKey(const ValueKey('recording-note'));
    await tester.enterText(note, '直接编辑备注');
    expect(find.byType(Dialog), findsNothing);
    expect(tester.widget<TextField>(note).controller!.text, '直接编辑备注');
    final attachment = find.byKey(const ValueKey('recording-attachments'));
    expect(
        tester.getCenter(attachment).dy, closeTo(tester.getCenter(note).dy, 1));
    expect(tester.getCenter(attachment).dx,
        greaterThan(tester.getCenter(note).dx));
    final form = find.byKey(const ValueKey('recording-details'));
    final key7 = find.byKey(const ValueKey('recording-key-7'));
    expect(
        tester.getRect(key7).top - tester.getRect(form).bottom, closeTo(8, .1));
    expect(find.text('清空金额'), findsNothing);
    await tester.tap(find.byTooltip('更多选项'));
    await tester.pumpAndSettle();
    expect(find.text('账单标记'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('空白和零金额切换转账无提示，已有草稿可取消并保留', (tester) async {
    await open(tester);
    await key(tester, '0');
    await tester.tap(find.text('转账'));
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsNothing);
    expect(
        find.byKey(const ValueKey('transfer-empty-accounts')), findsOneWidget);
    final header = find.byType(RecordingHeader);
    final amount = find.byKey(const ValueKey('recording-amount'));
    expect(tester.getRect(amount).top - tester.getRect(header).bottom,
        greaterThanOrEqualTo(8));
    await tester.tap(find.text('支出'));
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsNothing);
    await key(tester, '8');
    await tester.tap(find.text('转账'));
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '8.00');
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  recordingTest('预填备注与金额尚未编辑，切换转账仍保护内容', (tester) async {
    await open(tester,
        page: const TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialNote: '预填的备注',
            initialAmount: 12));
    await tester.tap(find.text('转账'));
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('预填的备注'), findsOneWidget);
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  recordingTest('原位备注的首次返回收起键盘，第二次返回才确认放弃草稿', (tester) async {
    await open(tester);
    await key(tester, '3');
    await key(tester, '2');
    await category(tester, foodId);
    await category(tester, lunchId);
    final note = find.byKey(const ValueKey('recording-note'));
    await tester.enterText(note, '保留原位备注');
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsNothing);
    expect(find.text('保留原位备注'), findsOneWidget);
    expect(find.byKey(const ValueKey('recording-key-7')), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('保留原位备注'), findsOneWidget);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  recordingTest('更多分类返回保留金额；切换收入后保存使用收入分类', (tester) async {
    await open(tester);
    await key(tester, '3');
    await key(tester, '2');
    await tester
        .ensureVisible(find.byKey(const ValueKey('recording-more-categories')));
    await tester.tap(find.byKey(const ValueKey('recording-more-categories')));
    await tester.pumpAndSettle();
    final other = find.descendant(
        of: find.byType(BottomSheet), matching: find.text('其他'));
    expect(other, findsOneWidget);
    await tester.tap(other);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
        of: find.byType(BottomSheet), matching: find.text('确定')));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '32.00');
    await tester.tap(find.text('收入'));
    await tester.pumpAndSettle();
    await category(tester, incomeId);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.type, 'income');
    expect(saved.categoryId, incomeId);
    expect(saved.amount, 32);
    expect(tester.takeException(), isNull);
  });

  recordingTest('记账页切换快捷分类列数并保留草稿与账单标记', (tester) async {
    final home = (await repo.getAllCategories())
        .singleWhere((category) => category.name == '居家');
    final homeChild = await repo.createSubCategory(
        parentId: home.id, name: '家居用品', kind: 'expense', icon: 'home');
    await open(tester);
    final l = AppLocalizations.of(tester.element(find.byType(RecordingHeader)));
    final first = find.byKey(ValueKey('recording-category-$foodId'));
    final fifth = find.byKey(ValueKey('recording-category-${home.id}'));
    final sixth = find.widgetWithText(RecordingCategoryTile, '娱乐');
    final more = find.byKey(const ValueKey('recording-more-categories'));
    final dialog = find.byType(BeeDialog);
    final amount = find.byKey(const ValueKey('recording-amount'));
    final note = find.byKey(const ValueKey('recording-note'));

    expect(
        tester.getTopLeft(fifth).dy, greaterThan(tester.getTopLeft(first).dy));
    expect(
        find.descendant(
            of: more, matching: find.text(l.v4RecordingMoreCategories)),
        findsOneWidget);
    await key(tester, '3');
    await key(tester, '2');
    await tester.enterText(note, '切换前的备注');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await category(tester, foodId);
    await category(tester, lunchId);
    await category(tester, foodId);

    await tester.tap(find.byTooltip(l.txFlagMoreOptions));
    await tester.pumpAndSettle();
    expect(
        find.descendant(
            of: dialog, matching: find.text(l.v4RecordingCategoryColumns)),
        findsOneWidget);
    expect(find.text(l.v4RecordingCategoryColumnsFour), findsOneWidget);
    await tester
        .tap(find.widgetWithText(SwitchListTile, l.txFlagExcludeFromBudget));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.v4RecordingCategoryColumnsFive));
    await tester.pumpAndSettle();
    expect(
        (await SharedPreferences.getInstance())
            .getInt('recording_category_columns'),
        5);
    await tester
        .tap(find.descendant(of: dialog, matching: find.text(l.commonConfirm)));
    await tester.pumpAndSettle();

    expect(
        tester.getTopLeft(fifth).dy, closeTo(tester.getTopLeft(first).dy, .01));
    expect(
        tester.getTopLeft(sixth).dy, greaterThan(tester.getTopLeft(fifth).dy));
    expect(more.hitTestable(), findsOneWidget);
    expect(find.descendant(of: more, matching: find.text(l.commonMore)),
        findsOneWidget);
    expect(tester.widget<Text>(amount).data, '32.00');
    expect(tester.widget<TextField>(note).controller!.text, '切换前的备注');

    await category(tester, home.id);
    final children =
        find.byKey(const ValueKey('recording-subcategories-scroll'));
    final child = find.byKey(ValueKey('recording-category-$homeChild'));
    expect(child.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(children).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(fifth).dy));
    expect(tester.getBottomLeft(children).dy,
        lessThanOrEqualTo(tester.getTopLeft(sixth).dy));
    await category(tester, home.id);

    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.amount, 32);
    expect(saved.note, '切换前的备注');
    expect(saved.categoryId, home.id);
    expect(saved.excludeFromBudget, isTrue);
    expect(tester.takeException(), isNull);
  });

  recordingTest('快捷分类在 320 宽大字号下用五列，更窄时回四列，收入共用偏好', (tester) async {
    SharedPreferences.setMockInitialValues({
      'auto_sync': false,
      'recording_category_columns': 5,
    });
    for (var index = 1; index <= 5; index++) {
      await repo.createCategory(
          name: '收入分类$index', kind: 'income', sortOrder: index);
    }
    await open(tester, size: const Size(320, 568), textScale: 1.4);
    final l = AppLocalizations.of(tester.element(find.byType(RecordingHeader)));
    final grid = find.byType(RecordingCategorySection);
    final tiles =
        find.descendant(of: grid, matching: find.byType(RecordingCategoryTile));
    final more = find.byKey(const ValueKey('recording-more-categories'));

    void expectLayout(int columns, String moreLabel) {
      final firstRowTop = tester.getTopLeft(tiles.first).dy;
      final firstRowTiles = tiles.evaluate().where((element) {
        final tile = find.byWidget(element.widget);
        return (tester.getTopLeft(tile).dy - firstRowTop).abs() < .01;
      });
      expect(firstRowTiles, hasLength(columns));
      expect(tester.getSize(tiles.first).width,
          greaterThanOrEqualTo(kMinInteractiveDimension));
      expect(more.hitTestable(), findsOneWidget);
      expect(find.descendant(of: more, matching: find.text(moreLabel)),
          findsOneWidget);
    }

    expectLayout(5, l.commonMore);
    // 九个支出分类加「更多」能填满两行，短屏裁减时也应按整行减。
    expect(tiles.evaluate().length, anyOf(5, 10));
    final semantics = tester.ensureSemantics();
    try {
      await tester.pump();
      expect(
          find.bySemanticsLabel(l.v4RecordingMoreCategories), findsOneWidget);
    } finally {
      semantics.dispose();
    }
    tester.view.physicalSize = const Size(296, 568);
    await tester.pumpAndSettle();
    expectLayout(4, l.v4RecordingMoreCategories);

    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryIncome));
    await tester.pumpAndSettle();
    expect(
        find.byKey(ValueKey('recording-category-$incomeId')), findsOneWidget);
    expectLayout(5, l.commonMore);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(BeeCategoryPicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('三种分类排序共用主网格和更多分类，保留草稿并在下一笔更新', (tester) async {
    final categories = await repo.getAllCategories();
    final shopping = categories.singleWhere((c) => c.name == '购物').id;
    final transport = categories.singleWhere((c) => c.name == '交通').id;
    final coffee = await repo.createSubCategory(
        parentId: foodId, name: '咖啡', kind: 'expense');
    Future<void> seed(int categoryId, int day) async {
      await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 1,
        categoryId: categoryId,
        happenedAt: DateTime(2025, 1, day),
      );
    }

    await seed(lunchId, 1);
    await seed(lunchId, 2);
    await seed(coffee, 16);
    for (var day = 3; day < 7; day++) {
      await seed(shopping, day);
    }
    await seed(transport, 20);

    await open(tester);
    final header = find.byType(RecordingHeader);
    final editor = find.byType(AmountEditorSheet);
    final dialog = find.byType(BeeDialog);
    final note = find.byKey(const ValueKey('recording-note'));
    final amount = find.byKey(const ValueKey('recording-amount'));
    final l10n = AppLocalizations.of(tester.element(header));
    final sortControl = find.byType(BeeSegmented<RecordingCategorySort>);

    List<String> parents() => tester
        .widgetList<RecordingCategoryTile>(find.descendant(
            of: find.byType(RecordingCategorySection),
            matching: find.byType(RecordingCategoryTile)))
        .map((tile) => tile.label)
        .toList();
    List<String> children() => tester
        .widget<RecordingSubcategoryGrid>(find.byType(RecordingSubcategoryGrid))
        .items
        .map((item) => item.label)
        .toList();
    Future<void> showOptions() async {
      await tester.tap(find.byTooltip(l10n.txFlagMoreOptions));
      await tester.pumpAndSettle();
      expect(
          find.descendant(
              of: dialog, matching: find.text(l10n.v4RecordingCategorySort)),
          findsOneWidget);
    }

    Future<void> chooseSort(String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(
          find.descendant(of: dialog, matching: find.text(l10n.commonConfirm)));
      await tester.pumpAndSettle();
    }

    expect(parents().take(3), ['餐饮', '饮品', '交通']);
    await capture(tester, 'category-sort-custom');
    await key(tester, '3');
    await key(tester, '2');
    await tester.enterText(note, '分类排序前的草稿');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await category(tester, foodId);
    await category(tester, lunchId);

    await showOptions();
    expect(
        tester.widget<BeeSegmented<RecordingCategorySort>>(sortControl).value,
        RecordingCategorySort.custom);
    await capture(tester, 'category-sort-options');
    await chooseSort(l10n.v4RecordingCategorySortCount);
    expect(parents().take(3), ['购物', '餐饮', '交通']);
    expect(children(), ['午餐', '咖啡']);
    await capture(tester, 'category-sort-count');

    await showOptions();
    await chooseSort(l10n.v4RecordingCategorySortRecent);
    expect(parents().take(3), ['交通', '餐饮', '购物']);
    expect(children(), ['咖啡', '午餐']);
    expect(tester.widget<AmountEditorSheet>(editor).categoryId, lunchId);
    expect(tester.widget<Text>(amount).data, '32.00');
    expect(tester.widget<TextField>(note).controller!.text, '分类排序前的草稿');
    await capture(tester, 'category-sort-recent');

    await press(tester, 'recording-more-categories');
    await tester.pumpAndSettle();
    final picker =
        tester.widget<BeeCategoryPicker>(find.byType(BeeCategoryPicker));
    expect(picker.items.take(3).map((item) => item.label), ['交通', '餐饮', '购物']);
    expect(picker.items[1].children.map((item) => item.label), ['咖啡', '午餐']);
    await capture(tester, 'category-sort-full-picker');
    await tester.tap(find.text(l10n.commonCancel));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(editor));
    await seed(shopping, 31);
    container.read(syncGenerationProvider.notifier).state++;
    await tester.pumpAndSettle();
    expect(parents().take(3), ['交通', '餐饮', '购物']);

    await press(tester, 'recording-save-next');
    await tester.pumpAndSettle();
    expect(parents().take(3), ['餐饮', '购物', '交通']);
    expect(tester.widget<AmountEditorSheet>(editor).categoryId, isNull);
    await capture(tester, 'category-sort-next');
    final transactions = await db.select(db.transactions).get();
    final saved = transactions.singleWhere((tx) => tx.note == '分类排序前的草稿');
    expect(saved.categoryId, lunchId);
    expect(saved.amount, 32);
    expect(transactions.length, 10);
    expect(
        (await SharedPreferences.getInstance())
            .getString(RecordingCategorySortPreference.preferenceKey),
        'recent');

    await showOptions();
    await chooseSort(l10n.v4RecordingCategorySortCustom);
    expect(parents().take(3), ['餐饮', '饮品', '交通']);
    expect(tester.takeException(), isNull);
  });

  for (final (locale, heading, custom, frequency, recent) in const [
    (Locale('en'), 'Category order', 'Custom', 'By count', 'Recent'),
    (Locale('zh', 'TW'), '分類排序', '自訂', '按筆數', '最近使用'),
  ]) {
    recordingTest('分类排序在 ${locale.toLanguageTag()} 窄屏大字号下可操作', (tester) async {
      SharedPreferences.setMockInitialValues({
        'auto_sync': false,
        RecordingCategorySortPreference.preferenceKey: 'recent',
      });
      await open(
        tester,
        page: const TransactionEditorPage(initialKind: 'income'),
        size: const Size(320, 568),
        textScale: 1.4,
        brightness: Brightness.dark,
        locale: locale,
      );
      final l10n =
          AppLocalizations.of(tester.element(find.byType(RecordingHeader)));
      await tester.tap(find.byTooltip(l10n.txFlagMoreOptions));
      await tester.pumpAndSettle();
      expect(find.text(heading), findsOneWidget);
      final sort = find.byType(BeeSegmented<RecordingCategorySort>);
      expect(tester.widget<BeeSegmented<RecordingCategorySort>>(sort).value,
          RecordingCategorySort.recent);
      for (final label in [custom, frequency, recent]) {
        final choice = find.descendant(of: sort, matching: find.text(label));
        await tester.ensureVisible(choice);
        await tester.pumpAndSettle();
        expect(choice.hitTestable(), findsOneWidget);
      }
      await capture(tester, 'category-sort-${locale.toLanguageTag()}-compact');
      final byCount = find.descendant(of: sort, matching: find.text(frequency));
      await tester.ensureVisible(byCount);
      await tester.tap(byCount);
      await tester.pumpAndSettle();
      expect(tester.widget<BeeSegmented<RecordingCategorySort>>(sort).value,
          RecordingCategorySort.count);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(398, 844), const Size(320, 568)]) {
    recordingTest('更多分类选中末尾二级后完整露出，表单与键盘保持固定 $size', (tester) async {
      for (var i = 0; i < 6; i++) {
        await repo.createCategory(
            name: '补充分类$i', kind: 'expense', sortOrder: 30 + i);
      }
      final parent = await repo.createCategory(
          name: '末项父类', kind: 'expense', sortOrder: 999);
      final child = await repo.createSubCategory(
          parentId: parent, name: '末项子类', kind: 'expense', icon: 'coffee');
      await open(tester, size: size);
      final details = find.byKey(const ValueKey('recording-details'));
      final save = find.byKey(const ValueKey('recording-save'));
      final detailsRect = tester.getRect(details),
          saveRect = tester.getRect(save);
      await tester.ensureVisible(
          find.byKey(const ValueKey('recording-more-categories')));
      await tester.tap(find.byKey(const ValueKey('recording-more-categories')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.descendant(
              of: find.byType(BottomSheet), matching: find.byType(TextField)),
          '末项子类');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(RecordingSubcategoryChip, '末项子类'));
      await tester.pumpAndSettle();
      await tester.tap(find.descendant(
          of: find.byType(BottomSheet), matching: find.text('确定')));
      await tester.pumpAndSettle();
      final categoryArea =
          tester.getRect(find.byKey(const ValueKey('recording-content')));
      final selected =
          tester.getRect(find.byKey(ValueKey('recording-category-$child')));
      expect(selected.top, greaterThanOrEqualTo(categoryArea.top - .1));
      expect(selected.bottom, lessThanOrEqualTo(categoryArea.bottom + .1));
      expect(tester.getRect(details), detailsRect);
      expect(tester.getRect(save), saveRect);
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('分类末行及更多入口随高度重新排布，所有显示的格子完整可点', (tester) async {
    for (var i = 0; i < 16; i++) {
      await repo.createCategory(
          name: '补充分类$i', kind: 'expense', sortOrder: 30 + i);
    }
    await open(tester, size: const Size(398, 844), textScale: 1.4);
    final area = find.byKey(const ValueKey('recording-content'));
    final more = find.byKey(const ValueKey('recording-more-categories'));
    final tiles =
        find.descendant(of: area, matching: find.byType(RecordingCategoryTile));

    void expectCompleteRows() {
      expect(more.hitTestable(), findsOneWidget);
      final viewport = tester.getRect(area);
      for (final element in tiles.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.top, greaterThanOrEqualTo(viewport.top - .01));
        expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + .01));
      }
    }

    expectCompleteRows();
    final tallCount = tiles.evaluate().length;
    tester.view.physicalSize = const Size(398, 780);
    await tester.pumpAndSettle();
    expectCompleteRows();
    expect(tiles.evaluate().length, lessThan(tallCount));

    tester.view.physicalSize = const Size(320, 445);
    await tester.pumpAndSettle();
    expectCompleteRows();
    expect(
        find.descendant(
            of: find.byKey(const ValueKey('recording-details')),
            matching: more),
        findsOneWidget);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(BeeCategoryPicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('空白收支切换使用对应默认账户，已有金额草稿保留账户', (tester) async {
    final expenseAccount =
        await repo.createAccount(ledgerId: 1, name: '支出默认', currency: 'CNY');
    final incomeAccount =
        await repo.createAccount(ledgerId: 1, name: '收入默认', currency: 'CNY');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('default_expense_account_id', expenseAccount);
    await prefs.setInt('default_income_account_id', incomeAccount);
    await open(tester, accountsEnabled: true);
    expect(find.text('支出默认'), findsOneWidget);
    await tester.tap(find.text('收入'));
    await tester.pumpAndSettle();
    expect(find.text('收入默认'), findsOneWidget);
    expect(find.byType(BeeDialog), findsNothing);
    await tester.tap(find.text('支出'));
    await tester.pumpAndSettle();
    expect(find.text('支出默认'), findsOneWidget);
    await key(tester, '7');
    await tester.tap(find.text('收入'));
    await tester.pumpAndSettle();
    expect(find.text('支出默认'), findsOneWidget);
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '7.00');
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  recordingTest('明确选择不设置账户后，空白切换类型也不会补入默认账户', (tester) async {
    final incomeAccount =
        await repo.createAccount(ledgerId: 1, name: '收入默认', currency: 'CNY');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('default_income_account_id', incomeAccount);
    await open(tester, accountsEnabled: true);
    final l10n =
        AppLocalizations.of(tester.element(find.byType(TransactionEditorPage)));
    await tester.tap(find.text(l10n.accountNone));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.accountNone).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('收入'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.accountNone), findsOneWidget);
    expect(find.text('收入默认'), findsNothing);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(tester.takeException(), isNull);
  });

  recordingTest('账本切换取消保留草稿，确认后保留金额并按新账本本位币保存', (tester) async {
    await db.customStatement(
        "INSERT INTO ledgers (id,name,currency) VALUES(2,'美元旅行','USD')");
    await open(tester);
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '7');
    await tester.tap(find.text('日常生活'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('美元旅行'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsWidgets);
    expect(find.text('日常生活'), findsOneWidget);
    expect(await db.select(db.transactions).get(), isEmpty);
    await tester.tap(find.text('日常生活'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('美元旅行'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('美元旅行'), findsOneWidget);
    expect(find.text('USD'), findsOneWidget);
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '7.00');
    await category(tester, foodId);
    await category(tester, lunchId);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.ledgerId, 2);
    expect(saved.currencyCode, 'USD');
    expect(saved.amount, 7);
    expect(saved.nativeAmount, 7);
    expect(saved.categoryId, lunchId);
    expect(tester.takeException(), isNull);
  });

  recordingTest('双栏录入确认换账本后保留金额，左栏换账本时隔离草稿', (tester) async {
    await repo.createLedger(name: '旅行');
    await open(tester,
        size: const Size(560, 844),
        page: const TransactionEditorPage(
            initialKind: 'expense', quickAdd: true, embeddedInParallelPane: true));
    await key(tester, '7');
    await tester.tap(find.text('日常生活'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('旅行'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    final amount = find.byKey(const ValueKey('recording-amount'));
    expect(tester.widget<Text>(amount).data, '7.00');
    expect(find.text('旅行'), findsOneWidget);
    final container = ProviderScope.containerOf(
        tester.element(find.byType(TransactionEditorPage)),
        listen: false);
    container.read(currentLedgerIdProvider.notifier).state = 1;
    await tester.pumpAndSettle();
    expect(find.text('日常生活'), findsOneWidget);
    expect(tester.widget<Text>(amount).data, '0.00');
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  recordingTest('外币编辑保留原汇率快照；取消返回保留草稿', (tester) async {
    final id = await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 12,
        categoryId: lunchId,
        happenedAt: DateTime(2026, 10, 20),
        note: '原备注',
        currencyCode: 'USD',
        nativeAmount: 86.4);
    await open(tester,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            editingTransactionId: id,
            initialCategoryId: lunchId,
            initialAmount: 12,
            initialNote: '原备注',
            initialCurrencyCode: 'USD',
            initialNativeAmount: 86.4,
            initialDate: DateTime(2026, 10, 20)));
    expect(find.textContaining('≈ ¥86.40'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('recording-note')));
    await tester.enterText(find.byKey(const ValueKey('recording-note')), '新备注');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('放弃本次记账？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('新备注'), findsOneWidget);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.id, id);
    expect(saved.currencyCode, 'USD');
    expect(saved.nativeAmount, 86.4);
    expect(saved.note, '新备注');
    expect(tester.takeException(), isNull);
  });

  for (final snapshot in [12.0, 85.23456789]) {
    recordingTest('仅编辑备注保留美元历史快照 $snapshot，包括汇率为一的情况', (tester) async {
      final id = await repo.addTransaction(
          ledgerId: 1,
          type: 'expense',
          amount: 12,
          categoryId: lunchId,
          happenedAt: DateTime(2026, 10, 20),
          currencyCode: 'USD',
          nativeAmount: snapshot);
      await open(tester,
          page: TransactionEditorPage(
              initialKind: 'expense',
              editingTransactionId: id,
              initialCategoryId: lunchId,
              initialAmount: 12,
              initialCurrencyCode: 'USD',
              initialNativeAmount: snapshot,
              initialDate: DateTime(2026, 10, 20)));
      await tester.enterText(
          find.byKey(const ValueKey('recording-note')), '只改备注');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await press(tester, 'recording-save');
      await tester.pumpAndSettle();
      final row = (await db.select(db.transactions).get()).single;
      expect(row.id, id);
      expect(row.amount, 12);
      expect(row.nativeAmount, closeTo(snapshot, .00000000001));
      expect(row.note, '只改备注');
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('共享账本分类使用 Owner 镜像和二级图标，不混入个人分类', (tester) async {
    await db.customStatement(
        "UPDATE ledgers SET is_shared = 1, my_role = 'editor', sync_id = 'shared-1' WHERE id = 1");
    await db.customStatement(
        "INSERT INTO shared_ledger_categories (ledger_sync_id, sync_id, name, kind, icon, level, sort_order, updated_at) VALUES ('shared-1', 'parent', '共享餐饮', 'expense', 'restaurant', 1, 0, 1792713600)");
    await db.customStatement(
        "INSERT INTO shared_ledger_categories (ledger_sync_id, sync_id, name, kind, icon, level, parent_sync_id, sort_order, updated_at) VALUES ('shared-1', 'child', '共享午餐', 'expense', 'restaurant', 2, 'parent', 1, 1792713600)");
    await open(tester);
    expect(find.text('餐饮'), findsNothing);
    await category(tester, syntheticIdForSyncId('parent'));
    expect(find.text('共享午餐'), findsOneWidget);
    await category(tester, syntheticIdForSyncId('child'));
    await key(tester, '5');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.categoryId, isNull);
    expect(saved.categorySyncIdOverride, 'child');
    expect(tester.takeException(), isNull);
  });

  recordingTest('币种弹窗联动账户，横排标签多选与折算真实保存', (tester) async {
    final cnyAccount =
        await repo.createAccount(ledgerId: 1, name: '人民币现金', currency: 'CNY');
    final usdAccount =
        await repo.createAccount(ledgerId: 1, name: '美元现金', currency: 'USD');
    final work = await repo.createTag(name: '工作日', color: '#C99A12');
    final travel = await repo.createTag(name: '旅行', color: '#20A1A1');
    await repo.setOverride(base: 'CNY', quote: 'USD', rate: '7.2');
    await open(tester,
        accountsEnabled: true,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialAccountId: cnyAccount));
    await key(tester, '1');
    await key(tester, '0');
    await tester.tap(find.text('CNY'));
    await tester.pumpAndSettle();
    final search = find.descendant(
        of: find.byType(BottomSheet), matching: find.byType(TextField));
    await tester.enterText(search, 'USD');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('(USD)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('recording-account')));
    await tester.tap(find.byKey(const ValueKey('recording-account')));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<AccountSelector>(find.byType(AccountSelector))
            .selectedAccountId,
        isNull);
    expect(
        tester
            .widget<AccountSelector>(find.byType(AccountSelector))
            .filterCurrency,
        'USD');
    expect(find.textContaining('≈ ¥72.00'), findsOneWidget);
    await tester.ensureVisible(find.text('美元现金'));
    await tester.tap(find.text('美元现金'));
    await tester.pumpAndSettle();
    await category(tester, foodId);
    await category(tester, lunchId);
    await tester.ensureVisible(find.text('选择标签'));
    await tester.tap(find.text('选择标签'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('工作日'));
    await tester.tap(find.text('旅行'));
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    await category(tester, foodId);
    await tester.drag(
        find.byKey(const ValueKey('recording-content')), const Offset(0, 1000));
    await tester.pumpAndSettle();
    await capture(tester, 'foreign-currency-tags');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.currencyCode, 'USD');
    expect(saved.nativeAmount, 72);
    expect(saved.accountId, usdAccount);
    expect((await repo.getTagsForTransaction(saved.id)).map((tag) => tag.id),
        unorderedEquals([work, travel]));
    expect(tester.takeException(), isNull);
  });

  for (final color in <String?>['#CC6600', '80336699', null, 'not-hex']) {
    recordingTest('表单紧凑BeeTag保留真实标签全名及颜色回退 $color', (tester) async {
      const name = '一个需要保留完整语义的很长标签名称';
      final tagId = await repo.createTag(name: name, color: color);
      await open(tester,
          size: const Size(320, 568),
          textScale: 1.4,
          page: TransactionEditorPage(
              initialKind: 'expense', quickAdd: true, initialTagIds: [tagId]));
      final chip = tester.widget<BeeTag>(find.byType(BeeTag).first);
      expect(chip.compact, isTrue);
      expect(chip.tag.label, name);
      expect(chip.tag.id, '$tagId');
      final expected = color == '#CC6600'
          ? const Color(0xffcc6600)
          : color == '80336699'
              ? const Color(0x80336699)
              : Theme.of(tester.element(find.byType(BeeTag).first))
                  .colorScheme
                  .primary;
      expect(chip.tag.color, expected);
      expect(find.byTooltip(name), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('recording-tags')));
      await tester.pumpAndSettle();
      expect(find.byType(BeeTagPicker), findsOneWidget);
      expect((await db.select(db.transactions).get()), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('无账本时禁止进入记账，建账后必须选中有效账本才可继续', (tester) async {
    // 模拟旧版已存在的零账本数据库，正常删除入口不再允许删到零本。
    await db.delete(db.ledgers).go();
    const page = TransactionEditorPage(initialKind: 'expense', quickAdd: true);
    late WidgetRef entry;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        beecountCloudProviderInstance.overrideWith((ref) async => null),
      ],
      child: MaterialApp(
        locale: const Locale('zh'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(builder: (context, ref, _) {
          entry = ref;
          return Scaffold(
            body: Center(
              child: TextButton(
                  onPressed: () => page.open(context, ref),
                  child: const Text('记账')),
            ),
          );
        }),
      ),
    ));
    Future<void> attempt() async {
      await tester.tap(find.text('记账'));
      await tester.pumpAndSettle();
    }

    await attempt();
    expect(find.byType(TransactionEditorPage), findsNothing);
    expect(find.text('无可用账本，请先创建账本'), findsOneWidget);
    expect(logger.logs.last.message, contains('no_ledgers'));
    expect(await repo.getAllLedgers(), isEmpty);
    final id = await repo.createLedger(name: '新账本');
    await attempt();
    expect(find.byType(TransactionEditorPage), findsNothing);
    expect(find.text('请先选择账本'), findsOneWidget);
    expect(logger.logs.last.message, contains('ledger_missing'));
    expect(entry.read(currentLedgerIdProvider), 1);
    expect(await db.select(db.transactions).get(), isEmpty);
    entry.read(currentLedgerIdProvider.notifier).state = id;
    await attempt();
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '5');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.ledgerId, id);
    expect(saved.amount, 5);
    expect(saved.accountId, isNull);
  });

  recordingTest('录入中账本被删除，保存提示建账，保留草稿且脱敏记录', (tester) async {
    await open(tester, accountsEnabled: true);
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '6');
    await db.delete(db.ledgers).go();
    await tester.pumpAndSettle();
    final before = logger.logs.length;
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    expect(find.text('无可用账本，请先创建账本'), findsOneWidget);
    expect(find.text('保存失败，请重试'), findsNothing);
    expect(find.text('日常生活'), findsNothing);
    expect(find.text('账本不存在'), findsOneWidget);
    expect(find.text('6.00'), findsOneWidget);
    expect(await db.select(db.transactions).get(), isEmpty);
    final entry =
        logger.logs.skip(before).singleWhere((e) => e.tag == 'Recording');
    expect(entry.message, contains('no_ledgers'));
    expect(entry.message, isNot(contains('午餐')));
  });

  recordingTest('保存期间防连点，后续写入失败可重试且不重复创建账单', (tester) async {
    final failing = RetryRecordingRepository(db);
    repo = failing;
    final tagId = await repo.createTag(name: '工作日');
    await open(tester,
        page: TransactionEditorPage(
            initialKind: 'expense', quickAdd: true, initialTagIds: [tagId]));
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '8');
    await press(tester, 'recording-save');
    for (var i = 0; i < 30 && !failing.started.isCompleted; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(failing.started.isCompleted, isTrue);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('recording-save')))
            .onPressed,
        isNull);
    await tester.tap(find.byKey(const ValueKey('recording-save')),
        warnIfMissed: false);
    failing.release.complete();
    await tester.pumpAndSettle();
    expect(find.text('保存失败，请重试'), findsOneWidget);
    final log = logger.logs.lastWhere((e) => e.tag == 'Recording');
    expect(log.level, LogLevel.error);
    expect(log.toFormattedString(), contains('StateError'));
    expect(log.toFormattedString(),
        isNot(contains('Synthetic tag write failure')));
    expect(find.byType(AmountEditorSheet), findsOneWidget);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final transactions = await db.select(db.transactions).get();
    expect(transactions, hasLength(1));
    expect((await repo.getTagsForTransaction(transactions.single.id)).single.id,
        tagId);
    expect(find.text('打开记账'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('减法、除法和清空不丢分类选择', (tester) async {
    await open(tester);
    await category(tester, foodId);
    await category(tester, lunchId);
    for (final digit in ['2', '0', '-', '5']) {
      await key(tester, digit);
    }
    await press(tester, 'recording-equals');
    await tester.pump();
    await key(tester, '÷');
    await key(tester, '3');
    await press(tester, 'recording-equals');
    await tester.pump();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '5.00');
    await tester.longPress(find.byKey(const ValueKey('recording-key-⌫')));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '0.00');
    await key(tester, '0');
    await key(tester, '.');
    await key(tester, '1');
    await key(tester, '+');
    await key(tester, '0');
    await key(tester, '.');
    await key(tester, '2');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    expect((await db.select(db.transactions).get()).single.amount, .3);
    expect(tester.takeException(), isNull);
  });

  recordingTest('收入负结果退格后保留符号并提示实际入账，直接保存为正数', (tester) async {
    await open(tester,
        page:
            const TransactionEditorPage(initialKind: 'income', quickAdd: true));
    await category(tester, incomeId);
    final hint = find.text('实际入账：¥7.00');
    for (final token in '5-12'.split('')) {
      await key(tester, token);
    }
    expect(hint, findsOneWidget);
    await key(tester, '+');
    expect(find.text('-7.00 +'), findsOneWidget);
    expect(hint, findsOneWidget);
    await key(tester, '⌫');
    expect(find.text('-7.00'), findsOneWidget);
    expect(hint, findsOneWidget);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();

    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.type, 'income');
    expect(saved.categoryId, incomeId);
    expect(saved.currencyCode, 'CNY');
    expect(saved.amount, 7);
    expect(saved.nativeAmount, 7);
  });

  recordingTest('负数继续连算，零和正数恢复原计算提示', (tester) async {
    await open(tester);
    for (final token in '5-12+⌫+'.split('')) {
      await key(tester, token);
    }
    expect(find.text('实际入账：¥7.00'), findsOneWidget);
    await key(tester, '7');
    expect(find.text('= 0.00'), findsOneWidget);
    expect(find.textContaining('实际入账'), findsNothing);
    await key(tester, '⌫');
    await key(tester, '2');
    await key(tester, '0');
    expect(find.text('-7.00 + 20'), findsOneWidget);
    expect(find.text('= 13.00'), findsOneWidget);
    expect(find.textContaining('实际入账'), findsNothing);
  });

  for (final (locale, hint) in [
    (const Locale('zh'), '实际入账：¥7.00'),
    (const Locale('zh', 'TW'), '實際入帳：¥7.00'),
    (const Locale('en'), 'Recorded amount: ¥7.00'),
  ]) {
    recordingTest('小屏负数显示实际入账金额 $locale', (tester) async {
      await open(tester, size: const Size(320, 568), locale: locale);
      for (final token in '5-12+⌫'.split('')) {
        await key(tester, token);
      }
      expect(find.text(hint).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('小屏外币负数同时显示实际入账金额和本位币折算', (tester) async {
    await open(tester,
        size: const Size(320, 568),
        textScale: 1.4,
        page: const TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialAmount: 5,
            initialCurrencyCode: 'USD',
            initialNativeAmount: 36));
    for (final token in '-12+⌫'.split('')) {
      await key(tester, token);
    }
    expect(find.text(r'实际入账：US$7.00').hitTestable(), findsOneWidget);
    expect(find.text('≈ ¥50.40').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final scenario in [
    (name: '默认无安全区284键盘', safeTop: 0.0, insets: 284.0),
    (name: '顶部安全区20+284键盘', safeTop: 20.0, insets: 284.0),
    (name: '真实Android状态栏31+284键盘', safeTop: 31.0, insets: 284.0),
    (name: '无安全区300更高键盘', safeTop: 0.0, insets: 300.0),
  ]) {
    recordingTest('小屏外币负数打开备注键盘不溢出且保留实际入账、折算与保存按钮 ${scenario.name}',
        (tester) async {
      await open(tester,
          size: const Size(320, 568),
          safeTop: scenario.safeTop,
          textScale: 1.4,
          page: TransactionEditorPage(
              initialKind: 'expense',
              quickAdd: true,
              initialCategoryId: foodId,
              initialAmount: 5,
              initialCurrencyCode: 'USD',
              initialNativeAmount: 36));
      for (final token in '-12'.split('')) {
        await key(tester, token);
      }
      await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = FakeViewPadding(bottom: scenario.insets);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();

      final noteField = find.byKey(const ValueKey('recording-note'));
      expect(tester.widget<TextField>(noteField).focusNode!.hasFocus, isTrue);
      await tester.enterText(noteField, '小屏外币备注');
      await tester.pump();
      expect(tester.widget<TextField>(noteField).controller!.text, '小屏外币备注');

      final save = find.byKey(const ValueKey('recording-save'));
      final saveRect = tester.getRect(save);
      expect(saveRect.bottom, lessThanOrEqualTo(568 - scenario.insets));
      expect(save.hitTestable(), findsOneWidget);

      expect(find.text(r'实际入账：US$7.00').hitTestable(), findsOneWidget);
      final conversion = find.byKey(const ValueKey('recording-conversion'));
      expect(find.text('≈ 50.40 CNY').hitTestable(), findsOneWidget);
      expect(conversion.hitTestable(), findsOneWidget);

      await tester.tap(conversion);
      await tester.pumpAndSettle();
      expect(find.byType(BeeDialog), findsOneWidget);
      await tester.tap(find.text('取消'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  recordingTest('小屏 JPY 账本录入 CNY 负数打开备注键盘时保留可区分的本位币代码', (tester) async {
    await db
        .customStatement("UPDATE ledgers SET currency = 'JPY' WHERE id = 1");
    await open(tester,
        size: const Size(320, 568),
        safeTop: 20,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialCategoryId: foodId,
            initialAmount: 5,
            initialCurrencyCode: 'CNY',
            initialNativeAmount: 100));
    for (final token in '-12'.split('')) {
      await key(tester, token);
    }
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 284);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(find.text('实际入账：¥7.00').hitTestable(), findsOneWidget);
    final conversionValue =
        find.byKey(const ValueKey('recording-conversion-value'));
    expect(find.text('≈ 140.00 JPY').hitTestable(), findsOneWidget);
    expect(tester.widget<Text>(conversionValue).overflow, TextOverflow.visible);
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(568 - 284));
    expect(tester.takeException(), isNull);
  });

  recordingTest('小屏英文缺失汇率与负数同显打开备注键盘零溢出且右箭头完整', (tester) async {
    await open(tester,
        size: const Size(320, 568),
        safeTop: 20,
        textScale: 1.4,
        locale: const Locale('en'),
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialCategoryId: foodId,
            initialAmount: 5,
            initialCurrencyCode: 'USD',
            initialNativeAmount: 0));
    for (final token in '-12'.split('')) {
      await key(tester, token);
    }
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 284);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(
        find.text(r'Recorded amount: US$7.00').hitTestable(), findsOneWidget);
    final rateValue = find.byKey(const ValueKey('recording-conversion-value'));
    expect(find.text('Rate CNY').hitTestable(), findsOneWidget);
    expect(tester.widget<Text>(rateValue).overflow, TextOverflow.visible);
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(568 - 284));
    expect(
        find
            .byKey(const ValueKey('recording-conversion-chevron'))
            .hitTestable(),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('小屏外币转账负数打开备注键盘零溢出且保存按钮完整可见', (tester) async {
    final usdFrom =
        await repo.createAccount(ledgerId: 1, name: '美元储蓄', currency: 'USD');
    final usdTo =
        await repo.createAccount(ledgerId: 1, name: '美元钱包', currency: 'USD');
    await repo.setOverride(base: 'CNY', quote: 'USD', rate: '7.2');
    await open(tester,
        size: const Size(320, 568),
        safeTop: 20,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'transfer',
            initialAccountId: usdFrom,
            initialToAccountId: usdTo,
            initialAmount: 5));
    for (final token in '-12'.split('')) {
      await key(tester, token);
    }
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 284);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(find.text(r'实际入账：US$7.00').hitTestable(), findsOneWidget);
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(568 - 284));
    expect(save.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('小屏外币超大精度异常金额打开备注键盘同显实际入账与折算零溢出', (tester) async {
    await repo.setOverride(base: 'CNY', quote: 'USD', rate: '7.2');
    await open(tester,
        size: const Size(320, 568),
        safeTop: 20,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialCategoryId: foodId,
            initialCurrencyCode: 'USD',
            initialAmount: 0,
            initialNativeAmount: 0));
    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 284);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(find.text(r'实际入账：US$9007199254740992.00').hitTestable(),
        findsOneWidget);
    final expectedConverted =
        '≈ ${(9007199254740992.0 * 7.2).toStringAsFixed(2)} CNY';
    expect(find.text(expectedConverted).hitTestable(), findsOneWidget);
    expect(
        tester
            .widget<Text>(
                find.byKey(const ValueKey('recording-conversion-value')))
            .overflow,
        TextOverflow.visible);
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.getRect(save).bottom, lessThanOrEqualTo(568 - 284));
    expect(tester.takeException(), isNull);
  });

  recordingTest('短屏含上下安全区展开备注并收起键盘后录入精度异常外币仍零溢出', (tester) async {
    await repo.setOverride(base: 'CNY', quote: 'USD', rate: '7.2');
    await open(tester,
        size: const Size(360, 568),
        safeTop: 24,
        safeBottom: 48,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialCategoryId: foodId,
            initialCurrencyCode: 'USD',
            initialAmount: 0,
            initialNativeAmount: 0));
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    expect(find.byKey(const ValueKey('recording-note')), findsOneWidget);
    expect(find.text(r'实际入账：US$9007199254740992.00').hitTestable(),
        findsOneWidget);
    final expectedConverted =
        '≈ ${(9007199254740992.0 * 7.2).toStringAsFixed(2)} CNY';
    expect(find.text(expectedConverted).hitTestable(), findsOneWidget);
    expect(find.byKey(const ValueKey('recording-save')).hitTestable(),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('超短屏本位币展开备注并收起键盘后录入精度异常金额仍零溢出', (tester) async {
    await open(tester,
        size: const Size(320, 480),
        safeTop: 20,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense', quickAdd: true, initialCategoryId: foodId));
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    expect(
        find.text('实际入账：¥9007199254740992.00').hitTestable(), findsOneWidget);
    expect(find.byKey(const ValueKey('recording-save')).hitTestable(),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('超短屏含上下安全区且备注收起时录入精度异常金额仍零溢出', (tester) async {
    await open(tester,
        size: const Size(320, 480),
        safeTop: 24,
        safeBottom: 32,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense', quickAdd: true, initialCategoryId: foodId));
    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    expect(
        find.text('实际入账：¥9007199254740992.00').hitTestable(), findsOneWidget);
    expect(find.byKey(const ValueKey('recording-save')).hitTestable(),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('436px 临界高度展开备注录入精度异常金额零溢出，精度归零表达式不误提示入账', (tester) async {
    // 360×522 含 safeTop=40（扣除 46px Header 后 RecordingFrame 恰为 436px）
    await open(tester,
        size: const Size(360, 522),
        safeTop: 40,
        textScale: 1.4,
        page: TransactionEditorPage(
            initialKind: 'expense', quickAdd: true, initialCategoryId: foodId));
    await tester.tap(find.byKey(const ValueKey('recording-note-compact')));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    for (final digit in '9007199254740992'.split('')) {
      await key(tester, digit);
    }
    await key(tester, '-');
    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    // 精度舍入归零且保存按钮禁用时，不提示“实际入账：¥0.00”
    expect(find.textContaining('实际入账'), findsNothing);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('recording-save')))
            .onPressed,
        isNull);

    // 清空后输入 9007199254740993，临界 436px 高度触发紧缩零溢出
    await tester.longPress(find.byKey(const ValueKey('recording-key-⌫')));
    await tester.pumpAndSettle();
    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    expect(
        find.text('实际入账：¥9007199254740992.00').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('VND 账本超大整数超出 double 精度时保存前展示实际入账值并与落库一致', (tester) async {
    await db
        .customStatement("UPDATE ledgers SET currency = 'VND' WHERE id = 1");
    await open(tester);
    await category(tester, foodId);
    await category(tester, lunchId);
    for (final digit in '9007199254740993'.split('')) {
      await key(tester, digit);
    }
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '9007199254740993.00');
    expect(find.text('实际入账：₫9007199254740992.00'), findsOneWidget);

    await press(tester, 'recording-save');
    await tester.pumpAndSettle();

    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.currencyCode, 'VND');
    expect(saved.amount, 9007199254740992.0);
    expect(saved.nativeAmount, 9007199254740992.0);
    expect(tester.takeException(), isNull);
  });

  recordingTest('VND 账本保存并读回完整的 13 位金额', (tester) async {
    await db
        .customStatement("UPDATE ledgers SET currency = 'VND' WHERE id = 1");
    await open(tester);
    await category(tester, foodId);
    await category(tester, lunchId);
    for (final digit in '1234567890123'.split('')) {
      await key(tester, digit);
    }
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();

    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.currencyCode, 'VND');
    expect(saved.amount, 1234567890123);
    expect(saved.nativeAmount, 1234567890123);
  });

  recordingTest('运算溢出时禁止保存，退格后可恢复', (tester) async {
    await open(tester,
        page: const TransactionEditorPage(
            initialKind: 'expense', initialAmount: 1e308, quickAdd: true));
    await category(tester, foodId);
    await category(tester, lunchId);
    final save = find.byKey(const ValueKey('recording-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    await key(tester, '×');
    await key(tester, '9');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await key(tester, '⌫');
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  recordingTest('超大乘积在锁定态保留指数展示，退格进入编辑时展开为十进制并逐位退格', (tester) async {
    await open(tester);
    for (final token in '100000000000×100000000000+'.split('')) {
      await key(tester, token);
    }
    expect(find.text('1e+22 +'), findsOneWidget);
    expect(find.text('= 1e+22'), findsOneWidget);
    await key(tester, '⌫');
    expect(find.text('10000000000000000000000.00'), findsOneWidget);
    await key(tester, '⌫');
    expect(find.text('1000000000000000000000.00'), findsOneWidget);
    await key(tester, '+');
    expect(find.text('1e+21 +'), findsOneWidget);
    expect(find.text('= 1e+21'), findsOneWidget);
  });

  recordingTest('计算器切换运算符不归零、退格删除运算符及显式输入 0 与小数点补全', (tester) async {
    String amountText() => tester
        .widget<Text>(find.byKey(const ValueKey('recording-amount')))
        .data!;
    bool saveEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('recording-save')))
            .onPressed !=
        null;

    await open(tester);
    await category(tester, foodId);
    await category(tester, lunchId);

    // 1. 输入 12 ×：不补假 0，提示 = 12.00，保存按钮保持可用
    await key(tester, '1');
    await key(tester, '2');
    await key(tester, '×');
    expect(amountText(), '12.00 ×');
    expect(find.text('= 12.00'), findsOneWidget);
    expect(saveEnabled(), isTrue);

    // 2. 未输入右操作数直接切换运算符：不把 12 × 0 算成 0
    await key(tester, '+');
    expect(amountText(), '12.00 +');
    expect(find.text('= 12.00'), findsOneWidget);
    await key(tester, '÷');
    expect(amountText(), '12.00 ÷');
    await key(tester, '×');
    expect(amountText(), '12.00 ×');

    // 3. 显式输入 0 参与乘法：12 × 0 = 0，保存禁用；退格后恢复 12.00 × 与保存可用
    await key(tester, '0');
    expect(amountText(), '12.00 × 0');
    expect(find.text('= 0.00'), findsOneWidget);
    expect(saveEnabled(), isFalse);
    await key(tester, '⌫');
    expect(amountText(), '12.00 ×');
    expect(find.text('= 12.00'), findsOneWidget);
    expect(saveEnabled(), isTrue);

    // 4. 输入右操作数 3 后连续退格：删右操作数 -> 删运算符 -> 删左操作数
    await key(tester, '3');
    expect(amountText(), '12.00 × 3');
    await key(tester, '⌫');
    expect(amountText(), '12.00 ×');
    await key(tester, '⌫');
    expect(amountText(), '12.00');
    await key(tester, '⌫');
    expect(amountText(), '1.00');

    // 5. 空右操作数直接按小数点自动补全 0.，如 1 + .5 = 1.5
    await key(tester, '+');
    await key(tester, '.');
    expect(amountText(), '1.00 + 0.');
    await key(tester, '5');
    expect(amountText(), '1.00 + 0.5');
    expect(find.text('= 1.50'), findsOneWidget);

    // 6. 悬空运算符直接保存：先等号收敛为 1.5，再按 × 悬空直接点保存仍存 1.5
    await press(tester, 'recording-equals');
    await tester.pump();
    expect(amountText(), '1.5');
    await key(tester, '×');
    expect(amountText(), '1.50 ×');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();

    final saved = await db.select(db.transactions).get();
    expect(saved, hasLength(1));
    expect(saved.single.amount, 1.5);
    expect(tester.takeException(), isNull);
  });

  recordingTest('编辑已有金额输入运算符后退格还原不触发放弃草稿弹窗', (tester) async {
    await open(tester,
        page: TransactionEditorPage(
          initialCategoryId: foodId,
          initialKind: 'expense',
          initialAmount: 12.5,
          quickAdd: true,
        ));
    await key(tester, '×');
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '12.50 ×');
    await key(tester, '⌫');
    expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('recording-amount')))
            .data,
        '12.5');
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('打开记账'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('二级分类自定义图片使用真实图片，缺失图片可回退', (tester) async {
    final temporary = Directory.systemTemp.createTempSync('beecount-v4-icon-');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => temporary.path);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      if (temporary.existsSync()) temporary.deleteSync(recursive: true);
    });
    final icons = Directory('${temporary.path}/custom_icons')..createSync();
    File('assets/logo2.png').copySync('${icons.path}/lunch.png');
    await db.customStatement(
        "UPDATE categories SET icon_type = 'custom', custom_icon_path = 'custom_icons/lunch.png' WHERE id = ?",
        [lunchId]);
    await open(tester);
    await category(tester, foodId);
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final tile = find.byKey(ValueKey('recording-category-$lunchId'));
    expect(find.descendant(of: tile, matching: find.byType(Image)),
        findsOneWidget);
    final raw = find.descendant(of: tile, matching: find.byType(RawImage));
    for (var frame = 0;
        frame < 20 &&
            (raw.evaluate().isEmpty ||
                tester.widget<RawImage>(raw).image == null);
        frame++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      });
      await tester.pump();
    }
    expect(tester.widget<RawImage>(raw).image, isNotNull);
    await category(tester, lunchId);
    await capture(tester, 'custom-category-image');
    await db.customStatement(
        "UPDATE categories SET custom_icon_path = 'custom_icons/missing.png' WHERE id = ?",
        [lunchId]);
    ProviderScope.containerOf(tester.element(find.byType(AmountEditorSheet)))
        .invalidate(
            recordingCategoriesProvider((ledgerId: 1, kind: 'expense')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    final fallback = find.descendant(
        of: tile,
        matching: find
            .byWidgetPredicate((w) => w is BeeLineIcon && w.name == 'Shapes'));
    for (var frame = 0; frame < 10 && fallback.evaluate().isEmpty; frame++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      });
      await tester.pump();
    }
    expect(fallback, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final size in [const Size(398, 844), const Size(320, 568)]) {
    for (final scale in [1.0, 1.4]) {
      recordingTest('折算金额与箭头固定右侧 $size 字号$scale', (tester) async {
        await open(tester,
            size: size,
            textScale: scale,
            page: TransactionEditorPage(
                initialKind: 'expense',
                quickAdd: true,
                initialCategoryId: foodId,
                initialAmount: 12,
                initialCurrencyCode: 'USD',
                initialNativeAmount: 85.2));
        final summary = find.byKey(const ValueKey('recording-conversion'));
        final value = find.byKey(const ValueKey('recording-conversion-value'));
        final arrow =
            find.byKey(const ValueKey('recording-conversion-chevron'));
        void aligned() {
          expect(tester.getRect(arrow).right,
              closeTo(tester.getRect(summary).right, .1));
          expect(tester.getRect(value).right,
              closeTo(tester.getRect(arrow).left - 4, .1));
        }

        aligned();
        expect(find.text('≈ ¥85.20'), findsOneWidget);
        await tester.tap(summary);
        await tester.pumpAndSettle();
        final rate = find.descendant(
            of: find.byType(BeeDialog), matching: find.byType(TextField));
        await tester.enterText(rate, '71000');
        await tester.pump();
        await tester.tap(find.text('确定'));
        await tester.pumpAndSettle();
        expect(find.text('≈ ¥852000.00'), findsOneWidget);
        aligned();
        expect(tester.takeException(), isNull);
      });
    }
  }

  recordingTest('缺失汇率阻止写入，可在弹窗补汇率继续保存', (tester) async {
    await open(tester,
        page: TransactionEditorPage(
            initialKind: 'expense',
            quickAdd: true,
            initialCategoryId: foodId,
            initialAmount: 10,
            initialCurrencyCode: 'USD',
            initialNativeAmount: 0));
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    expect(await db.select(db.transactions).get(), isEmpty);
    final hint = find.text('请手动填写本笔汇率后保存').first;
    await tester.ensureVisible(hint);
    await tester.tap(hint);
    await tester.pumpAndSettle();
    final rate = find.descendant(
        of: find.byType(BeeDialog), matching: find.byType(TextField));
    for (final invalid in ['0', '-1', 'NaN', 'Infinity']) {
      await tester.enterText(rate, invalid);
      await tester.pump();
      expect(
          tester
              .widget<FilledButton>(find.widgetWithText(FilledButton, '确定'))
              .onPressed,
          isNull);
      expect(find.text('请输入大于 0 的有效汇率'), findsOneWidget);
      expect(await db.select(db.transactions).get(), isEmpty);
    }
    await tester.enterText(rate, '7.2');
    await tester.pump();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.textContaining('≈ ¥72.00'), findsOneWidget);
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.amount, 10);
    expect(saved.nativeAmount, 72);
    expect(saved.currencyCode, 'USD');
    expect(tester.takeException(), isNull);
  });

  recordingTest('原有默认入口直接进入新版完整记账并保存二级分类', (tester) async {
    await open(tester,
        page: const TransactionEditorPage(initialKind: 'expense'));
    expect(find.byKey(const ValueKey('recording-amount')), findsOneWidget);
    await category(tester, foodId);
    await category(tester, lunchId);
    await key(tester, '8');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.amount, 8);
    expect(saved.categoryId, lunchId);
    expect(find.text('打开记账'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  recordingTest('大量二级分类限高自适应，内部滚动可选末项且保存区不移动', (tester) async {
    var lastId = lunchId;
    for (var i = 0; i < 16; i++) {
      lastId = await repo.createSubCategory(
          parentId: foodId, name: '子类$i', kind: 'expense', icon: 'restaurant');
    }
    await open(tester);
    final save = find.byKey(const ValueKey('recording-save'));
    final bottom = tester.getBottomRight(save).dy;
    await category(tester, foodId);
    final scroll = find.byKey(const ValueKey('recording-subcategories-scroll'));
    expect(tester.getSize(scroll).height, 154);
    await tester.drag(scroll, const Offset(0, -500));
    await tester.pumpAndSettle();
    final last = find.byKey(ValueKey('recording-category-$lastId'));
    await tester.tap(last);
    await tester.pumpAndSettle();
    expect(tester.getBottomRight(save).dy, bottom);
    await key(tester, '1');
    await press(tester, 'recording-save');
    await tester.pumpAndSettle();
    final saved = (await db.select(db.transactions).get()).single;
    expect(saved.categoryId, lastId);
    expect(tester.takeException(), isNull);
  });

  for (final skin in ['none', 'anniversary', 'anniv_cake']) {
    recordingTest('整页皮肤 $skin 可以透过键盘间隙，固定保存区仍可操作', (tester) async {
      await open(tester, skin: skin);
      final dock = find.byKey(const ValueKey('recording-dock'));
      final material = tester.widget<Material>(
          find.ancestor(of: dock, matching: find.byType(Material)).first);
      expect(material.color, Colors.transparent, reason: '不再用实色画布遮住整页动态背景');
      final save = find.byKey(const ValueKey('recording-save'));
      final before = tester.getRect(save);
      await category(tester, foodId);
      await category(tester, lunchId);
      await key(tester, '1');
      expect(tester.getRect(save), before);
      await press(tester, 'recording-save');
      await tester.pumpAndSettle();
      expect((await repo.getTransactionsByLedger(1)).single.amount, 1);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(390, 844), const Size(320, 568)]) {
    recordingTest('键盘与保存固定底部，分类展开和滚动不移动 $size', (tester) async {
      await open(tester, size: size);
      final save = find.byKey(const ValueKey('recording-save'));
      final keypad = find.byKey(const ValueKey('recording-key-7'));
      final bottom = tester.getBottomRight(save).dy;
      final keypadY = tester.getCenter(keypad).dy;
      expect(bottom, closeTo(size.height - 12, .01));
      await category(tester, foodId);
      await tester.drag(find.byKey(const ValueKey('recording-content')),
          const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(save).dy, bottom);
      expect(tester.getCenter(keypad).dy, keypadY);
      final note = find.byKey(ValueKey(
          size.height < 720 ? 'recording-note-compact' : 'recording-note'));
      await tester.ensureVisible(note);
      await tester.tap(note);
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 1);
      await tester.pumpAndSettle();
      expect(keypad, findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(keypad, findsNothing);
      expect(
          tester.getBottomRight(save).dy, closeTo(size.height - 250 - 12, .01));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(keypad, findsOneWidget);
      expect(tester.getBottomRight(save).dy, bottom);
      expect(tester.takeException(), isNull);
    });
  }

  for (final profile in [
    (size: const Size(375, 667), scale: 1.0),
    (size: const Size(320, 568), scale: 1.0),
    (size: const Size(375, 667), scale: 1.4),
    (size: const Size(320, 568), scale: 1.4)
  ]) {
    final size = profile.size;
    recordingTest('短屏含安全区 $size 字号${profile.scale}：金额常驻及快捷入口可达',
        (tester) async {
      await open(tester,
          size: size,
          safeTop: 20,
          accountsEnabled: true,
          textScale: profile.scale);
      await key(tester, '3');
      await key(tester, '2');
      await category(tester, foodId);
      if (find.byType(BeeCategoryPicker).evaluate().isNotEmpty) {
        expect(find.widgetWithText(RecordingSubcategoryChip, '午餐'),
            findsOneWidget);
        await tester.tap(find.descendant(
            of: find.byType(BeeCategoryPicker), matching: find.text('取消')));
        await tester.pumpAndSettle();
      }
      final amount = find.byKey(const ValueKey('recording-amount'));
      final amountRect = tester.getRect(amount);
      final area = find.byKey(const ValueKey('recording-content'));
      await tester.drag(area, const Offset(0, -140));
      await tester.pumpAndSettle();
      expect(tester.getRect(amount), amountRect);
      expect(amountRect.top, greaterThanOrEqualTo(64));
      expect(amountRect.bottom, lessThan(tester.getRect(area).top));
      await capture(tester,
          'short-${size.width.toInt()}x${size.height.toInt()}-${profile.scale}-initial');
      final save = find.byKey(const ValueKey('recording-save'));
      final bottom = tester.getBottomRight(save).dy;
      final date = find.byKey(const ValueKey('recording-date'));
      await tester.ensureVisible(date);
      await tester.pumpAndSettle();
      expect(tester.getBottomRight(save).dy, bottom);
      await capture(tester,
          'short-${size.width.toInt()}x${size.height.toInt()}-${profile.scale}-metadata');
      await tester.tap(date);
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [const Size(398, 844), const Size(320, 568)]) {
    recordingTest('暗黑模式三种记账类型与金额区分离 $size', (tester) async {
      await open(tester,
          size: size, brightness: Brightness.dark, accountsEnabled: true);
      final header = find.byType(RecordingHeader);
      final labels = ['支出', '收入', '转账'];
      for (final label in labels) {
        await tester
            .tap(find.descendant(of: header, matching: find.text(label)));
        await tester.pumpAndSettle();
        final amount = find.byKey(const ValueKey('recording-amount'));
        expect(tester.getTopLeft(amount).dy - tester.getBottomLeft(header).dy,
            greaterThanOrEqualTo(8),
            reason: '$label 顶部必须保留独立间距');
        expect(
            tester
                .getBottomRight(find.byKey(const ValueKey('recording-save')))
                .dy,
            lessThanOrEqualTo(size.height));
        await capture(tester, 'header-gap-${size.width.toInt()}-$label');
        expect(tester.takeException(), isNull);
      }
    });
  }

  for (final config in [
    (name: 'light', size: const Size(390, 844), brightness: Brightness.light),
    (name: 'dark', size: const Size(390, 844), brightness: Brightness.dark),
    (name: 'compact', size: const Size(320, 568), brightness: Brightness.light),
  ]) {
    recordingTest('布局与滚轮日期 ${config.name}', (tester) async {
      await open(tester, size: config.size, brightness: config.brightness);
      await key(tester, '3');
      await key(tester, '2');
      await capture(tester, '${config.name}-unselected');
      await category(tester, foodId);
      await capture(tester, '${config.name}-subcategory');
      await category(tester, foodId);
      await tester.drag(find.byKey(const ValueKey('recording-content')),
          const Offset(0, 1000));
      await tester.pumpAndSettle();
      await capture(tester, config.name);
      final date = find.byKey(const ValueKey('recording-date'));
      await tester.ensureVisible(date);
      await tester.tap(date);
      await tester.pumpAndSettle();
      expect(find.byType(ListWheelScrollView), findsWidgets);
      await capture(tester, '${config.name}-date');
      expect(tester.takeException(), isNull);
    });
  }
}
