import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Captures a [MonthlyWrapUpCard] via [RepaintBoundary] at `3.0x` pixel ratio
/// and exports/shares it as a crisp PNG image.
abstract final class WrapUpExporter {
  static const double defaultPixelRatio = 3.0;

  /// Captures PNG bytes from [repaintBoundaryKey] at [pixelRatio].
  static Future<Uint8List?> capturePngBytes({
    required GlobalKey repaintBoundaryKey,
    double pixelRatio = defaultPixelRatio,
  }) async {
    final boundary = repaintBoundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  /// Captures and shares the wrap-up card PNG via OS share sheet.
  static Future<bool> exportAndShare({
    required GlobalKey repaintBoundaryKey,
    String periodLabel = 'Reading Wrap-Up',
    double pixelRatio = defaultPixelRatio,
  }) async {
    final pngBytes = await capturePngBytes(
      repaintBoundaryKey: repaintBoundaryKey,
      pixelRatio: pixelRatio,
    );
    if (pngBytes == null) return false;

    final tempDir = await getTemporaryDirectory();
    final file = File(p.join(
      tempDir.path,
      'readsanctuary_wrapup_${DateTime.now().millisecondsSinceEpoch}.png',
    ));
    await file.writeAsBytes(pngBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: 'My $periodLabel on ReadSanctuary 📚✨',
      ),
    );
    return true;
  }
}
