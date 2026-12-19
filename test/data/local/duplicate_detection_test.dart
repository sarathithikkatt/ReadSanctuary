import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/local/duplicate_detector.dart';
import 'package:readsanctuary/data/services/csv_import_service.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await db.close();
  });

  group('BookDuplicateDetector unit & DAO tests', () {
    test('normalizes ISBN-10 to canonical ISBN-13 accurately', () {
      // Dune (ISBN-10: 0441172717 -> ISBN-13: 9780441172719)
      expect(BookDuplicateDetector.normalizeToIsbn13('0441172717'),
          '9780441172719');
      expect(BookDuplicateDetector.normalizeToIsbn13('0-441-17271-7'),
          '9780441172719');
      expect(BookDuplicateDetector.normalizeToIsbn13('978-0-441-17271-9'),
          '9780441172719');

      // Check digit 'X' on ISBN-10 (080442957X -> 9780804429573)
      expect(BookDuplicateDetector.normalizeToIsbn13('080442957X'),
          '9780804429573');
      expect(BookDuplicateDetector.normalizeToIsbn13('invalid'), isNull);
    });

    test(
        'findDuplicateBook detects exact ISBN-13 and cross ISBN-10/ISBN-13 matches',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'dup-book-1',
          title: 'Dune',
          authors: jsonEncode(['Frank Herbert']),
          isbn13: const Value('9780441172719'),
          status: 'finished',
          spineColorHex: 0xFF8B4513,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Exact ISBN-13 match (even with hyphens & differing casing/title edition)
      final exactIsbnMatch = await db.bookDao.findDuplicateBook(
        isbn: '978-0-441-17271-9',
        title: 'Dune Deluxe Anniversary Edition',
        authors: const ['F. Herbert'],
      );
      expect(exactIsbnMatch, isNotNull);
      expect(exactIsbnMatch!.id, 'dup-book-1');

      // ISBN-10 match against stored ISBN-13
      final isbn10Match = await db.bookDao.findDuplicateBook(
        isbn: '0-441-17271-7',
        title: 'Dune (Mass Market)',
        authors: const ['Unknown'],
      );
      expect(isbn10Match, isNotNull);
      expect(isbn10Match!.id, 'dup-book-1');
    });

    test(
        'findDuplicateBook handles normalized (title, author) punctuation and casing differences',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'dup-book-2',
          title: "The Hitchhiker's Guide to the Galaxy",
          authors: jsonEncode(['Douglas Adams']),
          status: 'reading',
          spineColorHex: 0xFF1F4E5F,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      // Different punctuation, curly apostrophe, casing, extra spaces
      final normalizedMatch = await db.bookDao.findDuplicateBook(
        title: '  the   hitchhikers   guide to the galaxy! ',
        authors: const ['DOUGLAS ADAMS'],
      );
      expect(normalizedMatch, isNotNull);
      expect(normalizedMatch!.id, 'dup-book-2');

      // Same title with a completely different author is NOT a duplicate
      final differentAuthor = await db.bookDao.findDuplicateBook(
        title: "The Hitchhiker's Guide to the Galaxy",
        authors: const ['Someone Else'],
      );
      expect(differentAuthor, isNull);

      // Soft-deleted book should not block re-adding
      await db.bookDao.softDeleteBook('dup-book-2');
      final afterDelete = await db.bookDao.findDuplicateBook(
        title: "The Hitchhiker's Guide to the Galaxy",
        authors: const ['Douglas Adams'],
      );
      expect(afterDelete, isNull);
    });
  });

  group('CSV Import Duplicate Detection', () {
    const goodreadsCsv = '''
Book Id,Title,Author,ISBN,ISBN13,My Rating,Number of Pages,Exclusive Shelf
1,Dune,Frank Herbert,="0441172717",="9780441172719",5,658,read
2,Piranesi,Susanna Clarke,="163557563X",="9781635575637",5,245,currently-reading
''';

    test(
        'CsvDuplicateStrategy.skip skips duplicates and keeps only unique books',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'existing-dune',
          title: 'Dune',
          authors: jsonEncode(['Frank Herbert']),
          isbn13: const Value('9780441172719'),
          status: 'finished',
          spineColorHex: 0xFF8B4513,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final result = await CsvImportService().parseAndDeduplicateCsv(
        goodreadsCsv,
        bookDao: db.bookDao,
        strategy: CsvDuplicateStrategy.skip,
      );

      expect(result.duplicateCount, 1);
      expect(result.duplicateMatches.single.candidate.title.value, 'Dune');
      expect(result.duplicateMatches.single.existingBook?.id, 'existing-dune');
      expect(result.successCount, 1);
      expect(result.books.single.title.value, 'Piranesi');
    });

    test(
        'CsvDuplicateStrategy.flag keeps candidates while recording duplicateMatches & warnings',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'existing-piranesi',
          title: 'Piranesi',
          authors: jsonEncode(['Susanna Clarke']),
          status: 'tbr',
          spineColorHex: 0xFF1F4E5F,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final result = await CsvImportService().parseAndDeduplicateCsv(
        goodreadsCsv,
        bookDao: db.bookDao,
        strategy: CsvDuplicateStrategy.flag,
      );

      expect(result.duplicateCount, 1);
      expect(result.duplicateMatches.single.candidate.title.value, 'Piranesi');
      expect(result.successCount, 2);
      expect(
          result.warnings,
          anyElement(
              contains('Duplicate detected (Piranesi): Title & author match')));
    });

    test('CsvDuplicateStrategy.allow imports all rows without filtering',
        () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await db.bookDao.insertBook(
        BooksCompanion.insert(
          id: 'existing-dune-allow',
          title: 'Dune',
          authors: jsonEncode(['Frank Herbert']),
          isbn13: const Value('9780441172719'),
          status: 'finished',
          spineColorHex: 0xFF8B4513,
          spineTextHex: 0xFFFFFFFF,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final result = await CsvImportService().parseAndDeduplicateCsv(
        goodreadsCsv,
        bookDao: db.bookDao,
        strategy: CsvDuplicateStrategy.allow,
      );

      expect(result.duplicateCount, 0);
      expect(result.successCount, 2);
    });
  });
}
