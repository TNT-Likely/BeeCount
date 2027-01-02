import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:yaml/yaml.dart';

import '../data/db.dart';
import '../data/repositories/base_repository.dart';
import '../l10n/app_localizations.dart';
import '../utils/app_localizations_resolver.dart';
import 'custom_icon_service.dart';
import 'data/category_library.dart';
import 'system/logger_service.dart';

/// 分类包服务
/// 负责分类配置和自定义图标的打包导入导出
class CategoryPackageService {
  static const String _tag = 'CategoryPackage';
  static const int _version = 1;

  /// 导出分类包
  /// 返回 zip 文件路径
  static Future<String> exportPackage({
    required BaseRepository repository,
    required String outputPath,
    String? filterKind, // 可选：只导出指定类型 'expense' 或 'income'
  }) async {
    logger.info(_tag, '开始导出分类包, filterKind=$filterKind');

    final archive = Archive();

    // 1. 获取所有分类
    final allCategories = await repository.getAllCategories();
    List<Category> categories = allCategories;

    // 按类型过滤
    if (filterKind != null) {
      categories = allCategories.where((c) => c.kind == filterKind).toList();
    }

    // 2. 构建分类配置
    final categoryItems = <Map<String, dynamic>>[];
    final customIconFiles = <String>[]; // 需要打包的自定义图标文件名

    // 构建分类 ID 到名称的映射（用于获取父分类名称）
    final categoryMap = {for (var c in allCategories) c.id: c};

    for (final category in categories) {
      if (category.kind == 'transfer') continue;
      String? parentName;
      if (category.parentId != null &&
          categoryMap.containsKey(category.parentId)) {
        parentName = categoryMap[category.parentId]!.name;
      }

      final item = <String, dynamic>{
        'name': category.name,
        'kind': category.kind,
        'icon': category.icon,
        'sort_order': category.sortOrder,
        'level': category.level,
        'icon_type': category.iconType,
      };

      if (parentName != null) {
        item['parent_name'] = parentName;
      }

      if (category.customIconPath != null &&
          category.customIconPath!.isNotEmpty) {
        item['custom_icon_path'] = category.customIconPath;
        // 提取文件名
        final fileName = path.basename(category.customIconPath!);
        if (!customIconFiles.contains(fileName)) {
          customIconFiles.add(fileName);
        }
      }

      if (category.communityIconId != null &&
          category.communityIconId!.isNotEmpty) {
        item['community_icon_id'] = category.communityIconId;
      }

      categoryItems.add(item);
    }

    // 3. 生成 YAML 配置
    final config = {
      'version': _version,
      'exported_at': DateTime.now().toIso8601String(),
      'categories': categoryItems,
    };

    final yamlContent = _toYaml(config);
    final yamlBytes = utf8.encode(yamlContent);
    archive
        .addFile(ArchiveFile('categories.yaml', yamlBytes.length, yamlBytes));

    logger.info(_tag, '已添加配置文件: ${categories.length} 个分类');

    // 4. 添加自定义图标文件
    if (customIconFiles.isNotEmpty) {
      final appDir = await getApplicationDocumentsDirectory();
      final iconDir = Directory('${appDir.path}/custom_icons');

      for (final fileName in customIconFiles) {
        final file = File('${iconDir.path}/$fileName');
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          archive.addFile(
              ArchiveFile('custom_icons/$fileName', bytes.length, bytes));
          logger.debug(_tag, '已添加图标: $fileName');
        } else {
          logger.warning(_tag, '图标文件不存在: $fileName');
        }
      }

      logger.info(_tag, '已添加 ${customIconFiles.length} 个自定义图标');
    }

    // 5. 压缩并保存
    final zipData = ZipEncoder().encode(archive);
    if (zipData == null) {
      throw Exception(
          resolveAppLocalizations(null).categoryPackageCompressFailed);
    }

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(zipData);

