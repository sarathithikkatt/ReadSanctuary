import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../../core/constants/book_formats.dart';
import '../../core/constants/reading_statuses.dart';
import '../../core/theme/shelf_themes.dart';
import 'database.dart';

/// Deterministic seed summary returned after populating a large test library.
class StressSeedSummary {
  final int bookCount;
  final int shelfCount;
  final int shelfItemCount;
  final int noteCount;
  final int elapsedMs;

  const StressSeedSummary({
    required this.bookCount,
    required this.shelfCount,
    required this.shelfItemCount,
    required this.noteCount,
    required this.elapsedMs,
  });
}

/// Deterministic stress-testing database seeder generating 2,000 books,
/// 50 themed shelves, and 5,000 notes for FTS5 latency and scroll profiling.
abstract final class LargeLibrarySeeder {
  static const int defaultBookCount = 2000;
  static const int defaultShelfCount = 50;
  static const int defaultNoteCount = 5000;

  static const _adjectives = [
    'Quantum',
    'Obsidian',
    'Emerald',
    'Astral',
    'Clockwork',
    'Velvet',
    'Crimson',
    'Sunken',
    'Infinite',
    'Gilded',
    'Silent',
    'Celestial',
  ];

  static const _nouns = [
    'Chronicle',
    'Observatory',
    'Sanctuary',
    'Labyrinth',
    'Manuscript',
    'Archipelago',
    'Cathedral',
    'Meridian',
    'Odyssey',
    'Lexicon',
    'Theorem',
    'Garden',
  ];

  static const _authors = [
    'Ursula K. Le Guin',
    'Octavia E. Butler',
    'Susanna Clarke',
    'Jorge Luis Borges',
    'Italo Calvino',
    'Ted Chiang',
    'Mary Shelley',
    'N. K. Jemisin',
    'Kazuo Ishiguro',
    'Stanislaw Lem',
  ];

  static const _noteTopics = [
    'parallax',
    'heliocentric',
    'astrolabe',
    'calligraphy',
    'incunabula',
    'marginalia',
    'taxonomy',
    'botanical',
    'cartography',
    'typography',
    'solstice',
    'chronometry',
    'folklore',
    'alchemy',
    'harmonic',
    'epistolary',
    'colophon',
    'palimpsest',
    'starlight',
    'compass',
  ];

