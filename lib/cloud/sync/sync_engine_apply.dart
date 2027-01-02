part of 'sync_engine.dart';

/// pull 路径上把远端变更应用到本地 Drift 的逻辑。`_applyRemoteChange` 是
/// 总入口分发器,按 entity_type 分到具体的 `_apply*Change` handler。
///
/// 这里所有方法都是 private(以 `_` 开头),只在主 library 内被 `_pull` 调
/// 用,所以 extension 可以保持 private。
extension SyncEngineApplyExt on SyncEngine {
  /// 应用单条远程变更到本地数据库
  /// 返回 true 表示已应用，false 表示跳过
  Future<bool> applyRemoteChange(BeeCountCloudSyncChange change,
          {bool authoritative = false}) =>
      _applyWithAttachmentCleanup((files) =>
          _applyRemoteChange(change, files, authoritative: authoritative));

  Future<bool> _applyRemoteChange(
      BeeCountCloudSyncChange change, Set<String> removedFiles,
      {bool authoritative = false, bool restoring = false}) async {
    if (!authoritative) {
      if (!restoring && change.updatedByDeviceId == await _getDeviceId()) {
        return false;
      }
      if (await _deferOrSkipRemote(change)) return false;
    }

    // 如果没有 payload 且不是删除操作，跳过（无法应用）
    if (change.payload == null && change.action != 'delete') {
      logger.debug('SyncEngine',
          'pull: 跳过无 payload 的变更 ${change.entityType}/${change.entitySyncId}');
      return false;
    }

    switch (change.entityType) {
      case 'transaction':
        await _applyTransactionChange(change, removedFiles);
        return true;
      case 'account':
        await _applyAccountChange(change);
        return true;
      case 'category':
        await _applyCategoryChange(change);
        return true;
      case 'tag':
        await _applyTagChange(change);
        return true;
      case 'budget':
        await _applyBudgetChange(change);
        return true;
      case 'exchange_rate_override':
        await _applyExchangeRateOverrideChange(change);
        return true;
      case 'ledger':
        await _applyLedgerChange(change);
        return true;
      case 'ledger_snapshot':
        // 全量快照在 fullPull 中处理，这里跳过
        return false;
      default:
        logger.warning('SyncEngine', '未知 entityType: ${change.entityType}');
        return false;
    }
  }

  // ==================== Apply 方法 ====================

