import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/presentation/screens/stats/widgets/monthly_wrap_up_card.dart';
import 'package:readsanctuary/presentation/screens/stats/widgets/wrap_up_exporter.dart';

Book _makeBook(int index, {int? spineColorHex}) {
  const palette = [
    0xFF6B1D2F,
    0xFF1F4E5F,
    0xFF2E5A36,
    0xFF7A4924,
    0xFF3F3D56,
    0xFF8C3B2B,
    0xFF284B63,
    0xFF5A3E36,
    0xFF3E4C5E,
    0xFF6A4C93,
  ];
  return Book(
    id: 'wrap-book-$index',
    title: 'Sample Classic Vol. $index',
    authors: '["Author $index"]',
    pageCount: 280 + index * 10,
    format: 'physical',
    status: 'finished',
    lastReadPage: 280 + index * 10,
    spineColorHex: spineColorHex ?? palette[index % palette.length],
    spineTextHex: 0xFFFFF8E7,
    createdAt: 1700000000000 + index * 1000,
    updatedAt: 1700000000000 + index * 1000,
  );
}

void main() {
  group('MonthlyWrapUpCard Widget Tests', () {
    testWidgets('renders cleanly with 0 books across all 3 theme styles',
        (tester) async {
      for (final style in WrapUpThemeStyle.values) {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 450,
                  child: MonthlyWrapUpCard(
                    periodLabel: 'March 2026',
                    finishedBooks: const [],
                    totalPagesRead: 0,
                    totalMinutesRead: 0,
                    currentStreak: 0,
                    themeStyle: style,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('March 2026'), findsOneWidget);
        expect(find.text('0 Books'), findsOneWidget);
        expect(find.text('No finished books logged for this period yet.'),
            findsOneWidget);
      }
    });

    testWidgets('renders 3 books across all 3 theme styles without overflow',
        (tester) async {
      final books = List.generate(3, (i) => _makeBook(i + 1));

      for (final style in WrapUpThemeStyle.values) {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 450,
                  child: MonthlyWrapUpCard(
                    periodLabel: 'April 2026',
                    finishedBooks: books,
                    totalPagesRead: 910,
                    totalMinutesRead: 720,
                    currentStreak: 12,
                    themeStyle: style,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('3 Books'), findsOneWidget);
        expect(find.text('910'), findsOneWidget);
        expect(find.text('12.0h'), findsOneWidget);
        expect(find.text('12d'), findsOneWidget);

        for (final book in books) {
          expect(
              find.byKey(ValueKey('wrap_up_tile_${book.id}')), findsOneWidget);
        }
        expect(find.textContaining('more finished'), findsNothing);
      }
    });

    testWidgets(
        'caps cover grid cleanly at 6 tiles when 10 books are passed across all themes & 9:16',
        (tester) async {
      final books = List.generate(10, (i) => _makeBook(i + 1));

      for (final style in WrapUpThemeStyle.values) {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 450,
                  child: MonthlyWrapUpCard(
                    periodLabel: '2026 Reading Year',
                    finishedBooks: books,
                    totalPagesRead: 3420,
                    totalMinutesRead: 2940,
                    currentStreak: 30,
                    themeStyle: style,
                    aspectRatio: WrapUpAspectRatio.portrait4x5,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('10 Books'), findsOneWidget);
        expect(find.text('+4 more finished'), findsOneWidget);

        for (int i = 1; i <= 6; i++) {
          expect(find.byKey(ValueKey('wrap_up_tile_wrap-book-$i')),
              findsOneWidget);
        }
        for (int i = 7; i <= 10; i++) {
          expect(
              find.byKey(ValueKey('wrap_up_tile_wrap-book-$i')), findsNothing);
        }
      }

      // Verify 9:16 story aspect ratio also renders cleanly without overflow
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 570,
                child: MonthlyWrapUpCard(
                  periodLabel: '2026 Story',
                  finishedBooks: books,
                  totalPagesRead: 3420,
                  totalMinutesRead: 2940,
                  currentStreak: 30,
                  themeStyle: WrapUpThemeStyle.gildedLibrary,
                  aspectRatio: WrapUpAspectRatio.story9x16,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('+4 more finished'), findsOneWidget);
    });

    testWidgets(
        'WrapUpExporter captures RepaintBoundary at 3.0x pixelRatio as PNG bytes',
        (tester) async {
      final repaintKey = GlobalKey();
      final books = List.generate(4, (i) => _makeBook(i + 1));

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: repaintKey,
                child: SizedBox(
                  width: 300,
                  height: 375,
                  child: MonthlyWrapUpCard(
                    periodLabel: 'May 2026',
                    finishedBooks: books,
                    totalPagesRead: 1200,
                    totalMinutesRead: 900,
                    currentStreak: 9,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Uint8List? pngBytes;
      await tester.runAsync(() async {
        pngBytes = await WrapUpExporter.capturePngBytes(
          repaintBoundaryKey: repaintKey,
          pixelRatio: 3.0,
        );
      });

      expect(pngBytes, isNotNull);
      expect(pngBytes!.lengthInBytes, greaterThan(100));
      // Verify PNG magic signature: 0x89 P N G
      expect(pngBytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    });
  });

  group('MonthlyWrapUpCard Golden Tests', () {
    for (final style in WrapUpThemeStyle.values) {
      testWidgets('golden snapshot matches for ${style.id}', (tester) async {
        tester.view.physicalSize = const Size(400, 520);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final books = List.generate(6, (i) => _makeBook(i + 1));
        final cardKey = GlobalKey();

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: RepaintBoundary(
                  key: cardKey,
                  child: SizedBox(
                    width: 360,
                    height: 450,
                    child: MonthlyWrapUpCard(
                      periodLabel: 'October 2026',
                      finishedBooks: books,
                      totalPagesRead: 1920,
                      totalMinutesRead: 1500,
                      currentStreak: 21,
                      themeStyle: style,
                      aspectRatio: WrapUpAspectRatio.portrait4x5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(
          find.byKey(cardKey),
          matchesGoldenFile('goldens/monthly_wrap_up_${style.id}.png'),
        );
      });
    }
  });
}
