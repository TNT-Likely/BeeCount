import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show ClientException;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/db.dart';
import '../../providers.dart';

import 'recurring_handoff.dart';
export 'recurring_handoff.dart';

final _cloudRuleBookMemoryCache = <String, RuleJson>{};

final cloudRecurringModeProvider = FutureProvider<bool>((ref) async {
  final config = await ref.watch(activeCloudConfigProvider.future);
  if (config.type != CloudBackendType.beecountCloud) return false;
  return ref.watch(cloudServiceStoreProvider).usesCloudRecurringRules();
});

Future<CloudUser?> _cachedOrCurrentUser(BeeCountCloudProvider api) async {
  final auth = api.auth;
  if (auth is BeeCountCloudAuthService) {
    final cached = auth.cachedCurrentUser;
    if (cached != null) return cached;
  }
  return auth.currentUser;
}

Future<void> _attachLocalRefsFallback(
  dynamic repo,
  int ledgerId,
  RuleJson response,
) async {
  if (response['categories'] is! List) {
    final cats = await repo.getAllCategories();
    response['categories'] = [
      for (final c in cats)
        if (c.syncId != null)
          {
            'id': c.syncId,
            'name': c.name,
            'kind': c.kind,
            'icon': c.icon,
            'parent_id': null,
          }
    ];
  }
  if (response['accounts'] is! List) {
    final accounts = await repo.getAccountsForLedger(ledgerId);
    response['accounts'] = [
      for (final a in accounts)
        if (a.syncId != null)
          {'id': a.syncId, 'name': a.name, 'currency': a.currency}
    ];
  }
}

/// Local-First synchronous/disk cache reader for Cloud recurring rules.
/// Never performs network I/O; allows the UI to render immediately while
/// [cloudRuleBookProvider] refreshes in the background.
final cachedCloudRuleBookProvider =
    FutureProvider.family<CloudRuleBook?, int>((ref, id) async {
  ref.watch(activeCloudConfigProvider);
  final api = await ref.watch(beecountCloudProviderInstance.future);
  if (api == null) return null;
  final ledger = await ref.watch(repositoryProvider).getLedgerById(id);
  if (ledger == null) return null;
  final auth = api.auth;
  final user = auth is BeeCountCloudAuthService ? auth.cachedCurrentUser : null;
  if (user == null) return null;
  final external = ledger.syncId ?? id.toString();
  final scope = ruleScope(api, user.id, external);
  final inMemory = _cloudRuleBookMemoryCache[scope];
  if (inMemory != null) {
    return CloudRuleBook(api, ledger, scope, inMemory, false);
  }
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('recurring-cache.$scope');
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw) as RuleJson;
    _cloudRuleBookMemoryCache[scope] = decoded;
    return CloudRuleBook(api, ledger, scope, decoded, false);
  } catch (_) {
    return null;
  }
});

/// Background prefetch used by SyncEngine so the local recurring cache is
/// already warm before the user opens the recurring bills page.
Future<void> prefetchCloudRuleBookCache({
  required BeeCountCloudProvider api,
  required Ledger ledger,
}) async {
  try {
    final auth = api.auth;
    final user =
        auth is BeeCountCloudAuthService ? auth.cachedCurrentUser : null;
    if (user == null) return;
    final external = ledger.syncId ?? ledger.id.toString();
    final scope = ruleScope(api, user.id, external);
    final results = await Future.wait<dynamic>([
      api.recurringRules(external),
      api
          .fetchSharedResources(ledgerId: external)
          .then<dynamic>((value) => value)
          .catchError((_) => null),
    ]);
    final response = results[0] as RuleJson;
    final refs = results[1];
    if (refs != null) {
      response['categories'] = [
        for (final c in refs.categories)
          {
            'id': c.syncId,
            'name': c.name,
            'kind': c.kind,
            'icon': c.icon,
            'parent_id': c.parentSyncId,
          }
      ];
      response['accounts'] = [
        for (final a in refs.accounts)
          {'id': a.syncId, 'name': a.name, 'currency': a.currency}
      ];
    }
    _cloudRuleBookMemoryCache[scope] = response;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('recurring-cache.$scope', jsonEncode(response));
  } catch (_) {
    // Non-blocking best-effort cache warmup.
  }
}

final cloudRuleBookProvider =
    FutureProvider.family<CloudRuleBook, int>((ref, id) async {
  final api = await ref.watch(beecountCloudProviderInstance.future);
  if (api == null) throw StateError('BeeCount Cloud');
  final repo = ref.watch(repositoryProvider);
  final ledger = await repo.getLedgerById(id);
  final user = await _cachedOrCurrentUser(api);
  if (ledger == null || user == null) {
    throw CloudNotAuthenticatedException('BeeCount Cloud');
  }
  final external = ledger.syncId ?? id.toString();
  final scope = ruleScope(api, user.id, external);
  final prefs = await SharedPreferences.getInstance();
  final key = 'recurring-cache.$scope';
  late final RuleJson response;
  try {
    final results = await Future.wait<dynamic>([
      api.recurringRules(external),
      api
          .fetchSharedResources(ledgerId: external)
          .then<dynamic>((value) => value)
          .catchError((_) => null),
    ]);
    response = results[0] as RuleJson;
    final refs = results[1];
    if (refs != null) {
      response['categories'] = [
        for (final c in refs.categories)
          {
            'id': c.syncId,
            'name': c.name,
            'kind': c.kind,
            'icon': c.icon,
            'parent_id': c.parentSyncId,
          }
      ];
      response['accounts'] = [
        for (final a in refs.accounts)
          {'id': a.syncId, 'name': a.name, 'currency': a.currency}
      ];
    } else {
      await _attachLocalRefsFallback(repo, id, response);
    }
  } catch (error) {
    if (error is! SocketException &&
        error is! TimeoutException &&
        error is! ClientException &&
        !(error is RecurringRuleException &&
            {502, 503, 504}.contains(error.status))) {
      _cloudRuleBookMemoryCache.remove(scope);
      await prefs.remove(key);
      rethrow;
    }
    final cached = prefs.getString(key);
    if (cached == null) rethrow;
    final decoded = jsonDecode(cached) as RuleJson;
    _cloudRuleBookMemoryCache[scope] = decoded;
    return CloudRuleBook(api, ledger, scope, decoded, true);
  }
  _cloudRuleBookMemoryCache[scope] = response;
  await prefs.setString(key, jsonEncode(response));
  return CloudRuleBook(api, ledger, scope, response, false);
});

final pendingRecurringProvider = StreamProvider.autoDispose
    .family<List<RecurringTransaction>, int>((ref, ledgerId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.recurringTransactions)
        ..where((r) => r.ledgerId.equals(ledgerId) & r.cloudRuleId.isNull()))
      .watch();
});
