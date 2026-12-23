import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../services/system/logger_service.dart';
import 'native_local_model.dart';
import 'native_local_speech.dart';

export 'native_local_model.dart' show LocalInferenceError, LocalTextGeneration;

typedef _ModelFile = ({
  String sourceName,
  String cacheName,
  int size,
  String hash,
});

typedef _ModelArtifact = ({
  String name,
  String repository,
  String sizeLabel,
  String revision,
  List<_ModelFile> files,
});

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

Future<String> _digest(String path) => Isolate.run(
    () async => (await sha256.bind(File(path).openRead()).first).toString());

class OnDeviceModel extends ChangeNotifier with WidgetsBindingObserver {
  OnDeviceModel(
      {required this.runtime,
      required Future<Directory> Function() cacheDirectory})
      : _cacheDirectory = cacheDirectory,
        _recognizer = null,
        _artifact = _candidate;

  OnDeviceModel._projector(this.runtime)
      : _cacheDirectory = getApplicationCacheDirectory,
        _recognizer = null,
        _artifact = _visionArtifact;

  OnDeviceModel._speech(this._recognizer)
      : runtime = null,
        _cacheDirectory = getApplicationCacheDirectory,
        _artifact = _speechArtifact;

  static final shared = _createMobileModel();
  static final visionProjector = _createProjector();
  static final speechModel = _createSpeechModel();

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

  static OnDeviceModel _createProjector() {
    final model = OnDeviceModel._projector(
        _candidate == _base2b && shared.runtime?.supportsVision == true
            ? shared.runtime
            : null);
    unawaited(model.refresh());
    return model;
  }

  static OnDeviceModel _createMobileModel() {
    final model = OnDeviceModel(
      runtime: const bool.fromEnvironment('BEECOUNT_LOCAL_AI')
          ? NativeLocalModel.openMobile()
          : null,
      cacheDirectory: getApplicationCacheDirectory,
    );
    if (model.supported) {
      WidgetsBinding.instance.addObserver(model);
      unawaited(model.refresh());
    }
    return model;
  }

  static const _ModelArtifact _base2b = (
    name: 'Qwen3.5 2B',
    repository: 'unsloth/Qwen3.5-2B-GGUF',
    sizeLabel: '1.28 GB',
    revision: 'f6d5376be1edb4d416d56da11e5397a961aca8ae',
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
  static final _ModelArtifact _visionArtifact = (
    name: _base2b.name,
    repository: _base2b.repository,
    sizeLabel: '668 MB',
    revision: _base2b.revision,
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
  static const _speechPrefix = 'SenseVoiceSmall-int8-2365bae';
  static const _ModelFile _speechWeights = (
    sourceName: 'model.int8.onnx',
    cacheName: '$_speechPrefix.onnx',
    size: 239233841,
    hash: 'c71f0ce00bec95b07744e116345e33d8cbbe08cef896382cf907bf4b51a2cd51',
  );
  static const _ModelFile _speechTokens = (
    sourceName: 'tokens.txt',
    cacheName: '$_speechPrefix.tokens.txt',
    size: 315894,
    hash: 'f449eb28dc567533d7fa59be34e2abca8784f771850c78a47fb731a31429a1dc',
  );
  static const _ModelFile _speechSample = (
    sourceName: 'test_wavs/zh.wav',
    cacheName: '$_speechPrefix.sample.wav',
    size: 178988,
    hash: 'b77f1794fe374a0ba1ee1dc458bfaf9349496cbbfc32780c50ba3c5a7ad8e373',
  );
  static const _ModelArtifact _speechArtifact = (
    name: 'SenseVoice Small',
    repository: 'csukuangfj/sherpa-onnx-sense-voice-zh-en-ja-ko-yue-2024-07-17',
    revision: '2365baeacb507f821a0c8120fcee3d484dba7a07',
    sizeLabel: '240 MB',
    files: [_speechWeights, _speechTokens, _speechSample],
  );
  static const _ModelArtifact _candidate =
      String.fromEnvironment('BEECOUNT_LOCAL_AI_MODEL') == '0.8b'
          ? (
              name: 'Qwen3.5 0.8B',
              repository: 'unsloth/Qwen3.5-0.8B-GGUF',
              sizeLabel: '533 MB',
              revision: '5aea8824cba95d22990acc6ea66c2c1909530650',
              files: [
                (
                  sourceName: 'Qwen3.5-0.8B-Q4_K_M.gguf',
                  cacheName: 'Qwen3.5-0.8B-5aea882.gguf',
                  size: 532517120,
                  hash:
                      'bd258782e35f7f458f8aced1adc053e6e92e89bc735ba3be89d38a06121dc517',
                ),
              ],
            )
          : _base2b;
  static String get displayName => _candidate.name;
  static String get displaySize => _candidate.sizeLabel;
  static int get fileSize => _candidate.files.single.size;
  static String get visionDisplaySize => _visionArtifact.sizeLabel;
  static String get speechDisplayName => _speechArtifact.name;
  static String get speechDisplaySize => _speechArtifact.sizeLabel;

  String _urlFor(_ModelFile file) =>
      'https://huggingface.co/${_artifact.repository}/resolve/'
      '${_artifact.revision}/${file.sourceName}';

  final NativeLocalModel? runtime;
  final NativeLocalSpeech? _recognizer;
  final _ModelArtifact _artifact;
  final Future<Directory> Function() _cacheDirectory;
  Future<Directory>? _directory;
  Future<void>? _download;
  CancelToken? _cancel;
  bool _removing = false;
  static bool _clearingStorage = false;
  OnDeviceModelPhase _phase = OnDeviceModelPhase.missing;
  int _downloaded = 0;

  bool get supported => runtime != null || _recognizer != null;
  OnDeviceModelPhase get phase =>
      supported ? _phase : OnDeviceModelPhase.unavailable;
  late final _totalSize =
      _artifact.files.fold(0, (sum, file) => sum + file.size);
  double get progress => _downloaded / _totalSize;
  bool get _blocked => _removing || _clearingStorage;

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

  Future<File> _fileFor(_ModelFile spec) async =>
      File(p.join((await _modelDirectory).path, spec.cacheName));

  Future<File> get _file => _fileFor(_artifact.files.first);

  static Future<bool> _isInstalled(File file, _ModelFile spec) async {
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
    final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 25),
      maxRedirects: 6,
      headers: {HttpHeaders.acceptEncodingHeader: 'identity'},
    ));
    try {
      _downloaded = 0;
      for (final spec in _artifact.files) {
        final file = await _fileFor(spec);
        if (await _isInstalled(file, spec)) {
          _downloaded += spec.size;
          continue;
        }
        final failure = await _downloadFile(dio, cancel, file, spec);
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
    } on HttpException {
      logger.debug('OnDeviceModel', '模型下载连接结束');
      _setPhase(cancel.isCancelled
          ? OnDeviceModelPhase.paused
          : OnDeviceModelPhase.networkError);
    } finally {
      dio.close(force: true);
    }
  }