  Future<void> _applyTransactionChange(
      BeeCountCloudSyncChange change, Set<String> removedFiles) async {
    final syncId = change.entitySyncId;

    // 先核验账本身份，避免同名交易被改挂、清理附件或删除。直接回放不使用页缓存。
    final ledgerIdInt = await _transactionLedgerId(change.ledgerId);
    final cache = activePullCache;
    final cached = cache?.transaction(syncId);
    final existing = cache == null
        ? await (db.select(db.transactions)
              ..where((t) => t.syncId.equals(syncId)))
            .getSingleOrNull()
        : null;
    final existingId = cached?.id ?? existing?.id;
    final existingCreatedByUserId =
        cached?.createdByUserId ?? existing?.createdByUserId;
    if (existingId != null &&
        (cached?.ledgerId ?? existing?.ledgerId) != ledgerIdInt) {
      throw StateError('Cross-ledger transaction identity');
    }

    if (change.action == 'delete') {
      if (existingId != null) {
        final attachments = await (db.select(db.transactionAttachments)
              ..where((row) => row.transactionId.equals(existingId)))
            .get();
        removedFiles.addAll(attachments.map((row) => row.fileName));
        await (db.delete(db.transactionTags)
              ..where((tt) => tt.transactionId.equals(existingId)))
            .go();
        await (db.delete(db.transactionAttachments)
              ..where((ta) => ta.transactionId.equals(existingId)))
            .go();
        final deleted = await (db.delete(db.transactions)
              ..where((t) =>
                  t.id.equals(existingId) &
                  t.ledgerId.equals(ledgerIdInt!) &
                  t.syncId.equals(syncId)))
            .go();
        if (deleted != 1) throw StateError('Transaction changed during pull');
        activePullCache?.removeTransaction(syncId);
        logger.debug('SyncEngine', 'pull: 删除交易 $syncId');
      }
      return;
    }

    // upsert
    final payload = change.payload!;
    if (ledgerIdInt == null) throw StateError('Missing transaction ledger');

    // 解析 payload 字段
    final type =
        PullBlockField.type._read<String>(payload['type']) ?? 'expense';
    final amount =
        PullBlockField.amount._read<num>(payload['amount'])?.toDouble() ?? 0.0;
    final happenedAtStr =
        PullBlockField.date._read<String>(payload['happenedAt']);
    // Older SQLite servers can return a materialized UTC timestamp without its offset.
    final happenedAt = _remoteTime(happenedAtStr)?.toLocal() ?? DateTime.now();
    final note = PullBlockField.note._read<String>(payload['note']);
    final categoryName =
        PullBlockField.category._read<String>(payload['categoryName']);
    final categoryKind =
        PullBlockField.category._read<String>(payload['categoryKind']);
    // Web 转账可能只带 fromAccountId，旧端用空串表示未设置。
    // 与正式快照一致，两个非空的转出身份不一致时整页回滚，不猜测。
    final isTransfer = type == 'transfer';
    String? accountField(String key) {
      final value = PullBlockField.account._read<String>(payload[key]);
      return value == null || value.trim().isEmpty ? null : value;
    }

    final primary = accountField('accountId');
    final from = isTransfer ? accountField('fromAccountId') : null;
    if (primary != null && from != null && primary != from) {
      throw const FormatException('Conflicting transfer source identities');
    }
    final hasAccount = payload.containsKey('accountId') ||
        payload.containsKey('accountName') ||
        (isTransfer &&
            (payload.containsKey('fromAccountId') ||
                payload.containsKey('fromAccountName')));
    final hasToAccount = payload.containsKey('toAccountId') ||
        payload.containsKey('toAccountName') ||
        (payload.containsKey('type') && !isTransfer);

    // 解析关联实体 ID —— 优先用 syncId 映射（跨设备稳定），fallback 到名字。
    // §7 v25:server payload.categoryId / accountId / toAccountId 是 syncId。
    // 共享账本 Editor/Viewer 视角严格走 SharedLedgerCategories 镜像，防止同名
    // 本地分类劫持 Owner 分类（尤其是有二级子分类的一级父分类）。
    var isEditorSharedLedger = cache?.isSharedMember(ledgerIdInt);
    var pendingMirror =
        cache?._pendingAccountRoles.contains(ledgerIdInt) ?? false;
    if (isEditorSharedLedger == null && ledgerIdInt > 0) {
      final ledger = await (db.select(db.ledgers)
            ..where((l) => l.id.equals(ledgerIdInt)))
          .getSingleOrNull();
      if (ledger != null) {
        cache?.putSharedMember(ledger);
        // prime 后才创建的账本尚未收到角色。只查本账本一次，不能让
        // 临时的默认 owner 把镜像关联到恰好同 ID 的个人账户。
        if (!ledger.isShared) {
          final mirror = db.sharedLedgerAccounts;
          pendingMirror = (await (db.selectOnly(mirror)
                    ..addColumns([mirror.syncId])
                    ..where(mirror.ledgerSyncId.equals(change.ledgerId))
                    ..limit(1))
                  .getSingleOrNull()) !=
              null;
          if (pendingMirror) cache?._pendingAccountRoles.add(ledgerIdInt);
        }
      }
      isEditorSharedLedger =
          ledger != null && ledger.isShared && ledger.myRole != 'owner';
    }

    final hasCategory = payload.containsKey('categoryId') ||
        payload.containsKey('categoryName');
    final rawCategoryId =
        PullBlockField.category._read<String>(payload['categoryId']);
    int? categoryId;
    String? categorySyncIdOverride;
    if (isEditorSharedLedger == true) {
      if (rawCategoryId != null && rawCategoryId.isNotEmpty) {
        categorySyncIdOverride = rawCategoryId;
      } else if (categoryName != null && categoryName.isNotEmpty) {
        final sharedByName = await (db.select(db.sharedLedgerCategories)
              ..where((t) => t.ledgerSyncId.equals(change.ledgerId))
              ..where((t) => t.name.equals(categoryName))
              ..where((t) => t.kind.equals(categoryKind ?? type)))
            .get();
        if (sharedByName.length == 1) {
          categorySyncIdOverride = sharedByName.single.syncId;
        }
      }
    } else {
      categoryId = await _resolveCategoryIdBySyncId(rawCategoryId);
      if (categoryId == null &&
          rawCategoryId != null &&
          rawCategoryId.isNotEmpty) {
        final shared = await (db.select(db.sharedLedgerCategories)
              ..where((t) => t.ledgerSyncId.equals(change.ledgerId))
              ..where((t) => t.syncId.equals(rawCategoryId)))
            .getSingleOrNull();
        if (shared != null) categorySyncIdOverride = shared.syncId;
      }
      if (categoryId == null && categorySyncIdOverride == null) {
        categoryId = await _resolveCategoryId(
          categoryName: categoryName,
          categoryKind: categoryKind,
        );
      }
    }

    final useMirrors = isEditorSharedLedger == true || pendingMirror;
    Future<(int?, String?)> resolveAccount(String? id, String? name) async {
      // 已知远端身份永不降级为按名匹配。角色或账户可能在下一页才到，
      // 先用 override 保留引用，再由本人账户到达路径精确关联。
      if (id != null) {
        if (useMirrors) return (null, id);
        final local = await _resolveAccountIdBySyncId(id);
        return local == null ? (null, id) : (local, null);
      }
      if (name == null) return (null, null);
      if (!useMirrors) {
        final local =
            await _resolveAccountId(accountName: name, ledgerId: ledgerIdInt);
        return (local, null);
      }

      // 旧版仅有名称时，只接受本账本内唯一匹配的镜像。
      final matches = await (db.select(db.sharedLedgerAccounts)
            ..where((a) => a.ledgerSyncId.equals(change.ledgerId))
            ..where((a) => a.name.equals(name))
            ..limit(2))
          .get();
      return (null, matches.length == 1 ? matches.single.syncId : null);
    }

    final (accountId, accountSyncIdOverride) = await resolveAccount(
        primary ?? from,
        accountField('accountName') ??
            (isTransfer ? accountField('fromAccountName') : null));
    final (toAccountId, toAccountSyncIdOverride) = await resolveAccount(
        accountField('toAccountId'), accountField('toAccountName'));

    // 共享账本(v24):server 注入 createdByUserId / updatedByUserId,本地用来
    // 在 tx 末尾显示"X 记的"。payload 用 camelCase(server snapshot_mutator 出来的
    // 字段是 createdByUserId/updatedByUserId,跟 Drift 列名 createdByUserId /
    // lastEditedByUserId 对齐)。
    final createdByUserId = payload['createdByUserId'] as String?;
    final lastEditedByUserId =
        (payload['updatedByUserId'] as String?) ?? createdByUserId;

    // 账单标记(D6 缺键保留):payload 不含该键 → null → update 走
    // Value.absent() 不覆盖本地;含键(包括显式 false)→ 覆盖。insert 路径
    // null 落默认 false。键名 camelCase 与 server 契约对齐。
    final excludeStats = payload.containsKey('excludeFromStats')
        ? (payload['excludeFromStats'] as bool? ?? false)
        : null;
    final excludeBudget = payload.containsKey('excludeFromBudget')
        ? (payload['excludeFromBudget'] as bool? ?? false)
        : null;

    // v30 交易级多币种:payload 带键 → 用 payload 值;缺键(旧 App 的 change,
    // sync_changes 存的是原始 push payload,不经 server merge)→ 快照保护
    // (02 §七):update 时本地已有折算且 amount 未变 → 保留本地;amount 变了 →
    // 退化 =amount(1:1,L11 横幅可按当前汇率捞回,好过错值)。
    final hasCurrencyKey = payload.containsKey('currencyCode');
    final hasNativeKey = payload.containsKey('nativeAmount');
    final payloadCurrency = hasCurrencyKey
        ? PullBlockField.currency._read<String>(payload['currencyCode'])
        : null;
    final payloadNative = hasNativeKey
        ? PullBlockField.amount._read<num>(payload['nativeAmount'])?.toDouble()
        : null;

    if (existingId != null) {
      // 更新 — createdByUserId 走"本地为 null 就回填,否则保持"的策略。
      final shouldBackfillCreator =
          existingCreatedByUserId == null && createdByUserId != null;
      // 快照保护:缺 nativeAmount 键时查本地旧行判断 amount 是否变化。
      d.Value<double?> nativeValue;
      if (hasNativeKey) {
        nativeValue = d.Value(payloadNative);
      } else if (!payload.containsKey('amount')) {
        nativeValue = const d.Value.absent();
      } else {
        final oldTx = await (db.select(db.transactions)
              ..where((t) => t.id.equals(existingId)))
            .getSingleOrNull();
        final oldNative = oldTx?.nativeAmount;
        if (oldNative != null && oldTx!.amount != amount) {
          nativeValue = d.Value(amount); // 旧客户端改了金额 → 退化 1:1
        } else {
          nativeValue = const d.Value.absent(); // 金额未变 → 保留本地折算
        }
      }
      final updated = await (db.update(db.transactions)
            ..where((t) =>
                t.id.equals(existingId) &
                t.ledgerId.equals(ledgerIdInt) &
                t.syncId.equals(syncId)))
          .write(TransactionsCompanion(
        type: payload.containsKey('type')
            ? d.Value(type)
            : const d.Value.absent(),
        amount: payload.containsKey('amount')
            ? d.Value(amount)
            : const d.Value.absent(),
        happenedAt: payload.containsKey('happenedAt')
            ? d.Value(happenedAt)
            : const d.Value.absent(),
        note: payload.containsKey('note')
            ? d.Value(note)
            : const d.Value.absent(),
        categoryId: hasCategory ? d.Value(categoryId) : const d.Value.absent(),
        accountId: hasAccount ? d.Value(accountId) : const d.Value.absent(),
        toAccountId:
            hasToAccount ? d.Value(toAccountId) : const d.Value.absent(),
        categorySyncIdOverride: hasCategory
            ? d.Value(categorySyncIdOverride)
            : const d.Value.absent(),
        accountSyncIdOverride: hasAccount
            ? d.Value(accountSyncIdOverride)
            : const d.Value.absent(),
        toAccountSyncIdOverride: hasToAccount
            ? d.Value(toAccountSyncIdOverride)
            : const d.Value.absent(),
        createdByUserId: shouldBackfillCreator
            ? d.Value(createdByUserId)
            : const d.Value.absent(),
        lastEditedByUserId: d.Value(lastEditedByUserId),
        excludeFromStats: excludeStats == null
            ? const d.Value.absent()
            : d.Value(excludeStats),
        excludeFromBudget: excludeBudget == null
            ? const d.Value.absent()
            : d.Value(excludeBudget),
        currencyCode: hasCurrencyKey
            ? d.Value(payloadCurrency)
            : const d.Value.absent(), // 缺键保留本地币种
        nativeAmount: nativeValue,
      ));
      if (updated != 1) throw StateError('Transaction changed during pull');
      // 更新标签和附件(existing 路径)
      await _syncTransactionTags(existingId, syncId, payload,
          sharedLedger: isEditorSharedLedger == true ? change.ledgerId : null);
      await _syncTransactionAttachments(existingId, payload, removedFiles);
      logger.debug('SyncEngine', 'pull: 更新交易 $syncId');
    } else {
      // 插入
      final id = await db.into(db.transactions).insert(
            TransactionsCompanion.insert(
              ledgerId: ledgerIdInt,
              type: type,
              amount: amount,
              happenedAt: d.Value(happenedAt),
              note: d.Value(note),
              categoryId: d.Value(categoryId),
              accountId: d.Value(accountId),
              toAccountId: d.Value(toAccountId),
              syncId: d.Value(syncId),
              createdByUserId: d.Value(createdByUserId),
              lastEditedByUserId: d.Value(lastEditedByUserId),
              categorySyncIdOverride: d.Value(categorySyncIdOverride),
              accountSyncIdOverride: d.Value(accountSyncIdOverride),
              toAccountSyncIdOverride: d.Value(toAccountSyncIdOverride),
              excludeFromStats: d.Value(excludeStats ?? false),
              excludeFromBudget: d.Value(excludeBudget ?? false),
              // 缺键的旧 payload:nativeAmount = amount(隐含汇率 1,与 v30
              // 迁移回填同口径,外币账户交易由 L11 检测捞回);currencyCode
              // 留 NULL(检测端 LEFT JOIN 账户币种兜底)。
              currencyCode: d.Value(payloadCurrency),
              nativeAmount: d.Value(hasNativeKey ? payloadNative : amount),
            ),
          );
      // 写回 cache,后续同 syncId 的 update change 能命中
      cache?.putTransaction(syncId, id, createdByUserId, ledgerId: ledgerIdInt);
      // 同步标签和附件(新插入路径 — existing 必空,跳过相关 SELECT/DELETE)
      await _syncTransactionTags(id, syncId, payload,
          isNewlyInserted: true,
          sharedLedger: isEditorSharedLedger == true ? change.ledgerId : null);
      await _syncTransactionAttachments(id, payload, removedFiles,
          isNewlyInserted: true);
      logger.debug('SyncEngine', 'pull: 新增交易 $syncId');
    }
  }

