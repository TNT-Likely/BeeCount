import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../services/system/logger_service.dart';
import 'model_download_source.dart';
import 'native_local_model.dart';
import 'native_local_speech.dart';

export 'model_download_source.dart'
    show ModelDownloadFamily, ModelDownloadSource, ModelDownloadSourceStore;
export 'native_local_model.dart' show LocalInferenceError, LocalTextGeneration;

typedef ModelFile = ({
  String sourceName,
  String cacheName,
  int size,
  String hash,
});

/// 同一份文件在某个站点的位置，[revision] 是该站点上固定的提交号。
typedef ModelOrigin = ({String repository, String revision});

typedef ModelArtifact = ({
  String name,
  String sizeLabel,
  ModelOrigin huggingFace,
  List<ModelOrigin> modelScope,
  List<ModelFile> files,
});

typedef _Candidate = ({ModelDownloadFamily family, String origin, String url});

enum OnDeviceModelPhase {
  unavailable,
  missing,
  downloading,
  paused,
  verifying,
  ready,
  networkError,
  integrityError,
  storageError,
}

/// 本机语音模型自检结果（包含测试音频样本信息与实际转写输出）。
class OnDeviceSpeechTestResult {
  const OnDeviceSpeechTestResult({
    required this.sampleName,
    required this.transcript,
    required this.elapsedMs,
    this.durationSeconds,
  });

  final String sampleName;
  final String transcript;
  final int elapsedMs;
  final double? durationSeconds;
}

Future<String> _digest(String path) => Isolate.run(
    () async => (await sha256.bind(File(path).openRead()).first).toString());

final _contentRange =
    RegExp(r'^bytes (\d+)-(\d+)/(\d+)$', caseSensitive: false);

class OnDeviceModel extends ChangeNotifier with WidgetsBindingObserver {
  OnDeviceModel({
    required this.runtime,
    required Future<Directory> Function() cacheDirectory,
    ModelArtifact artifact = _candidate,
    this.projector,
    ModelDownloadSourceStore? sources,
  })  : _cacheDirectory = cacheDirectory,
        _recognizer = null,
        _artifact = artifact,
        _sources = sources ?? downloadSources,
        _client = Dio.new;

  /// 仅供测试：使用给定的文件清单、下载源和 HTTP 客户端。
  @visibleForTesting
  OnDeviceModel.forTesting({
    required this.runtime,
    required ModelArtifact artifact,
    required Future<Directory> Function() cacheDirectory,
    required ModelDownloadSourceStore sources,
    required Dio Function(BaseOptions options) client,
  })  : projector = null,
        _cacheDirectory = cacheDirectory,
        _recognizer = null,
        _artifact = artifact,
        _sources = sources,
        _client = client;

  OnDeviceModel._speech(this._recognizer)
      : runtime = null,
        projector = null,
        _cacheDirectory = getApplicationCacheDirectory,
        _artifact = _speechArtifact,
        _sources = downloadSources,
        _client = Dio.new;

  static final _mobileModels = _createMobileModels();
  static final _catalogKey = Object();
  static List<OnDeviceModel> get models =>
      Zone.current[_catalogKey] as List<OnDeviceModel>? ?? _mobileModels;

  @visibleForTesting
  static T withModels<T>(List<OnDeviceModel> models, T Function() run) =>
      runZoned(run, zoneValues: {_catalogKey: models});

  static OnDeviceModel get shared => models.first;
  static final speechModel = _createSpeechModel();
  static final downloadSources = ModelDownloadSourceStore();

  static OnDeviceModel _createSpeechModel() {
    final model = OnDeviceModel._speech(
        const bool.fromEnvironment('BEECOUNT_LOCAL_AI')
            ? NativeLocalSpeech.openMobile()
            : null);
    if (model.supported) {
      WidgetsBinding.instance.addObserver(model);
      unawaited(model.refresh());
    }
    return model;
  }

