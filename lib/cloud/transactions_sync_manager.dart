import 'dart:convert';
import '../data/repositories/local/local_repository.dart';
import '../data/repositories/transaction_repository.dart' show BatchAttachmentData;
import '../services/currency/rate_math.dart';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter_cloud_sync/flutter_cloud_sync.dart' as fcs;
import '../utils/app_localizations_resolver.dart';

import '../data/db.dart';
import '../data/repositories/base_repository.dart';
import '../models/ledger_display_item.dart';
import '../services/data_import_service.dart';
import '../services/system/logger_service.dart';
import 'sync_diff_service.dart';
import 'sync_service.dart';
import 'transactions_json.dart';

/// Decisions apply only to the exact file shown in the preview.
class BackupTagReview {
  BackupTagReview(this.choose);
  final Future<List<String>?> Function(String, List<List<String>>) choose;
  final _answers = <String,List<String>>{};
  String? _digest;

  Future<ImportData> preview(String text) async {
    _answers.clear();
    _digest = null;
    while (true) {
      try {
        final data = parseJsonToImportData(text, legacyTagChoices: _answers);
        _digest = sha256.convert(utf8.encode(text)).toString();
        return data;
      } on AmbiguousLegacyTags catch (e) {
        if (_answers.containsKey(e.raw)) rethrow;
        final selected = await choose(e.raw, e.choices);
        if (selected == null) throw const TagReviewCancelled();
        _answers[e.raw] = List.unmodifiable(selected);
      }
    }
  }

  Map<String,List<String>> answersFor(String text) {
    if (_digest != sha256.convert(utf8.encode(text)).toString()) {
      throw const FormatException('Backup changed since preview');
    }
    return Map.unmodifiable(_answers);
  }
}

class TagReviewCancelled implements Exception {
  const TagReviewCancelled();
}

/// 账本交易的云同步管理器
///
/// 使用 flutter_cloud_sync 包实现云同步，保留 BeeCount 特定的业务逻辑
class TransactionsSyncManager implements SyncService {
  final fcs.CloudServiceConfig config;
  final BeeDatabase db;
  final BaseRepository repo;
  final fcs.CloudProvider _provider;

  fcs.CloudSyncManager<int>? _syncManager;
  bool _isInitializing = false;
  bool _isInitialized = false;

  final Map<int, SyncStatus> _statusCache = {};
  final Map<int, DateTime> _recentLocalChangeAt = {};
  final Map<int, _RecentUpload> _recentUpload = {};

  TransactionsSyncManager({
    required this.config,
    required this.db,
    required this.repo,
    required fcs.CloudProvider provider,
  }) : _provider = provider;

  @override
  void clearStatusCache({int? ledgerId}) {
    if (ledgerId != null) {
      _statusCache.remove(ledgerId);
    } else {
      _statusCache.clear();
    }
  }

  /// 确保服务已初始化（延迟初始化）
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    if (_isInitializing) {
      // 等待初始化完成
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return;
    }

    _isInitializing = true;
    try {
      await _initialize();
      _isInitialized = true;
    } finally {
      _isInitializing = false;
    }
  }

  /// 使用 runtime 注入的 CloudProvider 初始化快照同步管理器。
  Future<void> _initialize() async {
    _syncManager = fcs.CloudSyncManager<int>(
      provider: _provider,
      serializer: _TransactionSerializer(db),
      logger: fcs.CloudSyncLogger(onLog: (level, message) {
        switch (level) {
          case fcs.LogLevel.debug:
            logger.info('CloudSync', message);
            break;
          case fcs.LogLevel.info:
            logger.info('CloudSync', message);
            break;
          case fcs.LogLevel.warning:
            logger.warning('CloudSync', message);
            break;
          case fcs.LogLevel.error:
            logger.error('CloudSync', message);
            break;
        }
      }),
    );
  }

  String _pathForLedger(int ledgerId) {
    return 'ledger_$ledgerId.json';
  }

  /// 本地最大发生时间（用于 flutter_cloud_sync 的方向判断）。
  /// 取 `max(最近本地写入时间, SELECT MAX(happened_at) WHERE ledger=...)`。
  /// 之前只返回 `_recentLocalChangeAt`，冷启动时为 null，方向判断只能靠 count。
  /// 两台设备交易条数相同、但内容不同的时候，count 判断会误判方向。
  Future<DateTime?> _computeLocalUpdatedAt(int ledgerId) async {
    final recentChange = _recentLocalChangeAt[ledgerId];
    DateTime? dbMax;
    try {
      final query = db.selectOnly(db.transactions)
        ..addColumns([db.transactions.happenedAt.max()])
        ..where(db.transactions.ledgerId.equals(ledgerId));
      final row = await query.getSingleOrNull();
      dbMax = row?.read(db.transactions.happenedAt.max());
    } catch (e) {
      logger.warning('CloudSync', '读取本地 MAX(happenedAt) 失败: $e');
    }
    if (recentChange == null) return dbMax;
    if (dbMax == null) return recentChange;
    return recentChange.isAfter(dbMax) ? recentChange : dbMax;
  }

  @override
  Future<void> uploadCurrentLedger({required int ledgerId}) async {
    await _ensureInitialized();

    if (_syncManager == null) {
      throw fcs.CloudSyncException(
          resolveAppLocalizations(null).syncCloudUnavailable);
    }

    try {
      logger.info('CloudSync', '开始上传账本 $ledgerId');

      // 上传前先计算本地指纹（用于记录上传快照）
      String? localFp;
      int? localCount;
      try {
        final jsonStr = await exportTransactionsJson(db, ledgerId);
        final map = jsonDecode(jsonStr) as Map<String, dynamic>;
        localFp = _contentFingerprintFromMap(map);
        localCount = (map['count'] as num?)?.toInt();
      } catch (e) {
        logger.warning('CloudSync', '计算本地指纹失败: $e');
      }

      await _syncManager!.upload(
        data: ledgerId,
        path: _pathForLedger(ledgerId),
        metadata: {
          'version': '2',
          'uploadedAt': DateTime.now().toUtc().toIso8601String(),
          'ledgerId': ledgerId.toString(),
        },
      );

      // 记录近期上传，用于处理 CDN 缓存延迟
      if (localFp != null && localCount != null) {
        _recentUpload[ledgerId] = _RecentUpload(
          at: DateTime.now(),
          fp: localFp,
          count: localCount,
        );
        // 立即更新缓存为"已同步"状态
        _statusCache[ledgerId] = SyncStatus(
          diff: SyncDiff.inSync,
          localCount: localCount,
          localFingerprint: localFp,
          cloudCount: localCount,
          cloudFingerprint: localFp,
          cloudExportedAt: DateTime.now(),
        );
      } else {
        // 指纹计算失败，清除缓存等待下次查询
        _statusCache.remove(ledgerId);
      }

      // 清除本地变更标记
      _recentLocalChangeAt.remove(ledgerId);

      logger.info('CloudSync', '上传完成: $ledgerId');
    } catch (e, stack) {
      logger.error('CloudSync', '上传失败: $ledgerId', e);
      logger.error('CloudSync', '堆栈', stack);
      rethrow;
    }
  }

  @override
  Future<({int inserted, int deletedDup})>
      downloadAndRestoreToCurrentLedger({required int ledgerId}) async {
    await _ensureInitialized();

    try {
      logger.info('CloudSync', '开始下载账本 $ledgerId');

      // 直接使用 storage 下载原始 JSON 字符串
      final jsonStr =
          await _provider.storage.download(path: _pathForLedger(ledgerId));

      if (jsonStr == null) {
        logger.warning('CloudSync', '云端备份不存在');
        return (inserted: 0, deletedDup: 0);
      }

      // 导入数据
      final result = await importTransactionsJson(repo, ledgerId, jsonStr);

      logger.info('CloudSync',
          '下载完成: inserted=${result.inserted}');

      // 清除缓存
      _statusCache.remove(ledgerId);
      _recentLocalChangeAt.remove(ledgerId);
      _recentUpload.remove(ledgerId);

      return (
        inserted: result.inserted,
        deletedDup: 0,
      );
    } catch (e, stack) {
      logger.error('CloudSync', '下载失败: $ledgerId', e);
      logger.error('CloudSync', '堆栈', stack);

      // 如果是 404,返回空结果
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        return (inserted: 0, deletedDup: 0);
      }

      rethrow;
    }
  }