  /// 账户是本人跨账本共享的资源。仅接管缺少本地外键的延迟引用；
  /// 成员账本、角色尚未到达但已有镜像的账本均保留所有者身份。
  Future<void> _linkPendingAccount(String syncId, int localId) async {
    final ledger = db.ledgers;
    final mirror = db.sharedLedgerAccounts;
    final owned = db.selectOnly(ledger)
      ..addColumns([ledger.id])
      ..where(ledger.myRole.equals('owner') &
          (ledger.isShared.equals(true) |
              d.notExistsQuery(db.selectOnly(mirror)
                ..addColumns([mirror.syncId])
                ..where(mirror.ledgerSyncId.equalsExp(ledger.syncId)))));
    await (db.update(db.transactions)
          ..where((t) =>
              t.accountSyncIdOverride.equals(syncId) &
              t.accountId.isNull() &
              t.ledgerId.isInQuery(owned)))
        .write(TransactionsCompanion(
            accountId: d.Value(localId),
            accountSyncIdOverride: const d.Value(null)));
    await (db.update(db.transactions)
          ..where((t) =>
              t.toAccountSyncIdOverride.equals(syncId) &
              t.toAccountId.isNull() &
              t.ledgerId.isInQuery(owned)))
        .write(TransactionsCompanion(
            toAccountId: d.Value(localId),
            toAccountSyncIdOverride: const d.Value(null)));
  }

