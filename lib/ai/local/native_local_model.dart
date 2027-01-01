import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import '../../services/system/logger_service.dart';

enum LocalInferenceError {
  cancelled,
  modelUnavailable,
  contextTooLong,
  generationFailed,
  timedOut,
  invalidImage,
  invalidAudio,
}

typedef _GenerateNative = Int32 Function(
  Pointer<Void>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Int32,
  Int32,
  Int32,
  Int32,
  Pointer<Pointer<Utf8>>,
);
typedef _GenerateDart = int Function(
  Pointer<Void>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
  int,
  int,
  int,
  Pointer<Pointer<Utf8>>,
);

typedef _GenerateVisionNative = Int32 Function(
  Pointer<Void> job,
  Pointer<Utf8> model,
  Pointer<Utf8> projector,
  Pointer<Uint8> rgba,
  Int32 width,
  Int32 height,
  Pointer<Utf8> prompt,
  Pointer<Utf8> grammar,
  Int32 context,
  Int32 maxTokens,
  Int32 threads,
  Int32 timeoutMs,
  Pointer<Pointer<Utf8>> output,
);
typedef _GenerateVisionDart = int Function(
  Pointer<Void> job,
  Pointer<Utf8> model,
  Pointer<Utf8> projector,
  Pointer<Uint8> rgba,
  int width,
  int height,
  Pointer<Utf8> prompt,
  Pointer<Utf8> grammar,
  int context,
  int maxTokens,
  int threads,
  int timeoutMs,
  Pointer<Pointer<Utf8>> output,
);

typedef LocalImagePixels = ({Uint8List rgba, int width, int height});
typedef _VisionInput = ({String projector, LocalImagePixels image});

typedef _NativeRequest = ({
  String library,
  int job,
  String model,
  String prompt,
  String grammar,
  int context,
  int maxTokens,
  int threads,
  int timeoutMs,
  _VisionInput? vision,
});

Future<({int status, String? text})> _runNative(_NativeRequest request) {
  return Isolate.run(() {
    final library = DynamicLibrary.open(request.library);
    final generate = library.lookupFunction<_GenerateNative, _GenerateDart>(
      'bc_llm_generate',
    );
    final release = library.lookupFunction<Void Function(Pointer<Utf8>),
        void Function(Pointer<Utf8>)>('bc_llm_output_free');
    final model = request.model.toNativeUtf8();
    final prompt = request.prompt.toNativeUtf8();
    final grammar = request.grammar.toNativeUtf8();
    final output = calloc<Pointer<Utf8>>();
    try {
      final vision = request.vision;
      final status = vision == null
          ? generate(
              Pointer<Void>.fromAddress(request.job),
              model,
              prompt,
              grammar,
              request.context,
              request.maxTokens,
              request.threads,
              request.timeoutMs,
              output,
            )
          : _runVision(
              library, request, vision, model, prompt, grammar, output);
      final text = output.value == nullptr ? null : output.value.toDartString();
      return (status: status, text: text);
    } finally {
      release(output.value);
      calloc.free(output);
      malloc.free(model);
      malloc.free(prompt);
      malloc.free(grammar);
    }
  });
}

int _runVision(
    DynamicLibrary library,
    _NativeRequest request,
    _VisionInput vision,
    Pointer<Utf8> model,
    Pointer<Utf8> prompt,
    Pointer<Utf8> grammar,
    Pointer<Pointer<Utf8>> output) {
  final generate =
      library.lookupFunction<_GenerateVisionNative, _GenerateVisionDart>(
          'bc_llm_generate_vision');
  final image = vision.image;
  final projector = vision.projector.toNativeUtf8();
  final bytes = malloc<Uint8>(image.rgba.length);
  try {
    bytes.asTypedList(image.rgba.length).setAll(0, image.rgba);
    return generate(
      Pointer<Void>.fromAddress(request.job),
      model,
      projector,
      bytes,
      image.width,
      image.height,
      prompt,
      grammar,
      request.context,
      request.maxTokens,
      request.threads,
      request.timeoutMs,
      output,
    );
  } finally {
    malloc.free(bytes);
    malloc.free(projector);
  }
}

Future<void> _unloadNative(String path) => Isolate.run(() {
      DynamicLibrary.open(path)
          .lookupFunction<Void Function(), void Function()>('bc_llm_unload')();
    });

class LocalTextGeneration {
  const LocalTextGeneration(this.result, this.cancel);

  final Future<String> result;
  final void Function() cancel;
}

/// The pinned native runtime owns the weights. Generation and release are
/// serialized across isolates by the native bridge.
class NativeLocalModel {
  NativeLocalModel(this.libraryPath)
      : _library = DynamicLibrary.open(libraryPath);

