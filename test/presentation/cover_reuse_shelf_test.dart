import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/book_cover_tilt_widget.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/book_spine_25d_widget.dart';

void main() {
  group('Cover Reuse on Bookshelf Tests', () {
    late Directory tempDir;
    late File dummyCoverFile;
    late File dummySpineFile;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('cover_reuse_test_');
      dummyCoverFile = File('${tempDir.path}/test_cover.jpg');
      dummySpineFile = File('${tempDir.path}/test_spine.jpg');

      // 1x1 transparent/dummy png bytes
      final dummyBytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0A,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);

      await dummyCoverFile.writeAsBytes(dummyBytes);
      await dummySpineFile.writeAsBytes(dummyBytes);
    });

    tearDownAll(() async {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      try {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    testWidgets(
        'BookCoverTiltWidget renders Image.file when localCoverAbsolutePath exists',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookCoverTiltWidget(
              id: 'test-1',
              title: 'Test Dune',
              localCoverAbsolutePath: dummyCoverFile.path,
            ),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      final imgWidget = tester.widget<Image>(find.byType(Image));
      expect(imgWidget.image, isA<FileImage>());
      expect((imgWidget.image as FileImage).file.path,
          equals(dummyCoverFile.path));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'BookCoverTiltWidget resolves absolute path from coverUrl parameter',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookCoverTiltWidget(
              id: 'test-2',
              title: 'Test Neuromancer',
              coverUrl: dummyCoverFile.path,
            ),
          ),
        ),
      );

      expect(find.byType(Image), findsOneWidget);
      final imgWidget = tester.widget<Image>(find.byType(Image));
      expect(imgWidget.image, isA<FileImage>());
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'BookCoverTiltWidget falls back to procedural cover when no cover is found',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BookCoverTiltWidget(
              id: 'test-3',
              title: 'Procedural Title',
              coverUrl: 'non_existent_cover.jpg',
            ),
          ),
        ),
      );

      expect(find.text('Procedural Title'), findsOneWidget);
    });

    testWidgets(
        'BookSpine25DWidget reuses cover art as ambient left-edge background',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookSpine25DWidget(
              id: 'spine-test-1',
              title: 'Dune Ambient',
              coverAbsolutePath: dummyCoverFile.path,
            ),
          ),
        ),
      );

      // Should render the Image.file for the ambient cover background
      expect(find.byType(Image), findsOneWidget);
      final imgWidget = tester.widget<Image>(find.byType(Image));
      expect(imgWidget.alignment, equals(Alignment.centerLeft));
      expect(find.text('Dune Ambient'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
        'BookSpine25DWidget prioritizes customSpineAbsolutePath over cover art',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BookSpine25DWidget(
              id: 'spine-test-2',
              title: 'Prioritized Spine',
              customSpineAbsolutePath: dummySpineFile.path,
              coverAbsolutePath: dummyCoverFile.path,
            ),
          ),
        ),
      );

      // Exactly one Image widget rendering the custom spine file
      expect(find.byType(Image), findsOneWidget);
      final imgWidget = tester.widget<Image>(find.byType(Image));
      expect((imgWidget.image as FileImage).file.path,
          equals(dummySpineFile.path));
      await tester.pumpWidget(const SizedBox());
    });
  });
}
