import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../ai/local/on_device_model.dart';
import '../../../../services/system/logger_service.dart';

final maintenancePlatformProvider =
    Provider<TargetPlatform>((ref) => Platform.isIOS
        ? TargetPlatform.iOS
        : Platform.isAndroid
            ? TargetPlatform.android
            : defaultTargetPlatform);
final maintenanceLoggerProvider = Provider<LoggerService>((ref) => logger);

/// App-owned IO boundary. Production retains the original path-provider roots.
class MaintenanceStorageAccess {
  MaintenanceStorageAccess(
      {Future<Directory> Function()? documents,
      Future<Directory?> Function()? cache,
      Future<Directory?> Function()? external,
      Future<void> Function(File)? deleteFile,
      Future<void> Function()? prepareOnDeviceModelRemoval,
      Future<void> Function()? refreshOnDeviceModel})
      : documents = documents ?? getApplicationDocumentsDirectory,
        cache = cache ?? _defaultCache,
        external = external ?? getExternalStorageDirectory,
        deleteFile = deleteFile ?? _delete,
        prepareOnDeviceModelRemoval = prepareOnDeviceModelRemoval ??
            OnDeviceModel.prepareForStorageCleanup,
        refreshOnDeviceModel =
            refreshOnDeviceModel ?? OnDeviceModel.finishStorageCleanup;
  final Future<Directory> Function() documents;
  final Future<Directory?> Function() cache;
  final Future<Directory?> Function() external;
  final Future<void> Function(File) deleteFile;
  final Future<void> Function() prepareOnDeviceModelRemoval;
  final Future<void> Function() refreshOnDeviceModel;

  static Future<Directory?> _defaultCache() async {
    try {
      return await getApplicationCacheDirectory();
    } on MissingPluginException {
      return null;
    }
  }

  static Future<void> _delete(File file) async {
    await file.delete();
  }
}

final maintenanceStorageAccessProvider =
    Provider<MaintenanceStorageAccess>((ref) => MaintenanceStorageAccess());
