import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/core/utils/image_storage_helper.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/services/epub_service.dart';
import 'package:readsanctuary/presentation/screens/epub_reader/epub_progress_helper.dart';
import 'package:readsanctuary/presentation/screens/epub_reader/epub_reader_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockChapterEpubService extends EpubService {
  @override
  Future<EpubBook> parseEpubBytes(List<int> bytes) async {
    return EpubBook(
      title: 'Test Novel',
      author: 'Test Author',
      chapters: [
        EpubChapter(
          title: 'Chapter 1: Beginning',
          paragraphs: [
            'This is a memorable opening quote from chapter one.',
            ...List.generate(25, (i) => 'Paragraph ${i + 2} body text filler.'),
          ],
          index: 0,
        ),
        const EpubChapter(
          title: 'Chapter 2: Continuation',
          paragraphs: [
            'Second chapter memorable sentence for quote saving.',
            'Second chapter follow-up paragraph.',
          ],
          index: 1,
        ),
      ],
    );
  }
}

void main() {
  late Directory tempDir;
  late ImageStorageHelper storage;
  late AppDatabase db;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    tempDir = await Directory.systemTemp.createTemp('epub_reader_test_');
    storage = ImageStorageHelper(baseDirProvider: () async => tempDir);
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('EpubReaderScreen Paragraph Resume & Quote Selection Tests', () {
    test('Unit: persists and restores chapter & paragraph index on reopen',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'epub-resume-1',
          title: 'Test Novel',
          authors: '["Test Author"]',
          format: const drift.Value('ebook'),
          status: 'reading',
          pdfPath: const drift.Value('pdfs/novel.epub'),
          spineColorHex: 0xFF123456,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await EpubProgressHelper.persistPosition(
        db.bookDao,
        bookId: 'epub-resume-1',
        chapterIndex: 1,
        paragraphIndex: 7,
      );

      final reloaded = await db.bookDao.getBookById('epub-resume-1');
      expect(reloaded, isNotNull);
      expect(reloaded!.lastReadPage, 2);
      expect(reloaded.lastReadParagraphIndex, 7);

      final restored = EpubProgressHelper.restorePosition(reloaded);
      expect(restored.chapterIndex, 1);
      expect(restored.paragraphIndex, 7);
    });

    testWidgets(
        'Widget: selecting text inside SelectionArea and tapping Save Quote inserts book_notes quote row',
        variant: TargetPlatformVariant.only(TargetPlatform.android),
        (tester) async {
      final pdfsDir = Directory('${tempDir.path}/pdfs')
        ..createSync(recursive: true);
      File('${pdfsDir.path}/quote-test.epub').writeAsBytesSync([1, 2, 3]);

      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'epub-quote-1',
          title: 'Test Novel',
          authors: '["Test Author"]',
          format: const drift.Value('ebook'),
          status: 'reading',
          lastReadPage: const drift.Value(2), // Chapter 2
          pdfPath: const drift.Value('pdfs/quote-test.epub'),
          spineColorHex: 0xFF123456,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final book = (await db.bookDao.getBookById('epub-quote-1'))!;

      await tester.runAsync(() async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              imageStorageHelperProvider.overrideWithValue(storage),
              epubServiceProvider.overrideWithValue(_MockChapterEpubService()),
            ],
            child: MaterialApp(
              home: EpubReaderScreen(book: book),
            ),
          ),
        );
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      // Verify chapter 2 text is wrapped in SelectionArea
      expect(find.byType(SelectionArea), findsWidgets);
      final targetText =
          find.text('Second chapter memorable sentence for quote saving.');
      expect(targetText, findsOneWidget);

      // Simulate long-press on a real word inside RenderParagraph to select text & show toolbar
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: targetText, matching: find.byType(RichText)),
      );
      final localPos = paragraph.getOffsetForCaret(
        const TextPosition(offset: 10),
        const Rect.fromLTWH(0, 0, 2, 20),
      );
      final globalPos = paragraph.localToGlobal(localPos + const Offset(4, 12));

      final gesture = await tester.startGesture(globalPos);
      addTearDown(gesture.removePointer);
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.up();
      await tester.pumpAndSettle();

      expect(paragraph.selections, isNotEmpty);
      expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
      expect(find.text('Save Quote'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.tap(find.text('Save Quote'));
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      final notes = await db.sessionDao.getNotesForBook('epub-quote-1');
      expect(notes.length, 1);
      expect(notes.first.noteType.toLowerCase(), 'quote');
      expect(notes.first.pageNumber, 2);
      expect(notes.first.content, isNotEmpty);
    });
  });
}
