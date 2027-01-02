import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:beecount/cloud/sync_service.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/category/category_edit_page.dart';
import 'package:beecount/pages/category/category_manage_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/theme.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CategoryPicker extends FilePicker {
  String? path;
  @override
  Future<FilePickerResult?> pickFiles(
          {String? dialogTitle,
          String? initialDirectory,
          FileType type = FileType.any,
          List<String>? allowedExtensions,
          Function(FilePickerStatus)? onFileLoading,
          bool allowCompression = true,
          int compressionQuality = 30,
          bool allowMultiple = false,
          bool withData = false,
          bool withReadStream = false,
          bool lockParentWindow = false,
          bool readSequential = false}) async =>
      path == null
          ? null
          : FilePickerResult([
              PlatformFile(
                  name: path!.split('/').last,
                  path: path,
                  size: File(path!).lengthSync())
            ]);
}

class _RetryCategories extends LocalRepository {
  _RetryCategories(super.db);
  bool fail = false;
  @override
  Future<List<Category>> getSubCategories(int parentId) async {
    if (fail) throw StateError('Synthetic child load failure');
    return super.getSubCategories(parentId);
  }
}

class _DelayedCategorySort extends LocalRepository {
  _DelayedCategorySort(super.db);
  final release = Completer<void>();
  int writes = 0;
  @override
  Future<void> updateCategorySortOrders(
      List<({int id, int sortOrder})> updates) async {
    if (writes++ == 0) await release.future;
    await super.updateCategorySortOrders(updates);
  }
}