  Future<void> _applyAccountChange(BeeCountCloudSyncChange change) async {
    final syncId = change.entitySyncId;
    // ledger_id 也按 syncId 映射到本地 int。account 表 ledgerId 是 legacy
    // 字段，但 insert 时仍需填个有效值；映射失败再 fallback 到旧格式。
    final ledgerIdInt = await _resolveLedgerIdBySyncId(change.ledgerId) ??
        int.tryParse(change.ledgerId) ??
        -1;

    if (change.action == 'delete') {
      final existing = await (db.select(db.accounts)
            ..where((a) => a.syncId.equals(syncId)))
          .getSingleOrNull();
      if (existing != null) {
        await (db.delete(db.accounts)..where((a) => a.id.equals(existing.id)))
            .go();
        try {
          await CreditCardBillingRuleStore.clear(existing.id);
        } catch (e, st) {
          logger.warning(
            'SyncEngine',
            'pull: 删除账户后清理账单日归属规则失败: account=${existing.id} $e',
            st,
          );
        }
        logger.debug('SyncEngine', 'pull: 删除账户 $syncId');
      }
      return;
    }

    // upsert
    final payload = change.payload!;
    final name = payload['name'] as String? ?? '';
    final type = payload['type'] as String? ?? 'cash';
    final currency = payload['currency'] as String? ?? 'CNY';
    final initialBalance =
        (payload['initialBalance'] as num?)?.toDouble() ?? 0.0;
    final sortOrder = (payload['sortOrder'] as num?)?.toInt() ?? 0;

    // 账户隐藏(#240,D6 缺键保留):payload 不含该键 → null → update 走
    // Value.absent() 不覆盖本地;含键(包括显式 false)→ 覆盖。insert 路径
    // 缺键落默认 false。⚠️ 账户 apply 其它字段(name/type/currency 等)是
    // 无条件覆盖,hidden **必须**走这条 containsKey 保护 —— 否则一条"只改
    // 名字、payload 不带 hidden"的远端 partial 更新会把本地已隐藏抹成 false
    // (照抄交易 flags 的 containsKey 范式,见 _applyTransactionChange)。
    final hidden = payload.containsKey('hidden')
        ? (payload['hidden'] as bool? ?? false)
        : null;
    // 不计入总资产(#651):同 hidden 的缺键保留语义。
    final excludeFromTotal = payload.containsKey('excludeFromTotal')
        ? (payload['excludeFromTotal'] as bool? ?? false)
        : payload.containsKey('exclude_from_total')
            ? (payload['exclude_from_total'] as bool? ?? false)
            : null;

    var existing = await (db.select(db.accounts)
          ..where((a) => a.syncId.equals(syncId)))
        .getSingleOrNull();

    // Fallback：syncId 查不到 → 本地可能是 seed 默认账户（syncId 为 NULL），
    // 按 name 匹配一条 NULL syncId 的行，把 syncId 补上，后面走 update 分支。
    // 这样 device B 首次 pull 远端账户不会再插第二份同名 seed。
    if (existing == null && name.isNotEmpty) {
      final seeded = await (db.select(db.accounts)
            ..where((a) => a.name.equals(name))
            ..where((a) => a.syncId.isNull()))
          .getSingleOrNull();
      if (seeded != null) {
        await (db.update(db.accounts)..where((a) => a.id.equals(seeded.id)))
            .write(AccountsCompanion(syncId: d.Value(syncId)));
        existing = seeded;
        logger.info(
            'SyncEngine', 'pull: 收编本地 seed 账户 name="$name" → syncId=$syncId');
      }
    }

    final int localId;
    if (existing != null) {
      localId = existing.id;
      await (db.update(db.accounts)..where((a) => a.id.equals(localId)))
          .write(AccountsCompanion(
        name: d.Value(name),
        type: d.Value(type),
        currency: d.Value(currency),
        initialBalance: d.Value(initialBalance),
        sortOrder: d.Value(sortOrder),
        creditLimit: d.Value((payload['creditLimit'] as num?)?.toDouble()),
        billingDay: d.Value((payload['billingDay'] as num?)?.toInt()),
        paymentDueDay: d.Value((payload['paymentDueDay'] as num?)?.toInt()),
        bankName: d.Value(payload['bankName'] as String?),
        cardLastFour: d.Value(payload['cardLastFour'] as String?),
        note: d.Value(payload['note'] as String?),
        hidden: hidden == null ? const d.Value.absent() : d.Value(hidden),
        excludeFromTotal: excludeFromTotal == null
            ? const d.Value.absent()
            : d.Value(excludeFromTotal),
      ));
      logger.debug('SyncEngine', 'pull: 更新账户 $syncId');
    } else {
      localId = await db.into(db.accounts).insert(
            AccountsCompanion.insert(
              ledgerId: ledgerIdInt,
              name: name,
              type: d.Value(type),
              currency: d.Value(currency),
              initialBalance: d.Value(initialBalance),
              sortOrder: d.Value(sortOrder),
              creditLimit:
                  d.Value((payload['creditLimit'] as num?)?.toDouble()),
              billingDay: d.Value((payload['billingDay'] as num?)?.toInt()),
              paymentDueDay:
                  d.Value((payload['paymentDueDay'] as num?)?.toInt()),
              bankName: d.Value(payload['bankName'] as String?),
              cardLastFour: d.Value(payload['cardLastFour'] as String?),
              note: d.Value(payload['note'] as String?),
              syncId: d.Value(syncId),
              hidden: d.Value(hidden ?? false),
              excludeFromTotal: d.Value(excludeFromTotal ?? false),
            ),
          );
      logger.debug('SyncEngine', 'pull: 新增账户 $syncId');
    }

    if (existing?.syncId == null) {
      activePullCache?.putAccount(syncId, localId);
      await _linkPendingAccount(syncId, localId);
    }

    // 信用卡账单日当天消费归属偏好(#697,缺键保护):
    // 仅当 payload 含 billingDayRule 键时更新本地 SharedPreferences;
    // 旧客户端 partial update 不含该键时保留本地值不覆盖;
    // 若账户类型已由信用卡切为非信用卡,同步清理遗留偏好。
    try {
      if (payload.containsKey('billingDayRule')) {
        final rawRule = payload['billingDayRule'];
        final parsedRule = rawRule is String
            ? CreditBillingDayRule.tryFromStorage(rawRule)
            : null;
        if (type == 'credit_card' && parsedRule != null) {
          await CreditCardBillingRuleStore.save(localId, parsedRule);
        } else {
          await CreditCardBillingRuleStore.clear(localId);
        }
      } else if (type != 'credit_card' && existing?.type == 'credit_card') {
        await CreditCardBillingRuleStore.clear(localId);
      }
    } catch (e, st) {
      logger.warning(
        'SyncEngine',
        'pull: 同步信用卡账单日归属规则失败(保留本地状态): account=$localId $e',
        st,
      );
    }

    // 登记"已从 server 拉到本地"的标记,防止 _backfillLegacyUserGlobalChanges
    // 误把 device B pull 来的实体当 legacy 重推。详见 [ChangeTracker.recordPulledFromServer]。
    await changeTracker.recordPulledFromServer(
      entityType: 'account',
      entityId: localId,
      entitySyncId: syncId,
      ledgerId: 0,
    );
  }

