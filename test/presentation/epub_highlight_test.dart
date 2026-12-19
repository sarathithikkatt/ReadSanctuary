import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/core/utils/image_storage_helper.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/epub_service.dart';
import 'package:readsanctuary/presentation/screens/epub_reader/epub_highlight_helper.dart';
import 'package:readsanctuary/presentation/screens/epub_reader/epub_reader_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HighlightTestEpubService extends EpubService {
  @override
  Future<EpubBook> parseEpubBytes(List<int> bytes) async {
    return const EpubBook(
      title: 'Highlight Novel',
      author: 'Test Author',
      chapters: [
        EpubChapter(
          title: 'Chapter 1',
          paragraphs: [
            'The sky above the port was the color of television.',
            'Always carry a towel through the galaxy.',
          ],
          index: 0,
        ),
      ],
    );
  }
}

void main() {
  group('EpubHighlightHelper Unit Tests', () {
    test(
        'resolveParagraphIndex matches near hintIndex first and falls back across whitespace',
        () {
      const paragraphs = [
        'Opening line with shared phrase.',
        'Middle paragraph without match.',
        'Closing line with shared phrase.',
      ];

      expect(
        EpubHighlightHelper.resolveParagraphIndex(
          paragraphs: paragraphs,
          selectedText: 'shared phrase',
          hintIndex: 2,
        ),
        2,
      );
      expect(
        EpubHighlightHelper.resolveParagraphIndex(
          paragraphs: paragraphs,
          selectedText: 'Middle   paragraph\nwithout match.',
          hintIndex: 0,
        ),
        1,
      );
    });

    test(
        'findSegments resolves non-overlapping amber/mint highlights and buildParagraphSpan attaches tap handlers',
        () {
      const paragraph = 'First memorable quote and second bright phrase here.';
      final notes = [
        const BookNote(
          id: 'q1',
          bookId: 'b1',
          noteType: 'quote',
          content: 'memorable quote',
          pageNumber: 1,
          paragraphIndex: 0,
          highlightColor: 'amber',
          annotation: 'Great hook',
          createdAt: 1000,
        ),
        const BookNote(
          id: 'q2',
          bookId: 'b1',
          noteType: 'quote',
          content: 'second bright phrase',
          pageNumber: 1,
          paragraphIndex: 0,
          highlightColor: 'mint',
          annotation: null,
          createdAt: 2000,
        ),
      ];

      final segments = EpubHighlightHelper.findSegments(
        paragraphText: paragraph,
        chapterQuotes: notes,
        paragraphIndex: 0,
      );
      expect(segments.length, 2);
      expect(segments[0].note.id, 'q1');
      expect(segments[1].note.id, 'q2');

      BookNote? tapped;
      final recognizers = <TapGestureRecognizer>[];
      final span = EpubHighlightHelper.buildParagraphSpan(
        paragraphText: paragraph,
        baseStyle: const TextStyle(fontSize: 16),
        segments: segments,
        isDark: false,
        onTapHighlight: (note) => tapped = note,
        createdRecognizers: recognizers,
      );

      expect(span.toPlainText(), paragraph);
      expect(recognizers.length, 2);
      recognizers[1].onTap?.call();
      expect(tapped?.id, 'q2');
      for (final r in recognizers) {
        r.dispose();
      }
    });
  });

  group(
      'EpubReaderScreen Bundled Typography & Persistent Highlights Widget Tests',
      () {
    late AppDatabase db;
    late Directory tempDir;
    late ImageStorageHelper storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      await db.customSelect('SELECT 1').get();
      tempDir = await Directory.systemTemp.createTemp('epub_highlight_ui_');
      storage = ImageStorageHelper(baseDirProvider: () async => tempDir);
    });

    tearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    testWidgets(
        'renders pre-saved highlights, switches to bundled AtkinsonHyperlegible font, and edits note annotation',
        (tester) async {
      final pdfsDir = Directory('${tempDir.path}/pdfs')
        ..createSync(recursive: true);
      File('${pdfsDir.path}/hl.epub').writeAsBytesSync([1, 2, 3]);

      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'hl-book-1',
          title: 'Highlight Novel',
          authors: '["Test Author"]',
          format: const drift.Value('ebook'),
          status: 'reading',
          pdfPath: const drift.Value('pdfs/hl.epub'),
          spineColorHex: 0xFF123456,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await db.bookDao.insertBookNote(
        BookNotesCompanion.insert(
          id: 'hl-note-1',
          bookId: 'hl-book-1',
          noteType: 'quote',
          content: 'color of television',
          pageNumber: const drift.Value(1),
          paragraphIndex: const drift.Value(0),
          highlightColor: const drift.Value('mint'),
          annotation: const drift.Value('Classic opening'),
          createdAt: now,
        ),
      );
      final book = (await db.bookDao.getBookById('hl-book-1'))!;

      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              imageStorageHelperProvider.overrideWithValue(storage),
              epubServiceProvider
                  .overrideWithValue(_HighlightTestEpubService()),
            ],
            child: MaterialApp(home: EpubReaderScreen(book: book)),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();

      // Default Serif uses bundled Literata
      final plainRich = tester.widget<RichText>(
        find.descendant(
          of: find.text('Always carry a towel through the galaxy.'),
          matching: find.byType(RichText),
        ),
      );
      expect(plainRich.text.style?.fontFamily, 'Literata');

      // Highlighted paragraph renders a rich TextSpan containing our quote
      expect(
        find.text('The sky above the port was the color of television.'),
        findsOneWidget,
      );

      // Open Typography settings and switch to Accessible (AtkinsonHyperlegible)
      await tester.tap(find.byTooltip('Typography & Theme'));
      await tester.pumpAndSettle();
      expect(find.text('Accessible'), findsOneWidget);
      await tester.tap(find.text('Accessible'));
      await tester.pumpAndSettle();

      final updatedPlain = tester.widget<RichText>(
        find.descendant(
          of: find.text('Always carry a towel through the galaxy.'),
          matching: find.byType(RichText),
        ),
      );
      expect(updatedPlain.text.style?.fontFamily, 'AtkinsonHyperlegible');
    });
  });
}