class _FailOnceCategorySort extends LocalRepository {
  _FailOnceCategorySort(super.db);
  bool fail = true;
  @override
  Future<void> updateCategorySortOrders(
      List<({int id, int sortOrder})> updates) async {
    if (fail) {
      fail = false;
      throw StateError('Synthetic sort write failure');
    }
    await super.updateCategorySortOrders(updates);
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    FilePicker.platform = _CategoryPicker();
  });
  late BeeDatabase db;
  late LocalRepository repo;
  late ProviderContainer container;
  late FilePicker oldPicker;
  late _CategoryPicker picker;
  late Directory owned;
  ProviderContainer makeContainer() => ProviderContainer(overrides: [
        databaseProvider.overrideWithValue(db),
        repositoryProvider.overrideWithValue(repo),
        currentLedgerIdProvider.overrideWith((ref) => 1),
        syncServiceProvider.overrideWithValue(LocalOnlySyncService()),
      ]);
  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = LocalRepository(db);
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'生活','CNY')");
    container = makeContainer();
    oldPicker = FilePicker.platform;
    picker = _CategoryPicker();
    FilePicker.platform = picker;
    owned =
        await Directory.systemTemp.createTemp('beecount-category-management-');
  });
  tearDown(() async {
    FilePicker.platform = oldPicker;
    container.dispose();
    await db.close();
    await owned.delete(recursive: true);
  });
  Future<void> ready(WidgetTester tester, Finder target) async {
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 20));
      if (target.evaluate().isNotEmpty) {
        await tester.pump(const Duration(milliseconds: 300));
        return;
      }
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    expect(target, findsWidgets);
  }

  Future<void> open(WidgetTester tester,
      {int tab = 0,
      Locale locale = const Locale('zh'),
      Size size = const Size(398, 844),
      Brightness brightness = Brightness.light,
      ThemeData? theme,
      double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: theme ?? beeTheme(brightness: brightness),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(textScale)),
                child: child!),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CategoryManagePage(initialTabIndex: tab))));
    await ready(tester, find.byType(BeeCategoryManagementList));
    await tester.pumpAndSettle();
  }

  AppLocalizations strings(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(CategoryManagePage)));
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  }

  Future<void> tools(WidgetTester tester) async {
    await tester.tap(find.byTooltip(strings(tester).commonMore));
    await ready(tester, find.byType(BeeDialog));
  }

  Future<void> choose(WidgetTester tester, String text) async {
    await tester.tap(
        find.descendant(of: find.byType(BeeDialog), matching: find.text(text)));
    await tester.pumpAndSettle();
  }

  Future<void> startSorting(WidgetTester tester) async {
    await tools(tester);
    await choose(tester, strings(tester).categoryDetailSortTitle);
  }

  for (final locale in [
    const Locale('zh'),
    const Locale('zh', 'TW'),
    const Locale('en')
  ]) {
    testWidgets('小屏深色大字体下行尾加号打开原表单并可取消 $locale', (tester) async {
      final parent =
          await repo.createCategory(name: 'Groceries', kind: 'expense');
      await repo.createSubCategory(
          name: 'Coffee', kind: 'expense', parentId: parent);
      await open(tester,
          locale: locale,
          brightness: Brightness.dark,
          size: const Size(320, 568),
          textScale: 1.4);
      final l = strings(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      await tester.tap(find.byKey(ValueKey('category-add-$parent')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 250);
      addTearDown(tester.view.resetViewInsets);
      await tester.enterText(find.byType(TextFormField), 'Tea');
      await tester.pumpAndSettle();
      expect(
          tester
              .getBottomRight(find.widgetWithText(BeeButton, l.commonSave))
              .dy,
          lessThanOrEqualTo(318));
      expect(tester.takeException(), isNull);
      expect(find.byType(CategoryEditPage), findsOneWidget);
      await tester.tap(find.byType(BeeBackButton));
      await tester.pumpAndSettle();
      expect(await repo.getSubCategories(parent), hasLength(1));
      await close(tester);
    });
  }

  testWidgets('行尾加号打开原新建页并预填零子项父分类，双击保存只新增一次且旧账不变', (tester) async {
    final root = await repo.createCategory(
        name: '餐饮', kind: 'expense', icon: 'restaurant');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        categoryId: root,
        amount: 18,
        happenedAt: DateTime(2026));
    final before = await repo.getTransactionsByLedger(1);
    await open(tester);
    final l = strings(tester);
    final add = find.byKey(ValueKey('category-add-$root'));
    expect(find.textContaining('一级'), findsNothing);
    expect(find.textContaining('二级'), findsNothing);
    expect(tester.getSize(add).width, greaterThanOrEqualTo(44));
    await tester.tap(add);
    await tester.pumpAndSettle();
    final editor =
        tester.widget<CategoryEditPage>(find.byType(CategoryEditPage));
    expect(editor.kind, 'expense');
    expect(editor.parentCategory?.id, root);
    expect(find.text(l.categoryNewTitle), findsOneWidget);
    expect(
        tester.widget<BeeToggleRow>(find.byType(BeeToggleRow)).value, isTrue);
    expect(find.byType(BeeCategoryIconEditor), findsOneWidget);
    expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue);
    await tester.enterText(find.byType(TextFormField), '早餐');
    await tester.pump();
    final save = find.text(l.commonSave);
    await tester.tap(save);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final rows = await repo.getSubCategories(root);
    expect(rows.single.name, '早餐');
    expect(rows.single.sortOrder, 0);
    expect(await repo.getTransactionsByLedger(1), before);
    expect(find.byType(CategoryEditPage), findsNothing);
    expect(find.text('早餐'), findsOneWidget);
    expect(find.textContaining('二级'), findsNothing);
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '午餐');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(
        (await repo.getSubCategories(root)).map((c) => c.name), ['早餐', '午餐']);
    await tester.tap(find.text(l.categoryDetailSortTitle));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l.categorySortDown).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.commonSave));
    await tester.pumpAndSettle();
    expect(
        (await repo.getSubCategories(root)).map((c) => c.name), ['午餐', '早餐']);
    expect(await repo.getTransactionsByLedger(1), before);
    await close(tester);
  });

  for (final brightness in Brightness.values) {
    testWidgets('新子分类在 $brightness 下用当前主题色短暂定位，结束后仍展开', (tester) async {
      final theme = brightness == Brightness.light
          ? BeeTheme.lightTheme()
          : BeeTheme.darkTheme();
      final root = await repo.createCategory(name: '餐饮', kind: 'expense');
      await repo.createSubCategory(parentId: root, name: '午餐', kind: 'expense');
      await open(tester, theme: theme);
      final l = strings(tester);
      await tester.tap(find.byKey(ValueKey('category-add-$root')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '早餐');
      await tester.tap(find.text(l.commonSave));
      await tester.pumpAndSettle();

      Color? chipColor(String name) => tester
          .widget<Material>(find
              .ancestor(of: find.text(name), matching: find.byType(Material))
              .first)
          .color;
      final soft = BeeCardTheme.ofTheme(theme).soft;
      expect(chipColor('午餐'), soft);
      expect(
          chipColor('早餐'),
          Color.alphaBlend(
              theme.colorScheme.primary.withValues(alpha: .16), soft));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(chipColor('早餐'), soft);
      await close(tester);
    });
  }

  testWidgets('组内拖动子分类把手后保存，重新进入仍按新顺序且不改变归属', (tester) async {
    final root = await repo.createCategory(name: '餐饮', kind: 'expense');
    for (final entry in ['早餐', '午餐', '晚餐'].asMap().entries) {
      await repo.createSubCategory(
          parentId: root,
          name: entry.value,
          kind: 'expense',
          sortOrder: entry.key);
    }
    await open(tester);
    final l = strings(tester);
    await tester.tap(find.text('餐饮'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryDetailSortTitle));
    await tester.pumpAndSettle();
    final handle = find.byType(ReorderableDragStartListener).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 20));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 6));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.commonSave));
    await tester.pumpAndSettle();
    expect((await repo.getSubCategories(root)).map((c) => c.name),
        ['午餐', '早餐', '晚餐']);
    await close(tester);
    await open(tester);
    await tester.tap(find.text('餐饮'));
    await tester.pumpAndSettle();
    final lunch = tester.getTopLeft(find.text('午餐'));
    final breakfast = tester.getTopLeft(find.text('早餐'));
    expect(
        lunch.dy < breakfast.dy ||
            (lunch.dy == breakfast.dy && lunch.dx < breakfast.dx),
        isTrue);
    await close(tester);
  });

  Future<int> openChildSort(WidgetTester t,
      {Locale locale = const Locale('zh'), bool small = false}) async {
    final id = await repo.createCategory(name: '交通', kind: 'expense');
    final names = [
      '地铁',
      '打车',
      '公交',
      if (small) ...['共享单车和电动车租赁', for (var i = 1; i <= 12; i++) '交通方式$i']
    ];
    for (final e in names.asMap().entries) {
      await repo.createSubCategory(
          parentId: id, name: e.value, kind: 'expense', sortOrder: e.key);
    }
    await open(t,
        locale: locale,
        theme: applyBeeCardTheme(
            small ? BeeTheme.darkTheme() : BeeTheme.lightTheme()),
        size: small ? const Size(320, 568) : const Size(360, 704),
        textScale: small ? 1.4 : 1);
    final l = strings(t);
    await t.tap(find.text('交通'));
    await t.pumpAndSettle();
    final sorting = find.text(l.categoryDetailSortTitle);
    await t.ensureVisible(sorting);
    await t.pumpAndSettle();
    await t.tap(sorting);
    await t.pumpAndSettle();
    expect(find.text(l.categoryChildSortTitle('交通')), findsOneWidget);
    return id;
  }

  testWidgets('首次打开时读取实际排序偏好，拖动卡片与弹窗同色，取消不改变顺序', (t) async {
    SharedPreferences.setMockInitialValues(
        {'auto_sync': false, 'recording_category_sort': 'recent'});
    final id = await openChildSort(t);
    final l = strings(t);
    expect(find.text(l.categorySortHint(l.v4RecordingCategorySortRecent)),
        findsOneWidget);
    final handle = find.byType(ReorderableDragStartListener).first;
    final drag = await t.startGesture(t.getCenter(handle));
    for (int i = 0; i < 7; i++) {
      await drag.moveBy(const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 60));
    }
    final lifted = find.byKey(const ValueKey('category-order-drag'));
    final card = t.widget<Material>(lifted);
    expect(
        card.color, BeeCardTheme.of(t.element(find.byType(BeeSheet))).overlay);
    await drag.up();
    await t.pumpAndSettle();
    await t.tap(find.byType(CloseButton));
    await t.pumpAndSettle();
    expect((await repo.getSubCategories(id)).map((c) => c.name),
        ['地铁', '打车', '公交']);
    await startSorting(t);
    expect(find.text(l.categorySortHint(l.v4RecordingCategorySortRecent)),
        findsOneWidget);
    await close(t);
  });

  for (final locale in [
    const Locale('zh'),
    const Locale('zh', 'TW'),
    const Locale('en')
  ]) {
    testWidgets('子分类长列表在小屏大字号下能到底，保存按钮固定且顺序持久化 $locale', (t) async {
      SharedPreferences.setMockInitialValues(
          {'auto_sync': false, 'recording_category_sort': 'count'});
      final id = await openChildSort(t, locale: locale, small: true);
      final l = strings(t);
      expect(find.text(l.categorySortHint(l.v4RecordingCategorySortCount)),
          findsOneWidget);
      final save = find.text(l.commonSave);
      final position = t.getCenter(save);
      final list = find.byType(BeeCategoryOrderList);
      final last = find.descendant(of: list, matching: find.text('交通方式12'));
      await t.dragUntilVisible(last, list, const Offset(0, -122));
      await t.ensureVisible(last);
      await t.pumpAndSettle();
      expect(t.getCenter(save), position);
      final up = find
          .descendant(of: list, matching: find.byTooltip(l.categorySortUp))
          .last;
      await t.tap(up);
      await t.pumpAndSettle();
      await t.tap(save);
      await t.pumpAndSettle();
      expect((await repo.getSubCategories(id)).last.name, '交通方式11');
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('写入失败保留子分类排序草稿，重试后才关闭弹窗', (t) async {
    repo = _FailOnceCategorySort(db);
    container.dispose();
    container = makeContainer();
    final id = await openChildSort(t);
    final l = strings(t);
    Future<List<String>> read() async =>
        (await repo.getSubCategories(id)).map((c) => c.name).toList();
    await t.tap(find.byTooltip(l.categorySortDown).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l.commonSave));
    await t.pumpAndSettle();
    expect(find.text(l.categoryOrderSaveError), findsOneWidget);
    expect(await read(), ['地铁', '打车', '公交']);
    await t.tap(find.text(l.categoryOrderRetry));
    await t.pumpAndSettle();
    expect(find.byType(BeeSheet), findsNothing);
    expect(await read(), ['打车', '地铁', '公交']);
    await close(t);
  });

  testWidgets('排序时新增了子项，保存拦截过期列表并保留最新数据', (t) async {
    final id = await openChildSort(t);
    final l = strings(t);
    await t.tap(find.byTooltip(l.categorySortDown).first);
    await t.pumpAndSettle();
    await repo.createSubCategory(
        parentId: id, name: '轮船', kind: 'expense', sortOrder: 3);
    await t.tap(find.text(l.commonSave));
    await t.pumpAndSettle();
    expect(find.text(l.categoryQuickChanged), findsOneWidget);
    expect((await repo.getSubCategories(id)).map((c) => c.name),
        ['地铁', '打车', '公交', '轮船']);
    await close(t);
  });

  testWidgets('收入分组搜索子项，原新建页预填收入与父分类，重名显示路径并可更正', (tester) async {
    final root = await repo.createCategory(name: '工资', kind: 'income');
    await repo.createSubCategory(parentId: root, name: '底薪', kind: 'income');
    await open(tester, tab: 1);
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.commonSearch));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), '底薪');
    await tester.pumpAndSettle();
    expect(find.text('工资'), findsOneWidget);
    expect(find.text('底薪'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('category-add-$root')));
    await tester.pumpAndSettle();
    final editor =
        tester.widget<CategoryEditPage>(find.byType(CategoryEditPage));
    expect(editor.kind, 'income');
    expect(editor.parentCategory?.id, root);
    await tester.enterText(find.byType(TextFormField).last, '底薪');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();
    expect(find.textContaining('工资 › 底薪'), findsOneWidget);
    expect(await repo.getSubCategories(root), hasLength(1));
    await tester.enterText(find.byType(TextFormField).last, '季度奖');
    await tester.pump();
    await tester.tap(find.text(l.commonSave));
    await tester.pumpAndSettle();
    expect((await repo.getSubCategories(root)).last.kind, 'income');
    expect(find.text('季度奖'), findsOneWidget);
    await close(tester);
  });

  testWidgets('空态保留转账设置和工具，工具五项与原字段在规范弹窗内', (tester) async {
    await open(tester);
    final l = strings(tester);
    await ready(tester, find.text(l.transferIconSettings));
    expect(find.text(l.categoryEmpty), findsOneWidget);
    expect((await repo.getAllCategories()).where((c) => c.kind == 'transfer'),
        hasLength(1));
    final before = await repo.getAllCategories();
    await tools(tester);
    for (final title in [
      l.categoryShare,
      l.categoryDetailSortTitle,
      l.categoryImport,
      l.categoryGenerateDefault,
      l.categoryClearUnused
    ]) {
      expect(
          find.descendant(
              of: find.byType(BeeDialog), matching: find.text(title)),
          findsOneWidget);
    }
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(await repo.getAllCategories(), before);
    await tester.ensureVisible(find.text(l.transferIconSettings));
    await tester.tap(find.text(l.transferIconSettings));
    await tester.pumpAndSettle();
    expect(tester.widget<CategoryEditPage>(find.byType(CategoryEditPage)).kind,
        'transfer');
    await close(tester);
  });
  testWidgets('收入页新建保留收入类型，二级管理弹窗固定操作与真实子分类相连', (tester) async {
    final parent = await repo.createCategory(name: '合成餐饮', kind: 'expense');
    await repo.createCategory(
        name: '合成早餐', kind: 'expense', level: 2, parentId: parent);
    await open(tester, tab: 1);
    final l = strings(tester);
    await tester.tap(find.byTooltip(l.categoryNew));
    await tester.pumpAndSettle();
    expect(tester.widget<CategoryEditPage>(find.byType(CategoryEditPage)).kind,
        'income');
    expect(
        tester
            .widget<CategoryEditPage>(find.byType(CategoryEditPage))
            .parentCategory,
        isNull);
    expect(
        tester.widget<BeeToggleRow>(find.byType(BeeToggleRow)).value, isFalse);
    await ready(tester, find.byType(BeeBackButton));
    await tester.tap(find.byTooltip(l.commonBack));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryExpense));
    await tester.pumpAndSettle();
    await tester.tap(find.text('合成餐饮'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryManageChildren));
    await ready(tester, find.byType(BeeCategoryChildrenGrid));
    expect(find.text('合成早餐'), findsWidgets);
    expect(
        find.descendant(
            of: find.byType(BeeDialog), matching: find.text(l.commonAdd)),
        findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(BeeDialog), matching: find.text('合成早餐')));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<CategoryEditPage>(find.byType(CategoryEditPage))
            .category!
            .parentId,
        parent);
    await close(tester);
  });
  for (final hierarchical in [false, true]) {
    testWidgets('默认分类 $hierarchical 先取消不写入，再从生产界面实际生成当前收入类型', (tester) async {
      await open(tester, tab: 1);
      final l = strings(tester);
      final before = await repo.getAllCategories();
      await tools(tester);
      await choose(tester, l.categoryGenerateDefault);
      await ready(tester, find.byType(BeeRadioTile<bool>));
      await choose(tester, l.commonCancel);
      expect(await repo.getAllCategories(), before);
      await tools(tester);
      await choose(tester, l.categoryGenerateDefault);
      await ready(tester, find.byType(BeeRadioTile<bool>));
      if (hierarchical) {
        await tester.tap(find.text(l.categoryGenerateDefaultHierarchical));
        await tester.pumpAndSettle();
      }
      await choose(tester, l.commonConfirm);
      await ready(tester, find.text(l.categoryImportPreview));
      await choose(tester, l.commonConfirm);
      final rows = await repo.getAllCategories();
      final added =
          rows.where((row) => !before.any((old) => old.id == row.id)).toList();
      expect(added, isNotEmpty);
      expect(added.every((row) => row.kind == 'income'), true);
      expect(added.any((row) => row.parentId != null), hierarchical);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('拖动可见把手立即排序并持久化，收入类型和子分类关系保持不变', (tester) async {
    final first =
        await repo.createCategory(name: '排序甲', kind: 'expense', sortOrder: 0);
    final second =
        await repo.createCategory(name: '排序乙', kind: 'expense', sortOrder: 1);
    final child = await repo.createCategory(
        name: '排序子级', kind: 'expense', level: 2, parentId: first, sortOrder: 7);
    final income =
        await repo.createCategory(name: '保留收入', kind: 'income', sortOrder: 9);
    await open(tester);
    await startSorting(tester);
    final handle = find.byType(ReorderableDragStartListener).first;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 20));
    for (var step = 0; step < 10; step++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    final rows = await repo.getAllCategories();
    expect(rows.singleWhere((c) => c.id == first).sortOrder, 1);
    expect(rows.singleWhere((c) => c.id == second).sortOrder, 0);
    expect(rows.singleWhere((c) => c.id == child).parentId, first);
    expect(rows.singleWhere((c) => c.id == child).sortOrder, 7);
    expect(rows.singleWhere((c) => c.id == income).sortOrder, 9);
    container.invalidate(categoriesWithCountProvider);
    await ready(tester, find.text('排序乙'));
    expect(tester.getTopLeft(find.text('排序乙')).dy,
        lessThan(tester.getTopLeft(find.text('排序甲')).dy));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('拖动落位后离开页面，慢速写库完成仍持久化且不会访问已销毁的页面', (tester) async {
    final first =
        await repo.createCategory(name: '延迟甲', kind: 'expense', sortOrder: 0);
    final second =
        await repo.createCategory(name: '延迟乙', kind: 'expense', sortOrder: 1);
    final delayed = _DelayedCategorySort(db);
    repo = delayed;
    container.dispose();
    container = makeContainer();
    await open(tester);
    await startSorting(tester);
    final handle = find.byKey(ValueKey('category-reorder-$first'));
    final gesture = await tester.startGesture(tester.getCenter(handle));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await tester.pump(const Duration(milliseconds: 30));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(delayed.writes, 1);
    await close(tester);
    delayed.release.complete();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    final rows = await repo.getAllCategories();
    expect(rows.singleWhere((c) => c.id == first).sortOrder, 1);
    expect(rows.singleWhere((c) => c.id == second).sortOrder, 0);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('快速连续拖动且第一次写库较慢，最终保存最后一次顺序并保持展开子分类', (tester) async {
    final first =
        await repo.createCategory(name: '连续甲', kind: 'expense', sortOrder: 0);
    final second =
        await repo.createCategory(name: '连续乙', kind: 'expense', sortOrder: 1);
    final third =
        await repo.createCategory(name: '连续丙', kind: 'expense', sortOrder: 2);
    final child = await repo.createCategory(
        name: '原子级', kind: 'expense', parentId: first, level: 2, sortOrder: 7);
    final delayed = _DelayedCategorySort(db);
    repo = delayed;
    container.dispose();
    container = makeContainer();
    await open(tester);
    await tester.tap(find.text('连续甲'));
    await tester.pumpAndSettle();
    await startSorting(tester);
    Future<void> move() async {
      final handle = find.byKey(ValueKey('category-reorder-$first'));
      final gesture = await tester.startGesture(tester.getCenter(handle));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await move();
    expect(tester.getTopLeft(find.text('连续乙')).dy,
        lessThan(tester.getTopLeft(find.text('连续甲')).dy));
    expect(tester.getTopLeft(find.text('连续甲')).dy,
        lessThan(tester.getTopLeft(find.text('连续丙')).dy));
    await move();
    expect(tester.getTopLeft(find.text('连续丙')).dy,
        lessThan(tester.getTopLeft(find.text('连续甲')).dy));
    // Give a later write time to finish while the first remains blocked. An
    // older slow write must never overwrite this latest accepted drop.
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    delayed.release.complete();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    final rows = await repo.getAllCategories();
    expect(
        [second, third, first]
            .map((id) => rows.singleWhere((c) => c.id == id).sortOrder),
        [0, 1, 2]);
    expect(rows.singleWhere((c) => c.id == child).parentId, first);
    expect(rows.singleWhere((c) => c.id == child).sortOrder, 7);
    await tester.tap(find.text(strings(tester).commonFinish));
    await tester.pumpAndSettle();
    expect(find.text('原子级'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('分类排序写库失败恢复原顺序并提示，再次拖动能正常保存', (tester) async {
    final first =
        await repo.createCategory(name: '失败甲', kind: 'expense', sortOrder: 0);
    final second =
        await repo.createCategory(name: '失败乙', kind: 'expense', sortOrder: 1);
    repo = _FailOnceCategorySort(db);
    container.dispose();
    container = makeContainer();
    await open(tester);
    await startSorting(tester);
    Future<void> move() async {
      final handle = find.byKey(ValueKey('category-reorder-$first'));
      final gesture = await tester.startGesture(tester.getCenter(handle));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 30));
      }
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await move();
    expect(find.text(strings(tester).commonFailed), findsOneWidget);
    expect(tester.getTopLeft(find.text('失败甲')).dy,
        lessThan(tester.getTopLeft(find.text('失败乙')).dy));
    expect(
        (await repo.getAllCategories())
            .singleWhere((c) => c.id == first)
            .sortOrder,
        0);
    await move();
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
    final rows = await repo.getAllCategories();
    expect(rows.singleWhere((c) => c.id == first).sortOrder, 1);
    expect(rows.singleWhere((c) => c.id == second).sortOrder, 0);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('清理未使用分类取消不写入，确认保留有账单的父子分类及原账单', (tester) async {
    final parent = await repo.createCategory(name: '有账单的父级', kind: 'expense');
    final child = await repo.createCategory(
        name: '有账单的子级', kind: 'expense', level: 2, parentId: parent);
    final unused = await repo.createCategory(name: '待清理父级', kind: 'expense');
    final unusedChild = await repo.createCategory(
        name: '待清理子级', kind: 'expense', level: 2, parentId: unused);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 12,
        categoryId: child,
        happenedAt: DateTime(2026, 10, 24));
    final tx = await repo.getTransactionsByLedger(1);
    await open(tester);
    final l = strings(tester);
    final before = await repo.getAllCategories();
    await tools(tester);
    await choose(tester, l.categoryClearUnused);
    await ready(tester, find.text(l.categoryClearUnusedTitle));
    final content = tester
        .widgetList<Text>(find.descendant(
            of: find.byType(BeeDialog), matching: find.byType(Text)))
        .map((v) => v.data ?? '')
        .join(' ');
    expect(content, contains('待清理父级'));
    expect(content.contains('有账单的父级'), false);
    expect(content.contains('有账单的子级'), false);
    await choose(tester, l.commonCancel);
    expect(await repo.getAllCategories(), before);
    await tools(tester);
    await choose(tester, l.categoryClearUnused);
    await ready(tester, find.text(l.categoryClearUnusedTitle));
    expect(
        tester
            .widget<BeeButton>(find.widgetWithText(BeeButton, l.commonDelete))
            .onPressed,
        isNull);
    await tester.tap(find.byKey(ValueKey('category-clean-$unused')));
    await tester.pumpAndSettle();
    await choose(tester, '${l.commonDelete} (2)');
    final remaining = (await repo.getAllCategories()).map((v) => v.id).toSet();
    expect(remaining.containsAll([parent, child]), true);
    expect(remaining.contains(unused), false);
    expect(remaining.contains(unusedChild), false);
    expect(await repo.getTransactionsByLedger(1), tx);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('320短屏深色大字体保留头部、空态、转账与工具弹窗', (tester) async {
    await open(tester,
        size: const Size(320, 568),
        brightness: Brightness.dark,
        textScale: 1.4);
    final l = strings(tester);
    await ready(tester, find.text(l.transferIconSettings));
    expect(find.byTooltip(l.categoryNew), findsOneWidget);
    await tester.ensureVisible(find.text(l.transferIconSettings));
    await tools(tester);
    await tester.ensureVisible(find.text(l.categoryClearUnused));
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  testWidgets('二级分类仓库异常进入规范重试，重试实际加载并保留原数据', (tester) async {
    final parent = await repo.createCategory(name: '重试父级', kind: 'expense');
    await repo.createCategory(
        name: '重试子级', kind: 'expense', level: 2, parentId: parent);
    final retry = _RetryCategories(db);
    repo = retry;
    container.dispose();
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 1),
      syncServiceProvider.overrideWithValue(LocalOnlySyncService())
    ]);
    await open(tester);
    final l = strings(tester);
    final before = await repo.getAllCategories();
    retry.fail = true;
    await tester.tap(find.text('重试父级'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.categoryManageChildren));
    await ready(tester, find.text(l.helpCenterRetry));
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    retry.fail = false;
    await tester.tap(find.text(l.helpCenterRetry));
    await ready(tester, find.byType(BeeCategoryChildrenGrid));
    expect(
        find.descendant(
            of: find.byType(BeeDialog), matching: find.text('重试子级')),
        findsOneWidget);
    expect(await repo.getAllCategories(), before);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
  for (final overwrite in [false, true]) {
    testWidgets('真实 ZIP ${overwrite ? '覆盖' : '合并'}导入保存父子关系，保护已用分类及账单',
        (tester) async {
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => owned.path);
      addTearDown(() => TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final parent = await repo.createCategory(name: '保留父级', kind: 'expense');
      final child = await repo.createCategory(
          name: '保留子级', kind: 'expense', level: 2, parentId: parent);
      final other = await repo.createCategory(name: '未用收入', kind: 'income');
      final unused = await repo.createCategory(name: '未用支出', kind: 'expense');
      await repo.addTransaction(
          ledgerId: 1,
          type: 'expense',
          amount: 17,
          categoryId: child,
          happenedAt: DateTime(2026, 10, 24));
      final beforeTransactions = await repo.getTransactionsByLedger(1);
      final bytes = utf8.encode(jsonEncode({
        'version': 1,
        'categories': [
          {'name': '包内父级', 'kind': 'expense', 'level': 1, 'icon': 'restaurant'},
          {
            'name': '包内子级',
            'kind': 'expense',
            'level': 2,
            'parent_name': '包内父级',
            'icon': 'local_cafe'
          },
        ]
      }));
      final archive = Archive()
        ..addFile(ArchiveFile('categories.yaml', bytes.length, bytes));
      final zip = File('${owned.path}/synthetic.zip');
      await tester
          .runAsync(() => zip.writeAsBytes(ZipEncoder().encode(archive)!));
      picker.path = zip.path;
      await open(tester);
      final l = strings(tester);
      await tools(tester);
      await choose(tester, l.categoryImport);
      await ready(tester, find.text(l.categoryImportModeTitle));
      await choose(
          tester,
          overwrite
              ? l.categoryImportModeOverwrite
              : l.categoryImportModeMerge);
      await ready(tester, find.text(l.categoryImportPreview));
      expect(await repo.getCategoryById(unused), isNotNull);
      await choose(tester, l.commonConfirm);
      await ready(tester, find.text('包内父级'));
      expect(await repo.getCategoryById(other), isNotNull);
      final rows = await repo.getAllCategories();
      expect(rows.any((c) => c.id == unused), !overwrite);
      expect(rows.singleWhere((c) => c.id == child).parentId, parent);
      final importedParent = rows.singleWhere((c) => c.name == '包内父级');
      expect(rows.singleWhere((c) => c.name == '包内子级').parentId,
          importedParent.id);
      expect(await repo.getTransactionsByLedger(1), beforeTransactions);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('导入选择取消、无效扩展名和模式取消均保持原分类及账单', (tester) async {
    await repo.createCategory(name: '合成已有', kind: 'expense');
    await open(tester);
    final l = strings(tester);
    final before = await repo.getAllCategories();
    await tools(tester);
    await choose(tester, l.categoryImport);
    expect(await repo.getAllCategories(), before);
    final file = File('${owned.path}/owned.txt');
    await tester.runAsync(() => file.writeAsString('owned'));
    picker.path = file.path;
    await tools(tester);
    await choose(tester, l.categoryImport);
    await ready(tester, find.text(l.categoryImportInvalidFile));
    final zip = File('${owned.path}/owned.zip');
    await tester.runAsync(() => zip.writeAsBytes([]));
    picker.path = zip.path;
    await tools(tester);
    await choose(tester, l.categoryImport);
    await ready(tester, find.text(l.categoryImportModeTitle));
    expect(find.text(l.categoryImportModeMerge), findsOneWidget);
    expect(find.text(l.categoryImportModeOverwrite), findsOneWidget);
    await choose(tester, l.commonCancel);
    expect(await repo.getAllCategories(), before);
    expect(await repo.getTransactionsByLedger(1), isEmpty);
    await close(tester);
  });
}