  Future<void> _applyCategoryChange(BeeCountCloudSyncChange change) async {
    final syncId = change.entitySyncId;

    if (change.action == 'delete') {
      final existing = await (db.select(db.categories)
            ..where((c) => c.syncId.equals(syncId)))
          .getSingleOrNull();
      if (existing != null) {
        // 先收集自身 + 子分类的 customIconPath 清磁盘。跟 LocalCategoryRepository
        // .deleteCategory 路径对齐,防止 sync pull 下来的分类删除留下孤立图标。
        await _cleanupCategoryIconFilesOnDisk([existing.id]);
        // 先删子分类再删自身(跟 LocalCategoryRepository 一致)
        await (db.delete(db.categories)
              ..where((c) => c.parentId.equals(existing.id)))
            .go();
        await (db.delete(db.categories)..where((c) => c.id.equals(existing.id)))
            .go();
        logger.debug('SyncEngine', 'pull: 删除分类 $syncId');
      }
      return;
    }

    // upsert
    final payload = change.payload!;
    var existing = await (db.select(db.categories)
          ..where((c) => c.syncId.equals(syncId)))
        .getSingleOrNull();
    final name = payload['name'] as String? ?? existing?.name ?? '';
    final kind = payload['kind'] as String? ?? existing?.kind ?? 'expense';
    final level = (payload['level'] as num?)?.toInt() ?? existing?.level ?? 1;
    final sortOrder = (payload['sortOrder'] as num?)?.toInt() ?? 0;
    final icon = payload['icon'] as String?;
    final iconType = payload['iconType'] as String? ?? 'material';
    final parentName = payload['parentName'] as String?;
    final parentSyncId = (payload['parentSyncId'] as String?)?.trim();

    // 名称是展示/旧协议兜底；有稳定 ID 时不按过期名字挂到另一个分类。
    int? parentId;
    if (level == 2 && parentSyncId != null && parentSyncId.isNotEmpty) {
      final parent = await (db.select(db.categories)
            ..where((c) => c.syncId.equals(parentSyncId))
            ..where((c) => c.kind.equals(kind))
            ..where((c) => c.level.equals(1)))
          .getSingleOrNull();
      if (parent?.id != existing?.id) parentId = parent?.id;
    } else if (level == 2 && parentName != null && parentName.isNotEmpty) {
      final parent = await (db.select(db.categories)
            ..where((c) => c.name.equals(parentName))
            ..where((c) => c.kind.equals(kind))
            ..where((c) => c.level.equals(1)))
          .getSingleOrNull();
      parentId = parent?.id;
    } else if (level == 2 &&
        !payload.containsKey('parentSyncId') &&
        !payload.containsKey('parentName')) {
      parentId = existing?.parentId;
    }

    // Fallback：syncId 查不到 → 本地可能是 seed 默认分类（syncId 为 NULL）。
    // 按 name + kind 匹配 NULL syncId 行，把 syncId 补上。避免 device B 首次
    // pull 远端分类插第二份同名 seed。
    if (existing == null && name.isNotEmpty) {
      final seeded = await (db.select(db.categories)
            ..where((c) => c.name.equals(name))
            ..where((c) => c.kind.equals(kind))
            ..where((c) => c.syncId.isNull()))
          .getSingleOrNull();
      if (seeded != null) {
        await (db.update(db.categories)..where((c) => c.id.equals(seeded.id)))
            .write(CategoriesCompanion(syncId: d.Value(syncId)));
        existing = seeded;
        logger.info('SyncEngine',
            'pull: 收编本地 seed 分类 name="$name" kind=$kind → syncId=$syncId');
      }
    }

    // §Phase 3:自定义图标的 customIconPath 处理。
    //
    // payload.customIconPath 是 **A 端的本地路径**(如 "custom_icons/12_172123.png"),
    // 直接写进本地 categories 表 → B 端 UI 读取时拼绝对路径 → 文件不存在 →
    // 显示无图标。所以**绝不能直接落 server 推下来的 path**。
    //
    // 正确策略:
    //   - 本地已有同 cloudFileId 的图标文件(existing.customIconPath 含 fileId)→
    //     保留 existing.customIconPath,不入队
    //   - 否则:apply 内 customIconPath 写 null(或保持 existing 旧值),把下载
    //     任务入队 [pendingCustomIconJobs];事务 commit 后 drainCustomIconQueue
    //     并发下载,完成时写真正的 B 端路径 "custom_icons/<fileId>.<ext>"
    //
    // 这样即使 drain 半路失败 / app 重启,UI 看到的是"无 icon"(占位)而不是
    // "指向不存在文件的死链接",且下次 sync 同 entity 再来一遍 change 时,
    // 入队条件命中(existing.customIconPath 仍不含 fileId)会重新下载。
    final cloudFileId = payload['iconCloudFileId'] as String?;
    String? resolvedCustomIconPath;
    bool needIconDownload = false;
    if (iconType == 'custom' && cloudFileId != null && cloudFileId.isNotEmpty) {
      if (existing != null &&
          (existing.customIconPath ?? '').contains(cloudFileId)) {
        // 本地已下载,保留路径,不重新下
        resolvedCustomIconPath = existing.customIconPath;
      } else {
        // 还没下载:写 null,等 drain 写本地路径
        resolvedCustomIconPath = null;
        needIconDownload = true;
      }
    } else if (iconType != 'custom') {
      // 非 custom(material / community)— customIconPath 不适用
      resolvedCustomIconPath = null;
    } else {
      // iconType=custom 但没 cloudFileId(老数据):保留 existing path 兜底
      resolvedCustomIconPath = existing?.customIconPath;
    }

    int? localCategoryId;
    if (existing != null) {
      localCategoryId = existing.id;
      await (db.update(db.categories)
            ..where((c) => c.id.equals(localCategoryId!)))
          .write(CategoriesCompanion(
        name: d.Value(name),
        kind: d.Value(kind),
        level: d.Value(level),
        sortOrder: d.Value(sortOrder),
        icon: d.Value(icon),
        iconType: d.Value(iconType),
        customIconPath: d.Value(resolvedCustomIconPath),
        communityIconId: d.Value(payload['communityIconId'] as String?),
        parentId: d.Value(parentId),
      ));
      logger.debug('SyncEngine', 'pull: 更新分类 $syncId');
    } else {
      localCategoryId = await db.into(db.categories).insert(
            CategoriesCompanion.insert(
              name: name,
              kind: kind,
              level: d.Value(level),
              sortOrder: d.Value(sortOrder),
              icon: d.Value(icon),
              iconType: d.Value(iconType),
              customIconPath: d.Value(resolvedCustomIconPath),
              communityIconId: d.Value(payload['communityIconId'] as String?),
              parentId: d.Value(parentId),
              syncId: d.Value(syncId),
            ),
          );
      activePullCache?.putCategory(syncId, localCategoryId);
      logger.debug('SyncEngine', 'pull: 新增分类 $syncId');
    }

    // §Phase 3:入队下载任务,主事务 commit 后由 drainCustomIconQueue 并发处理。
    // needIconDownload 为 true 说明本地没有同 cloudFileId 的图标文件,
    // 此时 categories.customIconPath 已经写成 null,drain 完成后写真本地路径。
    if (needIconDownload && cloudFileId != null) {
      pendingCustomIconJobs.add(CustomIconDownloadJob(
        categoryId: localCategoryId,
        cloudFileId: cloudFileId,
        expectedPath: payload['customIconPath'] as String?,
      ));
    }

    // 登记"已从 server 拉到本地"标记,见 [_applyAccountChange] 同款注释。
    await changeTracker.recordPulledFromServer(
      entityType: 'category',
      entityId: localCategoryId,
      entitySyncId: syncId,
      ledgerId: 0,
    );
  }

  Future<void> _applyTagChange(BeeCountCloudSyncChange change) async {
    final syncId = change.entitySyncId;

    if (change.action == 'delete') {
      final targetKey = change.payload?['mergeTargetId'] as String?;
      if (targetKey != null) {
        await db.customStatement(
            'UPDATE OR IGNORE pending_tag_links SET tag_key=? WHERE tag_key=?',
            [targetKey, syncId]);
        final destination = await (db.select(db.tags)
              ..where((t) => t.syncId.equals(targetKey)))
            .getSingleOrNull();
        if (destination != null)
          await db.resolvePendingTag(targetKey, destination.id);
      }
      await db.customStatement(
          'DELETE FROM pending_tag_links WHERE tag_key=?', [syncId]);
      final existing = await (db.select(db.tags)
            ..where((t) => t.syncId.equals(syncId)))
          .getSingleOrNull();
      if (existing != null) {
        final target = change.payload?['mergeTargetId'] as String?;
        final to = target == null
            ? null
            : await (db.select(db.tags)..where((t) => t.syncId.equals(target)))
                .getSingle();
        await db.applyTagImpact(await db.tagImpact(existing.id, target: to?.id),
            remote: true);
        logger.debug('SyncEngine', 'pull: 删除标签 $syncId');
      }
      return;
    }

    // upsert
    final payload = change.payload!;
    final name = payload['name'] as String? ?? '';
    final color = payload['color'] as String?;
    final sortOrder = (payload['sortOrder'] as num?)?.toInt() ?? 0;

    var existing = await (db.select(db.tags)
          ..where((t) => t.syncId.equals(syncId)))
        .getSingleOrNull();

    // Fallback：syncId 查不到 → 按 name 匹配 NULL syncId 的 seed 行。
    if (existing == null && name.isNotEmpty) {
      final seeded = await (db.select(db.tags)
            ..where((t) => t.name.equals(name))
            ..where((t) => t.syncId.isNull()))
          .getSingleOrNull();
      if (seeded != null) {
        await (db.update(db.tags)..where((t) => t.id.equals(seeded.id)))
            .write(TagsCompanion(syncId: d.Value(syncId)));
        existing = seeded;
        logger.info(
            'SyncEngine', 'pull: 收编本地 seed 标签 name="$name" → syncId=$syncId');
      }
    }

    final int localId;
    if (existing != null) {
      localId = existing.id;
      await (db.update(db.tags)..where((t) => t.id.equals(localId)))
          .write(TagsCompanion(
        name: d.Value(name),
        color: d.Value(color),
        sortOrder: payload['sortOrder'] == null
            ? const d.Value.absent()
            : d.Value(sortOrder),
      ));
      logger.debug('SyncEngine', 'pull: 更新标签 $syncId');
    } else {
      localId = await db.into(db.tags).insert(
            TagsCompanion.insert(
              name: name,
              color: d.Value(color),
              sortOrder: d.Value(sortOrder),
              syncId: d.Value(syncId),
            ),
          );
      activePullCache?.putTag(syncId, localId);
      logger.debug('SyncEngine', 'pull: 新增标签 $syncId');
    }

    await db.resolvePendingTag(syncId, localId);
    // 登记"已从 server 拉到本地"标记,见 [_applyAccountChange] 同款注释。
    await changeTracker.recordPulledFromServer(
      entityType: 'tag',
      entityId: localId,
      entitySyncId: syncId,
      ledgerId: 0,
    );
  }

