part of '../../tag_manage_page.dart';

mixin _TagLibraryActions on ConsumerState<TagManagePage> {
  bool _busy = false;
  bool _working = false;
  TagLibraryData get _data => TagLibraryData(ref.read(repositoryProvider));
  void _refresh() => ref.read(tagListRefreshProvider.notifier).state++;
  void _sync() {
    final ledger = ref.read(currentLedgerIdProvider);
    if (ledger > 0) unawaited(PostProcessor.sync(ref, ledgerId: ledger));
  }

  Future<void> _run(Future<void> Function() action, String failure) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _working = true;
    });
    try {
      await action();
    } catch (e) {
      logger.error('TagManage', '标签操作失败: $e');
      if (mounted) showBeeToast(context, failure, tone: BeeTone.error);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _working = false;
        });
      }
    }
  }

  Future<void> _act(String action, Tag tag, bool pinned) async {
    final l = AppLocalizations.of(context);
    if (action == 'edit') {
      await Navigator.push<Tag>(
          context, MaterialPageRoute(builder: (_) => TagEditPage(tag: tag)));
      return;
    }
    await _run(() async {
      final repo = ref.read(repositoryProvider) as LocalRepository;
      final session = await ref.read(tagSessionProvider.future);
      if (!mounted) return;
      if (!session.valid && (action != 'pin' || session.scope.isEmpty)) {
        showBeeToast(context, l.tagUpgrade);
        return;
      }
      if (action == 'pin') {
        final key = tag.syncId;
        if (key == null) throw StateError('Missing tag identity');
        await repo.db
            .pinTag(session.scope, key, !pinned, push: session.cloud != null);
        if (mounted) {
          ref.invalidate(tagPreferencesProvider);
          ref.invalidate(tagRefreshProvider);
        }
        return;
      }
      setState(() => _working = false);
      Tag? target;
      if (action == 'merge') {
        final tags = (await repo.getAllTags()).where((t) => t.id != tag.id);
        if (!mounted) return;
        target = await showModalBottomSheet<Tag>(
            context: context,
            useSafeArea: true,
            builder: (sheet) => ListView(shrinkWrap: true, children: [
                  ListTile(title: Text('${l.tagMerge} · ${tag.name} →')),
                  for (final t in tags)
                    ListTile(
                        title: Text(t.name),
                        onTap: () => Navigator.pop(sheet, t))
                ]));
        if (!mounted || target == null) return;
      }
      if (await confirmTagAction(context, ref, [tag], target: target) &&
          mounted) _sync();
    }, l.tagChanged);
  }

  Future<void> _review(TagPreferences prefs) async {
    final l = AppLocalizations.of(context);
    await _run(() async {
      final repo = ref.read(repositoryProvider) as LocalRepository;
      final session = await ref.read(tagSessionProvider.future);
      if (!mounted || !session.valid) return;
      setState(() => _working = false);
      final entry = prefs.tasks.entries.first;
      final task = entry.value;
      final tags = {for (final t in await repo.getAllTags()) t.syncId: t};
      final chosen =
          (task['ids'] as List).map((id) => tags[id]).whereType<Tag>().toList();
      if (!mounted) return;
      if (task['action'] == 'order') {
        final cloud = session.cloud!;
        if (task['preview'] != null) {
          await repo.db.syncTagPreferences(cloud);
          if (mounted) ref.invalidate(tagPreferencesProvider);
          return;
        }
        final current = tagOrderOf(await cloud.tagWorkflow());
        if (!mounted || !session.valid) return;
        final decision = await showModalBottomSheet<bool>(
            context: context,
            useSafeArea: true,
            builder: (sheet) => ListView(shrinkWrap: true, children: [
                  ListTile(title: Text(l.tagCustom)),
                  ListTile(
                      title: Text(l.tagLocalData),
                      subtitle: Text(chosen.map((t) => t.name).join(' → '))),
                  ListTile(
                      title: Text(l.tagServerData),
                      subtitle: Text(current.keys
                          .map((id) => tags[id]?.name ?? '—')
                          .join(' → '))),
                  ListTile(
                      title: Text(l.tagKeepCloud),
                      onTap: () => Navigator.pop(sheet, true)),
                  if (chosen.length == current.length &&
                      chosen.every((t) => current.containsKey(t.syncId)))
                    ListTile(
                        title: Text(l.tagReplace),
                        onTap: () => Navigator.pop(sheet, false)),
                ]));
        if (decision == null || !mounted || !session.valid) return;
        await repo.db
            .reviewTagOrder(session.scope, task, current, keepCloud: decision);
        if (mounted) {
          _refresh();
          ref.invalidate(tagRefreshProvider);
        }
        return;
      }
      final conflict = task['action'] == 'conflict';
      final decision = await showModalBottomSheet<String>(
          context: context,
          builder: (sheet) => SafeArea(
                  child: ListView(shrinkWrap: true, children: [
                ListTile(
                    title: Text(l.tagPending),
                    subtitle: Text([
                      if (conflict) '${l.tagLocalData} · ${task["names"]}',
                      if (conflict)
                        '${l.tagServerData} · ${(task["winner"] as List?)?.map((id) => tags[id]?.name ?? "—").join(" · ") ?? "—"}',
                      if (!conflict) chosen.map((t) => t.name).join(' · '),
                    ].join('\n'))),
                for (final action in {
                  if (!conflict) 'retry': l.tagPreview,
                  if (conflict &&
                      chosen.length == (task['ids'] as List).length) ...{
                    'append': l.tagAppend,
                    'replace': l.tagReplace
                  },
                  'dismiss': conflict ? l.tagKeepCloud : l.commonCancel
                }.entries)
                  ListTile(
                      title: Text(action.value),
                      onTap: () => Navigator.pop(sheet, action.key))
              ])));
      if (!mounted || decision == null || !session.valid) return;
      if (decision == 'retry') {
        if (task['operation_id'] != null) {
          try {
            await session.cloud!.tagWorkflow(task);
          } on CloudStorageException catch (e) {
            if (e.message.contains('HTTP 409')) {
              await repo.db.tagTask(
                  session.scope,
                  entry.key,
                  {...task}
                    ..remove('operation_id')
                    ..remove('preview'));
              if (mounted) ref.invalidate(tagPreferencesProvider);
            }
            rethrow;
          }
          if (mounted) _sync();
        } else {
          if (chosen.length != (task['ids'] as List).length ||
              (task['target'] != null && tags[task['target']] == null))
            throw StateError('Tag removed');
          await confirmTagAction(context, ref, chosen,
              clean: task['action'] == 'clean',
              target: tags[task['target']],
              pendingId: entry.key);
          return;
        }
      } else if (conflict && decision != 'dismiss') {
        final tx =
            await repo.getTransactionBySyncId(task['transaction'] as String);
        if (tx == null ||
            (await repo.getLedgerById(tx.ledgerId))?.syncId != task['ledger'])
          throw StateError('Transaction moved');
        final current = await repo.getTagsForTransaction(tx.id);
        final ids = {
          if (decision == 'append') ...current.map((t) => t.id),
          ...chosen.map((t) => t.id)
        };
        if (!mounted ||
            !await showBeeConfirm(context,
                title: l.tagPreview,
                message:
                    '${current.map((t) => t.name).join(" · ")} → ${tags.values.where((t) => ids.contains(t.id)).map((t) => t.name).join(" · ")}',
                confirmLabel: l.commonConfirm,
                cancelLabel: l.commonCancel)) return;
        await repo.db.transaction(() async {
          final now = await repo.getTagsForTransaction(tx.id);
          if (now.length != current.length || !now.toSet().containsAll(current))
            throw StateError('Stale preview');
          await repo.applyTagEdit(
              transactionId: tx.id, tagIds: ids.toList(), operation: decision);
        });
        if (mounted) _sync();
      }
      await repo.db.tagTask(session.scope, entry.key, null);
      if (mounted) ref.invalidate(tagPreferencesProvider);
    }, l.tagChanged);
  }

  Future<void> _generate() async {
    final l = AppLocalizations.of(context);
    final yes = await showBeeConfirm(context,
        title: l.tagManageGenerateDefault,
        message: l.tagManageGenerateDefaultConfirm,
        confirmLabel: l.commonConfirm,
        cancelLabel: l.commonCancel);
    if (!yes || !mounted) return;
    await _run(() async {
      await _data.generate(l);
      if (mounted) {
        _sync();
        _refresh();
        showBeeToast(context, l.tagManageGenerateDefaultSuccess,
            tone: BeeTone.success);
      }
    }, l.commonError);
  }

  Future<void> _share() async {
    final l = AppLocalizations.of(context);
    await _run(() async {
      final yaml = await _data.export(ref.read(currentLedgerIdProvider));
      if (!mounted) return;
      final path = await widget.files.share(yaml, l.tagShareSubject);
      if (mounted && path != null) {
        showBeeToast(context, l.tagShareSuccess(path), tone: BeeTone.success);
      }
    }, l.tagShareFailed);
  }

  Future<void> _import() async {
    final l = AppLocalizations.of(context);
    await _run(() async {
      String? path;
      try {
        path = await widget.files.pick();
      } on TagLibraryMissingPath {
        if (mounted) {
          showBeeToast(context, l.configImportNoFilePath, tone: BeeTone.error);
        }
        return;
      }
      if (path == null || !mounted) return;
      if (!path.toLowerCase().endsWith('.yml') &&
          !path.toLowerCase().endsWith('.yaml')) {
        showBeeToast(context, l.tagImportInvalidFile, tone: BeeTone.error);
        return;
      }
      final yaml = await widget.files.read(path);
      if (!mounted) return;
      if (!ConfigExportService.detectContent(yaml).hasTags) {
        showBeeToast(context, l.tagImportNoTags, tone: BeeTone.error);
        return;
      }
      final plan = await _data.previewYaml(yaml);
      if (!mounted) return;
      if (plan.add.isEmpty) {
        showBeeToast(context, l.tagImportNoTags);
        return;
      }
      setState(() => _working = false);
      final overwrite = await showBeeDialog<bool>(context,
          title: l.tagImportModeTitle,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            BeeMenuRow(
                title: l.tagImportModeMerge,
                subtitle: l.tagImportModeMergeDesc,
                leading: const BeeLineIcon('GitMerge'),
                onTap: () => Navigator.pop(context, false)),
            BeeMenuRow(
                title: l.tagImportModeOverwrite,
                subtitle: l.tagImportModeOverwriteDesc,
                leading: const BeeLineIcon('RefreshCw'),
                onTap: () => Navigator.pop(context, true))
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.commonCancel))
          ]);
      if (overwrite == null || !mounted) return;
      final session = await ref.read(tagSessionProvider.future);
      if (!mounted) return;
      if (overwrite && !session.valid) {
        showBeeToast(context, l.tagUpgrade);
        return;
      }
      if (!await showBeeConfirm(context,
              title: l.tagPreview,
              message: [
                '${l.tagAddTitle} · ${plan.add.join(" · ")}',
                if (plan.keep.isNotEmpty)
                  '${l.tagKeep} · ${plan.keep.join(" · ")}',
                if (overwrite && plan.remove.isNotEmpty)
                  '${l.tagClearUnused} · ${plan.remove.map((t) => t.name).join(" · ")}',
              ].join('\n'),
              confirmLabel: l.commonConfirm,
              cancelLabel: l.commonCancel,
              danger: overwrite) ||
          !mounted) return;
      final ledgerId = ref.read(currentLedgerIdProvider);
      final data = _data;
      Future<void> applyImport() => data.importYaml(yaml,
          ledgerId: ledgerId,
          overwrite: overwrite && session.cloud == null,
          expectedAdd: plan.add.toSet(),
          confirmed: plan.remove.map((t) => t.id).toSet());
      if (overwrite && session.cloud != null && plan.remove.isNotEmpty) {
        if (!await confirmTagAction(context, ref, plan.remove,
                clean: true, beforeCommit: applyImport) ||
            !mounted) return;
      } else {
        setState(() => _working = true);
        await applyImport();
      }
      if (mounted) _sync();
      if (mounted) {
        _refresh();
        showBeeToast(context, l.tagImportSuccess, tone: BeeTone.success);
      }
    }, l.tagImportFailed);
  }

  Future<void> _clear() async {
    final l = AppLocalizations.of(context);
    await _run(() async {
      final prefs = await ref.read(tagPreferencesProvider.future);
      final candidates = (await _data.unused())
          .where((t) => (prefs.ruleCounts[t.syncId] ?? 0) == 0)
          .toList();
      if (!mounted) return;
      if (candidates.isEmpty) {
        showBeeToast(context, l.tagClearUnusedEmpty);
        return;
      }
      setState(() => _working = false);
      final selected = candidates.toSet();
      final yes = await showModalBottomSheet<bool>(
          context: context,
          useSafeArea: true,
          builder: (sheet) => StatefulBuilder(
              builder: (_, update) => SafeArea(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ListTile(title: Text(l.tagClearUnusedTitle)),
                    Flexible(
                        child: ListView(shrinkWrap: true, children: [
                      for (final t in candidates)
                        CheckboxListTile(
                            value: selected.contains(t),
                            title: Text(t.name),
                            onChanged: (on) => update(() {
                                  if (on == true) {
                                    selected.add(t);
                                  } else {
                                    selected.remove(t);
                                  }
                                }))
                    ])),
                    TextButton(
                        onPressed: selected.isEmpty
                            ? null
                            : () => Navigator.pop(sheet, true),
                        child: Text(l.tagPreview))
                  ]))));
      if (!mounted || yes != true) return;
      if (await confirmTagAction(context, ref, selected.toList(),
              clean: true) &&
          mounted) {
        _sync();
        showBeeToast(context, l.tagClearUnusedSuccess(selected.length),
            tone: BeeTone.success);
      }
    }, l.tagClearUnusedFailed);
  }
}
