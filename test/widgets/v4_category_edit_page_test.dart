import 'dart:io';
import 'dart:convert';
import 'package:beecount/cloud/sync/change_tracker.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/category/category_edit_page.dart';
import 'package:beecount/pages/category/editor/bindings/category_icon_draft.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/custom_icon_service.dart';
import 'package:beecount/utils/category_utils.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _IconService extends CustomIconService {
  _IconService(this.root);
  final Directory root;
  int saves = 0;
  @override
  Future<String> resolveIconPath(String path) async => '${root.path}/$path';
  @override
  Future<String> saveCustomIcon(File sourceFile, int categoryId) async {
    await validateImage(sourceFile);
    final path = 'saved-$categoryId-${++saves}.png';
    await sourceFile.copy('${root.path}/$path');
    return path;
  }
}

class _Picker extends CategoryIconPicker {
  File? file;
  @override
  Future<File?> pick(BuildContext context, Color primary) async => file;
}

class _Repository extends LocalRepository {
  _Repository(super.db);
  bool failIcon = false;
  @override
  Future<void> updateCategoryIcon(int id,
      {required String iconType,
      String? icon,
      String? customIconPath,
      String? communityIconId}) async {
    if (failIcon) throw StateError('owned icon write failure');
    await super.updateCategoryIcon(id,
        iconType: iconType,
        icon: icon,
        customIconPath: customIconPath,
        communityIconId: communityIconId);
  }
}

