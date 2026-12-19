import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:readsanctuary/data/local/database.dart';
import 'package:readsanctuary/data/local/stress_seed.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
  });

  tearDown(() async {
    await db.close();
  });

  test(
      'LargeLibrarySeeder seeds 2,000 books, 50 shelves, and 5,000 notes with < 50 ms FTS5 search latency',
      () async {
    final summary = await LargeLibrarySeeder.seed(db);

    expect(summary.bookCount, 2000);
    expect(summary.shelfCount, 50);
    expect(summary.shelfItemCount, 2000);
    expect(summary.noteCount, 5000);

    final bookCountRow =
        await db.customSelect('SELECT COUNT(*) AS c FROM books').getSingle();
    final shelfCountRow =
        await db.customSelect('SELECT COUNT(*) AS c FROM shelves').getSingle();
    final noteCountRow = await db
        .customSelect('SELECT COUNT(*) AS c FROM book_notes')
        .getSingle();

    expect(bookCountRow.read<int>('c'), 2000);
    expect(shelfCountRow.read<int>('c'), 50);
    expect(noteCountRow.read<int>('c'), 5000);

    // Warm up query plan then measure FTS5 latency
    await db.bookDao.searchBooksFts('Quantum');
    final sw = Stopwatch()..start();
    final matches = await db.bookDao.searchBooksFts('parallax');
    sw.stop();

    expect(matches, isNotEmpty);
    expect(
      sw.elapsedMicroseconds / 1000.0,
      lessThan(50.0),
      reason:
          'FTS5 search across 2,000 books & 5,000 notes should stay below 50 ms',
    );
  });
}
