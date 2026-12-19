import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('Drift Schema v8 -> v9 Migration Tests', () {
    test(
        'Upgrades v8 SQLite database to v9 preserving rows and creating reading_challenges',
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
          audio_path TEXT NULL,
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
          paragraph_index INTEGER NULL,
          highlight_color TEXT NULL,
          annotation TEXT NULL,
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
        CREATE TABLE read_cycles (
          id TEXT NOT NULL,
          book_id TEXT NOT NULL REFERENCES books (id) ON DELETE CASCADE,
          cycle_number INTEGER NOT NULL DEFAULT 1,
          started_at INTEGER NULL,
          finished_at INTEGER NULL,
          rating REAL NULL,
          notes TEXT NULL,
          created_at INTEGER NOT NULL,
          PRIMARY KEY (id)
        );
      ''');
      rawDb.execute(
          'CREATE INDEX read_cycles_book_idx ON read_cycles (book_id);');
      rawDb.execute(
          'CREATE INDEX read_cycles_finished_idx ON read_cycles (finished_at);');

      rawDb.execute('''
        INSERT INTO books (
          id, title, authors, format, status, audio_path,
          spine_color_hex, spine_text_hex, created_at, updated_at
        ) VALUES (
          'book-v8-1', 'Children of Time', '["Adrian Tchaikovsky"]', 'audiobook', 'finished',
          'audiobooks/cot.m4b', 4280171146, 4294967295, 1000, 2000
        );
      ''');
      rawDb.execute('PRAGMA user_version = 8;');

      final db = AppDatabase(NativeDatabase.opened(rawDb));
      addTearDown(() async => db.close());

      await db.validateDatabaseSchema(validateDropped: false);

      final migratedBook = await db.bookDao.getBookById('book-v8-1');
      expect(migratedBook, isNotNull);
      expect(migratedBook!.audioPath, 'audiobooks/cot.m4b');

      await db.sessionDao.upsertReadingChallenge(
        ReadingChallengesCompanion.insert(
          id: 'ch-v9-1',
          title: 'Sci-Fi Autumn',
          metricType: const Value('books'),
          targetValue: 8,
          startDateMs: 1700000000000,
          endDateMs: 1705000000000,
          createdAt: 3000,
          updatedAt: 3000,
        ),
      );

      final challenges = await db.sessionDao.getAllReadingChallenges();
      expect(challenges.length, 1);
      expect(challenges.single.title, 'Sci-Fi Autumn');
      expect(challenges.single.targetValue, 8);

      await db.sessionDao.softDeleteReadingChallenge('ch-v9-1');
      expect(await db.sessionDao.getAllReadingChallenges(), isEmpty);
      expect(
        await db.sessionDao.getAllReadingChallenges(includeDeleted: true),
        hasLength(1),
      );
    });
  });
}
