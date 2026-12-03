import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:beecount/cloud/recurring/cloud_recurring_rules.dart';
import 'package:beecount/data/db.dart';
import 'package:beecount/l10n/app_localizations.dart';
import 'package:beecount/pages/transaction/recurring/cloud_recurring_page.dart';
import 'package:beecount/pages/transaction/recurring_transaction_page.dart';
import 'package:beecount/pages/transaction/recurring/bindings/recurring_bill_controls.dart';
import 'package:beecount/providers.dart';
import 'package:beecount/styles/header_skins.dart';
import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  setUp(() => SharedPreferences.setMockInitialValues({}));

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

    // Offline refresh failure must NOT wipe the local session.
    expect(await auth.tryRefreshSession(), isFalse);
    expect(auth.cachedCurrentUser?.id, 'u-1');
    expect((await auth.currentUser)?.id, 'u-1');
    expect(prefs.getString(sessionKey), isNotNull);

    // Explicit 401 rejection from server MUST clear the local session.
    mode = 'reject';
    expect(await auth.tryRefreshSession(), isFalse);
    expect(auth.cachedCurrentUser, isNull);
    expect(prefs.getString(sessionKey), isNull);
  });
}