// BEGIN r95 atomic legacy restore
  /// Only the explicitly confirmed pre-v6 replacement path uses this adapter.
  /// Parse and validate the entire snapshot before entering one SQLite transaction.
  /// Existing physical files are never removed, including on rollback.
  Future<({int inserted, int deletedDup})> restoreLegacyBackupToCurrentLedger({
    required int ledgerId,
    BackupTagReview? tagReview,
  }) async {
    await _ensureInitialized();
    if (repo is! LocalRepository ||
        !identical((repo as LocalRepository).db, db)) {
      throw UnsupportedError(
          'Legacy replacement requires the same local SQLite repository');
    }
    final text =
        await _provider.storage.download(path: _pathForLedger(ledgerId));
    if (text == null) {
      throw const FormatException('Legacy backup no longer exists');
    }
    final snapshot = _validateLegacyReplacement(text,
        legacyTagChoices: tagReview?.answersFor(text) ?? const {});
    final data = snapshot.data;
    final rows = snapshot.rows;
    final result = await db.transaction(() async {
      final ledger = await repo.getLedgerById(ledgerId);
      if (ledger == null) {
        throw StateError('Target ledger does not exist');
      }
      if (ledger.isShared && !['owner', 'editor'].contains(ledger.myRole)) {
        throw StateError('Target ledger is read-only');
      }
      final base = (data.currency ?? ledger.currency).toUpperCase();
      _legacyCurrency(base);
      final accounts = {
        for (final account in await repo.getAllAccounts()) account.name: account
      };
      final accountIds = {
        for (final account in accounts.values) account.name: account.id
      };
      final accountCurrencies = {
        for (final account in accounts.values)
          account.name: account.currency.toUpperCase()
      };
      for (final account in data.accounts) {
        final currency = (account.currency ?? base).toUpperCase();
        _legacyCurrency(currency);
        if (accounts.containsKey(account.name)) {
          if (accountCurrencies[account.name] != currency) {
            throw FormatException(
                'Existing account currency conflicts: ${account.name}');
          }
        } else {
          final flags = snapshot.accountFlags[account.name];
          final createdId = await repo.createAccount(
            ledgerId: 0,
            name: account.name,
            type: account.type ?? 'cash',
            currency: currency,
            initialBalance: account.initialBalance ?? 0,
            excludeFromTotal: flags?.excludeFromTotal ?? false,
          );
          if (flags?.hidden ?? false) {
            await repo.setAccountHidden(createdId, true);
          }
          accountIds[account.name] = createdId;
          accountCurrencies[account.name] = currency;
        }
      }
      final allCategories = await repo.getAllCategories();
      final categoryIds = <String, int>{};
      final ambiguous = <String>{};
      for (final category in allCategories) {
        final key = '${category.kind}|${category.name}';
        if (categoryIds.containsKey(key)) {
          ambiguous.add(key);
        }
        categoryIds[key] = category.id;
      }
      final orderedCategories = [...data.categories]
        ..sort((a, b) => a.level.compareTo(b.level));
      for (final category in orderedCategories) {
        final key = '${category.kind}|${category.name}';
        if (ambiguous.contains(key)) {
          throw FormatException('Ambiguous category: ${category.name}');
        }
        if (categoryIds.containsKey(key)) {
          final existing =
              allCategories.firstWhere((c) => c.id == categoryIds[key]);
          if (existing.level != category.level ||
              (category.level == 2 &&
                  existing.parentId !=
                      categoryIds['${category.kind}|${category.parentName}'])) {
            throw FormatException(
                'Existing category hierarchy conflicts: ${category.name}');
          }
          continue;
        }
        final parent = category.parentName == null
            ? null
            : categoryIds['${category.kind}|${category.parentName}'];
        if (category.level == 2 && parent == null) {
          throw FormatException(
              'Missing parent category: ${category.parentName}');
        }
        final id = await repo.createCategory(
            name: category.name,
            kind: category.kind,
            icon: category.icon,
            sortOrder: category.sortOrder,
            level: category.level,
            parentId: parent);
        categoryIds[key] = id;
        if (category.iconType != null && category.iconType != 'material') {
          await repo.updateCategoryIcon(id,
              iconType: category.iconType!,
              icon: category.icon,
              customIconPath: category.customIconPath,
              communityIconId: category.communityIconId);
        }
      }
      final existingTags = await repo.getAllTags();
      final tagIds = {for (final t in existingTags) t.name: t.id};
      final existingByKey = {
        for (final t in existingTags)
          if (t.syncId != null) t.syncId: t
      };
      for (final tag in data.tags) {
        if (tag.syncId != null) {
          final same = existingByKey[tag.syncId];
          if (same != null) {
            tagIds[tag.name] = same.id;
            continue;
          }
          if (tagIds.containsKey(tag.name))
            throw const FormatException('Conflicting tag identity');
        }
        tagIds[tag.name] ??= await repo.createTag(
            name: tag.name,
            color: tag.color,
            sortOrder: tag.sortOrder,
            syncId: tag.syncId);
      }
      for (final name in {
        for (final tx in data.transactions) ...?tx.tagNames
      }) {
        tagIds[name] ??= await repo.createTag(name: name);
      }
      final auto = await repo.getLatestAutoRates(base);
      final overrides = await repo.getOverrides(base);
      final rates = mergeEffectiveRates(autoRates: [
        for (final r in auto)
          (quote: r.quoteCurrency, rate: r.rate, rateDate: r.rateDate)
      ], overrides: [
        for (final r in overrides) (quote: r.quoteCurrency, rate: r.rate)
      ]);
      final transactions = <TransactionsCompanion>[];
      final tagsByIndex = <int, List<int>>{};
      final attachmentsByIndex = <int, List<BatchAttachmentData>>{};
      for (var i = 0; i < data.transactions.length; i++) {
        final tx = data.transactions[i], raw = rows[i];
        final accountName =
            tx.type == 'transfer' ? tx.fromAccountName : tx.accountName;
        for (final name in [accountName, tx.toAccountName]) {
          if (name != null && !accountIds.containsKey(name)) {
            throw FormatException('Missing account: $name');
          }
        }
        final accountCurrency =
            accountName == null ? null : accountCurrencies[accountName];
        final currency =
            ((raw['currencyCode'] as String?) ?? accountCurrency ?? base)
                .toUpperCase();
        _legacyCurrency(currency);
        if (accountCurrency != null && accountCurrency != currency) {
          throw FormatException(
              'Transaction/account currency mismatch at row ${i + 1}');
        }
        // Historical transfers use the same stored amount for both accounts,
        // including older cross-currency pairs. Restore the original pair;
        // new-transfer UI restrictions must not rewrite historical balances.
        final native = (raw['nativeAmount'] as num?)?.toDouble() ??
            computeNativeAmount(
                amount: tx.amount,
                accountCurrency: currency,
                ledgerBase: base,
                rates: rates);
        if (native == null || !native.isFinite) {
          throw FormatException(
              'Missing valid exchange snapshot at row ${i + 1}');
        }
        int? categoryId;
        if (tx.type != 'transfer' && tx.categoryName != null) {
          if (tx.categoryKind == null) {
            throw FormatException('Missing category kind at row ${i + 1}');
          }
          final key = '${tx.categoryKind}|${tx.categoryName}';
          if (ambiguous.contains(key)) {
            throw FormatException('Ambiguous category: ${tx.categoryName}');
          }
          categoryId = categoryIds[key];
          if (categoryId == null) {
            categoryId = await repo.createCategory(
                name: tx.categoryName!, kind: tx.categoryKind!);
            categoryIds[key] = categoryId;
          }
        }
        transactions.add(TransactionsCompanion.insert(
            ledgerId: ledgerId,
            type: tx.type,
            amount: tx.amount,
            happenedAt: drift.Value(tx.happenedAt),
            note: drift.Value(tx.note),
            syncId: drift.Value(tx.syncId),
            categoryId: drift.Value(categoryId),
            accountId: drift.Value(
                accountName == null ? null : accountIds[accountName]),
            toAccountId: drift.Value(
                tx.toAccountName == null ? null : accountIds[tx.toAccountName]),
            excludeFromStats:
                drift.Value(raw['excludeFromStats'] as bool? ?? false),
            excludeFromBudget:
                drift.Value(raw['excludeFromBudget'] as bool? ?? false),
            currencyCode: drift.Value(currency),
            nativeAmount: drift.Value(native)));
        tagsByIndex[i] = (tx.tagNames ?? const [])
            .map((name) => tagIds[name]!)
            .toSet()
            .toList();
        if (tx.attachments?.isNotEmpty ?? false) {
          attachmentsByIndex[i] = [
            for (final a in tx.attachments!)
              BatchAttachmentData(
                  fileName: a.fileName,
                  originalName: a.originalName,
                  fileSize: a.fileSize,
                  width: a.width,
                  height: a.height,
                  sortOrder: a.sortOrder,
                  cloudFileId: a.cloudFileId,
                  cloudSha256: a.cloudSha256)
          ];
        }
      }
      final identities =
          data.transactions.map((tx) => tx.syncId).whereType<String>().toList();
      if (identities.isNotEmpty) {
        final conflicts = await (db.select(db.transactions)
              ..where((t) =>
                  t.ledgerId.equals(ledgerId).not() &
                  t.syncId.isIn(identities)))
            .get();
        if (conflicts.isNotEmpty) {
          throw const FormatException(
              'Backup sync identity belongs to another ledger');
        }
      }
      // clearLedgerTransactions only changes SQLite relation rows. Do not call
      // deleteTransaction, which also removes physical attachment files.
      final previous = await (db.select(db.transactions)
            ..where((t) => t.ledgerId.equals(ledgerId)))
          .get();
      final oldIdentities =
          previous.map((tx) => tx.syncId).whereType<String>().toList();
      if (oldIdentities.isNotEmpty) {
        await (db.delete(db.transactionTagOverrides)
              ..where((t) => t.transactionSyncId.isIn(oldIdentities)))
            .go();
      }
      await repo.clearLedgerTransactions(ledgerId);
      await repo.updateLedger(
          id: ledgerId, name: data.ledgerName, currency: data.currency);
      final ids = await repo.insertTransactionsBatchWithRelations(
          transactions: transactions,
          tagIdsByIndex: tagsByIndex,
          attachmentsByIndex: attachmentsByIndex);
      if (ids.length != transactions.length ||
          ids.toSet().length != ids.length) {
        throw StateError('Legacy replacement batch was incomplete');
      }
      final written = await (db.select(db.transactions)
            ..where((t) => t.ledgerId.equals(ledgerId)))
          .get();
      if (written.length != transactions.length) {
        throw StateError('Legacy replacement row count mismatch');
      }
      return (inserted: ids.length, deletedDup: 0);
    });
    _statusCache.remove(ledgerId);
    _recentLocalChangeAt.remove(ledgerId);
    _recentUpload.remove(ledgerId);
    return result;
  }

  static void _legacyCurrency(String currency) {
    if (!RegExp(r'^[A-Z]{3,8}$').hasMatch(currency)) {
      throw FormatException('Invalid backup currency: $currency');
    }
  }

  static ({
    ImportData data,
    List<Map<String, dynamic>> rows,
    Map<String, ({bool hidden, bool excludeFromTotal})> accountFlags,
  }) _validateLegacyReplacement(String text,
      {required Map<String, List<String>> legacyTagChoices}) {
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup must be an object');
    }
    final version = decoded['version'] ?? 1;
    if (version is! int || version < 1 || version >= 6) {
      throw const FormatException(
          'Only pre-v6 snapshots support legacy replacement');
    }
    final items = decoded['items'];
    if (items is! List) {
      throw const FormatException('Backup items must be an explicit list');
    }
    if (decoded['count'] != null &&
        (decoded['count'] is! int || decoded['count'] != items.length)) {
      throw const FormatException('Backup count does not match items');
    }
    final rows = items.cast<Map<String, dynamic>>();
    final data = parseJsonToImportData(text, legacyTagChoices: legacyTagChoices);
    final identities = <String>{};
    for (var i = 0; i < data.transactions.length; i++) {
      final tx = data.transactions[i], raw = rows[i];
      if (!['expense', 'income', 'transfer'].contains(tx.type) ||
          !tx.amount.isFinite) {
        throw FormatException('Invalid transaction at row ${i + 1}');
      }
      if (tx.categoryKind != null &&
          !['expense', 'income'].contains(tx.categoryKind)) {
        throw FormatException(
            'Invalid transaction category kind at row ${i + 1}');
      }
      if (tx.type == 'transfer' &&
          (tx.fromAccountName == null ||
              tx.fromAccountName!.trim().isEmpty ||
              tx.toAccountName == null ||
              tx.toAccountName!.trim().isEmpty ||
              tx.fromAccountName == tx.toAccountName)) {
        throw FormatException('Invalid transfer account pair at row ${i + 1}');
      }
      if (tx.syncId != null &&
          (tx.syncId!.isEmpty || !identities.add(tx.syncId!))) {
        throw const FormatException('Duplicate or empty sync identity');
      }
      for (final flag in ['excludeFromStats', 'excludeFromBudget']) {
        if (raw[flag] != null && raw[flag] is! bool) {
          throw FormatException('Invalid $flag');
        }
      }
      if (raw['nativeAmount'] != null &&
          (raw['nativeAmount'] is! num ||
              !(raw['nativeAmount'] as num).isFinite)) {
        throw const FormatException('Invalid native amount');
      }
      if (raw['currencyCode'] != null) {
        _legacyCurrency((raw['currencyCode'] as String).toUpperCase());
      }
      for (final name in [
        'categorySyncIdOverride',
        'accountSyncIdOverride',
        'toAccountSyncIdOverride',
        'tagSyncIdsOverride'
      ]) {
        if (raw[name] != null) {
          throw const FormatException(
              'Legacy shared-resource overrides cannot be safely restored');
        }
      }
      for (final attachment in tx.attachments ?? const <ImportAttachment>[]) {
        if (attachment.fileName.isEmpty ||
            attachment.fileName == '.' ||
            attachment.fileName == '..' ||
            attachment.fileName.contains('/') ||
            attachment.fileName.contains('\\')) {
          throw const FormatException('Invalid attachment file name');
        }
        for (final value in [
          attachment.fileSize,
          attachment.width,
          attachment.height,
          attachment.sortOrder
        ]) {
          if (value != null && value < 0) {
            throw const FormatException('Invalid attachment metadata');
          }
        }
      }
    }
    final accountNames = <String>{},
        categoryNames = <String>{},
        tagNames = <String>{};
    for (final account in data.accounts) {
      if (account.name.trim().isEmpty ||
          !accountNames.add(account.name) ||
          (account.initialBalance != null &&
              !account.initialBalance!.isFinite)) {
        throw const FormatException('Invalid account definition');
      }
      if (account.currency != null) {
        _legacyCurrency(account.currency!.toUpperCase());
      }
    }
    for (final category in data.categories) {
      if (category.name.trim().isEmpty ||
          !['expense', 'income'].contains(category.kind) ||
          ![1, 2].contains(category.level) ||
          !categoryNames.add('${category.kind}|${category.name}') ||
          (category.level == 2 && (category.parentName?.isEmpty ?? true))) {
        throw const FormatException('Invalid category definition');
      }
    }
    for (final tag in data.tags) {
      if (tag.name.trim().isEmpty || !tagNames.add(tag.name)) {
        throw const FormatException('Invalid tag definition');
      }
    }
    if (data.currency != null) {
      _legacyCurrency(data.currency!.toUpperCase());
    }
    if (data.ledgerName != null && data.ledgerName!.trim().isEmpty) {
      throw const FormatException('Invalid ledger name');
    }
    final accountFlags = <String, ({bool hidden, bool excludeFromTotal})>{};
    final rawAccounts = decoded['accounts'];
    if (rawAccounts is List) {
      for (final rawAcc in rawAccounts.whereType<Map<String, dynamic>>()) {
        final name = rawAcc['name'] as String?;
        if (name == null) continue;
        for (final flag in ['hidden', 'excludeFromTotal', 'exclude_from_total']) {
          if (rawAcc[flag] != null && rawAcc[flag] is! bool) {
            throw FormatException('Invalid account $flag');
          }
        }
        accountFlags[name] = (
          hidden: (rawAcc['hidden'] as bool?) ?? false,
          excludeFromTotal: (rawAcc['excludeFromTotal'] as bool?) ??
              (rawAcc['exclude_from_total'] as bool?) ??
              false,
        );
      }
    }
    return (data: data, rows: rows, accountFlags: accountFlags);
  }
