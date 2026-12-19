import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/book_cover_tilt_widget.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/book_spine_25d_widget.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/shelf_prop_widget.dart';
import 'package:readsanctuary/presentation/screens/bookshelf/widgets/wooden_shelf_row.dart';
import 'package:readsanctuary/presentation/widgets/home_widget/shelf_home_widget_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const artifactDirPath =
      r'C:\Users\sarat\.gemini\antigravity\brain\8a367cb1-2279-41a1-83a5-af2fdcc830cf';

  Future<void> saveScreenshot(
    WidgetTester tester,
    GlobalKey repaintKey,
    String filename, {
    double pixelRatio = 2.0,
  }) async {
    await tester.runAsync(() async {
      final boundary = repaintKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: pixelRatio);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();

      // Save to workspace directory
      try {
        final file = File(p.join('screenshots', 'widget_test', filename));
        if (!file.parent.existsSync()) {
          file.parent.createSync(recursive: true);
        }
        await file.writeAsBytes(bytes);
      } catch (_) {
        try {
          final file = File(p.join('screenshots', 'widget_test', filename));
          if (file.existsSync()) file.deleteSync();
          await file.writeAsBytes(bytes);
        } catch (_) {}
      }

      // Save to artifact directory
      try {
        final artFile = File(
            p.join(artifactDirPath, 'screenshots', 'widget_test', filename));
        if (!artFile.parent.existsSync()) {
          artFile.parent.createSync(recursive: true);
        }
        await artFile.writeAsBytes(bytes);
      } catch (_) {}
    });
  }

  group('Widget Screenshot and Visual Integrity Tests', () {
    late Directory tempDir;
    late File dummyCoverFile;
    late File dummySpineFile;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('widget_visual_test_');
      dummyCoverFile = File(p.join(tempDir.path, 'test_cover.jpg'));
      dummySpineFile = File(p.join(tempDir.path, 'test_spine.jpg'));

      final dummyPngBytes = Uint8List.fromList([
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

      await dummyCoverFile.writeAsBytes(dummyPngBytes);
      await dummySpineFile.writeAsBytes(dummyPngBytes);
    });

    tearDownAll(() async {
      try {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    testWidgets(
        'Captures ShelfHomeWidgetView with books and props across multiple themes',
        (tester) async {
      dynamic captureErr;
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repaintKey = GlobalKey();
      final now = DateTime.now().millisecondsSinceEpoch;

      final bookHailMary = Book(
        id: 'book-hail-mary',
        title: 'Project Hail Mary',
        authors: '["Andy Weir"]',
        pageCount: 496,
        format: 'hardcover',
        status: 'reading',
        spineColorHex: 0xFF2C3E50,
        spineTextHex: 0xFFFFFFFF,
        lastReadPage: 142,
        createdAt: now,
        updatedAt: now,
      );

      final bookDune = Book(
        id: 'book-dune',
        title: 'Dune',
        authors: '["Frank Herbert"]',
        pageCount: 688,
        format: 'paperback',
        status: 'reading',
        spineColorHex: 0xFFD35400,
        spineTextHex: 0xFFFFFFFF,
        coverPath: dummyCoverFile.path,
        lastReadPage: 320,
        createdAt: now,
        updatedAt: now,
      );

      final bookNeuromancer = Book(
        id: 'book-neuromancer',
        title: 'Neuromancer',
        authors: '["William Gibson"]',
        pageCount: 271,
        format: 'ebook',
        status: 'reading',
        spineColorHex: 0xFF1565C0,
        spineTextHex: 0xFFFFFFFF,
        customSpinePath: dummySpineFile.path,
        lastReadPage: 80,
        createdAt: now,
        updatedAt: now,
      );

      final bookHobbit = Book(
        id: 'book-hobbit',
        title: 'The Hobbit',
        authors: '["J.R.R. Tolkien"]',
        pageCount: 310,
        format: 'paperback',
        status: 'completed',
        spineColorHex: 0xFF2E7D32,
        spineTextHex: 0xFFFFFFFF,
        lastReadPage: 310,
        createdAt: now,
        updatedAt: now,
      );

      final items = [
        ShelfItemWithBook(
          item: const ShelfItem(
            id: 'item-1',
            shelfId: 'shelf-main',
            itemType: 'book',
            bookId: 'book-hail-mary',
            displayMode: 'spine',
            positionIndex: 0,
          ),
          book: bookHailMary,
        ),
        const ShelfItemWithBook(
          item: ShelfItem(
            id: 'item-2',
            shelfId: 'shelf-main',
            itemType: 'prop',
            propAssetId: 'plant_monstera',
            displayMode: 'spine',
            positionIndex: 1,
          ),
        ),
        ShelfItemWithBook(
          item: const ShelfItem(
            id: 'item-3',
            shelfId: 'shelf-main',
            itemType: 'book',
            bookId: 'book-dune',
            displayMode: 'cover_out',
            positionIndex: 2,
          ),
          book: bookDune,
        ),
        const ShelfItemWithBook(
          item: ShelfItem(
            id: 'item-4',
            shelfId: 'shelf-main',
            itemType: 'prop',
            propAssetId: 'candle_amber',
            displayMode: 'spine',
            positionIndex: 3,
          ),
        ),
        const ShelfItemWithBook(
          item: ShelfItem(
            id: 'item-5',
            shelfId: 'shelf-main',
            itemType: 'prop',
            propAssetId: 'reading_glasses',
            displayMode: 'spine',
            positionIndex: 4,
          ),
        ),
        ShelfItemWithBook(
          item: const ShelfItem(
            id: 'item-6',
            shelfId: 'shelf-main',
            itemType: 'book',
            bookId: 'book-neuromancer',
            displayMode: 'spine',
            positionIndex: 5,
          ),
          book: bookNeuromancer,
        ),
        const ShelfItemWithBook(
          item: ShelfItem(
            id: 'item-7',
            shelfId: 'shelf-main',
            itemType: 'gap',
            displayMode: 'spine',
            positionIndex: 6,
          ),
        ),
        const ShelfItemWithBook(
          item: ShelfItem(
            id: 'item-8',
            shelfId: 'shelf-main',
            itemType: 'prop',
            propAssetId: 'cup_coffee',
            displayMode: 'spine',
            positionIndex: 7,
          ),
        ),
        ShelfItemWithBook(
          item: const ShelfItem(
            id: 'item-9',
            shelfId: 'shelf-main',
            itemType: 'book',
            bookId: 'book-hobbit',
            displayMode: 'stacked',
            positionIndex: 8,
          ),
          book: bookHobbit,
        ),
      ];

      // 1. Screenshot of ShelfHomeWidgetView - Warm Cream & Oak
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF1E1E1E),
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: ShelfHomeWidgetView(
                  shelfName: 'Currently Reading',
                  woodThemeId: 'oak',
                  wallThemeId: 'warm_cream',
                  items: items,
                  width: 400.0,
                  height: 200.0,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        final element = tester.element(find.byType(Scaffold));
        await precacheImage(
            const AssetImage('assets/images/props/plant_monstera.png'),
            element);
        await precacheImage(
            const AssetImage('assets/images/props/candle_amber.png'), element);
        await precacheImage(
            const AssetImage('assets/images/props/cup_coffee.png'), element);
      });
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Currently Reading'), findsOneWidget);
      expect(find.text('(4)'), findsOneWidget); // 4 books
      expect(find.text('ReadSanctuary'), findsOneWidget);
      expect(find.text('Project Hail Mary'), findsOneWidget);
      expect(find.text('Andy Weir'), findsOneWidget);
      expect(find.byType(BookSpine25DWidget), findsNWidgets(2));
      expect(find.byType(BookCoverTiltWidget),
          findsNWidgets(2)); // Dune cover_out + Hobbit stacked
      expect(find.byType(ShelfPropWidget),
          findsNWidgets(5)); // monstera, candle, glasses, gap, coffee

      await saveScreenshot(
        tester,
        repaintKey,
        '01_shelf_home_widget_warm_cream.png',
      );

      // 2. Screenshot of ShelfHomeWidgetView - Dark Academia & Walnut
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF1E1E1E),
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: ShelfHomeWidgetView(
                  shelfName: 'Dark Academia Classics',
                  woodThemeId: 'walnut',
                  wallThemeId: 'dark_academia',
                  items: items,
                  width: 400.0,
                  height: 200.0,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      captureErr = tester.takeException();
      if (captureErr != null) {
        debugPrint('CAPTURED OVERFLOW: $captureErr');
      }
      expect(captureErr, isNull);
      await saveScreenshot(
        tester,
        repaintKey,
        '02_shelf_home_widget_dark_academia.png',
      );

      // 3. Screenshot of ShelfHomeWidgetView - Library Brick & Mahogany
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF1E1E1E),
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: ShelfHomeWidgetView(
                  shelfName: 'Library Brick Collection',
                  woodThemeId: 'mahogany',
                  wallThemeId: 'library_brick',
                  items: items,
                  width: 400.0,
                  height: 200.0,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      captureErr = tester.takeException();
      if (captureErr != null) {
        debugPrint('CAPTURED OVERFLOW: $captureErr');
      }
      expect(captureErr, isNull);
      await saveScreenshot(
        tester,
        repaintKey,
        '03_shelf_home_widget_library_brick.png',
      );

      // 4. Empty State Home Widget
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFF1E1E1E),
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: const ShelfHomeWidgetView(
                  shelfName: 'New Empty Shelf',
                  items: [],
                  width: 400.0,
                  height: 200.0,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      captureErr = tester.takeException();
      if (captureErr != null) {
        debugPrint('CAPTURED OVERFLOW: $captureErr');
      }
      expect(captureErr, isNull);
      expect(find.text('Empty shelf • Tap to add books'), findsOneWidget);
      await saveScreenshot(
        tester,
        repaintKey,
        '04_shelf_home_widget_empty_state.png',
      );
    });

    testWidgets(
        'Captures in-app WoodenShelfRow widget populated with books and props',
        (tester) async {
      dynamic captureErr;
      tester.view.physicalSize = const Size(900, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repaintKey = GlobalKey();

      final inAppItems = [
        const BookSpine25DWidget(
          key: ValueKey('inapp_b1'),
          id: 'inapp_b1',
          title: 'Project Hail Mary',
          authors: ['Andy Weir'],
          pageCount: 496,
          format: 'hardcover',
          spineColorHex: 0xFF2C3E50,
          spineTextHex: 0xFFFFFFFF,
        ),
        const ShelfPropWidget(
          key: ValueKey('inapp_p1'),
          propAssetId: 'plant_monstera',
        ),
        BookCoverTiltWidget(
          key: const ValueKey('inapp_b2'),
          id: 'inapp_b2',
          title: 'Dune',
          authors: const ['Frank Herbert'],
          coverUrl: dummyCoverFile.path,
          displayMode: 'cover_out',
        ),
        const ShelfPropWidget(
          key: ValueKey('inapp_p2'),
          propAssetId: 'candle_amber',
        ),
        const ShelfPropWidget(
          key: ValueKey('inapp_p3'),
          propAssetId: 'reading_glasses',
        ),
        const BookSpine25DWidget(
          key: ValueKey('inapp_b3'),
          id: 'inapp_b3',
          title: 'Neuromancer',
          authors: ['William Gibson'],
          pageCount: 271,
          format: 'ebook',
          spineColorHex: 0xFF1565C0,
          spineTextHex: 0xFFFFFFFF,
        ),
        const ShelfPropWidget(
          key: ValueKey('inapp_gap'),
          propAssetId: 'gap',
        ),
        const ShelfPropWidget(
          key: ValueKey('inapp_p4'),
          propAssetId: 'cup_coffee',
        ),
        const BookCoverTiltWidget(
          key: ValueKey('inapp_b4'),
          id: 'inapp_b4',
          title: 'The Hobbit',
          authors: ['J.R.R. Tolkien'],
          displayMode: 'stacked',
          spineColorHex: 0xFF2E7D32,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: const Color(0xFFF7F2EC),
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: WoodenShelfRow(
                    shelfId: 'demo-row',
                    shelfName: 'Master Collection',
                    woodThemeId: 'walnut',
                    wallThemeId: 'warm_cream',
                    items: inAppItems,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      captureErr = tester.takeException();
      if (captureErr != null) {
        debugPrint('CAPTURED OVERFLOW: $captureErr');
      }
      expect(captureErr, isNull);

      await saveScreenshot(
        tester,
        repaintKey,
        '05_inapp_wooden_shelf_row_with_props.png',
      );
    });
  });
}