    logger.info(_tag, '分类包已导出: $outputPath');
    return outputPath;
  }

  /// Parse all rows and validate relationships before offering a destructive action.
  /// The preview owns the bytes. A file changed after confirmation cannot replace it.
  static Future<CategoryImportPlan> prepareImport({
    required String filePath,
    required CategoryLibrary library,
    required bool overwrite,
  }) async {
    final bytes = await File(filePath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final yaml = archive.findFile('categories.yaml');
    if (yaml == null || !yaml.isFile || yaml.size > 4 * 1024 * 1024) {
      throw const FormatException();
    }
    final config = loadYaml(utf8.decode(yaml.content as List<int>));
    if (config is! Map ||
        (config['version'] ?? 1) != _version ||
        config['categories'] is! List) {
      throw const FormatException();
    }
    final rows = <_PackageRow>[];
    final keys = <String>{};
    final icons = <String, Uint8List>{};
    for (final value in config['categories'] as List) {
      final map = Map<String, dynamic>.from(value as Map);
      final kind = map['kind'] as String;
      // Legacy "all" packages also contained the app-owned transfer icon.
      if (kind == 'transfer') continue;
      final name = (map['name'] as String).trim();
      final level = map['level'] as int? ?? 1;
      final parent = (map['parent_name'] as String?)?.trim();
      final iconType = map['icon_type'] as String? ?? 'material';
      if (!{'expense', 'income'}.contains(kind) ||
          name.isEmpty ||
          !keys.add(_key(kind, name)) ||
          (level != 1 && level != 2) ||
          (level == 1 && parent != null) ||
          (level == 2 && (parent == null || parent.isEmpty)) ||
          !{'material', 'custom', 'community'}.contains(iconType)) {
        throw const FormatException();
      }
      String? file;
      if (iconType == 'custom') {
        file =
            'custom_icons/${path.basename(map['custom_icon_path'] as String)}';
        final entry = archive.findFile(file);
        if (entry == null ||
            !entry.isFile ||
            entry.size <= 0 ||
            entry.size > CustomIconService.maxUploadSize) {
          throw const FormatException();
        }
        if (!icons.containsKey(file)) {
          final data = Uint8List.fromList(entry.content as List<int>);
          final codec = await ui.instantiateImageCodec(data,
              targetWidth: 96, targetHeight: 96);
          try {
            final frame = await codec.getNextFrame();
            frame.image.dispose();
          } finally {
            codec.dispose();
          }
          icons[file] = data;
        }
      }
      rows.add((
        kind: kind,
        name: name,
        parent: parent,
        icon: map['icon'] as String?,
        sort: map['sort_order'] as int? ?? 0,
        iconType: iconType,
        file: file,
        community: map['community_icon_id'] as String?
      ));
    }
    if (rows.isEmpty) throw const FormatException();
    final before = await library.snapshot();
    final kinds = rows.map((r) => r.kind).toSet();
    final roots = {
      for (final r in rows)
        if (r.parent == null) _key(r.kind, r.name)
    };
    final requiredLocal = {
      for (final r in rows)
        if (r.parent != null && !roots.contains(_key(r.kind, r.parent!)))
          _key(r.kind, r.parent!)
    };
    final retainedIds = {
      for (final c in before.all)
        if (requiredLocal.contains(_key(c.kind, c.name))) c.id
    };
    final removed = [
      if (overwrite)
        for (final c in before.all)
          if (kinds.contains(c.kind) &&
              !before.protectedIds.contains(c.id) &&
              !retainedIds.contains(c.id))
            c
    ];
    final removedIds = removed.map((c) => c.id).toSet();
    final existing = {
      for (final c in before.all)
        if (!removedIds.contains(c.id)) _key(c.kind, c.name): c
    };
    final additions = <_PackageRow>[], skipped = <_PackageRow>[];
    for (final r in [
      ...rows.where((c) => c.parent == null),
      ...rows.where((c) => c.parent != null)
    ]) {
      if (r.parent != null) {
        final key = _key(r.kind, r.parent!);
        if (existing.containsKey(key)
            ? existing[key]!.level != 1
            : !roots.contains(key)) {
          throw const FormatException();
        }
      }
      (existing.containsKey(_key(r.kind, r.name)) ? skipped : additions).add(r);
    }
    return CategoryImportPlan._(
        library, removed, existing, additions, skipped, icons, kinds);
  }

  // JSON is a YAML subset and escapes user-entered quotes and newlines.
  static String _toYaml(Map<String, dynamic> data) =>
      const JsonEncoder.withIndent('  ').convert(data);
}

