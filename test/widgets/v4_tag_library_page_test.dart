import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/tag/tag_manage_page.dart';
import 'package:beecount/pages/tag/tag_edit_page.dart';
import 'package:beecount/pages/tag/manage/bindings/tag_library_files.dart';
import 'package:beecount/dev/component_gallery/bindings/tag_library_preview.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/export/config_export_service.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TagLibraryPageRepo extends LocalRepository {
  TagLibraryPageRepo(super.db);
  bool failImport = false, failWatchOnce = false;
  @override
  Future<void> batchInsertTags(List<TagsCompanion> rows) async {
    if (failImport) throw StateError('Synthetic import failure');
    await super.batchInsertTags(rows);
  }

  @override
  Stream<List<({Tag tag, int transactionCount})>> watchTagsWithStats() {
    if (failWatchOnce) {
      failWatchOnce = false;
      return Stream.error(StateError('Synthetic watch failure'));
    }
    return super.watchTagsWithStats();
  }
}

class TagLibraryTestFiles extends TagLibraryFiles {
  String? selection;
  String content =
      'tags:\n  items:\n    - name: Imported\n      color: "#219c9c"\n';
  final List<String> exports = [];
  @override
  Future<String?> pick() async => selection;
  @override
  Future<String> read(String path) async => content;
  @override
  Future<String?> share(String yaml, String subject) async {
    exports.add(yaml);
    return 'Download/BeeCount/qa-tags.yml';
  }
}