  static const _spinePalette = [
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

  /// Populates [db] deterministically with [bookCount] books, [shelfCount] shelves,
  /// and [noteCount] notes, rebuilding the FTS5 index upon completion.
  static Future<StressSeedSummary> seed(
    AppDatabase db, {
    int bookCount = defaultBookCount,
    int shelfCount = defaultShelfCount,
    int noteCount = defaultNoteCount,
    int seed = 42,
    bool clearExisting = true,
  }) async {
    final stopwatch = Stopwatch()..start();
    final rng = Random(seed);
    const baseTime = 1700000000000;
    final woodIds = ShelfWoodTheme.all.map((t) => t.id).toList();
    final wallIds = ShelfWallTheme.all.map((t) => t.id).toList();

    final shelfCompanions = <ShelvesCompanion>[];
    for (int s = 0; s < shelfCount; s++) {
      shelfCompanions.add(
        ShelvesCompanion.insert(
          id: 'stress-shelf-${s + 1}',
          name:
              'Archive Wing ${s + 1}: ${_adjectives[s % _adjectives.length]} Collection',
          woodThemeId: Value(woodIds[s % woodIds.length]),
          wallThemeId: Value(wallIds[s % wallIds.length]),
          sortOrder: s,
          createdAt: Value(baseTime + s * 1000),
          updatedAt: Value(baseTime + s * 1000),
        ),
      );
    }

    final bookCompanions = <BooksCompanion>[];
    final shelfItemCompanions = <ShelfItemsCompanion>[];
    final shelfPos = List<int>.filled(shelfCount, 0);

    for (int i = 0; i < bookCount; i++) {
      final adj = _adjectives[i % _adjectives.length];
      final noun = _nouns[(i ~/ _adjectives.length) % _nouns.length];
      final author = _authors[i % _authors.length];
      final format = BookFormat.values[i % BookFormat.values.length].id;
      final status = ReadingStatus.values[i % ReadingStatus.values.length].id;
      final pageCount = 160 + (rng.nextInt(450));
      final lastReadPage = status == ReadingStatus.finished.id
          ? pageCount
          : (status == ReadingStatus.reading.id ? (pageCount ~/ 2) : 1);
      final hasSeries = i % 5 == 0;
      final seriesBucket = (i ~/ 5) % 40;
      final seriesIndex = ((i % 4) + 1) * 0.5;
      final isAudiobook = format == BookFormat.audiobook.id;
      final totalMinutes = isAudiobook ? 420 + (i % 10) * 60 : null;
      final listenedMinutes = isAudiobook ? (totalMinutes! ~/ 2) : null;
      final timestamp = baseTime + i * 100;
      final bookId = 'stress-book-${i + 1}';

      bookCompanions.add(
        BooksCompanion.insert(
          id: bookId,
          title: 'The $adj $noun (Vol. ${i + 1})',
          authors: jsonEncode([author]),
          isbn13: Value('978${(1000000000 + i).toString().padLeft(10, '0')}'),
          pageCount: Value(pageCount),
          format: Value(format),
          status: status,
          rating: status == ReadingStatus.finished.id
              ? Value(3.5 + (i % 4) * 0.5)
              : const Value.absent(),
          description: Value(
            'Seeded reference edition #$i exploring $adj architecture and $noun theory.',
          ),
          lastReadPage: Value(lastReadPage),
          totalDurationMinutes: Value(totalMinutes),
          listenedDurationMinutes: Value(listenedMinutes),
          seriesName: hasSeries
              ? Value('Chronicles of Sector ${seriesBucket + 1}')
              : const Value.absent(),
          seriesIndex: hasSeries ? Value(seriesIndex) : const Value.absent(),
          spineColorHex: _spinePalette[i % _spinePalette.length],
          spineTextHex: 0xFFFFF8E7,
          createdAt: timestamp,
          updatedAt: timestamp,
        ),
      );

      if (shelfCount > 0) {
        final targetShelf = i % shelfCount;
        final pos = shelfPos[targetShelf]++;
        shelfItemCompanions.add(
          ShelfItemsCompanion.insert(
            id: 'stress-item-${i + 1}',
            shelfId: 'stress-shelf-${targetShelf + 1}',
            itemType: 'book',
            bookId: Value(bookId),
            displayMode: Value(i % 7 == 0 ? 'cover_out' : 'spine'),
            positionIndex: pos,
          ),
        );
      }
    }

    final noteCompanions = <BookNotesCompanion>[];
    for (int n = 0; n < noteCount; n++) {
      final targetBookIndex = bookCount > 0 ? (n % bookCount) + 1 : 1;
      final adj = _adjectives[n % _adjectives.length];
      final noun = _nouns[(n + 3) % _nouns.length];
      final topic = _noteTopics[n % _noteTopics.length];
      noteCompanions.add(
        BookNotesCompanion.insert(
          id: 'stress-note-${n + 1}',
          bookId: 'stress-book-$targetBookIndex',
          noteType: n % 2 == 0 ? 'quote' : 'note',
          content:
              'Excerpt #${n + 1}: Reflections on the $adj $noun, $topic illumination, and archival margins.',
          pageNumber: Value(1 + (n % 250)),
          createdAt: baseTime + n * 50,
        ),
      );
    }

    await db.transaction(() async {
      if (clearExisting) {
        await db.delete(db.shelfItems).go();
        await db.delete(db.bookNotes).go();
        await db.delete(db.readingSessions).go();
        await db.delete(db.shelves).go();
        await db.delete(db.books).go();
      }

      await db.batch((b) {
        b.insertAll(db.shelves, shelfCompanions);
        b.insertAll(db.books, bookCompanions);
        b.insertAll(db.shelfItems, shelfItemCompanions);
        b.insertAll(db.bookNotes, noteCompanions);
      });
    });

    await db.bookDao.rebuildFtsIndex();
    stopwatch.stop();

    return StressSeedSummary(
      bookCount: bookCount,
      shelfCount: shelfCount,
      shelfItemCount: shelfItemCompanions.length,
      noteCount: noteCount,
      elapsedMs: stopwatch.elapsedMilliseconds,
    );
  }
}
