import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import '../../services/system/logger_service.dart';
import 'native_local_model.dart' show LocalInferenceError;

typedef _TranscribeNative = Int32 Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Int32,
  Pointer<Pointer<Utf8>>,
);
typedef _TranscribeDart = int Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
  Pointer<Pointer<Utf8>>,
);
typedef _SpeechRequest = ({
  String library,
  String model,
  String tokens,
  String audio,
  int threads,
});

String _recognize(_SpeechRequest request) {
  final library = DynamicLibrary.open(request.library);
  final recognize = library.lookupFunction<_TranscribeNative, _TranscribeDart>(
    'bc_asr_transcribe',
  );
  final release = library.lookupFunction<Void Function(Pointer<Utf8>),
      void Function(Pointer<Utf8>)>('bc_asr_output_free');
  return using((arena) {
    final output = arena<Pointer<Utf8>>();
    try {
      final status = recognize(
        request.model.toNativeUtf8(allocator: arena),
        request.tokens.toNativeUtf8(allocator: arena),
        request.audio.toNativeUtf8(allocator: arena),
        request.threads,
        output,
      );
      if (status == 0 && output.value != nullptr) {
        return output.value.toDartString().trim();
      }
      throw switch (status) {
        2 => LocalInferenceError.modelUnavailable,
        6 => LocalInferenceError.invalidAudio,
        _ => LocalInferenceError.generationFailed,
      };
    } finally {
      release(output.value);
    }
  });
}

/// One bounded WAV recognition at a time. The worker releases the model
/// after each clip so text and vision can reclaim its working memory.
final class NativeLocalSpeech {
  NativeLocalSpeech(this.libraryPath);

  static NativeLocalSpeech? openMobile() {
    final library = Platform.isIOS
        ? p.join(p.dirname(Platform.resolvedExecutable), 'Frameworks',
            'BeeCountSpeech.framework', 'BeeCountSpeech')
        : Platform.isAndroid
            ? 'libbeecount_speech.so'
            : null;
    if (library == null) return null;
    try {
      if (DynamicLibrary.open(library).providesSymbol('bc_asr_transcribe')) {
        return NativeLocalSpeech(library);
      }
    } on ArgumentError {
      // The bridge is optional in regular App builds.
    }
    return null;
  }

  final String libraryPath;
  Future<String>? _pending;

  Future<String> transcribe({
    required File audio,
    required File model,
    required File tokens,
  }) async {
    if (_pending != null) throw LocalInferenceError.generationFailed;
    final request = (
      library: libraryPath,
      model: model.path,
      tokens: tokens.path,
      audio: audio.path,
      threads: Platform.numberOfProcessors.clamp(1, 4).toInt(),
    );
    final clock = Stopwatch()..start();
    logger.info('OnDeviceAI', '开始本机语音转写', {
      'model': p.basename(model.path),
    });
    final task = Isolate.run(() => _recognize(request))
        .whenComplete(() => _pending = null);
    _pending = task;
    try {
      final text = await task.timeout(const Duration(seconds: 35),
          onTimeout: () => throw LocalInferenceError.timedOut);
      logger.info('OnDeviceAI', '本机语音转写完成', {
        'elapsedMs': clock.elapsedMilliseconds,
        'hasText': text.isNotEmpty,
      });
      return text;
    } on LocalInferenceError catch (error) {
      logger.warning('OnDeviceAI', '本机语音转写失败', {
        'reason': error.name,
        'elapsedMs': clock.elapsedMilliseconds,
      });
      rethrow;
    }
  }

  Future<void> waitForIdle() async {
    try {
      await _pending;
    } catch (_) {
      // The caller already receives the original recognition error.
    }
  }
}
