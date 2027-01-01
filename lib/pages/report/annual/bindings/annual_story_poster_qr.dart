import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Public official landing URL encoded on the 3D annual star map share poster.
const annualStoryPosterQrUrl = 'https://count.beejz.com';

/// Stamps a centered, scannable champagne-gold micro-QR cleanly below the
/// 1440×1920 offline 3D annual star map along its center symmetry axis while
/// keeping every original pixel untouched and seamlessly extending the cosmic
/// night sky at the bottom.
Future<Uint8List> stampAnnualStoryPosterQr(
  Uint8List pngBytes, {
  String data = annualStoryPosterQrUrl,
}) async {
  ui.Codec? codec;
  ui.Image? source;
  ui.Image? output;
  try {
    codec = await ui.instantiateImageCodec(pngBytes);
    final frame = await codec.getNextFrame();
    source = frame.image;
    final width = source.width;
    final height = source.height;

    final qrCode = QrCode.fromData(
      data: data,
      errorCorrectLevel: QrErrorCorrectLevel.M,
    );
    final qrImage = QrImage(qrCode);
    final moduleCount = qrImage.moduleCount;
    const quietModules = 2;
    final totalModules = moduleCount + quietModules * 2;

    // For the standard 1440×1920 star map, snap to an exact integer pixel pitch
    // (5 px/module => 145×145 px for a 25-module v2 code) and extend the dark
    // cosmic footer by 144 px so the centered micro-QR sits symmetrically below
    // the caption without shifting or clipping any original artwork.
    final scaleX = width / 1440.0;
    final scaleY = height / 1920.0;
    final targetBox = (145.0 * scaleX).round();
    final cell = (targetBox / totalModules).floor().clamp(2, 16);
    final boxSize = cell * totalModules;
    final extraBottom = (144.0 * scaleY).round();
    final outHeight = height + extraBottom;

    final left = ((width - boxSize) / 2).round().clamp(0, width - boxSize);
    final top = (height - (62.0 * scaleY).round())
        .clamp(0, outHeight - boxSize);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(
      recorder,
      Rect.fromLTWH(0, 0, width.toDouble(), outHeight.toDouble()),
    );

    const nightSky = Color(0xff020711);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), outHeight.toDouble()),
      Paint()..color = nightSky,
    );

    canvas.drawImage(source, Offset.zero, Paint());

    // Smoothly feather the original bottom edge into the extended night sky so
    // there is zero visible seam between y = height and the centered QR band.
    final featherStart = (height - (96.0 * scaleY)).clamp(0.0, height.toDouble());
    final featherRect = Rect.fromLTWH(
      0,
      featherStart,
      width.toDouble(),
      height.toDouble() - featherStart,
    );
    canvas.drawRect(
      featherRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, featherStart),
          Offset(0, height.toDouble()),
          const [Color(0x00020711), nightSky],
        ),
    );

    final modulePaint = Paint()
      ..color = const Color(0xD1E8CE9B)
      ..isAntiAlias = false;

    for (var row = 0; row < moduleCount; row++) {
      for (var col = 0; col < moduleCount; col++) {
        if (!qrImage.isDark(row, col)) continue;
        final rx = (left + (col + quietModules) * cell).toDouble();
        final ry = (top + (row + quietModules) * cell).toDouble();
        canvas.drawRect(
          Rect.fromLTWH(rx, ry, cell.toDouble(), cell.toDouble()),
          modulePaint,
        );
      }
    }

    final picture = recorder.endRecording();
    try {
      output = await picture.toImage(width, outHeight);
    } finally {
      picture.dispose();
    }
    final byteData = await output.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List() ?? pngBytes;
  } catch (_) {
    return pngBytes;
  } finally {
    output?.dispose();
    source?.dispose();
    codec?.dispose();
  }
}