// END r95 atomic legacy restore

  /// 下载云端数据并计算 diff 预览
  ///
  /// 返回 (preview, importData, jsonVersion) 或 null（云端无数据）
  /// - preview 为 null 表示无法计算 diff（旧格式），应走全量替换
  /// - preview 不为 null 表示可以预览
  Future<({SyncPreview? preview, ImportData importData, int version})?> downloadAndPreview({
    required int ledgerId,
    BackupTagReview? tagReview,
  }) async {
    await _ensureInitialized();

    logger.info('CloudSync', '开始下载预览: $ledgerId');

    final jsonStr =
        await _provider.storage.download(path: _pathForLedger(ledgerId));

    if (jsonStr == null) {
      logger.warning('CloudSync', '云端备份不存在');
      return null;
    }

    // 解析 JSON
    final jsonData = jsonDecode(jsonStr) as Map<String, dynamic>;
    final version = (jsonData['version'] as num?)?.toInt() ?? 1;
    final importData = tagReview == null
        ? parseJsonToImportData(jsonStr)
        : await tagReview.preview(jsonStr);

    // 检查是否含 syncId（v6+）
    if (version >= 6) {
      final preview = await syncDiffService.computeDiff(
        repo: repo,
        ledgerId: ledgerId,
        cloudTransactions: importData.transactions,
      );

      if (preview != null) {
        return (preview: preview, importData: importData, version: version);
      }
    }

    // 旧格式或无法计算 diff
    return (preview: null, importData: importData, version: version);
  }

  /// 应用预览中选中的变更
  Future<SyncApplyResult> applyPreviewChanges({
    required int ledgerId,
    required List<SyncChange> selectedChanges,
    required ImportData importData,
  }) async {
    final result = await syncDiffService.applySyncChanges(
      repo: repo,
      ledgerId: ledgerId,
      selectedChanges: selectedChanges,
      importData: importData,
    );

    // 清除缓存
    _statusCache.remove(ledgerId);
    _recentLocalChangeAt.remove(ledgerId);
    _recentUpload.remove(ledgerId);

    return result;
  }

  @override
  Future<SyncStatus> getStatus({required int ledgerId}) async {
    await _ensureInitialized();

    // 如果 provider 不可用，返回未登录状态
    if (_syncManager == null) {
      return SyncStatus(
        diff: SyncDiff.notLoggedIn,
        localCount: 0,
        localFingerprint: '',
        message: '云服务不可用，请检查配置或登录状态',
      );
    }

    // 检查缓存
    final cached = _statusCache[ledgerId];
    if (cached != null) {
      print('🟡 [getStatus] 缓存命中: ledgerId=$ledgerId, diff=${cached.diff}');
      return cached;
    }

    print('🟡 [getStatus] 缓存未命中，开始计算: ledgerId=$ledgerId');

    try {
      // 计算本地指纹
      final jsonStr = await exportTransactionsJson(db, ledgerId);
      final localMap = jsonDecode(jsonStr) as Map<String, dynamic>;
      final localFp = _contentFingerprintFromMap(localMap);
      final localCount = (localMap['count'] as num).toInt();

      // 若刚刚上传成功且在短时间窗口内（15秒），且本地指纹与上传时一致，直接认定已同步
      final ru = _recentUpload[ledgerId];
      if (ru != null) {
        final age = DateTime.now().difference(ru.at);
        if (age < const Duration(seconds: 15) && ru.fp == localFp) {
          final st = SyncStatus(
            diff: SyncDiff.inSync,
            localCount: localCount,
            localFingerprint: localFp,
            cloudCount: ru.count,
            cloudFingerprint: ru.fp,
            cloudExportedAt: ru.at,
          );
          _statusCache[ledgerId] = st;
          logger.info('CloudSync', '使用近期上传缓存: $ledgerId -> 已同步');
          return st;
        }
      }

      logger.info('CloudSync', '获取同步状态: $ledgerId');

      // 调用包的 getStatus，传入时间戳用于方向判断
      final fcsStatus = await _syncManager!.getStatus(
          data: ledgerId,
          path: _pathForLedger(ledgerId),
          localUpdatedAt: await _computeLocalUpdatedAt(ledgerId),
          forceRefresh: true);

      // 转换包的 SyncStatus 为 BeeCount 的 SyncStatus
      final status = _convertSyncStatus(fcsStatus);

      _statusCache[ledgerId] = status;
      logger.info('CloudSync', '同步状态: $ledgerId -> ${status.diff}');
      logger.debug('CloudSync', '本地指纹: ${status.localFingerprint}');
      logger.debug('CloudSync', '云端指纹: ${status.cloudFingerprint ?? "无"}');
      logger.debug('CloudSync', '本地数量: ${status.localCount}, 云端数量: ${status.cloudCount ?? "无"}');

      return status;
    } catch (e, stack) {
      logger.error('CloudSync', '获取状态失败: $ledgerId', e);
      logger.error('CloudSync', '堆栈: $stack', null);

      // 返回错误状态
      final status = SyncStatus(
        diff: SyncDiff.error,
        localCount: 0,
        localFingerprint: '',
        message: e.toString(),
      );

      _statusCache[ledgerId] = status;

      return status;
    }
  }

  /// 转换包的 SyncStatus 为 BeeCount 的 SyncStatus
  SyncStatus _convertSyncStatus(fcs.SyncStatus fcsStatus) {
    SyncDiff diff;

    switch (fcsStatus.state) {
      case fcs.SyncState.notConfigured:
        diff = SyncDiff.notConfigured;
        break;
      case fcs.SyncState.notAuthenticated:
        diff = SyncDiff.notLoggedIn;
        break;
      case fcs.SyncState.localOnly:
        diff = SyncDiff.noRemote;
        break;
      case fcs.SyncState.synced:
        diff = SyncDiff.inSync;
        break;
      case fcs.SyncState.outOfSync:
        // 根据方向确定
        if (fcsStatus.direction == fcs.SyncDirection.localNewer) {
          diff = SyncDiff.localNewer;
        } else if (fcsStatus.direction == fcs.SyncDirection.cloudNewer) {
          diff = SyncDiff.cloudNewer;
        } else {
          diff = SyncDiff.different;
        }
        break;
      case fcs.SyncState.error:
        diff = SyncDiff.error;
        break;
      default:
        diff = SyncDiff.different;
    }

    return SyncStatus(
      diff: diff,
      localCount: fcsStatus.localCount ?? 0,
      cloudCount: fcsStatus.cloudCount,
      localFingerprint: fcsStatus.localFingerprint ?? '',
      cloudFingerprint: fcsStatus.cloudFingerprint,
      cloudExportedAt: fcsStatus.cloudUpdatedAt,
      message: fcsStatus.message,
    );
  }

  @override
  Future<({String? fingerprint, int? count, DateTime? exportedAt})>
      refreshCloudFingerprint({required int ledgerId}) async {
    await _ensureInitialized();

    try {
      logger.info('CloudSync', '刷新云端指纹: $ledgerId');

      // 强制刷新状态
      final status = await _syncManager!.getStatus(
        data: ledgerId,
        path: _pathForLedger(ledgerId),
        localUpdatedAt: await _computeLocalUpdatedAt(ledgerId),
        forceRefresh: true,
      );

      // 清除缓存以便下次 getStatus 重新获取
      _statusCache.remove(ledgerId);

      logger.info('CloudSync',
          '云端指纹: 指纹=${status.cloudFingerprint} 条数=${status.cloudCount} 时间=${status.cloudUpdatedAt}');

      return (
        fingerprint: status.cloudFingerprint,
        count: status.cloudCount,
        exportedAt: status.cloudUpdatedAt,
      );
    } catch (e) {
      logger.warning('CloudSync', '刷新云端指纹失败: $ledgerId - $e');
      return (fingerprint: null, count: null, exportedAt: null);
    }
  }

  @override
  void markLocalChanged({required int ledgerId}) {
    _statusCache.remove(ledgerId);
    _recentLocalChangeAt[ledgerId] = DateTime.now();
    logger.info('CloudSync', '标记本地变更: $ledgerId');
  }

  /// 从 JSON payload 计算内容指纹
  String _contentFingerprintFromMap(Map<String, dynamic> payload) {
    final items = (payload['items'] as List).cast<Map<String, dynamic>>();
    final canon = items.map((it) {
      // 标签：排序后拼接，确保顺序一致
      final tags = (it['tags'] as String?) ?? '';
      final explicit = it['tagIds'] ?? it['tagNames'];
      final sortedTags = explicit is List
          ? jsonEncode(explicit.cast<String>().toList()..sort())
          : tags.isNotEmpty
              ? (tags.split(',')..sort()).join(',')
              : '';
      // 账户：区分转账和普通交易
      final accountName = it['accountName'] as String? ?? '';
      final fromAccountName = it['fromAccountName'] as String? ?? '';
      final toAccountName = it['toAccountName'] as String? ?? '';
      // 转账交易不依赖分类，忽略 categoryName/categoryKind 避免跨设备分类缺失导致指纹不一致
      final type = it['type'] as String? ?? '';
      final isTransfer = type == 'transfer';

          return {
            'happenedAt': it['happenedAt'] as String? ?? '',
            'type': type,
            'amount': (it['amount'] as num?)?.toDouble().toString() ?? '0.0',
            'categoryName': isTransfer ? '' : (it['categoryName'] as String? ?? ''),
            'categoryKind': isTransfer ? '' : (it['categoryKind'] as String? ?? ''),
            'note': it['note'] as String? ?? '',
            'tags': sortedTags,
            'accountName': accountName,
            'fromAccountName': fromAccountName,
            'toAccountName': toAccountName,
          };
        })
        .toList();
    canon.sort((a, b) {
      final c1 =
          (a['happenedAt'] as String).compareTo(b['happenedAt'] as String);
      if (c1 != 0) return c1;
      final c2 = (a['type'] as String).compareTo(b['type'] as String);
      if (c2 != 0) return c2;
      final c3 = (a['amount'] as String).compareTo(b['amount'] as String);
      if (c3 != 0) return c3;
      final c4 =
          (a['categoryName'] as String).compareTo(b['categoryName'] as String);
      if (c4 != 0) return c4;
      final c5 =
          (a['categoryKind'] as String).compareTo(b['categoryKind'] as String);
      if (c5 != 0) return c5;
      return (a['note'] as String).compareTo(b['note'] as String);
    });
    final dictionary = (payload['tags'] as List? ?? const [])
        .map((t) =>
            jsonEncode([t['syncId'], t['name'], t['color'], t['sortOrder']]))
        .toList()
      ..sort();
    final bytes = utf8
        .encode(jsonEncode(dictionary.isEmpty ? canon : [canon, dictionary]));
    final fp = sha256.convert(bytes).toString();
    logger.debug(
        'Fingerprint', '交易数: ${canon.length}, 指纹: ${fp.substring(0, 16)}...');
    return fp;
  }

  @override
  Future<void> deleteRemoteBackup({required int ledgerId}) async {
    await _ensureInitialized();

    if (_syncManager == null) {
      throw fcs.CloudSyncException(
          resolveAppLocalizations(null).syncCloudUnavailable);
    }

    try {
      logger.info('CloudSync', '删除云端备份: $ledgerId');

      await _syncManager!.deleteRemote(path: _pathForLedger(ledgerId));

      // 清除缓存
      _statusCache.remove(ledgerId);
      _recentLocalChangeAt.remove(ledgerId);
      _recentUpload.remove(ledgerId);

      logger.info('CloudSync', '删除完成: $ledgerId');
    } catch (e) {
      // 忽略 404 错误
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        logger.warning('CloudSync', '云端备份不存在（忽略）: $ledgerId');
        return;
      }

      logger.error('CloudSync', '删除失败: $ledgerId', e);
      rethrow;
    }
  }

  /// 获取本地账本列表
  Future<List<LedgerDisplayItem>> getLocalLedgers({bool accountFeatureEnabled = true}) async {
    await _ensureInitialized();

    final localLedgers = await db.select(db.ledgers).get();
    final result = <LedgerDisplayItem>[];

    for (final ledger in localLedgers) {
      // 使用 getLedgerStats 一次性获取余额和交易数，内部会自动查询 transactions
      final stats = await repo.getLedgerStats(
        ledgerId: ledger.id,
        accountFeatureEnabled: accountFeatureEnabled,
      );

      result.add(LedgerDisplayItem.fromLocal(
        id: ledger.id,
        name: ledger.name,
        currency: ledger.currency,
        createdAt: ledger.createdAt,
        transactionCount: stats.transactionCount,
        balance: stats.balance,
      ));
    }

    logger.info('CloudSync', '已加载本地账本: ${result.length} 个');
    return result;
  }

  /// 获取远程账本列表（仅云端，不在本地）
  Future<List<LedgerDisplayItem>> getRemoteLedgers() async {
    await _ensureInitialized();

    // 获取本地账本ID列表（用于过滤）
    final localLedgers = await db.select(db.ledgers).get();
    final localLedgerIds = localLedgers.map((l) => l.id).toSet();

    final result = <LedgerDisplayItem>[];

    // 直接从云端文件列表获取远程账本
    try {
      final files = await _provider.storage.list(path: '');
      logger.info('CloudSync', '云端文件列表: ${files.map((f) => f.name).toList()}');
      int remoteCount = 0;

      for (final file in files) {
        try {
          // 只处理 ledger_*.json 文件
          final fileName = file.name;
          if (!fileName.startsWith('ledger_') || !fileName.endsWith('.json')) {
            continue;
          }

          // 从文件名提取账本ID
          final idStr =
              fileName.replaceAll('ledger_', '').replaceAll('.json', '');
          final remoteId = int.tryParse(idStr);
          if (remoteId == null) continue;

          // 如果本地已存在，跳过
          if (localLedgerIds.contains(remoteId)) continue;

          // 下载文件获取账本元数据（使用 file.name 而非 file.path，避免路径重复）
          logger.info('CloudSync',
              '尝试下载远程账本: file.name=${file.name}, file.path=${file.path}');
          final jsonStr = await _provider.storage.download(path: file.name);
          if (jsonStr == null) {
            logger.warning('CloudSync', '下载结果为空: ${file.name}');
            continue;
          }

          final json = jsonDecode(jsonStr) as Map<String, dynamic>;
          final name = json['ledgerName'] as String? ??
              json['name'] as String? ??
              'Unknown';
          final currency = json['currency'] as String? ?? 'CNY';
          final updatedAtStr = json['exportedAt'] as String?;
          final transactionCount = json['count'] as int? ?? 0;

          // 优先使用 balance 字段，没有则从 items 计算
          double balance;
          if (json.containsKey('balance')) {
            balance = (json['balance'] as num?)?.toDouble() ?? 0.0;
          } else {
            balance = 0.0;
            final items =
                (json['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
            for (final item in items) {
              final type = item['type'] as String?;
              final amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
              if (type == 'income') {
                balance += amount;
              } else if (type == 'expense') {
                balance -= amount;
              }
            }
          }

          DateTime updatedAt;
          try {
            updatedAt = DateTime.parse(updatedAtStr ?? '');
          } catch (_) {
            updatedAt = DateTime.now();
          }

          result.add(LedgerDisplayItem.fromRemote(
            remoteSyncId: remoteId.toString(),
            name: name,
            currency: currency,
            updatedAt: updatedAt,
            transactionCount: transactionCount,
            balance: balance,
          ));

          remoteCount++;
        } catch (e) {
          logger.warning('CloudSync', '解析远程账本文件失败: ${file.name} - $e');
          continue;
        }
      }

      logger.info('CloudSync', '已加载远程账本: $remoteCount 个');
    } catch (e) {
      logger.warning('CloudSync', '获取远程账本失败: $e');
      // 失败不影响，返回空列表
    }

    return result;
  }

  /// 获取所有账本（本地 + 云端）
  Future<List<LedgerDisplayItem>> getAllLedgers() async {
    await _ensureInitialized();

    // 并行获取本地和远程账本
    final results = await Future.wait([
      getLocalLedgers(),
      getRemoteLedgers(),
    ]);

    final localLedgers = results[0];
    final remoteLedgers = results[1];

    // 组合结果
    final allLedgers = [...localLedgers, ...remoteLedgers];

    logger.info('CloudSync', '已加载所有账本: 本地=${localLedgers.length}, 远程=${remoteLedgers.length}, 总计=${allLedgers.length}');

    return allLedgers;
  }

  /// 刷新所有账本的同步状态（后台预热缓存）
  Future<void> refreshAllLedgersStatus() async {
    await _ensureInitialized();

    try {
      final ledgers = await db.select(db.ledgers).get();

      for (final ledger in ledgers) {
        try {
          await getStatus(ledgerId: ledger.id);
        } catch (e) {
          logger.warning('CloudSync', '刷新账本 ${ledger.id} 状态失败: $e');
        }
      }

      logger.info('CloudSync', '已刷新 ${ledgers.length} 个账本的同步状态');
    } catch (e) {
      logger.error('CloudSync', '刷新所有账本状态失败', e);
    }
  }

  /// 下载远程账本（创建新的本地账本或复用同名账本）
  ///
  /// 优先级：
  /// 1. 如果本地存在同名账本，复用该账本（不创建新账本）
  /// 2. 如果本地不存在同名账本但不存在远程 ID，复用远程 ID
  /// 3. 否则创建新 ID
  Future<int?> downloadRemoteLedger({
    required String name,
    required String currency,
    required String remotePath,
  }) async {
    await _ensureInitialized();

    try {
      logger.info('CloudSync', '下载远程账本: $remotePath');

      // 从远程路径提取账本ID
      final remoteIdStr =
          remotePath.replaceAll('ledger_', '').replaceAll('.json', '');
      final remoteId = int.tryParse(remoteIdStr);

      // 优先检查本地是否已存在同名账本
      final existingByName = await (db.select(db.ledgers)
            ..where((t) => t.name.equals(name)))
          .getSingleOrNull();

      final int ledgerId;
      final bool reuseExistingByName = existingByName != null;
      bool reuseRemoteId = false;

      if (reuseExistingByName) {
        // 复用同名账本的 ID（不创建新账本）
        ledgerId = existingByName.id;
        logger.info('CloudSync', '本地已存在同名账本，复用账本ID: $ledgerId (名称: $name)');
      } else {
        // 检查本地是否已存在该远程 ID
        final existingById = remoteId != null
            ? await (db.select(db.ledgers)..where((t) => t.id.equals(remoteId)))
                .getSingleOrNull()
            : null;

        reuseRemoteId = remoteId != null && existingById == null;

        if (reuseRemoteId) {
          // 复用远程 ID
          logger.info('CloudSync', '复用远程ID: $remoteId');
          await db.into(db.ledgers).insert(
                LedgersCompanion.insert(
                  id: drift.Value(remoteId),
                  name: name,
                  currency: drift.Value(currency),
                ),
              );
          ledgerId = remoteId;
        } else {
          // 创建新 ID（自动递增）
          logger.info('CloudSync', '本地ID冲突或无效，创建新ID');
          ledgerId = await db.into(db.ledgers).insert(
                LedgersCompanion.insert(
                  name: name,
                  currency: drift.Value(currency),
                ),
              );
        }
      }

      // 下载数据
      final jsonStr = await _provider.storage.download(path: remotePath);

      if (jsonStr == null) {
        logger.warning('CloudSync', '云端账本不存在: $remotePath');
        // 只有新创建的账本才需要删除
        if (!reuseExistingByName) {
          await (db.delete(db.ledgers)..where((t) => t.id.equals(ledgerId))).go();
        }
        return null;
      }

      // 导入数据
      final result = await importTransactionsJson(repo, ledgerId, jsonStr);

      logger.info('CloudSync',
          '下载完成: ledgerId=$ledgerId, inserted=${result.inserted}');

      // 处理云端文件更新
      if (reuseExistingByName) {
        // 复用了同名账本，本地 ID 可能和云端不同
        // 需要删除旧的云端文件，并上传新的（使用本地 ID）
        if (remoteId != null && remoteId != ledgerId) {
          try {
            await _provider.storage.delete(path: remotePath);
            logger.info('CloudSync', '旧远程文件已删除: $remotePath (远程ID: $remoteId != 本地ID: $ledgerId)');
          } catch (e) {
            logger.warning('CloudSync', '删除旧远程文件失败（忽略）: $e');
          }
          // 上传本地账本到云端（使用本地 ID）
          try {
            await uploadCurrentLedger(ledgerId: ledgerId);
            logger.info('CloudSync', '账本已上传到云端: ledger_$ledgerId.json');
          } catch (e) {
            logger.warning('CloudSync', '上传账本失败（忽略）: $e');
          }
        } else {
          logger.info('CloudSync', '复用同名账本，ID相同无需更新云端文件');
        }
      } else if (reuseRemoteId) {
        // 复用了远程ID，无需删除和重新上传
        logger.info('CloudSync', '复用远程ID，无需更新云端文件');
      } else {
        // 创建了新 ID，需要删除旧文件并上传新文件
        try {
          await _provider.storage.delete(path: remotePath);
          logger.info('CloudSync', '旧远程文件已删除: $remotePath');
        } catch (e) {
          logger.warning('CloudSync', '删除旧远程文件失败（忽略）: $e');
        }
        // 上传新创建的本地账本到云端
        try {
          await uploadCurrentLedger(ledgerId: ledgerId);
          logger.info('CloudSync', '新账本已上传到云端: ledger_$ledgerId.json');
        } catch (e) {
          logger.warning('CloudSync', '上传新账本失败（忽略）: $e');
        }
      }

      return ledgerId;
    } catch (e, stack) {
      logger.error('CloudSync', '下载远程账本失败: $remotePath', e);
      logger.error('CloudSync', '堆栈', stack);
      rethrow;
    }
  }

  /// 删除远程账本（仅云端）
  Future<void> deleteRemoteLedger({required String remotePath}) async {
    await _ensureInitialized();

    try {
      logger.info('CloudSync', '删除远程账本: $remotePath');

      await _provider.storage.delete(path: remotePath);

      logger.info('CloudSync', '删除完成: $remotePath');
    } catch (e) {
      // 忽略 404 错误
      if (e.toString().contains('404') || e.toString().contains('not found')) {
        logger.warning('CloudSync', '远程账本不存在（忽略）: $remotePath');
        return;
      }

      logger.error('CloudSync', '删除远程账本失败: $remotePath', e);
      rethrow;
    }
  }

  /// 恢复所有远程账本到本地（并行执行）
  Future<({int success, int failed})> restoreAllRemoteLedgers() async {
    await _ensureInitialized();

    try {
      logger.info('CloudSync', '开始恢复所有远程账本');

      // 获取本地已存在的账本ID
      final localLedgers = await db.select(db.ledgers).get();
      final localLedgerIds = localLedgers.map((l) => l.id).toSet();
      logger.info('CloudSync', '本地已存在账本: $localLedgerIds');

      // 列出所有远程账本文件
      final files = await _provider.storage.list(path: '');

      // 过滤出账本文件，并排除本地已存在的
      final ledgerFiles = files.where((file) {
        final fileName = file.name;
        if (!fileName.startsWith('ledger_') || !fileName.endsWith('.json')) {
          return false;
        }

        // 从文件名提取账本ID
        final idStr =
            fileName.replaceAll('ledger_', '').replaceAll('.json', '');
        final remoteId = int.tryParse(idStr);

        // 跳过本地已存在的账本
        if (remoteId != null && localLedgerIds.contains(remoteId)) {
          logger.info('CloudSync', '跳过已存在的账本: $fileName (ID=$remoteId)');
          return false;
        }

        return true;
      }).toList();

      logger.info('CloudSync', '找到 ${ledgerFiles.length} 个需要恢复的远程账本文件');

      // 并行恢复所有账本
      final results = await Future.wait(
        ledgerFiles.map((file) async {
          try {
            // 下载文件内容以获取账本信息（使用 file.name 而非 file.path）
            final jsonStr = await _provider.storage.download(path: file.name);
            if (jsonStr == null) {
              logger.warning('CloudSync', '下载失败: ${file.name}');
              return false;
            }

            final json = jsonDecode(jsonStr) as Map<String, dynamic>;
            final name = json['ledgerName'] as String? ??
                json['name'] as String? ??
                'Unknown';
            final currency = json['currency'] as String? ?? 'CNY';

            // 下载远程账本
            final ledgerId = await downloadRemoteLedger(
              name: name,
              currency: currency,
              remotePath: file.name,
            );

            if (ledgerId != null) {
              logger.info('CloudSync', '恢复成功: ${file.name} -> ledgerId=$ledgerId');
              return true;
            } else {
              logger.warning('CloudSync', '恢复失败: ${file.name}');
              return false;
            }
          } catch (e) {
            logger.warning('CloudSync', '恢复账本失败: ${file.name} - $e');
            return false;
          }
        }),
      );

      // 统计结果
      final success = results.where((r) => r).length;
      final failed = results.where((r) => !r).length;

      logger.info('CloudSync', '恢复完成: 成功=$success, 失败=$failed');
      return (success: success, failed: failed);
    } catch (e, stack) {
      logger.error('CloudSync', '恢复所有远程账本失败', e);
      logger.error('CloudSync', '堆栈', stack);
      rethrow;
    }
  }
}

/// 账本交易数据序列化器
class _TransactionSerializer implements fcs.DataSerializer<int> {
  final BeeDatabase db;

  _TransactionSerializer(this.db);

  @override
  Future<String> serialize(int ledgerId) async {
    return await exportTransactionsJson(db, ledgerId);
  }

  @override
  Future<int> deserialize(String data) async {
    final json = jsonDecode(data) as Map<String, dynamic>;
    return json['ledgerId'] as int;
  }

  @override
  String fingerprint(String data) {
    final json = jsonDecode(data) as Map<String, dynamic>;
    return _contentFingerprintFromMap(json);
  }

  /// 从 payload 计算内容指纹（Serializer 版本）
  String _contentFingerprintFromMap(Map<String, dynamic> payload) {
    final items = (payload['items'] as List).cast<Map<String, dynamic>>();
    final canon = items.map((it) {
      // 标签：排序后拼接，确保顺序一致
      final tags = (it['tags'] as String?) ?? '';
      final explicit = it['tagIds'] ?? it['tagNames'];
      final sortedTags = explicit is List
          ? jsonEncode(explicit.cast<String>().toList()..sort())
          : tags.isNotEmpty
              ? (tags.split(',')..sort()).join(',')
              : '';
      // 账户：区分转账和普通交易
      final accountName = it['accountName'] as String? ?? '';
      final fromAccountName = it['fromAccountName'] as String? ?? '';
      final toAccountName = it['toAccountName'] as String? ?? '';
      // 转账交易不依赖分类，忽略 categoryName/categoryKind 避免跨设备分类缺失导致指纹不一致
      final type = it['type'] as String? ?? '';
      final isTransfer = type == 'transfer';

          return {
            'happenedAt': it['happenedAt'] as String? ?? '',
            'type': type,
            'amount': (it['amount'] as num?)?.toDouble().toString() ?? '0.0',
            'categoryName': isTransfer ? '' : (it['categoryName'] as String? ?? ''),
            'categoryKind': isTransfer ? '' : (it['categoryKind'] as String? ?? ''),
            'note': it['note'] as String? ?? '',
            'tags': sortedTags,
            'accountName': accountName,
            'fromAccountName': fromAccountName,
            'toAccountName': toAccountName,
          };
        })
        .toList();
    canon.sort((a, b) {
      final c1 =
          (a['happenedAt'] as String).compareTo(b['happenedAt'] as String);
      if (c1 != 0) return c1;
      final c2 = (a['type'] as String).compareTo(b['type'] as String);
      if (c2 != 0) return c2;
      final c3 = (a['amount'] as String).compareTo(b['amount'] as String);
      if (c3 != 0) return c3;
      final c4 =
          (a['categoryName'] as String).compareTo(b['categoryName'] as String);
      if (c4 != 0) return c4;
      final c5 =
          (a['categoryKind'] as String).compareTo(b['categoryKind'] as String);
      if (c5 != 0) return c5;
      return (a['note'] as String).compareTo(b['note'] as String);
    });
    final dictionary = (payload['tags'] as List? ?? const [])
        .map((t) =>
            jsonEncode([t['syncId'], t['name'], t['color'], t['sortOrder']]))
        .toList()
      ..sort();
    final bytes = utf8
        .encode(jsonEncode(dictionary.isEmpty ? canon : [canon, dictionary]));
    final fp = sha256.convert(bytes).toString();
    logger.debug('Fingerprint-Serializer',
        '交易数: ${canon.length}, 指纹: ${fp.substring(0, 16)}...');
    return fp;
  }
}

/// 近期上传记录（用于处理 CDN 缓存延迟）
class _RecentUpload {
  final DateTime at;
  final String fp;
  final int count;

  _RecentUpload({
    required this.at,
    required this.fp,
    required this.count,
  });
}