  static List<OnDeviceModel> _createMobileModels() {
    final models = createCatalog(
      runtime: const bool.fromEnvironment('BEECOUNT_LOCAL_AI')
          ? NativeLocalModel.openMobile()
          : null,
      cacheDirectory: getApplicationCacheDirectory,
    );
    if (models.first.supported) {
      // 原生运行时串行加载权重，整个目录共用一个生命周期监听。
      WidgetsBinding.instance.addObserver(models.first);
      _refreshModels(models);
    }
    return models;
  }

  static void _refreshModels(Iterable<OnDeviceModel> models) {
    for (final model in models) {
      unawaited(model.refresh());
      unawaited(model.projector?.refresh());
    }
  }

  /// 每个基础模型配对自己的视觉扩展，原生桥接在换模型时释放上一个模型。
  static List<OnDeviceModel> createCatalog({
    required NativeLocalModel? runtime,
    required Future<Directory> Function() cacheDirectory,
  }) {
    OnDeviceModel build(ModelArtifact base, ModelArtifact? vision) =>
        OnDeviceModel(
          runtime: runtime,
          cacheDirectory: cacheDirectory,
          artifact: base,
          projector: vision == null
              ? null
              : OnDeviceModel(
                  runtime: runtime?.supportsVision == true ? runtime : null,
                  cacheDirectory: cacheDirectory,
                  artifact: vision,
                ),
        );
    return List.unmodifiable([
      build(_candidate, _smallBuild ? null : _visionArtifact),
      if (!_smallBuild) build(_miniCpm, _miniCpmVision),
    ]);
  }

  static OnDeviceModel? find(String modelId) {
    for (final model in models) {
      if (model.name == modelId) return model;
    }
    return null;
  }

  static OnDeviceModel require(String modelId) =>
      find(modelId) ?? (throw LocalInferenceError.modelUnavailable);