void main() {
  late BeeDatabase db;
  late _Repository repo;
  late ProviderContainer container;
  late Directory owned;
  late _IconService icons;
  late _Picker picker;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = _Repository(db);
    owned = await Directory.systemTemp.createTemp('beecount-category-widget-');
    icons = _IconService(owned);
    picker = _Picker();
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'验收账本','CNY')");
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo),
      currentLedgerIdProvider.overrideWith((ref) => 0),
      categoryIconServiceProvider.overrideWithValue(icons),
      categoryIconPickerProvider.overrideWithValue(picker)
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
    await owned.delete(recursive: true);
  });
  Future<void> idle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 12)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> open(WidgetTester tester, CategoryEditPage page,
      {Size size = const Size(398, 844),
      double scale = 1,
      Brightness brightness = Brightness.light,
      Locale locale = const Locale('zh')}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(brightness: brightness),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!),
            home: Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute<void>(builder: (_) => page)),
                        child: const Text('打开')))))));
    await tester.tap(find.text('打开'));
    await tester.pump(const Duration(milliseconds: 400));
    await idle(tester);
  }

  AppLocalizations l(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(CategoryEditPage)));
  Future<void> touch(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await idle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 4));
  }

  testWidgets('名称输入框的无障碍边界只包含字段，不吞并类型和二级分类', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await open(tester, const CategoryEditPage(kind: 'expense'));
      final node = tester.getSemantics(find.byType(TextFormField));
      expect(node.label, isNot(contains(l(tester).categoryExpenseType)));
      expect(node.rect.height, lessThan(120));
      await tester.tap(find.text(l(tester).categorySubCategoryTitle));
      await idle(tester);
      final parent = tester.getSemantics(find.widgetWithText(
          BeeMenuRow, l(tester).categoryParentCategoryTitle));
      expect(parent.label, contains(l(tester).categoryParentCategoryTitle));
      expect(parent.label, isNot(contains(l(tester).categoryExpenseType)));
      expect(parent.rect.height, lessThan(100));
      await tester.tap(find.text(l(tester).categoryParentCategoryTitle));
      await idle(tester);
      final search = tester.getSemantics(find.byType(TextField).last);
      expect(
          search.label, isNot(contains(l(tester).categorySelectParentTitle)));
      expect(search.rect.height, lessThan(100));
      await tester.tap(find.byType(CloseButton));
      await idle(tester);
    } finally {
      handle.dispose();
    }
    await close(tester);
  });
  testWidgets('必填、同类型全局重名和连续保存，真实仓储只创建一条', (tester) async {
    await repo.createCategory(name: '已存在', kind: 'expense');
    await open(tester, const CategoryEditPage(kind: 'expense'));
    await tester.tap(find.text(l(tester).commonSave));
    await tester.pumpAndSettle();
    expect(find.text(l(tester).categoryNameRequired), findsWidgets);
    await tester.enterText(find.byType(TextFormField), '已存在');
    await idle(tester);
    expect(find.text(l(tester).categoryNameDuplicate), findsWidgets);
    expect((await repo.getAllCategories()).length, 1);
    await tester.enterText(find.byType(TextFormField), '新增分类');
    await tester.pump();
    final save = find.text(l(tester).commonSave);
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false);
    await idle(tester);
    final result =
        (await repo.getAllCategories()).where((c) => c.name == '新增分类').toList();
    expect(result.length, 1);
    expect(result.single.kind, 'expense');
    expect(result.single.level, 1);
    expect(find.byType(CategoryEditPage), findsNothing);
    await close(tester);
  });
  testWidgets('二级创建锁定层级与父分类，编辑保留身份排序和历史账单', (tester) async {
    final parentId = await repo.createCategory(
        name: '父分类', kind: 'expense', icon: 'restaurant');
    final parent = (await repo.getCategoryById(parentId))!;
    await open(
        tester, CategoryEditPage(kind: 'expense', parentCategory: parent));
    expect(tester.widget<BeeToggleRow>(find.byType(BeeToggleRow)).onChanged,
        isNull);
    await tester.enterText(find.byType(TextFormField), '子分类');
    await touch(tester, find.text(l(tester).commonSave));
    final child = (await repo.getSubCategories(parentId)).single;
    expect(child.level, 2);
    expect(child.parentId, parentId);
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 3.5,
        categoryId: child.id,
        happenedAt: DateTime(2026, 10, 24),
        note: '历史记录');
    final before = (await repo.getTransactionsByLedger(1)).single;
    await open(tester, CategoryEditPage(kind: 'expense', category: child));
    expect(tester.widget<BeeToggleRow>(find.byType(BeeToggleRow)).onChanged,
        isNull);
    await tester.enterText(find.byType(TextFormField), '子分类修改');
    await touch(tester, find.text(l(tester).commonSave));
    final after = (await repo.getCategoryById(child.id))!;
    expect(after.syncId, child.syncId);
    expect(after.parentId, parentId);
    expect(after.sortOrder, child.sortOrder);
    expect((await repo.getTransactionsByLedger(1)).single.toJson(),
        before.toJson());
    await close(tester);
  });
  testWidgets('自定义图片仅保存时提交，返回取消不改数据库或原图，保存保留原文件', (tester) async {
    final id =
        await repo.createCategory(name: '原图片', kind: 'expense', icon: 'coffee');
    final original = File('${owned.path}/original.png')
      ..writeAsBytesSync(File('assets/logo2.png').readAsBytesSync());
    final cropped = File('${owned.path}/crop.png')
      ..writeAsBytesSync(
          File('assets/v4_gallery/attachment-payment.png').readAsBytesSync());
    await repo.updateCategoryIcon(id,
        iconType: 'custom', icon: 'coffee', customIconPath: 'original.png');
    final initial = (await repo.getCategoryById(id))!;
    final originalBytes = original.readAsBytesSync();
    picker.file = cropped;
    await open(tester, CategoryEditPage(kind: 'expense', category: initial));
    await idle(tester);
    await touch(tester, find.text(l(tester).categoryCustomIconTapToChange));
    expect((await repo.getCategoryById(id))!.toJson(), initial.toJson());
    expect(icons.saves, 0);
    await tester.tap(find.byType(BackButton));
    await idle(tester);
    expect(original.readAsBytesSync(), originalBytes);
    expect(icons.saves, 0);
    await open(tester, CategoryEditPage(kind: 'expense', category: initial));
    await idle(tester);
    await touch(tester, find.text(l(tester).categoryCustomIconTapToChange));
    await touch(tester, find.text(l(tester).commonSave));
    final saved = (await repo.getCategoryById(id))!;
    expect(saved.id, initial.id);
    expect(saved.syncId, initial.syncId);
    expect(saved.icon, 'coffee');
    expect(saved.customIconPath, startsWith('saved-'));
    expect(icons.saves, 1);
    expect(File('${owned.path}/${saved.customIconPath}').readAsBytesSync(),
        cropped.readAsBytesSync());
    expect(original.readAsBytesSync(), originalBytes);
    await close(tester);
  });
  testWidgets('图标提交失败时分类名称与新增记录原子回滚，规范错误弹窗可关闭', (tester) async {
    final id = await repo.createCategory(
        name: '保持原名', kind: 'expense', icon: 'restaurant');
    final before = (await repo.getCategoryById(id))!;
    repo.failIcon = true;
    await open(tester, CategoryEditPage(kind: 'expense', category: before));
    await tester.enterText(find.byType(TextFormField), '失败后回滚');
    await touch(tester, find.text(l(tester).commonSave));
    expect(find.byType(BeeDialog), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect((await repo.getCategoryById(id))!.toJson(), before.toJson());
    await tester.tap(find.byType(CloseButton));
    await idle(tester);
    await tester.tap(find.byType(BackButton));
    await idle(tester);
    await open(tester, const CategoryEditPage(kind: 'income'));
    await tester.enterText(find.byType(TextFormField), '创建回滚');
    await touch(tester, find.text(l(tester).commonSave));
    expect((await repo.getAllCategories()).length, 1);
    await tester.tap(find.byType(CloseButton));
    await idle(tester);
    await close(tester);
  });
  testWidgets('父分类子项有账单时禁止删除，空分类取消与确认保留原语义', (tester) async {
    final parentId = await repo.createCategory(name: '有记录父分类', kind: 'expense');
    final childId = await repo.createSubCategory(
        parentId: parentId, name: '有记录子分类', kind: 'expense');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 5,
        categoryId: childId,
        happenedAt: DateTime(2026, 10, 24));
    await open(
        tester,
        CategoryEditPage(
            kind: 'expense', category: await repo.getCategoryById(parentId)));
    final strings = l(tester);
    await touch(tester, find.text(strings.categoryDeleteTitle));
    expect(find.text(strings.categoryCannotDelete), findsOneWidget);
    expect(await repo.getCategoryById(parentId), isNotNull);
    await tester.tap(find.byType(CloseButton));
    await idle(tester);
    await tester.tap(find.byType(BackButton));
    await idle(tester);
    final tracker = ChangeTracker(db);
    repo.changeTracker = tracker;
    final emptyId = await repo.createCategory(name: '空分类', kind: 'expense');
    final emptyChildId = await repo.createSubCategory(
        parentId: emptyId, name: '空子分类', kind: 'expense');
    final emptyParent = (await repo.getCategoryById(emptyId))!;
    final emptyChild = (await repo.getCategoryById(emptyChildId))!;
    await tracker.markPushed(
        (await tracker.getUnpushedChanges()).map((c) => c.id).toList());
    await open(
        tester,
        CategoryEditPage(kind: 'expense', category: emptyParent));
    await touch(tester, find.text(strings.categoryDeleteTitle));
    await tester.tap(find.text(strings.commonCancel));
    await idle(tester);
    expect(await repo.getCategoryById(emptyId), isNotNull);
    expect(await tracker.getUnpushedChangesForLedger(0), isEmpty);
    await touch(tester, find.text(strings.categoryDeleteTitle));
    await tester.tap(find.widgetWithText(BeeButton, strings.commonDelete));
    await idle(tester);
    expect(await repo.getCategoryById(emptyId), isNull);
    expect(await repo.getCategoryById(emptyChildId), isNull);
    final changes = await tracker.getUnpushedChangesForLedger(0);
    expect(changes.map((c) => c.action), ['delete', 'delete']);
    expect(changes.map((c) => c.entityType), ['category', 'category']);
    expect(changes.map((c) => c.entitySyncId),
        unorderedEquals([emptyParent.syncId, emptyChild.syncId]));
    expect((await repo.getTransactionsByLedger(1)).length, 1);
    await close(tester);
  });
  testWidgets('收入允许与支出同名，转账编辑保留类型与原图标身份', (tester) async {
    final expenseId = await repo.createCategory(name: '同名类型', kind: 'expense');
    final expense = (await repo.getCategoryById(expenseId))!;
    await open(tester, const CategoryEditPage(kind: 'income'));
    await tester.enterText(find.byType(TextFormField), '同名类型');
    await idle(tester);
    expect(find.text(l(tester).categoryNameDuplicate), findsNothing);
    await touch(tester, find.text(l(tester).commonSave));
    final sameNames =
        (await repo.getAllCategories()).where((c) => c.name == '同名类型').toList();
    expect(sameNames.map((c) => c.kind).toSet(), {'expense', 'income'});
    final transferId = await repo.createCategory(
        name: '转账', kind: 'transfer', icon: 'swap_horiz');
    final transfer = (await repo.getCategoryById(transferId))!;
    await open(tester, CategoryEditPage(kind: 'transfer', category: transfer));
    await tester.enterText(find.byType(TextFormField), '转账显示');
    await touch(tester, find.text(l(tester).commonSave));
    final updated = (await repo.getCategoryById(transferId))!;
    expect(updated.kind, 'transfer');
    expect(updated.icon, transfer.icon);
    expect(updated.syncId, transfer.syncId);
    expect(updated.name, '转账显示');
    expect((await repo.getCategoryById(expenseId))!.toJson(), expense.toJson());
    await close(tester);
  });
  testWidgets('一级已有直属账单仍可为它创建二级分类', (tester) async {
    final usedId = await repo.createCategory(name: '直接记账父分类', kind: 'expense');
    final parentId =
        await repo.createCategory(name: '已有二级父分类', kind: 'expense');
    await repo.createSubCategory(
        parentId: parentId, name: '已有子分类', kind: 'expense');
    await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 5,
        categoryId: usedId,
        happenedAt: DateTime(2026, 10, 24));
    await open(tester, const CategoryEditPage(kind: 'expense'));
    await touch(tester, find.text(l(tester).categorySubCategoryTitle));
    await touch(tester, find.text(l(tester).categoryParentCategoryHint));
    expect(find.text('直接记账父分类'), findsOneWidget);
    await tester.tap(find.text('直接记账父分类'));
    await idle(tester);
    expect(find.byType(BeeCategoryPicker), findsNothing);
    await tester.enterText(find.byType(TextFormField), '筛选后的子分类');
    await touch(tester, find.text(l(tester).commonSave));
    expect((await repo.getSubCategories(usedId)).single.name, '筛选后的子分类');
    await close(tester);
  });
  // 10 个均为非 BMP 的 emoji：10 个可见字符，占 20 个 UTF-16 码元。
  const emoji = '🍔🍟🌭🍿🧃🥤🍩🍰🥐🥨';
  const twenty = '一二三四五六七八九十一二三四五六七八九十';
  const tooLong = '$twenty壹贰叁肆伍';
  Future<void> save(WidgetTester tester) =>
      touch(tester, find.text(l(tester).commonSave));
  String typed(WidgetTester tester) =>
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text;
  testWidgets('名称上限为 20 个可见字符，11~20 字可输入并保存，第 21 个字被输入框拦下',
      (tester) async {
    const eleven = '团队建设活动与员工福利';
    expect(CategoryUtils.nameMaxLength, 20);
    expect(twenty.characters.length, 20);
    await open(tester, const CategoryEditPage(kind: 'expense'));
    final tooLongText = l(tester).categoryNameTooLong(CategoryUtils.nameMaxLength);
    expect(tester.widget<TextField>(find.byType(TextField)).maxLength,
        CategoryUtils.nameMaxLength);
    await tester.enterText(find.byType(TextFormField), eleven);
    await tester.pump();
    expect(find.text(tooLongText), findsNothing);
    await save(tester);
    expect(find.byType(CategoryEditPage), findsNothing);
    expect((await repo.getAllCategories()).single.name, eleven);

    await open(tester, const CategoryEditPage(kind: 'expense'));
    await tester.enterText(find.byType(TextFormField), tooLong);
    await tester.pump();
    expect(typed(tester), twenty);
    expect(find.text(tooLongText), findsNothing);
    await save(tester);
    expect(find.byType(CategoryEditPage), findsNothing);
    final saved =
        (await repo.getAllCategories()).where((c) => c.name == twenty).toList();
    expect(saved, hasLength(1));
    await close(tester);
  });
  testWidgets('含 emoji 的名称按可见字符计数，不再误报超长', (tester) async {
    const family = '👨‍👩‍👧‍👦';
    expect(emoji.characters.length, 10);
    expect(emoji.length, 20);
    expect(family.characters.length, 1);
    expect(family.length, 11);
    await open(tester, const CategoryEditPage(kind: 'expense'));
    final tooLongText = l(tester).categoryNameTooLong(CategoryUtils.nameMaxLength);
    // 15 个 emoji 占 30 个 UTF-16 码元：输入框按字符簇完整保留，校验同口径放行。
    final fifteen = emoji + emoji.substring(0, 10);
    expect(fifteen.characters.length, 15);
    await tester.enterText(find.byType(TextFormField), fifteen);
    await tester.pump();
    expect(typed(tester), fifteen);
    expect(find.text(tooLongText), findsNothing);
    await save(tester);
    expect((await repo.getAllCategories()).single.name, fifteen);

    // 超过 20 个可见字符时在输入阶段截断，emoji 与 ZWJ 组合序列各计 1 个。
    await open(tester, const CategoryEditPage(kind: 'expense'));
    await tester.enterText(find.byType(TextFormField), '${emoji * 2}🌮');
    await tester.pump();
    expect(typed(tester), emoji * 2);
    expect(find.text(tooLongText), findsNothing);
    await save(tester);
    expect(
        (await repo.getAllCategories()).where((c) => c.name == emoji * 2),
            hasLength(1));
    await open(tester, const CategoryEditPage(kind: 'expense'));
    await tester.enterText(find.byType(TextFormField), family * 21);
    await tester.pump();
    expect(typed(tester), family * 20);
    expect(find.text(tooLongText), findsNothing);
    await save(tester);
    expect((await repo.getAllCategories()).where((c) => c.name == family * 20),
        hasLength(1));

    // 数据层写入的名称恰好 20 个可见字符（40 个码元）时校验放行，超出则拦截。
    final exact = await repo.createCategory(name: emoji * 2, kind: 'income');
    await open(tester,
        CategoryEditPage(
            kind: 'income', category: await repo.getCategoryById(exact)));
    expect(typed(tester), emoji * 2);
    await save(tester);
    expect((await repo.getCategoryById(exact))!.name, emoji * 2);
    expect(find.byType(CategoryEditPage), findsNothing);
    final over = await repo.createCategory(name: emoji * 3, kind: 'income');
    await open(tester,
        CategoryEditPage(kind: 'income', category: await repo.getCategoryById(over)));
    expect(typed(tester), emoji * 3);
    await save(tester);
    expect(find.text(tooLongText), findsWidgets);
    expect((await repo.getCategoryById(over))!.name, emoji * 3);
    await close(tester);
  });
  testWidgets('导入或同步写入的超长名称在编辑页提示含 20 的文案并阻止保存',
      (tester) async {
    expect(tooLong.characters.length, 25);
    final id = await repo.createCategory(name: tooLong, kind: 'expense');
    await open(tester,
        CategoryEditPage(kind: 'expense', category: await repo.getCategoryById(id)));
    expect(typed(tester), tooLong);
    await save(tester);
    final message = l(tester).categoryNameTooLong(CategoryUtils.nameMaxLength);
    expect(message, '分类名称不能超过20个字');
    expect(find.text(message), findsWidgets);
    expect(find.byType(CategoryEditPage), findsOneWidget);
    expect((await repo.getCategoryById(id))!.name, tooLong);
    await tester.enterText(find.byType(TextFormField), twenty);
    await tester.pump();
    expect(find.text(message), findsNothing);
    await save(tester);
    expect((await repo.getCategoryById(id))!.name, twenty);
    expect(find.byType(CategoryEditPage), findsNothing);
    await close(tester);
  });
  const messages = [
    (Locale('zh'), '分类名称不能超过20个字'),
    (Locale('en'), 'Category name cannot exceed 20 characters'),
    (Locale('zh', 'TW'), '分類名稱不能超過20個字'),
    (Locale('ko'), '카테고리 이름은 20자를 초과할 수 없습니다'),
    (Locale('ru'), 'Название категории должно быть не длиннее 20 символов'),
  ];
  for (final (locale, expected) in messages) {
    testWidgets('超长提示文案在 ${locale.toLanguageTag()} 下显示当前上限',
        (tester) async {
      final id = await repo.createCategory(name: tooLong, kind: 'expense');
      await open(tester,
          CategoryEditPage(
              kind: 'expense', category: await repo.getCategoryById(id)),
          locale: locale);
      await save(tester);
      expect(
          l(tester).categoryNameTooLong(CategoryUtils.nameMaxLength), expected);
      expect(find.text(expected), findsWidgets);
      expect((await repo.getCategoryById(id))!.name, tooLong);
      await close(tester);
    });
  }
  final frozenGeometry = jsonDecode(
      File('test/fixtures/v4-category-editor-geometry.json')
          .readAsStringSync()) as Map;
  for (final expected in frozenGeometry['geometry'] as List) {
    testWidgets('分类图标格对齐冻结 HTML ${expected['viewport']}', (tester) async {
      final size = (expected['viewport'] as String)
          .split('x')
          .map(double.parse)
          .toList();
      await open(tester, const CategoryEditPage(kind: 'expense'),
          size: Size(size[0], size[1]));
      await tester.ensureVisible(find.byType(BeeCategoryIconEditor));
      await tester.pump(const Duration(milliseconds: 300));
      final grid = find.byType(BeeIconChoiceGrid<String>);
      final first =
          find.descendant(of: grid, matching: find.byType(InkWell)).first;
      // HTML phone has a one-pixel border on each side; native safe area does not.
      expect(tester.getSize(grid).width,
          closeTo((expected['width'] as num).toDouble(), 2.1));
      expect(tester.getSize(first).width,
          closeTo((expected['cellWidth'] as num).toDouble(), 1));
      expect(tester.getSize(first).height,
          closeTo((expected['cellHeight'] as num).toDouble(), 1));
      expect(tester.widget<BeeIconChoiceGrid<String>>(grid).columns,
          expected['columns']);
      expect(tester.takeException(), isNull);
      await close(tester);
    });
  }
  testWidgets('转账分类类型正确且小屏深色大字体保留保存及可滚动完整图标', (tester) async {
    final id = await repo.createCategory(
        name: '转账', kind: 'transfer', icon: 'swap_horiz');
    await open(
        tester,
        CategoryEditPage(
            kind: 'transfer', category: await repo.getCategoryById(id)),
        size: const Size(320, 568),
        scale: 1.4,
        brightness: Brightness.dark);
    expect(find.text(l(tester).transferTitle), findsWidgets);
    expect(find.text(l(tester).categoryIncomeType), findsNothing);
    expect(
        tester
            .getBottomRight(
                find.widgetWithText(BeeButton, l(tester).commonSave))
            .dy,
        lessThanOrEqualTo(568));
    await tester.ensureVisible(find.byType(BeeCategoryIconEditor));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