  /// 应用预算变更。对齐 account/tag:按 syncId upsert,delete 走同样的路径。
  /// ledger/category 的外键在 payload 里以 syncId 形式带来,用
  /// _resolveLedgerIdBySyncId / _resolveCategoryIdBySyncId 换成本地 int id。
  Future<void> _applyBudgetChange(BeeCountCloudSyncChange change) async {
    final syncId = change.entitySyncId;

    if (change.action == 'delete') {
      final existing = await (db.select(db.budgets)
            ..where((b) => b.syncId.equals(syncId)))
          .getSingleOrNull();
      if (existing != null) {
        await (db.delete(db.budgets)..where((b) => b.id.equals(existing.id)))
            .go();
        logger.debug('SyncEngine', 'pull: 删除预算 $syncId');
      }
      return;
    }

    // upsert
    final payload = change.payload!;
    final ledgerSyncId = payload['ledgerSyncId'] as String?;
    final categorySyncId = payload['categoryId'] as String?;
    final type = payload['type'] as String? ?? 'total';
    final amount = (payload['amount'] as num?)?.toDouble() ?? 0.0;
    final period = payload['period'] as String? ?? 'monthly';
    final startDay = (payload['startDay'] as num?)?.toInt() ?? 1;
    final enabled = payload['enabled'] as bool? ?? true;

    // 先解析外键 —— 本地 ledger 找不到就 skip,等 ledger change 先到再说。
    final localLedgerId = await _resolveLedgerIdBySyncId(ledgerSyncId);
    if (localLedgerId == null) {
      logger.info('SyncEngine',
          'pull: 预算 $syncId 的 ledgerSyncId=$ledgerSyncId 本地未就绪,跳过');
      return;
    }
    final localCategoryId = await _resolveCategoryIdBySyncId(categorySyncId);

    final existing = await (db.select(db.budgets)
          ..where((b) => b.syncId.equals(syncId)))
        .getSingleOrNull();

    final int localId;
    if (existing != null) {
      localId = existing.id;
      await (db.update(db.budgets)..where((b) => b.id.equals(existing.id)))
          .write(BudgetsCompanion(
        ledgerId: d.Value(localLedgerId),
        type: d.Value(type),
        categoryId: d.Value(localCategoryId),
        amount: d.Value(amount),
        period: d.Value(period),
        startDay: d.Value(startDay),
        enabled: d.Value(enabled),
        updatedAt: d.Value(DateTime.now()),
      ));
      logger.debug('SyncEngine', 'pull: 更新预算 $syncId');
    } else {
      localId = await db.into(db.budgets).insert(BudgetsCompanion.insert(
            ledgerId: localLedgerId,
            type: d.Value(type),
            categoryId: d.Value(localCategoryId),
            amount: amount,
            period: d.Value(period),
            startDay: d.Value(startDay),
            enabled: d.Value(enabled),
            syncId: d.Value(syncId),
          ));
      logger.debug('SyncEngine', 'pull: 新增预算 $syncId');
    }

    // 登记"已从 server 拉到本地"标记，避免 backfillUntrackedEntities
    // 误把云端已同步预算当成历史未登记预算补写 create（防止对端删除后复活）。
    await changeTracker.recordPulledFromServer(
      entityType: 'budget',
      entityId: localId,
      entitySyncId: syncId,
      ledgerId: localLedgerId,
    );
  }

  /// 按币对收敛:双端离线各建同币对会产生两个 syncId,按 syncId insert 会撞
  /// idx_rate_override_pair 唯一索引;按币对 upsert + 吸收来包 syncId/updatedAt
  /// 实现收敛。
  ///
  /// 按币对收敛 + 依赖 pull 的 change_id 递增顺序实现 LWW(updatedAt 仅落库,
  /// 不参与决胜 —— 不要加 "incoming.updatedAt < existing.updatedAt 则跳过" 的
  /// 守卫,那会破坏 replayAllChanges 从 since=0 的重放)。
  ///
  /// apply 直写 db(本文件是 CLAUDE.md 白名单例外),不走 repo → 不记 change,
  /// 防反向 push。
  Future<void> _applyExchangeRateOverrideChange(
      BeeCountCloudSyncChange change) async {
    if (change.action == 'delete') {
      // delete 按 syncId 精确匹配:币对收敛把行的 syncId 换成新值后,
      // 针对旧 syncId 的 delete 是有意的 no-op(该币对已有更新的 override 存活)。
      await (db.delete(db.exchangeRateOverrides)
            ..where((t) => t.syncId.equals(change.entitySyncId)))
          .go();
      return;
    }
    final p = change.payload!;
    final base = (p['baseCurrency'] as String?)?.toUpperCase();
    final quote = (p['quoteCurrency'] as String?)?.toUpperCase();
    final rate = p['rate']?.toString();
    if (base == null || quote == null || rate == null || rate.isEmpty) {
      logger.warning('SyncEngine', 'exchange_rate_override payload 缺字段,跳过');
      return;
    }
    final updatedAt = DateTime.tryParse(p['updatedAt']?.toString() ?? '');
    final existing = await (db.select(db.exchangeRateOverrides)
          ..where((t) =>
              t.baseCurrency.equals(base) & t.quoteCurrency.equals(quote)))
        .getSingleOrNull();
    if (existing == null) {
      await db
          .into(db.exchangeRateOverrides)
          .insert(ExchangeRateOverridesCompanion.insert(
            baseCurrency: base,
            quoteCurrency: quote,
            rate: rate,
            syncId: d.Value(change.entitySyncId),
            updatedAt: d.Value(updatedAt),
          ));
    } else {
      await (db.update(db.exchangeRateOverrides)
            ..where((t) => t.id.equals(existing.id)))
          .write(ExchangeRateOverridesCompanion(
        rate: d.Value(rate),
        syncId: d.Value(change.entitySyncId),
        updatedAt: d.Value(updatedAt),
      ));
    }
  }