  // 每个模型先从 Hugging Face 下载，连不上时改用魔搭上的同一份文件。
  // 两边内容逐字节相同，下载后按同一个 SHA-256 校验。
  static const ModelOrigin _qwen2bHuggingFace = (
    repository: 'unsloth/Qwen3.5-2B-GGUF',
    revision: 'f6d5376be1edb4d416d56da11e5397a961aca8ae',
  );
  static const ModelOrigin _qwen2bModelScope = (
    repository: 'unsloth/Qwen3.5-2B-GGUF',
    revision: '90057e31161eb95cc0bc1413c4f53b44de9b49c8',
  );
  static const ModelArtifact _base2b = (
    name: 'Qwen3.5 2B',
    sizeLabel: '1.28 GB',
    huggingFace: _qwen2bHuggingFace,
    modelScope: [_qwen2bModelScope],
    files: [
      (
        sourceName: 'Qwen3.5-2B-Q4_K_M.gguf',
        cacheName: 'Qwen3.5-2B-f6d5376.gguf',
        size: 1280835840,
        hash:
            'aaf42c8b7c3cab2bf3d69c355048d4a0ee9973d48f16c731c0520ee914699223',
      ),
    ],
  );
  static final ModelArtifact _visionArtifact = (
    name: _base2b.name,
    sizeLabel: '668 MB',
    huggingFace: _base2b.huggingFace,
    modelScope: _base2b.modelScope,
    files: [
      (
        sourceName: 'mmproj-F16.gguf',
        cacheName: 'Qwen3.5-2B-mmproj-F16-f6d5376.gguf',
        size: 668227264,
        hash:
            '7035e9cb8d7c6a9681d07eef9a364783e86ea4cd73faab2eabb4f43a101830c7',
      ),
    ],
  );
  static const ModelArtifact _miniCpm = (
    name: 'MiniCPM-V 4.7 1B',
    sizeLabel: '672 MB',
    huggingFace: (
      repository: 'openbmb/MiniCPM-V-4.7-1B-gguf',
      revision: 'e81247fa2eac0d99e43aeac55da199221959af15',
    ),
    modelScope: [
      (
        repository: 'OpenBMB/MiniCPM-V-4.7-1B-gguf',
        revision: '09e8653c42269381b9c5a3921dac6ec72585e230',
      ),
    ],
    files: [
      (
        sourceName: 'MiniCPM-V-4_7-1B-Q4_K_M.gguf',
        cacheName: 'MiniCPM-V-4_7-1B-Q4_K_M-e81247f.gguf',
        size: 672003680,
        hash:
            'f18f594747e5317ab490cff9c06339c9cfb89acbe2f02ebc48a4e167bc23576d',
      ),
    ],
  );
  static final ModelArtifact _miniCpmVision = (
    name: _miniCpm.name,
    sizeLabel: '901 MB',
    huggingFace: _miniCpm.huggingFace,
    modelScope: _miniCpm.modelScope,
    files: [
      (
        sourceName: 'mmproj-model-f16-4x.gguf',
        cacheName: 'MiniCPM-V-4_7-1B-mmproj-F16-4x-e81247f.gguf',
        size: 901033888,
        hash:
            '1e0ab439877e6896ded59ff24cdd242fdffb236394f6fc4a5b019cbd60bb5f4a',
      ),
    ],
  );
  static const _speechPrefix = 'SenseVoiceSmall-int8-2365bae';
  static const ModelFile _speechWeights = (
    sourceName: 'model.int8.onnx',
    cacheName: '$_speechPrefix.onnx',
    size: 239233841,
    hash: 'c71f0ce00bec95b07744e116345e33d8cbbe08cef896382cf907bf4b51a2cd51',
  );
  static const ModelFile _speechTokens = (
    sourceName: 'tokens.txt',
    cacheName: '$_speechPrefix.tokens.txt',
    size: 315894,
    hash: 'f449eb28dc567533d7fa59be34e2abca8784f771850c78a47fb731a31429a1dc',
  );
  static const ModelFile _speechSample = (
    sourceName: 'test_wavs/zh.wav',
    cacheName: '$_speechPrefix.sample.wav',
    size: 178988,
    hash: 'b77f1794fe374a0ba1ee1dc458bfaf9349496cbbfc32780c50ba3c5a7ad8e373',
  );
  static const ModelArtifact _speechArtifact = (
    name: 'SenseVoice Small',
    sizeLabel: '240 MB',
    huggingFace: (
      repository:
          'csukuangfj/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17',
      revision: '2365baeacb507f821a0c8120fcee3d484dba7a07',
    ),
    // 作者仓库没有镜像到魔搭，用的是魔搭上内容相同的两份副本。
    modelScope: [
      (
        repository: 'WEAAEW/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17',
        revision: '59ee0bceb05d61d4148341323e509db2899bd9a2',
      ),
      (
        repository:
            'mariolux/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17',
        revision: '99b4224019087e0856cff3f5debbe5a8bb9bc3aa',
      ),
    ],
    files: [_speechWeights, _speechTokens, _speechSample],
  );
  static const _smallBuild =
      String.fromEnvironment('BEECOUNT_LOCAL_AI_MODEL') == '0.8b';
  static const ModelArtifact _candidate = _smallBuild
      ? (
          name: 'Qwen3.5 0.8B',
          sizeLabel: '533 MB',
          huggingFace: (
            repository: 'unsloth/Qwen3.5-0.8B-GGUF',
            revision: '5aea8824cba95d22990acc6ea66c2c1909530650',
          ),
          modelScope: [
            (
              repository: 'unsloth/Qwen3.5-0.8B-GGUF',
              revision: '88467eb7c8e3b6e7894c794f373050d4dbc6ae8a',
            ),
          ],
          files: [
            (
              sourceName: 'Qwen3.5-0.8B-Q4_K_M.gguf',
              cacheName: 'Qwen3.5-0.8B-5aea882.gguf',
              size: 532517120,
              hash:
                  'bd258782e35f7f458f8aced1adc035e6e92e89bc735ba3be3d8d38a06121dc517',
            ),
          ],
        )
      : _base2b;
  String get name => _artifact.name;
  String get sizeLabel => _artifact.sizeLabel;
  bool get isMiniCpm => _artifact == _miniCpm;
  static String get speechDisplayName => _speechArtifact.name;
  static String get speechDisplaySize => _speechArtifact.sizeLabel;

