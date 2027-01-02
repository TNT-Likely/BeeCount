import 'dart:convert';

import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/main.dart' show MainApp;
import 'package:beecount/pages/main/home_page.dart';
import 'package:beecount/pages/transaction/category_detail/widgets/category_detail_sections.dart';
import 'package:beecount/pages/transaction/search/bindings/search_results.dart';
import 'package:beecount/pages/transaction/search_page.dart';
import 'package:beecount/pages/transaction/transaction_editor_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/utils/shared_ledger_picker_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_widget/home_widget.dart';
import 'package:integration_test/integration_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'category_parent_live_test.dart'
    show api, request, runId, origin, email, password, appId;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final cases = <Map<String, String>>[];
  binding.reportData = {
    'run_id': runId,
    'scenario': 'parent-category-recording',
    'cases': cases
  };

  void pass(String id, String detail) {
    cases.add({'id': id, 'status': 'PASS', 'detail': detail});
    debugPrint('QA_PASS_$id');
  }

  testWidgets('一级直属记账经共享账本往返并与统计、搜索和导出一致', (tester) async {
    expect(appId, 'com.tntlikely.beecount.qa');
    expect((await PackageInfo.fromPlatform()).packageName, appId);
    expect(runId.startsWith('beecount-qa-'), isTrue);
    final identity = await api('GET', '/__qa__/identity');
    expect(identity['run_id'], runId);
    expect(identity['database_is_isolated'], isTrue);
    await HomeWidget.setAppGroupId('group.com.tntlikely.beecount.qa');

    final editorCredentials = {
      'email': email,
      'password': password,
      'client_type': 'app',
      'device_name': runId,
    };
    final registration =
        await request('POST', '/api/v1/auth/register', body: editorCredentials);
    final editor = registration.statusCode == 409
        ? await api('POST', '/api/v1/auth/login', body: editorCredentials)
        : jsonDecode(registration.body);
    final editorToken = editor['access_token'] as String;
    final attempt = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final owner = await api('POST', '/api/v1/auth/register', body: {
      'email': 'owner-$attempt-$email',
      'password': password,
      'client_type': 'web',
    });
    final ownerToken = owner['access_token'] as String;
    final ledgerSyncId = 'parent-recording-$runId-$attempt';
    const ledgerName = 'QA 一级分类记账';
    const parentName = 'QA 餐饮';
    const childName = 'QA 午餐';
    const appNote = 'QA 一级直属';
    const childNote = 'QA 二级午餐';
    const otherNote = 'QA 购物';
    const ownerNote = 'QA 网页直属';
    final writePath = '/api/v1/write/ledgers/$ledgerSyncId';
    await api('POST', '/api/v1/write/ledgers', token: ownerToken, body: {
      'ledger_id': ledgerSyncId,
      'ledger_name': ledgerName,
      'currency': 'CNY',
    });
    Future<String> createCategory(String name, {String? parent}) async {
      final result =
          await api('POST', '$writePath/categories', token: ownerToken, body: {
        'base_change_id': 0,
        'name': name,
        'kind': 'expense',
        if (parent != null) 'level': 2,
        if (parent != null) 'parent_sync_id': parent,
      });
      return result['entity_id'] as String;
    }

    Future<String> createExpense(
        String category, int amount, String note) async {
      final result = await api('POST', '$writePath/transactions',
          token: ownerToken,
          body: {
            'base_change_id': 0,
            'tx_type': 'expense',
            'category_id': category,
            'amount': amount,
            'happened_at': DateTime.now().toUtc().toIso8601String(),
            'note': note,
          });
      return result['entity_id'] as String;
    }

    final parentSyncId = await createCategory(parentName);
    final childSyncId = await createCategory(childName, parent: parentSyncId);
    final otherSyncId = await createCategory('QA 日用品');
    final childTxId = await createExpense(childSyncId, 80, childNote);
    await createExpense(otherSyncId, 10, otherNote);
    final invite = await api('POST', '/api/v1/ledgers/$ledgerSyncId/invites',
        token: ownerToken, body: {'role': 'editor'});
    await api('POST', '/api/v1/invites/${invite['code']}/accept',
        token: editorToken);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('welcome_shown', true);
    await prefs.setString('selected_language', 'zh');
    await CloudServiceStore().saveAndActivate(const CloudServiceConfig(
      type: CloudBackendType.beecountCloud,
      name: 'Isolated QA Cloud',
      beecountCloudBaseUrl: origin,
      beecountCloudEmail: email,
      beecountCloudPassword: password,
    ));
    final container = ProviderContainer();
    final repo = container.read(repositoryProvider) as LocalRepository;
    final localCategories = await repo.getAllCategories();
    final localParent = localCategories
            .where((c) => c.name == parentName && c.kind == 'expense')
            .firstOrNull
            ?.id ??
        await repo.createCategory(name: parentName, kind: 'expense');
    final runtime = (await container.read(activeCloudRuntimeProvider.future))!;
    final cloud = runtime.provider! as BeeCountCloudProvider;
    expect(cloud.baseUrl, origin);
    await cloud.auth.signInWithEmail(email: email, password: password);
    final engine = runtime.syncEngine!;
    await engine.syncLedgersFromServer();
    final ledger = (await repo.getAllLedgers())
        .singleWhere((ledger) => ledger.syncId == ledgerSyncId);
    expect(ledger.myRole, 'editor');
    Future<void> sync() async {
      final result = await engine
          .sync(ledgerId: ledger.id.toString())
          .timeout(const Duration(seconds: 60));
      expect(result.error, isNull);
    }

    await sync();
    final parentId = syntheticIdForSyncId(parentSyncId);
    final childId = syntheticIdForSyncId(childSyncId);
    final child = await repo
        .watchCategory(childId)
        .first
        .timeout(const Duration(seconds: 5));
    expect(child?.parentId, parentId);
    final imported = (await repo.getTransactionsByLedger(ledger.id))
        .singleWhere((tx) => tx.syncId == childTxId);
    expect(imported.categorySyncIdOverride, childSyncId);
    pass('P01', '真实邀请加入后拉取 Owner 二级交易和父子关系');

    container.read(currentLedgerIdProvider.notifier).state = ledger.id;
    await prefs.setInt('current_ledger_id', ledger.id);
    await container.read(primaryColorInitProvider.future);
    await container.read(themeModeInitProvider.future);
    container.read(themeModeProvider.notifier).state = ThemeMode.light;
    await container
        .read(languageProvider.notifier)
        .setLanguage(const Locale('zh'));
    container.read(appInitStateProvider.notifier).state = AppInitState.ready;
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const MainApp()));

    Finder keyed(String key) => find.byKey(ValueKey(key));
    Future<void> waitFor(Finder finder) async {
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (finder.evaluate().isNotEmpty) return;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await binding.takeScreenshot('failure-$runId');
      fail('可见元素未出现 $finder');
    }

    Future<void> tap(Finder finder) async {
      await waitFor(finder);
      await tester.ensureVisible(finder.first);
      await tester.tap(finder.first);
      await tester.pump(const Duration(milliseconds: 500));
    }

    await waitFor(find.byType(HomePage));
    await tap(find.text('记账'));
    await waitFor(find.byType(TransactionEditorPage));
    await tap(keyed('recording-key-2'));
    await tap(keyed('recording-key-0'));
    await tap(keyed('recording-category-$parentId'));
    await waitFor(keyed('recording-category-$childId'));
    await tester.enterText(keyed('recording-note'), appNote);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 400));
    await binding.takeScreenshot('01-app-parent-recording');
    await tap(keyed('recording-save'));
    final saved = (await repo
            .watchTransactionsWithCategoryAll(ledgerId: ledger.id)
            .map((rows) => rows.where((row) => row.t.note == appNote))
            .firstWhere((rows) => rows.isNotEmpty)
            .timeout(const Duration(seconds: 10)))
        .single
        .t;
    expect((saved.amount, saved.categoryId, saved.categorySyncIdOverride),
        (20, null, parentSyncId));
    await sync();
    pass('P02', 'Editor 在正式记账页点击一级分类后保存，实际写入 Owner 一级 ID');

    final query = 'ledger_id=$ledgerSyncId&category_sync_id=$parentSyncId';
    final family = await api(
        'GET', '/api/v1/read/workspace/transactions?$query',
        token: ownerToken);
    final direct = await api(
        'GET', '/api/v1/read/workspace/transactions?$query&direct_only=true',
        token: ownerToken);
    expect((family['items'] as List).map((tx) => tx['id']),
        unorderedEquals([childTxId, saved.syncId]));
    expect((direct['items'] as List).single['id'], saved.syncId);
    final csv = await request('GET',
        '/api/v1/read/workspace/transactions.csv?$query&direct_only=true',
        token: ownerToken);
    expect(csv.statusCode, 200);
    final csvText = utf8.decode(csv.bodyBytes);
    expect(csvText, contains(appNote));
    expect(csvText, isNot(contains(childNote)));
    expect(csvText.split('\n').where((line) => line.isNotEmpty).length, 2);
    final analytics = await api('GET',
        '/api/v1/read/workspace/analytics?ledger_id=$ledgerSyncId&scope=all',
        token: ownerToken);
    final food = (analytics['category_ranks'] as List)
        .singleWhere((rank) => rank['category_id'] == parentSyncId);
    expect((food['total'], food['direct_total']), (100, 20));
    expect((food['sub_categories'] as List).single['total'], 80);
    pass('P03', 'Cloud 计算家族 100、直属 20、二级 80，直属筛选和 CSV 都只有 App 新写的一笔');

    await tap(find.text('洞察'));
    final expand = keyed('analytics-category-expand-$parentId');
    await waitFor(expand);
    await tap(expand);
    await tap(keyed('analytics-child-direct:$parentId'));
    await waitFor(find.text('$parentName · 未细分'));
    final sections = tester
        .widget<CategoryDetailSections>(find.byType(CategoryDetailSections));
    expect(sections.data.share, closeTo(.2, 1e-8));
    expect(sections.data.rows.single.t.syncId, saved.syncId);
    await binding.takeScreenshot('02-app-direct-detail');
    await tap(find.byTooltip('更多'));
    await tap(find.text('搜索'));
    await waitFor(find.byType(SearchPage));
    await waitFor(find.text('$parentName · 未细分'));
    final loadedSearch = find.byWidgetPredicate(
      (widget) => widget is SearchResults && !widget.data.loading,
      description: '已读取的交易搜索结果',
    );
    await waitFor(loadedSearch);
    final search = tester.widget<SearchResults>(loadedSearch).data;
    expect(search.error, isNull);
    expect((search.filter.category?.id, search.filter.directOnly),
        (parentId, true));
    expect(search.results.map((row) => row.t.syncId), [saved.syncId]);
    await binding.takeScreenshot('03-app-direct-search');
    pass('P04', '统计未细分进入直属详情，占父子家族 20%，搜索沿用直属范围');

    final ownerTxId = await createExpense(parentSyncId, 25, ownerNote);
    await sync();
    final ownerTx = (await repo.getTransactionsByLedger(ledger.id))
        .singleWhere((tx) => tx.syncId == ownerTxId);
    expect((
      ownerTx.note,
      ownerTx.amount,
      ownerTx.categoryId,
      ownerTx.categorySyncIdOverride
    ), (
      ownerNote,
      25,
      null,
      parentSyncId
    ));
    expect((await repo.getCategoryById(localParent))!.name, parentName);
    await waitFor(find.byWidgetPredicate(
      (widget) =>
          widget is SearchResults &&
          !widget.data.loading &&
          widget.data.results.any((row) => row.t.syncId == ownerTxId),
      description: '直属搜索收到 Cloud 新交易',
    ));
    expect(search.results.map((row) => row.t.syncId),
        unorderedEquals([saved.syncId, ownerTxId]));
    await binding.takeScreenshot('04-app-after-cloud');
    pass('P05', 'Owner 写入一级交易后实时同步到 Editor 的直属搜索，未关联本地同名分类');
    binding.reportData!.addAll({
      'ledger_sync_id': ledgerSyncId,
      'parent_sync_id': parentSyncId,
      'child_sync_id': childSyncId,
      'app_transaction_sync_id': saved.syncId,
      'cloud_transaction_sync_id': ownerTxId,
      'normal_ui_markers': ['25.00', parentName],
      'rollup': {
        'total': food['total'],
        'direct': food['direct_total'],
        'child': 80
      },
    });
    await prefs.setString('qa_run_id', runId);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
