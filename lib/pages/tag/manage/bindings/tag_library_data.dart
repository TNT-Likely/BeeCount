import 'package:yaml/yaml.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import '../../../../data/tag_workflow.dart';
import '../../../../data/db.dart';
import '../../../../data/repositories/base_repository.dart';
import '../../../../data/repositories/local/local_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/data/tag_seed_service.dart';
import '../../../../services/export/config_export_service.dart';

/// Tag operations must not inherit ExportOptions' ledger/AI defaults.
const tagLibraryOptions = ExportOptions(
    ledgers: false,
    categories: false,
    accounts: false,
    tags: true,
    recurringTransactions: false,
    budgets: false,
    appSettings: false,
    ai: false);

class TagLibraryData {
  const TagLibraryData(this.repository);
  final BaseRepository repository;

  Future<T> _atomic<T>(Future<T> Function() action) {
    final repo = repository;
    if (repo is! LocalRepository) {
      throw UnsupportedError(
          'Atomic tag operations require the local repository');
    }
    return repo.db.transaction(action);
  }

  Future<List<Tag>> unused() async {
    final tags = await repository.getAllTags();
    final counts = await repository.getAllTagTransactionCounts();
    final repo = repository;
    final rules =
        repo is LocalRepository ? await repo.db.ruleCounts() : <String, int>{};
    return tags
        .where((tag) =>
            (counts[tag.id] ?? 0) == 0 && !rules.containsKey(tag.syncId))
        .toList();
  }

  /// Recheck within the write transaction: a tag may have acquired a reference
  /// while the confirmation dialog was open.
  Future<int> clearUnused(Iterable<int> candidates) => _atomic(() async {
        final allowed = (await unused()).map((t) => t.id).toSet();
        var removed = 0;
        for (final id in candidates.toSet()) {
          if (!allowed.contains(id)) continue;
          if (await repository.getTagById(id) == null) continue;
          await repository.deleteTag(id);
          removed++;
        }
        return removed;
      });

  Future<({List<String> add, List<String> keep, List<Tag> remove})> previewYaml(
      String yaml) async {
    final raw = loadYaml(yaml);
    if (raw is! Map) throw const FormatException('Expected tag configuration');
    final items = AppConfig.fromYaml(raw).tags?.items ?? [];
    final before = (await repository.getAllTags())
        .map((t) => t.name.trim().toLowerCase())
        .toSet();
    final seen = <String>{}, add = <String>[], keep = <String>[];
    for (final item in items) {
      final key = item.name.toLowerCase();
      if (key.isEmpty ||
          !seen.add(key) ||
          item.name.characters.length > 20 ||
          (item.color != null &&
              !RegExp(r'^#?(?:[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$')
                  .hasMatch(item.color!))) {
        throw const FormatException('Invalid tag');
      }
      (before.contains(key) ? keep : add).add(item.name);
    }
    return (
      add: add,
      keep: keep,
      remove: (await unused())
          .where((t) => !seen.contains(t.name.toLowerCase()))
          .toList()
    );
  }

  Future<void> importYaml(String yaml,
          {required int ledgerId,
          required bool overwrite,
          Set<String>? expectedAdd,
          Set<int>? confirmed}) =>
      _atomic(() async {
        final plan = await previewYaml(yaml);
        if (expectedAdd != null &&
            (expectedAdd.length != plan.add.length ||
                !expectedAdd.containsAll(plan.add))) {
          throw StateError('Tag import preview changed');
        }
        if (plan.add.isEmpty) return;
        if (overwrite) {
          await clearUnused(plan.remove
              .map((tag) => tag.id)
              .where((id) => confirmed?.contains(id) ?? true));
        }
        await ConfigExportService.importFromYaml(yaml,
            repository: repository,
            ledgerId: ledgerId,
            options: tagLibraryOptions,
            throwOnTagError: true);
      });

  Future<String> export(int ledgerId) => ConfigExportService.exportToYaml(
      repository: repository, ledgerId: ledgerId, options: tagLibraryOptions);

  Future<int> generate(AppLocalizations l) =>
      _atomic(() => TagSeedService.seedDefaultTags(repository, l));
}