  final NativeLocalModel? runtime;
  final OnDeviceModel? projector;
  final NativeLocalSpeech? _recognizer;
  final ModelArtifact _artifact;
  final Future<Directory> Function() _cacheDirectory;
  final ModelDownloadSourceStore _sources;
  final Dio Function(BaseOptions options) _client;
  Future<Directory>? _directory;
  Future<void>? _download;
  CancelToken? _cancel;
  bool _removing = false;
  static bool _clearingStorage = false;
  OnDeviceModelPhase _phase = OnDeviceModelPhase.missing;
  int _downloaded = 0;
  ModelDownloadFamily? _activeSource;
  bool _connecting = false;

  bool get supported => runtime != null || _recognizer != null;
  OnDeviceModelPhase get phase =>
      supported ? _phase : OnDeviceModelPhase.unavailable;
  late final _totalSize =
      _artifact.files.fold(0, (sum, file) => sum + file.size);
  double get progress => _downloaded / _totalSize;
  bool get _blocked => _removing || _clearingStorage;

  /// 正在连接或下载时使用的站点，其余时间为 null。
  ModelDownloadFamily? get activeSource => _activeSource;

  /// 已发出请求、还没收到响应。
  bool get connecting => _connecting;

  Future<Directory> get _modelDirectory =>
      _directory ??= _openDirectory().catchError(
        (Object error, StackTrace stack) {
          _directory = null;
          Error.throwWithStackTrace(error, stack);
        },
      );

  static const storageDirectoryName = 'local-ai';

  static bool isManagedModelFile(String path) {
    if (path.endsWith('.gguf') || path.endsWith('.gguf.part')) return true;
    final basename = p.basename(path);
    return _speechArtifact.files.any((file) =>
        basename == file.cacheName || basename == '${file.cacheName}.part');
  }

  Future<Directory> _openDirectory() async {
    final directory = await _cacheDirectory();
    final models = Directory(p.join(directory.path, storageDirectoryName));
    await models.create(recursive: true);
    return models;
  }

  Future<File> _fileFor(ModelFile spec) async =>
      File(p.join((await _modelDirectory).path, spec.cacheName));

  Future<File> get _file => _fileFor(_artifact.files.first);

  static Future<bool> _isInstalled(File file, ModelFile spec) async {
    final stat = await file.stat();
    return stat.type == FileSystemEntityType.file && stat.size == spec.size;
  }

  Future<bool> ready() async {
    if (!supported || _blocked) return false;
    try {
      for (final spec in _artifact.files) {
        if (!await _isInstalled(await _fileFor(spec), spec)) return false;
      }
      return !_blocked;
    } on FileSystemException {
      return false;
    }
  }

  Future<void> refresh() async {
    if (_download != null || _blocked || !supported) return;
    try {
      var installed = true;
      var downloaded = 0;
      for (final spec in _artifact.files) {
        final file = await _fileFor(spec);
        if (await _isInstalled(file, spec)) {
          downloaded += spec.size;
        } else {
          installed = false;
          final partial = await File('${file.path}.part').stat();
          downloaded += partial.size.clamp(0, spec.size).toInt();
        }
      }
      if (_download != null || _blocked) return;
      _downloaded = downloaded;
      _setPhase(installed
          ? OnDeviceModelPhase.ready
          : _downloaded > 0
              ? OnDeviceModelPhase.paused
              : OnDeviceModelPhase.missing);
    } on FileSystemException {
      _setPhase(OnDeviceModelPhase.storageError);
    }
  }

  Future<void> download() {
    if (!supported || _blocked) return Future.value();
    return _download ??= _install().whenComplete(() {
      _download = null;
      _cancel = null;
    });
  }

  void pause() => _cancel?.cancel();