  /// 应用远程下发的账本元数据变更(名字 / 币种)。
  ///
  /// 跟其他 entity 不同:不在本地"新建"账本 —— 账本的创建走 fullPush /
  /// ledger_snapshot 路径。这里只负责"已存在的账本"的 meta 更新。找不到
  /// 对应的本地账本就跳过,等快照路径把它 seed 出来后再复用。
  Future<void> _applyLedgerChange(BeeCountCloudSyncChange change) async {
    final syncId = change.entitySyncId;
    if (change.action == 'delete') {
      // 账本删除走 'ledger_snapshot' 的 delete change,这里不处理 —— 避免
      // 跟 ledger_snapshot 重复触发。
      return;
    }
    final payload = change.payload;
    if (payload == null) return;

    // 用 get() 不用 getSingleOrNull(): 历史 bug 可能产生过 dup ledger 同
    // syncId,getSingleOrNull 撞多行抛 "Too many elements" 中断 replay。
    // 取第一行 + 清剩余 dup。
    final ledgerList = await (db.select(db.ledgers)
          ..where((l) => l.syncId.equals(syncId)))
        .get();
    final localEdits = await _ledgerChangesToProtect(syncId: syncId);
    if (localEdits.any((c) => c.entityType == 'ledger_snapshot')) return;
    final name = payload['ledgerName'] as String?;
    final currency = payload['currency'] as String?;
    // bool 不是 num,as num? 天然挡掉;越界 clamp。key 缺失 → null →
    // update 路径 Value.absent 不动原值(老 server payload 兼容)。
    final monthStartDay =
        ((payload['monthStartDay'] as num?)?.toInt())?.clamp(1, 28);
    if (ledgerList.isEmpty) {
      // 本地未就绪 — 之前的"跳过等 snapshot 路径"会导致 web 端新建账本时
      // app 拉到 ledger change 但永远不 insert,新账本永远不出现。
      //
      // 现在:payload 至少有 name + currency 时,主动 insert 一行本地
      // ledger。payload 缺关键字段时仍 skip(等下次 syncLedgersFromServer
      // 或 snapshot 拉到完整 meta)。
      if (name == null || name.isEmpty) {
        logger.info('SyncEngine',
            'pull: 账本 $syncId 本地未就绪 + payload 无 name,跳过(等 snapshot)');
        return;
      }
      // insert 必须给值:payload 缺 key 时取列默认 1(与 update 路径的
      // absent 语义不同 —— 新建行没有"原值"可保)。
      await db.into(db.ledgers).insert(LedgersCompanion.insert(
            name: name,
            currency: d.Value(currency ?? 'CNY'),
            syncId: d.Value(syncId),
            monthStartDay: d.Value(monthStartDay ?? 1),
          ));
      logger.info('SyncEngine',
          'pull: 新增账本 syncId=$syncId name=$name currency=${currency ?? "CNY"}');
      activePullCache?.putLedger(
          syncId,
          (await (db.select(db.ledgers)..where((l) => l.syncId.equals(syncId)))
                  .getSingle())
              .id);
      return;
    }
    final ledger = ledgerList.first;
    if (ledgerList.length > 1) {
      final dupIds = ledgerList.skip(1).map((l) => l.id).toList();
      logger.warning('SyncEngine',
          'pull: ledger.syncId=$syncId 撞多行 ${ledgerList.length},清除 dup id=$dupIds');
      await (db.delete(db.transactions)..where((t) => t.ledgerId.isIn(dupIds)))
          .go();
      await (db.delete(db.localChanges)..where((c) => c.ledgerId.isIn(dupIds)))
          .go();
      await (db.delete(db.ledgers)..where((l) => l.id.isIn(dupIds))).go();
    }

    final comp = _remoteLedgerMetadata(localEdits,
        name: name, currency: currency, monthStartDay: monthStartDay);
    await (db.update(db.ledgers)..where((l) => l.id.equals(ledger.id)))
        .write(comp);
    logger.debug(
        'SyncEngine', 'pull: 更新账本 $syncId name=$name currency=$currency');
  }

  // ==================== Helper ====================

  /// 同步交易标签关联
  ///
  /// [txSyncId] 是 transaction.syncId(已知,由 caller 传入)— 避免每条 tx
  /// 都 `SELECT FROM transactions WHERE id = ?` 一次拿 syncId,这是 10k 条 =
  /// 10k 次 SELECT 的 N+1 大头。
  /// [isNewlyInserted] 为 true 时表示 transaction 是本次刚 INSERT 的,跳过
  /// "删旧关联"步骤(必然空)。
  Future<void> _syncTransactionTags(
    int transactionId,
    String txSyncId,
    Map<String, dynamic> payload, {
    bool isNewlyInserted = false,
    String? sharedLedger,
  }) async {
    if (!payload.containsKey('tagIds') && !payload.containsKey('tags')) return;
    // 删除旧关联,按新 payload 重建(主表 + override)。新插入路径跳过 — 必空。
    if (!isNewlyInserted) {
      await db.customStatement(
          'DELETE FROM pending_tag_links WHERE transaction_id=?',
          [transactionId]);
      await (db.delete(db.transactionTags)
            ..where((tt) => tt.transactionId.equals(transactionId)))
          .go();
      await (db.delete(db.transactionTagOverrides)
            ..where((t) => t.transactionSyncId.equals(txSyncId)))
          .go();
    }

    final rawTagIds = payload['tagIds'];
    final tagIds = rawTagIds is List
        ? rawTagIds.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawNames = payload['tags'];
    final names = rawNames is List
        ? rawNames.whereType<String>()
        : (PullBlockField.tags._read<String>(rawNames) ?? '').split(',');
    final tagNamesFromStr =
        names.map((name) => name.trim()).where((name) => name.isNotEmpty).toList();

    final linkedLocalIds = <int>{};
    final overrideSyncIds = <String>{};

    if (sharedLedger != null) {
      // Owner IDs may be present in several mirrors or coincide with local IDs.
      if (rawTagIds is List) {
        overrideSyncIds.addAll(tagIds);
      } else if (tagNamesFromStr.isNotEmpty) {
        final shared = await (db.select(db.sharedLedgerTags)
              ..where((t) => t.ledgerSyncId.equals(sharedLedger)))
            .get();
        for (final name in tagNamesFromStr) {
          final matching = shared.where((t) => t.name == name);
          if (matching.length == 1) overrideSyncIds.add(matching.single.syncId);
        }
      }
    } else if (rawTagIds is List) {
      for (var i = 0; i < tagIds.length; i++) {
        final syncId = tagIds[i];
        // 优先查 LookupCache(pull 路径已 prime),消除 N+1 tag SELECT
        final cachedTagId = activePullCache?.tagId(syncId);
        if (cachedTagId != null) {
          linkedLocalIds.add(cachedTagId);
          continue;
        }
        var tag = await (db.select(db.tags)
              ..where((t) => t.syncId.equals(syncId)))
            .getSingleOrNull();
        if (tag != null) {
          activePullCache?.putTag(syncId, tag.id);
          linkedLocalIds.add(tag.id);
          continue;
        }
        // Explicit IDs cannot attach to unrelated tags with the same name.
        await db.customStatement(
            'INSERT OR IGNORE INTO pending_tag_links(transaction_id,tag_key) VALUES (?,?)',
            [transactionId, syncId]);
      }
    } else {
      // 完全没 tagIds 的老 payload:按 name 查,没有就建个带 syncId 的新 tag
      for (final name in tagNamesFromStr) {
        var tag = await PullBlockField.tags
            ._byName(db.select(db.tags)..where((t) => t.name.equals(name)));
        if (tag == null) {
          final newSyncId = _uuid.v4();
          final id = await db.into(db.tags).insert(
                TagsCompanion.insert(
                  name: name,
                  syncId: d.Value(newSyncId),
                ),
              );
          activePullCache?.putTag(newSyncId, id);
          tag = await (db.select(db.tags)..where((t) => t.id.equals(id)))
              .getSingle();
        }
        linkedLocalIds.add(tag.id);
      }
    }

    // 批量插入 transactionTags + transactionTagOverrides,一次 db.batch
    // (单 fsync) 替代逐条 db.into().insert() (N 次小写入)。
    if (linkedLocalIds.isNotEmpty ||
        (txSyncId.isNotEmpty && overrideSyncIds.isNotEmpty)) {
      final now = DateTime.now().toUtc();
      await db.batch((b) {
        for (final tagId in linkedLocalIds) {
          b.insert(
            db.transactionTags,
            TransactionTagsCompanion.insert(
              transactionId: transactionId,
              tagId: tagId,
            ),
          );
        }
        if (txSyncId.isNotEmpty) {
          for (final sid in overrideSyncIds) {
            b.insert(
              db.transactionTagOverrides,
              TransactionTagOverridesCompanion.insert(
                transactionSyncId: txSyncId,
                tagSyncId: sid,
                createdAt: now,
              ),
            );
          }
        }
      });
    }
  }

