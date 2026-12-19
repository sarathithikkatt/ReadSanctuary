import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('Drift Schema v7 -> v8 Migration Tests', () {
    test(
        'Upgrades v7 SQLite database to v8 preserving rows, adding new columns, and creating read_cycles',
        () async {
      final rawDb = sqlite.sqlite3.openInMemory();

      rawDb.execute('''
        CREATE TABLE books (
          id TEXT NOT NULL,
          isbn13 TEXT NULL,
          title TEXT NOT NULL,
          subtitle TEXT NULL,
          description TEXT NULL,
          publisher TEXT NULL,
          publish_year TEXT NULL,
          authors TEXT NOT NULL,
          page_count INTEGER NOT NULL DEFAULT 250,
          format TEXT NOT NULL DEFAULT 'paperback',
          status TEXT NOT NULL,
          finished_at INTEGER NULL,
          series_name TEXT NULL,
          series_index REAL NULL,
          cover_path TEXT NULL,
          back_cover_path TEXT NULL,
          custom_spine_path TEXT NULL,
          pdf_path TEXT NULL,
          last_read_page INTEGER NOT NULL DEFAULT 1,
          last_read_paragraph_index INTEGER NULL,
          total_duration_minutes INTEGER NULL,
          listened_duration_minutes INTEGER NULL,
          lent_at INTEGER NULL,
          remind_after_days INTEGER NULL,
          spine_color_hex INTEGER NOT NULL,
          spine_text_hex INTEGER NOT NULL,
          rating REAL NULL,
          rating_plot REAL NULL,
          rating_characters REAL NULL,
          rating_writing REAL NULL,
          rating_pacing REAL NULL,
          last_read_at INTEGER NULL,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          deleted_at INTEGER NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb.execute('CREATE INDEX books_isbn13_idx ON books (isbn13);');
      rawDb.execute('CREATE INDEX books_status_idx ON books (status);');
      rawDb.execute(
          'CREATE INDEX books_last_read_at_idx ON books (last_read_at);');

      rawDb.execute('''
        CREATE TABLE shelves (
          id TEXT NOT NULL,
          name TEXT NOT NULL,
          wood_theme_id TEXT NOT NULL DEFAULT 'oak',
          wall_theme_id TEXT NOT NULL DEFAULT 'warm_cream',
          sort_order INTEGER NOT NULL,
          created_at INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL DEFAULT 0,
          deleted_at INTEGER NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb.execute(
          'CREATE INDEX shelves_sort_order_idx ON shelves (sort_order);');

      rawDb.execute('''
        CREATE TABLE shelf_items (
          id TEXT NOT NULL,
          shelf_id TEXT NOT NULL REFERENCES shelves (id) ON DELETE CASCADE,
          item_type TEXT NOT NULL,
          book_id TEXT NULL REFERENCES books (id) ON DELETE CASCADE,
          prop_asset_id TEXT NULL,
          display_mode TEXT NOT NULL DEFAULT 'spine',
          position_index INTEGER NOT NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb.execute(
          'CREATE INDEX shelf_items_shelf_idx ON shelf_items (shelf_id, position_index);');
      rawDb.execute(
          'CREATE INDEX shelf_items_book_idx ON shelf_items (book_id);');

      rawDb.execute('''
        CREATE TABLE reading_sessions (
          id TEXT NOT NULL,
          book_id TEXT NOT NULL REFERENCES books (id) ON DELETE CASCADE,
          start_time INTEGER NOT NULL,
          duration_seconds INTEGER NOT NULL,
          start_page INTEGER NOT NULL,
          end_page INTEGER NOT NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb.execute(
          'CREATE INDEX reading_sessions_book_idx ON reading_sessions (book_id);');
      rawDb.execute(
          'CREATE INDEX reading_sessions_time_idx ON reading_sessions (start_time);');

      rawDb.execute('''
        CREATE TABLE book_notes (
          id TEXT NOT NULL,
          book_id TEXT NOT NULL REFERENCES books (id) ON DELETE CASCADE,
          note_type TEXT NOT NULL,
          content TEXT NOT NULL,
          page_number INTEGER NULL,
          created_at INTEGER NOT NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb
          .execute('CREATE INDEX book_notes_book_idx ON book_notes (book_id);');

      rawDb.execute('''
        CREATE TABLE book_shelves (
          book_id TEXT NOT NULL REFERENCES books (id) ON DELETE CASCADE,
          shelf_id TEXT NOT NULL REFERENCES shelves (id) ON DELETE CASCADE,
          PRIMARY KEY (book_id, shelf_id)
        );
      ''');
      rawDb.execute(
          'CREATE INDEX book_shelves_shelf_idx ON book_shelves (shelf_id);');

      rawDb.execute('''
        INSERT INTO books (
          id, title, authors, format, status, finished_at, last_read_page,
          last_read_paragraph_index, spine_color_hex, spine_text_hex, created_at, updated_at
        ) VALUES (
          'book-v7-1', 'Dune', '["Frank Herbert"]', 'ebook', 'finished', 1700000000000,
          12, 4, 4280171146, 4294967295, 1000, 2000
        );
      ''');
      rawDb.execute('''
        INSERT INTO book_notes (id, book_id, note_type, content, page_number, created_at)
        VALUES ('note-v7-1', 'book-v7-1', 'quote', 'Fear is the mind-killer.', 3, 1500);
      ''');
      rawDb.execute('PRAGMA user_version = 7;');

      final db = AppDatabase(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      await db.validateDatabaseSchema(validateDropped: false);

      final migratedBook = await db.bookDao.getBookById('book-v7-1');
      expect(migratedBook, isNotNull);
      expect(migratedBook!.title, 'Dune');
      expect(migratedBook.lastReadParagraphIndex, 4);
      expect(migratedBook.audioPath, isNull);

      final notes = await db.sessionDao.getNotesForBook('book-v7-1');
      expect(notes.length, 1);
      expect(notes.single.paragraphIndex, isNull);
      expect(notes.single.highlightColor, isNull);
      expect(notes.single.annotation, isNull);

      // New read_cycles table works and cascades on book deletion
      await db.sessionDao.insertReadCycle(
        ReadCyclesCompanion.insert(
          id: 'cycle-v8-1',
          bookId: 'book-v7-1',
          cycleNumber: const Value(1),
          finishedAt: const Value(1700000000000),
          rating: const Value(5.0),
          createdAt: 3000,
        ),
      );
      final cycles = await db.sessionDao.getReadCyclesForBook('book-v7-1');
      expect(cycles.length, 1);
      expect(cycles.single.rating, 5.0);

      await db.bookDao.deleteBook('book-v7-1');
      expect(await db.sessionDao.getReadCyclesForBook('book-v7-1'), isEmpty);
    });
  });
}
