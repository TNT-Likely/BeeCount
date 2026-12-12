import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/db.dart';
import '../../data/repositories/base_repository.dart';
import 'recurring_handoff.dart';

final _activeReads = <String, Object>{};

bool _isTransientRecurringReadError(Object error) =>
    error is SocketException ||
    error is TimeoutException ||
    error is ClientException ||
    error is CloudNetworkException ||
    (error is RecurringRuleException &&
        (error.status >= 500 || error.status == 429));

CloudRuleBook? readCachedRuleBook(SharedPreferences prefs,
    BeeCountCloudProvider api, Ledger ledger, String scope) {
  final raw = prefs.getString('recurring-cache.$scope');
  if (raw == null) return null;
  try {
    final snapshot = jsonDecode(raw) as RuleJson;
    if (snapshot['items'] is! List ||
        snapshot['categories'] is! List ||
        snapshot['accounts'] is! List) {
      return null;
    }
    return CloudRuleBook(api, ledger, scope, snapshot, true);
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

/// Both the page refresh and sync warmup persist the same complete snapshot.
Future<CloudRuleBook> refreshRecurringRuleBook({
  required BeeCountCloudProvider api,
  required Ledger ledger,
  required BaseRepository repo,
  required String userId,
}) async {
  final external = ledger.syncId ?? ledger.id.toString();
  final scope = ruleScope(api, userId, external);
  final prefs = await SharedPreferences.getInstance();
  final key = 'recurring-cache.$scope';
  final auth = api.auth;
  final read = Object();
  _activeReads[scope] = read;
  try {
    final pendingRefs = api
        .fetchSharedResources(ledgerId: external)
        .then<BeeCountCloudSharedResources?>((value) => value,
            onError: (Object _, StackTrace __) => null);
    final response = await api.recurringRules(external);
    final refs = await pendingRefs;
    if (auth is BeeCountCloudAuthService && auth.currentUserId != userId) {
      throw CloudNotAuthenticatedException();
    }
    final cached = readCachedRuleBook(prefs, api, ledger, scope);
    final localCategories =
        refs == null && cached == null && !ledger.isShared
            ? await repo.getAllCategories()
            : const <Category>[];
    final localCategorySyncIdById = <int, String>{
      for (final c in localCategories)
        if (c.syncId != null) c.id: c.syncId!,
    };
    response['categories'] = refs != null
        ? [
            for (final c in refs.categories)
              {
                'id': c.syncId,
                'name': c.name,
                'kind': c.kind,
                'icon': c.icon,
                'parent_id': c.parentSyncId,
              }
          ]
        : cached?.options('categories') ??
            [
              for (final c in localCategories)
                if (c.syncId != null)
                  {
                    'id': c.syncId,
                    'name': c.name,
                    'kind': c.kind,
                    'icon': c.icon,
                    'parent_id': c.parentId != null
                        ? localCategorySyncIdById[c.parentId]
                        : null,
                  }
            ];
    response['accounts'] = refs != null
        ? [
            for (final a in refs.accounts)
              {'id': a.syncId, 'name': a.name, 'currency': a.currency}
          ]
        : cached?.options('accounts') ??
            [
              if (!ledger.isShared)
                for (final a in await repo.getAllAccounts())
                  if (a.syncId != null)
                    {'id': a.syncId, 'name': a.name, 'currency': a.currency}
            ];
    response['tags'] = refs != null
        ? [
            for (final tag in refs.tags)
              if (tag.syncId.isNotEmpty && tag.name.isNotEmpty)
                {'id': tag.syncId, 'name': tag.name, 'color': tag.color}
          ]
        : cached?.snapshot['tags'] ??
            [
              if (!ledger.isShared || ledger.myRole == 'owner')
                for (final tag in await repo.getAllTags())
                  if (tag.syncId != null)
                    {'id': tag.syncId, 'name': tag.name, 'color': tag.color}
            ];
    if (identical(_activeReads[scope], read)) {
      await prefs.setString(key, jsonEncode(response));
    }
    return CloudRuleBook(api, ledger, scope, response, false);
  } catch (error) {
    if (_isTransientRecurringReadError(error)) {
      final cached = readCachedRuleBook(prefs, api, ledger, scope);
      if (cached != null) return cached;
    } else if (identical(_activeReads[scope], read)) {
      await prefs.remove(key);
    }
    rethrow;
  } finally {
    if (identical(_activeReads[scope], read)) _activeReads.remove(scope);
  }
}
