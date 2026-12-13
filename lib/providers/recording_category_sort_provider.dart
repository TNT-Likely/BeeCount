import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/recording_category_usage.dart';
import '../services/system/logger_service.dart';
import 'sync_providers.dart' show activeCloudRuntimeProvider;

final recordingCategorySortProvider = AsyncNotifierProvider<
    RecordingCategorySortPreference, RecordingCategorySort>(
  RecordingCategorySortPreference.new,
);

class RecordingCategorySortPreference
    extends AsyncNotifier<RecordingCategorySort> {
  static const preferenceKey = 'recording_category_sort';

  Future<void> _pendingWrite = Future<void>.value();
  final _cloudWrites = <String, Future<void>>{};
  RecordingCategorySort? _configuredSort;
  String? _pendingAccount;
  bool _closed = false;

  RecordingCategorySort? get configuredSort => _configuredSort;

  @override
  Future<RecordingCategorySort> build() async {
    ref.onDispose(() => _closed = true);
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.get(preferenceKey);
    if (stored is String) {
      final parts = stored.split(':');
      _configuredSort = RecordingCategorySort.fromName(parts.first);
      if (parts.length == 2 && _configuredSort != null) {
        _pendingAccount = parts.last;
      }
    }
    return _configuredSort ?? RecordingCategorySort.custom;
  }

  Future<void> setSort(RecordingCategorySort sort) async {
    final provider = ref.read(activeCloudRuntimeProvider).valueOrNull?.provider;
    final cloud = provider is BeeCountCloudProvider ? provider : null;
    final account = cloud == null ? null : _accountFor(cloud);
    await _enqueueWrite(() => _save(sort, pendingAccount: account));
    if (cloud != null && account != null && !_closed) {
      unawaited(_pushPending(cloud, account));
    }
  }

  /// Apply a profile download locally. A saved local selection is uploaded
  /// only when it is pending for this account or the server has no value yet.
  Future<void> applyCloudAppearance(
    BeeCountCloudProvider cloud,
    Map<String, dynamic> appearance,
  ) async {
    if (_closed) return;
    final account = _accountFor(cloud);
    if (account == null) return;
    try {
      await future;
      await _enqueueWrite(() async {
        if (_closed ||
            _accountFor(cloud) != account ||
            _pendingAccount == account) {
          return;
        }
        final remote =
            RecordingCategorySort.fromName(appearance[preferenceKey]);
        if (remote != null) {
          if (_configuredSort != remote || _pendingAccount != null) {
            await _save(remote);
          }
        } else if (!appearance.containsKey(preferenceKey) &&
            _configuredSort != null &&
            _configuredSort != RecordingCategorySort.custom &&
            _pendingAccount == null) {
          await _save(_configuredSort!, pendingAccount: account);
        }
      });
      if (!_closed && _pendingAccount == account) {
        await _pushPending(cloud, account);
      }
    } catch (error, stack) {
      logger.warning('profile_sync', '应用记账分类排序失败: $error', stack);
    }
  }

  String? _accountFor(BeeCountCloudProvider cloud) {
    final runtime = ref.read(activeCloudRuntimeProvider).valueOrNull;
    final auth = cloud.auth;
    if (runtime == null ||
        !identical(runtime.provider, cloud) ||
        auth is! BeeCountCloudAuthService) {
      return null;
    }
    final userId = auth.currentUserId;
    if (userId == null) return null;
    return sha256
        .convert(utf8.encode('${runtime.identity}:$userId'))
        .toString();
  }

  Future<void> _pushPending(BeeCountCloudProvider cloud, String account) =>
      _cloudWrites.putIfAbsent(
          account,
          () => _flushPending(cloud, account)
              .whenComplete(() => _cloudWrites.remove(account)));

  Future<void> _flushPending(
      BeeCountCloudProvider cloud, String account) async {
    try {
      while (!_closed &&
          _accountFor(cloud) == account &&
          _pendingAccount == account) {
        final sort = _configuredSort!;
        final profile =
            await cloud.updateMyProfileRecordingCategorySort(sort: sort.name);
        if (profile.appearance?[preferenceKey] != sort.name) {
          throw StateError('Cloud did not confirm recording category sort');
        }
        await _enqueueWrite(() async {
          if (!_closed &&
              _pendingAccount == account &&
              _configuredSort == sort) {
            await _save(sort);
          }
        });
      }
    } catch (error, stack) {
      logger.warning('profile_sync', '待同步的记账分类排序保留在本机: $error', stack);
    }
  }

  Future<void> _enqueueWrite(Future<void> Function() operation) {
    final write = _pendingWrite.then((_) async {
      if (!_closed) await operation();
    });
    _pendingWrite =
        write.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return write;
  }

  Future<void> _save(RecordingCategorySort sort,
      {String? pendingAccount}) async {
    final preferences = await SharedPreferences.getInstance();
    // Persist the mode and any outstanding upload together. Plain mode names
    // remain readable for choices that do not have a pending upload.
    final stored =
        pendingAccount == null ? sort.name : '${sort.name}:$pendingAccount';
    try {
      if (!await preferences.setString(preferenceKey, stored)) {
        throw StateError('Could not save recording category sort');
      }
    } catch (_) {
      await preferences.reload();
      rethrow;
    }
    if (_closed) return;
    _configuredSort = sort;
    _pendingAccount = pendingAccount;
    if (state.valueOrNull != sort) state = AsyncData(sort);
  }
}
