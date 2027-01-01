import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../system/logger_service.dart';

/// 管理 AI 任务队列暂存的原始图片、压缩识别副本与语音文件。
///
/// 目录位置：`<appSupport>/ai_tasks/<taskId>/`
/// 即使系统清理 `tmp/` 或用户删除相册原图，延迟推理与确认挂附件依然安全。
class AiTaskMediaStore {
  static const String _tag = 'AiTaskMediaStore';
  static const String directoryName = 'ai_tasks';

  final Future<Directory> Function() _getSupportDirectory;

  AiTaskMediaStore({
    Future<Directory> Function()? supportDirectory,
  }) : _getSupportDirectory = supportDirectory ?? getApplicationSupportDirectory;

  Future<Directory> rootDir() async {
    final base = await _getSupportDirectory();
    return Directory(p.join(base.path, directoryName));
  }

  Future<Directory> taskDir(String taskId) async {
    final root = await rootDir();
    final dir = Directory(p.join(root.path, taskId));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// 将外部/临时图片隔离拷贝到任务目录，返回稳定的本地路径。
  /// 原图放入 `orig/<原始文件名>`，后续挂正式附件时可完整保留原文件名。
  Future<({String originalPath, String? recognitionPath})> stageImage({
    required String taskId,
    required File originalFile,
    File? recognitionFile,
  }) async {
    final dir = await taskDir(taskId);
    final rawName = p.basename(originalFile.path);
    final safeName = rawName.isEmpty
        ? 'original.jpg'
        : (p.extension(rawName).isEmpty ? '$rawName.jpg' : rawName);
    final origDir = Directory(p.join(dir.path, 'orig'));
    if (!await origDir.exists()) {
      await origDir.create(recursive: true);
    }
    final originalDest = File(p.join(origDir.path, safeName));
    await originalFile.copy(originalDest.path);

    String? recognitionPath;
    if (recognitionFile != null && recognitionFile.path != originalFile.path) {
      final recExt = p.extension(recognitionFile.path).isEmpty
          ? '.jpg'
          : p.extension(recognitionFile.path);
      final recDest = File(p.join(dir.path, 'recognition$recExt'));
      await recognitionFile.copy(recDest.path);
      recognitionPath = recDest.path;
    }
    return (
      originalPath: originalDest.path,
      recognitionPath: recognitionPath,
    );
  }

  /// 将录音文件隔离拷贝到任务目录，便于后台转写与待确认区回放。
  Future<String> stageAudio({
    required String taskId,
    required File audioFile,
  }) async {
    final dir = await taskDir(taskId);
    final ext = p.extension(audioFile.path).isEmpty
        ? '.wav'
        : p.extension(audioFile.path);
    final dest = File(p.join(dir.path, 'audio$ext'));
    await audioFile.copy(dest.path);
    return dest.path;
  }

  /// 推理结束后立即删除压缩识别副本（保留原图供核对/挂附件）。
  Future<void> deleteRecognitionCopy(String? recognitionPath) async {
    if (recognitionPath == null || recognitionPath.isEmpty) return;
    try {
      final f = File(recognitionPath);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (e) {
      logger.debug(_tag, '删除识别副本失败(忽略): $e');
    }
  }

  /// 删除整个任务的暂存目录。
  Future<void> deleteTaskDir(String taskId) async {
    try {
      final root = await rootDir();
      final dir = Directory(p.join(root.path, taskId));
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (e) {
      logger.debug(_tag, '删除任务目录失败(忽略): $taskId, $e');
    }
  }

  /// 扫描可安全清理的孤儿/已完成任务文件（绝不触碰 [protectedTaskIds]）。
  Future<List<File>> scanCleanableFiles(Set<String> protectedTaskIds) async {
    final root = await rootDir();
    if (!await root.exists()) return const [];
    final cleanable = <File>[];
    await for (final entity in root.list(followLinks: false)) {
      if (entity is Directory) {
        final name = p.basename(entity.path);
        if (protectedTaskIds.contains(name)) continue;
        await for (final child
            in entity.list(recursive: true, followLinks: false)) {
          if (child is File) cleanable.add(child);
        }
      } else if (entity is File) {
        cleanable.add(entity);
      }
    }
    return cleanable;
  }

  /// 回收孤儿目录（数据库里不再存在或已终态的无引用暂存目录）。
  ///
  /// 当传入 [resolveProtectedTaskIds] 时，先枚举磁盘目录再解析受保护 ID 集合，
  /// 避免「先查受保护集合 → 并发入队新建目录 → 枚举磁盘误删新目录」的竞态。
  Future<void> cleanupOrphanDirs(
    Set<String> protectedTaskIds, {
    Future<Set<String>> Function()? resolveProtectedTaskIds,
  }) async {
    final root = await rootDir();
    if (!await root.exists()) return;
    final candidates = <Directory>[];
    await for (final entity in root.list(followLinks: false)) {
      if (entity is Directory) {
        candidates.add(entity);
      }
    }
    if (candidates.isEmpty) return;
    final effectiveProtected = resolveProtectedTaskIds == null
        ? protectedTaskIds
        : {...protectedTaskIds, ...await resolveProtectedTaskIds()};
    for (final dir in candidates) {
      final name = p.basename(dir.path);
      if (effectiveProtected.contains(name)) continue;
      try {
        await dir.delete(recursive: true);
      } catch (e) {
        logger.debug(_tag, '清理孤儿任务目录失败(忽略): $name, $e');
      }
    }
  }
}