  Future<OnDeviceModelPhase?> _downloadFile(
      Dio dio, CancelToken cancel, File file, _ModelFile spec) async {
    final before = _downloaded;
    final partial = File('${file.path}.part');
    final storedSize = (await partial.stat()).size;
    final offset = storedSize >= 0 && storedSize <= spec.size ? storedSize : 0;
    _downloaded = before + offset;
    if (offset != spec.size) {
      _setPhase(OnDeviceModelPhase.downloading);
      final response = await dio.get<ResponseBody>(
        _urlFor(spec),
        cancelToken: cancel,
        options: Options(
          responseType: ResponseType.stream,
          headers: {if (offset > 0) 'Range': 'bytes=$offset-'},
        ),
      );
      final resumed = response.statusCode == 206 && offset > 0;
      final range = response.headers.value('content-range');
      if ((resumed && range != 'bytes $offset-${spec.size - 1}/${spec.size}') ||
          (!resumed && response.statusCode != 200)) {
        return _discardPartial(partial, before);
      }
      _downloaded = before + (resumed ? offset : 0);
      final sink = await partial.open(
        mode: resumed ? FileMode.writeOnlyAppend : FileMode.writeOnly,
      );
      final clock = Stopwatch()..start();
      var invalidLength = false;
      try {
        await for (final chunk in response.data!.stream) {
          if (cancel.isCancelled) throw cancel.cancelError!;
          if (_downloaded - before + chunk.length > spec.size) {
            invalidLength = true;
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
      if (invalidLength) return _discardPartial(partial, before);
    }
    if (cancel.isCancelled) return OnDeviceModelPhase.paused;
    _setPhase(OnDeviceModelPhase.verifying);
    if (await partial.length() != spec.size) {
      return OnDeviceModelPhase.networkError;
    }
    if (await _digest(partial.path) != spec.hash) {
      return _discardPartial(partial, before);
    }
    if (cancel.isCancelled) return OnDeviceModelPhase.paused;
    await partial.rename(file.path);
    return null;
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

  static Future<void> prepareForStorageCleanup() async {
    _clearingStorage = true;
    try {
      await Future.wait([
        shared._stopDownload(),
        visionProjector._stopDownload(),
        speechModel._stopDownload(),
      ]);
      await shared.runtime?.unload();
      await speechModel._recognizer?.waitForIdle();
    } catch (_) {
      _clearingStorage = false;
      rethrow;
    }
  }

  static Future<void> finishStorageCleanup() async {
    _clearingStorage = false;
    await Future.wait(
        [shared.refresh(), visionProjector.refresh(), speechModel.refresh()]);
  }

  Future<void> remove() async {
    if (_blocked) return;
    _removing = true;
    try {
      await _stopDownload();
      await runtime?.unload();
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
    );
  }

  static Future<bool> visionReady() async =>
      await visionProjector.ready() && await shared.ready();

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

  static Future<String> testSpeech() async {
    final result = await speechModel._transcribeSpeech();
    if (result.isEmpty) throw LocalInferenceError.generationFailed;
    return result;
  }

  static Future<LocalTextGeneration> generateVision({
    required LocalImagePixels image,
    required String prompt,
    String grammar = '',
    int maxTokens = 512,
  }) async {
    if (!await visionReady()) throw LocalInferenceError.modelUnavailable;
    final base = await shared._file;
    final projector = await visionProjector._file;
    if (shared._blocked || visionProjector._blocked) {
      throw LocalInferenceError.modelUnavailable;
    }
    return shared.runtime!.generate(
      model: base.path,
      prompt: prompt,
      grammar: grammar,
      vision: (projector: projector.path, image: image),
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
      unawaited(refresh());
      if (runtime != null) unawaited(visionProjector.refresh());
    }
  }
}
