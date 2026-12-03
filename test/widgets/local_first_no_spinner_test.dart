import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/recurring/cloud_recurring_rules.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/data/repositories/local/local_repository.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/currency/exchange_rate_page.dart';
import 'package:beecount/pages/tag/widgets/tag_selector.dart';
import 'package:beecount/pages/transaction/recording/bindings/recording_category_section.dart';
import 'package:beecount/pages/transaction/recurring/bindings/recurring_bill_controls.dart';
import 'package:beecount/pages/transaction/recurring/bindings/recurring_editor_controls.dart';
import 'package:beecount/pages/transaction/recurring/cloud_recurring_page.dart';
import 'package:beecount/pages/transaction/recurring/cloud_rule_editor.dart';
import 'package:beecount/pages/transaction/recurring_transaction_edit_page.dart';
import 'package:beecount/pages/transaction/recurring_transaction_page.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/services/currency/rate_math.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_business_ui/recurring_editor.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

class _RecordingRateRepo extends LocalRepository {
  _RecordingRateRepo(super.db);
  ({String base, String quote, String rate})? savedRate;

  @override
  Future<DateTime?> getLastFetchedAt(String base) async => DateTime.now();

  @override
  Future<void> setOverride({
    required String base,
    required String quote,
    required String rate,
  }) async {
    await super.setOverride(base: base, quote: quote, rate: rate);
    savedRate = (base: base, quote: quote, rate: rate);
  }
}

class _CountingCategoryRepo extends LocalRepository {
  _CountingCategoryRepo(super.db);
  int readings = 0;

  @override
  Stream<List<({Category category, int transactionCount})>>
      watchCategoriesWithCount() {
    return super.watchCategoriesWithCount().map((rows) {
      readings++;
      return rows;
    });
  }
}

class _MutableRuleBook extends CloudRuleBook {
  _MutableRuleBook({required bool offline})
      : super(
          BeeCountCloudProvider(),
          Ledger(
            id: 1,
            name: 'Local-First Book',
            currency: 'CNY',
            type: 'personal',
            createdAt: DateTime(2026),
            myRole: 'owner',
            memberCount: 1,
            isShared: false,
            monthStartDay: 1,
          ),
          'test-scope',
          {
            'time_zone': 'UTC',
            'scheduler_enabled': true,
            'can_create': true,
            'items': [
              {
                'id': 'rule-1',
                'status': 'active',
                'can_edit': true,
                'revision': 1,
                'next_local': '2050-01-01',
                'data': {
                  'rule': {
                    'name': 'Cached Rent',
                    'time_zone': 'UTC',
                    'starts_at': '2050-01-01',
                    'frequency': 'monthly',
                    'interval': 1,
                    'transaction': {'tx_type': 'expense', 'amount': 3200},
                  },
                },
              },
            ],
            'accounts': <RuleJson>[],
            'categories': <RuleJson>[],
          },
          offline,
        );

  int confirmedEdits = 0;

  @override
  Future<RuleJson> change(RuleJson payload) async {
    if (payload['confirm'] == true) confirmedEdits++;
    return {
      'next_occurrences': ['2050-01-01T00:00:00Z'],
    };
  }
}

CloudRuleBook _sampleBook({bool offline = false}) => CloudRuleBook(
      BeeCountCloudProvider(),
      Ledger(
        id: 1,
        name: 'Local-First Book',
        currency: 'CNY',
        type: 'personal',
        createdAt: DateTime(2026),
        myRole: 'owner',
        memberCount: 1,
        isShared: false,
        monthStartDay: 1,
      ),
      'test-scope',
      {
        'time_zone': 'Asia/Shanghai',
        'scheduler_enabled': true,
        'can_create': true,
        'items': [
          {
            'id': 'rule-1',
            'status': 'active',
            'can_edit': true,
            'revision': 1,
            'next_local': '2030-01-01',
            'data': {
              'rule': {
                'name': 'Cached Rent',
                'time_zone': 'Asia/Shanghai',
                'starts_at': '2030-01-01',
                'frequency': 'monthly',
                'interval': 1,
                'transaction': {
                  'tx_type': 'expense',
                  'amount': 3200,
                },
              },
            },
          },
        ],
        'accounts': <RuleJson>[],
        'categories': <RuleJson>[],
      },
      offline,
    );

