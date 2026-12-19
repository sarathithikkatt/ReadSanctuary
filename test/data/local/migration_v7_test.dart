import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('Drift Schema v6 -> v7 Migration Tests', () {
    test(
        'Upgrades v6 SQLite database to v7 preserving existing rows and defaulting new columns to null',
        () async {
      // Create raw in-memory SQLite database seeded with exact Schema v6 DDL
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

      // Seed v6 rows
      rawDb.execute('''
        INSERT INTO shelves (id, name, sort_order, created_at, updated_at)
        VALUES ('shelf-1', 'Favorites', 0, 1000, 1000);
      ''');
      rawDb.execute('''
        INSERT INTO books (
          id, isbn13, title, authors, page_count, format, status,
          series_name, series_index, last_read_page, spine_color_hex, spine_text_hex,
          rating, created_at, updated_at
        ) VALUES (
          'book-v6-1', '9780765326355', 'The Way of Kings', '["Brandon Sanderson"]',
          1007, 'hardcover', 'reading', 'The Stormlight Archive', 1.0,
          342, 4280171146, 4294967295, 4.75, 1000, 2000
        );
      ''');
      rawDb.execute('PRAGMA user_version = 6;');

      // Open via Drift, which triggers onUpgrade(m, 6, 7)
      final db = AppDatabase(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      // Trigger migration and validate Drift schema parity
      await db.validateDatabaseSchema(validateDropped: false);

      final migrated = await db.bookDao.getBookById('book-v6-1');
      expect(migrated, isNotNull);
      expect(migrated!.title, 'The Way of Kings');
      expect(migrated.isbn13, '9780765326355');
      expect(migrated.pageCount, 1007);
      expect(migrated.lastReadPage, 342);
      expect(migrated.seriesIndex, 1.0);
      expect(migrated.rating, 4.75);

      // All 5 new Schema v7 columns must default to null
      expect(migrated.lastReadParagraphIndex, isNull);
      expect(migrated.totalDurationMinutes, isNull);
      expect(migrated.listenedDurationMinutes, isNull);
      expect(migrated.lentAt, isNull);
      expect(migrated.remindAfterDays, isNull);

      final shelves = await db.shelfDao.getAllShelves();
      expect(shelves.map((s) => s.id), contains('shelf-1'));
    });
  });
}