  static NativeLocalModel? openMobile() {
    final String library;
    if (Platform.isAndroid) {
      if (!_androidSupportsArm82DotProd()) return null;
      library = 'libbeecount_llama.so';
    } else if (Platform.isIOS) {
      library = p.join(
        p.dirname(Platform.resolvedExecutable),
        'Frameworks',
        'BeeCountLlama.framework',
        'BeeCountLlama',
      );
    } else {
      return null;
    }
    try {
      final runtime = NativeLocalModel(library);
      runtime._library.lookup<NativeFunction<Void Function()>>(
        'bc_llm_unload',
      );
      return runtime;
    } on ArgumentError {
      return null;
    }
  }

  static bool _androidSupportsArm82DotProd() {
    try {
      final cpuinfo = File('/proc/cpuinfo').readAsStringSync();
      final match =
          RegExp(r'^Features\s*:\s*(.+)$', multiLine: true).firstMatch(cpuinfo);
      if (match == null) return true;
      final features = match.group(1)!.split(RegExp(r'\s+')).toSet();
      return features.contains('asimddp') &&
          (features.contains('asimdhp') || features.contains('fphp'));
    } on FileSystemException {
      return true;
    }
  }

  final String libraryPath;
  final DynamicLibrary _library;
  final _active = <LocalTextGeneration, ({String model, String? projector})>{};
  Timer? _idleTimer;
  Future<void>? _unloading;

  bool get supportsVision => _library.providesSymbol('bc_llm_generate_vision');

  LocalTextGeneration generate({
    required String model,
    required String prompt,
    String grammar = '',
    int context = 4096,
    int maxTokens = 384,
    Duration timeout = const Duration(seconds: 40),
    ({String projector, LocalImagePixels image})? vision,
  }) {
    if (vision != null) {
      if (!supportsVision) throw LocalInferenceError.modelUnavailable;
      final image = vision.image;
      if (image.width < 1 ||
          image.height < 1 ||
          image.width > 1920 ||
          image.height > 1920 ||
          image.rgba.length != image.width * image.height * 4) {
        throw LocalInferenceError.invalidImage;
      }
    }
    final create = _library.lookupFunction<Pointer<Void> Function(),
        Pointer<Void> Function()>('bc_llm_job_create');
    final cancel = _library.lookupFunction<Void Function(Pointer<Void>),
        void Function(Pointer<Void>)>('bc_llm_job_cancel');
    final free = _library.lookupFunction<Void Function(Pointer<Void>),
        void Function(Pointer<Void>)>('bc_llm_job_free');
    final job = create();
    if (job == nullptr) throw LocalInferenceError.generationFailed;
    final request = (
      library: libraryPath,
      job: job.address,
      model: model,
      prompt: prompt,
      grammar: grammar,
      context: context,
      maxTokens: maxTokens,
      threads: Platform.numberOfProcessors.clamp(1, 4).toInt(),
      timeoutMs: timeout.inMilliseconds,
      vision: vision,
    );

    _idleTimer?.cancel();
    var finished = false;
    late final LocalTextGeneration generation;
    Future<String> run() async {
      try {
        await _unloading;
        final result = await _runNative(request);
        if (result.status == 0 && result.text != null) return result.text!;
        logger.warning('OnDeviceAI', '原生推理返回非零状态', {
          'status': result.status,
          'hasText': result.text != null,
          'promptChars': request.prompt.length,
          'context': request.context,
          'maxTokens': request.maxTokens,
          'timeoutMs': request.timeoutMs,
          'vision': request.vision != null,
        });
        throw switch (result.status) {
          1 => LocalInferenceError.cancelled,
          2 => LocalInferenceError.modelUnavailable,
          3 => LocalInferenceError.contextTooLong,
          5 => LocalInferenceError.timedOut,
          6 => LocalInferenceError.invalidImage,
          _ => LocalInferenceError.generationFailed,
        };
      } finally {
        finished = true;
        free(job);
        _active.remove(generation);
        if (_active.isEmpty) {
          _idleTimer = Timer(const Duration(seconds: 45), () {
            unawaited(unload());
          });
        }
      }
    }

    generation = LocalTextGeneration(run(), () {
      if (!finished) cancel(job);
    });
    _active[generation] = (model: model, projector: vision?.projector);
    return generation;
  }

  /// 单独移除权重时只取消使用该文件的请求，让其他模型的推理正常结束。
  Future<void> unload({String? removingFile}) {
    for (final entry in _active.entries) {
      if (removingFile == null ||
          entry.value.model == removingFile ||
          entry.value.projector == removingFile) {
        entry.key.cancel();
      }
    }
    if (_unloading != null) return _unloading!;
    _idleTimer?.cancel();
    final active = _active.keys.toList(growable: false);
    final result = _unload(active).whenComplete(() => _unloading = null);
    _unloading = result;
    return result;
  }

  Future<void> _unload(List<LocalTextGeneration> active) async {
    await Future.wait(active.map((request) async {
      try {
        await request.result;
      } catch (_) {
        // The caller receives its original inference or cancellation error.
      }
    }));
    _idleTimer?.cancel();
    await _unloadNative(libraryPath);
  }
}
