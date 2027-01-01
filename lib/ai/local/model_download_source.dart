import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 模型文件的下载站点。同一份文件在各站点逐字节相同，下载后按同一 SHA-256 校验。
enum ModelDownloadFamily { huggingFace, modelScope }

/// 用户可选的下载方式，决定先尝试哪个站点。
enum ModelDownloadSource {
  /// 优先使用上次连通的站点，没有记录时先连 Hugging Face。
  automatic,

  /// 优先从魔搭下载。
  modelScope,

  /// 优先从 Hugging Face 下载。
  huggingFace;

  static ModelDownloadSource fromName(String? name) =>
      _named(values, name) ?? ModelDownloadSource.automatic;
}

T? _named<T extends Enum>(List<T> values, String? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// 保存用户选择的下载方式，并记住最近一次连通的站点。
class ModelDownloadSourceStore extends ChangeNotifier {
  ModelDownloadSourceStore();

  static const choiceKey = 'local_ai_download_source';
  static const reachedKey = 'local_ai_download_source_reached';

  ModelDownloadSource _choice = ModelDownloadSource.automatic;
  ModelDownloadFamily? _reached;

  ModelDownloadSource get choice => _choice;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _choice = ModelDownloadSource.fromName(prefs.getString(choiceKey));
    _reached = _named(ModelDownloadFamily.values, prefs.getString(reachedKey));
    notifyListeners();
  }

  Future<void> select(ModelDownloadSource source) async {
    _choice = source;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(choiceKey, source.name);
  }

  /// 记录刚连通的站点，之后的下载优先使用它。
  void reached(ModelDownloadFamily family) {
    if (_reached == family) return;
    _reached = family;
    SharedPreferences.getInstance()
        .then((prefs) => prefs.setString(reachedKey, family.name))
        .ignore();
  }

  /// 本次下载依次尝试的站点。
  List<ModelDownloadFamily> get order {
    final first = switch (_choice) {
      ModelDownloadSource.automatic => _reached,
      ModelDownloadSource.modelScope => ModelDownloadFamily.modelScope,
      ModelDownloadSource.huggingFace => ModelDownloadFamily.huggingFace,
    };
    return [
      if (first != null) first,
      ...ModelDownloadFamily.values.where((family) => family != first),
    ];
  }
}
