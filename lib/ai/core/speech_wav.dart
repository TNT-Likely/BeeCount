import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const speechPcmBytesPerSecond = 16000 * 2;

/// 与录音器一致的单声道 16 kHz、16 位 PCM。默认填充静音，首个采样从第 44 字节开始。
Uint8List createSpeechWav(int count) {
  final result = Uint8List(44 + count);
  final wav = ByteData.sublistView(result);
  result.setRange(0, 4, 'RIFF'.codeUnits);
  result.setRange(8, 16, 'WAVEfmt '.codeUnits);
  result.setRange(36, 40, 'data'.codeUnits);
  wav
    ..setUint32(4, 36 + count, Endian.little)
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, 16000, Endian.little)
    ..setUint32(28, speechPcmBytesPerSecond, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little)
    ..setUint32(40, count, Endian.little);
  return result;
}

/// Snapshot the latest eight seconds without seeking or writing on the
/// recorder's handle. The app records mono 16 kHz 16-bit little-endian PCM.
Future<Uint8List?> readPreviewWav(File source) async {
  final file = await source.open();
  try {
    final length = await file.length();
    if (length < 44 + speechPcmBytesPerSecond) return null;
    final header = await file.read(44);
    if (header.length != 44) return null;
    int? offset;
    if (header.every((byte) => byte == 0)) {
      // record_android reserves 44 zero bytes until WaveContainer.stop().
      offset = 44;
    } else {
      // AVAudioRecorder may put padding or other RIFF chunks before "data".
      // The RIFF/data sizes are provisional until the recorder is closed.
      if (String.fromCharCodes(header, 0, 4) != 'RIFF' ||
          String.fromCharCodes(header, 8, 12) != 'WAVE') {
        return null;
      }
      var pcm = false;
      var pos = 12;
      while (pos + 8 <= length && pos < 65536) {
        await file.setPosition(pos);
        final chunk = await file.read(8);
        if (chunk.length != 8) return null;
        final data = ByteData.sublistView(chunk);
        final size = data.getUint32(4, Endian.little);
        final id = String.fromCharCodes(chunk.take(4));
        if (id == 'fmt ') {
          if (size < 16) return null;
          final bytes = await file.read(16);
          if (bytes.length != 16) return null;
          final fmt = ByteData.sublistView(bytes);
          pcm = fmt.getUint16(0, Endian.little) == 1 &&
              fmt.getUint16(2, Endian.little) == 1 &&
              fmt.getUint32(4, Endian.little) == 16000 &&
              fmt.getUint16(12, Endian.little) == 2 &&
              fmt.getUint16(14, Endian.little) == 16;
        } else if (id == 'data') {
          if (!pcm) return null;
          offset = pos + 8;
          break;
        }
        pos += 8 + size + (size.isOdd ? 1 : 0);
      }
    }
    if (offset == null || length - offset < speechPcmBytesPerSecond) {
      return null;
    }
    final end = length - (length - offset) % 2;
    final count = math.min(end - offset, 8 * speechPcmBytesPerSecond);
    final result = createSpeechWav(count);
    await file.setPosition(end - count);
    if (await file.readInto(result, 44) != count) return null;
    return result;
  } finally {
    await file.close();
  }
}