void main() {
  late BeeDatabase db;
  late TagLibraryPageRepo repo;
  late ProviderContainer container;
  late TagLibraryTestFiles files;
  late int used, unused, tx;
  setUp(() async {
    SharedPreferences.setMockInitialValues({'auto_sync': false});
    db = BeeDatabase.forTesting(NativeDatabase.memory());
    repo = TagLibraryPageRepo(db);
    files = TagLibraryTestFiles();
    await db.customStatement(
        "INSERT INTO ledgers(id,name,currency) VALUES(1,'日常生活','CNY')");
    used = await repo.createTag(name: '已使用', color: '#219c9c');
    unused = await repo.createTag(name: '未使用', color: '#aa8b29');
    tx = await repo.addTransaction(
        ledgerId: 1,
        type: 'expense',
        amount: 12,
        happenedAt: DateTime(2026, 10, 24));
    await repo.addTagToTransaction(transactionId: tx, tagId: used);
    container = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      repositoryProvider.overrideWithValue(repo)
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });
  Future<void> open(WidgetTester t,
      {bool compact = false,
      Widget? page,
      Size? size,
      Locale locale = const Locale('zh')}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize =
        size ?? (compact ? const Size(320, 568) : const Size(390, 844));
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
            theme: beeTheme(
                brightness: compact ? Brightness.dark : Brightness.light),
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(compact ? 1.4 : 1)),
                child: child!),
            home: page ?? TagManagePage(files: files))));
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
  }

  Future<void> tool(WidgetTester t, String label) async {
    await t.tap(find.byTooltip('更多'));
    await t.pumpAndSettle();
    await t.tap(find.text(label).last);
    await t.pumpAndSettle();
  }

  Future<void> tapMenu(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder);
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Finder inSheet(String text) =>
      find.descendant(of: find.byType(BeeSheet), matching: find.text(text));

  testWidgets('行尾操作从底部打开，删除有危险标记，合并目标可搜索且取消不改数据', (t) async {
    await open(t);
    await tapMenu(t, find.byTooltip('更多 已使用'));
    expect(inSheet('已使用'), findsOneWidget);
    expect(inSheet('编辑标签'), findsOneWidget);
    expect(t.widget<BeeMenuRow>(find.widgetWithText(BeeMenuRow, '删除标签')).danger,
        isTrue);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
    await tapMenu(t, inSheet('合并到其他标签'));
    expect(inSheet('未使用'), findsOneWidget);
    expect(inSheet('已使用'), findsNothing);
    await t.enterText(
        find.descendant(
            of: find.byType(BeeSheet), matching: find.byType(EditableText)),
        '不存在');
    await t.pumpAndSettle();
    expect(inSheet('未使用'), findsNothing);
    await tapMenu(t, find.byType(CloseButton));
    expect((await repo.getTagsForTransaction(tx)).single.id, used);
    expect(await repo.getAllTags(), hasLength(2));
    await close(t);
  });

  testWidgets('排序面板标记当前选项，置顶管理、筛选及手动排序相互衔接', (t) async {
    await open(t);
    await tapMenu(t, find.text('排序'));
    expect(inSheet('标签排序'), findsOneWidget);
    expect(
        t.widget<BeeMenuRow>(find.widgetWithText(BeeMenuRow, '自定义')).selected,
        isTrue);
    await tapMenu(t, inSheet('使用次数'));
    await tapMenu(t, find.text('使用次数'));
    expect(
        t.widget<BeeMenuRow>(find.widgetWithText(BeeMenuRow, '使用次数')).selected,
        isTrue);
    await tapMenu(t, inSheet('管理置顶'));
    await tapMenu(t, inSheet('未使用'));
    expect(
        t.widget<BeeMenuRow>(find.widgetWithText(BeeMenuRow, '未使用')).selected,
        isTrue);
    await tapMenu(t, find.text('完成'));
    await tapMenu(t, find.text('置顶 1'));
    expect(find.text('已使用'), findsNothing);
    await tool(t, '排序与置顶');
    await tapMenu(t, inSheet('调整标签顺序'));
    expect(find.byType(ReorderableDragStartListener), findsNWidgets(2));
    expect(t.getTopLeft(find.text('未使用')).dy,
        lessThan(t.getTopLeft(find.text('已使用')).dy));
    await tapMenu(t, find.text('完成'));
    expect(find.byTooltip('更多 已使用'), findsOneWidget);
    expect(find.text('排序'), findsOneWidget);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('调整顺序用把手直接拖动，重新进入后保留顺序', (t) async {
    await open(t);
    await tapMenu(t, find.text('排序'));
    await tapMenu(t, inSheet('调整标签顺序'));
    final handle = find.byType(ReorderableDragStartListener).first;
    final gesture = await t.startGesture(t.getCenter(handle));
    await t.pump();
    for (var i = 0; i < 8; i++) {
      await gesture.moveBy(const Offset(0, 10));
      await t.pump(const Duration(milliseconds: 35));
    }
    await t.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await t.pumpAndSettle();
    await tapMenu(t, find.text('完成'));
    expect((await repo.getAllTags()).map((tag) => tag.id), [unused, used]);
    await close(t);
    await open(t);
    expect(t.getTopLeft(find.text('未使用')).dy,
        lessThan(t.getTopLeft(find.text('已使用')).dy));
    await close(t);
  });

  testWidgets('深色 320 宽 140% 字号清理未使用可取消、空选择不可提交', (t) async {
    await open(t, compact: true);
    await tool(t, '清理未使用');
    expect(inSheet('清理未使用标签'), findsOneWidget);
    expect(inSheet('已使用'), findsNothing);
    await tapMenu(t, inSheet('未使用'));
    expect(
        t.widget<BeeButton>(find.widgetWithText(BeeButton, '核对变更')).onPressed,
        isNull);
    await tapMenu(t, find.byType(CloseButton));
    expect(await repo.getAllTags(), hasLength(2));
    expect(t.takeException(), isNull);
    await close(t);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('实际管理页 ${width.toInt()} 宽时标签名、用量与菜单同排且点击区完整', (t) async {
      await open(t, size: Size(width, width == 320 ? 568 : 844));
      final row = find.byKey(ValueKey('tag-$used'));
      final name = find.text('已使用');
      final usage = find.byKey(ValueKey('tag-usage-$used'));
      final menu = find.byTooltip('更多 已使用');
      expect(t.widget<Text>(name).style!.fontSize, 13);
      expect(t.getSize(row).height, width == 320 ? 49 : 53);
      expect(t.getCenter(name).dy, closeTo(t.getCenter(usage).dy, 1));
      expect(t.getCenter(name).dy, closeTo(t.getCenter(menu).dy, 1));
      expect(t.getRect(name).right, lessThan(t.getRect(usage).left));
      expect(t.getRect(usage).right, lessThan(t.getRect(menu).left));
      expect(t.getSize(menu).shortestSide, greaterThanOrEqualTo(44));
      expect(t.getSize(find.byKey(const ValueKey('tag-filter-pins'))).height,
          greaterThanOrEqualTo(44));
      expect(find.text('全部 2'), findsOneWidget);
      expect(find.text('置顶 0'), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('英文管理页区分单笔和多笔，繁体保留量词', (t) async {
    await open(t, locale: const Locale('en'));
    expect(find.text('1 transaction'), findsOneWidget);
    expect(find.text('0 transactions'), findsOneWidget);
    await close(t);
    await open(t, locale: const Locale('zh', 'TW'));
    expect(find.text('1筆'), findsOneWidget);
    expect(find.text('0筆'), findsOneWidget);
    await close(t);
  });

  testWidgets('置顶后计数、星标、筛选与搜索联动，取消置顶保留原账单', (t) async {
    await open(t);
    Future<void> tap(Finder item) async {
      await t.tap(item);
      await t.pumpAndSettle();
    }

    await tap(find.byTooltip('更多 已使用'));
    await tap(find.text('置顶标签'));
    final star = find.byKey(ValueKey('pinned-$used'));
    expect(star, findsOneWidget);
    await tap(find.text('置顶 1'));
    expect(find.text('未使用'), findsNothing);
    await t.enterText(find.byType(TextField), '未使用');
    await t.pumpAndSettle();
    expect(find.byType(BeeEmptyState), findsOneWidget);
    await tap(find.text('全部 2'));
    expect(find.byKey(ValueKey('tag-$unused')), findsOneWidget);
    expect(find.text('已使用'), findsNothing);
    await t.enterText(find.byType(TextField), '');
    await t.pumpAndSettle();
    await tap(find.byTooltip('更多 已使用'));
    await tap(find.text('取消置顶'));
    expect(find.text('置顶 0'), findsOneWidget);
    expect(star, findsNothing);
    expect((await repo.getTagsForTransaction(tx)).single.id, used);
    await close(t);
  });

  for (final locale in [const Locale('zh', 'TW'), const Locale('en')]) {
    testWidgets('320 宽深色大字 $locale 长标签不遮挡用量和菜单', (t) async {
      const name = '国际项目上海客户现场调研交通餐饮差旅待报销';
      final id = await repo.createTag(name: name, color: '#298a81');
      await open(t, compact: true, locale: locale);
      final usage = t.getRect(find.byKey(ValueKey('tag-usage-$id')));
      final label = t.getRect(find.text(name));
      expect(label.overlaps(usage), isFalse);
      final l = AppLocalizations.of(t.element(find.byType(TagManagePage)));
      final menu = find.byTooltip('${l.commonMore} $name');
      expect(t.getRect(menu).left, greaterThanOrEqualTo(usage.right));
      await t.tap(menu);
      await t.pumpAndSettle();
      expect(find.text(l.tagPin), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('业务组件真实预览读取计数颜色、进入原写入流程且空态可用', (t) async {
    await open(t, page: const LiveTagLibraryPreview());
    final preview = t.widget<BeeTagLibrary>(find.byType(BeeTagLibrary));
    expect(preview.enabled, isFalse);
    expect(preview.items.singleWhere((x) => x.tag.id == '$used').count, '1笔');
    expect(preview.items.singleWhere((x) => x.tag.id == '$used').tag.color,
        const Color(0xff219c9c));
    await t.tap(find.widgetWithText(BeeButton, '标签管理'));
    await t.pumpAndSettle();
    expect(find.byType(TagManagePage), findsOneWidget);
    await t.tap(find.byTooltip('新增标签'));
    await t.pumpAndSettle();
    expect(find.byType(TagEditPage), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await close(t);
    await repo.deleteTag(used);
    await repo.deleteTag(unused);
    await open(t, page: const LiveTagLibraryPreview());
    expect(find.byType(BeeEmptyState), findsOneWidget);
    await close(t);
  });
  testWidgets('标签导入拒绝错误扩展和无标签内容，不写仓库', (t) async {
    await open(t);
    files.selection = '/qa.txt';
    await tool(t, '导入标签');
    expect(await repo.getAllTags(), hasLength(2));
    expect(find.byType(BeeDialog), findsNothing);
    files.selection = '/qa.yml';
    files.content = 'ledgers:\n  items:\n    - name: Wrong scope\n';
    await tool(t, '导入标签');
    expect(await repo.getAllTags(), hasLength(2));
    expect(await db.customSelect('SELECT * FROM ledgers').get(), hasLength(1));
    expect(find.byType(BeeDialog), findsNothing);
    await close(t);
  });
  testWidgets('真实计数与原标签颜色，独立删除取消/确认不丢账单', (t) async {
    await open(t);
    expect(find.text('1笔'), findsOneWidget);
    expect(find.text('0笔'), findsOneWidget);
    await t.tap(find.byTooltip('更多 未使用'));
    await t.pumpAndSettle();
    await t.tap(find.text('删除标签').last);
    await t.pumpAndSettle();
    expect(find.byType(BeeDialog), findsOneWidget);
    await t.tap(find.text('取消'));
    await t.pumpAndSettle();
    expect(await repo.getTagById(unused), isNotNull);
    await t.tap(find.byTooltip('更多 未使用'));
    await t.pumpAndSettle();
    await t.tap(find.text('删除标签').last);
    await t.pumpAndSettle();
    await t.tap(find.text('删除').last);
    await t.pumpAndSettle();
    expect(await repo.getTagById(unused), isNull);
    expect((await repo.getTagsForTransaction(tx)).single.id, used);
    expect(await repo.getTransactionsByLedger(1), hasLength(1));
    await close(t);
  });
  testWidgets('分享调用原YAML服务并仅导出标签，平台文件适配独立', (t) async {
    await open(t);
    await tool(t, '分享标签');
    await t.pumpAndSettle();
    expect(files.exports, hasLength(1));
    final info = ConfigExportService.detectContent(files.exports.single);
    expect(info.hasTags, isTrue);
    expect(info.hasLedgers, isFalse);
    expect(info.hasAi, isFalse);
    expect((await repo.getAllTags()), hasLength(2));
    await close(t);
  });
  testWidgets('导入选择取消与模式取消不写，合并确认用真实仓储', (t) async {
    await open(t);
    await tool(t, '导入标签');
    expect((await repo.getAllTags()), hasLength(2));
    files.selection = '/qa.yml';
    await tool(t, '导入标签');
    expect(find.text('选择导入模式'), findsOneWidget);
    await t.tap(find.text('取消'));
    await t.pumpAndSettle();
    expect((await repo.getAllTags()), hasLength(2));
    await tool(t, '导入标签');
    await t.tap(find.text('合并'));
    await t.pumpAndSettle();
    expect(find.text('核对变更'), findsOneWidget);
    await t.tap(find.text('确定').last);
    await t.pumpAndSettle();
    expect(await repo.getTagByName('Imported'), isNotNull);
    expect((await repo.getAllTags()), hasLength(3));
    expect(await repo.getTransactionsByLedger(1), hasLength(1));
    await close(t);
  });
  testWidgets('覆盖写入失败回滚，重试只清未使用并保留已用关系', (t) async {
    files.selection = '/qa.yaml';
    repo.failImport = true;
    await open(t);
    await tool(t, '导入标签');
    await t.tap(find.text('覆盖'));
    await t.pumpAndSettle();
    expect(find.text('核对变更'), findsOneWidget);
    await t.tap(find.text('确定').last);
    await t.pumpAndSettle();
    expect(await repo.getTagById(unused), isNotNull);
    expect(await repo.getTagById(used), isNotNull);
    repo.failImport = false;
    await tool(t, '导入标签');
    await t.tap(find.text('覆盖'));
    await t.pumpAndSettle();
    expect(find.text('核对变更'), findsOneWidget);
    await t.tap(find.text('确定').last);
    await t.pumpAndSettle();
    expect(await repo.getTagById(unused), isNull);
    expect(await repo.getTagById(used), isNotNull);
    expect(await repo.getTagByName('Imported'), isNotNull);
    expect((await repo.getTagsForTransaction(tx)).single.id, used);
    await close(t);
  });
  testWidgets('长列表工具弹窗取消保持滚动位置，320深色140%可操作', (t) async {
    for (var i = 0; i < 50; i++) {
      await repo.createTag(name: '长标签$i', color: '#219c9c');
    }
    await open(t, compact: true);
    final scroll = find
        .descendant(
            of: find.byType(ReorderableListView),
            matching: find.byType(Scrollable))
        .first;
    await t.drag(scroll, const Offset(0, -600));
    await t.pumpAndSettle();
    final before = t.state<ScrollableState>(scroll).position.pixels;
    expect(before, greaterThan(0));
    await tool(t, '生成默认标签');
    await t.tap(find.text('取消'));
    await t.pumpAndSettle();
    expect(t.state<ScrollableState>(scroll).position.pixels, before);
    expect(t.takeException(), isNull);
    await close(t);
  });
  testWidgets('真实流读取失败可重试，空态保留默认生成入口', (t) async {
    repo.failWatchOnce = true;
    await open(t);
    expect(find.text('重试'), findsOneWidget);
    await t.tap(find.text('重试'));
    await t.pumpAndSettle();
    expect(find.byType(ReorderableListView), findsOneWidget);
    await close(t);
    await repo.deleteTag(used);
    await repo.deleteTag(unused);
    await open(t);
    expect(find.text('暂无标签'), findsOneWidget);
    await t.tap(find.text('生成默认标签'));
    await t.pumpAndSettle();
    await t.tap(find.text(
        AppLocalizations.of(t.element(find.byType(TagManagePage)))
            .commonConfirm));
    await t.pumpAndSettle();
    expect((await repo.getAllTags()).length, greaterThan(10));
    expect(await repo.getTransactionsByLedger(1), hasLength(1));
    await close(t);
  });
}
