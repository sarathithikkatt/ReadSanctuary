// Example Flutter Headless End-to-End Screenshot Test Harness
// Location: test/presentation/example_e2e_screenshots_test.dart

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Load test fonts to prevent empty glyph rectangles ("tofu") in screenshots
Future<void> _loadTestFonts() async {
  try {
    final flutterPath =
        Platform.environment['FLUTTER_ROOT'] ?? r'D:\Dev\Flutter\flutter';
    final fontDir = '$flutterPath\\bin\\cache\\artifacts\\material_fonts';

    final fontLoader = FontLoader('Roboto');
    for (final weight in ['regular', 'bold', 'medium']) {
      final file = File('$fontDir\\roboto-$weight.ttf');
      if (file.existsSync()) {
        fontLoader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
    }
    await fontLoader.load();

    final iconsFile = File('$fontDir\\materialicons-regular.otf');
    if (iconsFile.existsSync()) {
      final iconLoader = FontLoader('MaterialIcons');
      iconLoader.addFont(iconsFile.readAsBytes().then((b) => ByteData.sublistView(b)));
      await iconLoader.load();
    }
  } catch (e) {
    debugPrint('Font load error: $e');
  }
}

/// Capture and save high-resolution screenshot to both workspace and artifact folders
Future<void> saveScreenshot(
  WidgetTester tester,
  GlobalKey repaintKey,
  String relativePath, {
  double pixelRatio = 2.0,
  String? artifactDirPath,
}) async {
  await tester.runAsync(() async {
    final boundary = repaintKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;
    final bytes = byteData.buffer.asUint8List();

    // 1. Save to project workspace
    final file = File(p.join('screenshots', relativePath));
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    try {
      await file.writeAsBytes(bytes);
    } catch (_) {
      if (file.existsSync()) file.deleteSync();
      await file.writeAsBytes(bytes);
    }

    // 2. Save to session artifact directory if provided
    if (artifactDirPath != null && artifactDirPath.isNotEmpty) {
      try {
        final artFile = File(p.join(artifactDirPath, 'screenshots', relativePath));
        if (!artFile.parent.existsSync()) {
          artFile.parent.createSync(recursive: true);
        }
        await artFile.writeAsBytes(bytes);
      } catch (_) {}
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _loadTestFonts();
  });

  testWidgets('E2E Screenshot Capture across all screens',
      (WidgetTester tester) async {
    // 1. Establish mobile viewport (e.g., iPhone 15 Pro / 430 x 932)
    await tester.binding.setSurfaceSize(const Size(430, 932));
    final appKey = GlobalKey();

    // 2. Mount root widget with RepaintBoundary
    await tester.pumpWidget(
      RepaintBoundary(
        key: appKey,
        child: const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Center(child: Text('Home Screen')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 3. Capture Screen 1: Empty State
    await saveScreenshot(tester, appKey, '01_home/01_empty.png');

    // 4. Interact and capture additional states...
  });
}