  /// 同步交易附件关联（pull 时从 payload 创建/更新/删除本地附件记录）
  ///
  /// payload 里 attachments 的三种情况：
  ///   - 缺失（key 不存在）：legacy 调用 / 没附件信息 → 不动本地
  ///   - `[]`（空数组）：A 端把附件全删光了 → 本地同步删光
  ///   - `[...]`：权威列表 → 本地按 fileName 对齐,多余的删,缺的加
  ///
  /// [isNewlyInserted] 新插入 tx 路径,existing 必空,跳过 SELECT 省 N+1。
  Future<void> _syncTransactionAttachments(
    int transactionId,
    Map<String, dynamic> payload,
    Set<String> removedFiles, {
    bool isNewlyInserted = false,
  }) async {
    // key 缺失 → legacy 行为，不碰本地
    if (!payload.containsKey('attachments')) return;
    final attachmentsList =
        (payload['attachments'] as List<dynamic>?) ?? const <dynamic>[];

    // 获取现有附件,按 fileName 索引。新插入路径 existing 必空,跳过 SELECT。
    final existing = isNewlyInserted
        ? const <TransactionAttachment>[]
        : await (db.select(db.transactionAttachments)
              ..where((a) => a.transactionId.equals(transactionId)))
            .get();
    final existingByFileName = {for (final a in existing) a.fileName: a};

    // 远端权威列表里的 fileName 集合
    final remoteFileNames = <String>{};

    // 收集 attachment 增/改/删的操作,统一用 db.batch 一次写,替代逐条
    /// db.into().insert / db.update().write / db.delete().go(N 次小 fsync)。
    final inserts = <TransactionAttachmentsCompanion>[];
    final updates = <({int id, TransactionAttachmentsCompanion data})>[];
    final deleteIds = <int>[];

    for (final att in attachmentsList) {
      final attMap = att as Map<String, dynamic>;
      final fileName = attMap['fileName'] as String? ?? '';
      if (fileName.isEmpty) continue;
      remoteFileNames.add(fileName);

      final cloudFileId = attMap['cloudFileId'] as String?;
      final cloudSha256 = attMap['cloudSha256'] as String?;

      if (existingByFileName.containsKey(fileName)) {
        final ex = existingByFileName[fileName]!;
        // Web 移除前面的图片或复用同一文件重新上传时，身份可以保持不变，
        // 但顺序/原始名称/尺寸仍可能更新。缺失字段兼容旧端，不清空本地值。
        final originalName = attMap.containsKey('originalName')
            ? attMap['originalName'] as String? : ex.originalName;
        final fileSize = attMap.containsKey('fileSize')
            ? attMap['fileSize'] as int? : ex.fileSize;
        final width = attMap.containsKey('width')
            ? attMap['width'] as int? : ex.width;
        final height = attMap.containsKey('height')
            ? attMap['height'] as int? : ex.height;
        final sortOrder = attMap['sortOrder'] as int? ?? ex.sortOrder;
        final nextFileId = cloudFileId ?? ex.cloudFileId;
        final nextSha = cloudFileId != null && cloudFileId != ex.cloudFileId
            ? cloudSha256 : cloudSha256 ?? ex.cloudSha256;
        if (ex.cloudFileId != nextFileId || ex.cloudSha256 != nextSha ||
            ex.originalName != originalName || ex.fileSize != fileSize ||
            ex.width != width || ex.height != height || ex.sortOrder != sortOrder) {
          updates.add((
            id: ex.id,
            data: TransactionAttachmentsCompanion(
              cloudFileId: d.Value(nextFileId),
              cloudSha256: d.Value(nextSha),
              originalName: d.Value(originalName),
              fileSize: d.Value(fileSize),
              width: d.Value(width),
              height: d.Value(height),
              sortOrder: d.Value(sortOrder),
            ),
          ));
        }
      } else {
        inserts.add(TransactionAttachmentsCompanion.insert(
          transactionId: transactionId,
          fileName: fileName,
          originalName: d.Value(attMap['originalName'] as String?),
          fileSize: d.Value(attMap['fileSize'] as int?),
          width: d.Value(attMap['width'] as int?),
          height: d.Value(attMap['height'] as int?),
          sortOrder: d.Value(attMap['sortOrder'] as int? ?? 0),
          cloudFileId: d.Value(cloudFileId),
          cloudSha256: d.Value(cloudSha256),
        ));
      }
    }

    for (final ex in existing) {
      if (remoteFileNames.contains(ex.fileName)) continue;
      deleteIds.add(ex.id);
      removedFiles.add(ex.fileName);
    }

    if (inserts.isNotEmpty || updates.isNotEmpty || deleteIds.isNotEmpty) {
      await db.batch((b) {
        if (inserts.isNotEmpty) {
          b.insertAll(db.transactionAttachments, inserts);
        }
        for (final u in updates) {
          b.update<TransactionAttachments, TransactionAttachment>(
            db.transactionAttachments,
            u.data,
            where: ($) => $.id.equals(u.id),
          );
        }
        if (deleteIds.isNotEmpty) {
          b.deleteWhere(db.transactionAttachments, ($) => $.id.isIn(deleteIds));
        }
      });
    }

  }
}

// §Phase 3:`_detectIconExtension` 搬到 `attachments.dart`,因为自定义图标
// 下载从 _applyCategoryChange 内部移出,主事务只入队下载任务。原位置的函数
// 不再被任何路径调用,直接删除。
