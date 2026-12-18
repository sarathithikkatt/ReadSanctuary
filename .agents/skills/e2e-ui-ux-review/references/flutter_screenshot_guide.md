# Flutter Headless E2E Screenshot Harness Guide

This guide details how to construct and execute a fast, deterministic, headless Flutter screenshot capture suite without needing an Android/iOS emulator or physical device.

---

## 1. Why Headless Widget Test Harness?

Traditional device-based integration tests (via `integration_test` on emulators) suffer from:
- Slow boot and launch times (minutes per run)
- Flaky ADB/system UI timeouts
- Non-deterministic animations and clock drift
- Difficult CI/CD headless execution

A **Headless Widget E2E Harness** (`testWidgets` with `setSurfaceSize`, `RepaintBoundary`, and in-memory databases):
- Runs in seconds (10x-50x faster)
- Full control over screen dimensions and pixel density (`pixelRatio`)
- Perfect determinism with fake clocks (`pump`, `pumpAndSettle`)
- Runs identically on Windows, macOS, Linux, and CI

---

## 2. Core Architecture of a Flutter Screenshot Suite

### A. RepaintBoundary and GlobalKey
Wrap the entire test application widget tree in a `RepaintBoundary` linked to a `GlobalKey`:

```dart
final appKey = GlobalKey();

await tester.pumpWidget(
  RepaintBoundary(
    key: appKey,
    child: ProviderScope(
      overrides: [ ... ],
      child: const MyApp(),
    ),
  ),
);
```

### B. High-Fidelity Screenshot Capture Function
Extract pixel data from the render boundary using `toImage` and save to PNG:

```dart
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
    
    // Render boundary to image
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return;
    final bytes = byteData.buffer.asUint8List();

    // 1. Save to project workspace screenshots directory
    final projectFile = File(p.join('screenshots', relativePath));
    if (!projectFile.parent.existsSync()) {
      projectFile.parent.createSync(recursive: true);
    }
    // Handle Windows file lock (errno 1224) if re-writing
    try {
      await projectFile.writeAsBytes(bytes);
    } catch (_) {
      if (projectFile.existsSync()) projectFile.deleteSync();
      await projectFile.writeAsBytes(bytes);
    }

    // 2. Also save to session artifact directory if provided
    if (artifactDirPath != null && artifactDirPath.isNotEmpty) {
      final artFile = File(p.join(artifactDirPath, 'screenshots', relativePath));
      if (!artFile.parent.existsSync()) {
        artFile.parent.createSync(recursive: true);
      }
      try {
        await artFile.writeAsBytes(bytes);
      } catch (_) {}
    }
  });
}
```

---

## 3. Font and Icon Loading in Widget Tests

By default, Flutter widget tests use the `Ahem` font, which renders all text as solid black rectangles ("tofu"). To capture real screenshots, you must load device fonts in `setUpAll`:

```dart
Future<void> loadTestFonts() async {
  try {
    // Flutter SDK cached Material fonts
    final flutterPath = Platform.environment['FLUTTER_ROOT'] ?? r'D:\Dev\Flutter\flutter';
    final fontDir = '$flutterPath\\bin\\cache\\artifacts\\material_fonts';

    // 1. Load Roboto
    final fontLoader = FontLoader('Roboto');
    for (final weight in ['regular', 'bold', 'medium']) {
      final file = File('$fontDir\\roboto-$weight.ttf');
      if (file.existsSync()) {
        fontLoader.addFont(file.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
    }
    await fontLoader.load();

    // 2. Load MaterialIcons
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
```

---

## 4. Realistic Surface Dimensions

Set explicit physical or logical viewport sizes that match targeted production devices:

```dart
// iPhone 15 Pro / 16 Pro (Logical: 430 x 932, Aspect: 19.5:9)
await tester.binding.setSurfaceSize(const Size(430, 932));

// Pixel 8 / Samsung Galaxy S24 (Logical: 412 x 915)
// await tester.binding.setSurfaceSize(const Size(412, 915));

// iPad / Tablet (Logical: 820 x 1180)
// await tester.binding.setSurfaceSize(const Size(820, 1180));
```

---

## 5. Mocking Native and Hardware Services

Provide lightweight fakes/mocks for hardware services to prevent crashes during automated runs:
- **Camera / Barcode Scanner**: Subclass `MobileScannerPlatform` to return a `ColoredBox(color: Colors.black)` or a mock preview widget.
- **File System / Storage**: Use a temporary directory via `Directory.systemTemp.createTemp('e2e_test_')`.
- **Database**: Use in-memory SQLite (e.g., `AppDatabase(NativeDatabase.memory())`) to seed state cleanly per test run.
- **HTTP / Remote APIs**: Subclass services with `Fake` classes returning canned, rich JSON models.