typedef _PackageRow = ({
  String name,
  String kind,
  String? icon,
  String? parent,
  int sort,
  String iconType,
  String? file,
  String? community
});
String _key(String kind, String name) => '$kind|${name.toLowerCase()}';

class CategoryImportPlan {
  CategoryImportPlan._(this._library, this.removed, this._existing,
      this._additions, this._skipped, this._icons, this._kinds);
  final CategoryLibrary _library;
  final Map<String, Category> _existing;
  final List<_PackageRow> _additions, _skipped;
  final Map<String, Uint8List> _icons;
  final Set<String> _kinds;
  final List<Category> removed;
  List<String> _labels(Iterable<_PackageRow> rows, AppLocalizations l) => [
        for (final c in rows)
          [
            c.kind == 'expense' ? l.categoryExpense : l.categoryIncome,
            if (c.parent != null) c.parent!,
            c.name
          ].join(' › ')
      ];
  List<String> additions(AppLocalizations l) => _labels(_additions, l);
  List<String> retained(AppLocalizations l) => _labels(_skipped, l);
  List<String> deletions(AppLocalizations l) {
    final all = {
      for (final c in [..._existing.values, ...removed]) c.id: c
    };
    return [
      for (final c in removed)
        [
          c.kind == 'expense' ? l.categoryExpense : l.categoryIncome,
          if (all[c.parentId] != null) all[c.parentId]!.name,
          c.name
        ].join(' › ')
    ];
  }

  Future<CategoryImportResult> apply() async {
    final staged = <String, File>{};
    final service = CustomIconService();
    try {
      for (final key
          in _additions.map((c) => c.file).whereType<String>().toSet()) {
        final dir = await service.getIconDirectory();
        final file = File(path.join(
            dir.path, 'imported_${const Uuid().v4()}${path.extension(key)}'));
        await file.create(exclusive: true);
        staged[key] = file;
        await file.writeAsBytes(_icons[key]!);
        await service.validateImage(file);
      }
      final repo = _library.repo;
      await _library.replace(removed, () async {
        final current = (await repo.getAllCategories())
            .where((c) => _kinds.contains(c.kind))
            .toList();
        if (current.length !=
                _existing.values.where((c) => _kinds.contains(c.kind)).length ||
            current.any((c) => _existing[_key(c.kind, c.name)] != c)) {
          throw const CategoryChanged();
        }
        final ids = {for (final c in current) _key(c.kind, c.name): c.id};
        for (final row in _additions) {
          final parent =
              row.parent == null ? null : ids[_key(row.kind, row.parent!)]!;
          final id = await repo.createCategory(
              name: row.name,
              kind: row.kind,
              icon: row.icon,
              sortOrder: row.sort,
              parentId: parent,
              level: parent == null ? 1 : 2);
          ids[_key(row.kind, row.name)] = id;
          if (row.iconType != 'material' || row.community != null) {
            await repo.updateCategoryIcon(id,
                iconType: row.iconType,
                icon: row.icon,
                customIconPath: row.file == null
                    ? null
                    : 'custom_icons/${path.basename(staged[row.file]!.path)}',
                communityIconId: row.community);
          }
        }
      });
      return CategoryImportResult(
          imported: _additions.length,
          skipped: _skipped.length,
          iconsImported: staged.length);
    } catch (_) {
      for (final file in staged.values) {
        try {
          await file.delete();
        } on FileSystemException catch (e) {
          logger.warning('CategoryPackage', '清理暂存图标失败', e);
        }
      }
      rethrow;
    }
  }
}

/// 分类导入结果
class CategoryImportResult {
  final int imported;
  final int skipped;
  final int iconsImported;

  CategoryImportResult({
    required this.imported,
    required this.skipped,
    required this.iconsImported,
  });
}