void main() {
  setUpAll(tz.initializeTimeZones);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CloudServiceStore.resetRecurringSupportCacheForTesting();
  });

  testWidgets(
      'CloudRecurringPage renders local cache immediately with zero spinner '
      'while live network fetch is still pending', (tester) async {
    final neverCompletes = Completer<CloudRuleBook>();
    final cachedBook = _sampleBook();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          displayHeaderSkinProvider.overrideWithValue(kHeaderSkinNone),
          headerSkinsEnabledProvider.overrideWithValue(false),
          currentLedgerIdProvider.overrideWith((ref) => 1),
          cachedCloudRuleBookProvider(1)
              .overrideWith((ref) async => cachedBook),
          cloudRuleBookProvider(1)
              .overrideWith((ref) => neverCompletes.future),
          pendingRecurringProvider(1)
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const CloudRecurringPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(BeeRecurringBillCard), findsOneWidget);
    expect(find.text('Cached Rent'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    neverCompletes.completeError(RecurringRuleException(403, 'Access revoked'));
    await tester.pumpAndSettle();
    expect(find.text('Cached Rent'), findsNothing);
  });

  testWidgets(
      'RecurringTransactionPage routes immediately to local bills in local '
      'mode without waiting on cloudRecurringModeProvider spinner',
      (tester) async {
    final pendingMode = Completer<bool>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          displayHeaderSkinProvider.overrideWithValue(kHeaderSkinNone),
          headerSkinsEnabledProvider.overrideWithValue(false),
          activeCloudConfigProvider
              .overrideWith((ref) async => CloudServiceConfig.localStorage()),
          cloudRecurringModeProvider.overrideWith((ref) => pendingMode.future),
          allRecurringTransactionsProvider
              .overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(
          theme: beeTheme(),
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const RecurringTransactionPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(RecurringBillsControls), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  test(
      'BeeCountCloudAuthService keeps persisted session intact on transient '
      'offline error during refresh, and clears only on 401/403 rejection',
      () async {
    var mode = 'offline';
    final client = MockClient((request) async {
      if (request.url.path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode({
            'access_token': 'expired-access',
            'refresh_token': 'refresh-token-1',
            'expires_in': -10,
            'user': {'id': 'u-1', 'email': 'tester@example.com'},
            'device_id': 'dev-1',
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/refresh')) {
        if (mode == 'offline') {
          throw const SocketException('Network unreachable');
        }
        return http.Response(jsonEncode({'detail': 'revoked'}), 401);
      }
      return http.Response('{}', 200);
    });

    final auth = BeeCountCloudAuthService(
      baseUrl: 'https://cloud.example.com',
      apiPrefix: '/api/v1',
      httpClient: client,
    );
    addTearDown(auth.dispose);

    await auth.signInWithEmail(
      email: 'tester@example.com',
      password: 'secret',
    );
    expect(auth.cachedCurrentUser?.id, 'u-1');
    final prefs = await SharedPreferences.getInstance();
    final sessionKey = prefs.getKeys().singleWhere(
        (key) => key.startsWith('beecount_cloud_session_'));

    // Offline refresh failure must NOT wipe the local session and must report
    // a transient CloudNetworkException rather than CloudNotAuthenticatedException.
    expect(await auth.tryRefreshSession(), isFalse);
    expect(auth.cachedCurrentUser?.id, 'u-1');
    expect((await auth.currentUser)?.id, 'u-1');
    expect(prefs.getString(sessionKey), isNotNull);
    await expectLater(
      auth.requireAccessToken(),
      throwsA(isA<CloudNetworkException>()),
    );

    // Explicit 401 rejection from server MUST clear the local session.
    mode = 'reject';
    expect(await auth.tryRefreshSession(), isFalse);
    expect(auth.cachedCurrentUser, isNull);
    expect(prefs.getString(sessionKey), isNull);
    await expectLater(
      auth.requireAccessToken(),
      throwsA(isA<CloudNotAuthenticatedException>()),
    );
  });

  testWidgets(
      'ExchangeRatePage never displays or saves old base rates while switching base currency',
      (tester) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    final repo = _RecordingRateRepo(db);
    final newRate = Completer<void>();
    tester.view.physicalSize = const Size(415, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(overrides: [
      baseCurrencyProvider.overrideWith((_) => 'CNY'),
      currentLedgerIdProvider.overrideWith((_) => 1),
      repositoryProvider.overrideWithValue(repo),
      usedCurrenciesProvider.overrideWith((_) async => {'CNY', 'USD', 'JPY'}),
      effectiveRatesProvider.overrideWith((ref) async {
        final base = ref.watch(baseCurrencyProvider);
        if (base == 'USD') await newRate.future;
        return {
          'JPY': EffectiveRate(
            rate: base == 'CNY' ? '0.048' : '0.0068',
            manual: true,
          ),
        };
      }),
    ]);
    addTearDown(container.dispose);
    addTearDown(db.close);

    await tester.runAsync(() => repo.getAllLedgers());
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        theme: beeTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ExchangeRatePage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('1 JPY = 0.0480000 CNY'), findsOneWidget);

    container.read(baseCurrencyProvider.notifier).state = 'USD';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(find.widgetWithText(BeeExchangeRateRow, '1 JPY = 0.0480000 USD'),
        findsNothing);
    expect(repo.savedRate, isNull);

    newRate.complete();
    await tester.pumpAndSettle();
    expect(find.text('1 JPY = 0.00680000 USD'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test(
      'LocalRepository rechecks Cloud ownership inside SQLite transaction so queued postings never duplicate',
      () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    var cloudOwns = false;
    final repo = LocalRepository(db, cloudExecutesRecurring: () async {
      return cloudOwns;
    });
    final ledgerId = await repo.createLedger(name: 'QA', currency: 'CNY');
    final due = DateTime(2026, 12, 3);
    final recurringId = await repo.addRecurringTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 80,
      frequency: 'daily',
      interval: 1,
      startDate: due,
    );

    final locked = Completer<void>();
    final release = Completer<void>();
    final holding = db.transaction(() async {
      await db.select(db.ledgers).get();
      locked.complete();
      await release.future;
    });
    await locked.future;

    final queued = repo.generateRecurringOccurrence(
        recurringId: recurringId, scheduledDate: due);
    await Future<void>.delayed(Duration.zero);
    cloudOwns = true;
    release.complete();
    await holding;
    await queued;

    expect(await db.select(db.transactions).get(), isEmpty);
  });

  test(
      'categoriesWithCountProvider disposes SQLite stream on close while recordingCategoriesProvider picks up category edits',
      () async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = _CountingCategoryRepo(db);
    final ledgerId = await repo.createLedger(name: 'QA', currency: 'CNY');
    final foodId = await repo.createCategory(name: 'OldFood', kind: 'expense');

    final container = ProviderContainer(overrides: [
      repositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    // 1. categoriesWithCountProvider stops querying after page closes
    final management =
        container.listen(categoriesWithCountProvider, (_, __) {});
    await container.read(categoriesWithCountProvider.future);
    expect(repo.readings, 1);
    management.close();
    await container.pump();
    await repo.addTransaction(
      ledgerId: ledgerId,
      type: 'expense',
      amount: 10,
      happenedAt: DateTime(2026, 12, 3),
      categoryId: foodId,
    );
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(repo.readings, 1);

    // 2. recordingCategoriesProvider refreshes when category mutations bump categoryListRefreshProvider
    final query = (ledgerId: ledgerId, kind: 'expense');
    final first =
        await container.read(recordingCategoriesProvider(query).future);
    expect(first.map((c) => c.name), contains('OldFood'));

    await repo.createCategory(name: 'MilkTea', kind: 'expense');
    container.read(categoryListRefreshProvider.notifier).state++;
    final second =
        await container.read(recordingCategoriesProvider(query).future);
    expect(second.map((c) => c.name), contains('MilkTea'));
  });

  testWidgets(
      'TagSelector keeps list visible on same-ledger refresh but fails closed across ledger switches',
      (tester) async {
    final sameLedgerRefresh = Completer<List<Tag>>();
    final sharedTagsLoading = Completer<List<Tag>>();
    var personalCalls = 0;
    final personalTag = Tag(
      id: 42,
      name: 'PersonalSecretTag',
      color: '#FF0000',
      sortOrder: 0,
      createdAt: DateTime(2026),
    );
    final container = ProviderContainer(overrides: [
      currentLedgerIdProvider.overrideWith((_) => 1),
      canCreateTagForCurrentLedgerProvider
          .overrideWith((ref) => ref.watch(currentLedgerIdProvider) == 1),
      tagsForCurrentLedgerProvider.overrideWith((ref) async {
        ref.watch(tagListRefreshProvider);
        final lid = ref.watch(currentLedgerIdProvider);
        if (lid == 1) {
          personalCalls++;
          if (personalCalls == 1) return [personalTag];
          return sameLedgerRefresh.future;
        }
        return sharedTagsLoading.future;
      }),
      recentTagsForCurrentLedgerProvider.overrideWith((ref) async => const []),
    ]);
    addTearDown(container.dispose);

    List<int>? confirmed;
    Widget buildSelector() => UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: beeTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: TagSelector(
                selectedTagIds: const [42],
                onConfirm: (ids) => confirmed = ids,
              ),
            ),
          ),
        );

    // Same-ledger refresh keeps PersonalSecretTag visible without spinner.
    await tester.pumpWidget(buildSelector());
    await tester.pumpAndSettle();
    expect(find.text('PersonalSecretTag'), findsOneWidget);

    container.read(tagListRefreshProvider.notifier).state++;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('PersonalSecretTag'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    sameLedgerRefresh.complete([personalTag]);
    await tester.pumpAndSettle();

    // Close selector, switch to shared editor ledger (2), then reopen mid-reload.
    await tester.pumpWidget(const SizedBox.shrink());
    container.read(currentLedgerIdProvider.notifier).state = 2;
    await tester.pumpWidget(buildSelector());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.text('PersonalSecretTag'), findsNothing);
    final picker = tester.widget<BeeTagPicker>(find.byType(BeeTagPicker));
    expect(picker.confirmEnabled, isFalse);
    expect(confirmed, isNull);

    sharedTagsLoading.complete(const []);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('CloudRecurringPage immediately retries when reopened after error',
      (tester) async {
    var healthy = false;
    var requests = 0;
    final container = ProviderContainer(overrides: [
      displayHeaderSkinProvider.overrideWithValue(kHeaderSkinNone),
      headerSkinsEnabledProvider.overrideWithValue(false),
      currentLedgerIdProvider.overrideWith((_) => 1),
      beecountCloudProviderInstance.overrideWith((_) async => null),
      pendingRecurringProvider(1).overrideWith((_) => Stream.value(const [])),
      cloudRuleBookProvider(1).overrideWith((_) async {
        requests++;
        if (!healthy) throw RecurringRuleException(503, 'outage');
        return _sampleBook();
      }),
    ]);
    addTearDown(container.dispose);

    Widget view() => UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en'),
            theme: beeTheme(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CloudRecurringPage(),
          ),
        );

    await tester.pumpWidget(view());
    await tester.pumpAndSettle();
    expect(requests, 1);
    expect(find.text('Cached Rent'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    healthy = true;
    await tester.pumpWidget(view());
    await tester.pumpAndSettle();

    expect(requests, 2);
    expect(find.text('Cached Rent'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'CloudRuleEditor opened from cached snapshot submits online once live refresh completes',
      (tester) async {
    final cached = _MutableRuleBook(offline: true);
    final live = _MutableRuleBook(offline: false);
    final response = Completer<CloudRuleBook>();
    tester.view.physicalSize = const Size(415, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(overrides: [
      displayHeaderSkinProvider.overrideWithValue(kHeaderSkinNone),
      headerSkinsEnabledProvider.overrideWithValue(false),
      currentLedgerIdProvider.overrideWith((_) => 1),
      cachedCloudRuleBookProvider(1).overrideWith((_) async => cached),
      cloudRuleBookProvider(1).overrideWith((_) => response.future),
      pendingRecurringProvider(1).overrideWith((_) => Stream.value(const [])),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        theme: beeTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CloudRecurringPage(),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cached Rent'));
    await tester.pumpAndSettle();
    expect(find.byType(CloudRuleEditor), findsOneWidget);

    response.complete(live);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recurring-editor-save')));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    final drafts =
        prefs.getKeys().where((k) => k.startsWith('recurring-draft.'));
    expect(cached.confirmedEdits + live.confirmedEdits, 1);
    expect(drafts, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'RecurringTransactionEditPage preserves unsaved local input if server capability upgrades mid-edit',
      (tester) async {
    final db = BeeDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = LocalRepository(db);
    const address = 'https://legacy-upgrade.example';
    const config = CloudServiceConfig(
      type: CloudBackendType.beecountCloud,
      name: 'Legacy Cloud',
      beecountCloudBaseUrl: address,
    );
    final version = Completer<void>();
    await tester.runAsync(() async {
      await CloudServiceStore().saveAndActivate(config);
      await CloudServiceStore.recordCloudRecurringSupport(
        baseUrl: address,
        apiPrefix: '/api/v1',
        supported: false,
      );
      await db.customStatement(
          "INSERT INTO ledgers(id,name,currency) VALUES(1,'QA','CNY')");
    });
    tester.view.physicalSize = const Size(415, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(overrides: [
      displayHeaderSkinProvider.overrideWithValue(kHeaderSkinNone),
      headerSkinsEnabledProvider.overrideWithValue(false),
      activeCloudConfigProvider.overrideWith((_) async => config),
      repositoryProvider.overrideWithValue(repo),
      databaseProvider.overrideWithValue(db),
      currentLedgerIdProvider.overrideWith((_) => 1),
      currentLedgerCurrencyProvider.overrideWithValue('CNY'),
      cachedCloudRuleBookProvider(1).overrideWith((_) async => null),
      cloudRuleBookProvider(1)
          .overrideWith((_) async => _MutableRuleBook(offline: false)),
      pendingRecurringProvider(1).overrideWith((_) => Stream.value(const [])),
      beecountCloudServerInfoProvider.overrideWith((_) async {
        await version.future;
        await CloudServiceStore.recordCloudRecurringSupport(
          baseUrl: address,
          apiPrefix: '/api/v1',
          supported: true,
        );
        return const BeeCountCloudServerVersion(
          name: 'Cloud',
          version: '1.42.0',
          capabilities: {'recurring_rules_v1'},
        );
      }),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('en'),
        theme: beeTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RecurringTransactionEditPage(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(RecurringEditorControls), findsOneWidget);

    final form = tester
        .widget<BeeRecurringEditorForm>(find.byType(BeeRecurringEditorForm));
    await tester.enterText(
      find.byWidgetPredicate(
          (w) => w is TextField && w.controller == form.noteController),
      'unsaved local note',
    );
    expect(find.text('unsaved local note'), findsOneWidget);

    version.complete();
    await tester.pumpAndSettle();
    expect(find.byType(RecurringEditorControls), findsOneWidget);
    expect(find.byType(CloudRecurringPage), findsNothing);
    expect(find.text('unsaved local note'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
