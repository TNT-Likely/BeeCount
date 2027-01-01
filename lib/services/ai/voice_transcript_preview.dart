import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/core/speech_wav.dart';
import '../../ai/providers/ai_provider_config.dart';
import '../../ai/providers/ai_provider_factory.dart';

final voicePreviewTranscriberProvider =
    Provider((ref) => transcribeVoicePreview);

typedef VoicePreviewTranscriber = Future<String?> Function(
  File source,
  AIServiceProviderConfig provider,
  CancelToken cancelToken,
);

/// A disposable preview for one recording. Only the full recording goes to
/// the task queue. Neither a slow recognizer nor cleanup may delay that handoff.
class VoiceTranscriptPreview {
  VoiceTranscriptPreview({
    required this.source,
    required this.provider,
    required this.onText,
    required this.transcribe,
  });

  final File source;
  final AIServiceProviderConfig provider;
  final ValueChanged<String> onText;
  final VoicePreviewTranscriber transcribe;

  int _spokenSeconds = 0;
  CancelToken? _request;
  bool _stopped = false;

  /// Called by the recorder's existing one-second clock after speech begins.
  void tick() {
    if (_stopped || provider.isOnDevice) return;
    final seconds = ++_spokenSeconds;
    if (seconds > 60 || seconds % 5 != 3 || _request != null) return;
    final token = _request = CancelToken();
    unawaited(_preview(token));
  }

  void stop() {
    _stopped = true;
    if (_request?.isCancelled == false) _request!.cancel();
  }

  Future<void> _preview(CancelToken token) async {
    final timeout = Timer(const Duration(seconds: 4), () {
      if (!token.isCancelled) token.cancel();
    });
    try {
      final text = (await transcribe(source, provider, token))?.trim();
      if (!token.isCancelled && text != null && text.isNotEmpty) onText(text);
    } catch (_) {
      // A partial file, denied consent or transient error is not a recording error.
    } finally {
      timeout.cancel();
      _request = null;
    }
  }
}

/// Reuse the normal consent check and protocol. The live recorder owns [source].
Future<String?> transcribeVoicePreview(
    File source, AIServiceProviderConfig provider, CancelToken token) async {
  if (provider.isOnDevice || token.isCancelled) return null;
  final wav = await readPreviewWav(source);
  if (wav == null || token.isCancelled) return null;
  final scratch = await source.parent.createTemp('voice_preview_');
  try {
    final clip = await File('${scratch.path}/preview.wav').writeAsBytes(wav);
    if (token.isCancelled) return null;
    final result = await AIProviderFactory.recognizeSpeech(
      clip,
      configOverride: provider,
      cancelToken: token,
    );
    return result.text;
  } finally {
    await scratch.delete(recursive: true);
  }
}