  Future<void> _install() async {
    final cancel = CancelToken();
    _cancel = cancel;
    final dio = _client(BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 25),
      maxRedirects: 6,
      headers: {HttpHeaders.acceptEncodingHeader: 'identity'},
    ));
    try {
      await _sources.load();
      final unusable = <String>{};
      _downloaded = 0;
      for (final spec in _artifact.files) {
        final file = await _fileFor(spec);
        if (await _isInstalled(file, spec)) {
          _downloaded += spec.size;
          continue;
        }
        final failure = await _downloadFile(dio, cancel, file, spec, unusable);
        if (failure != null) return _setPhase(failure);
      }
      _setPhase(OnDeviceModelPhase.ready);
    } on DioException catch (error) {
      logger.debug('OnDeviceModel', '模型下载请求结束', {
        'status': error.response?.statusCode,
        'type': error.type.name,
        'cause': error.error?.runtimeType.toString(),
      });
      _setPhase(error.type == DioExceptionType.cancel
          ? OnDeviceModelPhase.paused
          : OnDeviceModelPhase.networkError);
    } on FileSystemException {
      _setPhase(OnDeviceModelPhase.storageError);
    } on IOException catch (error) {
      logger.debug('OnDeviceModel', '模型下载连接结束', {
        'cause': error.runtimeType.toString(),
      });
      _setPhase(cancel.isCancelled
          ? OnDeviceModelPhase.paused
          : OnDeviceModelPhase.networkError);
    } finally {
      dio.close(force: true);
      if (_activeSource != null || _connecting) {
        _activeSource = null;
        _connecting = false;
        notifyListeners();
      }
    }
  }

  Iterable<_Candidate> _candidates(ModelFile spec, Set<String> unusable) sync* {
    for (final family in _sources.order) {
      final origins = switch (family) {
        ModelDownloadFamily.huggingFace => [_artifact.huggingFace],
        ModelDownloadFamily.modelScope => _artifact.modelScope,
      };
      for (final origin in origins) {
        final key = '${family.name}:${origin.repository}@${origin.revision}';
        if (unusable.contains(key)) continue;
        final site = switch (family) {
          ModelDownloadFamily.huggingFace => 'https://huggingface.co',
          ModelDownloadFamily.modelScope => 'https://modelscope.cn/models',
        };
        yield (
          family: family,
          origin: key,
          url: '$site/${origin.repository}/resolve/'
              '${origin.revision}/${spec.sourceName}',
        );
      }
    }
  }

  /// 响应体从文件的哪个字节开始；不是这份文件的预期内容时返回 null。
  int? _bodyStart(Response<ResponseBody> response, ModelFile spec, int offset) {
    final status = response.statusCode;
    if (status != 200 && status != 206) return null;
    final headers = response.headers;
    final match =
        _contentRange.firstMatch(headers.value('content-range') ?? '');
    // 魔搭上的小文件带 Range 请求时返回 200 加 Content-Range，状态码不能说明是否续传。
    final start = match == null ? 0 : int.parse(match[1]!);
    final end = match == null ? spec.size - 1 : int.parse(match[2]!);
    final total = match == null ? spec.size : int.parse(match[3]!);
    final length = int.tryParse(headers.value('content-length') ?? '');
    final consistent = total == spec.size &&
        end == spec.size - 1 &&
        (length == null || length == spec.size - start);
    return consistent && (start == 0 || start == offset) ? start : null;
  }

  /// 依次尝试各个下载位置：连不上或拿到的文件对不上就换下一个，
  /// 下到一半断开则照旧停在中断处，等待继续下载。
  Future<OnDeviceModelPhase?> _downloadFile(
    Dio dio,
    CancelToken cancel,
    File file,
    ModelFile spec,
    Set<String> unusable,
  ) async {
    final before = _downloaded;
    final partial = File('${file.path}.part');
    final candidates = _candidates(spec, unusable).toList();
    for (var i = 0; i < candidates.length; i++) {
      final candidate = candidates[i];
      // 最后一个位置失败时不再换源，结果与只有一个下载位置时相同。
      final last = i == candidates.length - 1;
      final stored = (await partial.stat()).size;
      final offset = stored >= 0 && stored <= spec.size ? stored : 0;
      _downloaded = before + offset;
      var overflow = false;
      if (offset != spec.size) {
        _activeSource = candidate.family;
        _connecting = true;
        _setPhase(OnDeviceModelPhase.downloading);
        final Response<ResponseBody> response;
        try {
          response = await dio.get<ResponseBody>(
            candidate.url,
            cancelToken: cancel,
            options: Options(
              responseType: ResponseType.stream,
              headers: {if (offset > 0) 'Range': 'bytes=$offset-'},
            ),
          );
        } on DioException catch (error) {
          if (last || error.type == DioExceptionType.cancel) rethrow;
          logger.debug('OnDeviceModel', '下载位置不可用，换下一个', {
            'source': candidate.family.name,
            'status': error.response?.statusCode,
            'type': error.type.name,
          });
          continue;
        }
        final start = _bodyStart(response, spec, offset);
        _connecting = false;
        notifyListeners();
        if (start == null) {
          response.data!.stream.listen(null).cancel();
          if (last) return _discardPartial(partial, before);
          unusable.add(candidate.origin);
          continue;
        }
        _sources.reached(candidate.family);
        _downloaded = before + start;
        final sink = await partial.open(
          mode: start > 0 ? FileMode.writeOnlyAppend : FileMode.writeOnly,
        );
        final clock = Stopwatch()..start();
        try {
          await for (final chunk in response.data!.stream) {
            if (cancel.isCancelled) throw cancel.cancelError!;
            if (_downloaded - before + chunk.length > spec.size) {
              overflow = true;
              break;
            }
            await sink.writeFrom(chunk);
            _downloaded += chunk.length;
            if (clock.elapsedMilliseconds >= 150) {
              clock.reset();
              notifyListeners();
            }
          }
          await sink.flush();
        } finally {
          await sink.close();
        }
        if (overflow) {
          await _discardPartial(partial, before);
          if (last) return OnDeviceModelPhase.integrityError;
          unusable.add(candidate.origin);
          continue;
        }
      }
      if (cancel.isCancelled) return OnDeviceModelPhase.paused;
      _setPhase(OnDeviceModelPhase.verifying);
      if (await partial.length() != spec.size) {
        return OnDeviceModelPhase.networkError;
      }
      if (await _digest(partial.path) != spec.hash) {
        await _discardPartial(partial, before);
        if (last) return OnDeviceModelPhase.integrityError;
        unusable.add(candidate.origin);
        continue;
      }
      if (cancel.isCancelled) return OnDeviceModelPhase.paused;
      await partial.rename(file.path);
      return null;
    }
    return OnDeviceModelPhase.integrityError;
  }

  Future<OnDeviceModelPhase> _discardPartial(File partial, int before) async {
    if (await partial.exists()) await partial.delete();
    _downloaded = before;
    return OnDeviceModelPhase.integrityError;
  }

  Future<void> _stopDownload() async {
    pause();
    await _download;
  }

  static Iterable<OnDeviceModel> get _packages sync* {
    for (final model in models) {
      yield model;
      if (model.projector case final vision?) yield vision;
    }
    yield speechModel;
  }

  static Future<void> prepareForStorageCleanup() async {
    _clearingStorage = true;
    try {
      await Future.wait(_packages.map((model) => model._stopDownload()));
      await shared.runtime?.unload();
      await speechModel._recognizer?.waitForIdle();
    } catch (_) {
      _clearingStorage = false;
      rethrow;
    }
  }

  static Future<void> finishStorageCleanup() async {
    _clearingStorage = false;
    await Future.wait(_packages.map((model) => model.refresh()));
  }

  Future<void> remove() async {
    if (_blocked) return;
    _removing = true;
    try {
      await _stopDownload();
      await runtime?.unload(removingFile: (await _file).path);
      await _recognizer?.waitForIdle();
      for (final spec in _artifact.files) {
        final file = await _fileFor(spec);
        for (final stored in [file, File('${file.path}.part')]) {
          if (await stored.exists()) await stored.delete();
        }
      }
      _downloaded = 0;
      _setPhase(OnDeviceModelPhase.missing);
    } on FileSystemException {
      _setPhase(OnDeviceModelPhase.storageError);
    } finally {
      _removing = false;
    }
  }

  Future<LocalTextGeneration> generate({
    required String prompt,
    String grammar = '',
    int maxTokens = 384,
    int context = 4096,
    Duration timeout = const Duration(seconds: 40),
  }) async {
    if (runtime == null || !await ready()) {
      throw LocalInferenceError.modelUnavailable;
    }
    final file = await _file;
    if (_blocked) throw LocalInferenceError.modelUnavailable;
    return runtime!.generate(
      model: file.path,
      prompt: prompt,
      grammar: grammar,
      maxTokens: maxTokens,
      context: context,
      timeout: timeout,
    );
  }

  Future<bool> visionReady() async =>
      await projector?.ready() == true && await ready();

  static Future<String> transcribeSpeech(File audio) =>
      speechModel._transcribeSpeech(audio);

  Future<String> _transcribeSpeech([File? audio]) async {
    final recognizer = _recognizer;
    if (recognizer == null || !await ready()) {
      throw LocalInferenceError.modelUnavailable;
    }
    final model = await _fileFor(_speechWeights);
    final tokens = await _fileFor(_speechTokens);
    final recording = audio ?? await _fileFor(_speechSample);
    if (_blocked) throw LocalInferenceError.modelUnavailable;
    return recognizer.transcribe(
      audio: recording,
      model: model,
      tokens: tokens,
    );
  }

  static const speechSampleDisplayName = 'zh.wav';

  static Future<String> testSpeech() async {
    final result = await testSpeechDetailed();
    return result.transcript;
  }

  static Future<OnDeviceSpeechTestResult> testSpeechDetailed() async {
    final sample = await speechModel._fileFor(_speechSample);
    final duration = await _wavDurationSeconds(sample);
    final clock = Stopwatch()..start();
    final result = await speechModel._transcribeSpeech(sample);
    if (result.isEmpty) throw LocalInferenceError.generationFailed;
    return OnDeviceSpeechTestResult(
      sampleName: speechSampleDisplayName,
      transcript: result,
      elapsedMs: clock.elapsedMilliseconds,
      durationSeconds: duration,
    );
  }

  static Future<double?> _wavDurationSeconds(File file) async {
    try {
      if (!await file.exists()) return null;
      final length = await file.length();
      if (length < 44) return null;
      final raf = await file.open();
      try {
        final header = await raf.read(44);
        if (header.length < 44) return null;
        final data = ByteData.sublistView(header);
        final byteRate = data.getUint32(28, Endian.little);
        if (byteRate <= 0) return null;
        final dataSize = data.getUint32(40, Endian.little);
        final audioBytes =
            dataSize > 0 && dataSize <= length ? dataSize : (length - 44);
        return audioBytes / byteRate;
      } finally {
        await raf.close();
      }
    } catch (_) {
      return null;
    }
  }

  Future<LocalTextGeneration> generateVision({
    required LocalImagePixels image,
    required String prompt,
    String grammar = '',
    int maxTokens = 512,
  }) async {
    if (!await visionReady()) throw LocalInferenceError.modelUnavailable;
    final base = await _file;
    final vision = projector!;
    final projection = await vision._file;
    if (_blocked || vision._blocked) {
      throw LocalInferenceError.modelUnavailable;
    }
    return runtime!.generate(
      model: base.path,
      prompt: prompt,
      grammar: grammar,
      vision: (projector: projection.path, image: image),
      context: prompt.length > 2000 ? 4096 : 2048,
      maxTokens: maxTokens,
      timeout: const Duration(seconds: 120),
    );
  }

  void _setPhase(OnDeviceModelPhase value) {
    _phase = value;
    notifyListeners();
  }

  @override
  void didHaveMemoryPressure() => unawaited(runtime?.unload());

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) unawaited(runtime?.unload());
    if (state == AppLifecycleState.resumed) {
      if (_recognizer != null) {
        unawaited(refresh());
        return;
      }
      _refreshModels(models);
    }
  }
}
